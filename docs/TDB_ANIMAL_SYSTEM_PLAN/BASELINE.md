# P00 真实工程审计基线

日期：2026-11-17（Asia/Hong_Kong）。范围FULL级只读审计；**P00审计完成（P00.1、P00.2完成）**。P00.2使用Blender有效蒙皮求值和Godot真实物理截面补测；随后用户人工确认视觉与硬件两项，汇总状态为**USER_CONFIRMED**。未实施P01。

人工确认来源：用户2026-11-17明确回复“我已确认这两项，帮我标记这两项已确认”，对应此前视觉/硬件操作清单。此记录为当前占位版本的用户汇总确认；Agent没有执行设备输出或视觉复测，没有逐项设备/触觉记录，不据此生成各硬件能力的独立实测结论。完整玩法/摄像头/性能未单独确认。以下UNVERIFIED描述保留审计当时的自动证据边界，以本段人工确认增量为当前状态。

## 工程与环境

| 项目 | 命令/真实来源与结果 |
|---|---|
| 工程 | `C:/KAIXIN/the-dark-bite/project.godot`存在；入口`res://scenes/main.tscn`；GL Compatibility（含mobile配置），无Autoload/序列化InputMap |
| Git | `feat/models@2cd0bb06f6243c963e9cc886a2ac138a6c3f21b4`；审计前仅`?? docs/TDB_ANIMAL_SYSTEM_PLAN/`，其中21个已有未跟踪文件；没有覆盖/清除用户改动 |
| 所有权 | 普通git被dubious ownership拒绝；使用单次`git -c safe.directory=C:/KAIXIN/the-dark-bite ...`，未改全局配置 |
| 分支 | 工程AGENTS的人类分支管理规则优先于本包隔离分支建议；保留分支，未commit/push/merge/reset/rebase |
| Godot | `C:/Godot/Godot_v4.7.2-stable_win64_console.exe --version`→`4.7.2.stable.official.ed1daf0bf`，退出0；同目录存在非console exe；非.NET Standard构建 |
| Blender | P00.2找到`C:/Program Files/Blender Foundation/Blender 5.3/blender.exe`；`--version`实测5.3.0，build hash `02f0899d78e3`，退出0；此前未发现记录已失效。用户已安装，本任务未下载/安装 |
| 平台 | 本次Windows headless运行；图形显示/GPU性能/USB/摄像头/触觉UNVERIFIED |

读取仅工程AGENTS/AI_HANDOFF、本包合同/STATUS/P00/设计A、B、I、K、指定架构/接口及五系统IMPLEMENTATION、参数README与定向查询。源码沿下述真实调用链扩展到Burst/Motion/Routine/Encounter/Bypass/Receiver/Routes及场景/GLB，未加载其他方案设计章节或扫描整库。

## 冲突裁决

- 原STATUS“只有知识库”失效：真实工程、资产与Godot均存在。
- `PROJECT_KNOWLEDGE/GODOT_ARCHITECTURE.md`、`INTERFACES.md`及MODULE_CATALOG部分旧行仍描述旧Jaguar/J11未接。它们是2026-11-15总览/历史；encounters、flow IMPLEMENTATION顶部J09–J11增量与当前源码相符。
- J09已实现：Actor.receive_attack→StealthHealth；真实resolver单次结果、未确认/侧后/重接近资格，至少两次有效伏击死亡。J10已实现独立Bypass安全路线证明；搜索超时不是结果。J11已实现Integration消费守护快照、请求原Mother返回；Director RETURN→实际到达→COMPLETE已接。
- 旧弱敌`pursuit_return_enabled=false`不等于没有新回归链：Integration独立请求原Mother.begin_return。旧“无两次伏击/COMPLETE未接/J11只是提案”不得再当当前事实。
- 三角色当前仍MeshInstance3D，不是新设计CharacterBody3D；新Motor单写者是迁移目标，不能与旧位移同时运行。
- 两份GLB均有内嵌许可/作者/来源；豹仍程序球体代理。J09/J10/J11“已实现”来自源码与本次实例化，历史41/32/47项测试未在本轮重跑，旧用户PASS/人工WAITING_TEST不改写为本轮通过。

## 真实接口与运行时connect

以下B=`scripts/behavior/`，L=`scripts/level01/`。准确符号/行号与connect全集在本地`logs/agent_workflow/p00/interfaces.log`，来源SHA256在source-hashes.json。

