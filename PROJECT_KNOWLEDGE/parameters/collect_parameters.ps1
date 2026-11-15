$ErrorActionPreference='Stop'
$root='C:/KAIXIN/the-dark-bite'
$out=Join-Path $root 'PROJECT_KNOWLEDGE/parameters'
New-Item -ItemType Directory -Force -Path "$out/evidence" | Out-Null
$utf8=[Text.UTF8Encoding]::new($false)
function Save($name,$data){[IO.File]::WriteAllText("$out/$name",(ConvertTo-Json -InputObject $data -Depth 16),$utf8)}
function Plain($s){return [regex]::Replace(($s -split '#',2)[0],'"(?:\\.|[^"\\])*"|''[^'']*''','""')}
function IsNumber($s){return (Plain $s) -match '(?<![A-Za-z_0-9])(?:-?\d+(?:\.\d*)?|\.\d+)(?:[eE][+-]?\d+)?(?![A-Za-z_0-9])|\b(true|false|INF|NAN)\b|Vector[234]\.ZERO|Color\.(WHITE|BLACK)'}
function SystemOf($path){
 switch -Regex ($path){
 'core/input_gateway|scripts/input|bridge/(pose_bridge|head_pose|tracking_geometry|face_recovery)' {return 'input'}
 'behavior/mother' {return 'mother'}
 'feedback|bridge/(haptic|trigger|dualsense)|scenes/HapticLab' {return 'feedback'}
 'jaguar_territory' {return 'territory'}
 'camera_rig|animal_visual|scripts/ui/(objective|debug)|scenes/main' {return 'presentation'}
 'core/game_loop|level_director' {return 'flow'}
 'enemy|tegu|behavior/jaguar|perception_component|noise_emitter|combat_resolver|jaguar_motion|scenes/tests/perception' {return 'encounters'}
 default {return 'world'}
 }
}
function Category($path,$symbol,$system){
 if($path -match 'tests/|experiments/|logs/|_test.gd|_debug.gd' -or $symbol -match 'overview|debug_|probe_speed'){return 'K'}
 if($symbol -match 'mask|layer|port|quality|timeout|interval|calibr|buffer|lease|rate|samples' -and $system -in @('input','feedback')){return 'J'}
 if($system -eq 'presentation'){return 'I'}
 if($system -eq 'mother'){return 'G'}
 if($path -match 'combat_resolver' -or $symbol -match 'attack_|hit_react|weak_strength|strong_strength'){return 'C'}
 if($system -in @('encounters','territory')){return 'E'}
 if($system -eq 'flow'){return 'A'}
 if($system -eq 'world'){return 'H'}
 return 'J'
}
function StableId($system,$file,$section,$property){
 $stem=[IO.Path]::GetFileNameWithoutExtension($file).ToUpperInvariant()
 $key=($property -replace '[^A-Za-z0-9_]','_').ToUpperInvariant()
 if($section -eq 'script'){return "PAR-$($system.ToUpperInvariant())-$stem-$key"}
 $sha=[Security.Cryptography.SHA256]::Create();try{$hash=([BitConverter]::ToString($sha.ComputeHash([Text.Encoding]::UTF8.GetBytes("${file}::${section}::${property}")))).Replace('-','').Substring(0,10)}finally{$sha.Dispose()}
 return "PAR-$($system.ToUpperInvariant())-$stem-$key-$hash"
}
$script:registry=[Collections.Generic.List[object]]::new()
function Register($path,$section,$symbol,$expr,$line,$kind,$annotation,$extra){
 $system=SystemOf $path
 $min='UNKNOWN';$max='UNKNOWN';$step='N/A'
 if($annotation -match '@export_range\(([^)]+)\)'){$parts=$Matches[1]-split ',';if($parts.Count -ge 2){$min=$parts[0].Trim();$max=$parts[1].Trim();if($parts.Count -ge 3){$step=$parts[2].Trim()}}}
 $script:registry.Add([pscustomobject][ordered]@{
 parameter_id=(StableId $system $path $section $symbol);chinese_name='UNKNOWN（待语义补注）';english_name=$symbol;system=$system;category=(Category $path $symbol $system);purpose='UNKNOWN';official_design_value='UNKNOWN';current_implementation_value=$expr;runtime_effective_value='UNVERIFIED';unit='UNKNOWN';data_type='UNKNOWN';default_value=$expr;minimum=$min;maximum=$max;range_scope=if($min -eq 'UNKNOWN'){'UNKNOWN'}else{'Inspector编辑提示；不等于代码强制约束'};step=$step;formula='N/A（直接配置；使用公式另见关联）';calculation_dependencies=@();use_conditions='UNKNOWN';affected_modules=@();data_source=$kind;file_path=$path;scene_name=if($path -match '\.tscn$'){[IO.Path]::GetFileNameWithoutExtension($path)}else{'N/A'};node_path=$section;script_or_resource_property=$symbol;source_line=$line;git_commit='296df9b2b67526bdf9a038cf0c8d9099790445b5';last_verified='2026-11-15';history=@();design_status='UNKNOWN';implementation_status='IMPLEMENTED';notes=@($annotation,$extra);scene_overrides=@();runtime_assignments=@();use_sites=@();formula_ids=@();increase_effect='UNKNOWN';decrease_effect='UNKNOWN'
 })
}
$inventory=Get-Content (Join-Path $root 'PROJECT_KNOWLEDGE/evidence/file_inventory.json') -Raw -Encoding UTF8|ConvertFrom-Json
$coverage=[Collections.Generic.List[object]]::new();$sceneProps=[Collections.Generic.List[object]]::new()
$numeric=[IO.StreamWriter]::new("$out/evidence/numeric_occurrences.jsonl",$false,$utf8)
$docNumbers=[IO.StreamWriter]::new("$out/evidence/document_numbers.jsonl",$false,$utf8)
try{
 foreach($f in $inventory){
  if(!$f.text){continue}
  $path=$f.path;$lines=[IO.File]::ReadAllLines((Join-Path $root $path));$hits=0
  for($i=0;$i -lt $lines.Count;$i++){
   if(IsNumber $lines[$i]){
    $entry=[pscustomobject]@{path=$path;line=$i+1;text=$lines[$i];scope=if($path -match '^tests/|^experiments/|^logs/|_test.gd'){'test/debug/history'}else{'source'}}
    if($path -match '\.md$'){$docNumbers.WriteLine((ConvertTo-Json -InputObject $entry -Compress))}else{$numeric.WriteLine((ConvertTo-Json -InputObject $entry -Compress))};$hits++
   }
  }
  $coverage.Add([pscustomobject]@{path=$path;lines=$lines.Count;numeric_lines=$hits;sha256=$f.sha256;handling=if($path -match '\.md$'){'historical/document claims only'}else{'numeric source evidence'}})
  if($path -match '^(scripts/.+\.gd|bridge/.+\.py)$'){
   for($i=0;$i -lt $lines.Count;$i++){
    $line=$lines[$i];$symbol='';$annotation='';$expr='';$kind=''
    if($line -match '^(?<annotation>@export[^\r\n]*?)?\s*(?<kind>var|const)\s+(?<name>[A-Za-z_][A-Za-z_0-9]*)(?:\s*:\s*[^=]+?)?\s*(?::=|=)\s*(?<value>.+)$'){
     $symbol=$Matches.name;$expr=$Matches.value;$annotation=$Matches.annotation;$kind=$Matches.kind
     if($kind -eq 'var' -and !$annotation){continue}
    }elseif($path -match '\.py$' -and $line -match '^(?<name>[A-Z][A-Z_0-9]+)\s*=\s*(?<value>.+)$'){$symbol=$Matches.name;$expr=$Matches.value;$kind='python_constant'}
    if(!$symbol){continue}
    $start=$i
    if($expr.Trim() -in @('{','[')){
     $close=if($expr.Trim() -eq '{'){'}'}else{']'}
     while($i+1 -lt $lines.Count){$i++;$expr+="`n"+$lines[$i];if($lines[$i].Trim() -eq $close){break}}
    }
    $expr=(($expr -split ' #',2)[0]).Trim().TrimEnd(':')
    if(IsNumber $expr){Register $path 'script' $symbol $expr ($start+1) $kind $annotation ''}
   }
  }
  if($path -match '\.tscn$'){
   $ext=@{};$section='';$scriptPath='';$props=@();$sections=[Collections.Generic.List[object]]::new()
   for($i=0;$i -lt $lines.Count;$i++){
    $line=$lines[$i]
    if($line -match '^\[ext_resource.*path="([^"]+)".*id="([^"]+)"'){$ext[$Matches[2]]=$Matches[1].Replace('res://','')}
    if($line -match '^\[(node|sub_resource)\b'){
     if($section){$sections.Add([pscustomobject]@{section=$section;script=$scriptPath;properties=@($props)})}
     $section=$line;$scriptPath='';$props=@()
    }elseif($section -and $line -match '^(?<property>[^=]+?)\s*=\s*(?<value>.+)$'){
     $p=$Matches.property.Trim();$e=$Matches.value.Trim()
     if($p -eq 'script' -and $e -match 'ExtResource\("([^"]+)"\)'){$scriptPath=$ext[$Matches[1]]}
     if((IsNumber $e) -and $p -ne 'script'){$props+= [pscustomobject]@{property=$p;value=$e;line=$i+1}}
    }
   }
   if($section){$sections.Add([pscustomobject]@{section=$section;script=$scriptPath;properties=@($props)})}
   foreach($s in $sections){
    $node=$s.section
    if($node -match '^\[node.*name="([^"]+)"'){$name=$Matches[1];$parent='';if($node -match 'parent="([^"]+)"'){$parent=$Matches[1]};$node=if($parent -and $parent -ne '.'){$parent+'/'+$name}else{$name}}
    elseif($node -match 'id="([^"]+)"'){$node='SubResource/'+$Matches[1]}
    foreach($p in $s.properties){
     $sceneProps.Add([pscustomobject]@{file=$path;node=$node;script=$s.script;property=$p.property;expression=$p.value;line=$p.line})
     if($path -notmatch 'terrain.tscn|cover_dressing.tscn' -or $p.property -match '^metadata/'){
      Register $path $node $p.property $p.value $p.line 'scene_property' '' '场景表达式；不是脚本默认值。场景坐标/颜色等不当平衡旋钮。'
     }
    }
   }
  }
  if($path -eq 'project.godot'){
   $section='';for($i=0;$i -lt $lines.Count;$i++){
    if($lines[$i] -match '^\[(.+)\]'){$section=$Matches[1]}
    if($lines[$i] -match '^([^;=]+)=(.+)$'){$name=$Matches[1];$expr=$Matches[2];if(IsNumber $expr){Register $path ('ProjectSettings/'+$section) $name $expr ($i+1) 'project_setting' '' '技术配置，不是平衡数值'}}
   }
  }
  if($path -match '\.json$'){
   $data=ConvertFrom-Json -InputObject ([IO.File]::ReadAllText((Join-Path $root $path)))
   function WalkJson($item,$pointer){
    if($item -is [bool] -or $item -is [ValueType]){Register $path ('json'+$pointer) $pointer ([string]$item) 0 'json_metadata' '' 'JSON pointer定位；烘焙/来源元数据，不是游戏运行配置';return}
    if($null -eq $item -or $item -is [string]){return}
    if($item -is [System.Collections.IList]){for($j=0;$j -lt $item.Count;$j++){WalkJson $item[$j] ($pointer+'/'+$j)};return}
    foreach($property in $item.PSObject.Properties){WalkJson $property.Value ($pointer+'/'+$property.Name)}
   }
   WalkJson $data ''
  }
 }
}finally{$numeric.Close();$docNumbers.Close()}
# Python CLI defaults declared in tuple lists, not only explicit add_argument lines.
$pose=[IO.File]::ReadAllLines((Join-Path $root 'bridge/pose_bridge.py'))
for($i=0;$i -lt [Math]::Min(70,$pose.Count);$i++){
 $line=$pose[$i]
 foreach($m in [regex]::Matches($line,"\('(?<name>[a-z][a-z-]+)',\s*(?<value>[-.0-9]+)\)")){Register 'bridge/pose_bridge.py' 'script' ('cli_'+$m.Groups['name'].Value.Replace('-','_')) $m.Groups['value'].Value ($i+1) 'python_cli_default' '' '命令行可覆盖；范围校验见源码'}
 if($line -match "add_argument\('(?<name>--[a-z-]+)'.*default=(?<value>[-.0-9]+|True|False)[,)Q]"){
  Register 'bridge/pose_bridge.py' 'script' ('cli_'+$Matches.name.TrimStart('-').Replace('-','_')) $Matches.value ($i+1) 'python_cli_default' '' '命令行可覆盖'
 }
}
# Link each export to its actual serialized overrides and same-symbol source uses.
foreach($p in $script:registry){
 if($p.node_path -ne 'script'){continue}
 $p.scene_overrides=@($sceneProps | Where-Object {$_.script -eq $p.file_path -and $_.property -eq $p.english_name})
 if($p.scene_overrides.Count){$p.implementation_status='OVERRIDDEN'}
 $sym=[regex]::Escape($p.english_name)
 $uses=@();$writes=@()
 foreach($source in ($inventory | Where-Object {$_.path -match '^(scripts|bridge)/' -and $_.extension -in @('.gd','.py')})){
  $sourceLines=[IO.File]::ReadAllLines((Join-Path $root $source.path))
  for($i=0;$i -lt $sourceLines.Count;$i++){
   if($sourceLines[$i] -match "\b$sym\b"){
    if($source.path -eq $p.file_path -and $i+1 -eq $p.source_line){continue}
    $uses += [pscustomobject]@{file=$source.path;line=$i+1;text=$sourceLines[$i].Trim();binding='symbol-match candidate; object identity not assumed'}
    if($sourceLines[$i] -match "\.$sym\s*=(?!=)"){$writes += $uses[-1]}
   }
  }
 }
 $p.use_sites=$uses;$p.runtime_assignments=$writes
}
Save 'PARAMETERS.json' $script:registry.ToArray()
Save 'evidence/scene_numeric_properties.json' $sceneProps.ToArray()
Save 'evidence/source_coverage.json' $coverage.ToArray()
$families=@($sceneProps | Group-Object file,property | ForEach-Object {[pscustomobject]@{family=$_.Name;count=$_.Count;examples=@($_.Group|Select-Object -First 3)}})
Save 'evidence/scene_numeric_families.json' $families
Write-Output "PARAMETERS=$($script:registry.Count) SCENE_NUMERIC_PROPERTIES=$($sceneProps.Count) TEXT_FILES_SCANNED=$($coverage.Count)"
