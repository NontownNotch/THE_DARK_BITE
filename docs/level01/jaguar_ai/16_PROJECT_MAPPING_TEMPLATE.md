# 16 — Jaguar AI 项目映射（J00）

J00历史基线（2026-11-15）；执行J01时用户已在tracker将J00标PASS。当前J01增量见文末，状态WAITING_TEST；下表NEW/缺口为J00当时记录。
REUSE＝可复用接口；MODIFY＝后续需补齐/适配；NEW＝缺少；UNKNOWN＝证据不足。标签不表示本轮修改。
文件路径相对项目根；表中 NodePath 省略 `/root/Main/`；“运行时”节点在 Remote 树中查看。

## 模块与完成情况

| 模块 | 状态 | 真实文件路径 / NodePath | 当前能力 / 信号 | 风险与缺口 |
|---|---|---|---|---|
| Godot 主场景 | REUSE | `project.godot` → `scenes/main.tscn`；根 `Main` 挂 `scripts/core/game_loop.gd` | F5入口；Godot 4.7.2、兼容渲染，短启动成功 | 无独立level01主场景；本轮未修改 |
| 灰盒地形 / 区域 | REUSE | `scenes/level01/terrain.tscn` → `TerrainRoot`；`scenes/level01/cover_dressing.tscn` → `TerrainRoot/Dressing/S03Cover`；`scenes/level01/gameplay_zones.tscn` → `GameplayZones` | 已有岸线、根系、沉木、地标及A–G语义Area | terrain metadata/stage 的“no zones/navigation”为旧注释，实际区域由独立场景实例化；不移动地形 |
| 区域查询 | REUSE | `scripts/level01/gameplay_zones.gd`、`scripts/level01/semantic_zone.gd`；`GameplayZones/MotherProbe` | `get_exposure_at(position)`返回zone_id/cover_multiplier/noise_multiplier/haptic_environment/occluder_mask；`zone_entered(zone_id,actor)`、`zone_exited(zone_id,actor)`、`current_zone_changed(previous,next)` | 点查询与probe重叠统计不同；重叠区域按priority/ID决胜；不是导航分区 |
| Jaguar 场景 / 占位 | MODIFY | **无独立Jaguar .tscn**；已有 `scripts/behavior/jaguar.gd`、`scripts/level01/jaguar_motion.gd`；运行时 `Jaguar`、`Jaguar/PerceptionComponent`、`Jaguar/JaguarMotion` | Main动态创建橙红SphereMesh；REST/NOTICE/INVESTIGATE/CHASE/LOSE_TARGET/SEARCH/RETURN_TO_BANK；`begin_encounter()`、`receive_noise(event)`、`receive_attack(data)`、`advance(delta)`；信号 `strong_encounter_cleared`、`mother_struck` | 是旧遭遇占位，不是本包完整AI；无独立JaguarBrain/TerritoryDirector/SearchController；不得删除或创建第二只 |
| 母体 / 玩家 / 碰撞 | REUSE | `scripts/behavior/mother.gd`、`scripts/behavior/mother_burst.gd`；`MotherPlaceholder`；幼体 `Offspring1Placeholder`、`Offspring2Placeholder` | MeshInstance3D以BoxShape3D查询局部安全；`advance(intent,delta)`、`begin_return(center,radius)`、`clear_motion()`、`distance_to_offspring()` | 不是CharacterBody3D，没有母体CollisionObject层；主场景 `layers=0` 是渲染层。身体查询1.6×0.55×2.8，obstacle_mask=1；不得改控制 |
| NavigationRegion / Agent / waypoint | REUSE | `scripts/level01/waypoint_routes.gd`；运行时 `MotherPlaceholder/Waypoints`（internal child）；terrain路线metadata | 所查主场景/level01场景与脚本中未发现NavigationRegion3D、NavigationAgent3D、NavigationMesh；现用自定义图+扫掠+表面采样；`request_path(from,to,role,allowed)`→`{ok,reason,points}`、`path_reachable()`、`anchor()` | role仅mother/jaguar；耦合母体routes和当前地形；图上连接不等于已验收可达，不另建导航框架 |
| 水域 / 移动模式 | MODIFY | `TerrainRoot/Water/FloodWater_NoCollision`；环境字段在 `semantic_zone.gd` | 水面可视网格y=-0.135；RootWater/OpenWater触觉环境；Jaguar路径按射线采样表面 | 缺水深、LAND/SHALLOW_WATER/SWIM白名单和可激起水花判定；OpenWater默认也用于岸区，不能直接当水花条件 |
| 通用 Perception | REUSE | `scripts/level01/perception_component.gd`；运行时 `EnemyPlaceholder/PerceptionComponent`、`Jaguar/PerceptionComponent` | `observe(observer,target,delta,context)`、`hear_noise(event,position,own_id)`、`reset()`；距离/FOV、体点射线、怀疑阈值、确认宽限、记忆；visible_now/target_confirmed/last_seen_position/last_heard_position/last_known_position | 无语义信号，现为轮询；Jaguar sight_distance=18、mask=5，默认FOV=110；连续确认、水花恢复契约需Jaguar侧适配，避免影响弱敌 |
| NoiseEmitter / NoiseEvent | MODIFY | `scripts/level01/noise_emitter.gd`；运行时 `NoiseEmitter` | `sample(position,speed,attack,delta,multiplier,emitter_id)`；`noise_emitted(event:Dictionary)`；world_position/radius/intensity/kind/emitter_id/timestamp；kind为slow_swim/normal_swim/fast_swim/attack_impact | 无独立NoiseEvent Resource、confidence或event_id；听觉无声音遮挡检查；命中/未中同走attack_impact。后续适配现总线，勿复制 |
| InputGateway | REUSE | `scripts/core/input_gateway.gd`；`InputGateway` | `read_intent()`→side/turn/forward/attack_pressed/source，按分支附加attack_strength/attack_released/motion_paused等；reset_requested/recalibration_requested/motion_interrupted/camera_look_requested(value,enabled,pitch) | start_live=true；F2键盘回退，WASD/Space、方向键观察；无splash_escape；**Q已绑定intent_quick_turn**；现行dash_pressed置false；不得覆盖L2+R2 |
| MediaPipe | REUSE | `scripts/input/pose_receiver.gd`；运行时 `InputGateway/PoseReceiver`；`bridge/pose_bridge.py`、`bridge/tracking_geometry.py`、`bridge/head_pose.py`、`bridge/face_recovery.py` | Python内cv2.VideoCapture + PoseLandmarker，本机UDP127.0.0.1:5055；pose_changed(side,tracking_lost,quality)；预览HTTP5056 | 摄像头实测/追踪质量UNVERIFIED；不修改Python、依赖 |
| DualSense | REUSE | `scripts/input/dualsense_adapter.gd`；运行时 `InputGateway/DualSenseAdapter`；`scripts/input/dualsense_triggers.gd`、`scripts/input/dualsense_pcm.gd`；`bridge/dualsense_usb.py`、`bridge/trigger_bridge.py`、`bridge/haptic_bridge.py` | sample(delta)、request_rumble、update_attack_feedback、request_attack_trigger、request_haptic、request_environment | USB、陀螺、自适应扳机、HD Haptics实机均UNVERIFIED；有输出代码不等于硬件完成 |
| Combat / AttackResolver | REUSE | `scripts/level01/combat_resolver.gd`；运行时 `CombatResolver` | request_attack(grade)、advance(delta,attacker,targets,enabled)；attack_resolved(result)；距离/扇形/遮挡/前摇/冷却/attack_id；receive_attack数据含attacker_id/attack_id/world_position/hit_position/strength/grade | 可复用母体攻击分发；Jaguar受击只退避，无潜行血量；Jaguar→母体仅mother_struck，无伤害量/攻击ID/受击保护协议 |
| Weak Enemy / Tegu / 敌人契约 | REUSE | `scripts/behavior/enemy.gd`、`scripts/behavior/tegu_approach.gd`；`EnemyPlaceholder` | 无EnemyBase继承，使用enemy_id/species_id/faction/active_in_level/receive_attack鸭子接口；弱敌有巡游、避让/重选、撤离、死亡、巢穴攻击 | 信号enemy_started_threatening_nest、enemy_attack_preparing、enemy_attacked_offspring、enemy_evaded、enemy_repositioned、enemy_repelled、enemy_exited_threat_zone、enemy_removed(reason)，另声明weak_threat_resolved/enemy_fled；Main仅killed或放弃且确认出圈后报告解决；弱敌系统不改 |
| LevelDirector | MODIFY | `scripts/level01/level_director.gd` → 运行时 `LevelDirector`；`scripts/ui/objective_ui.gd` → `ObjectiveUI` | phase_changed(old,new,reason)、objective_changed(id,text)、semantic_event(event)、search_encounter_requested；report_offspring_danger、report_weak_threat_resolved(id,method)、report_strong_encounter_cleared | 强敌仅cleared→THREAT_FADING，无killed/bypassed；RETURN/COMPLETE/FAILED仅枚举，当前无完整推进，不宣称已通关 |
| Guardianship / Mother Return | MODIFY | **未发现独立Guardianship文件/节点**；现有 `scripts/core/game_loop.gd` 的_update_pursuit/_on_nest_threat/_finish_cycle及mother.gd.begin_return | GUARD→ALERT→APPROACH→DISENGAGE→RETURN；追杀判断参考弱敌撤离、移动方向、母幼距离；safe=weak_threat_cleared且Jaguar非CHASE | **pursuit_return_enabled=false**，main无覆盖；不是“安全且远离即返巢”；safe仅排除CHASE不足覆盖新强敌；缺excessive pursuit评分/生态升级。本轮只记录差异 |
| Feedback / Audio / Haptics | REUSE | `scripts/feedback/feedback_manager.gd` → 运行时 `FeedbackManager`；`scripts/feedback/water_feedback.gd`、`scripts/feedback/haptic_composer.gd`、`scripts/feedback/haptic_texture.gd` | emit_event(event,strength)、event_reported(event,strength,played)；offspring_warning/water_ripple/attack_weak/attack_strong/threat_fade/return_home；内部AudioStreamPlayer程序合成音；输出经adapter | 无敌人空间化AudioStreamPlayer3D/叫声接入；AI噪声事件不等于可听音效；threat_fade权重已有，Main当前取弱敌threat，强敌结束未完整串联 |
| Debug UI / 相机 | REUSE | `scripts/ui/debug_overlay.gd` → `DebugOverlay`；`scripts/level01/waypoint_debug.gd` → Waypoints下运行时子节点；`scripts/level01/camera_rig.gd` → `CameraRig`；`CameraRig/SpringArm3D`、`MainCamera` | F1总调试、F3区域/遮挡、waypoint调试；J/K/L导演调试、U弱敌撤离；含Jaguar感知/搜索/路径原因 | 新领地用途/锚点/评分调试尚缺；保持相机、按键、材质、灯光 |
| 模型 / 动画占位 | REUSE | `assets/models/animals/black_caiman/black_caiman_placeholder.glb`、`assets/models/animals/tegu/tegu_placeholder.glb`；`scripts/behavior/animal_visual.gd`；母体/弱敌 `VisualRoot/AnimalModel` | GLB JSON核对：黑凯门鳄0动画，Tegu3 clips（Armature ATAC/idle/WALK.002）；animal_visual主动禁用动画播放 | 已查动物资产目录仅黑凯门鳄/Tegu；Jaguar为程序球体，无Jaguar模型/动画；外部素材可用性UNKNOWN，不下载 |
| 完整Jaguar新增模块 | NEW | 当前无对应领地Resource/完整AI模块；不能把GDD模块名写成真实路径 | 缺Territory Memory/Utility、多动作Routine、SplashReaction、StealthCombat及新语义事件 | 后续优先扩展现占位，勿重复共享系统 |