| 模块 / 来源 | 实际签名、数据与所有权 |
|---|---|
| Main `scenes/main.tscn` / `scripts/core/game_loop.gd:44,137` | Node3D；`_ready() -> void`组合子节点；`_physics_process(delta: float) -> void`调度；`reset_loop() -> void`清流程/重建弱敌 |
| Mother `B/mother.gd:85,110,134` | MeshInstance3D；`advance(intent: Dictionary, delta: float) -> bool`仅实际返航到达为true；`clear_motion() -> void`；`begin_return(center: Vector3, radius: float) -> void`；`returning: bool`；`take_chained_attack() -> String` |
| Enemy `B/enemy.gd:212,254` | MeshInstance3D；`receive_attack(hit_data: Dictionary) -> bool`；`advance(offspring: Vector3, delta: float) -> void`；enemy_exited_threat_zone、enemy_removed(reason: String)才给退出/移除证据 |
| AnimalVisual `B/animal_visual.gd:33,52` | @tool Node3D；`_ready() -> void`禁用AnimationPlayer；`_update_placement() -> void`只写VisualRoot；model_scene/model_scale/height_offset/horizontal_offset/yaw_degrees/model_tint |
| CameraRig `L/camera_rig.gd:86,99,144,264` | Node3D；`_attach_camera() -> void`重挂MainCamera至SpringArm；`_receive_look(value: float, enabled: bool, pitch_value: float = 0.0) -> void`；独立物理回调，不写角色根 |
| InputGateway `scripts/core/input_gateway.gd:94` | `read_intent() -> Dictionary`：side/turn/forward/attack_pressed/dash_pressed=false/quick_turn_pressed/source/splash_escape；live可加attack_strength/attack_released；校准motion_paused；失焦字典缺可选字段，必须get默认值 |
| CombatResolver `L/combat_resolver.gd:27,37,51,78` | `reset() -> void`保留attack_id；`request_attack(grade: String = "weak") -> bool`；`advance(delta: float, attacker: Node3D, targets: Array, enabled: bool = true) -> void`；跨前摇阈值仅一次3D距离/正面弧/射线/目标去重结算 |
| 攻击数据/信号 | receive_attack(data: Dictionary)→bool；载荷attack_id/attacker_id/world_position/hit_position/strength/grade；attack_resolved(result: Dictionary)含attack_id/hits/reason/strength/grade。无actor_id/spawn_generation，新字段需单向兼容桥 |
| JaguarActor `L/jaguar_actor.gd:70–149` | MeshInstance3D；`reset_actor() -> void`、`begin_encounter() -> void`、`receive_noise(event: Dictionary) -> void`排队深副本、`receive_attack(data: Dictionary) -> bool`、`receive_splash(origin: Vector3, forward: Vector3, duration: float) -> bool`、`advance(delta: float) -> void`、`guard_context() -> Dictionary`（active/direct/position/state/search_end）、`is_chasing() -> bool` |
| Actor信号 | mother_struck、stealth_hit_received(count: int)、jaguar_killed、strong_encounter_bypassed、semantic_event(event: String)；确认/状态边沿去重 |
| StealthHealth `L/jaguar_stealth_health.gd:17–73` | `setup(owner_actor: Node3D) -> void`、`reset() -> void`、`receive_attack(data: Dictionary) -> bool`、`advance(delta: float) -> bool`；依赖actor._loop.combat的attack_id/_resolved/stage，R保留_last_id |
| MotherReceiver `L/jaguar_mother_receiver.gd:12,16` | top_level Node3D；`advance(delta: float) -> void`；`receive_attack(data: Dictionary) -> bool`；accepted_hit(data: Dictionary)；按attacker_id单调_latest，保护期拒绝也消费ID，无母体HP |
| JaguarIntegration `L/jaguar_integration.gd:18,22,47` | `setup(game: Node3D) -> void`、`reset() -> void`、`advance(delta: float, intent: Dictionary, previous_position: Vector3) -> void`；nest_danger_changed(danger: bool)、excessive_pursuit；不推进豹AI |
| Director `L/level_director.gd:107–156` | `report_weak_threat_resolved(enemy_id: String, method: String) -> bool`；`report_jaguar_killed() -> bool`、`report_strong_encounter_bypassed() -> bool`、`report_mother_return_started() -> bool`、`report_mother_returned() -> bool`；`report_jaguar_search_ended(reason: String) -> void`仅诊断；`advance(delta: float) -> void` |
| NoiseEmitter `L/noise_emitter.gd:22–43` | `current_time() -> float`；`emit_splash(position: Vector3, radius: float, source_id: int) -> Dictionary`；`reset() -> void`保留时钟；`sample(position: Vector3, measured_speed: float, attack: bool, delta: float, noise_multiplier: float = 1.0, emitter_id: int = 0) -> Dictionary`；noise_emitted(event: Dictionary) |
| Feedback `scripts/feedback/feedback_manager.gd:46–147` | `emit_event(event: String, strength: float = 1.0) -> bool`；`update_attack_controls(ready: bool, released: bool = true) -> void`；`update_environment(delta: float, speed: float, full_speed: float, context: Dictionary, allowed: bool = true) -> bool`；`stop(keep_triggers: bool = false) -> void`；event_reported(event: String, strength: float, played: bool)；经DualSenseAdapter输出 |

