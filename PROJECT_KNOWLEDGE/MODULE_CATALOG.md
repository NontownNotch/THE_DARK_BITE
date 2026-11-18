# 游戏系统与真实模块清单

2026-11-18 P07.2完成实施及自动验收。`water_probe.gd`在碰撞后发布最终状态，`bank_transition.gd`进行整身落脚验证，`water_motor.gd`求解浮游和上岸。`water_lab.gd`给母体装配P06骨动画与足部支撑。结果71水陆、63合同、77动画检查全通过，人工画面与设备UNVERIFIED。

2026-11-18 P07.1 PARTIAL：`animal_water_lab.tscn`独立显式WaterVolume、胸腹盆WaterProbe、WaterSettings、WaterMotor与BankTransition提案器；P05/P06入口及Main不改。56/58水陆检查通过、原合同63通过；低顶Bank重复进入与坡岸未触发Bank仍失败，两轮修复后停止。三物种仅分段游泳代理，真实骨动画/足IK和视觉UNVERIFIED；下一补批仍P07，不启动P08。接口见world IMPLEMENTATION，完整失败见logs/agent_workflow/p07。

2026-11-18 P06.2：animation_context.gd负责局部控制/潜浮和双向Bank SIM阶段；local_pose_graph.gd生成实例颈头/下颌pose；Graph低姿态Low子树、左右伤mask和Loader缺片兼容rest回退补齐。34新+94回归通过；P06.1用户确认，新画面待验。豹/蜥完整映射按原计划P09/P10；不实施水物理/抓捕。详见presentation DESIGN/IMPLEMENTATION及p06_remaining日志。

2026-11-18 P06蓄力/跃起修订：`surface_head_alignment.gd`仅转颈头对准校准嘴尖水线，原body/back/tail高度不改；`action_motion.gd`按同钟Profile采样锁向/身份化轨迹，Actor互斥调Motor新动作/下落入口，Motor唯一写根。P06新profile与2片v11仅实验启用，Space自动蓄力突咬/水中跃起；原P04/生产/短咬兼容路径保持。29新项+27运动/63合同/40动作/25姿态通过，含派生源资源只读；GPU/伤害/真实水体/硬件未验。接口见world IMPLEMENTATION，设计见world/presentation DESIGN，完整证据p06_attack日志。

2026-11-18 P06最新修订：Lab.apply_walk_policy仅Ground常规步行限0.7m/s，原Motor及其他状态速度保持；AdaptiveGait校平前后肢连接平面并按动画头尾轴平滑水平水面姿态；AnimationDriver对游泳速度/转向权重渐进。P06 turn_L/R派生v10六骨连续曲率，原P04与其余P06片段不变。25姿态+35反馈+40动作通过；SIM水面是无碰撞的展示片，非P07。当前视觉/全周期网格/GPU/硬件待验，详见STATUS/presentation DESIGN最新段落。

2026-11-18 P06用户反馈：`adaptive_gait.gd`在Tree后只校正四肢支撑并提供同钟动态步幅/步频，不写根；`perspective_preview_camera.gd`隔离透视控制；AnimationSet支持可选base_set/metadata_overrides，P06独立派生五片v7、P04共享资源/旧资产不改。35定向+40动作回归通过；平地前进支撑验证，组合视觉/完整地形/硬件未验收。详见presentation DESIGN当前修订与STATUS。

2026-11-18 P06.1：新增独立`animal_animation_lab.tscn`双母体入口；`skeletal_animation_driver.gd`独占Tree参数、`animation_graph.gd`创建每实例图、`animation_clip_loader.gd`复用P04骨静止姿态修正、`action_clock.gd`推进身份化诊断marker。AnimalActor仅可选prepare钩子，P05代理驱动不走新分支。40动画/63合同/27运动通过，整体P06 PARTIAL；足相位/Look/Jaw/其他物种及人工组合视觉待补，水仅SIM，无伤害/硬件或生产迁移。

2026-11-18验收更新：用户明确将P05记为通过，当前P05为COMPLETE/USER_CONFIRMED（含P05.1/.2/.3）；以下WAITING_MANUAL为旧交接历史。汇总验收不新增逐设备/触觉/GPU独立实测或正式数值批准；未自动执行P06/P14。

2026-11-18 P05.3当前：实验LocalAvoidance直接继承M05 Mother，使用原advance/steer/navigate/bypass/corner/MotherBurst，仅适配整身几何；虚拟策略位姿不控制真实根，Motor唯一提交。旧P05.2近似规划器已替换，当前27项主游戏对照/几何+63合同通过；旧48/22结果仅历史。详见world IMPLEMENTATION，生产源码/Main不改，P05 WAITING_MANUAL。