## A–G 实际地图映射

当前TerrainRoot/GameplayZones在Main中无额外变换。X向东、-Z为北；尺寸/边界取语义BoxShape3D，不是实际动物通行范围。地标统一在 `TerrainRoot/Landmarks/`。
**所有体型可达性与游玩路线：UNVERIFIED / WAITING_TEST。**

| ID / 实名 | 语义NodePath；中心(x,y,z)；尺寸(x,y,z) | X/Z边界与地标 | 当前用途 / Jaguar建议用途 | 源码连接证据与限制 |
|---|---|---|---|---|
| A 巢穴 | `GameplayZones/NestZone`；(-0.5,0,5)；(22,5,19) | X[-11.5,10.5] Z[-4.5,14.5]；`A_Nest`同中心 | Neutral，priority40；幼体(-1,.22,4.8)/(0,.22,5.2)；LOW_INTEREST | home_west/home_east/home_g接B/C/G；旧Jaguar幼体中心半径18排除，并非Area精确排除 |
| B 暗渠 | `GameplayZones/RootChannelZone`；(-25,0,-17)；(28,5,36) | X[-39,-11] Z[-35,1]；`B_Reserved`同中心 | CoverZone/RootWater，cover .55/noise .65；次要通道 | b从A西侧→D西侧；b_branch/b_cross/g分支；设计宽3.8，Jaguar已有b_detour，整段通行待确认 |
| C 开阔水道 | `GameplayZones/OpenWaterZone`；(21,0,-17)；(30,5,38) | X[6,36] Z[-36,2]；`C_Reserved`同中心 | ExposureZone，cover1.2/noise1.35；水边观察 | c从A东侧→D东侧，c_branch绕回主路；设计宽7.6/支路4.8；无水深配置 |
| D 沉木交汇 | `GameplayZones/AmbushZone`；(-1,0,-32)；(40,5,14) | X[-21,19] Z[-39,-25]；`D_Reserved`同中心 | CoverZone，cover .75/noise .85；观察/搜索 | 地形 `TerrainRoot/Logs/D_WestFallenTrunk` (-9,.65,-28)、`TerrainRoot/Logs/D_NorthFallenTrunk` (4,.7,-37.5)支持沉木语义；d_join连接b/c两端，e/f往北岸；锚点待确认 |
| E 泥岸 | `GameplayZones/ThreatBankZone`；(-10,1,-50)；(25,8,20) | X[-22.5,2.5] Z[-60,-40]；`E_Mud`(-10,1.8,-53)、`E_WaterApproach`(-10,0,-47) | Neutral；弱敌岸区；建议移动走廊 | e连接D西侧到接近点，ef往F；设计宽7.0/4.4；水域接近点不等于上泥岸，不能把地标直接当安全锚点 |
| F 岩岸 | `GameplayZones/JaguarBankZone`；(24,1.5,-46)；(24,10,22) | X[12,36] Z[-57,-35]；`F_Rock`(27,3,-48) | Neutral；旧Jaguar返岸；CORE/REST/OBSERVATION | f从D东侧→(20,-44)，f_join接ef；jaguar_shore由(28,-48)下岸；anchor(F,jaguar)东偏1并重采样高度，不能直接用原地标Y |
| G 落叶浅水庇护 | `GameplayZones/LeafRefugeZone`；(-27,0,0)；(24,5,14) | X[-39,-15] Z[-7,7]；`G_Shallow`同中心、`G_Reentry`(-17,0,3) | CoverZone，cover .6/noise .6；LOW_INTEREST | g自B(-25,-14)经G至(-6,1)，g_join接home_g；设计宽4.6；尚无Jaguar低兴趣数据 |

