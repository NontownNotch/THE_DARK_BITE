# Isolated regression fixtures in ignored logs; no game or registry writes.
$ErrorActionPreference='Stop'
$root=Split-Path $PSScriptRoot -Parent
$fixture=Join-Path $root ('logs/agent_workflow/fixture-'+[guid]::NewGuid().ToString('N'))
$utf8=New-Object Text.UTF8Encoding($false)
foreach($dir in @('tools','PROJECT_KNOWLEDGE/parameters','scripts','logs/agent_workflow')){[IO.Directory]::CreateDirectory((Join-Path $fixture $dir)) | Out-Null}
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'agent_workflow.ps1') -Destination (Join-Path $fixture 'tools/agent_workflow.ps1')
Copy-Item -LiteralPath (Join-Path $root 'PROJECT_KNOWLEDGE/parameters/render_designs.ps1') -Destination (Join-Path $fixture 'PROJECT_KNOWLEDGE/parameters/render_designs.ps1')
function Save($relative,$data){[IO.File]::WriteAllText((Join-Path $fixture $relative),(ConvertTo-Json -InputObject $data -Depth 60),$utf8)}
function TextFile($relative,$text){[IO.File]::WriteAllText((Join-Path $fixture $relative),$text,$utf8)}
$script:assertions=0
function Check($ok,$message){if(!$ok){throw "FAIL: $message"};$script:assertions++}
function Run($arguments,$expected=0){
 $output=& powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $fixture 'tools/agent_workflow.ps1') @arguments
 $code=$LASTEXITCODE
 Check ($code -eq $expected) "exit=$code expected=$expected ($arguments)"
 return ConvertFrom-Json -InputObject ($output -join "`n")
}
$p=[pscustomobject]@{parameter_id='PAR-A';system='mother';category='G';file_path='scripts/sample.gd';node_path='script';script_or_resource_property='speed';default_value='3.0';current_implementation_value='3.0';official_design_value='3.0';git_commit='fixture';design_status='CONFIRMED';implementation_status='IMPLEMENTED';calculation_dependencies=@();formula_ids=@();scene_overrides=@();runtime_assignments=@();use_sites=@();affected_modules=@();minimum='0';maximum='10';range_scope='Inspector only';data_source='var'}
Save 'PROJECT_KNOWLEDGE/parameters/PARAMETERS.json' @($p)
Save 'PROJECT_KNOWLEDGE/parameters/FORMULAS.json' @()
TextFile 'scripts/sample.gd' "extends Node`n@export var speed: float = 3.0`n"
try {
 $r=Run @('-Action','param_lookup','-Id','PAR-A');Check ($r.items[0].default_value -eq '3.0') 'lookup scalar'
 $r=Run @('-Action','param_lookup','-Id','UNKNOWN') 2
 $r=Run @('-Action','impact_check','-Id','PAR-A','-Scope','config');Check ($r.tier -eq 'FAST') 'confirmed isolated config FAST'
 $r=Run @('-Action','impact_check','-Id','PAR-A','-TestFailed');Check ($r.tier -eq 'FULL') 'failure upgrades'
 $p.design_status='UNKNOWN';Save 'PROJECT_KNOWLEDGE/parameters/PARAMETERS.json' @($p)
 $r=Run @('-Action','impact_check','-Id','PAR-A','-Scope','config');Check ($r.tier -eq 'FULL') 'unknown design upgrades'
 $p.design_status='CONFIRMED'
 Save 'baseline.json' @{parameters=@($p);git_commit='fixture';hashes=@{'scripts/sample.gd'=(Get-FileHash (Join-Path $fixture 'scripts/sample.gd')).Hash}}
 $p.current_implementation_value='4.0';Save 'PROJECT_KNOWLEDGE/parameters/PARAMETERS.json' @($p)
 $r=Run @('-Action','param_diff','-Snapshot','baseline.json');Check ($r.change_count -eq 1) 'diff detects value change'
 $detail=Get-Content -LiteralPath $r.log -Raw | ConvertFrom-Json
 Check ($detail.changes[0].fields[0].before -eq '3.0' -and $detail.changes[0].fields[0].after -eq '4.0') 'diff before/after'
 Save 'PROJECT_KNOWLEDGE/parameters/PARAMETERS.json' @()
 $r=Run @('-Action','param_diff','-Snapshot','baseline.json','-Id','PAR-A');Check ($r.changes[0].kind -eq 'removed') 'removed ID query uses both versions'
 Save 'PROJECT_KNOWLEDGE/parameters/PARAMETERS.json' @($p)
 TextFile 'scripts/sample.gd' "extends Node`n@export var speed: float = 5.0`n"
 $r=Run @('-Action','param_validate','-Id','PAR-A') 2;Check ($r.errors -gt 0) 'source drift rejected'
 $r=Run @('-Action','repo_changed','-Snapshot','baseline.json');Check (@($r.changes | Where-Object file -eq 'scripts/sample.gd').Count -eq 1) 'hash detects source drift'
 TextFile 'scripts/sample.gd' "extends Node`n@export var speed: float = clampf(5.0, 0.0, 10.0)`n"
 $r=Run @('-Action','param_validate');$detail=Get-Content -LiteralPath $r.log -Raw | ConvertFrom-Json
 Check ($detail.validation.checks[0].status -eq 'UNVERIFIED') 'expression never pretends verified'
 $p.calculation_dependencies=@('MISSING');Save 'PROJECT_KNOWLEDGE/parameters/PARAMETERS.json' @($p)
 $r=Run @('-Action','param_validate') 2;Check ($r.errors -gt 0) 'dangling reference rejected'
 TextFile 'scripts/sample.gd' "extends Node`n@export var speed: float = 3.0`n"
 $p.current_implementation_value='3.0';$p.calculation_dependencies=@('PAR-B')
 $b=$p.PSObject.Copy();$b.parameter_id='PAR-B';$b.calculation_dependencies=@('PAR-C')
 $c=$p.PSObject.Copy();$c.parameter_id='PAR-C';$c.system='feedback';$c.calculation_dependencies=@()
 Save 'PROJECT_KNOWLEDGE/parameters/PARAMETERS.json' @($p,$b,$c)
 $r=Run @('-Action','impact_check','-Id','PAR-A');Check ($r.direct_count -eq 1 -and $r.indirect_count -eq 1 -and $r.tier -eq 'FULL') 'transitive cross-system graph'
 foreach($system in @('input','mother','world','encounters','flow','feedback','presentation','territory')){
  [IO.Directory]::CreateDirectory((Join-Path $fixture "PROJECT_KNOWLEDGE/systems/$system")) | Out-Null
  TextFile "PROJECT_KNOWLEDGE/systems/$system/DESIGN.md" "MANUAL PREFIX`n<!-- PARAMETER_REGISTRY_GENERATED_BEGIN -->`nOLD`n<!-- PARAMETER_REGISTRY_GENERATED_END -->`nMANUAL SUFFIX`n"
 }
 $path=Join-Path $fixture 'PROJECT_KNOWLEDGE/systems/mother/DESIGN.md';$original=Get-FileHash $path
 $r=Run @('-Action','docs_sync','-Id','PAR-A');Check (!$r.applied -and (Get-FileHash $path).Hash -eq $original.Hash) 'preview is read only'
 $unrelated=Get-FileHash (Join-Path $fixture 'PROJECT_KNOWLEDGE/systems/input/DESIGN.md')
 $r=Run @('-Action','docs_sync','-Id','PAR-A','-Apply');$rendered=[IO.File]::ReadAllText($path)
 Check ($r.applied -and $rendered.Contains('MANUAL PREFIX') -and $rendered.Contains('MANUAL SUFFIX')) 'render preserves manual prefix/suffix'
 Check ((Get-FileHash (Join-Path $fixture 'PROJECT_KNOWLEDGE/systems/input/DESIGN.md')).Hash -eq $unrelated.Hash) 'unrelated view untouched'
 $hash=(Get-FileHash $path).Hash;$r=Run @('-Action','docs_sync','-Id','PAR-A','-Apply');Check ((Get-FileHash $path).Hash -eq $hash) 'render idempotent'
 Save 'PROJECT_KNOWLEDGE/parameters/PARAMETERS.json' @($p,$p)
 $r=Run @('-Action','param_validate') 2;Check ($r.errors -gt 0) 'duplicate IDs rejected'
 $result=@{passed=$script:assertions;failed=0;fixture=$fixture;scope='isolated tools only; game/runtime/hardware UNVERIFIED'}
 Save 'logs/agent_workflow/test_result.json' $result
 $result | ConvertTo-Json -Compress
 exit 0
}catch{
 $result=@{passed=$script:assertions;failed=1;error=$_.Exception.Message;fixture=$fixture};Save 'logs/agent_workflow/test_result.json' $result
 $result | ConvertTo-Json -Compress
 exit 1
}