2026-11-18 P05.2：实验AnimalMotor保持单写者，LocalAvoidance只提案，沿Mother候选绕行/选侧/角落释放预算适配；MotionAnimationDriver手动采样分段代理步态，MotionEventBridge复用NoiseEvent地面语义并由Lab消费。默认Legacy，48运动+22联动+63合同通过；生产未迁移，P06骨动作树/水陆未实施；当前实现见world IMPLEMENTATION，P05整体WAITING_MANUAL。

- Document ID: PK-MODULES
- 标题：游戏系统与真实模块清单
- 文档版本：1.0
- 设计状态：UNKNOWN（本文为实现事实，不批准玩法）
- 实现状态：IMPLEMENTED（调查文档）
- 权威状态：当前源码和资源的可复核描述
- 证据来源：当前脚本/场景、evidence/script_symbols.json、scene_structure.json、只读调查报告
- 最后验证的 Git commit：296df9b2b67526bdf9a038cf0c8d9099790445b5
- 最后验证日期：2026-11-15（Asia/Hong_Kong）
- 相关模块：全项目技术结构
- 状态对象：本页调查/记录产物，不代表游戏功能已完成
- 验证状态：事实来源和运行/人工限制分别见正文与VALIDATION

## 模块职责、边界、依赖与接入状态

2026-11-17 P01 增量：`scenes/tests/animal_lab.tscn` / `scripts/animal/` 为独立实验模块；CharacterBody3D AnimalActor、实例 State/IntentAdapter、只读五类配置 Resource、Motor 与采样/战斗/交互/动画/事件端口。Lab 唯一 tick；Motor 唯一根位姿；LabInputGateway 仅键盘意向；LegacyFacade 默认关闭且未接生产。六个形体代理、互斥控制与独立重置/重生已实现，63项合同检查通过；运动/水陆/战斗/骨骼动画尚未实施。参数与接口见 world DESIGN/IMPLEMENTATION；旧生产模块不改。

