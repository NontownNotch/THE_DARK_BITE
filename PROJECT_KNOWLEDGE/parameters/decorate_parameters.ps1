$ErrorActionPreference='Stop'
$root='C:/KAIXIN/the-dark-bite';$out="$root/PROJECT_KNOWLEDGE/parameters";$utf8=[Text.UTF8Encoding]::new($false)
$params=[Collections.Generic.List[object]]::new();foreach($p in (ConvertFrom-Json -InputObject ([IO.File]::ReadAllText("$out/PARAMETERS.json")))){$params.Add($p)}
$names=(Get-Content "$out/annotations.json" -Raw -Encoding UTF8|ConvertFrom-Json).names
$runtime=Get-Content "$out/evidence/runtime_samples.json" -Raw -Encoding UTF8|ConvertFrom-Json
$decl=Get-Content "$out/evidence/declaration_history.json" -Raw -Encoding UTF8|ConvertFrom-Json
$sceneHistory=Get-Content "$out/evidence/scene_parameter_history.json" -Raw -Encoding UTF8|ConvertFrom-Json
$formulas=Get-Content "$out/FORMULAS.json" -Raw -Encoding UTF8|ConvertFrom-Json
$template=$params[0]|ConvertTo-Json -Depth 15
function Extra($id,$sys,$name,$value,$unit,$source,$symbol,$category,$purpose,$formula='N/A'){
 if($params.parameter_id -contains $id){return}
 $p=ConvertFrom-Json -InputObject $template
 $p.parameter_id=$id;$p.system=$sys;$p.chinese_name=$name;$p.english_name=$symbol;$p.purpose=$purpose;$p.current_implementation_value=$value;$p.default_value=$value;$p.runtime_effective_value='UNVERIFIED';$p.unit=$unit;$p.file_path=$source;$p.source_line=0;$p.node_path='curated/source-context';$p.scene_name='N/A';$p.script_or_resource_property=$symbol;$p.category=$category;$p.data_source='audited_numeric_literal';$p.formula=$formula;$p.minimum='UNKNOWN';$p.maximum='UNKNOWN';$p.notes=@('人工按源码调用语义补充的非export数值；不是新增游戏配置');$p.history=@();$p.scene_overrides=@();$p.runtime_assignments=@();$p.use_sites=@();$params.Add($p)
}
Extra 'PAR-INPUT-POSE_RECEIVER-PACKET_BYTES' 'input' '姿态单包字节上限' '1024' 'byte' 'scripts/input/pose_receiver.gd' 'packet_bytes' 'J' '超过上限本包丢弃，限制本机UDP解析工作量'
Extra 'PAR-INPUT-POSE_RECEIVER-PACKETS_PER_FRAME' 'input' '每帧最多接收包数' '64' '包/帧' 'scripts/input/pose_receiver.gd' 'packets_per_frame' 'J' '单帧处理预算，不能把它当发送频率'
Extra 'PAR-INPUT-POSE_RECEIVER-FUTURE_TOLERANCE_MS' 'input' '未来UTC包容差' '5' 'ms' 'scripts/input/pose_receiver.gd' 'future_tolerance_ms' 'J' '发送UTC比本机当前时刻超过5ms则保守丢弃'
Extra 'PAR-WORLD-WAYPOINT_ROUTES-CLEAR_SAMPLE_STEP' 'world' '路径通行采样间距' '0.25' 'm' 'scripts/level01/waypoint_routes.gd' 'clear_sample_step' 'G' '路径细分段长上限，影响地面和碰撞查询密度'
Extra 'PAR-WORLD-WAYPOINT_ROUTES-QUERY_MARGIN' 'world' '路径球体查询边距' '0.015' 'm' 'scripts/level01/waypoint_routes.gd' 'query_margin' 'G' '路径碰撞安全余量；与母体自己的查询边距是不同参数'
Extra 'PAR-ENCOUNTERS-PERCEPTION_COMPONENT-SUSPICION_CAP' 'encounters' '怀疑值上限' '100.0' '怀疑点' 'scripts/level01/perception_component.gd' 'suspicion_cap' 'E' '怀疑值封顶；不是敌人血量'
Extra 'PAR-ENCOUNTERS-NOISE_EMITTER-SWIM_INTENSITIES' 'encounters' '慢中快水声强度档' '[0.25,0.6,1.0]' '归一化强度' 'scripts/level01/noise_emitter.gd' 'swim_intensities' 'E' '影响听觉怀疑增长；水声半径另行配置'
Extra 'PAR-ENCOUNTERS-TEGU_APPROACH-MIN_SAMPLES' 'encounters' '每段风险最少采样数' '1' '次/段' 'scripts/behavior/tegu_approach.gd' 'min_samples' 'E' '采样数ceil后至少1，避免短路段无风险成本'
Extra 'PAR-ENCOUNTERS-ENEMY-COVER_SCORE_MULTIPLIER' 'encounters' '弱敌避让掩体奖励倍数' '2.0' '无量纲' 'scripts/behavior/enemy.gd' 'cover_score_multiplier' 'E' '避让候选有遮挡时额外加evade_distance的2倍'
Extra 'PAR-ENCOUNTERS-ENEMY-TRAVEL_SCORE_PENALTY' 'encounters' '弱敌避让路程成本权重' '0.1' '无量纲' 'scripts/behavior/enemy.gd' 'travel_score_penalty' 'E' '避让评分中减traveled*0.1，偏好不必走太远的安全点'
Extra 'PAR-FEEDBACK-HAPTIC_BRIDGE-PARENT_LEASE' 'feedback' 'PCM父进程失联清理租约' '0.7' 's' 'bridge/haptic_bridge.py' 'parent_lease' 'J' '与环境350ms控制租约不同，heartbeat只能维持父会话'
Extra 'PAR-FEEDBACK-HAPTIC_PCM-LOOP_OVERLAP' 'feedback' '录音循环头尾交叠时长上限' '0.12' 's' 'bridge/haptic_pcm.py' 'loop_overlap' 'J' '交叠采样数取min(round(RATE*.12),len(wav)//4)'
Extra 'PAR-FEEDBACK-HAPTIC_PCM-DC_ALPHA' 'feedback' '录音直流估计系数' '0.0013' '每采样无量纲' 'bridge/haptic_pcm.py' 'dc_alpha' 'J' '部分素材分支消除慢直流；水保真分支的具体路径须读Voice.sample'
Extra 'PAR-INPUT-DUALSENSE_USB-VID_PID' 'input' 'USB目标设备标识' 'VID=0x054c; PID=0x0ce6' 'USB标识' 'bridge/dualsense_usb.py' 'vid_pid' 'J' '限定标准Sony DualSense接口；数值大小不是强度'
Extra 'PAR-INPUT-DUALSENSE_USB-REPORT_BYTES' 'input' 'USB输出报告长度' '48' 'byte' 'bridge/dualsense_usb.py' 'report_bytes' 'J' '只接受匹配的USB游戏手柄输出布局'
Extra 'PAR-PRESENTATION-ENGINE-PHYSICS_TICKS' 'presentation' '引擎物理更新频率' ([string]$runtime.extra.physics_ticks_per_second) 'Hz' 'project.godot' 'physics_ticks_per_second' 'J' 'project.godot未显式覆盖，隔离实际引擎读取到60Hz'
Extra 'PAR-PRESENTATION-ENGINE-CAMERA_FOV' 'presentation' '主镜头启动视场角属性' ([string]$runtime.extra.camera_fov) 'degree（轴由keep_aspect决定）' 'scenes/main.tscn' 'camera_fov' 'I' '场景未显式覆盖此属性，隔离启动读取到75；投影视口还影响实际横纵角宽'
Extra 'PAR-PRESENTATION-ENEMY-COLLISION_RADIUS' 'presentation' '弱敌实际碰撞圆柱半径' ([string]$runtime.extra.enemy_body_radius) 'm' 'scripts/behavior/enemy.gd' 'body_radius' 'H' '由Placeholder网格AABB的水平对角线一半产生，不取蜥蜴视觉模型大小' 'sqrt(size.x^2+size.z^2)*0.5'
Extra 'PAR-PRESENTATION-MOTHER-COLLISION_SIZE' 'presentation' '母体碰撞盒尺寸' ([string]$runtime.extra.mother_body_size) 'm（宽高长）' 'scripts/behavior/mother.gd' 'body_size' 'H' '复制Placeholder Mesh AABB，不随VisualRoot模型缩放改变'
Extra 'PAR-INPUT-ENGINE-GODOT_VERSION' 'input' '目标Godot版本' '4.7.2 Standard' '版本号' 'AGENTS.md' 'godot_version' 'J' '用户固定平台边界；实际运行可执行文件报告4.7.2.stable.official'

