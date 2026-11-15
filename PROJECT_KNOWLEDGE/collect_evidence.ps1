$ErrorActionPreference = 'Stop'
$root = 'C:/KAIXIN/the-dark-bite'
$out = Join-Path $root 'PROJECT_KNOWLEDGE/evidence'
New-Item -ItemType Directory -Force -Path $out | Out-Null
function GitRead([string[]]$Arguments) {
    $result = & git -c safe.directory=C:/KAIXIN/the-dark-bite -c core.quotepath=false @Arguments
    if ($LASTEXITCODE -ne 0) { throw "git failed: $Arguments ($LASTEXITCODE)" }
    return $result
}
function WriteUtf8([string]$Path, [string]$Text) {
    [IO.File]::WriteAllText($Path, $Text, [Text.UTF8Encoding]::new($false))
}
function SaveJson([string]$Name, $Data) {
    WriteUtf8 (Join-Path $out $Name) (ConvertTo-Json -InputObject @($Data) -Depth 12)
}
$tracked = @(GitRead @('ls-files'))
$paths = @(& rg --files --hidden --no-ignore -g '!.git/**' -g '!.godot/**' -g '!.venv/**' -g '!**/__pycache__/**' -g '!**/node_modules/**' -g '!PROJECT_KNOWLEDGE/**' -g '!builds/**' | ForEach-Object { $_.Replace('\','/') } | Sort-Object)
$inventory = @()
$docs = @()
$symbols = @()
$scenes = @()
$textExtensions = @('.md','.gd','.py','.ps1','.godot','.tscn','.tres','.gdshader','.shader','.json','.jsonl','.txt','.cfg','.ini','.import','.uid','.log')
foreach ($path in $paths) {
    $full = Join-Path $root $path
    $file = Get-Item -LiteralPath $full -Force
    $ext = $file.Extension.ToLowerInvariant()
    $isText = $ext -in $textExtensions -or $file.Name -in @('.gitignore','.gitattributes','.gitkeep')
    $body = if ($isText) { [IO.File]::ReadAllText($full) } else { '' }
    $role = switch -Regex ($path) {
        '^logs/' { 'ignored historical runtime evidence; not production source'; break }
        '^bridge/models/' { 'ignored model binary; metadata only'; break }
        '\.uid$' { 'Godot stable script UID'; break }
        '\.import$' { 'Godot source import descriptor'; break }
        '\.(glb|png|wav|ogg|mp3)$' { 'source asset; metadata and references'; break }
        '\.tscn$' { 'Godot text scene; parsed below'; break }
        '\.gd$' { 'GDScript; signatures and references parsed below'; break }
        '\.py$' { 'Python; signatures parsed below'; break }
        '\.md$' { 'document/prompt/rule; individually audited'; break }
        default { 'configuration/data/tool or placeholder; inspect content' }
    }
    $inventory += [pscustomobject]@{path=$path;tracked=($tracked -contains $path);bytes=$file.Length;extension=$ext;text=$isText;lines=if($body){($body -split "`n").Count}else{0};sha256=(Get-FileHash -LiteralPath $full -Algorithm SHA256).Hash.ToLowerInvariant();role=$role}
    if ($ext -eq '.md') {
        $first = @(GitRead @('log','--all','--follow','--diff-filter=A','--format=%H|%aI|%s','--',$path))
        $last = @(GitRead @('log','-1','--format=%H|%aI|%s','--',$path))
        $changes = @(GitRead @('log','--all','--format=%h|%aI|%s','--',$path))
        $headings = @([regex]::Matches($body,'(?m)^#{1,4}\s+(.+)') | ForEach-Object { $_.Groups[1].Value.Trim() })
        $refs = @([regex]::Matches($body,'(?<![A-Za-z0-9_])(?:res://)?(?:scripts|scenes|bridge|tests|tools|docs|prompts|assets|config)/[A-Za-z0-9_./-]+(?:\.[A-Za-z0-9_]+)') | ForEach-Object { $_.Value.Replace('res://','').TrimEnd('.') } | Sort-Object -Unique)
        $refsWithState = @($refs | ForEach-Object { [pscustomobject]@{path=$_;exists=(Test-Path -LiteralPath (Join-Path $root $_))} })
        $claims = @($body -split "`n" | Where-Object { $_ -match '用户|确认|否决|原.*PDF|WAITING_TEST|UNVERIFIED|尚未|未实现|暂缓|停用|关闭' } | Select-Object -First 10)
        $docs += [pscustomobject]@{path=$path;title=if($headings.Count){$headings[0]}else{$file.Name};headings=$headings;first_git_add=$first;last_git_change=$last;changes=$changes;references=$refsWithState;claims=$claims;sha256=$inventory[-1].sha256;lines=$inventory[-1].lines}
    }
    if ($ext -in @('.gd','.py','.ps1')) {
        $lines = $body -split "`n"
        $decls = @()
        for ($i=0; $i -lt $lines.Count; $i++) {
            if ($lines[$i] -match '^\s*(class_name |extends |signal |(?:static )?func |(?:async )?def |class |@export|enum |const .*preload|function )') { $decls += [pscustomobject]@{line=$i+1;declaration=$lines[$i].Trim()} }
        }
        $refs = @([regex]::Matches($body,'res://[^"''\s)]+') | ForEach-Object { $_.Value } | Sort-Object -Unique)
        $symbols += [pscustomobject]@{path=$path;lines=$lines.Count;declarations=$decls;resource_references=$refs}
    }
    if ($ext -eq '.tscn') {
        $lines = $body -split "`n"
        $nodes = @(); $resources = @(); $connections = @(); $animations = @()
        for ($i=0; $i -lt $lines.Count; $i++) {
            $line = $lines[$i]
            if ($line -match '^\[(node|ext_resource|sub_resource|connection)\b') {
                $item = [pscustomobject]@{line=$i+1;declaration=$line}
                switch ($Matches[1]) { 'node' {$nodes += $item}; 'ext_resource' {$resources += $item}; 'connection' {$connections += $item}; 'sub_resource' {if($line -match 'Animation'){$animations += $item}} }
            }
        }
        $scenes += [pscustomobject]@{path=$path;nodes=$nodes;external_resources=$resources;connections=$connections;animations=$animations}
    }
}
SaveJson 'file_inventory.json' $inventory
SaveJson 'document_evidence.json' $docs
SaveJson 'script_symbols.json' $symbols
SaveJson 'scene_structure.json' $scenes
WriteUtf8 (Join-Path $out 'git_history.txt') ((GitRead @('log','--all','--reverse','--date=iso-strict','--format=commit %H%nparents %P%nauthor %an <%ae>%ndate %aI%nsubject %s','--name-status')) -join "`n")
WriteUtf8 (Join-Path $out 'git_refs.txt') ((GitRead @('for-each-ref','--format=%(refname) %(objecttype) %(objectname) %(subject)')) -join "`n")
WriteUtf8 (Join-Path $out 'git_reflog.txt') ((GitRead @('reflog','show','--all','--date=iso-strict','--format=%H %gD %gs')) -join "`n")
WriteUtf8 (Join-Path $out 'project.godot.txt') ([IO.File]::ReadAllText((Join-Path $root 'project.godot')))
$report = @('# 文件盘点证据', '', '排除 .git 对象、.godot 缓存、.venv、__pycache__、node_modules、builds、PROJECT_KNOWLEDGE；保留 ignored logs 与 models 的路径/哈希/大小。二进制不执行或全文解码。', '', '| 路径 | Git | 字节 | 行 | 解释 |','|---|---|---:|---:|---|')
foreach ($f in $inventory) { $report += "| $($f.path) | $(if($f.tracked){'tracked'}else{'ignored/untracked'}) | $($f.bytes) | $($f.lines) | $($f.role) |" }
WriteUtf8 (Join-Path $out 'FILE_INVENTORY.md') ($report -join "`n")
$digest = @()
foreach ($d in $docs) { $digest += "$($d.path)`nTITLE: $($d.title)`nHEADINGS: $($d.headings -join '; ')`nCLAIMS: $($d.claims -join ' ')`n" }
WriteUtf8 (Join-Path $out 'DOCUMENT_DIGEST.txt') ($digest -join "`n")
$inventory | Group-Object extension | Sort-Object Count -Descending | Select-Object Name,Count | Format-Table | Out-String | Write-Output
Write-Output "FILES=$($inventory.Count) DOCS=$($docs.Count) SCRIPTS=$($symbols.Count) SCENES=$($scenes.Count) TRACKED=$($tracked.Count)"