| ID | 模块 | 输入 → 输出 | 所有权/依赖 | 当前接入/缺口 |
|---|---|---|---|---|
| M01 | InputGateway | 键盘/Pose/Adapter → 意向和reset/calibration/look信号 | core/input_gateway；依赖M02/M03 | Main动态InputMap，默认live |
| M02 | PoseReceiver + Pose Python | 摄像头/UDP/父管道 → 有效头肩轴/质量/失联 | input/pose_receiver，bridge pose/head/geometry/recovery | 进程自有；读取M05 returning上下文；本机解释器阻碍运行 |
| M03 | DualSenseAdapter | 原生轴/gyro/按键 → 标准采样；语义输出 → rumble/桥命令 | input/dualsense_adapter | 当前移动不用其历史forward；实体UNVERIFIED |
| M04 | GameLoop | 意向/角色结果 → 母体/敌人/战斗/导演/反馈调用 | core/game_loop | Main组合根，交互状态与弱敌生命周期 |
| M05 | Mother + MotherBurst | 意向/return请求/扫掠 → 位移/到达/短动作/攻击缓存 | behavior/mother、mother_burst；依赖M06 | MANUAL/BRANCH/AVOID/BLOCKED/RETURN；默认未触发自主返回 |
| M06 | WaypointRoutes + JaguarMotion | 目标/角色/许可 → 路径/失败；路径 → 连续位移 | level01/waypoint_routes、jaguar_motion | 手工图/实际表面/碰撞；非NavMesh |
| M07 | Terrain + SemanticZone + GameplayZones | 物理世界/母体位置 → 表面、遮挡、区域上下文 | level01场景、semantic_zone、gameplay_zones | A–G；区域不直接使隐身 |
| M08 | NoiseEmitter + Perception | 实际速度/攻击/射线 → NoiseEvent与证据记忆 | level01/noise_emitter、perception_component | 共享感知，无敌人决策所有权 |
| M09 | Tegu + TeguApproach | 母体证据/巢点/压力 → 入口选择/行为/退出/死亡 | behavior/enemy、tegu_approach；依赖M06–08 | 确认退出/死亡才结算；扑幼体不扣生命 |
| M10 | 旧Jaguar | 线索/确认/遭遇请求 → 调查/追击/搜索/返岸/接触反馈 | behavior/jaguar、JaguarMotion；依赖M06–08 | 已由M24替换生产入口；tests/jaguar_test显式legacy实例，44项保留 |
| M11 | CombatResolver | 攻击请求/当前姿态/目标 → 命中/挥空结果 | level01/combat_resolver | 真实距离/正面弧/遮挡/去重/冷却 |
| M12 | LevelDirector | 教学/警报/区域/遭遇结果 → phase/目标/语义事件 | level01/level_director | J11记录bypassed/killed并语义接RETURN/COMPLETE；搜索结束仅诊断 |
| M13 | FeedbackManager + WaterFeedback | 语义事件/实际速度/区域 → 声音/rumble/扳机/PCM请求 | feedback四脚本；依赖M03 | 优先级/打断/淡出；不是生命/胜败逻辑 |
| M14 | Trigger/PCM会话 + Python输出 | JSON命令/租约 → 受限HID/WASAPI输出 | input triggers/pcm、bridge输出族 | Windows输出边界；实体效果UNKNOWN |
| M15 | CameraRig | 母体/区域/规范观察 → 相机姿态/遮挡缩臂 | level01/camera_rig；依赖M01/M05/M07 | 不读敌人目标，不控制母体 |
| M16 | ObjectiveUI / DebugOverlay / AnimalVisual | 只读状态/模型/预览 → 展示 | ui、behavior/animal_visual | 目标不改phase；动画禁用；JPEG衍生预览 |
| M17 | J01 TerritoryZone/Map/Debug/Fixture | 七区Resource/现有图 → 许可路径/报告/可视化 | 四territory脚本、两场景；依赖M06/M07 | 独立测试；不是Utility脑；56项受限验证 |
| M18 | HapticLab / DualSense spike | 手动试验UI → 独立硬件请求/诊断 | HapticLab与experiments | 独立入口，不当生产重复服务 |
| M20 | J04 JaguarPerception/EventMemory + NoiseEvent | 共享体点射线/事件快照 → 连续确认/分源记忆/衰减/水花视觉命中接口 | level01/jaguar_perception、jaguar_event_memory、noise_event；继承M08 | Main经M24接入；J04用户PASS；设备未测 |
| M21 | J05 JaguarInvestigate | 已听快照/J03执行层 → 调查/邻点检查/Routine重选/DETECT请求 | level01/jaguar_investigate；复用M20、Routine、Motion和Map | Main经M24接入；J05用户PASS；reset(clock)清旧调查 |
| M22 | J06 JaguarEncounter/MotherReceiver | 真实视觉快照 → 潜伏/追击/共享攻击/受击保护/失视快照 | level01/jaguar_encounter、jaguar_mother_receiver；复用M11/M20/M21与Map/Motion/Routine | Main经M24接入；无HP/J09死亡；J06用户PASS；reset清旧遭遇 |
| M23 | J07 JaguarSearch | 冻结视觉位置/时间 → 有限搜索/线索转交/Utility恢复 | level01/jaguar_search；Encounter唯一更新；Routine._travel可选速度入口 | Main经M24接入；本轮搜索回归27项；人工WAITING_TEST |
| M24 | JaguarActor生产组合 | 关卡/真实母体/声音/语义命中 → J01–J11执行、两路结果与守护快照 | level01/jaguar_actor；scenes/level01/jaguar_actor；GameLoop动态实例化 | P00核源码确认J09/J10/J11生产接入；47/41/32等为历史测试，当前视觉/完整路线/硬件UNVERIFIED；精确接口见动物系统BASELINE |
| M19 | 测试与烘焙工具 | fixture/源音频 → 断言/新离线资源 | tests、tools | 设备smoke需实机；bake/convert会写文件 |
| X01 | JaguarIntegration | Actor语义快照/边沿 → 巢穴危险/过度追杀/原回归请求/注意淡出 | level01/jaguar_integration；M04/M12/M13/M24 | J11最小整合；无幼体HP/完整ThreatManager |
| X02 | Outcome/Checkpoint/Save | 未稳定定义 | 旧I01建议 | 无世界存档/正式结算，只有局部snapshot |
| M25 | J08 SplashEscape/Disruption | splash_escape意向/实际水域 → 定向视觉干扰/后退/恢复/共享声音 | level01/splash_escape、splash_escape_effects、jaguar_disruption；依赖M01/M08/M24 | Main动态接入；35项0失败；人工WAITING_TEST，硬件UNVERIFIED |
| M26 | J09 StealthHealth | 母体Combat单次命中 → 侧后伏击计数/硬直搜索/死亡信号 | level01/jaguar_stealth_health；依赖M11/M24 | 41项为历史受控测试；真实失视退出近战再接近；死亡经Actor.jaguar_killed接Director结果，J11接原返回链；视觉/人工仍UNVERIFIED |
| M27 | J10 JaguarBypass | 请求后访问D/E/F→安全A/G且脱离确认/近距 → 一次strong_encounter_bypassed | level01/jaguar_bypass；依赖M07/M22/M24/M12 | 复用现有体积/距离，豹存活；与jaguar_killed分开推进；32项零失败，人工WAITING_TEST |
| X03 | Jaguar后续能力 | 完整调试/平衡/人工验收 | J12 | J11整合已实施，六项人工WAITING_TEST；不等于硬件/完整胜败通过 |

每个生产脚本的具体用途和行数见SOURCE_CATALOG。测试能力与本轮实际运行分开，见VALIDATION。