`GameLoop._ready/_wire_enemy`真实connect：Gateway.reset_requested→reset_loop；recalibration_requested/motion_interrupted→Mother.clear_motion与Feedback.stop；Director.semantic_event→Feedback.emit_event；search_encounter_requested→Actor.begin_encounter；Noise→Actor/Enemy.receive_noise；Combat.attack_resolved→GameLoop._on_attack_resolved；Actor.mother_struck→_on_mother_struck；killed/bypassed→Director各自结果；Enemy.exited/removed→原结果/缓存/移除。CameraRig._ready连接camera_look_requested。Actor._ready把Receiver.accepted_hit转mother_struck，Health/Bypass信号转Actor；Integration.setup接Actor.semantic_event→Feedback。不是tscn静态连线。

## 根位姿写入与单帧顺序

- 母体：Mother.reset_actor/_navigate/_release_corner写position/yaw；MotherBurst.advance经母体扫掠写position/yaw。弱敌：Enemy.reset_actor/_walk写global_position/yaw。豹：Actor.reset_actor写根重置；JaguarMotion.walk扫掠后look_at/global_position；Routine._travel/动作与Encounter接近/攻击转向再写yaw。尚非Motor唯一写入。AnimalVisual只写展示，CameraRig只写镜头。
- Main正常物理帧：read_intent→攻击反馈门控→弱敌advance→Mother.advance→实际位移Noise.sample（推进共享钟）→Splash.advance→Actor.advance→母体Combat.advance→Bypass.advance→缓存/新攻击request→返回到达/旧追杀检测→Integration.advance→警报/区域→Director.advance→Feedback环境。新request通常下帧推进Combat时间。
- INTRO仅禁用Combat后返回；LEARN禁用Combat→Mother→教学统计/环境反馈后返回。
- Actor：共享钟/Receiver跟随母体transform→Perception.observe→Health.advance；没有硬直接管时才Encounter.advance→本帧排队声音→鼻子展示/语义边沿。Encounter先Receiver.advance，干扰则Disruption独占，否则按状态独占Investigation/Routine/Search或豹Combat。新适配器不能再推进一次。
- CameraRig独立_physics_process，Feedback独立_process；无中央tick ID/统一动作时间/AnimationTree。当前命中角色中心，不依赖骨姿。新骨命中需要证明同tick骨姿更新或采用动作轨迹，不能以现有回调顺序充当证明。
- Noise沿用world_position/radius/intensity/kind/emitter_id/timestamp兼容字段及标准化事件快照，实际位移生产，攻击仅接受后发声。保持唯一生产者、同钟、重置单调ID/时钟；不得新旧脚步同时发声。

## 实际GLB、尺度与许可

二进制JSON本地解析，未联网/下载；完整元数据/哈希见`logs/agent_workflow/p00/audit.json`；导入95骨名清单/clip秒数见runtime.json。工程单位按约1m解释，原作者物理单位未实证。

