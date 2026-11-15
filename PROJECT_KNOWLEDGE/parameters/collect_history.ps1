$ErrorActionPreference='Stop'
$root='C:/KAIXIN/the-dark-bite'
$out="$root/PROJECT_KNOWLEDGE/parameters/evidence"
$utf8=[Text.UTF8Encoding]::new($false)
function GitRead([string[]]$a){$r=& git -c safe.directory=C:/KAIXIN/the-dark-bite -c core.quotepath=false @a;if($LASTEXITCODE){throw "Git failed $a"};return $r}
$lines=@(GitRead @('log','--all','--reverse','--format=NUM_COMMIT %H|%aI|%s','--no-ext-diff','--no-textconv','--unified=0','--patch','--','scripts','scenes','bridge','tools','tests','experiments','docs','prompts','README.md','AGENTS.md','project.godot','assets/haptics/*.json'))
$writer=[IO.StreamWriter]::new("$out/numeric_history.jsonl",$false,$utf8)
$decl=[Collections.Generic.List[object]]::new();$commit='';$date='';$subject='';$path='';$hunk='';$count=0
try{foreach($line in $lines){
 if($line -match '^NUM_COMMIT ([a-f0-9]+)\|([^|]+)\|(.+)$'){$commit=$Matches[1];$date=$Matches[2];$subject=$Matches[3];continue}
 if($line -match '^\+\+\+ b/(.+)$'){$path=$Matches[1];continue}
 if($line -match '^@@'){$hunk=$line;continue}
 if($line -match '^[+-][^+-]' -and $line -match '\d|\btrue\b|\bfalse\b'){
  $entry=[pscustomobject]@{commit=$commit;date=$date;subject=$subject;path=$path;hunk=$hunk;operation=$line.Substring(0,1);text=$line.Substring(1);meaning='raw numeric diff; not approval'}
  $writer.WriteLine((ConvertTo-Json -InputObject $entry -Compress));$count++
  if($line -match '^[+-](?:@export[^\r\n]*?\s+)?(?:var|const)\s+([A-Za-z_][A-Za-z_0-9]*)(?:\s*:\s*[^=]+?)?\s*(?::=|=)\s*(.+)$'){
   $decl.Add([pscustomobject]@{commit=$commit;date=$date;subject=$subject;path=$path;symbol=$Matches[1];operation=$line.Substring(0,1);expression=$Matches[2]})
  }
 }
}}finally{$writer.Close()}
[IO.File]::WriteAllText("$out/declaration_history.json",(ConvertTo-Json -InputObject $decl.ToArray() -Depth 6),$utf8)
# Parse whole historical scenes, so an equal property name on another node is
# never treated as an override of this node's parameter.
$registry=ConvertFrom-Json -InputObject ([IO.File]::ReadAllText("$root/PROJECT_KNOWLEDGE/parameters/PARAMETERS.json"))
$sceneHistory=[Collections.Generic.List[object]]::new()
foreach($group in ($registry|Where-Object data_source -eq 'scene_property'|Group-Object file_path)){
 $targets=@{};foreach($p in $group.Group){$targets[$p.node_path+'::'+$p.english_name]=$p.parameter_id}
 $last=@{};$hashes=@(GitRead @('log','--all','--reverse','--format=%H|%aI','--',$group.Name))
 foreach($h in $hashes){
  $parts=$h -split '\|';$text=@(GitRead @('show',($parts[0]+':'+$group.Name)));$node=''
  foreach($line in $text){
   if($line -match '^\[node.*name="([^"]+)"'){$name=$Matches[1];$parent='';if($line -match 'parent="([^"]+)"'){$parent=$Matches[1]};$node=if($parent -and $parent -ne '.'){$parent+'/'+$name}else{$name}}
   elseif($line -match '^\[sub_resource.*id="([^"]+)"'){$node='SubResource/'+$Matches[1]}
   elseif($line -match '^\['){$node=''}
   elseif($node -and $line -match '^([^=]+?)\s*=\s*(.+)$'){
    $key=$node+'::'+$Matches[1].Trim();$value=$Matches[2].Trim()
    if($targets.ContainsKey($key) -and (!$last.ContainsKey($key) -or $last[$key] -ne $value)){
     $sceneHistory.Add([pscustomobject]@{parameter_id=$targets[$key];commit=$parts[0];date=$parts[1];before=if($last.ContainsKey($key)){$last[$key]}else{'UNKNOWN（此前同节点同属性无显式记录）'};after=$value;scope='exact scene/node/property; rename continuity not inferred'})
     $last[$key]=$value
    }
   }
  }
 }
}
[IO.File]::WriteAllText("$out/scene_parameter_history.json",(ConvertTo-Json -InputObject $sceneHistory.ToArray() -Depth 6),$utf8)
Write-Output "HISTORIC_NUMERIC_LINES=$count DECLARATION_CHANGES=$($decl.Count) EXACT_SCENE_CHANGES=$($sceneHistory.Count)"
