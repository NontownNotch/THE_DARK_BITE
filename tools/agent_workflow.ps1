<# Read-only registry tools; only docs_sync -Apply writes generated views. PowerShell 5.1+. #>
[CmdletBinding()]
param(
 [Parameter(Mandatory=$true)][ValidateSet('param_lookup','param_diff','param_validate','impact_check','docs_sync','repo_changed')][string]$Action,
 [string[]]$Id=@(), [string]$Query='', [string]$System='',
 [string]$Baseline='HEAD', [string]$Snapshot='', [switch]$Record,
 [switch]$Apply, [int]$Limit=8,
 [ValidateSet('config','local','core')][string]$Scope='local',
 [switch]$TestFailed, [switch]$UnexpectedImpact
)
$ErrorActionPreference='Stop'
$root=Split-Path $PSScriptRoot -Parent
$registry='PROJECT_KNOWLEDGE/parameters/PARAMETERS.json'
$formulas='PROJECT_KNOWLEDGE/parameters/FORMULAS.json'
$utf8=New-Object Text.UTF8Encoding($false)
function ReadJson($path) { $data=ConvertFrom-Json -InputObject ([IO.File]::ReadAllText($path)); foreach($item in $data){$item} }
function Json($value) { ConvertTo-Json -InputObject $value -Depth 80 -Compress }
function Git([string[]]$arguments) {
 $stderrDir=Join-Path $root 'logs/agent_workflow'
 [IO.Directory]::CreateDirectory($stderrDir) | Out-Null
 $stderr=Join-Path $stderrDir ('git-'+[guid]::NewGuid().ToString('N')+'.stderr.log')
 # Windows PowerShell treats native stderr warnings as ErrorRecords. Use the exit code.
 $ErrorActionPreference='Continue'
 $result=& git.exe -c "safe.directory=$($root.Replace('\','/'))" -C $root @arguments 2>$stderr
 $code=$LASTEXITCODE
 $ErrorActionPreference='Stop'
 if($code -ne 0){throw "git failed: $($arguments -join ' ') (exit $code); stderr: $stderr"}
 return $result
}
function LocalPath([string]$relative) {
 $full=[IO.Path]::GetFullPath((Join-Path $root $relative))
 if(!$full.StartsWith($root+[IO.Path]::DirectorySeparatorChar,[StringComparison]::OrdinalIgnoreCase)){throw "Path outside workspace: $relative"}
 return $full
}
function HashFile($relative) {
 $path=LocalPath $relative
 if(!(Test-Path -LiteralPath $path -PathType Leaf)){return 'MISSING'}
 return (Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash
}
function Paths($rows) {
 $list=@($registry,$formulas,'PROJECT_KNOWLEDGE/parameters/render_designs.ps1','tools/agent_workflow.ps1')
 foreach($p in $rows){
  $list+=@($p.file_path)
  $list+=@($p.affected_modules | Where-Object {$_ -match '\.[a-zA-Z0-9]+$'})
  foreach($field in @('scene_overrides','runtime_assignments','use_sites')){
   foreach($site in @($p.$field)){if($site.file){$list+=$site.file}}
  }
 }
 return @($list | Where-Object {$_ -and $_ -notmatch '^(N/A|UNKNOWN)' } | Sort-Object -Unique)
}
function SelectRows($rows) {
 $selected=@($rows)
 if($Id.Count){
  foreach($key in $Id){if($Action -ne 'param_diff' -and !@($rows | Where-Object parameter_id -eq $key).Count){throw "Unknown Parameter ID: $key"}}
  $selected=@($selected | Where-Object {$_.parameter_id -in $Id})
 }
 if($System){$selected=@($selected | Where-Object system -eq $System)}
 if($Query){$selected=@($selected | Where-Object {(Json @($_.parameter_id,$_.chinese_name,$_.english_name,$_.file_path)).IndexOf($Query,[StringComparison]::OrdinalIgnoreCase) -ge 0})}
 return @($selected | Sort-Object parameter_id)
}
function Impact($selected,$rows,$forms) {
 $seen=@{}; $distance=@{}; $edges=@(); $adj=@{}
 foreach($p in $rows){$adj[$p.parameter_id]=@()}
 foreach($p in $rows){foreach($dep in @($p.calculation_dependencies)){
  if($adj.ContainsKey([string]$dep)){
   $adj[$p.parameter_id]+=[string]$dep; $adj[[string]$dep]+=$p.parameter_id
   $edges+=@{from=$p.parameter_id;to=$dep;kind='registry_relation_direction_unknown'}
  }
 }}
 foreach($f in $forms){$members=@($f.parameter_ids | Where-Object {$adj.ContainsKey([string]$_)})
  foreach($key in $members){$adj[$key]+=@($members | Where-Object {$_ -ne $key})}
 }
 $queue=New-Object 'System.Collections.Generic.Queue[string]'
 foreach($p in $selected){$seen[$p.parameter_id]=$true;$distance[$p.parameter_id]=0;$queue.Enqueue($p.parameter_id)}
 while($queue.Count){$key=$queue.Dequeue();foreach($next in @($adj[$key] | Sort-Object -Unique)){
  if(!$seen.ContainsKey($next)){$seen[$next]=$true;$distance[$next]=$distance[$key]+1;$queue.Enqueue($next)}
 }}
 $related=@($rows | Where-Object {$seen.ContainsKey($_.parameter_id)})
 $relatedForms=@($forms | Where-Object {@($_.parameter_ids | Where-Object {$seen.ContainsKey($_)}).Count})
 return @{parameters=@($related.parameter_id | Sort-Object);direct=@($distance.Keys | Where-Object {$distance[$_] -eq 1} | Sort-Object);
  indirect=@($distance.Keys | Where-Object {$distance[$_] -gt 1} | Sort-Object); systems=@($related.system | Sort-Object -Unique);
  formulas=@($relatedForms.formula_id | Sort-Object);files=@(Paths $related);edges=@($edges | Where-Object {$seen.ContainsKey($_.from)});
  scope='Conservative review graph, not proven runtime causality. Formula co-inputs are review candidates. Lexical sites require object-identity review; unregistered dependencies remain UNKNOWN.'}
}
function ValidateRows($selected,$rows,$forms) {
 $errors=@();$warnings=@();$checks=@()
 foreach($group in @($rows | Group-Object parameter_id | Where-Object Count -gt 1)){$errors+="Duplicate ID: $($group.Name)"}
 $known=@{};foreach($p in $rows){$known[$p.parameter_id]=$true}
 $knownForms=@{};foreach($f in $forms){
  if($knownForms.ContainsKey($f.formula_id)){$errors+="Duplicate formula: $($f.formula_id)"};$knownForms[$f.formula_id]=$true
 }
 foreach($p in $selected){
  foreach($field in @('parameter_id','system','file_path','node_path','script_or_resource_property','default_value','current_implementation_value','official_design_value','git_commit','design_status','implementation_status')){
   if($null -eq $p.$field -or [string]$p.$field -eq ''){$errors+="$($p.parameter_id): missing $field"}
  }
  foreach($dep in @($p.calculation_dependencies)){if(!$known.ContainsKey([string]$dep)){$errors+="$($p.parameter_id): dangling dependency $dep"}}
  foreach($fid in @($p.formula_ids)){if(!$knownForms.ContainsKey([string]$fid)){$errors+="$($p.parameter_id): dangling formula $fid"}}
  if($p.design_status -ne 'CONFIRMED'){$warnings+="$($p.parameter_id): design $($p.design_status); approval not inferred"}
  $status='UNVERIFIED';$observed=$null
  $path=LocalPath $p.file_path
  if(!(Test-Path -LiteralPath $path -PathType Leaf)){
   if($p.data_source -eq 'historical_tree_only'){$status='HISTORICAL_ONLY'}else{$errors+="$($p.parameter_id): source missing"}
  } elseif($p.file_path -match '\.gd$' -and $p.node_path -eq 'script'){
   # Only an unambiguous, single-line scalar declaration can be checked statically.
   $symbol=[regex]::Escape([string]$p.script_or_resource_property)
   $matchesFound=@([regex]::Matches([IO.File]::ReadAllText($path),"(?m)^\s*(?:@export[^\r\n]*?\s+)?(?:var|const)\s+$symbol\s*(?::\s*\w+\s*)?(?::=|=)\s*([^\r\n#]+)"))
   if($matchesFound.Count -eq 1){
    $literal=$matchesFound[0].Groups[1].Value.Trim()
    if($literal -match '^(?:-?\d+(?:\.\d+)?(?:[eE][+-]?\d+)?|true|false)$'){
     $observed=$literal;$status='STATIC_DEFAULT_ONLY'
     if(!((Scalar $literal) -ceq (Scalar $p.default_value))){$errors+="$($p.parameter_id): default drift ($($p.default_value) -> $literal)"}
    }
   }
  }
  if($status -eq 'UNVERIFIED'){$warnings+="$($p.parameter_id): static extractor unsupported; inspect source/context"}
  $number=0.0
  if([double]::TryParse([string]$p.current_implementation_value,[Globalization.NumberStyles]::Float,[Globalization.CultureInfo]::InvariantCulture,[ref]$number)){
   foreach($bound in @('minimum','maximum')){
    $n=0.0
    if([double]::TryParse([string]$p.$bound,[Globalization.NumberStyles]::Float,[Globalization.CultureInfo]::InvariantCulture,[ref]$n)){
     if(($bound -eq 'minimum' -and $number -lt $n) -or ($bound -eq 'maximum' -and $number -gt $n)){
      $warnings+="$($p.parameter_id): outside documented $bound ($n), range_scope=$($p.range_scope); not assumed runtime enforcement"
     }
    }
   }
  }
  $checks+=@{id=$p.parameter_id;status=$status;observed_default=$observed;runtime='UNVERIFIED';range_scope=$p.range_scope}
 }
 $selectedIds=@($selected.parameter_id)
 foreach($f in $forms){if(@($f.parameter_ids | Where-Object {$_ -in $selectedIds}).Count){
  foreach($key in @($f.parameter_ids)){if(!$known.ContainsKey($key)){$errors+="$($f.formula_id): dangling parameter $key"}}
  foreach($field in @('expression','operations','rounding','limits','use_conditions','example','sources')){if(!$f.$field){$errors+="$($f.formula_id): missing $field"}}
  $warnings+="$($f.formula_id): formula semantics/order/units/clamps require targeted source review; not executed"
 }}
 return @{errors=$errors;warnings=$warnings;checks=$checks;runtime='UNVERIFIED'}
}
function Scalar($value){
 $n=0.0
 if([double]::TryParse([string]$value,[Globalization.NumberStyles]::Float,[Globalization.CultureInfo]::InvariantCulture,[ref]$n)){return $n.ToString('R',[Globalization.CultureInfo]::InvariantCulture)}
 return [string]$value
}
function Tier($selected,$impact,$validation){
 if($Scope -eq 'core' -or $TestFailed -or $UnexpectedImpact -or @($validation.errors).Count -or @($validation.warnings | Where-Object {$_ -match 'outside documented|static extractor unsupported'}).Count -or @($selected | Where-Object {$_.design_status -ne 'CONFIRMED'}).Count -or @($impact.systems).Count -gt 1){return 'FULL'}
 if($Scope -eq 'config' -and $selected.Count -eq 1 -and !@($impact.direct).Count -and !@($validation.warnings).Count){return 'FAST'}
 return 'STANDARD'
}
try {
 $rows=@(ReadJson (Join-Path $root $registry));$forms=@(ReadJson (Join-Path $root $formulas))
 $selected=@(SelectRows $rows)
 if(!$selected.Count -and $Action -ne 'param_diff'){throw 'No matching parameters'}
 if($Action -in @('impact_check','docs_sync') -and !$Id.Count -and !$System -and !$Query){throw 'Explicit -Id, -System or -Query required'}
 $report=@{action=$Action;selected=$selected.Count;read_only=($Action -ne 'docs_sync' -or !$Apply)}
 $exit=0
 switch($Action){
 'param_lookup' {
  $report.items=@($selected | ForEach-Object {$_ | Select-Object parameter_id,system,file_path,node_path,script_or_resource_property,default_value,scene_overrides,current_implementation_value,official_design_value,calculation_dependencies,formula_ids,design_status,implementation_status,runtime_effective_value,last_verified,git_commit})
 }
 'param_diff' {
  if($Snapshot){$old=@((ReadJson (LocalPath $Snapshot)).parameters)}else{$parsed=ConvertFrom-Json -InputObject ((Git @('show',"${Baseline}:$registry")) -join "`n");$old=@($parsed)}
  $before=@{};foreach($p in $old){$before[$p.parameter_id]=$p};$after=@{};foreach($p in $rows){$after[$p.parameter_id]=$p}
  $keys=@($before.Keys)+@($after.Keys) | Sort-Object -Unique
  foreach($key in $Id){if($key -notin $keys){throw "Unknown Parameter ID in both versions: $key"}}
  $changes=@()
  foreach($key in $keys){$a=$before[$key];$b=$after[$key]
   if($Id.Count -and $key -notin $Id){continue}
   $candidate=if($b){$b}else{$a}
   if($System -and $candidate.system -ne $System){continue}
   if($Query -and (Json $candidate).IndexOf($Query,[StringComparison]::OrdinalIgnoreCase) -lt 0){continue}
   if((Json $a) -cne (Json $b)){
    $fields=@();if($a -and $b){foreach($field in $b.PSObject.Properties.Name){if((Json $a.$field) -cne (Json $b.$field)){$fields+=@{field=$field;before=$a.$field;after=$b.$field}}}}
    $changes+=@{id=$key;kind=$(if(!$a){'added'}elseif(!$b){'removed'}else{'modified'});fields=$fields;before=$(if(!$b){$a}else{$null});after=$(if(!$a){$b}else{$null})}
   }
  };$report.changes=$changes;$report.baseline=$Baseline;$report.snapshot=$Snapshot
 }
 'param_validate' {$report.validation=ValidateRows $selected $rows $forms;if($report.validation.errors.Count){$exit=2}}
 'impact_check' {
  $report.impact=Impact $selected $rows $forms;$report.validation=ValidateRows $selected $rows $forms
  $report.tier=Tier $selected $report.impact $report.validation
  if($report.validation.errors.Count){$exit=2}
 }
 'repo_changed' {
  $paths=@(Paths $selected);$changes=@()
  if($Snapshot){$saved=ReadJson (LocalPath $Snapshot)
   foreach($path in $paths){$previous=$saved.hashes.PSObject.Properties[$path];$now=HashFile $path
    if(!$previous -or $previous.Value -cne $now){$changes+=@{file=$path;before=$(if($previous){$previous.Value}else{'NOT_IN_SNAPSHOT'});after=$now}}
   };$report.baseline=$saved.git_commit
  }else{
   $report.baseline=(Git @('rev-parse',"${Baseline}^{commit}")) -join ''
   $changed=@(Git @('diff','--name-only','--no-renames',$Baseline,'--'))+@(Git @('ls-files','--others','--exclude-standard'))
   $changes=@($changed | Sort-Object -Unique | Where-Object {$_ -in $paths} | ForEach-Object {@{file=$_;status='CHANGED_RECHECK'}})
  }
  $report.changes=$changes;$report.scope='Registered source/use/override/module paths only; new unregistered dependencies UNKNOWN'
  if($Record){
   $hashes=@{};foreach($path in $paths){$hashes[$path]=HashFile $path}
   $snapshotPath="logs/agent_workflow/snapshot-$([guid]::NewGuid().ToString('N')).json"
   [IO.Directory]::CreateDirectory((Join-Path $root 'logs/agent_workflow')) | Out-Null
   $saved=@{git_commit=((Git @('rev-parse','HEAD')) -join '');hashes=$hashes;parameters=$rows;validation='UNVERIFIED: fingerprint snapshot, not test evidence';utc=[DateTime]::UtcNow.ToString('o')}
   [IO.File]::WriteAllText((LocalPath $snapshotPath),(Json $saved),$utf8);$report.snapshot=$snapshotPath
  }
 }
 'docs_sync' {
  $impact=Impact $selected $rows $forms;$report.systems=@($impact.systems);$report.planned_files=@('PROJECT_KNOWLEDGE/parameters/INDEX.md')+@($impact.systems | ForEach-Object {"PROJECT_KNOWLEDGE/systems/$_/DESIGN.md"})
  $report.applied=$false
  if($Apply){
   $v=ValidateRows $selected $rows $forms
   $report.validation=$v
   if($v.errors.Count){throw "Validation errors; docs_sync blocked. Run param_validate."}
   $report.renderer=@(& (Join-Path $root 'PROJECT_KNOWLEDGE/parameters/render_designs.ps1') -Systems $impact.systems)
   $report.applied=$true
  }
 }
 }
 $logDir=Join-Path $root 'logs/agent_workflow';[IO.Directory]::CreateDirectory($logDir) | Out-Null
 $log=Join-Path $logDir "$Action-$([guid]::NewGuid().ToString('N')).json"
 [IO.File]::WriteAllText($log,(Json $report),$utf8)
 $summary=@{action=$Action;selected=$selected.Count;log=$log;exit_code=$exit}
 if($report.ContainsKey('items')){$summary.items=@($report.items | Select-Object -First ([Math]::Max(1,$Limit)))}
 if($report.ContainsKey('changes')){
  $summary.change_count=@($report.changes).Count
  if($Action -eq 'param_diff'){
   $summary.changes=@($report.changes | Select-Object -First ([Math]::Max(1,$Limit)) | ForEach-Object {
    @{id=$_.id;kind=$_.kind;fields=@($_.fields | ForEach-Object {$_.field});values=@($_.fields | Where-Object {$_.field -in @('default_value','current_implementation_value','official_design_value','design_status')} | Select-Object field,before,after)}
   })
  }else{$summary.changes=@($report.changes | Select-Object -First ([Math]::Max(1,$Limit)))}
 }
 if($report.ContainsKey('validation')){$summary.errors=@($report.validation.errors).Count;$summary.warnings=@($report.validation.warnings).Count}
 foreach($key in @('tier','systems','planned_files','applied','snapshot','baseline')){if($report.ContainsKey($key)){$summary[$key]=$report[$key]}}
 if($report.ContainsKey('impact')){$summary.direct_count=@($report.impact.direct).Count;$summary.indirect_count=@($report.impact.indirect).Count;$summary.systems=$report.impact.systems}
 Json $summary
 exit $exit
} catch {
 Json @{action=$Action;error=$_.Exception.Message;exit_code=2}
 exit 2
}