| 资产路径 | 实际内容/生产尺度 | 内嵌作者/许可/来源 |
|---|---|---|
| assets/models/animals/black_caiman/black_caiman_placeholder.glb | 1,508,904 bytes；3节点，0skin/0骨/0clip。导入静态XYZ包络≈3.4043×2.1943×17.9733；Main scale=.4、yaw180°、height=-.7；可见包络≈1.3617×.8777×7.1893 | ograndiosolil；CC-BY-4.0；https://sketchfab.com/3d-models/black-caiman-3981f8c8f0e24821b17d6ae543bf1952 |
| assets/models/animals/tegu/tegu_placeholder.glb | 15,090,672 bytes；110节点，1skin/95 joints；导入95骨（含_rootJoint/Bone_01/eyewink及L/R链）。Armature局部scale100；Main scale=.002、yaw180°、height=-.325、offset(.0069,-.1173)；P00.2有效导入默认姿态XYZ包络≈.9165×.5978×2.4940 | Froggreen；CC-BY-4.0；https://sketchfab.com/3d-models/lizard-2405fa5c4338474ebb646a21aaf81f2d；内部tuatara命名，不证明物种正确 |
| 豹GLB | **MISSING**；Actor运行时生成半径.4的SphereMesh及鼻子，无骨/动画 | 程序代理，无外部豹许可结论 |

蜥原始片段：`Armature|ATAC` 1.6000s、`Armature|idle` 1.6000s、`Armature|WALK.002` 1.6333s（Godot改名WALK_002）；AnimalVisual._ready禁播，未绑定生产动作。无生产AnimationTree/RigMap/AnimalProfile。

元数据明确license=CC-BY-4.0及作者链接，旧“版权字段空”不否定asset.extras.license。外站当前内容/授权链未在线核验，发布条件仍需核对，不把元数据当法务审核。

用户2026-11-17确认：当前模型全部是**占位资产**，鳄/蜥文件及程序豹均不视为最终模型。后续`prompts/P02.md`专门筛选新资产，每物种最多3候选，比较物种准确性/许可/rig与动作/拓扑/修改成本，交付ASSET_MANIFEST与署名；前置P00/P01。P03/P04再处理鳄骨架与动画；本轮未搜索、下载或替换资产。

P00.1的raw mesh AABB在Main得蜥91.609×250.559×66.527，忽略蒙皮绑定，**该数值无效**。Godot headless骨姿烘焙失败保留在旧bake-attempt日志，退出0不算通过。P00.2改用已安装Blender的CPU Armature求值，保留导入器的逆绑定补偿；原始网格不变、没有保存/导出资产。鳄结果与Godot静态包络逐轴相符（误差<.00001），确认坐标转换为Main局部XYZ、yaw180°/scale/offset一致。

| 蜥采样姿态 | Main局部XYZ包络（m，工程尺度） | 有效采样 |
|---|---|---|
| 导入默认姿态（非人为骨骼归零） | .91650×.59777×2.49403 | CPU求值顶点 |
| Armature\|ATAC | 1.02885×.84371×2.81436 | 40个时间点 |
| Armature\|WALK.002 | 1.14611×.61069×2.50874 | 41个时间点 |
| Armature\|idle | .86158×.64331×2.50253 | 40个时间点 |

片段包络为整帧及末端采样的顶点并集，不是连续时间严格最大值。通过直接指定Blender Action及action_slot验证骨骼实际随时间变化，避免仅切NLA mute而未播放的假测量。导入默认姿态不是制作期bind姿态的生物学定义，也不证明Godot启用这些动画后的视觉品质。准确min/max、帧范围、对象矩阵、采样证据见`logs/agent_workflow/p00_2/assets-measured.json`。

## 身体、窄渠、碰撞层

- Main Mesh_mother=Box(1.6,.55,2.8)，Mother._ready将mesh AABB.size写_body_shape，margin=.01/mask1；可见鳄长7.189显著超出逻辑盒2.8，本次只记录。
- Mesh_threat=Box(1,.65,1.2)，Enemy._ready实际Cylinder半径sqrt(1²+1.2²)/2≈.7810、高.65。豹Motion sphere半径.4，Routes另有导航height=.9。
- `terrain.tscn:18913–18933`：mother_query_size=(1.6,.55,2.8)；width_b/b_branch=3.8、c=7.6、c_branch=4.8、g=4.6、e=7、f=6.6、ef=4.4、b_cross=5.2；本次Main实例实读一致。最小**登记水道带宽**3.8，不是根/岩/弯道间实体净空。
- 静态理想直槽：3.8−母体横宽1.6=2.2；旋转盒最大水平投影sqrt(1.6²+2.8²)≈3.225，余≈.575，未扣margin/岸形/障碍。仅几何推导；实际截面/转弯/RETURN补测如下，尾部穿岸视觉仍UNVERIFIED。
- 本次Main CollisionObject layer值:数量=0:7、2:1、5:492、16:39；按位使用层1/2/3/5。CameraRig canopy_layer=16（第5层），camera mask21（1/3/5）；Mother/Enemy/Routes mask1，Combat mask5（1/3）。
- 层4(bit8)、层6–32在**本次生产Main快照**未见占用，可作后续候选，不等于全库/未来spawn未预留。P00不分配新层/改mask。

