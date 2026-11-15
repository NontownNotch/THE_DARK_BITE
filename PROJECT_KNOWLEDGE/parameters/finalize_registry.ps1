$ErrorActionPreference='Stop';$root='C:/KAIXIN/the-dark-bite';$out="$root/PROJECT_KNOWLEDGE/parameters";$utf8=[Text.UTF8Encoding]::new($false)
$records=[Collections.Generic.List[object]]::new();foreach($item in (ConvertFrom-Json -InputObject ([IO.File]::ReadAllText("$out/PARAMETERS.json")))){$records.Add($item)}
function NewRow($id,$system,$name,$value,$unit,$path,$property,$category,$purpose,$kind='audited_numeric_literal'){
 if($records.parameter_id -contains $id){return}
 $records.Add([pscustomobject][ordered]@{parameter_id=$id;chinese_name=$name;english_name=$property;system=$system;category=$category;purpose=$purpose;official_design_value='UNKNOWN';current_implementation_value=$value;runtime_effective_value='UNVERIFIED';unit=$unit;data_type=if($value -match '^-?\d+$'){'int'}else{'float/复合表达式，见源字段'};default_value=$value;minimum='UNKNOWN';maximum='UNKNOWN';range_scope='UNKNOWN';step='N/A';formula='N/A';calculation_dependencies=@();use_conditions='以来源对象/调用分支为限';affected_modules=@($path);data_source=$kind;file_path=$path;scene_name='N/A';node_path='curated/source-context';script_or_resource_property=$property;source_line='UNKNOWN（上下文定位见来源）';git_commit='296df9b2b67526bdf9a038cf0c8d9099790445b5';last_verified='2026-11-15';history=@([pscustomobject]@{status='UNKNOWN';note='未独立还原叶项历史，查原始numeric_history及文件历史'});design_status='UNKNOWN';implementation_status='IMPLEMENTED';notes=@('文档条目，不被游戏当配置读取');scene_overrides=@();runtime_assignments=@();use_sites=@();formula_ids=@();increase_effect='专用数值须结合使用分支/公式分析，不推断统一效果。';decrease_effect='同上；修改前核对依赖。'})
}
NewRow 'PAR-INPUT-HEAD_POSE-MAX_FACE_YAW' 'input' '可接受面部偏航绝对角上限' '50' 'degree' 'bridge/head_pose.py' 'max_face_yaw' 'J' '头矩阵偏航超限拒绝；与Pitch绝对上限88不同'
NewRow 'PAR-INPUT-HEAD_POSE-CALIBRATION_ANGLE_STD' 'input' '头中立校准角度标准差上限' '2' 'degree' 'bridge/head_pose.py' 'calibration_angle_std' 'J' '头校准样本不稳定则清空，不能仅等计时结束'
NewRow 'PAR-INPUT-HEAD_POSE-MAX_HEAD_FRAME_JUMP' 'input' '相邻头角跳变拒绝门槛' '30' 'degree/新样本' 'bridge/head_pose.py' 'max_head_frame_jump' 'J' '超过跳变门槛清该头部运动通道'
NewRow 'PAR-INPUT-HEAD_POSE-SHOULDER_CALIBRATION_STD' 'input' '肩校准中点和宽度抖动上限' '[0.08,0.12]' '校准肩宽比例' 'bridge/head_pose.py' 'shoulder_calibration_std' 'J' '中心/宽度各自标准差除以中位肩宽，超限重新收集'
NewRow 'PAR-INPUT-HEAD_POSE-SHOULDER_DEADZONE_CAP' 'input' '单侧可用范围的死区上限比例' '0.6' '无量纲' 'bridge/head_pose.py' 'shoulder_deadzone_cap' 'J' '有效死区min(cli_deadzone,limit*.6)；不能只照CLI .12'
NewRow 'PAR-INPUT-TRACKING_GEOMETRY-WIDTH_BOUNDS' 'input' '边缘补救有效校准肩宽范围' '(0.06,0.8)' '归一化画宽' 'bridge/tracking_geometry.py' 'width_bounds' 'J' '严格大于/小于；缺校准宽不允许单肩推算'
NewRow 'PAR-INPUT-TRACKING_GEOMETRY-SPAN_RATIO_BOUNDS' 'input' '单肩补救当前肩宽比许可' '[0.65,1.35]' '校准肩宽倍率' 'bridge/tracking_geometry.py' 'span_ratio_bounds' 'J' '投影双肩跨度必须在该范围，避免画内遮挡续旧速度'
NewRow 'PAR-INPUT-TRACKING_GEOMETRY-INFERRED_AGREEMENT' 'input' '边缘肩点估算最大偏差' '0.2' '校准肩宽比例' 'bridge/tracking_geometry.py' 'inferred_agreement' 'J' '估算点与当前模型边缘投影差不得超过校准肩宽20%'
NewRow 'PAR-INPUT-FACE_RECOVERY-MIN_CROP_SIZE' 'input' '局部重检最小裁剪边长' '32' 'pixel' 'bridge/face_recovery.py' 'min_crop_size' 'J' '过小裁剪不二次检测'
NewRow 'PAR-INPUT-FACE_RECOVERY-MAX_CROP_AREA' 'input' '局部重检最大原图面积比' '0.85' '无量纲' 'bridge/face_recovery.py' 'max_crop_area' 'J' '裁剪接近整图时不重复几乎相同的检测'
# Separate the event table into stable, meaningful leaf parameters.
$profile=($records|Where-Object parameter_id -eq 'PAR-FEEDBACK-FEEDBACK_MANAGER-PROFILES').current_implementation_value
$columns=@('weak_motor','strong_motor','duration','tone_hz','priority');$chinese=@('弱马达幅度','强马达幅度','持续时间','程序音基频','优先级');$units=@('归一化幅度','归一化幅度','s','Hz','序位')
foreach($match in [regex]::Matches($profile,'"([^"]+)":\s*\[([^\]]+)\]')){
 $event=$match.Groups[1].Value;$values=$match.Groups[2].Value -split ','
 for($i=0;$i -lt 5;$i++){
  $id='PAR-FEEDBACK-PROFILE-'+$event.ToUpperInvariant()+'-'+$columns[$i].ToUpperInvariant()
  NewRow $id 'feedback' ($event+'事件：'+$chinese[$i]) $values[$i].Trim() $units[$i] 'scripts/feedback/feedback_manager.gd' ('PROFILES/'+$event+'/'+$columns[$i]) 'I' '语义反馈事件叶项；总倍率/请求强度/优先级门控后才发出，不是设备体感实测' 'constant_dictionary_leaf'
  $p=$records|Where-Object parameter_id -eq $id;$p.formula_ids=@('F-FEEDBACK-EVENT');$p.minimum=if($i -lt 2){'0'}else{'UNKNOWN'};$p.maximum=if($i -lt 2){'1（发送层限制，表本身无Inspector）'}else{'UNKNOWN'}
 }
}
# Sample/format/length of assets and import numeric options are technical records.
$assets=Get-Content "$out/evidence/binary_and_import_numeric_summary.json" -Raw -Encoding UTF8|ConvertFrom-Json
function AssetId($path,$property){$sha=[Security.Cryptography.SHA256]::Create();try{$h=([BitConverter]::ToString($sha.ComputeHash([Text.Encoding]::UTF8.GetBytes($path+'::'+$property)))).Replace('-','').Substring(0,10)}finally{$sha.Dispose()};return 'PAR-ASSET-'+($property -replace '[^A-Za-z0-9_]','_').ToUpperInvariant()+'-'+$h}
foreach($asset in $assets){
 if($asset.kind -eq 'wav_header'){
  foreach($name in @('channels','sample_rate','bits','data_bytes','seconds')){
   $unit=switch($name){'channels'{'声道数'};'sample_rate'{'Hz'};'bits'{'bit'};'data_bytes'{'byte'};default{'s'}}
   NewRow (AssetId $asset.path $name) 'feedback' ([IO.Path]::GetFileName($asset.path)+'：'+$name) ([string]$asset.$name) $unit $asset.path $name 'J' '只读WAV头验证；源数据规格/长度，不是实际震动时长或振幅测量' 'binary_header'
  }
 }elseif($asset.kind -eq 'import_settings'){
  foreach($prop in $asset.properties){NewRow (AssetId $asset.path ($prop.section+'/'+$prop.property)) 'presentation' ('资源导入：'+$prop.property) $prop.value 'N/A/专用编码' $asset.path ($prop.section+'/'+$prop.property) 'J' '源资源导入选项；不把压缩模式、索引和开关作为伤害/难度参数' 'import_setting'}
 }elseif($asset.kind -eq 'glb_animation_metadata'){
  foreach($clip in $asset.animations){
   $last=@($clip.samplers|Where-Object {$_.last_time -is [ValueType]}|ForEach-Object last_time|Measure-Object -Maximum).Maximum
   if($null -ne $last){NewRow (AssetId $asset.path ('animation/'+$clip.name+'/last_key')) 'presentation' ($clip.name+'：最后时间关键帧') ([string]$last) 's' $asset.path ('animation/'+$clip.name+'/last_key') 'H' '从GLB输入accessor实际读取的时间上界；AnimationPlayer当前禁用，不代表已接动作时长' 'binary_animation'}
  }
 }
}
foreach($entry in $records){
 if($entry.source_line -eq 0){$entry.source_line='UNKNOWN（JSON pointer/二进制/复合表达式用属性定位，不伪造行号）'}
 if($entry.data_source -in @('binary_header','binary_animation','import_setting')){$entry.runtime_effective_value='N/A（源资源配置/关键帧元数据；非游戏运行测量）';$entry.implementation_status='VERIFIED';$entry.default_value='N/A（源资源记录；不是脚本默认）';$entry.use_conditions='对应源资源被使用时；Godot导入和Python直接读WAV是不同路径'}
 if($entry.data_source -eq 'json_metadata'){$entry.runtime_effective_value='N/A（源JSON元数据）'}
 if($entry.parameter_id -eq 'PAR-TERRITORY-JAGUAR_TERRITORY_MAP-LAND_SURFACE_HEIGHT'){$entry.unit='m';$entry.category='H';$entry.range_scope='UNKNOWN';$entry.minimum='UNKNOWN';$entry.maximum='UNKNOWN'}
 if($entry.english_name -eq 'jaguar_max_slope'){$entry.unit='升高/水平距离（无量纲）'}
 if($entry.english_name -match '^cli_(deadzone|range_units|neutral_(enter|exit|jitter|drift_speed)|edge_margin|edge_inset|face_visible_fraction|reverse_ratio|shoulder_weight|.*quality|.*tolerance)$'){$entry.unit='归一化比例（具体分母见公式）'}
 if($entry.english_name -eq 'cli_face_retry_size'){$entry.unit='pixel'}
 if($entry.english_name -eq 'cli_hz'){$entry.unit='Hz'}
 if($entry.file_path -match 'haptic_audio|haptic_pcm|haptic_materials' -and $entry.english_name -eq 'RATE'){$entry.chinese_name='音频/材质采样率（来源各自独立）'}
 if($entry.english_name -eq 'BLOCK'){$entry.chinese_name='WASAPI每块采样帧数';$entry.unit='frame'}
 if($entry.english_name -eq 'UPSAMPLE'){$entry.chinese_name='原创材质上采样倍率';$entry.unit='无量纲'}
 if($entry.english_name -eq 'LIMIT'){$entry.chinese_name='PCM软限幅尺度';$entry.unit='归一化幅度'}
 if($entry.english_name -eq 'MAX_SECONDS'){$entry.chinese_name='单次PCM播放最大时长';$entry.unit='s'}
 if($entry.english_name -eq 'LEASE_SECONDS'){$entry.chinese_name='扳机父进程租约';$entry.unit='s'}
 if($entry.english_name -eq 'MAX_PULSE_SECONDS'){$entry.chinese_name='扳机脉冲硬上限';$entry.unit='s'}
 if($entry.english_name -eq 'RESPONSE'){$entry.chinese_name='环境权重走满量程时间';$entry.unit='s'}
 if($entry.english_name -eq 'CONTROL_LEASE'){$entry.chinese_name='环境控制命令租约';$entry.unit='s'}
 if($entry.english_name -eq 'PROFILES'){$entry.chinese_name=if($entry.file_path -match 'materials'){'原创触觉材质滤波/事件复合配方'}else{'语义反馈复合表（叶项有独立ID）'};$entry.unit='复合单位，见字段';$entry.notes+='复合表为源码整体证据，叶项/实例值不能被全局统一替换。'}
}
# Rebind histories and runtime using captured target strings; do not let nested
# property/pipeline expressions stand in for object identity.
$hist=Get-Content "$out/evidence/declaration_history.json" -Raw -Encoding UTF8|ConvertFrom-Json
$sc=Get-Content "$out/evidence/scene_parameter_history.json" -Raw -Encoding UTF8|ConvertFrom-Json
$run=Get-Content "$out/evidence/runtime_samples.json" -Raw -Encoding UTF8|ConvertFrom-Json
foreach($entry in $records){
 $targetPath=[string]$entry.file_path;$targetName=[string]$entry.english_name;$targetId=[string]$entry.parameter_id
 if($entry.node_path -eq 'script'){
  $h=@($hist|Where-Object {$_.path -eq $targetPath -and $_.symbol -eq $targetName});if($h.Count){$entry.history=$h}
  $samples=@($run.rows|Where-Object {$_.script -eq $targetPath -and $_.property -eq $targetName})
  if($targetId -in @('PAR-INPUT-INPUT_GATEWAY-START_LIVE','PAR-INPUT-POSE_RECEIVER-PORT')){$samples=@()}
  if($samples.Count){$entry.runtime_effective_value=@($samples|Select-Object context,value,kind);if($entry.implementation_status -eq 'IMPLEMENTED'){$entry.implementation_status='VERIFIED'}}
 }else{$h=@($sc|Where-Object parameter_id -eq $targetId);if($h.Count){$entry.history=$h}}
}
$forms=Get-Content "$out/FORMULAS.json" -Raw -Encoding UTF8|ConvertFrom-Json
$age=$forms|Where-Object formula_id -eq 'F-INPUT-AGE';$age.expression=$age.expression.Replace('v2/v3_budget=source_max_age_seconds*1000','v2/v3_budget=min(timeout_seconds,source_max_age_seconds)*1000');$age.operations=@($age.expression -split ';')
[IO.File]::WriteAllText("$out/FORMULAS.json",(ConvertTo-Json -InputObject @($forms) -Depth 14),$utf8)
[IO.File]::WriteAllText("$out/PARAMETERS.json",(ConvertTo-Json -InputObject $records.ToArray() -Depth 18),$utf8)
Write-Output "FINAL_REGISTRY=$($records.Count) FORMULAS=$($forms.Count)"
