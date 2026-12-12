## P15 六角色压力场（2026-11-20）

`scenes/tests/animal_stress_lab.tscn` 复用 P13 调度、模型与姿态。生成槽可覆盖所选 Profile。阵容 1 鳄、1 豹、4 蜥，由现有 Motor 各推进一次。三档蜥陆地惯性引用已登记的实验 Profile 数值并在实验实例生效。Windows 热测、冷导入待验与复现命令见 [Windows 验收](../../../docs/TDB_ANIMAL_SYSTEM_PLAN/WINDOWS_ACCEPTANCE.md)。

P15.2 恢复鳄、豹实验 Profile 的原设计水面能力，岸上支撑和贴地吸附读取当次已安装的躯干 BoxShape3D 尺寸及偏移，补齐 P11 拟合与 P13 坡面共享的几何来源。浮力用已校准的实验水陆尺寸。P07 77/77，P13 Windows 82/82。独立冷导入与 Windows PCK 已验证。

## P14 主关卡母体实图水面试用（2026-11-19）

P14 Main 近身同行阻挡由当前躯干盒以 P11 比例派生，保留局部中心和高度。脚底、水底与支撑射线继续查地形层。同行已贴合时可减小接触深度，不放行新墙。

开启 `use_mother_p07_water` 后，可见水面挂一个同面积的 WaterVolume。WaterProbe 以实际偏移躯干盒取三点，判深水、支撑和浮游。Main Motor 使用 P07 岸线预检、同一组资源值与岸线速度求解，再扫掠吻部。支撑稳定且足下脱离水后完成上岸。倒退上岸夹具通过，正向被吻部净空检查中止。实图岸线待验。

独立守护和连场守护遭遇通过 `MainMotherMotor.use_chamfered_swim_torso()` 启用上角削边凸包。原拟合躯干盒提供水面抽样和同行净空，连场重置恢复该盒的实际碰撞。行进或转向被卡住时，Motor 可以沿实体分离向量小步侧移或下沉。两种分离步幅共用原让位速度上限，下沉以躯干顶部抵达水面为限。每步复核可游水域、残余分离量与已有接触深度。几何与接触条件见 `F-GUARD-SWIM-TORSO-CHAMFER` 与 `F-P14-MAIN-P07-BUOYANCY`。

在受水域约束的物理游泳中，`MainMotherAvoidance._recover_at_contact` 在无转向输入且持续前进时记录受阻朝向，并用现有躯干和吻部探测选择可转身、可续游的方向。选定后逐帧扫掠转身，再交回普通前进。滑步后的短前瞻只够判断眼前安全。松开前进、反向或新转向会清除选定方向。Motor 负责提交实际位姿。

普通游泳持续前进时，`MainMotherAvoidance` 先观察水平位移。短暂受阻仍可侧滑及侧向让位，达到 `shore_stall_seconds` 且位移一直小于碰撞边距后才允许自动后退。已进入的脱困连续执行，恢复普通游动后重新观察。公式见 `F-MOVE-STEER`。

## P09共享Motor与原AI权限端口（2026-11-18）

AnimalMotor新增实例`motion_constraint:Callable`，默认空保持旧路径。只有当前AI适配器绑定时检查普通提议位姿、每个动作子段；不许可则停步或取消。`JaguarMotionAdapter.bind(real_actor, ai_proxy, routes=null, nest=ZERO, allowed=Callable())`：真实路线必须绑定原`Territory.allowed`，缺许可时拒绝；经原routes.request_path和in_bounds验证，绕行成本不等于允许当前直走。原地图/禁水/路线阈值不改。空routes仅用于显式平地fixture，不代表生产许可。

`walk(speed,dt)`仅提交AI意向，`record_feedback`消费真实移动/受阻，`sync_proxy`让旧AI姿态与真实根一致；路线高度与身体中心差由原jaguar_height推导。Routine只在存在actual_progress_squared端口时用真实进展判停；原Motion保持旧分支。代理姿态允许旧AI转向，真实根仍只有Motor写。重置失效旧路径，所有ID去重基线保持。

`pounce_preflight.check_space`检查逻辑形体沿所有轨迹段的碰撞、落点各形体中心/四角支撑与原AI许可；共享AnimationDriver的force调用也不能绕过。Profile.hit_rules显式高度所有权仅作用新pounce；原P06 29项通过。P09尚未把完整生产JaguarActor接入新Motor，主场景替换P14；已验证真实Routine请求fixture，完整地图遍历/AI观感仍人工UNVERIFIED。