源码路线图：A↔B↔D、A↔C↔D、B↔G↔A、D↔E、D↔F、E↔F，另有B/C支路。导航仍按实体碰撞、坡度、端点attachment与allowed回调排除边；不能凭图确认F/E/C/D可达。
实物常用collision_layer=5（第1移动实体层+第3视线遮挡层）、mask=0；区域layer=0/mask=2，MotherProbe layer=2/mask=0；不要与渲染layers混用。
语义体积有重叠及空隙（如D与E的Z范围隔1单位）；区域乘数与设计宽度不证明水域通行或体型净空。

## 差异与 NEED_USER_CONFIRMATION

1. 用户尚未制作本包AI，但项目已有旧Jaguar遭遇挂接；它不是完整领地AI，J02–J10不能标完成。无独立场景；若后续确需抽取，建议 `scenes/level01/jaguar.tscn`（**拟议、当前不存在**），替换Main程序创建须在单独任务明确授权，J00/J01不做。
2. 宏观A–G语义有实物/地标支持，未发现必须改地图的依据。**NEED_USER_CONFIRMATION**：D仍Reserved命名的观察锚点、E可上岸范围、F东肩休息点、G浅水庇护范围、B体型通行及允许游泳区；不得挪灰盒套表。
3. 旧Jaguar的INVESTIGATE结束直接_start_search，无须曾确认母体；声音仅REST时启动notice。与本包Investigate/Search分离和新线索覆盖要求有差异；后续在Jaguar侧适配，不默改共享组件。
4. 现有确认基于怀疑阈值/宽限，尚非完整连续确认/水花恢复协议；无Utility日常巡游、Splash Escape、两次潜行致命命中或DEAD。
5. Mother Return默认关闭；safe只排除CHASE；旧强敌结束是返岸且不可见达到safe_seconds，不是本包绕过条件。LevelDirector未区分killed/bypassed；这些留给对应任务，J00不修复。