$labels=@{mother='母体运动';input='输入与校准';world='地图与导航';encounters='敌人、感知与战斗';flow='关卡与守护';feedback='反馈与音频';presentation='镜头与表现';territory='领地数据'}
foreach($p in $params){
 $symbol=$p.english_name;$path=$p.file_path;$expr=$p.current_implementation_value
 if($p.data_source -ne 'audited_numeric_literal'){
  $name=$names.PSObject.Properties[$symbol]
  $p.chinese_name=if($name){$name.Value}elseif($p.data_source -eq 'scene_property'){'场景属性：'+$symbol}elseif($p.data_source -eq 'json_metadata'){'离线记录字段：'+$symbol}else{'技术常量：'+$symbol}
  $p.purpose=if($name){'配置'+$name.Value+'；适用对象与分支见来源、使用条件和关联公式。'}elseif($p.data_source -eq 'scene_property'){'配置'+$p.node_path+'的'+$symbol+'；位置/形状/光色等归场景，不自动等同玩法平衡。'}elseif($p.data_source -eq 'json_metadata'){'记录音频来源/离线烘焙配方或测量结果；不作为Godot运行时可调配置。'}else{'源码中固定的技术/复合常量；完整表达式和实际使用位置保留，未推断负责人意图。'}
 }
 if($path -match '^assets/haptics/|^scenes/HapticLab'){$p.system='feedback'}
 if($p.data_source -eq 'json_metadata'){$p.category='J';$p.runtime_effective_value='N/A（运行时不读取此JSON元数据）';$p.default_value='N/A（离线记录，不是脚本默认）'}
 if($p.data_source -eq 'project_setting'){$p.category='J'}
 $p.data_type=if($expr -match '^(true|false|True|False)$'){'bool'}elseif($expr -match '^[-+]?\d+$'){'int'}elseif($expr -match '^[-+]?(?:\d+(?:\.\d*)?|\.\d+)([eE][-+]?\d+)?$'){'float'}elseif($expr -match '^([A-Za-z0-9]+)\('){$Matches[1]}elseif($expr -match '^(Vector[234]|Color)\.'){ $Matches[1] }elseif($expr -match '^\{'){'Dictionary（复合）'}elseif($expr -match '^\['){'Array（复合）'}else{'UNKNOWN（表达式类型见源码）'}
 if($p.unit -eq 'UNKNOWN'){
  $p.unit=if($p.data_type -eq 'bool'){'N/A（开关）'}elseif($symbol -match 'mask|layer|allowed_movement_modes|ALL_ACTIONS|LAND|SWIM|SHALLOW_WATER'){'bitmask（位标）'}elseif($symbol -match 'port'){'端口号'}elseif($symbol -match 'degrees_per_second|look_.*rate|look_full_rate|look_speed_degrees|center_speed_degrees|look_pitch_speed_degrees|look_pitch_display_speed|minimum_rate|release_rate'){'degree/s'}elseif($symbol -match 'degrees|minimum_travel|cli_pitch_(range|deadzone)|cli_roll'){'degree'}elseif($symbol -match 'seconds|interval|delay|fade_in|fade_out|crossfade|cli_(smoothing|max_age|lost_seconds|neutral_context_timeout)|^RESPONSE$|CONTROL_LEASE|LEASE_SECONDS|MAX_SECONDS|MAX_PITCH_FRAME_SECONDS'){'s'}elseif($symbol -match 'frequency|pulse_hz|^RATE$|cli_.*hz$'){'Hz'}elseif($symbol -match 'turn_speed'){'rad/s'}elseif($symbol -match 'steering_(response|brake)'){'rad/s²'}elseif($symbol -match 'avoidance_angle|avoidance_turn_limit|burst_turn_step'){'rad'}elseif($symbol -match 'sight_gain|near_gain|decay_rate'){'怀疑点/s'}elseif($symbol -match 'hearing_gain|suspicious_(enter|exit)|investigate_(enter|exit)|confirm_(enter|exit)'){'怀疑点'}elseif($symbol -match 'distance|radius|height|look_ahead|waypoint_tolerance|attachment_distance|jaguar_max_step|collision_margin'){'m（按当前世界坐标约定）'}elseif($symbol -match '(move|return|wander|approach|flee|investigate|chase|corner_release)_speed|slow_speed|fast_speed|minimum.*speed|probe_speed|test_speed'){'m/s'}elseif($symbol -match 'gain|weight|ratio|strength|multiplier|suitability|observation_value|nest_avoidance|roughness|blend|alignment|quality|deadzone|^left$|^right$|^speed$'){'无量纲（含比例/权重/门槛，非全部0–1）'}elseif($symbol -match 'samples|attempts|^BLOCK$'){'计数'}elseif($p.data_type -match 'Vector|Transform'){'混合/世界坐标；分量见源属性语义'}elseif($p.data_type -eq 'Color'){'RGBA分量'}else{'UNKNOWN'}
 }
 if($p.data_type -eq 'bool'){$p.minimum='N/A';$p.maximum='N/A';$p.range_scope='仅true/false'}
 if($p.unit -match 'bitmask'){$p.category='J';$p.minimum='N/A';$p.maximum='N/A';$p.range_scope='按位含义，不能用数值大小推断强弱'}
 if($p.data_source -eq 'scene_property'){
  $p.default_value='UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID）'
  $p.increase_effect='按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。'
  $p.decrease_effect='反向改变对应分量；会间接影响通行、视线或构图，需人工核对。'
 }elseif($p.unit -match 'bitmask|标识|版本|端口'){$p.increase_effect='N/A（编码/选择值，不能按大或小调平衡）';$p.decrease_effect=$p.increase_effect}
 elseif($p.data_type -eq 'bool'){$p.increase_effect='true启用该分支；是否有生产调用见条件。';$p.decrease_effect='false关闭该分支，不等同删除实现。'}
 elseif($symbol -match 'cooldown|interval|recovery|replan|delay|windup|prepare'){$p.increase_effect='相应动作/更新更迟或更少；与其他阶段总时长同时约束。';$p.decrease_effect='更早/更频繁；不保证能绕过其他冷却或释放门槛。'}
 elseif($symbol -match 'memory|search_seconds|investigation_seconds|grace'){$p.increase_effect='信息/阶段保留更久，通常更难及时脱离；仍有分支门控。';$p.decrease_effect='更早忘记/结束；可能降低持续压力。'}
 elseif($symbol -match 'speed|gain|response|acceleration|braking'){$p.increase_effect='相应速度/变化率/幅度更高；须区分控制输入、角色速度和反馈幅度。';$p.decrease_effect='相应变化更慢/更弱；实际结果还受限幅、状态、碰撞约束。'}
 elseif($symbol -match 'distance|radius|fov'){$p.increase_effect='扩大对应查询/到达/影响范围；不同用途对难度可能相反，按公式判断。';$p.decrease_effect='缩小对应范围；可能改变识别、退出证明或可达性。'}
 elseif($symbol -match 'threshold|enter|exit|minimum|maximum|quality|deadzone|alignment'){$p.increase_effect='抬高对应比较门槛；进入/退出和大于/小于判定不能混同。';$p.decrease_effect='降低比较门槛，可能更易触发或更难退出；详见源码条件。'}
 else{$p.increase_effect='对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。';$p.decrease_effect='同上，改变前检查关联模块和边界；不猜测未确认的设计效果。'}
 $p.affected_modules=@($p.file_path)+@($p.use_sites|Where-Object file -ne $p.file_path|ForEach-Object file|Sort-Object -Unique)
 $p.use_conditions=if($p.data_source -eq 'json_metadata'){'离线元数据；旧water_before_fidelity仅对照，不作为当前游戏配置'}elseif($path -match 'HapticLab|haptic_composer|haptic_lab'){'独立触觉实验或显式命令；未实机验证'}elseif($path -match 'jaguar_territory'){'独立J01数据/测试，尚未挂Main；权重还无Utility消费者'}elseif($p.category -eq 'K'){'调试/测试条件，不参与正常平衡'}else{'对应源码分支被调用时；原型启动Main及目标实例上下文见采样/引用'}
 $p.history=if($p.node_path -eq 'script'){@($decl|Where-Object {$_.path -eq $p.file_path -and $_.symbol -eq $symbol})}else{@($sceneHistory|Where-Object parameter_id -eq $p.parameter_id)}
 if(!$p.history.Count){$p.history=@([pscustomobject]@{status='UNKNOWN';note='未取得该属性独立变更链；原始numeric_history、文件Git历史和快照仍保留；未把无记录当从未变更'})}
 $p.formula_ids=@($formulas|Where-Object {$_.parameter_ids -contains $p.parameter_id}|ForEach-Object formula_id)
 $p.calculation_dependencies=@($formulas|Where-Object {$_.parameter_ids -contains $p.parameter_id}|ForEach-Object parameter_ids|Where-Object {$_ -ne $p.parameter_id}|Sort-Object -Unique)
 if($p.formula_ids.Count){$p.formula='关联'+($p.formula_ids -join '、')+'（完整运算/取整/例子见公式注册表及本系统Design数值附录）'}
 $samples=if($p.node_path -eq 'script'){@($runtime.rows|Where-Object {$_.script -eq $p.file_path -and $_.property -eq $symbol})}elseif($p.file_path -eq 'scenes/main.tscn'){@($runtime.rows|Where-Object {$_.property -eq $symbol -and $_.context.EndsWith('/'+$p.node_path)})}else{@()}
 if($p.parameter_id -in @('PAR-INPUT-INPUT_GATEWAY-START_LIVE','PAR-INPUT-POSE_RECEIVER-PORT')){$samples=@();$p.notes+= '采样副本专门关闭live/改UDP临时端口，这两个采样值不得当生产最终值。'}
 if($samples.Count){
  $p.runtime_effective_value=@($samples|Select-Object context,value,kind)
  if($p.implementation_status -eq 'IMPLEMENTED'){$p.implementation_status='VERIFIED'}
  $p.notes+='VERIFIED仅指隔离键盘INTRO阶段的属性读取，不代表动作/USB效果或其他状态最终值。'
 }
 if($p.scene_overrides.Count){$p.notes+='默认值被特定场景实例覆盖，不存在一个适用于所有实例的统一最终值。'}
 if($p.runtime_assignments.Count){$p.notes+='runtime_assignments是同名赋值候选，可能属于不同对象；只有下面文字/采样可作已确认覆盖链，禁止自动套用。'}
 if($p.data_source -eq 'scene_property'){
  $binding=@((Get-Content "$out/evidence/scene_numeric_properties.json" -Raw -Encoding UTF8|ConvertFrom-Json)|Where-Object {$_.file -eq $p.file_path -and $_.node -eq $p.node_path -and $_.property -eq $symbol})
  if($binding.Count -and $binding[0].script){$source=@($params|Where-Object {$_.file_path -eq $binding[0].script -and $_.node_path -eq 'script' -and $_.english_name -eq $symbol});if($source.Count){$p.default_value=$source[0].default_value;$p.notes+='脚本默认来源ID：'+$source[0].parameter_id;$p.implementation_status='OVERRIDDEN'}}
 }
}
# Contexts that have been read and bound by object identity, not name similarity.
$bound=@{
'PAR-ENCOUNTERS-PERCEPTION_COMPONENT-SIGHT_DISTANCE'='Perception默认12；Jaguar._ready将其自己的Perception改18；Tegu实例保持12。'
'PAR-ENCOUNTERS-PERCEPTION_COMPONENT-OCCLUDER_MASK'='Perception默认位标4；旧Jaguar实例改5；Tegu保持4，不影响GameplayZones同名字段。'
'PAR-ENCOUNTERS-NOISE_EMITTER-ATTACK_INTERVAL'='默认0.8；Main.GameLoop._ready明确改noise.attack_interval=0，Combat已做冷却，sample内部max(0.01,interval)仍有效。'
'PAR-FEEDBACK-HAPTIC_TEXTURE-GAIN'='Texture默认.5；WaterFeedback._init创建water=.45、roots=.65；HapticLab还按四个Resource各自覆盖。'
'PAR-FEEDBACK-FEEDBACK_MANAGER-AUDIO_GAIN'='Main默认.18；独立HapticLab._ready改为0，不代表主游戏静音。'
'PAR-MOTHER-MOTHER-MOVE_SPEED'='Main默认3；仅E01感知夹具Z/X/C可改1/3/6；不影响正式Main默认值。'
}
foreach($p in $params){if($bound.ContainsKey($p.parameter_id)){$p.notes+=$bound[$p.parameter_id];$p.implementation_status='OVERRIDDEN'}}
$inactive=@('pitch_deadzone_degrees','pitch_fast_degrees','gait_hysteresis_degrees','walk_speed_ratio','drive_acceleration','drive_deceleration','coast_deceleration','rein_braking','reverse_speed_ratio','reverse_delay_seconds','pitch_sign','stick_deadzone')
foreach($p in $params){
 if(($p.file_path -eq 'scripts/input/dualsense_adapter.gd' -and $p.english_name -in $inactive) -or $p.file_path -eq 'scripts/input/pitch_flick.gd'){$p.use_conditions='保留历史手柄进退/甩动计算；当前Gateway不消费其移动/甩动输出；不是现行头Pitch控制';$p.notes+='未找到永久废弃批准，不标DEPRECATED。'}
 if($p.english_name -in @('safe_threat','fade_seconds') -and @($p.use_sites|Where-Object {$_.file -eq $p.file_path}).Count -eq 0){$p.use_conditions='当前同脚本无消费者；保留导出字段，不应当有效平衡旋钮';$p.implementation_status='PARTIAL'}
 if($p.file_path -match 'jaguar_territory_zone' -and $p.english_name -in @('habitat_suitability','observation_value','nest_avoidance')){$p.use_conditions='J01存储/展示；J02 Utility尚未实现，当前不改变AI选点';$p.implementation_status='PARTIAL'}
 if($p.parameter_id -eq 'PAR-INPUT-POSE_RECEIVER-PORT'){$p.official_design_value='5055';$p.design_status='CONFIRMED';$p.notes+='依据当前用户AGENTS明确本机UDP127.0.0.1:5055；其他阈值不因此确认。'}
 if($p.parameter_id -eq 'PAR-INPUT-ENGINE-GODOT_VERSION'){$p.official_design_value='4.7.2 Standard';$p.design_status='CONFIRMED';$p.runtime_effective_value='4.7.2.stable.official.ed1daf0bf（--version，退出0）';$p.implementation_status='VERIFIED'}
 if($p.parameter_id -match '^PAR-PRESENTATION-(ENGINE|ENEMY-COLLISION|MOTHER-COLLISION)'){$p.runtime_effective_value=$p.current_implementation_value;$p.implementation_status='VERIFIED';$p.notes+='实测范围：隔离键盘INTRO启动；引擎默认值需与显式场景覆盖分开。'}
}
[IO.File]::WriteAllText("$out/PARAMETERS.json",(ConvertTo-Json -InputObject $params.ToArray() -Depth 18),$utf8)
Write-Output "DECORATED=$($params.Count) FORMULAS=$($formulas.Count) SAMPLED_PARAMETER_RECORDS=$(@($params|Where-Object {$_.runtime_effective_value -is [array]}).Count)"