### P00.2真实碰撞截面与原Mother定向推进

在真实Main隔离内存实例中读取B/B_branch原中心线，排除首尾点，共132+52个位置；沿中心线切向的法线两侧各射12m，mask1，测身体底/中/顶y=.075/.35/.625，合计552个截面。400个截面两边均命中；其余152个至少一边12m内无边界，保留未界定，不把它们当宽24m。测量是采样下界候选，不宣称连续全水道绝对最小值。

| 路线 | 本批最小有限宽度/位置/高度 | 实际碰撞体 |
|---|---|---|
| B | 3.58166m；中心(-15.95,.35,-2.21875)，index23，y=.075 | TerrainRoot/RootChannels/Shore_09_06_162 与 Shore_10_05_176 |
| B_branch | 3.77765m；中心(-22.52949,.35,-4.757751)，index10，y=.075 | TerrainRoot/RootChannels/Shore_09_04_159 与 Shore_10_04_175 |

184处按中心线朝向放置原母体碰撞盒均clear；180°对称姿态也均clear。45°静态姿态B为132/132、B_branch为48/52；不清的位置index9/12/13/14，依次位于(-22.10693,.35,-4.779518)、(-23.3875,.35,-4.71875)、(-23.81885,.35,-4.702339)、(-24.24902,.35,-4.688538)。这是放置限制/迁移风险，不是允许强行旋转穿透的理由，本任务不改行为。

分别选两路线中身体中心高度最窄且原朝向clear的代表点：B index64中心(-25.65061,.35,-17.42114)，该高度宽4.33689；B_branch index48中心(-27.13574,.35,-12.82666)，宽6.06706。原Mother.advance按1/60s依次执行前进2s、停步转45°、停步转180°、begin_return至真实幼体中心，共8项；每步调用原碰撞查询检查，均0重叠帧。返回分别15.70/12.27模拟秒到达，路径reason均reachable: mother。不是完整中心线逐段遍历或人工视觉验收。数据/轨迹见`p00_2/channels-measured.json`，脚本不写生产场景。

## Parameter ID与数值源

唯一文档注册表`PROJECT_KNOWLEDGE/parameters/PARAMETERS.json`实读941项，`FORMULAS.json`39项；不是游戏配置。运行源仍为已有脚本@export/场景覆盖/Resource/状态赋值，无可直接复用的新AnimalProfile。P00不迁移数值、不新增ID、不改变批准状态。

| ID | 实现入口/关系 |
|---|---|
| PAR-PRESENTATION-ANIMAL_VISUAL-MODEL_SCALE | animal_visual默认1，Main .4/.002；场景ID PAR-PRESENTATION-MAIN-MODEL_SCALE-78EEA70E5A/E534D7D139 |
| PAR-PRESENTATION-MAIN-SIZE-2D12A37312 / PAR-PRESENTATION-MAIN-SIZE-85172D6707 | Main母体/弱敌mesh尺寸；F-SCENE-COLLISION，展示缩放不改逻辑体 |
| PAR-WORLD-TERRAIN-METADATA_WIDTH_B-57F3CE3B28 | metadata/width_b=3.8；b_branch独立ID后缀343B594BC1，不做同名替换 |
| PAR-MOTHER-MOTHER-COLLISION_MARGIN / PAR-WORLD-WAYPOINT_ROUTES-JAGUAR_RADIUS | mother.gd=.01 / waypoint_routes.gd=.4 |
| PAR-ENCOUNTERS-JAGUAR_STEALTH_HEALTH-REQUIRED_HITS | 默认2，PROPOSED，运行maxi(2,required_hits)；STAGGER_SECONDS/AMBUSH_ANGLE/ALERT_CHECK_SCALE及F-J09-STEALTH保持；首击Search.check_seconds乘clamp(scale,.1,1)，R恢复setup基准 |
| PAR-FLOW-GAME_LOOP-RETURN_DISTANCE | 默认8，正式UNKNOWN；RETURN_HOME_RADIUS/PURSUIT_SECONDS/PURSUIT_ALIGNMENT等关联；F-J11-GUARD/ATTENTION仍PROPOSED |