## 当前结论与 J01 最小改动

- 已可复用：区域查询/地标、waypoint、感知证据、噪声字典总线、CombatResolver、输入与反馈边界；无需新插件/行为树/导航框架。
- 后续需适配：Jaguar状态/事件；优先Jaguar侧适配现有共享接口。Q冲突、导演/守护差异留给对应任务。
- 后续需新增：Jaguar专属区域Resource（zone_id/role/habitat/observation/nest_avoidance/allowed_movement_modes）及休息/观察/嗅闻/水域检查/搜索锚点；然后才做Utility、水花与潜行战斗。
- UNKNOWN：F/E/C/D实际连通、B狭窄点、锚点净空与陆地/浅水/游泳划分；视觉/音效/摄像头/实体手柄均UNVERIFIED。
- **J01前置为用户确认J00 PASS**。最小范围：Jaguar专属Resource脚本、区域数据.tres、隔离调试/可达性测试场景及其脚本（新路径由J01确定，当前不存在）；测试场景引用现有Main/区域/routes，不改原场景与共享脚本，不写AI决策、不改母体Waypoints、不烘焙NavMesh。
- 如J01必须向F5主流程挂接数据/调试，先明确具体挂接范围；当前建议在隔离测试场景验证。J00未创建任何脚本/场景；接口、Inspector参数变化为0。