## P08.2只读动作路径接口（2026-11-18）

AnimalMotor新增action_path:Array[Transform3D]和action_path_tick，仅在advance_action记录实际move_and_collide/slide后的根位姿；reset_pose清空并使tick=-1。CombatAdapter只消费与actor.last_tick一致的路径，不推进Motor、不写根或读取渲染帧骨骼。低帧跳过整条水面轨迹时仍保留中间弧线。82项定向中包含完整陆地位移、弧线命中但首尾直线无候选和reset/取消；原运动参数不变，视觉UNVERIFIED。
# 世界与导航技术实现

P07.5：BankTransition接受带符号的运动意向。尾朝岸时以尾部尺寸查找落脚点，Motor保持根朝向并沿已验证方向推进。探针在碰撞后的同一采样帧同步有支撑的Ground/Wade，保留出入浮游滞回。倒退下水的Ground滞留实测13→0帧，倒退上岸完成Bank，77项通过。

P07.4：持续前进时，Bank接岸用游速意向作为速度上限之一。进入落脚范围后沿原朝向继续移动并保持地面吸附，连续接地达到原确认时间后切为Ground。碰撞及上岸取消逻辑保持。默认一次W按下的路线跨水线及落脚期间实际最低前进速度约2.52m/s，修复前约0。新回归覆盖该区段，实验默认数值不变。

P07.3：WaterLab将layout的三项母体几何赋给每只母体的AnimalProfile副本，Motor保持三盒查询。调试网格直接读取三个CollisionShape3D的尺寸及变换。上岸速度按 `limit_length(remaining / dt, bank_speed_mps)` 求解，抵达后的着地稳定时间依旧由碰撞确认。坡顶平台与斜坡接面双向对齐。一次W按下与三物种往返已纳入73项定向回归，视觉UNVERIFIED。

## P07.2 当前实现（2026-11-18）

WaterMotor在运动前只推进一次滞回。WaterProbe在碰撞求解后提交最终运动状态、浸没率和动画/IK权重，AnimalActor在其余采样结束后发布身份化水边沿。涉水深度判断复用浮游比例和原floor_snap，坡面补充可行走的躯干碰撞。Bank通过头顶扫掠、整身向下扫掠、胸盆及路径查验求落脚。用现有稳定时间完成着地，水体或身份失效先取消再移动。虚拟规划器共用P07身体margin，避免上岸完成后堵住。

P07水陆71项、原合同63项、P06 77项全部通过。P07.1旧证据见下文和任务历史。实际场景F6 `scenes/tests/animal_water_lab.tscn`，视觉及设备UNVERIFIED。

## P07.1 显式水平水体端口（PARTIAL）

`AnimalWaterVolume.surface_at(world_point)`返回height_m/normal/volume_id，区域外或非单位水平变换返回空；`sample_at(point,excluded)`补充bottom_known及可为null的bottom_m/depth_m，仅射线检测配置的底部碰撞层。当前适配器支持平面静水，不从区域名、颜色、旧语义地图推断水。Lab水面是可切换的真实采样适配器；Main未接。

`AnimalWaterProbe.prepare(actor,dt)`由派生WaterMotor每tick唯一调用，推进支撑/浸没滞回、water/IK权重和身份化water_edge；三点至少两点可走坡支撑。`sample`在Actor原有Motor之后刷新最终位置诊断，不重复推进计时。采样数组、候选、持续时间和拒绝原因均在面板。WaterMotor非水路委托原Motor，水路使用独立加速度、侧向阻尼和角速度，整身旋转沿用LocalAvoidance中间姿态检查，位移只经move_and_slide。没有生产AI许可变更或双Motor推进。

`BankTransition.request`只提案目标，验证全形状空间/各角落脚高度/坡度/胸盆支持/路径，WaterMotor唯一执行。源水体ID用于移除失效；失败应回SurfaceSwim，重置清bank/probe且edge_id不倒退。最终新增stop中断清Bank，只有12帧启动验证，分支行为UNVERIFIED。自动56/58通过：低顶重复Bank、正常坡岸未触发Bank仍失败；禁止以代码存在或自然坡面通行替代这两项验收。测试与限制见logs/agent_workflow/p07/summary.json。

