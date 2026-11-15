$ErrorActionPreference='Stop';$root='C:/KAIXIN/the-dark-bite';$out="$root/PROJECT_KNOWLEDGE/parameters/evidence";$utf8=[Text.UTF8Encoding]::new($false)
$inventory=Get-Content "$root/PROJECT_KNOWLEDGE/evidence/file_inventory.json" -Raw -Encoding UTF8|ConvertFrom-Json
$assets=[Collections.Generic.List[object]]::new()
foreach($asset in $inventory|Where-Object extension -in @('.glb','.wav','.import')){
 $path=Join-Path $root $asset.path
 if($asset.extension -eq '.import'){
  $props=@();$section='';foreach($line in [IO.File]::ReadAllLines($path)){if($line -match '^\[(.+)\]'){$section=$Matches[1]}elseif($line -match '^([^=]+)=(.+)$' -and $Matches[2] -match '^[-.0-9]|^true|^false'){$props+=[pscustomobject]@{section=$section;property=$Matches[1];value=$Matches[2]}}}
  $assets.Add([pscustomobject]@{path=$asset.path;kind='import_settings';properties=$props;classification='J/H/I，导入格式与资源表现，不是伤害数值'});continue
 }
 $stream=[IO.File]::OpenRead($path);$reader=[IO.BinaryReader]::new($stream)
 try{
  if($asset.extension -eq '.wav'){
   $magic=[Text.Encoding]::ASCII.GetString($reader.ReadBytes(4));if($magic -ne 'RIFF'){throw 'Not RIFF'};$null=$reader.ReadUInt32();$null=$reader.ReadBytes(4)
   $channels=0;$rate=0;$byteRate=0;$bits=0;$dataBytes=0
   while($stream.Position+8 -le $stream.Length){$tag=[Text.Encoding]::ASCII.GetString($reader.ReadBytes(4));$len=$reader.ReadUInt32();$next=$stream.Position+$len+($len%2);if($tag -eq 'fmt '){$format=$reader.ReadUInt16();$channels=$reader.ReadUInt16();$rate=$reader.ReadUInt32();$byteRate=$reader.ReadUInt32();$null=$reader.ReadUInt16();$bits=$reader.ReadUInt16()};if($tag -eq 'data'){$dataBytes=$len};$stream.Position=$next}
   $assets.Add([pscustomobject]@{path=$asset.path;kind='wav_header';channels=$channels;sample_rate=$rate;bits=$bits;data_bytes=$dataBytes;seconds=if($byteRate){$dataBytes/$byteRate}else{'UNKNOWN'};physical_validation='UNVERIFIED';classification='J/I，音频资源时基/长度，非手柄实际振感'})
  }else{
   $magic=$reader.ReadUInt32();$version=$reader.ReadUInt32();$null=$reader.ReadUInt32();$len=$reader.ReadUInt32();$null=$reader.ReadUInt32();if($magic -ne 0x46546C67){throw 'Not GLB'};$json=[Text.Encoding]::UTF8.GetString($reader.ReadBytes($len))|ConvertFrom-Json
   $binSize=$reader.ReadUInt32();$null=$reader.ReadUInt32();$binOffset=$stream.Position
   $animations=@()
   foreach($animation in $json.animations){
    if($null -eq $animation){continue};$inputs=@()
    foreach($sampler in $animation.samplers){
     $a=$json.accessors[$sampler.input];$min='UNKNOWN';$max='UNKNOWN'
     if($a.componentType -eq 5126 -and $a.type -eq 'SCALAR' -and $null -ne $a.bufferView){
      $view=$json.bufferViews[$a.bufferView];$offset=$binOffset+[long]$view.byteOffset+[long]$a.byteOffset;$stride=if($view.byteStride){[int]$view.byteStride}else{4};$values=@()
      for($i=0;$i -lt $a.count;$i++){$stream.Position=$offset+$i*$stride;$values+=$reader.ReadSingle()};$stats=$values|Measure-Object -Minimum -Maximum;$min=$stats.Minimum;$max=$stats.Maximum
     }
     $inputs+=[pscustomobject]@{accessor=$sampler.input;count=$a.count;first_time=$min;last_time=$max;unit='s';interpolation=if($sampler.interpolation){$sampler.interpolation}else{'LINEAR（glTF缺省）'};output_accessor=$sampler.output}
    }
    $animations+=[pscustomobject]@{name=$animation.name;samplers=$inputs;target_paths=@($animation.channels|ForEach-Object {$_.target.path}|Sort-Object -Unique);usage='AnimalVisual禁用AnimationPlayer；有关键帧不等于已接玩法动画'}
   }
   $assets.Add([pscustomobject]@{path=$asset.path;kind='glb_animation_metadata';version=$version;animations=$animations;skins=if($null -eq $json.skins){0}else{@($json.skins).Count};classification='H/I，二进制动画关键帧时基/数量；无运行时动画验收'})
  }
 }finally{$reader.Close();$stream.Close()}
}
[IO.File]::WriteAllText("$out/binary_and_import_numeric_summary.json",(ConvertTo-Json -InputObject $assets.ToArray() -Depth 12),$utf8)
Write-Output "BINARY_IMPORT_ASSETS=$($assets.Count)"