## J00 检查与验收

- 根目录命令：`& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --editor --import` → **0**。
- `& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . res://scenes/main.tscn --quit-after 12` → **0**，未见脚本报错。
- import输出证书库读取与用户editor_settings写入失败；启动输出user://logs写入及证书库错误。未改权限/硬件配置；短启动不能证明玩法。Python未改，语法检查不适用；未跑全套测试。
- 文档路径与变更范围最终检查见 `13_HANDOFF_TEMPLATE.md`。验收①原F5不变、②FileSystem人工核对、③A–G实际通行均 **WAITING_TEST**，地图锚点另标NEED_USER_CONFIRMATION；④无玩法修改以Git核对；⑤J01最小范围已列，等待验收。

## 最短 Godot 人工验收（不保存场景）

1. F5原工程，确认灰盒/相机/灯光；F2纯键盘，Enter开始并再次Enter跳过教学；WASD/Space、方向键观察应保持。
2. F1/F3查看区域/遮挡；编辑器选中GameplayZones七个Area的CollisionShape3D，对照上表中心/尺寸，不改值。
3. 对照TerrainRoot/Landmarks和Logs确认A–G，重点B体型通行、D沉木、E接近点/泥岸、F东肩、G浅水；记录不可达点，不改地形。
4. Remote树核对Main/Jaguar、LevelDirector、NoiseEmitter、FeedbackManager；MotherPlaceholder/Waypoints为internal child，必要时启用内部节点显示；Jaguar应仍是旧球体占位。
5. 停止运行，确认本轮仅四份Markdown变化；反馈J00验收结果，PASS后才开始J01。实机硬件仍UNVERIFIED。

## J01 增量映射（当前 WAITING_TEST）