4次param_lookup（model_scale/width_b/required_hits/return_distance）均退出0。width_b词法查询混入input width_bounds且Limit截断，随后按目标ID核对注册表，不把截断结果当全量。没有参数变更，跳过repo_changed/impact_check/param_diff/param_validate/docs_sync写入流程；未生成数值DESIGN或重采历史证据。

## 验证、运行入口、局限与下一步

本地ignored证据目录`logs/agent_workflow/p00/`：audit.ps1/probe.gd是可重跑审计工具；audit.json记录精确命令、exit code与耗时；source-hashes.json/interfaces.log记录来源；bake-attempt.log/json保存失败。源码/场景/配置/资产未改，纯审计未整库import；已有缓存的冷导入状态UNVERIFIED。

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File logs/agent_workflow/p00/audit.ps1
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path 'C:/KAIXIN/the-dark-bite' --log-file 'C:/KAIXIN/the-dark-bite/logs/agent_workflow/p00/engine.log' --script 'C:/KAIXIN/the-dark-bite/logs/agent_workflow/p00/probe.gd'
& 'C:/Godot/Godot_v4.7.2-stable_win64.exe' --editor --path 'C:/KAIXIN/the-dark-bite'
```

- 最终audit.ps1退出0；两份GLB JSON、941/39 JSON读取、版本、隔离Main INTRO实例化/采样通过；Godot约.8秒，不是行为回归。探针在add_child前仅内存实例设置start_live=false/pose.port=0、关闭Main物理推进、等待物理帧，无摄像头/HID桥。未修改生产默认UDP协议。
- 最终Godot退出0/P00_AUDIT_OK，仍有系统证书存储ERROR，不能称日志无错误。首次PowerShell ErrorAction=Stop把stderr当终止错误；审计驱动改为记录stderr与真实exit code，未修证书/引擎。蒙皮烘焙失败另计，不因退出0判通过，未反复重试。
- 旧J09/J10/J11受控测试只引用历史日志j09/j10/j11-summary.json。本轮未跑会写既有参数evidence的测试，以免只读审计覆盖历史证据。视觉、完整路线/潜行、设备、自适应扳机/HD Haptics、GPU1080p60均UNVERIFIED。
- Inspector当前关键入口：Main母体/弱敌VisualRoot的scale/offset/yaw；Mother导出运动/碰撞；Jaguar/StealthHealth的required_hits/stagger_seconds/ambush_angle/alert_check_scale；JaguarAttack的2.5/.7/0/2/2.7场景覆盖；GameLoop的return_distance/home_radius/pursuit阈值。均只读，不新增设计值。

**P00.2已完成**：Blender精确路径/版本、有效蒙皮与三片段采样包络、真实碰撞截面、原Mother八项定向推进/返航均已记录。审计验收通过表示已查明现状及局限，不批准占位资产、平衡或视觉效果。

补测入口：`powershell -NoProfile -ExecutionPolicy Bypass -File logs/agent_workflow/p00_2/run.ps1`。精确参数/初次退出码见commands.json，最终Blender调用退出0见blender-final-command.json；Godot物理补测退出0。初次骨基矩阵清零破坏逆绑定，断言退出1；修为保留导入默认姿态，继而修正Action/slot求值；没有游戏修复。最终121个动画时间点、两份GLB求值通过。Blender扩展缓存写入被沙箱拒绝的告警不影响本地导入/求值；Godot证书错误仍保留。未重新运行已通过的物理补测。

人工验收更新：此前所列视觉/硬件汇总项现为USER_CONFIRMED，依据用户回复，非CPU尺寸/物理查询推导。完整敌人/潜行路线、摄像头、性能仍未单独确认；骨架/动画/新资产的最终验收属于后续任务，替换资产后重验受影响部分。此前清单保留为复测入口，不再将已确认的两个汇总项列为待确认。

下一任务需保留read_intent/advance/returning/begin_return、旧receive_attack数据与单调ID、Actor.guard_context/semantic_event、Director双结果和真实返回链、Noise共享钟、Feedback唯一硬件输出。迁移根类型必须适配Main固定节点名/Mother.mesh查询/CameraRig/弱敌模板重建；新Motor不能叠加旧位移。实验场与新接口尚未实现。

本次更新本审计、STATUS、AI_HANDOFF，并同步知识库架构/接口/模块目录及表现/世界IMPLEMENTATION的当前审计事实；未改参数注册表、游戏脚本/场景/资产。P00到此停止，P01未执行。