`WaterAnimationDriver`仅有形代理折肢/尾摆，SurfaceSwim不播步行，water_weight与ik_weight互补；未声明三物种骨动画或实际足部IK完成。新入口为F6 scenes/tests/animal_water_lab.tscn；Inspector water_settings/layout及其Resource属性是唯一P07配置；脚本无硬件API，事件尚不桥接Feedback或战斗。P07.2需完成Bank验收、真实水面母体动画/支撑连接、三物种浅滩与失效补测，再由用户验画面；不自动执行。

## P06可选动作位移端口（2026-11-18）

`resources/animal/p06_attack_profile.tres`唯一持有新攻击的windup/active/recovery时长、蓄力后归一化轨迹节点和地面/水中累计位移。AnimationSet.resolved合并显式新增clips，并从profile派生duration/charge/close/marker，离线烘焙读取同一资源；新增字典/数组深拷贝后再派生，原P06源字典和P04共享资源均不写入，专门断言已覆盖。空的旧AttackProfile不启用该端口。

`AnimationDriver.prepare`仍只推进一次动作时钟；`ActionMotion`保存每实例锁定朝向、actor_id/spawn_generation/attack_id、原点高度与本tick世界位移段，跨节点时分段，按smoothstep采样。`AnimalActor.advance`互斥选择Motor.advance_action、原advance、advance_fall或stop，再采动画/支撑/事件；不会叠加原Mother位移。`Motor.advance_action(actor,motion,profile,tick,dt)`验证身份、使用原CharacterBody整身move_and_collide及可步行接触余量滑动，非地面阻挡返回取消；落地/中断重力复用既有gravity/max_slope/collision_margin。Motor的统一tick断言约束各入口，多个内部碰撞求解仍是同一次推进。

`Motor.grounded`在动作端口使用自身airborne状态（move_and_collide不刷新CharacterBody.is_on_floor）；普通路径仍返回原is_on_floor。`advance_fall`负责空中硬直/死亡时下落，正常控制恢复后原advance继续重力，落地清airborne。stop保留必要下落状态，显式reset清状态；ActionMotion.cancel清待执行段，Clock.cancel清窗口。原M05/MotherBurst代码与原27项生产策略轨迹不改，默认旧实验63项合同保持。

P06普通水中摆放先执行原body/back/tail水线计算，随后SurfaceHeadAlignment只旋转neck_01，使用校准皮肤嘴尖坐标绑定head骨，不改父级/模型位姿。水中攻击接受时捕获已有模型局部摆放，攻击/取消下落中冻结高度补偿，避免把Motor真实跃起抵消；结束后渐进恢复常规水线与颈头校正。动画骨root保持原地，只有Motor写角色根；新攻击有效窗仅身份化诊断，CombatAdapter仍惰性，无伤害结算。

验证：29头部/蓄力/轨迹/墙阻/落地/重置/源资源只读检查、27原运动、63实验合同、40旧动作、25姿态回归通过。当前普通水面只抬头、地面突进1m/水中1.3m和约.45m峰值均有实测；GPU/网格观感/真实水体与设备UNVERIFIED。初次备份.gd携带class_name导致导入冲突（exit0不代表通过），改自有备份扩展名.gd.txt后正常，未手改.godot缓存。精确日志：`logs/agent_workflow/p06_attack/summary.json`。

## P05.3生产策略直接复用（2026-11-18，当前）

local_avoidance.gd现在extends生产mother.gd，不覆盖advance/_steer/_navigate/_find_bypass/_release_corner/_safe_fraction，也直接使用其MotherBurst。只覆盖_ready（实验场不建立生产路网）、_is_clear_from/_contact_tangent（整身物理后端）并暴露state/release_used_m只读诊断。基类及MotherBurst源码diff=0，原默认值仍唯一来源；profile.main_movement_overrides空字典可显式覆盖，21个旧实验属性保留但不再控制运动。26个生产Parameter ID仅增继承消费证据，旧默认/正式设计不变。

虚拟Mother隐藏且无实体碰撞，Motor每tick同步真实位置→调用原advance→取得XZ位移/目标yaw→整身验证后提交CharacterBody物理移动。若yaw只在角落释放后合法，先以旧朝向扫掠移动，再在实际终点验证yaw，避免先装转角导致穿透恢复。所有接触法线都检查，walkable地面接触不能掩盖后续躯干/尾壁接触；候选姿态/实际扫掠/终点均查，实际零位移旋转额外采样中间yaw。保留原side与turn独立通道、quick_turn_pressed，Q实验键发送急转边沿，Shift仍由原MotherBurst执行；P05不接攻击结算或生产返回图。