| 模块 | 状态 | 真实路径 / 接入方式 | 当前能力与限制 |
|---|---|---|---|
| 专属区域配置 | REUSE | `scripts/level01/jaguar_territory_zone.gd`；`scenes/level01/jaguar_territory.tscn` 内7个Resource，根节点JaguarTerritory.zones | A/G LOW_INTEREST；F CORE、E/B CORRIDOR、C WATER_EDGE、D OBSERVATION；权重和模式在Inspector可调。semantic_zone_path相对GameplayZones；navigation_region_or_waypoints相对Main。坐标为terrain局部X/Z，Y由原路线采样 |
| 路径适配 | REUSE | `scripts/level01/jaguar_territory_map.gd`；setup注入现有routes/GameplayZones/幼体中心 | 复用原request_path与surface采样，读取现有图的_points/_links和terrain宽度metadata；不写入图。allowed回调约束配置水道/模式/巢穴排除；明确返回ok/reason/points，无瞬移/备选随机点 |
| 可视化 | REUSE | `scripts/level01/jaguar_territory_debug.gd`；JaguarTerritory/TerritoryDebug | F4/Inspector开关；语义体积线框、区域ID/role、锚点类型、可达路径及失败原因。深青蓝可达/安全低兴趣，橙红不可用；不参与决策 |
| 隔离验收场景 | REUSE | `scenes/tests/jaguar_territory_test.tscn`；`scripts/level01/jaguar_territory_test.gd` | F6动态实例化原Main为World，预先关闭live输入并使用临时UDP端口；冻结原逻辑、隐藏角色与UI，独立俯视相机和导航测试球。仅该fixture中如此，原F5不变。1–6为F/E/D/C/B/G，0为C实体障碍；无AI决策 |

配置了17个语义锚点记录（含TRAVEL；同一空间点可承载不同后续动作，非固定巡逻次序）：B2、C3、D3、E2、F6、G1；A无日常锚点但区域完整保留。
F休息点采用原Jaguar岸侧接近位置(28,-48)，E嗅闻采用E_WaterApproach(-10,-47)，均未强行放到岩顶/泥岸实体内部。当前采样中心Y=0.9，**不宣称为可上岩顶/泥岸的陆地动画点**；动作姿态与语义适宜度等待人工确认。

- 地图/权重默认：A=LOW_INTEREST(0,0,1)、B=CORRIDOR(.25,.25,0)、C=WATER_EDGE(.7,.9,0)、D=OBSERVATION(.65,.85,0)、E=CORRIDOR(.8,.6,0)、F=CORE(1,.95,0)、G=LOW_INTEREST(.05,.2,.9)；括号依次habitat/observation/nest_avoidance。
- 移动许可：A/G仅SHALLOW_WATER，C仅SWIM，B/D/E/F为LAND|SHALLOW_WATER|SWIM。g/g_join是配置浅水路径，其余列出的b/c/e/f/ef/分支/连接/岸线/绕根路线配置SWIM。水路许可基于已编写图的中心线与半宽减去身体半径；未配置水面拒绝，不据此声称测量了真实水深。LAND按原surface结果判定，仍受区域许可与原碰撞/坡度检查。
- 连接自动结果：F→E、E→D、D→C、D→B、B→G均可达；所有17个锚点通过区域归属/路径检查。B不是无条件启用：以report.B.ok及实际path_to_zone结果为准，失败时排除，显示原因；A返回no_routine_anchor，G可达但仍低兴趣。
- 回放F→E→D→C→F使用既有JaguarMotion逐步扫掠，检查每步距离与许可范围；C实体阻挡产生空失败路径，不改变球位置；移除障碍恢复。零移动许可、LAND不可代替SWIM、关闭水道及F4开关均覆盖。最终56项/0失败，命令见handoff。
- 正式主流程未实例化新领地；不改变旧Jaguar的感知/行为、母体Waypoints、Main、灰盒/材质/灯光/相机、硬件、弱敌、导演/守护。J02才做Memory/Utility；J01未实现任何目标评分或自动巡游。
- 人工验收仍WAITING_TEST：F5原操作、F6可视化/路径观感/测试球碰撞、岸水锚点适宜度；硬件UNVERIFIED。按当前handoff的5步验证，不再用上面的J00旧流程判断本轮文件数量。
