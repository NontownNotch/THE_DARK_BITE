# 动物系统任务交接

## 当前 P06（含P06.1／P06.2）— COMPLETE / USER_CONFIRMED

- 2026-11-18用户明确“将P06标记为通过”：P06整体及P06.1/P06.2全部已交付范围记COMPLETE / USER_CONFIRMED，包含最新低姿态、左右局部伤、Look/Jaw、潜浮/双向Bank动画、缺片回退及重生后死亡计时修复。此前WAITING_NEW_VISUAL及失败记录保留为历史，以本条为当前验收结论。沿用128项自动检查/import/12帧证据，本次仅登记确认，不复测或新增GPU/实体硬件/触觉实测，不批准具体数值；水仍SIM、交互仍接口fixture，豹/蜥完整资产按原计划归P09/P10。本轮停止，不启动P07或其他编号。累计记录：[TASK_HISTORY.md](TASK_HISTORY.md#p06-complete)。

- 2026-11-18用户明确“将目前已完成的P06标记为通过，继续完成P06剩下部分”：此前已交付的母体树/动作钟、透视、动态步幅步频/慢走、四肢支撑、游泳水线/弯身、只抬头和蓄力突进/降低水跃高度，汇总记P06.1 COMPLETE / USER_CONFIRMED。保留旧失败与当时UNVERIFIED记录；不新增设备实测或正式数值批准。
- 本轮P06.2补齐：Ground/Low独立Idle/Move（Ctrl，实际速度/连续脚相位）；J/Shift+J左右局部受击；方向键颈头看向、O下颌控制。骨mask生效，攻击及淡出/受伤/死亡不被闲置层覆盖，有效interaction_peer抑制Look/Jaw；仅接口验证，未实施P08抓捕。
- Dive Enter→Loop、Surface→SurfaceSwim；双向Bank Enter→Ground / Exit→SurfaceSwim，原clip时长驱动并平滑展示水线权重。面板明确SIM，C/E潜浮，Bank两按钮上下岸，X/重伤取消回先前安全SIM态；无真实水深/浮力/上岸轨迹或水碰撞验收。
- 缺映射/元数据/文件时仅该实例使用兼容rest姿态并报警，missing列表保留；缺片动作拒绝请求，视觉标INCOMPLETE。强制骨mask/参数路径缺失仍失败，不猜测豹/蜥骨名；AnimationPlayer手动，控制pose及Tree每实例独立，原烘焙资产不改。
- 范围更正：旧“豹/蜥完整动作映射”列为P06剩余过宽；ASSET_MANIFEST明确其语义链/动作制作归P09/P10，当前原片1/3个不等于完整动作库。该资产依赖保留在后续编号，P06不伪造映射、不提前实施。旧清单以下保留为历史。
- 自动34新增+40动作+29蓄力/头部+25姿态共128项0失败；最终import/实验12帧exit0，无脚本错误。新增3稳定ID/1公式，复用潜浮/水态/Bank混合值，旧移动/攻击数值不变；参数diff/validate/docs_sync通过。首次类型推导错误与测试错误基线保留日志。
- F6 `scenes/tests/animal_animation_lab.tscn`：慢走→Ctrl低姿→松开，J/Shift+J、方向键/O→Space，SIM潜浮/上下岸及X/H/K/R，TAB核实例独立。新视觉WAITING_NEW_VISUAL；GPU/真实水体/硬件UNVERIFIED。已无本批待写功能，整体不预批新增视觉；详情`logs/agent_workflow/p06_remaining/summary.json`。本轮停止，不执行下一编号。

- 最新降跃高：按用户要求，仅water_trajectory_meters的Y峰值.45→.25m、下降节点.25→.14m；XZ前冲/地面路径/1.1s阶段与普通游泳高度不变。实测根峰值.2500877m、前冲1.3002455m；29项攻击回归/import/12帧0。复用原Parameter ID并追加历史、数值视图同步，未重烘动画；具体值PROPOSED/正式UNKNOWN，视觉待验。日志`logs/agent_workflow/p06_jump_lower/summary.json`；下方.45m/旧测试数值为历史。本轮停止。

- 最新嘴尖/攻击修订：遵照“仅调高头”，原水位/躯干/背/尾摆放不变；仅颈头把源网格校准嘴尖从Y≈.31444抬到水面.35，30呼吸样本max误差8.34e-8m。普通步行.7m/s和其他原速度保持；颈头对齐不修改共享RigMap。
- Space改为P06新charge_lunge/surface_charge_lunge：单次自动.3s蓄力张嘴→突进咬合→恢复，总约1.1s。地面1m，水中1.3m/跃高.45m；数据唯一p06_attack_profile.tres，clip时长/窗口由它派生。2个MCP原地片v11，Motor唯一做真实运动/整身碰撞/空中取消后落地；水线高度补偿在跃起期间冻结，落回渐进恢复，未接伤害/抓捕/触觉或真实水体。
- 29新检查+27原运动/63合同/40动作/25姿态回归通过；390骨点max.224mm、骨root不漂。实测地面1.0000005m/水中1.3003519m/根峰值.4502266m，嘴尖高于水面峰值≈.610m。墙阻清窗口/未来位移、空中受伤落地、重置身份与去重、派生源字典只读均通过；旧姿态测试按用户澄清改验body基底/嘴尖，不再要求抬高后的head仍等于tail高度。
- 新3稳定ID/2公式，精确种子PROPOSED/正式UNKNOWN；原P04及旧短咬时序不改。初次自有.gd备份携class_name误被导入，exit0带错误不算通过，改.gd.txt后import/12帧0；证书告警保留。F6看普通游泳仅抬头，Space蓄力/地面突进/水中跃起，X/H/K/R中断/恢复；视觉/网格/GPU/真实水岸/硬件UNVERIFIED。全文件/命令/失败：`logs/agent_workflow/p06_attack/summary.json`。本轮停止。

- 上轮步行修订保持：仅P06 Ground普通前/后步行4.5/3→0.7m/s，实测步频约1.905Hz；Shift短冲14.286m/s、游泳4.5m/s及其他状态意向/转向原速度保持。Lab在规范化意向中限步行，P05默认移动/生产参数不变；本轮Motor仅新增P06动作端口。前后肢连接平面校平，四脚目标同高。
- 上轮body表面摆放保持：按当tick校正前头尾轴放平、原参考y=.325；最新颈头校正允许实际head抬高，不能再把旧head/tail同高当现验收。模拟水面y=.35且无碰撞/浮力；上轮CPU蒙皮三姿态结论是历史，不代替当前抬头/跃起全周期视觉。水态/速度/转向权重按原.3s平滑，循环相位连续。
- 左右转向重烘P06 v10/60fps，六骨分布曲率及逐骨层级更新，已测上身头轴左12.7°/右14.6°；原bite/直游v7与原P04资产不变。v8/v9未达明显弯身阈值记录保留；当前v10仅自动/离线验证，视觉待验。
- 最新证据：25姿态+35相关反馈+40动作回归通过，import/12帧0；步行前后连接高差<1e-6m、脚目标误差约1.067e-6m，390新转向骨点误差max.586mm。新增5稳定ID/1公式，更新既有派生覆盖/支撑公式历史；数值状态PROPOSED/正式UNKNOWN。详见`logs/agent_workflow/p06_posture/summary.json`。F6核慢走、前后肢/网格脚底、Shift和游泳速度、静动衔接、水线及弯身；本轮到此停止。

- 上一轮历史：用户当时要求保留移速并动态匹配步幅/步频，4.5m/s约10.696Hz；最新已仅降低步行，且以肢体连接平面替代原四脚平面摆放。透视/支撑世界锚/原短冲与未验收的高速品质范围保持。
- P06独立`mother_p06_v1.tres`继承原P04、只覆五片：Blender MCP重烘bite和4个游泳片段v7/60fps；咬合恢复不再张嘴，淡出不回0；胸颈/脊柱游动与左右转向大幅摆尾已接入速度/转向树。原P04资源/旧资产未变；自动审批拒绝共享资源写入后采用隔离方案，无剩余审批阻碍。水仍SIM。
- 当前证据：35定向+40动作回归通过，import/12帧0；前进80帧115支撑比较最大滑移0.000533mm、目标误差0.001072mm；975骨点对照最大0.586mm；咬合41点单次闭合。v6误差1.795mm失败和首轮IK/解析错误保留。Blender Python3.13语法检查通过，3.11未运行；证书告警保留。命令/退出码/全部文件与原资源hash见`logs/agent_workflow/p06_feedback/summary.json`。
- 参数/接口：新增6个AnimationSettings支撑种子+1个派生覆盖ID/1新公式；旧ID数值不改、原正式状态不变。GroundingSolver.configure/advance_motion/sample只操作展示/骨；AnimationDriver同物理相位，visual_action_time_s独立保留淡出采样。AnimationSet.resolved可选合并且不写共享资源；Inspector入口及详情见presentation DESIGN。本轮视觉UNVERIFIED，请F6核透视距离、W/S起停/步幅与脚底、A/D/Shift、Space单咬、SIM游泳左右摆尾。P06整体不标通过。

- 历史正交视角补调（已被当前透视修订取代）：曾自动取景/跟随，9项旧相机检查通过；不作为当前透视验收。该轮参数登记误吞3旧条目后已精确恢复、校验无ID丢失/重复；失败保留`logs/agent_workflow/p06_camera/summary.json`。

- 2026-11-18：本轮仅P06。独立`scenes/tests/animal_animation_lab.tscn`双母体，P04真实30片/骨修正+P05 Motor；原Main、生产控制器、P05入口不改。P04/P05已通过状态保持；Git由人类管理，无分支/commit/push。
- 主要文件：`skeletal_animation_driver.gd`、`animation_graph.gd`、`action_clock.gd`、`animation_lab.gd`、`tests/animal_animation_test.gd`；其他文件/哈希/精确命令和失败见`logs/agent_workflow/p06/summary.json`。累计记录：[TASK_HISTORY.md](TASK_HISTORY.md#p061)。
- 图：Base(Ground子树Idle/Starting/Move/Stop/Turn，水态/离地/Bank/Dead)→Action全身→Hurt/Look/Jaw过滤层。每实例图/参数/playback独立；AnimationPlayer不自主播放；只在状态边沿切换。Starting避开引擎保留Start名称。
- 接口：Actor可选AnimationDriver.prepare(actor,intent,dt)在Motor前推进唯一动作钟；返回false时只Motor.stop，正常P05代理路径不变。snapshot仍为实际速度/位移/接地/tick；driver.parameters输出E规范名，未实现Look/坡姿参数为0。request(alias,force)、clear、clock.events/query_open/swept_active/displacement_m仅实验诊断，绝无伤害消费者。
- 动作：按同逻辑秒seek；0.15/0.33/0.78s咬合marker复用P04，跨越去重/整窗口低帧扫掠请求/普通取消门禁/强制中断/死亡关窗口及末姿态保持。身份含actor_id/generation/attack_id/action_sequence；reset保留单调ID，旧generation失效。实际动作位移仍0，P08前不虚构攻击结算。
- 参数：唯一新增入口`resources/animal/p06_animation_settings.tres`→AnimalAnimationSettings导出默认，含E混合时长/转步阈值/预览相机灯光；14新ID、4旧ID追加消费记录、1公式。旧P04片段/速度/窗口/运动参数不变；正式UNKNOWN/提案PROPOSED。presentation数值视图已生成；无参数配置集中化。
- 自动：Godot4.7.2 import及修正后12帧启动exit0；最终40动画检查/63 P01合同/27 P05运动均0失败。首次图构建错误、1.5s未覆盖1.6s起停的测试错误、闭颌与idle误比、idle误选chest、公式缺字段均保留历史；不能以初次exit0算通过。系统证书错误保留，未改机器设置；测试总计低于5分钟。
- 人工入口F6该场景：W/S进退+A/D转、Shift短冲、Space咬、H重伤/J局部伤、K死亡/R重置、X取消、P冻结、TAB切母体。连续起停/倒退/步态滑脚/咬合首帧/中断/死亡保持及实际尺度均UNVERIFIED；键盘路径可演示。硬件/GPU/触觉未测。水态按钮明确SIM，只验动画状态，不算P07水体通过。
- P06.2剩余：豹/蜥完整动作映射；独立Stalk/Crawl子树；左右局部伤/Look/Jaw实际控制及抓捕抑制；潜浮/双向Bank完整过渡；缺片兼容姿态回退；连续人工视觉及脚底/高速品质验收。母体平地动态支撑相位和水中速度/左右转向混合本轮已补；不能标P06整体COMPLETE。
- 当前修订到此停止。后续须单独指令续P06.2；不执行P07/P08/P14。Blender仅离线导出P06派生动画，未下载/改导入原素材。

## 当前 P05（含P05.1／P05.2／P05.3）— COMPLETE / USER_CONFIRMED

- 2026-11-18用户明确“将P05记为通过”：P05整体记COMPLETE/USER_CONFIRMED，各补批及修复纳入本编号完成记录。此前WAITING_MANUAL及失败记录保留为历史，以本条为当前验收结论。此为用户汇总确认，不新增Agent实机测试、逐项设备/触觉/GPU或数值批准证据；既有27+63自动检查与其验证范围保持。仅登记通过后停止，不执行P06/P14。

- 用户反馈4类卡住并要求完全按主游戏策略；P05.2近似算法已替换。LocalAvoidance直接继承Mother并使用原advance/steer/navigate/bypass/corner/MotherBurst，生产两个源码diff0。仅物理后端适配头/躯干/尾全体候选姿态/扫掠/终点/中间转角，Motor唯一写真实根，角落释放后才合法的yaw不再提前装到原地。
- 当前来源：生产Mother导出默认；main_movement_overrides Resource默认{}，无第二份数值表。旧21项实验a/b/转弯半径/避障值保留但不消费，当前前进按主游戏3×1.5=4.5m/s，松键按原规则停水平移动；原实际位移→代理动画/地面NoiseEvent链保留。source side独立于turn，Q急转/Shift冲刺经原MotherBurst；不改硬件协议/战斗/P14路网。
- 最终27项主游戏对照/整身几何/短动作/中断检查及P01合同63通过，修复后Godot import/12帧0；旧48/22及制动距离仅历史。测试确认20m墙绕行、1m头口拒绝躯干进入、2m窄渠转不动可倒退、已进入4m确认岔口可转右支。原失败及测试前提更正均保留，不能扩大为任意窄口/所有岔路通过。
- 本次主要：animal_motor.gd/local_avoidance.gd/animal_profile.gd/intent_adapter.gd/lab_input_gateway.gd，animal_intent.gd及tests/animal_main_movement_test.gd；旧两个测试入口转发当前suite、原测试存日志。新增1个复合Parameter ID，47旧ID仅证据/停用说明（21旧实验、26生产消费），新增1公式；正式UNKNOWN/原批准状态不变。完整文件/哈希/命令：logs/agent_workflow/p05_main_strategy/summary.json。
- F6 animal_lab默认Legacy，W/S进退+A/D转向、Shift冲刺、Q急转；P05已由用户汇总确认通过。设备/触觉/GPU及未单独采样条件仍不新增独立验证声明；不缩身体强过实际放不下的口，不在岔口外强行赋予已进岔路上下文。下方P05.2内容为历史，不是当前运行策略；本轮仅登记验收，不执行下一编号。

- 2026-11-18 P05.2实现与自动验收完成：沿Mother迁移局部候选绕行/选侧保持/请求侧优先/安全侧移/预算角落释放；Motor唯一写根，旋转中间姿态/平移碰撞保持。前进三物种及母体倒退绕行、封闭死角、释放提案预算均通过。不是全局路径图/生产AI迁移，台阶仍受阻。
- 实际运动消费已接通：AnimationDriver的AnimationPlayer手动采样分段代理Walk/Reverse，倍率按实际速度钳制.65–1.45，停墙/离地Idle；EventBridge共享NoiseEvent地面事件→Lab总线，按实际速度限频/强度，停墙不发移动噪声，重置保留单调序号。不写根/AnimationTree，不改P04资产，不宣称真实音频/触觉。
- 关键文件：scripts/animal/{local_avoidance,animal_motor,motion_animation_driver,motion_event_bridge,animal_profile}.gd，animal_actor.gd/animal_lab.gd及scenes/tests/animal_actor.tscn接线；tests/animal_motion_integration_test.gd。完整清单/哈希/命令见logs/agent_workflow/p05_2/summary.json。
- 参数：新增16个稳定ID、复用4旧ID/2新公式。唯一入口lab_config.tres及AnimalProfile默认；旧三物种参数值不变。Inspector新增avoidance_enabled/look_ahead_m/anticipation_s/avoidance_angle_rad/avoidance_turn_limit_rad/avoidance_min_speed_ratio/avoidance_samples/corner_release_distance_m；代理gait_*及movement_noise_*。新种子PROPOSED/正式UNKNOWN。
- 自动：48运动回归（隔离关闭策略以验证固定身体合同）+22策略/反馈联动+63 P01合同全通过，Godot4.7.2 import/实验12帧0。检查约3分钟；最后预算限幅增量重跑22项通过，证书/用户设置拒写告警保留。参数validate0错误/124静态或批准告警，不等于运行时标量/设计批准。
- 人工待验：F6 animal_lab默认Legacy，三物种W/S+A/D、静止观察、匀速/45°起停/180°、前后撞墙自动绕行、窄渠倒退、死角受阻、坡边/角色阻挡/失焦；面板观察avoid/release/proxy倍率/ground noise计数。实体MediaPipe/双扳机/校准/失联及视觉/GPU均UNVERIFIED。不能标整体COMPLETE；等待用户验收，本轮停止，不执行P06/P14。下方P05.1与“未移植/未消费”描述为历史，以上为当前。

- 2026-11-18按用户要求默认Legacy：W/S进退同时A/D转向，参照Mother._steer，Legacy不套用相机朝向差停转门禁，反向转向先制动过零。UI显示当前模式，Camera为可选切换。未调原数值或改生产。48运动+63合同全通过、导入/12帧0；人工W+A/W+D/S+A/S+D及贴墙转向待验（UNVERIFIED）。记录logs/agent_workflow/p05_legacy/summary.json；本条优先于下方旧默认相机说明，P05剩余任务不变。

- 2026-11-18坡道正面入口修复：旧绕Z旋转导致−Z正面撞侧壁；改绕X，Ramp中心y .65→.399973m，低端接平地，标识“entry +Z / uphill −Z”。仅实验地形改动，Motor/坡度阈值/尺寸不变。平地接近→爬坡→过顶回归新增2项，旧正面测试失败2项、修后38/38通过，maxY1.460244m；import/12帧0。人工从坡道+Z低端向−Z上坡仍UNVERIFIED，脚接地/三物种路线待验；详情logs/agent_workflow/p05_ramp/summary.json。

- 2026-11-18碰撞卡死修复：对照主游戏Mother保留接触意向/贴墙滑动/受阻可退离，Motor在原生转身被阻时限速退让并保持状态到转向条件改善，Legacy全转向保留进退；全部36物理检查通过，导入/实验12帧0。新contact_release_speed_mps=.8m/s为PROPOSED/正式UNKNOWN，旧参数不变。主游戏行为基线及后续自动避障沿用要求已记world设计；完整候选绕行/角落释放尚未移植。失败、命令、文件见logs/agent_workflow/p05_unstick/summary.json；此前33项记录保留历史。人工F6贴墙后斜向/退离仍UNVERIFIED。

- P05.1实现及自动验收完成：相机方向/Legacy互斥、线性及角惯性、大角差制动/高速限转、头躯干尾凸盒/旋转中间包络、平移短冲统一碰撞、坡度/snap/重力、角色阻挡/Area不阻挡、暂停失焦缓存清理。台阶明确不支持；生产控制器/Main未替换。
- 文件：scripts/animal/{animal_motor,animal_actor,animal_profile,animal_intent,intent_adapter,animal_lab,lab_input_gateway,lab_config}.gd，resources/animal/lab_config.tres，tests/{animal_motor_test,animal_lab_test}.gd；参数/公式、world DESIGN/IMPLEMENTATION、DECISIONS与交接同步。清单/哈希/命令：logs/agent_workflow/p05/summary.json。
- 参数：旧三物种速度3及形体不动，17新ID均PROPOSED/正式UNKNOWN；唯一入口lab_config.tres及Resource默认。Inspector：acceleration/braking_mps2、turn_speed/accel/brake_radps、braking_angle_rad、min_turn_radius_m、burst_speed/duration/recovery、max_slope_rad、floor_snap_m、rotation_sweep_step_m。
- 接口：Motor.advance新增dt；Intent增加move_world/legacy/turn/forward/sprint/motion_paused及attack边沿；from_legacy只转换原网关输出。Motor后AnimationDriver/EventBridge.snapshot提供actual_velocity_mps/distance_m/grounded/tick，尚无播放/声音消费者；攻击仍action_pending，不提前P06/P14。
- 自动：最终物理33项0失败；P01合同63项0失败（短冲增量前）；最终Godot4.7.2导入和实验12帧exit0。30/60/120Hz停止距离1.557334/1.582223/1.594668m，差.037334m。初始失败/修正保留TASK_HISTORY和日志；证书/用户目录拒写告警保留。
- F6 scenes/tests/animal_lab.tscn；WASD相机方向、右键观察、Shift短冲、TAB切角色；Camera / Legacy后A/D身体转向、W/S进退。Pause/Reset/Respawn/Collision沿用；编辑器Visible Collision Shapes核头尾，旧Collision按钮只显示torso。
- 人工：各物种侧面匀速/45°起停/180°转身、墙角、窄渠先制动再倒退、坡边离地、角色阻挡、Shift撞墙、失焦后重新输入，均UNVERIFIED。MediaPipe/USB双扳机/校准/触觉未实机验证，无新增能力声明。
- P05.2剩余：实际动画播放率/噪声消费闭环（目前仅实际位移接口）及上述三物种固定拍/硬件验收；脚探针支撑/视觉坡面姿态及水陆未实施。整体P05不能标COMPLETE。本轮已停止，不执行P06或下一编号。
- 累计记录：[TASK_HISTORY.md](TASK_HISTORY.md)。P04 COMPLETE/USER_CONFIRMED历史保留如下。

## 当前 P04（P04.1补测 + P04.2动作补齐）— COMPLETE / USER_CONFIRMED

- 2026-11-17用户确认“视觉验收可以通过，继续后续任务”：当时展示的母体10片、幼体idle/alert与自由相机视觉记USER_CONFIRMED；不是GPU/硬件独立实测，也不预批本轮新增20片。修复后旧片尾部轻微差异建议复看，保留当时确认记录。
- P04.1技术失败已修复：优化开关应位于导入子资源nodes/PATH:AnimationPlayer，先前放在animations/Animation下未生效。12个原GLB字节hash不变；其导入预设改正确节点作用域。原14.5386mm误差降至<0.0009mm；旧失败和误判exit0记录保留TASK_HISTORY及p04_1日志。
- 已用Blender MCP原创补齐P04.2剩余20片：high_walk/reverse/crawl/burst/lunge_bite/hold/drag/release/struggle/roll/hurt_L/R/death/swim_turn_L/R/dive_enter/dive_loop/surface/bank_enter/exit。现母体完整表30片+幼体独立2片，免费、无购买/依赖新增；新增20片现经本次用户确认视觉通过。
- 实际文件：母体AnimationSet新增20映射/元数据，幼体只更新验收状态；新增animations/p04/mother_*_v5.glb/.json/.import及rig_sources/p04_mother_*_v5.blend；旧12仍v4。author_caiman_actions.py+caiman_action_poses.py离线制作，action_preview.gd支持单clip版本与非循环末姿态提示。完整清单/哈希/命令：logs/agent_workflow/p04_continue/summary.json。
- 唯一参数入口resources/animal/{mother,juvenile}_p04_v1.tres；新片在clips[alias].output_version覆盖全局v4，支持单片段重烘、不覆盖其余动作。Inspector：duration_s、stride_m/stride_distance_m、stance_fraction/foot_phase、direction_sign、height_offset_m/height_curve、bone_curves（axis/幅度rad/curve/phase）、marker/mask/loop/取消区间；数值正式UNKNOWN/设计PROPOSED，不因视觉通过批准平衡值。
- 根固定原地、39骨；高低位/倒退/爆发四脚错相，夹持/拖动/挣扎/360°翻滚、左右受伤/死亡与水陆展示为纯动画。颌从准备姿态立即闭合；bite仍.78s映射生产Combat .15/.18/.45，新lunge .85s为D提案视觉时长，不改生产结算。死亡不循环且保持末姿态；动画不创建警报/伤害/交互约束或Motor位移。
- 自动：Godot4.7.2 import/预览12帧exit0；32片时长、循环端姿态、root无漂移、非静态均通过；160组×39骨头位置对照均<1mm，最大0.530402mm。11个非循环片段结束/末姿态保持检查0失败。新步态源腕踝目标误差<2.2e-7m，不等于网格接地。
- Python author/secondary脚本在Blender Python3.13语法检查；Python3.11仍UNVERIFIED。引擎证书/editor_settings写入错误保留；headless不证明GPU/设备。无新增触觉能力声明。
- F6 scenes/tests/caiman_action_preview.tscn；右键环绕，中键或Shift+右键平移，滚轮缩放，F默认侧面；TAB母幼，左右逐clip（high_walk起为新增20片），SPACE暂停，R重播。新片分别检查脚接触/起停/倒退方向、翻滚360°、咬合/松口、死亡末姿态、潜浮及上下岸；循环速度/C1与真实网格接触、参考视频校正未独立实测。
- 新20片视觉已由用户确认通过；交互配对/水岸碰撞、P06动作钟/AnimationTree、P14生产接线均未实施。幼体仍只有idle/alert，未来只消费已确认warning.visible，无移动/攻击/死亡AI。
- 复用2个复合Parameter ID并追加历史；新增F-P04-ACTION-CURVES、增量更新F-P04-SUPPORT-GAIT。参数工作流及presentation数值视图同步；正式值不变。未改Main/原模型/生产AI/运动/输入/反馈，无Git分支/提交操作。
- 用户随后明确“视觉验收通过，将这些记为完成”：P04、P04.1、P04.2均COMPLETE，32片技术采样通过且视觉USER_CONFIRMED。下一编号P05未启动；本轮仅记验收，不执行后续任务。累计记录：[TASK_HISTORY.md](TASK_HISTORY.md)。

## P03历史交接（保留）

- 累计记录：[TASK_HISTORY.md](TASK_HISTORY.md)。P03.4实施/自动检查完成；整体P03仍PARTIAL/WAITING_USER_VISUAL；当时停止本编号，未自动P04/P14。
- 用户已提供两份Tripo candidate_01.glb；原档各约16MB/50万三角、各3张2K图、无skin；哈希核对。receipt缺失，生成版本/费用UNKNOWN，本轮无生成/购买/积分消耗。
- 实际交付：rigged/{caiman,juvenile}_tripo_v2.glb/.rig.tres/.report.json；rig_sources/*_tripo_v2.blend。分别提取174820/123239个口腔三角，保留原UV/PBR纹理。
- 唯一离线配置tools/animal_assets/tripo_fit.json；工具tripo_cavity_extract.py/tripo_cavity_fit.py。按各自v4切口拟合曲面内壁/口底/牙齿，嘴角混合head/jaw，45°逆解回闭口绑定；不缩骨或复制成年偏移。
- F6 scenes/tests/caiman_rig_preview.tscn默认新版本；TAB母幼、SPACE九姿态、1/2/3视图、V近景，白杆1米。旧v4可用--rig-config=res://tools/animal_assets/landmarks.json回看。
- 接口39变形骨/5制作控制骨、8插槽/4被动受击区；原身体几何/UV/前爪权重保留。母体派生皮肤roughness .65/specular .25降低白色反光，原v4不动。
- 自动：实际GLB零未权重/异侧/超过4影响；0/25/45°混合蒙皮误差<3e-7m，上颚/眼区不随jaw；双前爪逐点匹配手骨。各GLB仅1scene、39skin骨、4图，无Cube/动画。
- Godot4.7.2导入日志完成，映射与12帧exit0；Blender检查/18张近景有完成标记，但该批进程退出码未保留，不伪造0。MCP执行成功不等于OS退出码；捕获范围详见summary。
- Agent已看实际原模型和拟合0/25/45°画面，最终美术待用户。人工：V近景核闭口/张口色差、牙齿/嘴角接缝与眼，再全身核左右前爪/颈尾及年龄尺寸。幼体扫描残留/脚缘、粗糙口缘仍保留。
- 性能/Godot实际GPU画面/硬件/Python3.11 UNVERIFIED；证书、user日志/editor_settings写入、Blender空库场景及贴图采样器告警保留。
- 参数3新ID/1公式，正式UNKNOWN/PROPOSED，技术范围VERIFIED；repo_changed/lookup/impact/diff/validate/docs_sync全0，validate7告警0错误，仅生成presentation视图。
- 社区MCP execute/look已实际连接，原活动场景保留。首份多scene/Cube错误输出判无效并核hash归档；限定active_scene后v2通过，失败历史保留。
- 完整文件/哈希/命令/验证见logs/agent_workflow/p03_tripo_fit/summary.json；未改原候选/v4/landmarks/Main/地图/物理/AI/输入反馈，无分支操作/commit/push。