中断调用原clear_motion以保留burst cooldown；显式reset才调用原reset_actor清冷却。Actor动作/身份/反馈链保持，旧proxy动画/NoiseEvent仍消费实际位移。tests/animal_main_movement_test.gd是当前权威检查，旧motor/integration两个入口转发该suite；原48/22测试全文保存在logs/agent_workflow/p05_main_strategy/*.gd.txt，不删除历史、不声称旧参数假设仍适用。

最终27检查通过：空场前进/倒退/组合转向/松键位置差<2mm、yaw差<1e-4rad，dash/quickturn与原Mother对照；1m头可过/躯干不可过开口被整身拒绝；20m正面墙绕行；2m窄渠受限转向后可倒退退出；4m已确认岔口从其内部驶入右支；中断/重置/冷却与反馈合同保持。P01 63通过，修复后import/12帧0。初始3个动态属性类型推导Parse Error（exit0不算通过）明确类型修复；初版几何测试未等静态体同步、又在岔口外错误确认分支导致2失败，更正测试前提后通过，原失败保留。测试引擎执行累计远低于5分钟，不扩展画面/硬件/全关卡回归。详见logs/agent_workflow/p05_main_strategy/summary.json。

## P05.2实现与自动验收（2026-11-18，当前）

local_avoidance.gd按Mother._find_bypass/_release_corner适配：保留goal/候选heading/选侧，探测距离max(look_ahead,abs(drive)*speed*anticipation)，明确转向先试请求侧；候选扇形、转弯速度折扣、身体保持原朝向的安全侧移、预算角落释放。CharacterBody.test_move查询整组凸盒；可步行坡法线不当侧障碍。旋转仍Motor.rotate_safely，新增offset/apply=false用于纯虚拟移位后的中间yaw验空，不写根。角落速度另受剩余距离/dt硬上限，预算按实际水平距离消耗。只做局部通行，不迁移territory/返回/关卡路径图或水陆AI。

Motor仍每tick单次move_and_slide，Legacy默认/进退转向及旧数值保持。avoidance_enabled可关闭策略；48项body/inertia测试复制配置并关闭策略以固定墙前停止等前提，另22项策略开启联动测试含三物种前绕、母体倒绕、封闭死角、角落提案限速/预算/纯查询不改位姿。未将旧受阻断言改为绕行以掩盖碰撞退化。

motion_animation_driver.gd替换实验空端口，生成只写四肢rotation的proxy_walk库，MANUAL模式由Actor物理tick推进。实际水平速度/参考速度→clamp(min_rate,max_rate)，负身体向速度逆播；离地/近零停播复位。无根轨道/AnimationTree/攻击钟。motion_event_bridge.gd复用NoiseEvent.create生成ground_movement/ENVIRONMENT_DISTURBANCE，限频/强度来自Resource；Lab连接noise_emitted消费并展示。clock/count重置不清，缓存/步态在release/reset/失焦清理；不是音频播放器或硬件反馈。

新增16个Resource字段/稳定ID，默认源AnimalProfile，唯一实验配置lab_config.tres；避障种子参考Mother，噪声8m/.4s沿原Emitter种子，代理步态为提案。4旧ID增消费/历史，新增F-P05-LOCAL-AVOIDANCE/F-P05-MOTION-FEEDBACK，正式UNKNOWN/PROPOSED保持。参数JSON按不可变原文从左到右组装，先解析/查重再写，旧注册证据保留。

import0、运动48/48、联动22/22、P01合同63/63、实验12帧0。三物种前绕终点分别(2.036,.276,−9.028)/(2.391,.351,−10.985)/(2.107,.151,−10.867)，母体倒绕(56.431,.275,16.126)；旧dt停止距离不变。游戏检查00:52:09—00:55:07约3分钟；最后预算上限增量后只重跑关联22项。证书/user settings拒写告警保留；画面/脚接触/设备/GPU性能UNVERIFIED。命令/退出码/清单见logs/agent_workflow/p05_2/summary.json。

## P05.1增量（2026-11-18，优先于P01历史）

Legacy默认及移动转向修复：LabInputGateway.legacy_mode默认true，UI实时显示当前模式，按钮Legacy / Camera。旧Motor以turn×braking_angle伪作朝向差，满转向且有速度时触发大角差omega=0门禁；现该门禁仅native，Legacy直接omega_target=−turn×turn_limit，参照Mother._steer的轴语义，转向反向先按turn_brake降到0再反向加速，前后进退保持独立。既有角加减速/高速限转/碰撞全部保留，无参数调值/生产替换。48项运动检查含前进/倒退×左/右四组合、默认Legacy、显式Camera回归，旧实现6失败、修后0失败；P01合同63项0失败，导入/12帧0。详见logs/agent_workflow/p05_legacy/summary.json，视觉/设备仍UNVERIFIED。

坡道正面不可上修复：原build_fixtures对Ramp设置rotation.z=.3，沿+X可爬升，但从出生区沿−Z接近会撞立侧面。改为rotation.x=.3，坡道沿−Z上升；唯一Resource默认fixture_positions_m中Ramp.y由.65改.399973m，按floor_top+depth/2*sin(angle)-thickness/2*cos(angle)让低端表面接地（误差<1微米）。尺寸5×.4×4m、角度.3rad、Motor.max_slope_rad/逻辑碰撞均不变。新增入口Label3D。运行源码只改animal_lab.gd/lab_config.gd，不改Main/生产/Motor。

定向证据：旧+X方向接近测试38项通过（maxY1.85784m），按用户确认的正面−Z接近复现38项中2项失败（终点z≈−.799499、maxY=.28m）。修后38/38通过，终点(−10,.275943,−11.15865)，过程有坡面支撑且maxY1.460244m；import/实验12帧exit0。旧36项碰撞/脱困/停止距离回归保持。仅覆盖母体代理的该路线，不扩大为三物种/视觉接地/硬件验收。命令/失败/哈希见logs/agent_workflow/p05_ramp/summary.json。

碰撞卡死修复：对照`mother.gd:259–332`的保留接触意向/贴墙切向/受阻时允许倒退。原native模式只沿heading给速度，转向失败时朝向差又令drive=0，导致贴墙改向和退离死锁。现rotation_blocked后进入_releasing_turn，target=limit_length(request)*min(requested_speed_mps,contact_release_speed_mps)，在朝向差低于原braking_angle或无输入/legacy/reset时清除；避免逐tick转向通过/拒绝交替令退让中断。短冲在退让时取消，惯性仍a/b*dt，平移仍只一次move_and_slide。Legacy全转向不再清signed forward。新contact_release_speed_mps默认.8m/s参考现有Mother.corner_release_speed，但独立新ID且正式UNKNOWN/PROPOSED；旧速度/阈值不变。

新增3项：贴墙斜向仍滑动、滑动头部不穿墙、原生退离输入解除转身死锁。旧实现36项中2项失败，修后36/36通过；导入/实验12帧exit0，停止距离不变。初始备份误用.gd导致同名全局类被扫描，已保留为.gd.txt并重新导入；失败日志不删。首轮退离测试未过，增加接触释放状态后通过。用户要求自动避障沿主游戏基线完善；当前仅适配接触原则，完整_find_bypass/_release_corner候选策略未迁移，不能称完整自动绕障。证据`logs/agent_workflow/p05_unstick/summary.json`。

AnimalMotor.advance(actor,intent,profile,tick,dt)每物理tick一次，configure建立torso/head/tail凸盒和坡度/safe_margin。速度以m/s经a/b*dt趋近目标，角速度独立加减速；大角差先制动，高速降低转角上限。短冲由run能力、上升沿、duration/recovery约束，与平移共用一次move_and_slide，不直接改位置。重置/出生允许Motor直接写Transform；stop/release清运动/短冲缓存，不清单调ID。

rotate_safely按最大鼻尾半径细分yaw；每段候选盒在XZ按弧长扩张，保守覆盖中间姿态，Y仅剔除safe_margin接触容差；排除自身RID，只查身体不查Area。失败保留最近安全姿态。层矩阵沿用world6/actor7/target8。前方中心支撑射线缺失时snap=0，施重力进入Airborne；根保持直立，无骨骼支撑姿态或step-up。旧Collision按钮仍仅预览torso；头尾盒用编辑器Visible Collision Shapes检查。

AnimalIntent增加move_world/look_delta、legacy/turn/forward、sprint/motion_paused与attack边沿。IntentAdapter.from_legacy(Dictionary,owner)只读取原网关输出，get默认取值，turn缺失回退side，unfocused当暂停并丢弃运动/攻击。LabInputGateway可注入legacy_gateway，默认纯键盘不启动设备；生产未接。TAB切角色、右键绕Y观察、Shift短冲、Camera / Legacy切模式。攻击仍action_pending，不新增伤害。可选动作字段不是完整P06调度器。

Motor之后将actual_velocity_mps/distance_m/grounded/tick送AnimationDriver/EventBridge.snapshot；available仍false，不播骨动画、不发NoiseEvent或触觉。P05.2需要真实消费者和人工闭环，不能将字典当作声音/步态已完成。水/战斗/交互端口仍未实现。

最终33项物理检查通过；P01合同63项通过（短冲增量前），最终import/实验12帧exit0。30/60/120Hz停止距离1.557334/1.582223/1.594668m。覆盖起停、180°、墙转、平移/短冲撞墙、窄渠倒退、坡面、台阶受阻、离地、角色/Area和暂停失焦。失败与修正保留日志；游戏检查00:06:47—00:10:46，未超过5分钟。系统证书/用户设置拒写告警不代表GPU或硬件通过。完整清单/命令/退出码见`logs/agent_workflow/p05/summary.json`。

## P01接口与实验入口（2026-11-17）

入口 `scenes/tests/animal_lab.tscn`，配置 `resources/animal/lab_config.tres`，`scripts/animal/` 下 Resource 导出为唯一默认源，tres 只覆盖豹/蜥形体及物种能力。AnimalProfile 包含 RigMap/AnimationSet/AttackProfile/InteractionProfile；空骨映射、动作阶段与交互规则表示不可用。Dimensions、LandMotion、WaterMotion、Turn、Animation、Combat、Interaction、Debug 分组；body_radius_m/body_length_m只从body_size_m派生。能力列表为将来配置，不表示已实现。

`LabInputGateway.read_intent()` 输出归一化 AnimalIntent；`IntentAdapter.set_control_owner/submit/consume/clear` 保证 Player/AI 互斥。`AnimalActor.advance(delta,tick)` 断言单调 tick，依次消费意向、能力拒绝、动作钟、Motor、Water/Animation/Grounding、Combat、Interaction、Event。端口 `sample/request/clear` 当前只返回未实施，不查询命中、不写 AnimationTree、不发反馈。Motor.advance/reset_pose 是唯一根位姿入口；P01 不产生位移，期望速度与 motor_pending 明示诊断。没有新增物理回调或旧 Mother.advance 双推进。

State 独立持有 Life/Locomotion/Action、动作时间、未设定HP、交互引用及单调 attack/interaction ID。identity 为 actor_id+spawn_generation+attack_id+interaction_id；reset 先取消/清输入，再增加 generation 并回出生点，不清单调ID。重生获得新 actor_id。暂停冻结动作钟，失焦取消动作/输入；切物种先释放旧交互。`LegacyFacade` 是未接线草案，默认关闭，只读旧状态/单向 begin_return；不转译未知 receive_attack 签名，不驱动旧 advance。

碰撞仅实验层6世界（mask7）、7角色（mask6|7）、8靶（mask0）；生产1/2/3/5不改。VisualRoot形体与逻辑盒独立，无展示scale改变碰撞。Skeleton3D/AnimationPlayer/AnimationTree、显式 MouthSocket/GrabSocket/CameraAnchor 为空接口，RigMap未授权其位置用于结算。水面为可见几何，不宣称已有深度采样。

自动验收：import退出0（用户目录编辑器设置拒写告警）、63项合同0失败、独立场景12帧退出0；系统证书ERROR保留。参数24新ID/3公式，原941ID/39公式不改；新值PROPOSED/UNKNOWN，静态校验0错误/51告警，未采完整默认运行值。详见 `logs/agent_workflow/p01/summary.json`。主场景及所有旧运行源码未改；“feature off不影响生产”依据隔离依赖和零旧源码diff，未执行完整生产玩法回归。

人工步骤：编辑器打开AnimalLab并F6，检查三种成对代理与全部地形；按W再点击Next，面板旧角色期望应归零，新角色须重新按键；Player/AI互切，Reset/Respawn仅影响选中角色；Pause/Collision检查时间冻结与逻辑盒；在配置关闭enabled后F6无模拟。画面、坡/墙角/窄渠通行、最终骨骼/动画、设备/1080p性能均UNVERIFIED；P01未实现运动，不能用这些代理进行完整通行验收。下一编号需用户另行指定。

## P00真实窄渠补测（2026-11-17）

本次只读审计，未改变地形/路径/碰撞或数值批准。原登记B/B_branch带宽3.8不是实体净空；真实Main内存实例沿原中心线132/52处、每处在y=.075/.35/.625向法线两侧各射12m（mask1），552截面中400两侧命中，其余保留未界定。最小有限采样宽B=3.58166（中心-15.95,.35,-2.21875，底部y=.075）、B_branch=3.77765（中心-22.52949,.35,-4.757751，y=.075）；完整碰撞体路径/命中坐标见BASELINE与`logs/agent_workflow/p00_2/channels-measured.json`。这是采样结果，不宣称全水道连续绝对最小值。

184处原母体朝向/180°姿态均clear；45°静态放置B_branch有4处不clear（index9/12/13/14），保留为新Motor/体型迁移风险。分别选两路线身体中心高度最窄且原朝向clear的代表点，原Mother.advance执行前进2s/停步45°/停步180°/自主返回共8项，逐步0重叠；原begin_return分别15.70/12.27模拟秒到真实幼体半径，reason=reachable: mother。未逐段人工遍历，视觉尾部穿岸/完整路线仍UNVERIFIED。

Godot4.7.2真实物理补测退出0，证书存储ERROR保留；隔离start_live=false、临时UDP、停Main自动物理推进，仅定向手动调用原Mother一次/tick。母体逻辑盒1.6×.55×2.8与可见鳄长7.189仍不同，不改既有行为。本次生产Main占用碰撞层1/2/3/5；层4及6–32仅在本快照未见占用，不是全库预留保证。

- Document ID: PK-M06-07-IMPLEMENTATION
- 标题：世界与导航技术实现
- 文档版本：1.0
- 设计状态：UNKNOWN
- 实现状态：IMPLEMENTED
- 权威状态：当前用户明确原则/源码事实/历史提案分列；不以实现代批准
- 证据来源：terrain.tscn、cover_dressing.tscn、gameplay_zones.tscn；waypoint_routes/gameplay_zones/semantic_zone/waypoint_debug/jaguar_motion
- 最后验证的 Git commit：296df9b2b67526bdf9a038cf0c8d9099790445b5
- 最后验证日期：2026-11-15（Asia/Hong_Kong）
- 相关模块：M06-07
- 状态对象：本系统当前原型的功能代码范围；三类文档一致，不以未验收代替代码缺口
- 验证状态：静态场景/引用与隔离启动；全路线/视觉UNVERIFIED

terrain有3813个节点声明，含1999个MeshInstance3D、447个StaticBody3D、1138个CollisionShape3D、12个Marker3D；cover_dressing另353个声明，含实体遮挡与装饰。数字是静态声明，不含全部运行展开。不存在NavMesh/NavigationAgent主实现。

SemanticZone是@tool Area3D，导出zone_id、priority、environment_kind、haptic_environment、cover/noise倍率；点包含测试使用BoxShape本地坐标。GameplayZones专属MotherProbe跟随非物理母体，按区域优先级判重叠，get_exposure_at还提供即时位置查询。

Waypoints在Mother内部运行时建立，基于手写点/边、地形表面、角色半径、坡度/台阶与实际扫掠；request_path返回ok/reason/points。直接通路可先通过，不能直达再图搜索；无路不随机瞬移补救。

JaguarMotion把已有路径交给旧Jaguar或J01测试球连续走，维护步长、转向、blocked/reason，不负责感知或目标评分。WaypointDebug只在开发显示时提供预览/数字快捷测试；测试起点可能瞬移，不可当正常角色导航行为。

地图语义上下文供感知、噪声、相机、反馈读取，区域不直接决定命中或关卡完成。脚本与节点名依赖Main/TerrainRoot等既有结构，后续编辑须保留。

## O06 缩短独立开场水道（2026-11-24）

调整 `opening_bay.tscn` 的实地几何。浅滩中心保持在 z=31。避难湾、绕后路口和下游端点沿 z 前移 17.3 m，回程洞及其引导弯整体前移 7 m。同步调整岸线、水面范围、引导曲线及标记，回程洞仍用原多边形断面。湾底和浅滩采用原水深。开场序列、俯视灰盒和操控夹具共用这份场景。

