# 洪泛地图、遮蔽与路线

## 给设计者 · 守护副本 G01

母鳄从两只幼体旁出发。引导母鳄游向岸边，沿途可看见原有的水面、树根和泥岸。

## 给 Agent · 守护副本 G01

`GuardMap` 提供幼体起点快照、世界坐标的陆面与水面点查询、遮挡射线、环境样本及巡逻和撤离候选。实际路径和通行仍由动物求解。候选来自场景指定的地标，物理水体复用 Main 水面。实图登岸、候选整段路径和窗口观感 UNVERIFIED。

## O01 独立开场新浅湾

白木是掉队幼体旁的辨向标记。蜥从白木一侧贴岸来，豹岸在转身后的另一侧。主池留出整只母鳄掉头的空间，浅色水底提示豹岸旁可以借水。西侧水路通向芦苇湾和下游，幼体沿水撤入湾，豹沿东侧干岸退走。

绕后入口在避难湾下游侧。先游过芦苇湾，从芦苇旁向东转，再沿实心泥岸另一侧折回上游。沿东侧狭道走到尽头，顺着弯道穿过回程洞，直接回到西侧主水道。岸线在洞口以北合拢。[俯视简图](../../../docs/opening/BAY_MAP.svg) · [试玩单](../../../docs/opening/PLAYTEST.md)

回折弯接续湾后横段的宽度，入洞弯接续洞身的宽度。两处内外岸沿同心圆弧转向。洞顶从入洞弯后开始，俯视能看清水面转向。母鳄可沿岸线从路口一路保持前进，穿过有遮挡的回程洞。

浅滩到避难湾约 35 米，比原布局短约三分之一。湾底、芦苇和绕后入口同步前移，母鳄仍能穿过湾停在路口前。回程洞随岸线前移，保留原洞身和转弯空间。

场地按 Main 实际展示的动物体型布置。白木、浅滩、避难湾和下游由较宽的西侧主水道串联。绕后路线的湾后横段和东侧回折后的直水道都较窄。母鳄在回折弯摆正后顺着岸线游，终点在泥岸中段的芦苇旁。回程洞两端的水面相通，俯视画面的菱形标出洞里母鳄的位置。豹岸仍贴近浅滩。

第 7 幕护送走西侧主水道。两端回程洞口在护送期间封闭，入湾交接后恢复通行。

第 8 幕在芦苇旁的路口持续前进，母鳄会转进东侧窄道，沿回折段和回程洞游回西侧主水道。可以左右转向接管。岔口之后以空气墙封住下游，团聚完成时撤去碰撞。

## P 系列设计｜通道、浮游与近身空间

- **尺寸与通道（P00、P01、P05、P14）**。体型以地图空间为准。墙角和窄渠要考虑吻部转弯扫过的空间，也要让整个躯干通过。动物已贴住另一只时可以沿接触面转开或后退；墙和其他新遇到的障碍仍会挡住去路。
- **水面与岸线（P07、P10、P14）**。浅水中脚下有支撑时可以涉水，水变深且失去支撑后开始浮游。独立水陆实验可试正退过水线及上岸。主关卡验收集中在水面移动、遭遇和返航，后续岸线制作与验收已取消。当前范围是基础水面游泳，潜水和水流玩法已移出范围。
- **怎样比较（P01、P15）**。平地、坡面、窄渠、浅滩、深水和有遮挡的目标可在独立场景分别检查。压力场同时放一只母鳄、一只豹和四只蜥；泰加蜥可切换基线、偏重、灵活三档，对照起步和停下的差别。压力场的结果只覆盖该实验路线。

[实验场与岸线范围](../../../docs/TDB_ANIMAL_SYSTEM_PLAN/STATUS.md) · [三档调参及运行方法](../../../docs/TDB_ANIMAL_SYSTEM_PLAN/MANUAL_TUNING.md)

主关卡的活体动物使用当前躯干盒派生近身核心。接触后可以后退或沿边转开，地形仍保留原碰撞和支撑。

P11 水面攻击在原 WaterVolume 的深水区提供母鳄→泰加蜥与母鳄→美洲豹两组预设。起始水线由既有浮力参数与物种身体高度求得，等两者进入 SurfaceSwim 并达到碰撞边距内才开放首击。原水面跃咬动作负责轨迹。

P11 贴住动物核心时，向外后退、沿接触面移动及不会加深接触的转向可继续。已有核心使用起始接触法线及深度比较，转向沿途采样。墙壁及新核心始终参与原扫掠。

P11 独立场景按三种已选模型中立姿势的实际蒙皮拟合头、躯干和尾部。地形与三段完整形状碰撞。动物之间可压进彼此外轮廓，接触对方的躯干核心时才受阻。核心保留躯干高度，横向和纵向各用原躯干的 65%。豹扑贴近矮目标时以起扑高度查询水平阻挡，达到核心后提前停止推进并自然落下。

P09关卡实验中，豹落水后浮游，已验证从F区岸边进入水道。实验沿用地图现有水面及领地规则。水陆过渡由共享Motor和Probe计算，全部上岸点和长程巡逻仍需人工走查。

P09独立豹实验保留P01逻辑身体尺寸，不随新展示模型暗改碰撞。扑击先检起跳航迹和落点各身体逻辑区域支撑；接受后锁定方向，由共享Motor执行分段轨迹，途中新障碍仍会取消，落空正常恢复。只对显式trajectory_owns_height使用给定弧线高度，蓄力未离地不误报Airborne；旧母体重力路径保持。

P08.2为覆盖全动作期间嘴部经过的范围，Motor只读导出每次advance_action中实际碰撞求解后的根位姿节点及tick，reset使其失效。P08直接消费这些节点扫掠，低帧水面跃起保留中间弧线；不改变运动、碰撞参数或根写者。82项含弧线内/首尾直线外靶检查通过，画面待人工。

P08.1实验接回P06 AttackProfile原陆地突进和水面跃起，资源的阶段与两条轨迹均未改。Motor仍唯一写根；其motion.identity与Resolver映射ID对齐，避免有效攻击被误当旧动作取消。靶点高度从既有地面顶面、角色半高和嘴偏移推导，未改碰撞尺寸。完整陆地轨迹与水面动作/取消自动通过，视觉未验。

P07.3校准实验场母体固定的躯干、头、尾碰撞盒，使宽和长接近模型参考包络。坡面与平台的接面已对齐，持续向前可完成上岸并恢复陆地速度。Collision按钮可直接显示实际三盒，便于人工检查模型与碰撞范围。盒体是保守近似，动画极端姿态的贴合仍待人工确认。

## P07.2 水陆判定与上岸（2026-11-18）

可涉水支撑必须接近浮游水线下的身体底部。角色接触深池底也能重新浮起。斜坡上的躯干碰撞与三点探针共同决定支撑，防止沿坡退水时反复切换。上岸检查起点头顶空间，再用整身向下找坡面，验证落脚与路径后逐步推进。稳定触地后回到陆地。源水体移除、受阻或重置会清理上岸状态。

独立实验场的母体骨架动画和脚部支撑读取同一物理状态。豹与蜥为有形代理。三种动物均通过实际水陆往返检查。视觉与实体设备待验。未调整已登记参数及既有AI水域许可。

## P07.1 真实水陆实验（2026-11-18，PARTIAL）

玩家仍传递意向，AI水域许可与生产场景不变。独立 `animal_water_lab.tscn` 中，水必须显式注册为水平 WaterVolume；胸、腹、盆各采水面与实际支撑，查不到底部时显示 UNKNOWN。有支撑先涉水，深水且支撑不足持续达到进入时间才游泳，返回浅水使用不同阈值和退出时间。浮游用带阻尼的竖向弹簧、独立侧向阻力和转向，经整身碰撞求解后提交，不能钉死根高度。

上岸先检查前方落脚、坡度、身体各角高度、头/躯干/尾完整空间和路径阻挡，再由同一个Motor推进；受阻、超时、水体失效或中断应返回浮游。水边沿事件只发一次，重置保留事件单调ID。动画与脚支撑权重消费同一水态；当前三物种采用有形分段代理，不能视为正式骨动画/脚IK验收。母体P06真实水面骨动画连接、豹/蜥正式动作仍未验收。

自动检查56/58通过，原合同63通过；低顶处Bank重复进入与正常坡岸未实际进入BankTransition仍失败，故整体PARTIAL。坡面自然涉水上岸/退回深水通过不代替Bank验收。28个新ID、2公式均PROPOSED/正式UNKNOWN，唯一入口为p07_water_settings.tres及p07_water_lab.tres的Resource属性。视觉、三物种完整浅滩往返、实体设备UNVERIFIED。详见任务历史P07.1及logs/agent_workflow/p07；达到两轮Bank修复上限后停止，不执行P08。

## 后续水陆功能范围（2026-11-18）

后续动物水陆任务只要求基础水面游泳、涉水和受碰撞约束的上下岸。WaterVolume提供水面高度、法线与底部/深度采样，WaterProbe据支撑与浸没率平滑切换状态；维持已有AI水域许可。动物系统计划的能力、状态、动画、输入、接口与验收清单已按该范围统一。本次仅更新要求，未实现P07或改变运行参数。

## P06独立实验：蓄力突进与水中跃起（2026-11-18）

最新数值增量：用户要求降低跃高，水中路径峰值.45→.25m，下降节点.25→.14m；前冲1.3m、动作时序/地面路径与普通游泳摆放不变。实测峰值.2500877m、前冲1.3002455m，29项定向检查通过；下方原.45m描述为初始实现记录。唯一配置仍为p06_attack_profile.tres，同一Parameter ID历史保留，具体种子PROPOSED/正式UNKNOWN；视觉UNVERIFIED。证据：`logs/agent_workflow/p06_jump_lower/summary.json`。

用户要求攻击有明显蓄力张嘴、突进咬合，水中还要跃起。P06实验按一次Space自动蓄力约.3秒，再突进咬合并恢复，完整约1.1秒；地面前冲1m，水中前冲1.3m/跃高.45m后落回。按键释放不会取消已接受的这次蓄力；X/受伤/死亡/失焦/重置或墙阻可以中断。以上为PROPOSED实验种子，不改生产攻击或批准新平衡。

所有真实位移仍由Motor执行。动作时间、阶段与路径来自单一AttackProfile资源，动画保持原地并跟随同一物理时钟；不能只让模型滑到角色前面。角色朝向在动作接受时固定，整身原碰撞体沿路径扫掠，不缩身体、不穿墙；低帧跨过多个路径关键点时仍逐段求碰撞，不能省略跃起顶点。碰墙关闭诊断查询与后续动作位移；空中取消会由Motor继续下落，重置使旧动作身份失效，单调攻击ID保留。

普通步行.7m/s、游泳/Shift/急转等原速度和P05/生产策略不变；新端口只由P06派生资源启用。水面仍为SIM展示片，跃起相对实验地面根基线，不是真实浮力/水深探针；没有伤害、抓捕、触觉或P08/P14接线。定向29项及27移动/63合同回归通过，视觉、真实水岸及硬件仍UNVERIFIED；完整证据见`logs/agent_workflow/p06_attack/summary.json`。

2026-11-18验收更新：用户明确“将P05记为通过”，P05及其补批记COMPLETE/USER_CONFIRMED；下方等待人工与失败记录保留为当时证据。此为用户对当前P05的汇总验收，不把它扩展为Agent独立设备/触觉/GPU测试或数值正式批准；实现、参数、运行入口和已知物理净空限制均未改变。本轮仅登记通过，不执行后续编号。

## 2026-11-18 P05.3：按用户要求直接使用主游戏移动策略（当前）

用户反馈头能过而躯干卡住、窄处转向卡住、正面墙不绕行和岔路转不进，并要求完全按主游戏策略。本轮取代下方P05.2近似算法：LocalAvoidance直接继承生产mother.gd，执行同一advance/_steer/_navigate/_find_bypass/_release_corner/_safe_fraction和MotherBurst；不再复制或简化候选规则。默认移动、前进倍率、转向响应、贴墙滑动、冲刺/急转、冷却均继承主游戏原值。

唯一适配是新身体的物理接口：查询整组头/躯干/尾凸体的候选朝向、扫掠与终点，检查所有接触，不让首个地面/头部接触遮住躯干侧壁。真实转向仍验证中间姿态，角落释放后才成立的转角不能提前装到旧位置。隐藏虚拟Mother只计算策略位姿，Motor是唯一真实角色位姿写者，并保留坡度、重力、floor snap和实际位移反馈。

旧P05实验a/b、转弯半径、避障种子保留为历史值，当前不消费；不要再用它们调当前运动。main_movement_overrides默认空字典，直接继承已注册生产Mother导出默认，仅显式实验覆盖放入此Resource属性，无第二份默认表。前进现按主游戏3×1.5=4.5m/s，松开水平移动按主游戏停止，而不是沿旧实验制动距离滑行。相机方向选项也转换成同一主游戏输入协议，不运行第二套避障。

27项生产轨迹/短动作/整身几何/中断检查和63项合同通过，视觉/实体设备仍UNVERIFIED。头宽能过不代表1.6m躯干可过；放不下整身的开口保持受阻。窄岔路需在已确认的岔口上下文中选择路径，不能把尚未进入岔口的位置强行当作可原地转90°。真实现场四类问题仍需用户F6复验，不据有限测试承诺任意尺寸通行。下方48/22及旧停止距离为已替代策略历史。

## 2026-11-18 P05.2：主游戏局部避障与实际运动反馈

实验角色现在沿主游戏Mother的方式提前探测通路、按细角度搜索绕行方向、保持选侧，并优先响应玩家指定转向。前进和倒退均使用相同局部策略；长身体转不动时，可尝试有空间证明的侧向移动或短距离角落释放。释放有速度和距离预算，封闭死角仍受阻；不会缩小身体或传送。LocalAvoidance只给方向/速度建议，Motor仍唯一执行位移和中间姿态碰撞检查。默认Legacy，原三物种速度、尺寸、加减速值保持；新增种子均PROPOSED/正式UNKNOWN。

碰撞后的实际水平速度现在驱动分段代理四肢的AnimationPlayer：有支撑时播放Walk/Reverse，倍率按参考速度限制在0.65–1.45，近零或离地切Idle。没有根运动轨道，不写AnimationTree，不改P04资产；这是P05运动反馈，不代表P06完整动作树、脚锁或最终网格动画已完成。

地面移动通过共享NoiseEvent规范发出ENVIRONMENT_DISTURBANCE，并由实验场总线接收/展示；半径和强度来自实际速度，撞墙静止即停止移动噪声。事件带actor_id、spawn_generation和单调序号，重置不复用旧ID。不将地面事件冒充水声，不宣称真实音频或触觉已输出。

P05.2实现/自动验收完成：48运动、22避障/反馈联动、63合同检查通过。整体P05进入WAITING_MANUAL，三物种固定视角/路线手感和真实MediaPipe/双扳机/校准仍UNVERIFIED；headless不证明GPU/视觉/硬件。F6 animal_lab观察avoid状态、release累计距离、proxy片段/倍率与ground noise计数；暂停/失焦应清展示和动作缓存。本节优先于下方P05.1未实现描述，历史保留。

## 2026-11-18 P05.1：惯性运动与身体阻挡

2026-11-18用户最新方向要求：实验场默认Legacy身体相对运动，W/S前进/倒退，A/D转向，前进和倒退过程中均可同时转向，沿用主游戏转向输入语义；不因倒退反转转向轴。相机观察不改变身体运动方向。Camera模式保留为显式切换的实验选项，下方旧“默认相机方向”描述降为历史。转向具有角惯性，反向先制动过零，身体仍受长体旋转与平移碰撞约束。

实验坡道入口修正：从出生区一侧（+Z）进入，向−Z上坡，坡脚接平地，新增入口文字标识。旧坡道绕Z倾斜，玩家正面接近时实际撞到立侧面，不能据此认定Motor没有上坡能力。现在只修实验地形的朝向/接缝，不提高坡度阈值、不自动爬阶。新增从平地步行爬坡并过顶的自动验收，替代此前仅将角色放到坡上证明接地的不足；最终画面与脚接触仍待人工验证。

2026-11-18用户要求碰撞、自动避障等在主游戏现有系统基础上完善。后续以`mother.gd`的绕行、角落释放和保留接触意向为行为基线，按新身体接口适配，避免另起互相冲突的控制规则。当前修复已适配其接触原则：朝向被障碍限制时保留玩家世界方向，沿墙滑动或低速退离，为长身体腾出转向空间；全转向的Legacy输入也不能吞掉进退。该退让是临时接触模式，空场仍先转身，松开意向停止退让，不自动传送或缩小身体。原地朝封闭障碍持续输入不保证能绕过，当前尚未完整接入主游戏的候选绕行/角落释放预算。

动物在独立实验场逐渐起步、制动和转身。WASD请求相机水平朝向；右键拖动只绕场地观察，静止观察不旋转动物。Camera / Legacy按钮切换后，A/D变成身体转向，W/S进退，窄渠中先制动再倒退。Shift请求有时长与恢复预算的短冲，持续按住不永续重启，所有运动共用碰撞求解。参数均PROPOSED，三物种旧尺寸与requested_speed_mps保留，不改变生产母体的意向控制和自主回归。

头、躯干和尾由固定凸盒阻挡，旋转用保守包络检查中间姿态，墙边可能提前限转。角色互相阻挡，Area受击区不阻挡；低台阶明确受阻，不自动爬阶。坡度上限及前方支撑采样控制floor snap，离开支撑进入Airborne；根保持直立。骨骼脚探针、视觉坡面姿态、真实水体/浮力未实施，不把实验水色当水体模拟。

Motor唯一写根位姿；碰撞后的actual_velocity_mps/distance_m/grounded/tick送入AnimationDriver/EventBridge.snapshot。端口尚无真实动画播放率或声音消费，不能宣告脚步/噪声闭环。旧MediaPipe、双扳机和校准仍经原InputGateway归一化，再由单向适配读取，生产控制器未替换。暂停冻结tick并清缓存，motion_paused/失焦清动作与速度。

P05.1实现与33项物理检查完成，P01合同63项通过；整体P05仍PARTIAL，P05.2需补实际动画/噪声消费者及三物种固定拍/硬件验收。F6 `scenes/tests/animal_lab.tscn`；参数唯一入口仍为`resources/animal/lab_config.tres`，未覆盖值继承Resource默认。命令及失败记录见`logs/agent_workflow/p05/summary.json`。下方P01为历史。

## 2026-11-17 P01：独立动物实验场

实验场让开发者在平地、坡面、墙角、窄渠、低台阶、浅深水岸和可见/遮挡靶旁检查动物接口，不改变生产地图。鳄、豹、蜥各两个实例，共享物种配置但各自持有状态、控制权与出生代号。代理均有头、躯干、四肢和尾，明确标为 PLACEHOLDER；不是最终模型或已完成的动物动作。

WASD 只产生实验意向；按钮切角色/物种、玩家/AI、单体重置/重生、暂停和碰撞展示。切换先清输入、释放旧交互；AI 当前只发空闲意向。调试面板展示期望/实际速度、状态与动作钟、朝向、身份和拒绝原因。运动、采样、命中与动画本阶段只留接口，不能将静止代理当成通过运动或水陆验收。

唯一运行配置入口为 `resources/animal/lab_config.tres`（未覆盖字段继承对应 Resource 脚本默认）；新参数均 PROPOSED/正式 UNKNOWN。关闭 enabled 时实验场不生成模拟角色，生产 Main 不引用实验模块。实验层矩阵、尺寸和意向计算见下方注册表生成区域；画面、通行、设备与性能为 UNVERIFIED。

- Document ID: PK-M06-07-DESIGN
- 标题：洪泛地图、遮蔽与路线
- 文档版本：1.1
- 设计状态：UNKNOWN
- 实现状态：IMPLEMENTED
- 权威状态：当前用户明确原则/源码事实/历史提案分列；不以实现代批准
- 证据来源：terrain/cover_dressing/gameplay_zones场景、SemanticZone/Waypoints；Level01空间提案
- 最后验证的 Git commit：296df9b2b67526bdf9a038cf0c8d9099790445b5
- 最后验证日期：2026-11-16（文档一致性；数值采样2026-11-15）
- 相关模块：M06-07
- 状态对象：本系统当前原型的功能代码范围；三类文档一致，不以未验收代替代码缺口
- 验证状态：静态场景/引用与隔离启动；全路线/视觉UNVERIFIED

地图让玩家在开阔水面、根系暗渠、沉木交汇、泥岸与避难水域之间选择如何接近和脱离威胁。安全阴影深青蓝、威胁橙红是已确认视觉方向；A–G布局和具体尺寸来自历史扩展方案，当前有实现，批准来源仍有限。

当前七区可理解为A幼体巢区、B阴影根渠、C较开阔通道、D沉木交汇、E泥岸接近区、F强敌岸域、G浅水避难区。两侧通路可用于接近和断线，但“浅水/游泳”的具体生物动作和真实水深没有全部模拟。

## 遮蔽如何影响体验

躲在阴影里会降低被注意和水声传播的程度，但不会无条件隐身。实体树根、泥岸和沉木还会挡住视线或身体；区域颜色本身不是一堵墙。

例如从B慢行经过根系，敌人仍需视线与证据逐步确认；改走C大声移动更容易引起注意。退回G有机会重新隐藏，但这不代表已自动通关。

~~~mermaid
flowchart LR
  A["A 巢区"] --- B["B 暗渠"]
  A --- C["C 开阔水道"]
  B --- D["D 沉木交汇"]
  C --- D
  B --- G["G 避难浅水"]
  D --- E["E 泥岸"]
  D --- F["F 强敌岸域"]
~~~

这是区域关系说明，不是按比例地图或保证所有直连可通的导航图；具体路线由实际碰撞和航点结果决定。

## 已有与未知

已有地形、实体障碍、七区、遮蔽参数、航点路径和调试图。没有复杂生态导航或动态洪水模拟。多代文档给过不同地图尺度，当前地形按95×75紧凑方案实现，但是否满足空间体验需人验证。美洲豹J01的LAND/SHALLOW_WATER/SWIM是许可标签，不能当作真实水深测量。

<!-- PARAMETER_REGISTRY_GENERATED_BEGIN -->
## 数值档案（单一注册表生成）

整理日期：2026-11-16；历史调查基线296df9b（采样2026-11-15）。后续增量的实际commit、源码哈希、采样日期与验证范围以注册表及COVERAGE_AND_VALIDATION为准，不把调查基线当作所有条目的当前版本。

坐标、形状和层位标主要描述空间与技术边界；它们可间接改变难度，但不能把坐标更大理解为敌人更强。大量地形摆放记录保存在场景证据，未制造数千个平衡旋钮。

本节仅由[PARAMETERS.json](../../parameters/PARAMETERS.json)生成，禁止在这里另改一份数值。完整27项以上字段（类型、最小/最大、步长、场景节点、行号、依赖、历史、来源、备注）均按Parameter ID查注册表。正式设计值UNKNOWN表示没有独立批准证据；实现值不能自行升级为正式值。

实现状态VERIFIED仅覆盖条目明确记录的验证范围。运行时列汇集不同日期、对象和范围的证据，既有历史隔离INTRO/J01数据，也有后续Jaguar实验台及真实Main组合的隔离检查；必须结合每条runtime_effective_value的context、node、source与scope读取，不能混成单一当前值，也不代表整局动态流程、视觉或硬件通过。OVERRIDDEN表示某些实例有覆盖，须按上下文读，不能全局替换。

### 怎样读表

类别：A玩法，C战斗，E敌人与AI，G移动物理，H场景碰撞动画，I界面/视觉与感官表现，J技术配置，K调试。位置、索引、协议号与文件统计不是通用平衡旋钮。范围如来自export_range只约束Inspector编辑提示，代码另有clamp时才是运行限制。

### 类别 G

| ID／名称／用途 | 默认 → 当前实现 | 运行时有效值 | 单位／范围 | 增大／减小 | 设计／实现状态 |
|---|---|---|---|---|---|
| <a id="par-world-opening-bay-cave-guide-capture-distance-m"></a>**PAR-WORLD-OPENING-BAY-CAVE-GUIDE-CAPTURE-DISTANCE-M**<br>洞口引导横向捕获距离<br>局部洞口的横向捕获距离。第八幕整段同时计入一个前瞻距离，用于手动偏航后恢复引导。 | 1.2 → 1.2 | 局部 1.2 m；第八幕整段等于 1.2 + 0.85 = 2.05 m（静态推导） | m<br>UNKNOWN | ↑UNKNOWN<br>↓UNKNOWN | PROPOSED / VERIFIED |
| <a id="par-world-opening-bay-cave-guide-forward-limit"></a>**PAR-WORLD-OPENING-BAY-CAVE-GUIDE-FORWARD-LIMIT**<br>洞口急弯前进意向上限<br>弯道前进上限的最低值。第八幕遇阻脱困时复用作后退意向大小。 | 0.3 → 0.3 | 弯道下限 +0.30；第八幕脱困请求 −0.30（静态推导） | ratio<br>0…1 | ↑UNKNOWN<br>↓UNKNOWN | PROPOSED / VERIFIED |
| <a id="par-world-opening-bay-cave-guide-lookahead-m"></a>**PAR-WORLD-OPENING-BAY-CAVE-GUIDE-LOOKAHEAD-M**<br>洞口引导预瞄距离<br>决定曲线前瞻和第八幕重新捕获扩量。脱困目标后撤同一距离。 | 0.85 → 0.85 | 0.85 m 用于前瞻、整段捕获扩量及脱困后撤目标距离（静态推导） | m<br>UNKNOWN | ↑UNKNOWN<br>↓UNKNOWN | PROPOSED / VERIFIED |
| <a id="par-world-opening-bay-cave-guide-steering-gain"></a>**PAR-WORLD-OPENING-BAY-CAVE-GUIDE-STEERING-GAIN**<br>洞口引导航向增益<br>航向误差转为规范转向，同时参与转弯减速。 | 2.5 → 2.5 | 开场正式母鳄键盘自动转入、穿洞、松开及重新进入通过。实体操控 UNVERIFIED。 | 1/rad<br>UNKNOWN | ↑UNKNOWN<br>↓UNKNOWN | PROPOSED / VERIFIED |
| <a id="par-world-opening-river-bank-sections"></a>**PAR-WORLD-OPENING-RIVER-BANK-SECTIONS**<br>合场河口岸线横断面<br>每行给出接缝下游距、西岸水线相对 X、东岸水线相对 X 与岸顶相对水位高度。 | 代码仅声明，开场场景提供 13 个断面 → 13 断面，接缝水线宽 7.79 m。下游 9.8 与 13 m 岸肩顶分别低于水面 0.65 与 0.92 m | 接缝 Z≈106.70 m，断面覆盖 Z≈88.70…123.70 m。连接水道双向 12 条游线通过，原入场段 4 条通过。 | m<br>UNKNOWN | ↑增大岸线间距会加宽该位置的河道；增大岸顶分量会抬升岸坡。<br>↓缩小岸线间距会收束河道；降低末端岸顶使其沉入水下。 | PROPOSED / VERIFIED |
| <a id="par-world-opening-river-bed-depth-m"></a>**PAR-WORLD-OPENING-RIVER-BED-DEPTH-M**<br>合场河口中段及下游床深<br>接缝中心和下游末端的河床深度。上游从原开场 DeepBed 高度起连续过渡。 | (0.90, 1.55) → (0.90, 1.55) | 387 个水道实测点床面约 −1.5204…−0.9000 m；每 0.25 m 的相邻差最大约 0.01561 m。 | m<br>UNKNOWN | ↑对应段落河床下沉。<br>↓对应段落水深变浅。 | PROPOSED / VERIFIED |
| <a id="par-world-opening-river-inlet-bounds"></a>**PAR-WORLD-OPENING-RIVER-INLET-BOUNDS**<br>合场河口守护侧水域入口<br>在守护地图局部坐标内，补足旧地图轮廓到连续河口水道之间的水域。 | Rect2()；合场场景传入 → Rect2(-4, 7, 8.35, 8.001) | 合场河口水域宽度与实游断面对齐。独立守护入口范围为空。 | m<br>UNKNOWN | ↑扩大接缝可参与水域检查的范围，实体岸体仍挡住躯干。<br>↓收窄接缝水域，可能在实际水面内形成阻挡。 | PROPOSED / VERIFIED |
| <a id="par-world-waypoint_routes-clear_sample_step"></a>**PAR-WORLD-WAYPOINT_ROUTES-CLEAR_SAMPLE_STEP**<br>路径通行采样间距<br>路径细分段长上限，影响地面和碰撞查询密度 | 0.25 → 0.25 | UNVERIFIED | m<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / IMPLEMENTED |
| <a id="par-world-waypoint_routes-query_margin"></a>**PAR-WORLD-WAYPOINT_ROUTES-QUERY_MARGIN**<br>路径球体查询边距<br>路径碰撞安全余量；与母体自己的查询边距是不同参数 | 0.015 → 0.015 | UNVERIFIED | m<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / IMPLEMENTED |

### 类别 H

| ID／名称／用途 | 默认 → 当前实现 | 运行时有效值 | 单位／范围 | 增大／减小 | 设计／实现状态 |
|---|---|---|---|---|---|
| <a id="par-world-animal_lab-config-actor_layer"></a>**PAR-WORLD-ANIMAL_LAB-CONFIG-ACTOR_LAYER**<br>动物实验场 actor_layer<br>独立实验场接口/形体/布局配置；不覆盖生产。 | 64 → 64 | UNVERIFIED（仅定向合同测试覆盖部分消费；未采集完整导出值） | dimensionless<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-world-animal_lab-config-camera_fov_degrees"></a>**PAR-WORLD-ANIMAL_LAB-CONFIG-CAMERA_FOV_DEGREES**<br>动物实验场 camera_fov_degrees<br>独立实验场接口/形体/布局配置；不覆盖生产。 | 60.0 → 60.0 | UNVERIFIED（仅定向合同测试覆盖部分消费；未采集完整导出值） | degree<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-world-animal_lab-config-camera_orbit_rad_per_px"></a>**PAR-WORLD-ANIMAL_LAB-CONFIG-CAMERA_ORBIT_RAD_PER_PX**<br>P05实验 camera_orbit_rad_per_px<br>P05独立惯性运动/身体空间种子，不覆盖生产数值，不构成正式批准。 | 0.003 → 0.003 | UNVERIFIED完整默认采样；定向33项物理行为通过，非硬件/视觉验收 | rad/pixel<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-world-animal_lab-config-camera_position_m"></a>**PAR-WORLD-ANIMAL_LAB-CONFIG-CAMERA_POSITION_M**<br>动物实验场 camera_position_m<br>独立实验场接口/形体/布局配置；不覆盖生产。 | Vector3(22, 25, 29) → Vector3(22, 25, 29) | UNVERIFIED（仅定向合同测试覆盖部分消费；未采集完整导出值） | m<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-world-animal_lab-config-camera_target_m"></a>**PAR-WORLD-ANIMAL_LAB-CONFIG-CAMERA_TARGET_M**<br>动物实验场 camera_target_m<br>独立实验场接口/形体/布局配置；不覆盖生产。 | Vector3.ZERO → Vector3.ZERO | UNVERIFIED（仅定向合同测试覆盖部分消费；未采集完整导出值） | m<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-world-animal_lab-config-enabled"></a>**PAR-WORLD-ANIMAL_LAB-CONFIG-ENABLED**<br>动物实验场 enabled<br>独立实验场接口/形体/布局配置；不覆盖生产。 | true → true | UNVERIFIED（仅定向合同测试覆盖部分消费；未采集完整导出值） | dimensionless<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-world-animal_lab-config-fixture_positions_m"></a>**PAR-WORLD-ANIMAL_LAB-CONFIG-FIXTURE_POSITIONS_M**<br>动物实验场 fixture_positions_m<br>独立实验场接口/形体/布局配置；不覆盖生产。 | [Vector3(0, -0.2, 0), Vector3(-10, 0.399973, -5), Vector3(-4, 1, -7), Vector3(-2, 1, -9), Vector3(3, 0.5, -5), Vector3(7.2, 0.5, -5), Vector…（完整值见注册表） → [Vector3(0, -0.2, 0), Vector3(-10, 0.399973, -5), Vector3(-4, 1, -7), Vector3(-2, 1, -9), Vector3(3, 0.5, -5), Vector3(7.2, 0.5, -5), Vector3(-7, 0.1, -1), Vector3(10, 0.15, -4), V…（完整值见注册表） | UNVERIFIED（仅定向合同测试覆盖部分消费；未采集完整导出值） | m<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-world-animal_lab-config-fixture_sizes_m"></a>**PAR-WORLD-ANIMAL_LAB-CONFIG-FIXTURE_SIZES_M**<br>动物实验场 fixture_sizes_m<br>独立实验场接口/形体/布局配置；不覆盖生产。 | [Vector3(36, 0.4, 24), Vector3(5, 0.4, 4), Vector3(0.4, 2, 4), Vector3(4, 2, 0.4), Vector3(0.4, 1, 6), Vector3(0.4, 1, 6), Vector3(3, 0.2, 2…（完整值见注册表） → [Vector3(36, 0.4, 24), Vector3(5, 0.4, 4), Vector3(0.4, 2, 4), Vector3(4, 2, 0.4), Vector3(0.4, 1, 6), Vector3(0.4, 1, 6), Vector3(3, 0.2, 2), Vector3(5, 0.4, 5), Vector3(5, 0.4, 5…（完整值见注册表） | UNVERIFIED（仅定向合同测试覆盖部分消费；未采集完整导出值） | m<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-world-animal_lab-config-ramp_angle_rad"></a>**PAR-WORLD-ANIMAL_LAB-CONFIG-RAMP_ANGLE_RAD**<br>动物实验场 ramp_angle_rad<br>独立实验场接口/形体/布局配置；不覆盖生产。 | 0.3 → 0.3 | UNVERIFIED（仅定向合同测试覆盖部分消费；未采集完整导出值） | rad<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-world-animal_lab-config-spawn_points_m"></a>**PAR-WORLD-ANIMAL_LAB-CONFIG-SPAWN_POINTS_M**<br>动物实验场 spawn_points_m<br>独立实验场接口/形体/布局配置；不覆盖生产。 | [Vector3(-6, 0.6, 5), Vector3(-2, 0.6, 5), Vector3(3, 0.6, 5), Vector3(7, 0.6, 5), Vector3(10, 0.6, 5), Vector3(13, 0.6, 5)] → [Vector3(-6, 0.6, 5), Vector3(-2, 0.6, 5), Vector3(3, 0.6, 5), Vector3(7, 0.6, 5), Vector3(10, 0.6, 5), Vector3(13, 0.6, 5)] | UNVERIFIED（仅定向合同测试覆盖部分消费；未采集完整导出值） | m<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-world-animal_lab-config-target_layer"></a>**PAR-WORLD-ANIMAL_LAB-CONFIG-TARGET_LAYER**<br>动物实验场 target_layer<br>独立实验场接口/形体/布局配置；不覆盖生产。 | 128 → 128 | UNVERIFIED（仅定向合同测试覆盖部分消费；未采集完整导出值） | dimensionless<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-world-animal_lab-config-target_positions_m"></a>**PAR-WORLD-ANIMAL_LAB-CONFIG-TARGET_POSITIONS_M**<br>动物实验场 target_positions_m<br>独立实验场接口/形体/布局配置；不覆盖生产。 | [Vector3(-6, 0.5, -3), Vector3(0, 0.5, -5)] → [Vector3(-6, 0.5, -3), Vector3(0, 0.5, -5)] | UNVERIFIED（仅定向合同测试覆盖部分消费；未采集完整导出值） | m<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-world-animal_lab-config-target_size_m"></a>**PAR-WORLD-ANIMAL_LAB-CONFIG-TARGET_SIZE_M**<br>动物实验场 target_size_m<br>独立实验场接口/形体/布局配置；不覆盖生产。 | Vector3(0.6, 1, 0.6) → Vector3(0.6, 1, 0.6) | UNVERIFIED（仅定向合同测试覆盖部分消费；未采集完整导出值） | m<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-world-animal_lab-config-water_positions_m"></a>**PAR-WORLD-ANIMAL_LAB-CONFIG-WATER_POSITIONS_M**<br>动物实验场 water_positions_m<br>独立实验场接口/形体/布局配置；不覆盖生产。 | [Vector3(10, 0.45, -4), Vector3(15, 1.05, -4)] → [Vector3(10, 0.45, -4), Vector3(15, 1.05, -4)] | UNVERIFIED（仅定向合同测试覆盖部分消费；未采集完整导出值） | m<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-world-animal_lab-config-water_sizes_m"></a>**PAR-WORLD-ANIMAL_LAB-CONFIG-WATER_SIZES_M**<br>动物实验场 water_sizes_m<br>独立实验场接口/形体/布局配置；不覆盖生产。 | [Vector3(5, 0.05, 5), Vector3(5, 0.05, 5)] → [Vector3(5, 0.05, 5), Vector3(5, 0.05, 5)] | UNVERIFIED（仅定向合同测试覆盖部分消费；未采集完整导出值） | m<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-world-animal_lab-config-world_layer"></a>**PAR-WORLD-ANIMAL_LAB-CONFIG-WORLD_LAYER**<br>动物实验场 world_layer<br>独立实验场接口/形体/布局配置；不覆盖生产。 | 32 → 32 | UNVERIFIED（仅定向合同测试覆盖部分消费；未采集完整导出值） | dimensionless<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-world-animal_lab-profile-acceleration_mps2"></a>**PAR-WORLD-ANIMAL_LAB-PROFILE-ACCELERATION_MPS2**<br>P05实验 acceleration_mps2<br>P05独立惯性运动/身体空间种子，不覆盖生产数值，不构成正式批准。 | 1.8 → 1.8 | N/A historical experiment setting, not consumed by current main strategy | m/s²<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-world-animal_lab-profile-anticipation_s"></a>**PAR-WORLD-ANIMAL_LAB-PROFILE-ANTICIPATION_S**<br>P05.2实验 anticipation_s<br>P05局部避障沿主游戏Mother策略适配，独立实验资源种子，不覆盖生产。 | 0.9 → 0.9 | N/A historical experiment setting, not consumed by current main strategy | s<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-world-animal_lab-profile-avoidance_angle_rad"></a>**PAR-WORLD-ANIMAL_LAB-PROFILE-AVOIDANCE_ANGLE_RAD**<br>P05.2实验 avoidance_angle_rad<br>P05局部避障沿主游戏Mother策略适配，独立实验资源种子，不覆盖生产。 | 0.8 → 0.8 | N/A historical experiment setting, not consumed by current main strategy | rad<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-world-animal_lab-profile-avoidance_enabled"></a>**PAR-WORLD-ANIMAL_LAB-PROFILE-AVOIDANCE_ENABLED**<br>P05.2实验 avoidance_enabled<br>P05局部避障沿主游戏Mother策略适配，独立实验资源种子，不覆盖生产。 | true → true | N/A historical experiment setting, not consumed by current main strategy | dimensionless<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-world-animal_lab-profile-avoidance_min_speed_ratio"></a>**PAR-WORLD-ANIMAL_LAB-PROFILE-AVOIDANCE_MIN_SPEED_RATIO**<br>P05.2实验 avoidance_min_speed_ratio<br>P05局部避障沿主游戏Mother策略适配，独立实验资源种子，不覆盖生产。 | 0.4 → 0.4 | N/A historical experiment setting, not consumed by current main strategy | dimensionless<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-world-animal_lab-profile-avoidance_samples"></a>**PAR-WORLD-ANIMAL_LAB-PROFILE-AVOIDANCE_SAMPLES**<br>P05.2实验 avoidance_samples<br>P05局部避障沿主游戏Mother策略适配，独立实验资源种子，不覆盖生产。 | 8 → 8 | N/A historical experiment setting, not consumed by current main strategy | dimensionless<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-world-animal_lab-profile-avoidance_turn_limit_rad"></a>**PAR-WORLD-ANIMAL_LAB-PROFILE-AVOIDANCE_TURN_LIMIT_RAD**<br>P05.2实验 avoidance_turn_limit_rad<br>P05局部避障沿主游戏Mother策略适配，独立实验资源种子，不覆盖生产。 | 0.8 → 0.8 | N/A historical experiment setting, not consumed by current main strategy | rad<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-world-animal_lab-profile-body_size_m"></a>**PAR-WORLD-ANIMAL_LAB-PROFILE-BODY_SIZE_M**<br>动物实验场 body_size_m<br>独立实验场接口/形体/布局配置；不覆盖生产。 | Vector3(1.6, 0.55, 2.8) → Vector3(1.6, 0.55, 2.8) | UNVERIFIED（仅定向合同测试覆盖部分消费；未采集完整导出值） | m<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-world-animal_lab-profile-braking_angle_rad"></a>**PAR-WORLD-ANIMAL_LAB-PROFILE-BRAKING_ANGLE_RAD**<br>P05实验 braking_angle_rad<br>P05独立惯性运动/身体空间种子，不覆盖生产数值，不构成正式批准。 | 1.570796 → 1.570796 | N/A historical experiment setting, not consumed by current main strategy | rad<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-world-animal_lab-profile-braking_mps2"></a>**PAR-WORLD-ANIMAL_LAB-PROFILE-BRAKING_MPS2**<br>P05实验 braking_mps2<br>P05独立惯性运动/身体空间种子，不覆盖生产数值，不构成正式批准。 | 2.8 → 2.8 | N/A historical experiment setting, not consumed by current main strategy | m/s²<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-world-animal_lab-profile-burst_duration_s"></a>**PAR-WORLD-ANIMAL_LAB-PROFILE-BURST_DURATION_S**<br>P05实验 burst_duration_s<br>P05独立惯性运动/身体空间种子，不覆盖生产数值，不构成正式批准。 | 0.6 → 0.6 | N/A historical experiment setting, not consumed by current main strategy | s<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-world-animal_lab-profile-burst_recovery_s"></a>**PAR-WORLD-ANIMAL_LAB-PROFILE-BURST_RECOVERY_S**<br>P05实验 burst_recovery_s<br>P05独立惯性运动/身体空间种子，不覆盖生产数值，不构成正式批准。 | 1.2 → 1.2 | N/A historical experiment setting, not consumed by current main strategy | s<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-world-animal_lab-profile-burst_speed_mps"></a>**PAR-WORLD-ANIMAL_LAB-PROFILE-BURST_SPEED_MPS**<br>P05实验 burst_speed_mps<br>P05独立惯性运动/身体空间种子，不覆盖生产数值，不构成正式批准。 | 4.5 → 4.5 | N/A historical experiment setting, not consumed by current main strategy | m/s<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-world-animal_lab-profile-camera_offset_m"></a>**PAR-WORLD-ANIMAL_LAB-PROFILE-CAMERA_OFFSET_M**<br>动物实验场 camera_offset_m<br>独立实验场接口/形体/布局配置；不覆盖生产。 | Vector3.ZERO → Vector3.ZERO | UNVERIFIED（仅定向合同测试覆盖部分消费；未采集完整导出值） | m<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-world-animal_lab-profile-collision_margin_m"></a>**PAR-WORLD-ANIMAL_LAB-PROFILE-COLLISION_MARGIN_M**<br>P05实验 collision_margin_m<br>P05独立惯性运动/身体空间种子，不覆盖生产数值，不构成正式批准。 | 0.001 → 0.001 | UNVERIFIED完整默认采样；定向33项物理行为通过，非硬件/视觉验收 | m<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-world-animal_lab-profile-contact_release_speed_mps"></a>**PAR-WORLD-ANIMAL_LAB-PROFILE-CONTACT_RELEASE_SPEED_MPS**<br>接触受阻时的意向退让速度<br>防止相机意向先转身与长体旋转拒绝形成墙边死锁；仅接触退让，非自由横移。 | 0.8 → 0.8 | N/A historical experiment setting, not consumed by current main strategy | m/s<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-world-animal_lab-profile-corner_release_distance_m"></a>**PAR-WORLD-ANIMAL_LAB-PROFILE-CORNER_RELEASE_DISTANCE_M**<br>P05.2实验 corner_release_distance_m<br>P05局部避障沿主游戏Mother策略适配，独立实验资源种子，不覆盖生产。 | 0.25 → 0.25 | N/A historical experiment setting, not consumed by current main strategy | m<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-world-animal_lab-profile-feet_max_reach_m"></a>**PAR-WORLD-ANIMAL_LAB-PROFILE-FEET_MAX_REACH_M**<br>动物实验场 feet_max_reach_m<br>独立实验场接口/形体/布局配置；不覆盖生产。 | 0.0 → 0.0 | UNVERIFIED（仅定向合同测试覆盖部分消费；未采集完整导出值） | m<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-world-animal_lab-profile-floor_snap_m"></a>**PAR-WORLD-ANIMAL_LAB-PROFILE-FLOOR_SNAP_M**<br>P05实验 floor_snap_m<br>P05独立惯性运动/身体空间种子，不覆盖生产数值，不构成正式批准。 | 0.15 → 0.15 | UNVERIFIED完整默认采样；定向33项物理行为通过，非硬件/视觉验收 | m<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-world-animal_lab-profile-gait_cycle_s"></a>**PAR-WORLD-ANIMAL_LAB-PROFILE-GAIT_CYCLE_S**<br>P05.2实验 gait_cycle_s<br>P05分段代理AnimationPlayer/实际地面NoiseEvent消费种子，非P06骨动画/真实音频。 | 1.0 → 1.0 | UNVERIFIED independent scalar capture; integration22 and Motor48 behavior PASS using default Resource; no hardware/visual approval. | s<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-world-animal_lab-profile-gait_max_rate"></a>**PAR-WORLD-ANIMAL_LAB-PROFILE-GAIT_MAX_RATE**<br>P05.2实验 gait_max_rate<br>P05分段代理AnimationPlayer/实际地面NoiseEvent消费种子，非P06骨动画/真实音频。 | 1.45 → 1.45 | UNVERIFIED independent scalar capture; integration22 and Motor48 behavior PASS using default Resource; no hardware/visual approval. | dimensionless<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-world-animal_lab-profile-gait_min_rate"></a>**PAR-WORLD-ANIMAL_LAB-PROFILE-GAIT_MIN_RATE**<br>P05.2实验 gait_min_rate<br>P05分段代理AnimationPlayer/实际地面NoiseEvent消费种子，非P06骨动画/真实音频。 | 0.65 → 0.65 | UNVERIFIED independent scalar capture; integration22 and Motor48 behavior PASS using default Resource; no hardware/visual approval. | dimensionless<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-world-animal_lab-profile-gait_reference_speed_mps"></a>**PAR-WORLD-ANIMAL_LAB-PROFILE-GAIT_REFERENCE_SPEED_MPS**<br>P05.2实验 gait_reference_speed_mps<br>P05分段代理AnimationPlayer/实际地面NoiseEvent消费种子，非P06骨动画/真实音频。 | 1.5 → 1.5 | UNVERIFIED independent scalar capture; integration22 and Motor48 behavior PASS using default Resource; no hardware/visual approval. | m/s<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-world-animal_lab-profile-gait_swing_rad"></a>**PAR-WORLD-ANIMAL_LAB-PROFILE-GAIT_SWING_RAD**<br>P05.2实验 gait_swing_rad<br>P05分段代理AnimationPlayer/实际地面NoiseEvent消费种子，非P06骨动画/真实音频。 | 0.35 → 0.35 | UNVERIFIED independent scalar capture; integration22 and Motor48 behavior PASS using default Resource; no hardware/visual approval. | rad<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-world-animal_lab-profile-gravity_mps2"></a>**PAR-WORLD-ANIMAL_LAB-PROFILE-GRAVITY_MPS2**<br>P05实验 gravity_mps2<br>P05独立惯性运动/身体空间种子，不覆盖生产数值，不构成正式批准。 | 9.8 → 9.8 | UNVERIFIED完整默认采样；定向33项物理行为通过，非硬件/视觉验收 | m/s²<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-world-animal_lab-profile-head_extent_m"></a>**PAR-WORLD-ANIMAL_LAB-PROFILE-HEAD_EXTENT_M**<br>动物实验场 head_extent_m<br>独立实验场接口/形体/布局配置；不覆盖生产。 | Vector3(0.7, 0.3, 0.8) → Vector3(0.7, 0.3, 0.8) | UNVERIFIED（仅定向合同测试覆盖部分消费；未采集完整导出值） | m<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-world-animal_lab-profile-limb_size_m"></a>**PAR-WORLD-ANIMAL_LAB-PROFILE-LIMB_SIZE_M**<br>动物实验场 limb_size_m<br>独立实验场接口/形体/布局配置；不覆盖生产。 | Vector3(0.25, 0.3, 0.5) → Vector3(0.25, 0.3, 0.5) | UNVERIFIED（仅定向合同测试覆盖部分消费；未采集完整导出值） | m<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-world-animal_lab-profile-look_ahead_m"></a>**PAR-WORLD-ANIMAL_LAB-PROFILE-LOOK_AHEAD_M**<br>P05.2实验 look_ahead_m<br>P05局部避障沿主游戏Mother策略适配，独立实验资源种子，不覆盖生产。 | 1.5 → 1.5 | N/A historical experiment setting, not consumed by current main strategy | m<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-world-animal_lab-profile-main_movement_overrides"></a>**PAR-WORLD-ANIMAL_LAB-PROFILE-MAIN_MOVEMENT_OVERRIDES**<br>主游戏移动导出属性显式覆盖<br>Empty Resource dictionary inherits actual production Mother defaults. Only explicit experiment overrides belong here; no duplicate defaults …（完整值见注册表） | {} → {} | Empty overrides consumed in27 tests; independent full inherited-property scalar capture UNVERIFIED | per source export<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-world-animal_lab-profile-max_slope_rad"></a>**PAR-WORLD-ANIMAL_LAB-PROFILE-MAX_SLOPE_RAD**<br>P05实验 max_slope_rad<br>P05独立惯性运动/身体空间种子，不覆盖生产数值，不构成正式批准。 | 0.785398 → 0.785398 | UNVERIFIED完整默认采样；定向33项物理行为通过，非硬件/视觉验收 | rad<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-world-animal_lab-profile-min_turn_radius_m"></a>**PAR-WORLD-ANIMAL_LAB-PROFILE-MIN_TURN_RADIUS_M**<br>P05实验 min_turn_radius_m<br>P05独立惯性运动/身体空间种子，不覆盖生产数值，不构成正式批准。 | 2.5 → 2.5 | N/A historical experiment setting, not consumed by current main strategy | m<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-world-animal_lab-profile-motion_idle_speed_mps"></a>**PAR-WORLD-ANIMAL_LAB-PROFILE-MOTION_IDLE_SPEED_MPS**<br>P05.2实验 motion_idle_speed_mps<br>P05分段代理AnimationPlayer/实际地面NoiseEvent消费种子，非P06骨动画/真实音频。 | 0.1 → 0.1 | UNVERIFIED independent scalar capture; integration22 and Motor48 behavior PASS using default Resource; no hardware/visual approval. | m/s<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-world-animal_lab-profile-movement_noise_interval_s"></a>**PAR-WORLD-ANIMAL_LAB-PROFILE-MOVEMENT_NOISE_INTERVAL_S**<br>P05.2实验 movement_noise_interval_s<br>P05分段代理AnimationPlayer/实际地面NoiseEvent消费种子，非P06骨动画/真实音频。 | 0.4 → 0.4 | UNVERIFIED independent scalar capture; integration22 and Motor48 behavior PASS using default Resource; no hardware/visual approval. | s<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-world-animal_lab-profile-movement_noise_radius_m"></a>**PAR-WORLD-ANIMAL_LAB-PROFILE-MOVEMENT_NOISE_RADIUS_M**<br>P05.2实验 movement_noise_radius_m<br>P05分段代理AnimationPlayer/实际地面NoiseEvent消费种子，非P06骨动画/真实音频。 | 8.0 → 8.0 | UNVERIFIED independent scalar capture; integration22 and Motor48 behavior PASS using default Resource; no hardware/visual approval. | m<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-world-animal_lab-profile-navigation_clearance_m"></a>**PAR-WORLD-ANIMAL_LAB-PROFILE-NAVIGATION_CLEARANCE_M**<br>动物实验场 navigation_clearance_m<br>独立实验场接口/形体/布局配置；不覆盖生产。 | 0.0 → 0.0 | UNVERIFIED（仅定向合同测试覆盖部分消费；未采集完整导出值） | m<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-world-animal_lab-profile-pivot_speed_mps"></a>**PAR-WORLD-ANIMAL_LAB-PROFILE-PIVOT_SPEED_MPS**<br>P05实验 pivot_speed_mps<br>P05独立惯性运动/身体空间种子，不覆盖生产数值，不构成正式批准。 | 0.15 → 0.15 | N/A historical experiment setting, not consumed by current main strategy | m/s<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-world-animal_lab-profile-placeholder_color"></a>**PAR-WORLD-ANIMAL_LAB-PROFILE-PLACEHOLDER_COLOR**<br>动物实验场 placeholder_color<br>独立实验场接口/形体/布局配置；不覆盖生产。 | Color(0.03, 0.28, 0.34) → Color(0.03, 0.28, 0.34) | UNVERIFIED（仅定向合同测试覆盖部分消费；未采集完整导出值） | dimensionless<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-world-animal_lab-profile-requested_speed_mps"></a>**PAR-WORLD-ANIMAL_LAB-PROFILE-REQUESTED_SPEED_MPS**<br>动物实验场 requested_speed_mps<br>独立实验场接口/形体/布局配置；不覆盖生产。 | 3.0 → 3.0 | N/A historical experiment setting, not consumed by current main strategy | m/s<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-world-animal_lab-profile-rotation_sweep_step_m"></a>**PAR-WORLD-ANIMAL_LAB-PROFILE-ROTATION_SWEEP_STEP_M**<br>P05实验 rotation_sweep_step_m<br>P05独立惯性运动/身体空间种子，不覆盖生产数值，不构成正式批准。 | 0.025 → 0.025 | UNVERIFIED完整默认采样；定向33项物理行为通过，非硬件/视觉验收 | m<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-world-animal_lab-profile-tail_length_m"></a>**PAR-WORLD-ANIMAL_LAB-PROFILE-TAIL_LENGTH_M**<br>动物实验场 tail_length_m<br>独立实验场接口/形体/布局配置；不覆盖生产。 | 1.4 → 1.4 | UNVERIFIED（仅定向合同测试覆盖部分消费；未采集完整导出值） | m<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-world-animal_lab-profile-turn_accel_radps2"></a>**PAR-WORLD-ANIMAL_LAB-PROFILE-TURN_ACCEL_RADPS2**<br>P05实验 turn_accel_radps2<br>P05独立惯性运动/身体空间种子，不覆盖生产数值，不构成正式批准。 | 3.403392 → 3.403392 | N/A historical experiment setting, not consumed by current main strategy | rad/s²<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-world-animal_lab-profile-turn_brake_radps2"></a>**PAR-WORLD-ANIMAL_LAB-PROFILE-TURN_BRAKE_RADPS2**<br>P05实验 turn_brake_radps2<br>P05独立惯性运动/身体空间种子，不覆盖生产数值，不构成正式批准。 | 4.537856 → 4.537856 | N/A historical experiment setting, not consumed by current main strategy | rad/s²<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-world-animal_lab-profile-turn_speed_radps"></a>**PAR-WORLD-ANIMAL_LAB-PROFILE-TURN_SPEED_RADPS**<br>P05实验 turn_speed_radps<br>P05独立惯性运动/身体空间种子，不覆盖生产数值，不构成正式批准。 | 1.134464 → 1.134464 | N/A historical experiment setting, not consumed by current main strategy | rad/s<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-world-gameplay_zones-anchor_bottom-fa60fbd245"></a>**PAR-WORLD-GAMEPLAY_ZONES-ANCHOR_BOTTOM-FA60FBD245**<br>场景属性：anchor_bottom<br>配置ZoneDebug/Status的anchor_bottom；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → 1.0 | UNVERIFIED | UNKNOWN<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-world-gameplay_zones-anchor_top-40eef286e8"></a>**PAR-WORLD-GAMEPLAY_ZONES-ANCHOR_TOP-40EEF286E8**<br>场景属性：anchor_top<br>配置ZoneDebug/Status的anchor_top；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → 1.0 | UNVERIFIED | UNKNOWN<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-world-gameplay_zones-anchors_preset-6d5681b053"></a>**PAR-WORLD-GAMEPLAY_ZONES-ANCHORS_PRESET-6D5681B053**<br>场景属性：anchors_preset<br>配置ZoneDebug/Status的anchors_preset；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → 2 | UNVERIFIED | UNKNOWN<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-world-gameplay_zones-cover_multiplier-0177093923"></a>**PAR-WORLD-GAMEPLAY_ZONES-COVER_MULTIPLIER-0177093923**<br>区域视觉怀疑倍率<br>配置区域视觉怀疑倍率；适用对象与分支见来源、使用条件和关联公式。 | 1.0 → 0.6 | UNVERIFIED | 无量纲（含比例/权重/门槛，非全部0–1）<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / OVERRIDDEN |
| <a id="par-world-gameplay_zones-cover_multiplier-18659d2a01"></a>**PAR-WORLD-GAMEPLAY_ZONES-COVER_MULTIPLIER-18659D2A01**<br>区域视觉怀疑倍率<br>配置区域视觉怀疑倍率；适用对象与分支见来源、使用条件和关联公式。 | 1.0 → 0.55 | UNVERIFIED | 无量纲（含比例/权重/门槛，非全部0–1）<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / OVERRIDDEN |
| <a id="par-world-gameplay_zones-cover_multiplier-3dd6c5f235"></a>**PAR-WORLD-GAMEPLAY_ZONES-COVER_MULTIPLIER-3DD6C5F235**<br>区域视觉怀疑倍率<br>配置区域视觉怀疑倍率；适用对象与分支见来源、使用条件和关联公式。 | 1.0 → 0.75 | UNVERIFIED | 无量纲（含比例/权重/门槛，非全部0–1）<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / OVERRIDDEN |
| <a id="par-world-gameplay_zones-cover_multiplier-5407b7d958"></a>**PAR-WORLD-GAMEPLAY_ZONES-COVER_MULTIPLIER-5407B7D958**<br>区域视觉怀疑倍率<br>配置区域视觉怀疑倍率；适用对象与分支见来源、使用条件和关联公式。 | 1.0 → 1.2 | UNVERIFIED | 无量纲（含比例/权重/门槛，非全部0–1）<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / OVERRIDDEN |
| <a id="par-world-gameplay_zones-grow_vertical-bf85d5b3b8"></a>**PAR-WORLD-GAMEPLAY_ZONES-GROW_VERTICAL-BF85D5B3B8**<br>场景属性：grow_vertical<br>配置ZoneDebug/Status的grow_vertical；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → 0 | UNVERIFIED | UNKNOWN<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-world-gameplay_zones-monitorable-22edad2746"></a>**PAR-WORLD-GAMEPLAY_ZONES-MONITORABLE-22EDAD2746**<br>场景属性：monitorable<br>配置NestZone的monitorable；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → false | UNVERIFIED | N/A（开关）<br>N/A…N/A | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-world-gameplay_zones-monitorable-351960db91"></a>**PAR-WORLD-GAMEPLAY_ZONES-MONITORABLE-351960DB91**<br>场景属性：monitorable<br>配置JaguarBankZone的monitorable；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → false | UNVERIFIED | N/A（开关）<br>N/A…N/A | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-world-gameplay_zones-monitorable-89fbb2822c"></a>**PAR-WORLD-GAMEPLAY_ZONES-MONITORABLE-89FBB2822C**<br>场景属性：monitorable<br>配置AmbushZone的monitorable；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → false | UNVERIFIED | N/A（开关）<br>N/A…N/A | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-world-gameplay_zones-monitorable-8c1b7ce2e5"></a>**PAR-WORLD-GAMEPLAY_ZONES-MONITORABLE-8C1B7CE2E5**<br>场景属性：monitorable<br>配置LeafRefugeZone的monitorable；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → false | UNVERIFIED | N/A（开关）<br>N/A…N/A | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-world-gameplay_zones-monitorable-c1fd5260e9"></a>**PAR-WORLD-GAMEPLAY_ZONES-MONITORABLE-C1FD5260E9**<br>场景属性：monitorable<br>配置RootChannelZone的monitorable；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → false | UNVERIFIED | N/A（开关）<br>N/A…N/A | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-world-gameplay_zones-monitorable-da3f95d572"></a>**PAR-WORLD-GAMEPLAY_ZONES-MONITORABLE-DA3F95D572**<br>场景属性：monitorable<br>配置OpenWaterZone的monitorable；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → false | UNVERIFIED | N/A（开关）<br>N/A…N/A | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-world-gameplay_zones-monitorable-f9992ff149"></a>**PAR-WORLD-GAMEPLAY_ZONES-MONITORABLE-F9992FF149**<br>场景属性：monitorable<br>配置ThreatBankZone的monitorable；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → false | UNVERIFIED | N/A（开关）<br>N/A…N/A | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-world-gameplay_zones-monitoring-20c13bae6e"></a>**PAR-WORLD-GAMEPLAY_ZONES-MONITORING-20C13BAE6E**<br>场景属性：monitoring<br>配置MotherProbe的monitoring；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → false | UNVERIFIED | N/A（开关）<br>N/A…N/A | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-world-gameplay_zones-mouse_filter-713cc12d73"></a>**PAR-WORLD-GAMEPLAY_ZONES-MOUSE_FILTER-713CC12D73**<br>场景属性：mouse_filter<br>配置ZoneDebug/Status的mouse_filter；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → 2 | UNVERIFIED | UNKNOWN<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-world-gameplay_zones-noise_multiplier-4c20d1cfd4"></a>**PAR-WORLD-GAMEPLAY_ZONES-NOISE_MULTIPLIER-4C20D1CFD4**<br>区域水声半径倍率<br>配置区域水声半径倍率；适用对象与分支见来源、使用条件和关联公式。 | 1.0 → 0.85 | UNVERIFIED | 无量纲（含比例/权重/门槛，非全部0–1）<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / OVERRIDDEN |
| <a id="par-world-gameplay_zones-noise_multiplier-810ca508b9"></a>**PAR-WORLD-GAMEPLAY_ZONES-NOISE_MULTIPLIER-810CA508B9**<br>区域水声半径倍率<br>配置区域水声半径倍率；适用对象与分支见来源、使用条件和关联公式。 | 1.0 → 1.35 | UNVERIFIED | 无量纲（含比例/权重/门槛，非全部0–1）<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / OVERRIDDEN |
| <a id="par-world-gameplay_zones-noise_multiplier-83bfbe188d"></a>**PAR-WORLD-GAMEPLAY_ZONES-NOISE_MULTIPLIER-83BFBE188D**<br>区域水声半径倍率<br>配置区域水声半径倍率；适用对象与分支见来源、使用条件和关联公式。 | 1.0 → 0.65 | UNVERIFIED | 无量纲（含比例/权重/门槛，非全部0–1）<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / OVERRIDDEN |
| <a id="par-world-gameplay_zones-noise_multiplier-bfd5a8dec7"></a>**PAR-WORLD-GAMEPLAY_ZONES-NOISE_MULTIPLIER-BFD5A8DEC7**<br>区域水声半径倍率<br>配置区域水声半径倍率；适用对象与分支见来源、使用条件和关联公式。 | 1.0 → 0.6 | UNVERIFIED | 无量纲（含比例/权重/门槛，非全部0–1）<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / OVERRIDDEN |
| <a id="par-world-gameplay_zones-offset_bottom-e1a373a222"></a>**PAR-WORLD-GAMEPLAY_ZONES-OFFSET_BOTTOM-E1A373A222**<br>场景属性：offset_bottom<br>配置ZoneDebug/Status的offset_bottom；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → -16.0 | UNVERIFIED | UNKNOWN<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-world-gameplay_zones-offset_left-c2146116db"></a>**PAR-WORLD-GAMEPLAY_ZONES-OFFSET_LEFT-C2146116DB**<br>场景属性：offset_left<br>配置ZoneDebug/Status的offset_left；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → 16.0 | UNVERIFIED | UNKNOWN<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-world-gameplay_zones-offset_right-c158968bd7"></a>**PAR-WORLD-GAMEPLAY_ZONES-OFFSET_RIGHT-C158968BD7**<br>场景属性：offset_right<br>配置ZoneDebug/Status的offset_right；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → 620.0 | UNVERIFIED | UNKNOWN<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-world-gameplay_zones-offset_top-11545f1311"></a>**PAR-WORLD-GAMEPLAY_ZONES-OFFSET_TOP-11545F1311**<br>场景属性：offset_top<br>配置ZoneDebug/Status的offset_top；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → -88.0 | UNVERIFIED | UNKNOWN<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-world-gameplay_zones-position-31a36d3a6d"></a>**PAR-WORLD-GAMEPLAY_ZONES-POSITION-31A36D3A6D**<br>场景属性：position<br>配置OpenWaterZone的position；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → Vector3(21, 0, -17) | UNVERIFIED | 混合/世界坐标；分量见源属性语义<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-world-gameplay_zones-position-3202ddcf2d"></a>**PAR-WORLD-GAMEPLAY_ZONES-POSITION-3202DDCF2D**<br>场景属性：position<br>配置JaguarBankZone的position；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → Vector3(24, 1.5, -46) | UNVERIFIED | 混合/世界坐标；分量见源属性语义<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-world-gameplay_zones-position-43db8464bd"></a>**PAR-WORLD-GAMEPLAY_ZONES-POSITION-43DB8464BD**<br>场景属性：position<br>配置ThreatBankZone的position；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → Vector3(-10, 1, -50) | UNVERIFIED | 混合/世界坐标；分量见源属性语义<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-world-gameplay_zones-position-658c5a1341"></a>**PAR-WORLD-GAMEPLAY_ZONES-POSITION-658C5A1341**<br>场景属性：position<br>配置LeafRefugeZone的position；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → Vector3(-27, 0, 0) | UNVERIFIED | 混合/世界坐标；分量见源属性语义<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-world-gameplay_zones-position-a60b01973b"></a>**PAR-WORLD-GAMEPLAY_ZONES-POSITION-A60B01973B**<br>场景属性：position<br>配置RootChannelZone的position；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → Vector3(-25, 0, -17) | UNVERIFIED | 混合/世界坐标；分量见源属性语义<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-world-gameplay_zones-position-d79d66ce21"></a>**PAR-WORLD-GAMEPLAY_ZONES-POSITION-D79D66CE21**<br>场景属性：position<br>配置NestZone的position；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → Vector3(-0.5, 0, 5) | UNVERIFIED | 混合/世界坐标；分量见源属性语义<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-world-gameplay_zones-position-de315b079e"></a>**PAR-WORLD-GAMEPLAY_ZONES-POSITION-DE315B079E**<br>场景属性：position<br>配置AmbushZone的position；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → Vector3(-1, 0, -32) | UNVERIFIED | 混合/世界坐标；分量见源属性语义<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-world-gameplay_zones-size-147dfdb370"></a>**PAR-WORLD-GAMEPLAY_ZONES-SIZE-147DFDB370**<br>场景属性：size<br>配置SubResource/Shape_B的size；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → Vector3(28, 5, 36) | UNVERIFIED | m（当前世界坐标约定）<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-world-gameplay_zones-size-1c1864fde1"></a>**PAR-WORLD-GAMEPLAY_ZONES-SIZE-1C1864FDE1**<br>场景属性：size<br>配置SubResource/Shape_C的size；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → Vector3(30, 5, 38) | UNVERIFIED | m（当前世界坐标约定）<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-world-gameplay_zones-size-49430a957f"></a>**PAR-WORLD-GAMEPLAY_ZONES-SIZE-49430A957F**<br>场景属性：size<br>配置SubResource/Shape_E的size；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → Vector3(25, 8, 20) | UNVERIFIED | m（当前世界坐标约定）<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-world-gameplay_zones-size-91a673c988"></a>**PAR-WORLD-GAMEPLAY_ZONES-SIZE-91A673C988**<br>场景属性：size<br>配置SubResource/ProbeShape的size；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → Vector3(1.6, 0.55, 2.8) | UNVERIFIED | m（当前世界坐标约定）<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-world-gameplay_zones-size-a417302a94"></a>**PAR-WORLD-GAMEPLAY_ZONES-SIZE-A417302A94**<br>场景属性：size<br>配置SubResource/Shape_F的size；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → Vector3(24, 10, 22) | UNVERIFIED | m（当前世界坐标约定）<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-world-gameplay_zones-size-e33faeaee4"></a>**PAR-WORLD-GAMEPLAY_ZONES-SIZE-E33FAEAEE4**<br>场景属性：size<br>配置SubResource/Shape_D的size；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → Vector3(40, 5, 14) | UNVERIFIED | m（当前世界坐标约定）<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-world-gameplay_zones-size-f67723dceb"></a>**PAR-WORLD-GAMEPLAY_ZONES-SIZE-F67723DCEB**<br>场景属性：size<br>配置SubResource/Shape_G的size；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → Vector3(24, 5, 14) | UNVERIFIED | m（当前世界坐标约定）<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-world-gameplay_zones-size-fede42e4de"></a>**PAR-WORLD-GAMEPLAY_ZONES-SIZE-FEDE42E4DE**<br>场景属性：size<br>配置SubResource/Shape_A的size；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → Vector3(22, 5, 19) | UNVERIFIED | m（当前世界坐标约定）<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-world-gameplay_zones-theme_override_colors_font_shadow_color-b3f61c41d3"></a>**PAR-WORLD-GAMEPLAY_ZONES-THEME_OVERRIDE_COLORS_FONT_SHADOW_COLOR-B3F61C41D3**<br>场景属性：theme_override_colors/font_shadow_color<br>配置ZoneDebug/Status的theme_override_colors/font_shadow_color；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → Color(0, 0, 0, 1) | UNVERIFIED | RGBA分量<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-world-gameplay_zones-theme_override_constants_shadow_offset_x-2ddc52d5cd"></a>**PAR-WORLD-GAMEPLAY_ZONES-THEME_OVERRIDE_CONSTANTS_SHADOW_OFFSET_X-2DDC52D5CD**<br>场景属性：theme_override_constants/shadow_offset_x<br>配置ZoneDebug/Status的theme_override_constants/shadow_offset_x；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → 2 | UNVERIFIED | UNKNOWN<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-world-gameplay_zones-theme_override_constants_shadow_offset_y-42f5417f9c"></a>**PAR-WORLD-GAMEPLAY_ZONES-THEME_OVERRIDE_CONSTANTS_SHADOW_OFFSET_Y-42F5417F9C**<br>场景属性：theme_override_constants/shadow_offset_y<br>配置ZoneDebug/Status的theme_override_constants/shadow_offset_y；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → 2 | UNVERIFIED | UNKNOWN<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-world-gameplay_zones-zone_priority-11e0e243b4"></a>**PAR-WORLD-GAMEPLAY_ZONES-ZONE_PRIORITY-11E0E243B4**<br>重叠区域优先级<br>配置重叠区域优先级；适用对象与分支见来源、使用条件和关联公式。 | 10 → 30 | UNVERIFIED | UNKNOWN<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / OVERRIDDEN |
| <a id="par-world-gameplay_zones-zone_priority-2dff73197f"></a>**PAR-WORLD-GAMEPLAY_ZONES-ZONE_PRIORITY-2DFF73197F**<br>重叠区域优先级<br>配置重叠区域优先级；适用对象与分支见来源、使用条件和关联公式。 | 10 → 10 | UNVERIFIED | UNKNOWN<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / OVERRIDDEN |
| <a id="par-world-gameplay_zones-zone_priority-428981db3b"></a>**PAR-WORLD-GAMEPLAY_ZONES-ZONE_PRIORITY-428981DB3B**<br>重叠区域优先级<br>配置重叠区域优先级；适用对象与分支见来源、使用条件和关联公式。 | 10 → 30 | UNVERIFIED | UNKNOWN<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / OVERRIDDEN |
| <a id="par-world-gameplay_zones-zone_priority-44d1c16a71"></a>**PAR-WORLD-GAMEPLAY_ZONES-ZONE_PRIORITY-44D1C16A71**<br>重叠区域优先级<br>配置重叠区域优先级；适用对象与分支见来源、使用条件和关联公式。 | 10 → 30 | UNVERIFIED | UNKNOWN<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / OVERRIDDEN |
| <a id="par-world-gameplay_zones-zone_priority-7ece8dc8d8"></a>**PAR-WORLD-GAMEPLAY_ZONES-ZONE_PRIORITY-7ECE8DC8D8**<br>重叠区域优先级<br>配置重叠区域优先级；适用对象与分支见来源、使用条件和关联公式。 | 10 → 40 | UNVERIFIED | UNKNOWN<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / OVERRIDDEN |
| <a id="par-world-gameplay_zones-zone_priority-be5c81ee27"></a>**PAR-WORLD-GAMEPLAY_ZONES-ZONE_PRIORITY-BE5C81EE27**<br>重叠区域优先级<br>配置重叠区域优先级；适用对象与分支见来源、使用条件和关联公式。 | 10 → 10 | UNVERIFIED | UNKNOWN<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / OVERRIDDEN |
| <a id="par-world-gameplay_zones-zone_priority-dc0f5e3946"></a>**PAR-WORLD-GAMEPLAY_ZONES-ZONE_PRIORITY-DC0F5E3946**<br>重叠区域优先级<br>配置重叠区域优先级；适用对象与分支见来源、使用条件和关联公式。 | 10 → 20 | UNVERIFIED | UNKNOWN<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / OVERRIDDEN |
| <a id="par-world-opening-bay-ambush-shoal-position"></a>**PAR-WORLD-OPENING-BAY-AMBUSH-SHOAL-POSITION**<br>豹搜索的浅水观察点<br>在浅水朝上游观察，留出从回程洞方向接近其侧后的机会。 | [-1,0,37.5] → [-1,0,37.5] | 使用场景 XZ 与原退水浮姿高度；该点局部前向为 -Z。 | m<br>UNKNOWN | ↑UNKNOWN<br>↓UNKNOWN | PROPOSED / VERIFIED |
| <a id="par-world-opening-bay-ambush-shore-exit-position"></a>**PAR-WORLD-OPENING-BAY-AMBUSH-SHORE-EXIT-POSITION**<br>开场豹原岸线出口<br>手工场景内保留的原退岸出口标记。 | [31,0.61,26] → [31,0.61,26] | 历史场景标记。第 8 幕退场结算已改用主水道首点。 | m<br>UNKNOWN | ↑UNKNOWN<br>↓UNKNOWN | PROPOSED / VERIFIED |
| <a id="par-world-opening-bay-ambush-watch-position"></a>**PAR-WORLD-OPENING-BAY-AMBUSH-WATCH-POSITION**<br>豹搜索的洞口观察点<br>豹在湾外停下查看洞口，母鳄可从西口观察。 | [-3.6,0,41.15] → [-3.6,0,41.15] | 取场景 XZ，Y 由开场水线计算，实际回放可裁入镜头且无实体抵挡。 | m<br>UNKNOWN | ↑UNKNOWN<br>↓UNKNOWN | PROPOSED / VERIFIED |
| <a id="par-world-opening-bay-ambush-watch-yaw"></a>**PAR-WORLD-OPENING-BAY-AMBUSH-WATCH-YAW**<br>豹洞口观察朝向<br>豹能从该点看到西口的母鳄，从而提供可重试的暴露机会。 | 3.141593 → 3.141593 | 观察时回转至 +Z 方向。 | rad<br>UNKNOWN | ↑UNKNOWN<br>↓UNKNOWN | PROPOSED / VERIFIED |
| <a id="par-world-opening-bay-bypass-bank-outline"></a>**PAR-WORLD-OPENING-BAY-BYPASS-BANK-OUTLINE**<br>开场绕后窄段岸线<br>开场绕后窄段岸线 | 回折弧以 (11.05,70.25) 为圆心，入洞弧以 (9.95,51.70) 为圆心；外岸径向半径分别为 6.55、7.60 m。 → 回折弧以 (11.05,70.25) 为圆心，入洞弧以 (9.95,51.70) 为圆心；外岸径向半径分别为 6.55、7.60 m。 | 水线碰撞三个断面分别为 4.10 m 和 3.20 m，两处都向上开敞。 | m<br>UNKNOWN | ↑UNKNOWN<br>↓UNKNOWN | PROPOSED / VERIFIED |
| <a id="par-world-opening-bay-bypass-entry-position"></a>**PAR-WORLD-OPENING-BAY-BYPASS-ENTRY-POSITION**<br>湾后绕行入口路点<br>湾后绕行入口路点，也是护送完成后母体引导曲线的终点参考。 | Vector3(-4.5, 0, 74.75) → Vector3(-4.5, 0, 74.75) | 距湾底南缘 2.55 m。母体躯干到路口沿引导方向首度约 0.047 m，后退再接近约 0.066 m。 | m<br>UNKNOWN | ↑UNKNOWN<br>↓UNKNOWN | PROPOSED / VERIFIED |
| <a id="par-world-opening-bay-bypass-mud-outline"></a>**PAR-WORLD-OPENING-BAY-BYPASS-MUD-OUTLINE**<br>湾后绕行泥岸轮廓<br>湾后绕行泥岸轮廓 | 泥岸两端沿内岸圆弧，东洞口从弯尾开始覆盖。泥脊沿同一轮廓内退。 → 泥岸两端沿内岸圆弧，东洞口从弯尾开始覆盖。泥脊沿同一轮廓内退。 | Godot 俯视可见两处圆弧。向下查询确认弧中水面开敞、两岸有实体，洞身仍有低顶。 | m<br>UNKNOWN | ↑UNKNOWN<br>↓UNKNOWN | PROPOSED / VERIFIED |
| <a id="par-world-opening-bay-bypass-route-points"></a>**PAR-WORLD-OPENING-BAY-BYPASS-ROUTE-POINTS**<br>开场绕后路线端点<br>给开场走向与调试路线提供场景锚点。 | 起点 (-4.5,0.075,74.75)，终点 (15.95,0.075,54.5)，7 点。回折弧中线半径 4.5 m。 → 起点 (-4.5,0.075,74.75)，终点 (15.95,0.075,54.5)，7 点。回折弧中线半径 4.5 m。 | 键盘持续 W 沿圆弧转弯，无窗口全程通过。 | m<br>UNKNOWN | ↑UNKNOWN<br>↓UNKNOWN | PROPOSED / VERIFIED |
| <a id="par-world-opening-bay-bypass-tunnel-bore-offset"></a>**PAR-WORLD-OPENING-BAY-BYPASS-TUNNEL-BORE-OFFSET**<br>绕后隧道开挖偏移<br>绕后隧道开挖偏移 | Vector3(0, -0.625, 0) → N/A（已退役） | 独立隧道已拆除，前版实测留在历史。 | m<br>UNKNOWN | ↑UNKNOWN<br>↓UNKNOWN | DEPRECATED / NOT_IMPLEMENTED |
| <a id="par-world-opening-bay-bypass-tunnel-bore-size"></a>**PAR-WORLD-OPENING-BAY-BYPASS-TUNNEL-BORE-SIZE**<br>绕后隧道开挖尺寸<br>绕后隧道开挖尺寸 | Vector3(3.4, 2.65, 7) → N/A（已退役） | 独立隧道已拆除，前版实测留在历史。 | m<br>UNKNOWN | ↑UNKNOWN<br>↓UNKNOWN | DEPRECATED / NOT_IMPLEMENTED |
| <a id="par-world-opening-bay-bypass-tunnel-position"></a>**PAR-WORLD-OPENING-BAY-BYPASS-TUNNEL-POSITION**<br>绕后隧道中心<br>绕后隧道中心 | Vector3(17.4, 0.45, 43.3) → N/A（已退役） | 独立隧道已拆除，前版实测留在历史。 | m<br>UNKNOWN | ↑UNKNOWN<br>↓UNKNOWN | DEPRECATED / NOT_IMPLEMENTED |
| <a id="par-world-opening-bay-bypass-tunnel-shell"></a>**PAR-WORLD-OPENING-BAY-BYPASS-TUNNEL-SHELL**<br>绕后隧道外廓<br>绕后隧道外廓 | Vector3(4.9, 3.4, 5) → N/A（已退役） | 独立隧道已拆除，前版实测留在历史。 | m<br>UNKNOWN | ↑UNKNOWN<br>↓UNKNOWN | DEPRECATED / NOT_IMPLEMENTED |
| <a id="par-world-opening-bay-cave-center-position"></a>**PAR-WORLD-OPENING-BAY-CAVE-CENTER-POSITION**<br>开场回程洞中心标记<br>结合实体顶盖射线区分东半段进洞和西侧出洞。 | [7,0,45.7] → [7,0,45.7] | 东半段收到顶盖遮挡后，西侧顶盖解除才开放豹的下游推进。键盘完整穿洞回放通过。 | m<br>UNKNOWN | ↑UNKNOWN<br>↓UNKNOWN | PROPOSED / VERIFIED |
| <a id="par-world-opening-bay-cave-position"></a>**PAR-WORLD-OPENING-BAY-CAVE-POSITION**<br>隐蔽洞口开挖位置<br>洞口位于泥岸中段。局部 Y 指向世界 -Z，局部 Z 指向世界 +Y。 | Vector3(6.5, -45.7, -1.35) → Vector3(6.5, -45.7, -1.35) | 物理复测洞身 3.20 m，东口 4.22 m，洞顶仍在水面以上 1.15 m。 | m<br>UNKNOWN | ↑取决于相邻岸线与局部轴。<br>↓取决于相邻岸线与局部轴。 | PROPOSED / VERIFIED |
| <a id="par-world-opening-bay-cave-route-points"></a>**PAR-WORLD-OPENING-BAY-CAVE-ROUTE-POINTS**<br>开场回程洞路线端点<br>给开场走向与调试路线提供场景锚点。 | 起点 (15.95,0.075,54.5)，终点 (-5.2,0.075,45.7)，6 点，圆弧中线半径 6.0 m。 → 起点 (15.95,0.075,54.5)，终点 (-5.2,0.075,45.7)，6 点，圆弧中线半径 6.0 m。 | 回程洞局部引导和第 8 幕持续前进均从西口实到。 | m<br>UNKNOWN | ↑UNKNOWN<br>↓UNKNOWN | PROPOSED / VERIFIED |
| <a id="par-world-opening-bay-cave-size"></a>**PAR-WORLD-OPENING-BAY-CAVE-SIZE**<br>隐蔽洞口开挖尺寸<br>洞宽、纵穿长度及开挖高度。 | CSGPolygon3D 深 2.65 m、原直段宽 3.2 m，东端改为径向净宽 3.2 m 的约 90° 弧，平面 X 投影 20.05 m。 → CSGPolygon3D 深 2.65 m、原直段宽 3.2 m，东端改为径向净宽 3.2 m 的约 90° 弧，平面 X 投影 20.05 m。 | 入洞弯沿原开挖保持 3.20 m，入弯水面露出。直段净宽 3.20 m，顶高 1.15 m。护送期间仍封闭。 | m<br>UNKNOWN | ↑取决于相邻岸线与局部轴。<br>↓取决于相邻岸线与局部轴。 | PROPOSED / VERIFIED |
| <a id="par-world-opening-bay-coast-route-points"></a>**PAR-WORLD-OPENING-BAY-COAST-ROUTE-POINTS**<br>开场主水道曲线路点<br>豹绕行推进时沿主水道接近避难湾，命中后逆向游到主水道上游首点。 | [[0,0.075,-8],[0,0.075,1],[0,0.075,14],[0,0.075,23],[0.1,0.075,31],[-0.95,0.075,37.8],[-1.7,0.075,41.163],[-2.5,0.075,42.165],[-4,0.075,45],…（完整值见注册表） → [[0,0.075,-8],[0,0.075,1],[0,0.075,14],[0,0.075,23],[0.1,0.075,31],[-0.95,0.075,37.8],[-1.7,0.075,41.163],[-2.5,0.075,42.165],[-4,0.075,45],[-4,0.075,54.896],[-4.2,0.075,57.275],[-…（完整值见注册表） | 推进沿浅滩到湾的尾段。撤离从可达上游侧路点逆向续接至首点，采用豹浮姿高度；定向下游伏击实到 (0, -0.105, -7.999217) m。 | m<br>UNKNOWN | ↑UNKNOWN<br>↓UNKNOWN | PROPOSED / VERIFIED |
| <a id="par-world-opening-bay-deep-bed-y"></a>**PAR-WORLD-OPENING-BAY-DEEP-BED-Y**<br>主池和下游水底高度<br>主池及下游复用同一水底。 | -1.15 → -1.15 | 快转水面与下游点水深抽样约 1.15 m。 | m<br>UNKNOWN | ↑取决于场景内相邻岸线和实际通行包络。<br>↓取决于场景内相邻岸线和实际通行包络。 | PROPOSED / IMPLEMENTED |
| <a id="par-world-opening-bay-downstream-gate-position"></a>**PAR-WORLD-OPENING-BAY-DOWNSTREAM-GATE-POSITION**<br>开场下游空气墙位置<br>在绕后入口之后封住下游并给岔口留出转向空间。 | [-4,-0.2,77.75] → [-4,-0.2,77.75] | 撤游前前进和咬合未越过迎水面，主水道和绕后可用。撤游首帧解除，下游可通行，R 恢复。 | m<br>UNKNOWN | ↑UNKNOWN<br>↓UNKNOWN | PROPOSED / VERIFIED |
| <a id="par-world-opening-bay-downstream-gate-size"></a>**PAR-WORLD-OPENING-BAY-DOWNSTREAM-GATE-SIZE**<br>开场下游空气墙尺寸<br>空气墙碰撞体与两岸和水底相接，正前方和靠岸方向均封闭。 | [16.4,2,1.1] → [16.4,2,1.1] | 闭合时接通两岸。撤游首帧清空碰撞层，退场与团聚期间保持开放，R 恢复。 | m<br>UNKNOWN | ↑UNKNOWN<br>↓UNKNOWN | PROPOSED / VERIFIED |
| <a id="par-world-opening-bay-downstream-route-points"></a>**PAR-WORLD-OPENING-BAY-DOWNSTREAM-ROUTE-POINTS**<br>开场下游曲线路点<br>确认西口出洞后，豹利用空气墙前的第一个湾外路点，留出合法侧后咬合空间。 | [[-4.7,0.075,65.2],[-4.5,0.075,75.7],[-4.5,0.075,89.7],[-4.5,0.075,102.7]] → [[-4.7,0.075,65.2],[-4.5,0.075,75.7],[-4.5,0.075,89.7],[-4.5,0.075,102.7]] | 豹在第二控制点实际停止并面向下游。其 Z=75.7 m 在空气墙前，真实侧后咬合成功。 | m<br>UNKNOWN | ↑UNKNOWN<br>↓UNKNOWN | PROPOSED / VERIFIED |
| <a id="par-world-opening-bay-hull-size"></a>**PAR-WORLD-OPENING-BAY-HULL-SIZE**<br>母鳄灰盒通行体积<br>覆盖 Main 静态与抽样水面姿势的水平包络，垂直尺寸供灰盒水面碰撞。 | Vector3(1.88, 0.44, 7) → Vector3(1.88, 0.44, 7) | Main 水面姿态宽 1.87003 m、长 6.99777 m；灰盒快转水面和绕后露头逐角物理查询通过。 | m<br>UNKNOWN | ↑取决于场景内相邻岸线和实际通行包络。<br>↓取决于场景内相邻岸线和实际通行包络。 | PROPOSED / IMPLEMENTED |
| <a id="par-world-opening-bay-jaguar-retreat-points"></a>**PAR-WORLD-OPENING-BAY-JAGUAR-RETREAT-POINTS**<br>开场豹岸撤出曲线路点<br>原灰盒豹岸退场路径，保留供场景标注。 | [[6.5,0.61,30.5],[11,0.61,30.5],[15.5,0.61,30.5],[19,0.61,27],[25,0.61,26]] → [[6.5,0.61,30.5],[11,0.61,30.5],[15.5,0.61,30.5],[19,0.61,27],[25,0.61,26]] | 灰盒路线可视标注。第 8 幕实际撤离已改用主水道首点。 | m<br>UNKNOWN | ↑UNKNOWN<br>↓UNKNOWN | PROPOSED / VERIFIED |
| <a id="par-world-opening-bay-jaguar-size"></a>**PAR-WORLD-OPENING-BAY-JAGUAR-SIZE**<br>美洲豹灰盒展示尺寸<br>灰盒以 Main 当前启用的展示体型摆放。 | Vector3(0.86, 1.75, 3.54) → Vector3(0.86, 1.75, 3.54) | 灰盒实例与 Main 抽样尺寸误差小于 1 厘米。 | m<br>UNKNOWN | ↑扩大视觉占据范围。<br>↓缩小视觉占据范围。 | PROPOSED / VERIFIED |
| <a id="par-world-opening-bay-juvenile-size"></a>**PAR-WORLD-OPENING-BAY-JUVENILE-SIZE**<br>幼体灰盒展示尺寸<br>灰盒以 Main 当前启用的展示体型摆放。 | Vector3(0.75, 0.39, 1.58) → Vector3(0.75, 0.39, 1.58) | 灰盒实例与 Main 抽样尺寸误差小于 1 厘米。 | m<br>UNKNOWN | ↑扩大视觉占据范围。<br>↓缩小视觉占据范围。 | PROPOSED / VERIFIED |
| <a id="par-world-opening-bay-mud-bank-y"></a>**PAR-WORLD-OPENING-BAY-MUD-BANK-Y**<br>绕后泥岸碰撞顶面高度<br>相对湾根的实心泥岸高度，用以阻断豹视线。 | 2.5 → 2.5 | 生产豹感知的两条身体射线在遮蔽点均命中泥岸，开阔水域可见。 | m<br>UNKNOWN | ↑取决于场景内相邻岸线和实际通行包络。<br>↓取决于场景内相邻岸线和实际通行包络。 | PROPOSED / IMPLEMENTED |
| <a id="par-world-opening-bay-probe-safe-margin"></a>**PAR-WORLD-OPENING-BAY-PROBE-SAFE-MARGIN**<br>开场代理碰撞余量<br>让移动和转向检查使用同一灰盒碰撞余量，初始值按生产母鳄的碰撞余量搭设。 | 0.01 → 0.01 | 代理移动调用 CharacterBody3D，转向的形状查询读取同一实例属性。 | m<br>UNKNOWN | ↑以更大余量验通行和转向。<br>↓以更小余量验通行和转向。 | PROPOSED / IMPLEMENTED |
| <a id="par-world-opening-bay-probe-speed"></a>**PAR-WORLD-OPENING-BAY-PROBE-SPEED**<br>灰盒试走速度<br>供 O01 键盘代理测试通行。 | 4.0 → 4.0 | 键盘意向走完浅滩、下游及绕后往返；速度值静态读出。 | m/s<br>UNKNOWN | ↑取决于场景内相邻岸线和实际通行包络。<br>↓取决于场景内相邻岸线和实际通行包络。 | PROPOSED / IMPLEMENTED |
| <a id="par-world-opening-bay-probe-turn"></a>**PAR-WORLD-OPENING-BAY-PROBE-TURN**<br>灰盒试走转速<br>供 O01 键盘代理测试，意向逐帧查询转向后的形状。 | 135.0 → 135.0 | 键盘意向在掉头水面原地调头；转速值静态读出。 | deg/s<br>UNKNOWN | ↑取决于场景内相邻岸线和实际通行包络。<br>↓取决于场景内相邻岸线和实际通行包络。 | PROPOSED / IMPLEMENTED |
| <a id="par-world-opening-bay-refuge-bed-y"></a>**PAR-WORLD-OPENING-BAY-REFUGE-BED-Y**<br>避难湾水底高度<br>测试湾内较浅的水下地坪。 | -0.65 → -0.65 | 湾中心水深抽样约 0.65 m。 | m<br>UNKNOWN | ↑取决于场景内相邻岸线和实际通行包络。<br>↓取决于场景内相邻岸线和实际通行包络。 | PROPOSED / IMPLEMENTED |
| <a id="par-world-opening-bay-refuge-position"></a>**PAR-WORLD-OPENING-BAY-REFUGE-POSITION**<br>开场避难湾中心标记<br>标记避难湾中心和护送完成后的照料位置。 | Vector3(-4.7, 0, 65.2) → Vector3(-4.7, 0, 65.2) | 浅滩到湾中心为 34.54 m，原 51.72 m。所有幼体及母鳄到湾后照料点切到这里。 | m<br>UNKNOWN | ↑UNKNOWN<br>↓UNKNOWN | PROPOSED / VERIFIED |
| <a id="par-world-opening-bay-shallow-bed-y"></a>**PAR-WORLD-OPENING-BAY-SHALLOW-BED-Y**<br>浅滩水底高度<br>相对湾根，水面局部高度为零。浅滩水下地形颜色与底面相合。 | -0.25 → -0.25 | 浅滩水深抽样约 0.25 m。 | m<br>UNKNOWN | ↑取决于场景内相邻岸线和实际通行包络。<br>↓取决于场景内相邻岸线和实际通行包络。 | PROPOSED / IMPLEMENTED |
| <a id="par-world-opening-bay-tegu-size"></a>**PAR-WORLD-OPENING-BAY-TEGU-SIZE**<br>泰加蜥灰盒展示尺寸<br>灰盒以 Main 当前启用的展示体型摆放。 | Vector3(0.59, 0.37, 1.57) → Vector3(0.59, 0.37, 1.57) | 灰盒实例与 Main 抽样尺寸误差小于 1 厘米。 | m<br>UNKNOWN | ↑扩大视觉占据范围。<br>↓缩小视觉占据范围。 | PROPOSED / VERIFIED |
| <a id="par-world-opening-bay-water-bottom-mask"></a>**PAR-WORLD-OPENING-BAY-WATER-BOTTOM-MASK**<br>灰盒水底采样掩码<br>水底用第 2 层，地形阻挡与泥岸视线使用第 1 层。 | 2 → 2 | 共用水深采样在四个水中标记点均命中水底。 | physics layer bitmask<br>UNKNOWN | ↑取决于场景内相邻岸线和实际通行包络。<br>↓取决于场景内相邻岸线和实际通行包络。 | PROPOSED / IMPLEMENTED |
| <a id="par-world-opening-bay-water-size"></a>**PAR-WORLD-OPENING-BAY-WATER-SIZE**<br>开场水面范围<br>显示平面尺寸同时传给共享水体，定义水深采样的矩形范围。岸下矩形重叠区域由实心地形分隔。 | Vector2(52, 130.7) → Vector2(52, 130.7) | 同一平面尺寸用于水体采样。浅滩、避难湾分别实测 0.25、0.65 m 水深。 | m<br>UNKNOWN | ↑取决于场景内相邻岸线和实际通行包络。<br>↓取决于场景内相邻岸线和实际通行包络。 | PROPOSED / IMPLEMENTED |
| <a id="par-world-p06-attack-motion"></a>**PAR-WORLD-P06-ATTACK-MOTION**<br>P06嘴尖/蓄力突咬 p06_attack_motion<br>P06按次自动蓄力突咬；地面1m/水中1.3m和.45m跃起，Motor碰撞约束，阶段/轨迹唯一Resource来源；无伤害结算。 | N/A; single P06 Resource values, class defaults empty → {"action_id":"\u0026\"charge_lunge\"","water_action_id":"\u0026\"surface_charge_lunge\"","phases_seconds":"PackedFloat32Array(0.3, 0.2, 0.6)","trajectory_phases":"PackedFloat32Arra…（完整值见注册表） | Current29 checksPASS:waterRootpeak.2500877m,forward1.3002455m;ground1.0000005m,timingmarkersunchanged;tippeak.4097mabovesurface;landing/cancel/wall/readonlypassed. | s / normalized phase / metres<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-world-p07-layout-caiman_body_size_m"></a>**PAR-WORLD-P07-LAYOUT-CAIMAN_BODY_SIZE_M**<br>P07鳄鱼碰撞 caiman_body_size_m<br>P07独立水陆实验；Resource为唯一运行入口，不覆盖生产AI许可或P05/P06参数。 | Vector3(0.74, 0.55, 1.30) → Vector3(0.74, 0.55, 1.30) | Vector3(0.74, 0.55, 1.30) | m<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-world-p07-layout-caiman_head_extent_m"></a>**PAR-WORLD-P07-LAYOUT-CAIMAN_HEAD_EXTENT_M**<br>P07鳄鱼碰撞 caiman_head_extent_m<br>P07独立水陆实验；Resource为唯一运行入口，不覆盖生产AI许可或P05/P06参数。 | Vector3(0.35, 0.30, 0.80) → Vector3(0.35, 0.30, 0.80) | Vector3(0.35, 0.30, 0.80) | m<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-world-p07-layout-caiman_tail_length_m"></a>**PAR-WORLD-P07-LAYOUT-CAIMAN_TAIL_LENGTH_M**<br>P07鳄鱼碰撞 caiman_tail_length_m<br>P07独立水陆实验；Resource为唯一运行入口，不覆盖生产AI许可或P05/P06参数。 | 0.75 → 0.75 | 0.75 | m<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-world-p07-layout-fixture_positions_m"></a>**PAR-WORLD-P07-LAYOUT-FIXTURE_POSITIONS_M**<br>P07 水陆 fixture_positions_m<br>P07独立水陆实验；Resource为唯一运行入口，不覆盖生产AI许可或P05/P06参数。 | [Vector3(0, -1.6, 0), Vector3(0, -0.4, 0), Vector3(0, 0.4943842, -11.902638), Vector3(-12, 0.5, 2), Vector3(12, 0.4, 2), Vector3(12, -0.05, …（完整值见注册表） → [Vector3(0, -1.6, 0), Vector3(0, -0.4, 0), Vector3(0, 0.4943842, -11.902638), Vector3(-12, 0.5, 2), Vector3(12, 0.4, 2), Vector3(12, -0.05, 9)] | [Vector3(0, -1.6, 0), Vector3(0, -0.4, 0), Vector3(0, 0.4943842, -11.902638), Vector3(-12, 0.5, 2), Vector3(12, 0.4, 2), Vector3(12, -0.05, 9)] | m<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-world-p07-layout-fixture_sizes_m"></a>**PAR-WORLD-P07-LAYOUT-FIXTURE_SIZES_M**<br>P07 水陆 fixture_sizes_m<br>P07独立水陆实验；Resource为唯一运行入口，不覆盖生产AI许可或P05/P06参数。 | [Vector3(36, 0.4, 36), Vector3(32, 0.4, 12), Vector3(32, 0.4, 12), Vector3(3, 2, 1), Vector3(3, 0.2, 4), Vector3(5, 0.4, 5)] → [Vector3(36, 0.4, 36), Vector3(32, 0.4, 12), Vector3(32, 0.4, 12), Vector3(3, 2, 1), Vector3(3, 0.2, 4), Vector3(5, 0.4, 5)] | Resource values unchanged; independently sampled defaults UNVERIFIED | m<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-world-p07-layout-ramp_angle_rad"></a>**PAR-WORLD-P07-LAYOUT-RAMP_ANGLE_RAD**<br>P07 水陆 ramp_angle_rad<br>P07独立水陆实验；Resource为唯一运行入口，不覆盖生产AI许可或P05/P06参数。 | 0.15 → 0.15 | Resource values unchanged; independently sampled defaults UNVERIFIED | rad<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-world-p07-layout-spawn_points_m"></a>**PAR-WORLD-P07-LAYOUT-SPAWN_POINTS_M**<br>P07 水陆 spawn_points_m<br>P07独立水陆实验；Resource为唯一运行入口，不覆盖生产AI许可或P05/P06参数。 | [Vector3(-10, 0.3, 8), Vector3(-6, 0.3, 8), Vector3(-2, 0.3, 8), Vector3(2, 0.3, 8), Vector3(6, 0.3, 8), Vector3(10, 0.3, 8)] → [Vector3(-10, 0.3, 8), Vector3(-6, 0.3, 8), Vector3(-2, 0.3, 8), Vector3(2, 0.3, 8), Vector3(6, 0.3, 8), Vector3(10, 0.3, 8)] | Resource values unchanged; independently sampled defaults UNVERIFIED | m<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-world-p07-layout-surface_position_m"></a>**PAR-WORLD-P07-LAYOUT-SURFACE_POSITION_M**<br>P07 水陆 surface_position_m<br>P07独立水陆实验；Resource为唯一运行入口，不覆盖生产AI许可或P05/P06参数。 | Vector3(0, 0.35, 4) → Vector3(0, 0.35, 4) | Resource values unchanged; independently sampled defaults UNVERIFIED | m<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-world-p07-layout-surface_size_m"></a>**PAR-WORLD-P07-LAYOUT-SURFACE_SIZE_M**<br>P07 水陆 surface_size_m<br>P07独立水陆实验；Resource为唯一运行入口，不覆盖生产AI许可或P05/P06参数。 | Vector2(32, 20) → Vector2(32, 20) | Resource values unchanged; independently sampled defaults UNVERIFIED | m<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-world-p07-water-acceleration_mps2"></a>**PAR-WORLD-P07-WATER-ACCELERATION_MPS2**<br>P07 水陆 acceleration_mps2<br>P07独立水陆实验；Resource为唯一运行入口，不覆盖生产AI许可或P05/P06参数。 | 2.0 → 2.0 | Resource values unchanged; independently sampled defaults UNVERIFIED | m/s²<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-world-p07-water-bank_arrival_m"></a>**PAR-WORLD-P07-WATER-BANK_ARRIVAL_M**<br>P07 水陆 bank_arrival_m<br>P07独立水陆实验；Resource为唯一运行入口，不覆盖生产AI许可或P05/P06参数。 | 0.1 → 0.1 | P14.2c Main water fixture 21/22. Reverse dry landing passed. Forward bank_head_blocked. Authored shore UNVERIFIED. | m<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-world-p07-water-bank_reach_m"></a>**PAR-WORLD-P07-WATER-BANK_REACH_M**<br>P07 水陆 bank_reach_m<br>P07独立水陆实验；Resource为唯一运行入口，不覆盖生产AI许可或P05/P06参数。 | 1.0 → 1.0 | P14.2c Main water fixture 21/22. Reverse dry landing passed. Forward bank_head_blocked. Authored shore UNVERIFIED. | m<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-world-p07-water-bank_retry_s"></a>**PAR-WORLD-P07-WATER-BANK_RETRY_S**<br>P07 水陆 bank_retry_s<br>P07独立水陆实验；Resource为唯一运行入口，不覆盖生产AI许可或P05/P06参数。 | 0.5 → 0.5 | P14.2c Main water fixture 21/22. Reverse dry landing passed. Forward bank_head_blocked. Authored shore UNVERIFIED. | s<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-world-p07-water-bank_rise_m"></a>**PAR-WORLD-P07-WATER-BANK_RISE_M**<br>P07 水陆 bank_rise_m<br>P07独立水陆实验；Resource为唯一运行入口，不覆盖生产AI许可或P05/P06参数。 | 0.6 → 0.6 | P14.2c Main water fixture 21/22. Reverse dry landing passed. Forward bank_head_blocked. Authored shore UNVERIFIED. | m<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-world-p07-water-bank_speed_mps"></a>**PAR-WORLD-P07-WATER-BANK_SPEED_MPS**<br>P07 水陆 bank_speed_mps<br>P07独立水陆实验；Resource为唯一运行入口，不覆盖生产AI许可或P05/P06参数。 | 1.0 → 1.0 | P14.2c Main water fixture 21/22. Reverse dry landing passed. Forward bank_head_blocked. Authored shore UNVERIFIED. | m/s<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-world-p07-water-bank_stable_s"></a>**PAR-WORLD-P07-WATER-BANK_STABLE_S**<br>P07 水陆 bank_stable_s<br>P07独立水陆实验；Resource为唯一运行入口，不覆盖生产AI许可或P05/P06参数。 | 0.2 → 0.2 | P14.2c Main water fixture 21/22. Reverse dry landing passed. Forward bank_head_blocked. Authored shore UNVERIFIED. | s<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-world-p07-water-bank_timeout_s"></a>**PAR-WORLD-P07-WATER-BANK_TIMEOUT_S**<br>P07 水陆 bank_timeout_s<br>P07独立水陆实验；Resource为唯一运行入口，不覆盖生产AI许可或P05/P06参数。 | 5.0 → 5.0 | P14.2c Main water fixture 21/22. Reverse dry landing passed. Forward bank_head_blocked. Authored shore UNVERIFIED. | s<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-world-p07-water-blend_s"></a>**PAR-WORLD-P07-WATER-BLEND_S**<br>P07 水陆 blend_s<br>P07独立水陆实验；Resource为唯一运行入口，不覆盖生产AI许可或P05/P06参数。 | 0.30 → 0.30 | Resource values unchanged; independently sampled defaults UNVERIFIED | s<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-world-p07-water-bottom_range_m"></a>**PAR-WORLD-P07-WATER-BOTTOM_RANGE_M**<br>P07 水陆 bottom_range_m<br>显式水体的水底查询距离。守护和 Main 复用它检查母鳄候选与碰撞结算后的水域列。 | 8.0 → 8.0 | Resource values unchanged; independently sampled defaults UNVERIFIED | m<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-world-p07-water-enter_fraction"></a>**PAR-WORLD-P07-WATER-ENTER_FRACTION**<br>P07 水陆 enter_fraction<br>P07独立水陆实验；Resource为唯一运行入口，不覆盖生产AI许可或P05/P06参数。 | 0.55 → 0.55 | Resource values unchanged; independently sampled defaults UNVERIFIED | ratio (0..1)<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-world-p07-water-enter_s"></a>**PAR-WORLD-P07-WATER-ENTER_S**<br>P07 水陆 enter_s<br>P07独立水陆实验；Resource为唯一运行入口，不覆盖生产AI许可或P05/P06参数。 | 0.15 → 0.15 | Resource values unchanged; independently sampled defaults UNVERIFIED | s<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-world-p07-water-exit_fraction"></a>**PAR-WORLD-P07-WATER-EXIT_FRACTION**<br>P07 水陆 exit_fraction<br>P07独立水陆实验；Resource为唯一运行入口，不覆盖生产AI许可或P05/P06参数。 | 0.35 → 0.35 | Resource values unchanged; independently sampled defaults UNVERIFIED | ratio (0..1)<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-world-p07-water-exit_s"></a>**PAR-WORLD-P07-WATER-EXIT_S**<br>P07 水陆 exit_s<br>P07独立水陆实验；Resource为唯一运行入口，不覆盖生产AI许可或P05/P06参数。 | 0.20 → 0.20 | Resource values unchanged; independently sampled defaults UNVERIFIED | s<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-world-p07-water-float_fraction"></a>**PAR-WORLD-P07-WATER-FLOAT_FRACTION**<br>P07 水陆 float_fraction<br>浮游平衡高度使用的躯干浸没比例。 | 0.65 → 0.65 | 实现值保持。Main 平面与可选 P07 使用 -0.135 m 可见水面和 0.55 m 躯干高。P07 浮稳目标 -0.2175 m，实测占比接近 0.65。 | ratio (0..1)<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-world-p07-water-lateral_damping_per_s"></a>**PAR-WORLD-P07-WATER-LATERAL_DAMPING_PER_S**<br>P07 水陆 lateral_damping_per_s<br>P07独立水陆实验；Resource为唯一运行入口，不覆盖生产AI许可或P05/P06参数。 | 4.0 → 4.0 | Resource values unchanged; independently sampled defaults UNVERIFIED | s^-1<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-world-p07-water-speed_mps"></a>**PAR-WORLD-P07-WATER-SPEED_MPS**<br>P07 水陆 speed_mps<br>P07独立水陆实验；Resource为唯一运行入口，不覆盖生产AI许可或P05/P06参数。 | 2.6 → 2.6 | Resource values unchanged; independently sampled defaults UNVERIFIED | m/s<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-world-p07-water-spring_per_s2"></a>**PAR-WORLD-P07-WATER-SPRING_PER_S2**<br>P07 水陆 spring_per_s2<br>P07独立水陆实验；Resource为唯一运行入口，不覆盖生产AI许可或P05/P06参数。 | 18.0 → 18.0 | 默认值保持，Main 可选 P07 试用使用同一设置，开场及跃咬后实测浮稳。 | s^-2<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-world-p07-water-turn_accel_radps2"></a>**PAR-WORLD-P07-WATER-TURN_ACCEL_RADPS2**<br>P07 水陆 turn_accel_radps2<br>P07独立水陆实验；Resource为唯一运行入口，不覆盖生产AI许可或P05/P06参数。 | 2.0 → 2.0 | Resource values unchanged; independently sampled defaults UNVERIFIED | rad/s²<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-world-p07-water-turn_speed_radps"></a>**PAR-WORLD-P07-WATER-TURN_SPEED_RADPS**<br>P07 水陆 turn_speed_radps<br>P07独立水陆实验；Resource为唯一运行入口，不覆盖生产AI许可或P05/P06参数。 | 0.8 → 0.8 | Resource values unchanged; independently sampled defaults UNVERIFIED | rad/s<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-world-p07-water-vertical_damping_per_s"></a>**PAR-WORLD-P07-WATER-VERTICAL_DAMPING_PER_S**<br>P07 水陆 vertical_damping_per_s<br>P07独立水陆实验；Resource为唯一运行入口，不覆盖生产AI许可或P05/P06参数。 | 8.0 → 8.0 | 默认值保持，Main 可选 P07 同源阻尼与 P06 动作接管通过定向运行。 | s^-1<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-world-p07-water-vertical_limit_mps"></a>**PAR-WORLD-P07-WATER-VERTICAL_LIMIT_MPS**<br>P07 水陆 vertical_limit_mps<br>P07 浮游竖向速度限幅。 | 1.5 → 1.5 | 默认值保持。Main P06 平面水线限速和可选 P07 浮力限速复用此项。 | m/s<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-world-p11-hull-caiman"></a>**PAR-WORLD-P11-HULL-CAIMAN**<br>P11 母鳄三段碰撞包络<br>UNKNOWN | Empty dictionary when the P11 resource is not assigned → 0.723×0.288×2.827 | Full compound envelope 0.723×0.288×2.827 m; component origins/sizes in source. | m (actor-local x/y/z)<br>… | ↑UNKNOWN<br>↓UNKNOWN | PROPOSED / IMPLEMENTED |
| <a id="par-world-p11-hull-jaguar"></a>**PAR-WORLD-P11-HULL-JAGUAR**<br>P11 美洲豹三段碰撞包络<br>UNKNOWN | Empty dictionary when the P11 resource is not assigned → 0.346×0.702×1.418 | Full compound envelope 0.346×0.702×1.418 m; component origins/sizes in source. | m (actor-local x/y/z)<br>… | ↑UNKNOWN<br>↓UNKNOWN | PROPOSED / IMPLEMENTED |
| <a id="par-world-p11-hull-tegu"></a>**PAR-WORLD-P11-HULL-TEGU**<br>P11 泰加蜥三段碰撞包络<br>UNKNOWN | Empty dictionary when the P11 resource is not assigned → 0.450×0.278×1.213 | Full compound envelope 0.450×0.278×1.213 m; component origins/sizes in source. | m (actor-local x/y/z)<br>… | ↑UNKNOWN<br>↓UNKNOWN | PROPOSED / IMPLEMENTED |
| <a id="par-world-p11-peer-core-horizontal-ratio"></a>**PAR-WORLD-P11-PEER-CORE-HORIZONTAL-RATIO**<br>P11 动物互撞躯干核心的水平比例<br>UNKNOWN | 1 → 0.65 | 0.65 of torso x/z sizes, same y size and local offset. Main mother core is 0.676×0.55×1.04 m with local Z=-0.95 m. World rays exclude the core layer. | ratio<br>0.1…1 | ↑UNKNOWN<br>↓UNKNOWN | PROPOSED / IMPLEMENTED |
| <a id="par-world-semantic_zone-cover_multiplier"></a>**PAR-WORLD-SEMANTIC_ZONE-COVER_MULTIPLIER**<br>区域视觉怀疑倍率<br>配置区域视觉怀疑倍率；适用对象与分支见来源、使用条件和关联公式。 | 1.0 → 1.0 | Main/GameplayZones/NestZone=1.0; Main/GameplayZones/RootChannelZone=0.55; Main/GameplayZones/OpenWaterZone=1.2; Main/GameplayZones/AmbushZone=0.75; Main/GameplayZones/ThreatBankZone=1.0; Main/GameplayZones/JaguarBankZone=1.0; Main/GameplayZones/LeafRefugeZone=0.6 | 无量纲（含比例/权重/门槛，非全部0–1）<br>0.05…2.0 | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / OVERRIDDEN |
| <a id="par-world-semantic_zone-noise_multiplier"></a>**PAR-WORLD-SEMANTIC_ZONE-NOISE_MULTIPLIER**<br>区域水声半径倍率<br>配置区域水声半径倍率；适用对象与分支见来源、使用条件和关联公式。 | 1.0 → 1.0 | Main/GameplayZones/NestZone=1.0; Main/GameplayZones/RootChannelZone=0.65; Main/GameplayZones/OpenWaterZone=1.35; Main/GameplayZones/AmbushZone=0.85; Main/GameplayZones/ThreatBankZone=1.0; Main/GameplayZones/JaguarBankZone=1.0; Main/GameplayZones/LeafRefugeZone=0.6 | 无量纲（含比例/权重/门槛，非全部0–1）<br>0.05…2.0 | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / OVERRIDDEN |
| <a id="par-world-semantic_zone-zone_priority"></a>**PAR-WORLD-SEMANTIC_ZONE-ZONE_PRIORITY**<br>重叠区域优先级<br>配置重叠区域优先级；适用对象与分支见来源、使用条件和关联公式。 | 10 → 10 | Main/GameplayZones/NestZone=40; Main/GameplayZones/RootChannelZone=10; Main/GameplayZones/OpenWaterZone=10; Main/GameplayZones/AmbushZone=20; Main/GameplayZones/ThreatBankZone=30; Main/GameplayZones/JaguarBankZone=30; Main/GameplayZones/LeafRefugeZone=30 | UNKNOWN<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / OVERRIDDEN |
| <a id="par-world-terrain-metadata_design_extent-cdf45cc1be"></a>**PAR-WORLD-TERRAIN-METADATA_DESIGN_EXTENT-CDF45CC1BE**<br>场景属性：metadata/design_extent<br>配置TerrainRoot的metadata/design_extent；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → Vector2(95, 75) | UNVERIFIED | 混合/世界坐标；分量见源属性语义<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-world-terrain-metadata_mother_query_size-5fd126da3b"></a>**PAR-WORLD-TERRAIN-METADATA_MOTHER_QUERY_SIZE-5FD126DA3B**<br>场景属性：metadata/mother_query_size<br>配置TerrainRoot的metadata/mother_query_size；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → Vector3(1.6, 0.55, 2.8) | UNVERIFIED | 混合/世界坐标；分量见源属性语义<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-world-terrain-metadata_outline-ce5851acbd"></a>**PAR-WORLD-TERRAIN-METADATA_OUTLINE-CE5851ACBD**<br>场景属性：metadata/outline<br>配置TerrainRoot的metadata/outline；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → PackedVector2Array(-45, 14, -29, 15, -17, 12, 3, 14, 20, 12, 43, 13, 47, 5, 44, -9, 47, -22, 45, -37, 46, -57, 36, -60, 19, -58, 2, -60, -15, -58, -32, -60, -46, -57, -45, -42, -48…（完整值见注册表） | UNVERIFIED | 混合/世界坐标；分量见源属性语义<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-world-terrain-metadata_route_b_branch-400bf8f104"></a>**PAR-WORLD-TERRAIN-METADATA_ROUTE_B_BRANCH-400BF8F104**<br>场景属性：metadata/route_b_branch<br>配置TerrainRoot的metadata/route_b_branch；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → PackedVector2Array(-18, -5, -18.374023, -4.9917603, -18.866405, -4.9692383, -19.460741, -4.93573, -20.140625, -4.8945313, -20.507519, -4.872078, -20.889648, -4.848938, -21.28496, -…（完整值见注册表） | UNVERIFIED | 混合/世界坐标；分量见源属性语义<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-world-terrain-metadata_route_b_cross-cb595bc077"></a>**PAR-WORLD-TERRAIN-METADATA_ROUTE_B_CROSS-CB595BC077**<br>场景属性：metadata/route_b_cross<br>配置TerrainRoot的metadata/route_b_cross；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → PackedVector2Array(-19, -29, -18.643652, -28.514551, -18.414318, -28.176353, -18.155468, -27.78828, -17.870544, -27.360657, -17.562988, -26.903809, -17.236242, -26.428064, -16.8937…（完整值见注册表） | UNVERIFIED | 混合/世界坐标；分量见源属性语义<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-world-terrain-metadata_route_b-89238e7d7f"></a>**PAR-WORLD-TERRAIN-METADATA_ROUTE_B-89238E7D7F**<br>场景属性：metadata/route_b<br>配置TerrainRoot的metadata/route_b；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → PackedVector2Array(-5, 0, -5.6083007, 0.030761719, -6.0167847, 0.06427002, -6.4820313, 0.10546875, -6.994446, 0.15106201, -7.5444336, 0.1977539, -8.1224, 0.24224854, -8.71875, 0.28…（完整值见注册表） | UNVERIFIED | 混合/世界坐标；分量见源属性语义<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-world-terrain-metadata_route_c_branch-19adc84111"></a>**PAR-WORLD-TERRAIN-METADATA_ROUTE_C_BRANCH-19ADC84111**<br>场景属性：metadata/route_c_branch<br>配置TerrainRoot的metadata/route_c_branch；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → PackedVector2Array(22, -7, 22.303772, -7.1240234, 22.700489, -7.2703123, 23.177626, -7.4376955, 23.722656, -7.625, 24.32306, -7.8310547, 24.966309, -8.0546875, 25.300087, -8.172729…（完整值见注册表） | UNVERIFIED | 混合/世界坐标；分量见源属性语义<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-world-terrain-metadata_route_c-c377b92b7f"></a>**PAR-WORLD-TERRAIN-METADATA_ROUTE_C-C377B92B7F**<br>场景属性：metadata/route_c<br>配置TerrainRoot的metadata/route_c；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → PackedVector2Array(5, 0, 5.331482, -0.024414063, 5.7557616, -0.04296875, 6.26134, -0.058007807, 6.8367186, -0.07187499, 7.470398, -0.086914055, 8.150879, -0.105468735, 8.505076, -0…（完整值见注册表） | UNVERIFIED | 混合/世界坐标；分量见源属性语义<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-world-terrain-metadata_route_e-b7e023cb5c"></a>**PAR-WORLD-TERRAIN-METADATA_ROUTE_E-B7E023CB5C**<br>场景属性：metadata/route_e<br>配置TerrainRoot的metadata/route_e；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → PackedVector2Array(-2, -32, -2.0368166, -32.374805, -2.0507813, -32.907814, -2.065918, -33.555664, -2.0814333, -33.909107, -2.10625, -34.275, -2.1433716, -34.647926, -2.1958008, -3…（完整值见注册表） | UNVERIFIED | 混合/世界坐标；分量见源属性语义<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-world-terrain-metadata_route_ef-9b4632035d"></a>**PAR-WORLD-TERRAIN-METADATA_ROUTE_EF-9B4632035D**<br>场景属性：metadata/route_ef<br>配置TerrainRoot的metadata/route_ef；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → PackedVector2Array(-10, -47, -9.578796, -47.040894, -9.053809, -47.104492, -8.436096, -47.18655, -8.095924, -47.23317, -7.736719, -47.282814, -7.359862, -47.334946, -6.966736, -47.…（完整值见注册表） | UNVERIFIED | 混合/世界坐标；分量见源属性语义<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-world-terrain-metadata_route_f-d8b863cf43"></a>**PAR-WORLD-TERRAIN-METADATA_ROUTE_F-D8B863CF43**<br>场景属性：metadata/route_f<br>配置TerrainRoot的metadata/route_f；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → PackedVector2Array(3, -33, 3.2955322, -33.16162, 3.6697264, -33.3625, 4.1133547, -33.598534, 4.6171875, -33.865623, 5.171997, -34.159668, 5.7685547, -34.476563, 6.079605, -34.64229…（完整值见注册表） | UNVERIFIED | 混合/世界坐标；分量见源属性语义<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-world-terrain-metadata_route_g-b5cd3980fa"></a>**PAR-WORLD-TERRAIN-METADATA_ROUTE_G-B5CD3980FA**<br>场景属性：metadata/route_g<br>配置TerrainRoot的metadata/route_g；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → PackedVector2Array(-25, -14, -25.632912, -13.883301, -26.068201, -13.8197155, -26.566406, -13.750782, -27.115295, -13.67511, -27.702637, -13.591309, -28.3162, -13.497986, -28.94375…（完整值见注册表） | UNVERIFIED | 混合/世界坐标；分量见源属性语义<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-world-terrain-metadata_width_b_branch-343b594bc1"></a>**PAR-WORLD-TERRAIN-METADATA_WIDTH_B_BRANCH-343B594BC1**<br>场景属性：metadata/width_b_branch<br>配置TerrainRoot的metadata/width_b_branch；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → 3.8 | UNVERIFIED | UNKNOWN<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-world-terrain-metadata_width_b_cross-d7c002c972"></a>**PAR-WORLD-TERRAIN-METADATA_WIDTH_B_CROSS-D7C002C972**<br>场景属性：metadata/width_b_cross<br>配置TerrainRoot的metadata/width_b_cross；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → 5.2 | UNVERIFIED | UNKNOWN<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-world-terrain-metadata_width_b-57f3ce3b28"></a>**PAR-WORLD-TERRAIN-METADATA_WIDTH_B-57F3CE3B28**<br>场景属性：metadata/width_b<br>配置TerrainRoot的metadata/width_b；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → 3.8 | UNVERIFIED | UNKNOWN<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-world-terrain-metadata_width_c_branch-7481811f00"></a>**PAR-WORLD-TERRAIN-METADATA_WIDTH_C_BRANCH-7481811F00**<br>场景属性：metadata/width_c_branch<br>配置TerrainRoot的metadata/width_c_branch；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → 4.8 | UNVERIFIED | UNKNOWN<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-world-terrain-metadata_width_c-52743528a6"></a>**PAR-WORLD-TERRAIN-METADATA_WIDTH_C-52743528A6**<br>场景属性：metadata/width_c<br>配置TerrainRoot的metadata/width_c；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → 7.6 | UNVERIFIED | UNKNOWN<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-world-terrain-metadata_width_e-a76f204114"></a>**PAR-WORLD-TERRAIN-METADATA_WIDTH_E-A76F204114**<br>场景属性：metadata/width_e<br>配置TerrainRoot的metadata/width_e；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → 7.0 | UNVERIFIED | UNKNOWN<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-world-terrain-metadata_width_ef-c9a169b46d"></a>**PAR-WORLD-TERRAIN-METADATA_WIDTH_EF-C9A169B46D**<br>场景属性：metadata/width_ef<br>配置TerrainRoot的metadata/width_ef；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → 4.4 | UNVERIFIED | UNKNOWN<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-world-terrain-metadata_width_f-5b7c7a4ee8"></a>**PAR-WORLD-TERRAIN-METADATA_WIDTH_F-5B7C7A4EE8**<br>场景属性：metadata/width_f<br>配置TerrainRoot的metadata/width_f；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → 6.6 | UNVERIFIED | UNKNOWN<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-world-terrain-metadata_width_g-eb3e3fdbe3"></a>**PAR-WORLD-TERRAIN-METADATA_WIDTH_G-EB3E3FDBE3**<br>场景属性：metadata/width_g<br>配置TerrainRoot的metadata/width_g；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → 4.6 | UNVERIFIED | UNKNOWN<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-world-waypoint_routes-attachment_distance"></a>**PAR-WORLD-WAYPOINT_ROUTES-ATTACHMENT_DISTANCE**<br>路点端点连接最大距离<br>配置路点端点连接最大距离；适用对象与分支见来源、使用条件和关联公式。 | 4.0 → 4.0 | Main/MotherPlaceholder/Waypoints=4.0 | m（按当前世界坐标约定）<br>UNKNOWN | ↑扩大对应查询/到达/影响范围；不同用途对难度可能相反，按公式判断。<br>↓缩小对应范围；可能改变识别、退出证明或可达性。 | UNKNOWN / VERIFIED |
| <a id="par-world-waypoint_routes-jaguar_height"></a>**PAR-WORLD-WAYPOINT_ROUTES-JAGUAR_HEIGHT**<br>强敌中心离表面高度<br>配置强敌中心离表面高度；适用对象与分支见来源、使用条件和关联公式。 | 0.9 → 0.9 | Main/MotherPlaceholder/Waypoints=0.9 | m（按当前世界坐标约定）<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-world-waypoint_routes-jaguar_max_slope"></a>**PAR-WORLD-WAYPOINT_ROUTES-JAGUAR_MAX_SLOPE**<br>强敌路径最大升高坡率<br>配置强敌路径最大升高坡率；适用对象与分支见来源、使用条件和关联公式。 | 0.8 → 0.8 | Main/MotherPlaceholder/Waypoints=0.8 | 升高/水平距离（无量纲）<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-world-waypoint_routes-jaguar_max_step"></a>**PAR-WORLD-WAYPOINT_ROUTES-JAGUAR_MAX_STEP**<br>强敌单采样最大台阶<br>配置强敌单采样最大台阶；适用对象与分支见来源、使用条件和关联公式。 | 0.4 → 0.4 | Main/MotherPlaceholder/Waypoints=0.4 | m（按当前世界坐标约定）<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-world-waypoint_routes-jaguar_radius"></a>**PAR-WORLD-WAYPOINT_ROUTES-JAGUAR_RADIUS**<br>强敌碰撞球半径<br>配置强敌碰撞球半径；适用对象与分支见来源、使用条件和关联公式。 | 0.4 → 0.4 | Main/MotherPlaceholder/Waypoints=0.4 | m（按当前世界坐标约定）<br>UNKNOWN | ↑扩大对应查询/到达/影响范围；不同用途对难度可能相反，按公式判断。<br>↓缩小对应范围；可能改变识别、退出证明或可达性。 | UNKNOWN / VERIFIED |

### 类别 J

| ID／名称／用途 | 默认 → 当前实现 | 运行时有效值 | 单位／范围 | 增大／减小 | 设计／实现状态 |
|---|---|---|---|---|---|
| <a id="par-world-gameplay_zones-collision_layer-22f616f749"></a>**PAR-WORLD-GAMEPLAY_ZONES-COLLISION_LAYER-22F616F749**<br>场景属性：collision_layer<br>配置AmbushZone的collision_layer；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → 0 | UNVERIFIED | bitmask（位标）<br>N/A…N/A | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-world-gameplay_zones-collision_layer-2d545b4eea"></a>**PAR-WORLD-GAMEPLAY_ZONES-COLLISION_LAYER-2D545B4EEA**<br>场景属性：collision_layer<br>配置NestZone的collision_layer；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → 0 | UNVERIFIED | bitmask（位标）<br>N/A…N/A | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-world-gameplay_zones-collision_layer-2fd8ab4371"></a>**PAR-WORLD-GAMEPLAY_ZONES-COLLISION_LAYER-2FD8AB4371**<br>场景属性：collision_layer<br>配置RootChannelZone的collision_layer；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → 0 | UNVERIFIED | bitmask（位标）<br>N/A…N/A | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-world-gameplay_zones-collision_layer-37b88774f0"></a>**PAR-WORLD-GAMEPLAY_ZONES-COLLISION_LAYER-37B88774F0**<br>场景属性：collision_layer<br>配置MotherProbe的collision_layer；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → 2 | UNVERIFIED | bitmask（位标）<br>N/A…N/A | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-world-gameplay_zones-collision_layer-56a897d03b"></a>**PAR-WORLD-GAMEPLAY_ZONES-COLLISION_LAYER-56A897D03B**<br>场景属性：collision_layer<br>配置LeafRefugeZone的collision_layer；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → 0 | UNVERIFIED | bitmask（位标）<br>N/A…N/A | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-world-gameplay_zones-collision_layer-8bd7d956e2"></a>**PAR-WORLD-GAMEPLAY_ZONES-COLLISION_LAYER-8BD7D956E2**<br>场景属性：collision_layer<br>配置JaguarBankZone的collision_layer；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → 0 | UNVERIFIED | bitmask（位标）<br>N/A…N/A | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-world-gameplay_zones-collision_layer-911d2274d5"></a>**PAR-WORLD-GAMEPLAY_ZONES-COLLISION_LAYER-911D2274D5**<br>场景属性：collision_layer<br>配置OpenWaterZone的collision_layer；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → 0 | UNVERIFIED | bitmask（位标）<br>N/A…N/A | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-world-gameplay_zones-collision_layer-b32b14abd2"></a>**PAR-WORLD-GAMEPLAY_ZONES-COLLISION_LAYER-B32B14ABD2**<br>场景属性：collision_layer<br>配置ThreatBankZone的collision_layer；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → 0 | UNVERIFIED | bitmask（位标）<br>N/A…N/A | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-world-gameplay_zones-collision_mask-1b17993308"></a>**PAR-WORLD-GAMEPLAY_ZONES-COLLISION_MASK-1B17993308**<br>相机障碍查询位标<br>配置相机障碍查询位标；适用对象与分支见来源、使用条件和关联公式。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → 0 | UNVERIFIED | bitmask（位标）<br>N/A…N/A | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-world-gameplay_zones-collision_mask-4eec76a6e0"></a>**PAR-WORLD-GAMEPLAY_ZONES-COLLISION_MASK-4EEC76A6E0**<br>相机障碍查询位标<br>配置相机障碍查询位标；适用对象与分支见来源、使用条件和关联公式。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → 2 | UNVERIFIED | bitmask（位标）<br>N/A…N/A | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-world-gameplay_zones-collision_mask-512c6fd0bd"></a>**PAR-WORLD-GAMEPLAY_ZONES-COLLISION_MASK-512C6FD0BD**<br>相机障碍查询位标<br>配置相机障碍查询位标；适用对象与分支见来源、使用条件和关联公式。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → 2 | UNVERIFIED | bitmask（位标）<br>N/A…N/A | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-world-gameplay_zones-collision_mask-7a9f27e0f0"></a>**PAR-WORLD-GAMEPLAY_ZONES-COLLISION_MASK-7A9F27E0F0**<br>相机障碍查询位标<br>配置相机障碍查询位标；适用对象与分支见来源、使用条件和关联公式。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → 2 | UNVERIFIED | bitmask（位标）<br>N/A…N/A | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-world-gameplay_zones-collision_mask-89d242a656"></a>**PAR-WORLD-GAMEPLAY_ZONES-COLLISION_MASK-89D242A656**<br>相机障碍查询位标<br>配置相机障碍查询位标；适用对象与分支见来源、使用条件和关联公式。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → 2 | UNVERIFIED | bitmask（位标）<br>N/A…N/A | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-world-gameplay_zones-collision_mask-bb58dfd0f1"></a>**PAR-WORLD-GAMEPLAY_ZONES-COLLISION_MASK-BB58DFD0F1**<br>相机障碍查询位标<br>配置相机障碍查询位标；适用对象与分支见来源、使用条件和关联公式。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → 2 | UNVERIFIED | bitmask（位标）<br>N/A…N/A | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-world-gameplay_zones-collision_mask-dc546196e9"></a>**PAR-WORLD-GAMEPLAY_ZONES-COLLISION_MASK-DC546196E9**<br>相机障碍查询位标<br>配置相机障碍查询位标；适用对象与分支见来源、使用条件和关联公式。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → 2 | UNVERIFIED | bitmask（位标）<br>N/A…N/A | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-world-gameplay_zones-collision_mask-dce0bc56b2"></a>**PAR-WORLD-GAMEPLAY_ZONES-COLLISION_MASK-DCE0BC56B2**<br>相机障碍查询位标<br>配置相机障碍查询位标；适用对象与分支见来源、使用条件和关联公式。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → 2 | UNVERIFIED | bitmask（位标）<br>N/A…N/A | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-world-gameplay_zones-layer-6b867ed42b"></a>**PAR-WORLD-GAMEPLAY_ZONES-LAYER-6B867ED42B**<br>场景属性：layer<br>配置ZoneDebug的layer；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → 10 | UNVERIFIED | bitmask（位标）<br>N/A…N/A | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-world-gameplay_zones-occluder_mask"></a>**PAR-WORLD-GAMEPLAY_ZONES-OCCLUDER_MASK**<br>视线遮挡查询位标<br>配置视线遮挡查询位标；适用对象与分支见来源、使用条件和关联公式。 | 4 → 4 | Main/GameplayZones=4 | bitmask（位标）<br>N/A…N/A | ↑N/A（编码/选择值，不能按大或小调平衡）<br>↓N/A（编码/选择值，不能按大或小调平衡） | UNKNOWN / VERIFIED |
| <a id="par-world-gameplay_zones-probe_layer"></a>**PAR-WORLD-GAMEPLAY_ZONES-PROBE_LAYER**<br>母体区域探针层位标<br>配置母体区域探针层位标；适用对象与分支见来源、使用条件和关联公式。 | 2 → 2 | Main/GameplayZones=2 | bitmask（位标）<br>N/A…N/A | ↑N/A（编码/选择值，不能按大或小调平衡）<br>↓N/A（编码/选择值，不能按大或小调平衡） | UNKNOWN / VERIFIED |
| <a id="par-world-p09-pounce-profile"></a>**PAR-WORLD-P09-POUNCE-PROFILE**<br>phases_seconds;trajectory_phases;trajectory_meters;water_trajectory_meters;hit_rules;cancel_rules（P0…（完整值见注册表）<br>Experimental P09 only; existing production movement/perception/water permissions unchanged | N/A; isolated Resource definition/override only → [gd_resource type="Resource" script_class="AnimalAttackProfile" load_steps=2 format=3]  [ext_resource type="Script" path="res://scripts/animal/attack_profile.gd" id="1"]  [resource…（完整值见注册表） | P09 land remains unchanged. P12 water pairing projects land knots onto the horizontal plane and derives timing from the existing swim_bite clip. O05 使用原相位和水中路点的水平投影，闭颌帧对齐现有接触时点，键盘回放已验。画面和硬件 UNVERIFIED。 | s / m / normalized phase / flags<br>N/A mixed units…N/A mixed units | ↑Depends on the selected field; no monotonic difficulty claim<br>↓Depends on the selected field; no monotonic difficulty claim | PROPOSED / IMPLEMENTED |
| <a id="par-world-project-config_version-8b85978cf4"></a>**PAR-WORLD-PROJECT-CONFIG_VERSION-8B85978CF4**<br>技术常量：config_version<br>源码中固定的技术/复合常量；完整表达式和实际使用位置保留，未推断负责人意图。 | 5 → 5 | UNVERIFIED | UNKNOWN<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / IMPLEMENTED |
| <a id="par-world-waypoint_routes-obstacle_mask"></a>**PAR-WORLD-WAYPOINT_ROUTES-OBSTACLE_MASK**<br>实体障碍查询位标<br>配置实体障碍查询位标；适用对象与分支见来源、使用条件和关联公式。 | 1 → 1 | Main/MotherPlaceholder/Waypoints=1 | bitmask（位标）<br>N/A…N/A | ↑N/A（编码/选择值，不能按大或小调平衡）<br>↓N/A（编码/选择值，不能按大或小调平衡） | UNKNOWN / VERIFIED |

### 类别 K

| ID／名称／用途 | 默认 → 当前实现 | 运行时有效值 | 单位／范围 | 增大／减小 | 设计／实现状态 |
|---|---|---|---|---|---|
| <a id="par-world-dualsense_test-anchor_bottom-244274fec5"></a>**PAR-WORLD-DUALSENSE_TEST-ANCHOR_BOTTOM-244274FEC5**<br>场景属性：anchor_bottom<br>配置DualSenseTest的anchor_bottom；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → 1.0 | UNVERIFIED | UNKNOWN<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-world-dualsense_test-anchor_right-8657e63a64"></a>**PAR-WORLD-DUALSENSE_TEST-ANCHOR_RIGHT-8657E63A64**<br>场景属性：anchor_right<br>配置DualSenseTest的anchor_right；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → 1.0 | UNVERIFIED | UNKNOWN<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-world-dualsense_test-anchors_preset-f48ce03d71"></a>**PAR-WORLD-DUALSENSE_TEST-ANCHORS_PRESET-F48CE03D71**<br>场景属性：anchors_preset<br>配置DualSenseTest的anchors_preset；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → 15 | UNVERIFIED | UNKNOWN<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-world-dualsense_test-grow_horizontal-5240dbe6c7"></a>**PAR-WORLD-DUALSENSE_TEST-GROW_HORIZONTAL-5240DBE6C7**<br>场景属性：grow_horizontal<br>配置DualSenseTest的grow_horizontal；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → 2 | UNVERIFIED | UNKNOWN<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-world-dualsense_test-grow_vertical-ee643687e8"></a>**PAR-WORLD-DUALSENSE_TEST-GROW_VERTICAL-EE643687E8**<br>场景属性：grow_vertical<br>配置DualSenseTest的grow_vertical；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → 2 | UNVERIFIED | UNKNOWN<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-world-dualsense_test-layout_mode-f1580bd063"></a>**PAR-WORLD-DUALSENSE_TEST-LAYOUT_MODE-F1580BD063**<br>场景属性：layout_mode<br>配置DualSenseTest的layout_mode；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → 3 | UNVERIFIED | UNKNOWN<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-world-gameplay_zones-debug_volumes"></a>**PAR-WORLD-GAMEPLAY_ZONES-DEBUG_VOLUMES**<br>调试区域体积开关<br>配置调试区域体积开关；适用对象与分支见来源、使用条件和关联公式。 | false → false | Main/GameplayZones=False | N/A（开关）<br>N/A…N/A | ↑true启用该分支；是否有生产调用见条件。<br>↓false关闭该分支，不等同删除实现。 | UNKNOWN / VERIFIED |
| <a id="par-world-perception_test-fast_test_speed"></a>**PAR-WORLD-PERCEPTION_TEST-FAST_TEST_SPEED**<br>感知夹具快速<br>配置感知夹具快速；适用对象与分支见来源、使用条件和关联公式。 | 6.0 → 6.0 | UNVERIFIED | m/s<br>UNKNOWN | ↑相应速度/变化率/幅度更高；须区分控制输入、角色速度和反馈幅度。<br>↓相应变化更慢/更弱；实际结果还受限幅、状态、碰撞约束。 | UNKNOWN / IMPLEMENTED |
| <a id="par-world-perception_test-normal_test_speed"></a>**PAR-WORLD-PERCEPTION_TEST-NORMAL_TEST_SPEED**<br>感知夹具普通速度<br>配置感知夹具普通速度；适用对象与分支见来源、使用条件和关联公式。 | 3.0 → 3.0 | UNVERIFIED | m/s<br>UNKNOWN | ↑相应速度/变化率/幅度更高；须区分控制输入、角色速度和反馈幅度。<br>↓相应变化更慢/更弱；实际结果还受限幅、状态、碰撞约束。 | UNKNOWN / IMPLEMENTED |
| <a id="par-world-perception_test-slow_test_speed"></a>**PAR-WORLD-PERCEPTION_TEST-SLOW_TEST_SPEED**<br>感知夹具慢速<br>配置感知夹具慢速；适用对象与分支见来源、使用条件和关联公式。 | 1.0 → 1.0 | UNVERIFIED | m/s<br>UNKNOWN | ↑相应速度/变化率/幅度更高；须区分控制输入、角色速度和反馈幅度。<br>↓相应变化更慢/更弱；实际结果还受限幅、状态、碰撞约束。 | UNKNOWN / IMPLEMENTED |
| <a id="par-world-perception_test-ui_interval"></a>**PAR-WORLD-PERCEPTION_TEST-UI_INTERVAL**<br>夹具界面刷新间隔<br>配置夹具界面刷新间隔；适用对象与分支见来源、使用条件和关联公式。 | 0.15 → 0.15 | UNVERIFIED | s<br>UNKNOWN | ↑相应动作/更新更迟或更少；与其他阶段总时长同时约束。<br>↓更早/更频繁；不保证能绕过其他冷却或释放门槛。 | UNKNOWN / IMPLEMENTED |
| <a id="par-world-semantic_zone-debug_visible"></a>**PAR-WORLD-SEMANTIC_ZONE-DEBUG_VISIBLE**<br>调试可视化开关<br>配置调试可视化开关；适用对象与分支见来源、使用条件和关联公式。 | false → false | Main/GameplayZones/NestZone=False; Main/GameplayZones/RootChannelZone=False; Main/GameplayZones/OpenWaterZone=False; Main/GameplayZones/AmbushZone=False; Main/GameplayZones/ThreatBankZone=False; Main/GameplayZones/JaguarBankZone=False; Main/GameplayZones/LeafRefugeZone=False | N/A（开关）<br>N/A…N/A | ↑true启用该分支；是否有生产调用见条件。<br>↓false关闭该分支，不等同删除实现。 | UNKNOWN / VERIFIED |

### 本系统公式与计算案例

下列例子是说明运算步骤，不是新批准的设计值。每个公式的参数依赖由FORMULAS.json中的Parameter ID关联；同一参数修改后必须复核所有引用它的公式。

#### F-WORLD-OPENING-DETOUR-BENDS — 绕后回折与入洞的等宽弧线



计算顺序：内外岸半径 = 中线半径 ∓ 相邻水道净宽 / 2。90° Bézier 切线手柄长度 = 4/3 × tan(π/8) × 中线半径。

取整：场景坐标保留四位小数，径向宽度用水线物理射线核对。。限制：各弯采用相邻通道的宽度。两弯之间的东侧直段沿用原断面。。条件：独立开场回折和东侧入洞路径。。

例子：回折 6.55 − 2.45 = 4.10 m，入洞 7.60 − 4.40 = 3.20 m。15°、45°、75° 的射线实测相应净宽。持续 W 的完整回程约 22 秒。

输入参数ID：PAR-WORLD-OPENING-BAY-BYPASS-BANK-OUTLINE、PAR-WORLD-OPENING-BAY-BYPASS-MUD-OUTLINE、PAR-WORLD-OPENING-BAY-CAVE-SIZE、PAR-WORLD-OPENING-BAY-CAVE-POSITION、PAR-WORLD-OPENING-BAY-BYPASS-ROUTE-POINTS、PAR-WORLD-OPENING-BAY-CAVE-ROUTE-POINTS。输出是上述表达式的结果；不是另一个独立维护的配置值。

代码来源：scenes/opening/opening_bay.tscn / scripts/opening/return_cave_guide.gd / tests/opening_bay_test.gd / tests/opening_ambush_test.gd。公式状态：PROPOSED；Godot 4.7.2 实体径向断面、洞顶和持续按 W 回放通过。窗口观感和硬件 UNVERIFIED。。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。

#### F-WORLD-OPENING-CAVE-APPROACH-SHIFT — 洞前等宽岸线平移



计算顺序：两岸 X 各加上 ΔX(Z)。ΔX 在 z=48、49.75、51.5 m 依次取 0、0.3、0 m，段内线性插值。断面净宽 = 外岸 X − 泥岸 X。

取整：米制浮点。场景锚点保存至 6 位小数。。限制：只编辑开场洞前水道。洞身、洞口和湾后横段按原场景尺寸。。条件：独立开场绕后水道接近回程洞。。

例子：z=49.75 m 时，外岸 20.1→20.4 m，泥岸 14.5→14.8 m。两边各移 0.3 m，净宽仍为 5.60 m。窄段 z=53 m 净宽仍为 2.90 m。

输入参数ID：PAR-WORLD-OPENING-BAY-BYPASS-BANK-OUTLINE、PAR-WORLD-OPENING-BAY-BYPASS-MUD-OUTLINE。输出是上述表达式的结果；不是另一个独立维护的配置值。

代码来源：scenes/opening/opening_bay.tscn / tests/opening_bay_test.gd / tests/opening_ambush_test.gd。公式状态：PROPOSED；旧版水线断面和持续前进回放记录。现行弧线见 F-WORLD-OPENING-DETOUR-BENDS。。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。

#### F-WORLD-OPENING-DOWNSTREAM-GATE — 独立开场下游封闭和岔路通行



计算顺序：空气墙碰撞范围 XZ = 位置 XZ ± 尺寸 XZ / 2。岔口墙开放 = 本轮豹已开始实际撤游 或 带队游向下游已开放。河口墙在带队启程时开放。

取整：坐标与尺寸为米，以场景浮点值运行，无取整。。限制：只作用于独立开场。撤游前玩家可在岔口转向。教学仍在豹实际离场且母幼团聚后完成。。条件：开场第八幕绕后到团聚后带队，涵盖连续游向守护的河道。。

例子：X 范围为 −12.2 至 4.2 m，迎水面 Z = 77.75 − 1.1 / 2 = 77.2 m。原绕后入口 Z = 74.75 m，二者相距 2.45 m。

输入参数ID：PAR-WORLD-OPENING-BAY-DOWNSTREAM-GATE-POSITION、PAR-WORLD-OPENING-BAY-DOWNSTREAM-GATE-SIZE、PAR-WORLD-OPENING-BAY-BYPASS-ENTRY-POSITION、PAR-WORLD-OPENING-BAY-BYPASS-BANK-OUTLINE、PAR-WORLD-OPENING-BAY-BYPASS-ROUTE-POINTS、PAR-MOTHER-OPENING-P06-BODY-Z-BOUNDS-M。输出是上述表达式的结果；不是另一个独立维护的配置值。

代码来源：scenes/opening/opening_sequence.tscn / scenes/opening/opening_bay.tscn / scripts/opening/opening_sequence.gd / scripts/opening/opening_ambush.gd / tests/opening_ambush_test.gd / scripts/opening/opening_downstream.gd / logs/agent_workflow/o25_downstream_gate/summary.md。公式状态：PROPOSED；Godot 4.7.2 检查撤游前可拦挡、撤游首帧岔口开放、团聚后启程的两道墙同时解除并实际游过、重来重新封闭。窗口人工试玩 UNVERIFIED。。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。

#### F-P11-PEER-COLLISION — 按模型拟合地形碰撞与动物核心



计算顺序：world_hull = union_for_reporting(body, head, tail); peer_core.size = body.size * Vector3(ratio, 1, ratio); peer_core.center = body.center

取整：Authored boxes rounded to 0.001 m. No runtime rounding.。限制：The world uses all three boxes. At an existing peer contact, sampled depth may not exceed its initial value plus the actor's existing safe margin.。条件：P11 lab and physical-water Main with native actors. Main keeps its production world hull and optionally forwards a same-tick legal core contact to Resolver.。

例子：Jaguar torso .346 m wide × 0.65 = .2249 m wide peer core.

输入参数ID：PAR-WORLD-P11-HULL-CAIMAN、PAR-WORLD-P11-HULL-JAGUAR、PAR-WORLD-P11-HULL-TEGU、PAR-WORLD-P11-PEER-CORE-HORIZONTAL-RATIO、PAR-WORLD-ANIMAL_LAB-PROFILE-COLLISION_MARGIN_M、PAR-MOTHER-MAIN-P06-BODY-Z-BOUNDS-M。输出是上述表达式的结果；不是另一个独立维护的配置值。

代码来源：scripts/animal/bite_collision_fit.gd resources/animal/p11_collision_fit.tres scripts/animal/animal_motor.gd scripts/animal/main_bite_reactions.gd scripts/animal/main_mother_bite.gd scripts/animal/local_avoidance.gd。公式状态：；。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。

#### F-P09-JAGUAR-MOTION — 豹同钟动作、逻辑轨迹与原AI许可

Authoritative AttackProfile timings; native metadata/GLB timing must agree. Actual-speed phase drives distinct foot patterns; Motor alone moves root; original Territory.allowed is mandatory for real-route binding.

计算顺序：duration=sum(phases_seconds); phase=clamp((t-windup)/(duration-windup),0,1); cumulative=smoothstep(knots,phase); step=locked_basis*(sample(t)-sample(previous)); cycle_stride=reference_speed_mps*duration_s; stance_displacement=cycle_stride*support_fraction; gait_hz=abs(actual_velocity dot forward)/(lerp(adjacent_strides, reference_speed_weight)*display_scale); swim_cycles_per_s=clamp(max(planar_mps,abs(yaw_radps)*body_radius_m)/swim_reference_mps,0,1)/swim_duration_s; display_scale=encounter_mother_length_ratio*visible_mother_local_z_extent/jaguar_reference_blender_y_extent; bite_clip_time=remap(resolver_elapsed, [0,windup,duration], [0,close_marker,clip_duration]); turn_phase_step=abs(actual_yaw_radps)*dt/abs(authored_turn_radians_per_cycle); swim_chest_forward=strike_reach_m*strike-charge_shift_m*load; swim_paw_depth=lift_m*4*strike*(1-strike)

取整：PackedFloat32 profile arrays; exact fractional author frame endpoints; phase clamp [0,1]; gait playback uses existing .65-1.45 limits; loop contact wrap intervals split。限制：No new production numeric approval. No static pose advertised as a clip; diving unavailable. Full map traversal/visual/hardware UNVERIFIED.。条件：P09 lab and P07 Jaguar presentation. Opt-in Main also shares the P09 encounter scale, foot-height anchor, float correction, chase path projection, and Encounter bite clock. Experimental standalone pounce arc remains a lab path.。

例子：Pounce .25+.4+.45=1.1 s; knots (0,0,0), (0,.6,-.7), (0,.35,-1.5), (0,0,-2) m; mouth local y .388516426-.7/2=.038516426 m; trot 1.312 m/s / 0.9184 m per cycle = 1.42857 Hz; visible Jaguar length 0.5 * 7.189309 = 3.594655 m; at rest in tested water, mouth 0.082445 m above surface; live swim bite from sampled load to impact: .55936 m chest and .35836 m forepaw progression relative to root

输入参数ID：PAR-PRESENTATION-P09-JAGUAR-ANIMATION-METADATA、PAR-WORLD-P09-POUNCE-PROFILE、PAR-PRESENTATION-P09-JAGUAR-RIG-GEOMETRY、PAR-ENCOUNTERS-P09-BITE-MOUTH_OFFSET_M、PAR-WORLD-P07-WATER-SPEED_MPS、PAR-WORLD-P07-WATER-FLOAT_FRACTION、PAR-PRESENTATION-P09-ENCOUNTER-LENGTH_MATCH、PAR-ENCOUNTERS-JAGUAR-ATTACK_WINDUP、PAR-PRESENTATION-P09-SWIM_HEAD_PITCH_RAD、PAR-PRESENTATION-P09-TURN_STEP_METADATA、PAR-PRESENTATION-P09-BITE_LOAD_METADATA、PAR-TERRITORY-JAGUAR_TERRITORY-OBSERVATION_ANCHORS-E7BF1EC9B0、PAR-TERRITORY-JAGUAR_TERRITORY-SCENT_ANCHORS-D95C605A5D、PAR-WORLD-WAYPOINT_ROUTES-JAGUAR_HEIGHT。输出是上述表达式的结果；不是另一个独立维护的配置值。

代码来源：scripts/animal/action_motion.gd scripts/animal/attack_profile.gd scripts/animal/animal_motor.gd scripts/animal/native_gait_support.gd scripts/animal/jaguar_motion_adapter.gd scripts/animal/pounce_preflight.gd tools/animal_assets/author_jaguar_actions.py scripts/animal/jaguar_encounter_lab.gd scripts/animal/main_jaguar_motor.gd scripts/animal/water_motor.gd scripts/animal/skeletal_animation_driver.gd resources/animal/jaguar_p09_v1.tres tools/animal_assets/jaguar_action_poses.py。公式状态：PROPOSED；IMPLEMENTED_TARGETED_CHECKS。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。

#### F-WORLD-NAV — 路点通行采样与体型限制

路径是否可走由身体半径、地面高度、每段坡差和实体扫掠共同决定。

计算顺序：n=max(1,ceil(distance/.25)); ground_center_y=max(0,ray_ground_y)+jaguar_height; 每段abs(dy)<=max(jaguar_max_step,horizontal*jaguar_max_slope); shape_margin=.015; 端点连接距离<=attachment_distance

取整：步数ceil；路点坐标去重snapped到0.01m。限制：以表达式中的clamp/min/max及使用条件为准。条件：当前源码分支；动态场景结果不据此冒充实测。

例子：0.25m水平段，允许升高max(.4,.25*.8)=.4m；球半径增大会压缩可通走廊，不是给敌人加生命。

输入参数ID：PAR-WORLD-WAYPOINT_ROUTES-JAGUAR_RADIUS、PAR-WORLD-WAYPOINT_ROUTES-JAGUAR_HEIGHT、PAR-WORLD-WAYPOINT_ROUTES-JAGUAR_MAX_STEP、PAR-WORLD-WAYPOINT_ROUTES-JAGUAR_MAX_SLOPE、PAR-WORLD-WAYPOINT_ROUTES-ATTACHMENT_DISTANCE、PAR-WORLD-WAYPOINT_ROUTES-OBSTACLE_MASK。输出是上述表达式的结果；不是另一个独立维护的配置值。

代码来源：scripts/level01/waypoint_routes.gd:_clear/_surface/request_path。公式状态：UNKNOWN；UNVERIFIED（除另列启动采样值外）。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。

#### F-P01-PROXY-DIMENSIONS — 实验代理尺寸与独立逻辑碰撞

独立实验数据合同，不批准生产平衡

计算顺序：radius=body_size.x/2; length=body_size.z; head.z=-(body.z+head.z)/2; tail.z=(body.z+tail_length)/2; limbs.x=+-body.x/2, y=-body.y/2,z=+-body.z/3; collision.size=body_size

取整：浮点不取整；层矩阵为整数按位或。限制：意向向量limit_length到1；无其他运行clamp。条件：P01独立实验场。

例子：鳄逻辑盒1.6×.55×2.8m -> transverse radius .8m, length2.8m; tail中心z=(2.8+1.4)/2=2.1m；可见尾不增大碰撞。

输入参数ID：PAR-WORLD-ANIMAL_LAB-PROFILE-BODY_SIZE_M、PAR-WORLD-ANIMAL_LAB-PROFILE-HEAD_EXTENT_M、PAR-WORLD-ANIMAL_LAB-PROFILE-TAIL_LENGTH_M、PAR-WORLD-ANIMAL_LAB-PROFILE-LIMB_SIZE_M。输出是上述表达式的结果；不是另一个独立维护的配置值。

代码来源：scripts/animal/animal_profile.gd; placeholder_visual.gd; animal_motor.gd; animal_lab.gd。公式状态：PROPOSED；63项定向合同通过；资源完整导出值、视觉/硬件UNVERIFIED。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。

#### F-P01-INTENT-VELOCITY — P05惯性运动与实际位移采样

独立实验数据合同，不批准生产平衡

计算顺序：heading=-basis.z; error=signed_angle(heading,world_direction); large-angle brakes; omega_limit=omega0/(1+speed/(omega0*radius)) above pivot speed; omega=move_toward(omega,clamp(error/dt),angular_accel_or_brake*dt); target=heading*speed*max(0,cos(error)) or signed legacy forward; burst target=heading*burst_speed for duration with recovery and rising-edge guard; v=move_toward(v,target,a_or_b*dt); velocity m/s -> move_and_slide once; actual=(position_after-position_before)/dt; horizontal_distance=length(actual.xz)*dt; native blocked-yaw release target and latch follow F-P05-CONTACT-RELEASE; large-angle drive=0 applies to native mode only; LEGACY OVERRIDE: omega_target=-turn*turn_limit (analog), native large-angle omega=0 gate excluded; angular reversal move_toward(omega,0,turn_brake*dt) before accelerating toward opposite target; forward/back drive and yaw axis independent; lab defaults Legacy

取整：浮点不取整；层矩阵为整数按位或。限制：Positive Resource seeds required; world input length capped1; no automatic step-up. Sparse physics support/primitive shapes do not prove visual feet/continuous mesh contact.。条件：HISTORICAL P05 approximate policy; replaced by direct production inheritance F-P05-PRODUCTION-MOVEMENT。

例子：From 3m/s with b=2.8m/s²: analytic v²/(2b)=1.60714m; observed30/60/120Hz semi-implicit stops1.557334/1.582223/1.594668m. Legacy reverse first brakes existing forward velocity.

输入参数ID：PAR-WORLD-ANIMAL_LAB-PROFILE-REQUESTED_SPEED_MPS、PAR-WORLD-ANIMAL_LAB-PROFILE-ACCELERATION_MPS2、PAR-WORLD-ANIMAL_LAB-PROFILE-BRAKING_MPS2、PAR-WORLD-ANIMAL_LAB-PROFILE-BURST_SPEED_MPS、PAR-WORLD-ANIMAL_LAB-PROFILE-BURST_DURATION_S、PAR-WORLD-ANIMAL_LAB-PROFILE-BURST_RECOVERY_S、PAR-WORLD-ANIMAL_LAB-PROFILE-GRAVITY_MPS2、PAR-WORLD-ANIMAL_LAB-PROFILE-MAX_SLOPE_RAD、PAR-WORLD-ANIMAL_LAB-PROFILE-FLOOR_SNAP_M、PAR-WORLD-ANIMAL_LAB-PROFILE-COLLISION_MARGIN_M、PAR-WORLD-ANIMAL_LAB-PROFILE-ROTATION_SWEEP_STEP_M、PAR-WORLD-ANIMAL_LAB-PROFILE-TURN_SPEED_RADPS、PAR-WORLD-ANIMAL_LAB-PROFILE-TURN_ACCEL_RADPS2、PAR-WORLD-ANIMAL_LAB-PROFILE-TURN_BRAKE_RADPS2、PAR-WORLD-ANIMAL_LAB-PROFILE-MIN_TURN_RADIUS_M、PAR-WORLD-ANIMAL_LAB-PROFILE-PIVOT_SPEED_MPS、PAR-WORLD-ANIMAL_LAB-PROFILE-BRAKING_ANGLE_RAD、PAR-WORLD-ANIMAL_LAB-CONFIG-CAMERA_ORBIT_RAD_PER_PX。输出是上述表达式的结果；不是另一个独立维护的配置值。

代码来源：scripts/animal/animal_motor.gd; intent_adapter.gd; lab_input_gateway.gd; animal_profile.gd; resources/animal/lab_config.tres。公式状态：PROPOSED；SUPERSEDED by explicit user strategy replacement; historical pass evidence does not validate current policy。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。

#### F-P01-COLLISION-MATRIX — 实验层矩阵

独立实验数据合同，不批准生产平衡

计算顺序：world layer=32, mask=64; actor layer=64, mask=(32 | 64); target layer=128, mask=0; only independent lab

取整：浮点不取整；层矩阵为整数按位或。限制：意向向量limit_length到1；无其他运行clamp。条件：P01独立实验场。

例子：actor mask=32|64=96（第6/7层）；靶第8层仅预留查询，当前无攻击查询。Main第1/2/3/5层不改。

输入参数ID：PAR-WORLD-ANIMAL_LAB-CONFIG-WORLD_LAYER、PAR-WORLD-ANIMAL_LAB-CONFIG-ACTOR_LAYER、PAR-WORLD-ANIMAL_LAB-CONFIG-TARGET_LAYER。输出是上述表达式的结果；不是另一个独立维护的配置值。

代码来源：scripts/animal/animal_profile.gd; placeholder_visual.gd; animal_motor.gd; animal_lab.gd。公式状态：PROPOSED；63项定向合同通过；资源完整导出值、视觉/硬件UNVERIFIED。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。

#### F-P05-ROTATION-BODY — P05固定身体凸盒与旋转包络

Torso plus head and tail boxes; logic shape independent of visual scale; ownRID excluded; query only bodies using isolated world/actor masks.

计算顺序：Fixed torso/head/tail convexes unchanged; production Mother queries adapted through actor.test_move at candidate pose, sweep and endpoint; inspect all contacts, ignore only walkable floor normals; actual zero-motion yaw commits sample intermediate poses at ceil(abs(angle)*radius/rotation_sweep_step_m); Motor checks turn before move or after swept corner release, never installs a shifted-only-valid yaw at old pose

取整：ceil substep count; floats otherwise。限制：Conservative near walls and ramps; Y query shrink by safe_margin excludes contact tolerance; no exact animated tail or stair stepping。条件：isolated AnimalLab; no production layer changes。

例子：Caiman R=1.4+1.4+.8=3.6m; 180degrees with .025m sweep spacing needs453 substeps; coarse request still stops at wall before intermediate body overlap

输入参数ID：PAR-WORLD-ANIMAL_LAB-PROFILE-REQUESTED_SPEED_MPS、PAR-WORLD-ANIMAL_LAB-PROFILE-TAIL_LENGTH_M、PAR-WORLD-ANIMAL_LAB-PROFILE-BODY_SIZE_M、PAR-WORLD-ANIMAL_LAB-PROFILE-HEAD_EXTENT_M、PAR-WORLD-ANIMAL_LAB-PROFILE-ACCELERATION_MPS2、PAR-WORLD-ANIMAL_LAB-PROFILE-BRAKING_MPS2、PAR-WORLD-ANIMAL_LAB-PROFILE-BURST_SPEED_MPS、PAR-WORLD-ANIMAL_LAB-PROFILE-BURST_DURATION_S、PAR-WORLD-ANIMAL_LAB-PROFILE-BURST_RECOVERY_S、PAR-WORLD-ANIMAL_LAB-PROFILE-GRAVITY_MPS2、PAR-WORLD-ANIMAL_LAB-PROFILE-MAX_SLOPE_RAD、PAR-WORLD-ANIMAL_LAB-PROFILE-FLOOR_SNAP_M、PAR-WORLD-ANIMAL_LAB-PROFILE-COLLISION_MARGIN_M、PAR-WORLD-ANIMAL_LAB-PROFILE-ROTATION_SWEEP_STEP_M、PAR-WORLD-ANIMAL_LAB-PROFILE-TURN_SPEED_RADPS、PAR-WORLD-ANIMAL_LAB-PROFILE-TURN_ACCEL_RADPS2、PAR-WORLD-ANIMAL_LAB-PROFILE-TURN_BRAKE_RADPS2、PAR-WORLD-ANIMAL_LAB-PROFILE-MIN_TURN_RADIUS_M、PAR-WORLD-ANIMAL_LAB-PROFILE-PIVOT_SPEED_MPS、PAR-WORLD-ANIMAL_LAB-PROFILE-BRAKING_ANGLE_RAD、PAR-WORLD-ANIMAL_LAB-CONFIG-CAMERA_ORBIT_RAD_PER_PX。输出是上述表达式的结果；不是另一个独立维护的配置值。

代码来源：scripts/animal/local_avoidance.gd:_probe/_is_clear_from; scripts/animal/animal_motor.gd。公式状态：PROPOSED；Current geometry adapter27 checks PASS; former inflated-box method retained in history。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。

#### F-P05-CONTACT-RELEASE — P05保留接触意向脱离转向死锁

Uses production Mother contact principle without importing old pose writer. No teleport or collision shape reduction.

计算顺序：if yaw sweep blocked and native request nonzero: releasing=true; else clear when abs(error)<braking_angle or request=0 or legacy; while releasing: target=limit_length(request)*min(requested_speed,contact_release_speed), cancel burst; integrate velocity using existing a/b*dt then move_and_slide; legacy signed forward is not zeroed by full turn input

取整：floating point, no rounding。限制：No path planner, no guarantee of escape from physically sealed spaces; body envelope/step blocking unchanged。条件：HISTORICAL P05 approximate policy; replaced by direct production inheritance F-P05-PRODUCTION-MOVEMENT。

例子：Facing -Z at head contact with wall: request(+X-Z)/sqrt2 yields target(.565685,0,-.565685)m/s; wall rejects inward component and keeps tangent. Request+Z triggers safe retreat while space for turn develops.

输入参数ID：PAR-WORLD-ANIMAL_LAB-PROFILE-CONTACT_RELEASE_SPEED_MPS、PAR-WORLD-ANIMAL_LAB-PROFILE-REQUESTED_SPEED_MPS、PAR-WORLD-ANIMAL_LAB-PROFILE-BRAKING_ANGLE_RAD、PAR-WORLD-ANIMAL_LAB-PROFILE-ACCELERATION_MPS2、PAR-WORLD-ANIMAL_LAB-PROFILE-BRAKING_MPS2、PAR-WORLD-ANIMAL_LAB-PROFILE-ROTATION_SWEEP_STEP_M。输出是上述表达式的结果；不是另一个独立维护的配置值。

代码来源：scripts/animal/animal_motor.gd; animal_profile.gd; tests/animal_motor_test.gd。公式状态：PROPOSED；SUPERSEDED by explicit user strategy replacement; historical pass evidence does not validate current policy。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。

#### F-P05-RAMP-ENTRY — 实验坡道入口与平地接缝

The old Z-axis rotation presented a vertical side to the spawn-side approach. Correct fixture geometry, not increasing floor_max_angle or adding step-up.

计算顺序：ramp.rotation.x=angle; flat_top=flat.center.y+flat.size.y/2; ramp_low_top=ramp.center.y-ramp.size.z/2*sin(angle)+ramp.size.y/2*cos(angle); ramp.center.y proposal=flat_top+size.z/2*sin(angle)-size.y/2*cos(angle)

取整：Resource stores six decimals; low lip error <1 micrometre against formula。限制：Fixed lab fixture; not procedural terrain alignment. Visual feet/support and all species slope traversal UNVERIFIED.。条件：P05 standalone ramp from+Z, not main-game terrain migration。

例子：a=.3rad,L=4m,t=.4m,ground=0: cy=2*sin(.3)-.2*cos(.3)=.3999731155m; old.65m had a raised entry. After axis correction native-Z approach reaches z=-11.15865, actor maxY1.460244m.

输入参数ID：PAR-WORLD-ANIMAL_LAB-CONFIG-FIXTURE_POSITIONS_M、PAR-WORLD-ANIMAL_LAB-CONFIG-FIXTURE_SIZES_M、PAR-WORLD-ANIMAL_LAB-CONFIG-RAMP_ANGLE_RAD。输出是上述表达式的结果；不是另一个独立维护的配置值。

代码来源：scripts/animal/animal_lab.gd:build_fixtures; scripts/animal/lab_config.gd:fixture_positions_m/ramp_angle_rad; tests/animal_motor_test.gd。公式状态：PROPOSED；38/38 targeted checks PASS; front approach fails2checks before fix, succeeds after; manual visual UNVERIFIED。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。

#### F-P05-LOCAL-AVOIDANCE — P05主游戏局部避障策略适配

Mother candidate fan/side retention/turn preference/lateral stroke/corner-release budget applied to a multi-convex CharacterBody. Helper proposes, Motor alone writes pose.

计算顺序：probe=max(look_ahead,abs(drive)*requested_speed*(turn?dt:anticipation)); candidates=retained_heading then goal+side*min(angle*step/(samples/2),pi/2); test current multi-shape body translation; choose preferred turn side before opposite side; omega clamp by current speed; speed_scale=lerp(1,min_ratio,min(abs(yaw_error)/(pi/2),1)); blocked yaw may lateral-stroke along swept-clear bypass; corner_step=min(release_speed*dt,max(0,release_budget-used)); choose backward or preferred side only if swept shift and ALL intermediate yaw poses at offset clear; cap actual velocity by remaining_budget/dt; used+=actual_horizontal_distance

取整：integer candidate count, ceil rotation substeps; float integration。限制：Local geometric policy only, not graph/territory/AI-route migration. No stair climbing/water simulation. New seeds positive expected; no formal approval.。条件：HISTORICAL P05 approximate policy; replaced by direct production inheritance F-P05-PRODUCTION-MOVEMENT。

例子：defaults lookahead1.5m/anticipation.9s/angle.8rad/8samples/minspeed.4/releasebudget.25m; forward three species bypass small wall, reverse mother bypass; closed corridor remains blocked

输入参数ID：PAR-WORLD-ANIMAL_LAB-PROFILE-AVOIDANCE_ENABLED、PAR-WORLD-ANIMAL_LAB-PROFILE-LOOK_AHEAD_M、PAR-WORLD-ANIMAL_LAB-PROFILE-ANTICIPATION_S、PAR-WORLD-ANIMAL_LAB-PROFILE-AVOIDANCE_ANGLE_RAD、PAR-WORLD-ANIMAL_LAB-PROFILE-AVOIDANCE_TURN_LIMIT_RAD、PAR-WORLD-ANIMAL_LAB-PROFILE-AVOIDANCE_MIN_SPEED_RATIO、PAR-WORLD-ANIMAL_LAB-PROFILE-AVOIDANCE_SAMPLES、PAR-WORLD-ANIMAL_LAB-PROFILE-CORNER_RELEASE_DISTANCE_M、PAR-WORLD-ANIMAL_LAB-PROFILE-REQUESTED_SPEED_MPS、PAR-WORLD-ANIMAL_LAB-PROFILE-ROTATION_SWEEP_STEP_M、PAR-WORLD-ANIMAL_LAB-PROFILE-MAX_SLOPE_RAD、PAR-WORLD-ANIMAL_LAB-PROFILE-CONTACT_RELEASE_SPEED_MPS。输出是上述表达式的结果；不是另一个独立维护的配置值。

代码来源：scripts/animal/local_avoidance.gd; animal_motor.gd; baseline scripts/behavior/mother.gd:225-400。公式状态：PROPOSED；SUPERSEDED by explicit user strategy replacement; historical pass evidence does not validate current policy。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。

#### F-P05-MOTION-FEEDBACK — 实际位移驱动代理步态与地面噪声

P05 AnimationPlayer proxy limbs and shared NoiseEvent ground bus only; no production audio/haptics/action clock or AnimationTree.

计算顺序：v_actual=(after-before)/dt; horizontal_speed=length(v_actual.xz); if !grounded or speed<idle_threshold: Idle/stop proxy; else rate=clamp(speed/gait_reference,min_rate,max_rate), reverse if dot(v_actual,heading)<0; manually advance AnimationPlayer by dt with signed rate. grounded movement above threshold emits ENVIRONMENT_DISTURBANCE at interval with intensity=min(1,speed/reference), loudness=radius*intensity; identity=actor_id+generation+monotonic_count; timestamp monotonic

取整：float playback/time, integer monotonic event count。限制：No final-model foot-contact/GPU/real audible sound approval. Water/action clips deferred to their own tasks.。条件：P05 partitioned visual placeholder; no asset/model replacement required。

例子：speed1.5m/s/reference1.5=1x; clamp.65-1.45. Wall resolved speed0 yields Idle and no new event even with held W; ground radius8m at intensity1 and interval.4s are proposals.

输入参数ID：PAR-WORLD-ANIMAL_LAB-PROFILE-GAIT_REFERENCE_SPEED_MPS、PAR-WORLD-ANIMAL_LAB-PROFILE-GAIT_CYCLE_S、PAR-WORLD-ANIMAL_LAB-PROFILE-GAIT_SWING_RAD、PAR-WORLD-ANIMAL_LAB-PROFILE-GAIT_MIN_RATE、PAR-WORLD-ANIMAL_LAB-PROFILE-GAIT_MAX_RATE、PAR-WORLD-ANIMAL_LAB-PROFILE-MOTION_IDLE_SPEED_MPS、PAR-WORLD-ANIMAL_LAB-PROFILE-MOVEMENT_NOISE_RADIUS_M、PAR-WORLD-ANIMAL_LAB-PROFILE-MOVEMENT_NOISE_INTERVAL_S。输出是上述表达式的结果；不是另一个独立维护的配置值。

代码来源：scripts/animal/motion_animation_driver.gd; motion_event_bridge.gd; level01/noise_event.gd; animal_actor.gd; animal_lab.gd。公式状态：PROPOSED；22 integration including actual limb track/event bus and wall/reset controls PASS; visual UNVERIFIED。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。

#### F-P05-PRODUCTION-MOVEMENT — P05直接复用生产Mother与MotherBurst

No copied steer/navigate/bypass/corner/burst algorithm: subclass inherits exact production methods. New backend only adapts whole body contact and Motor commits.

计算顺序：strategy.advance(original legacy side/turn/forward and edge actions,dt) executes inherited Mother/MotherBurst on virtual pose; Motor receives proposed XZ displacement/yaw; prove yaw at old pose or after swept corner displacement, apply once through CharacterBody+gravity/slope/snap; actual_velocity=(after-before)/dt feeds existing proxy and canonical ground noise. Default forward speed follows F-MOVE-TRAVEL:3*1.5=4.5m/s; release follows production immediate horizontal stop; source steering/corner/burst defaults unchanged

取整：Uses original production integration/binary safe-fraction rules; float physics adapter tolerance .002m for parity traces。限制：P05 full source movement semantics replace earlier prototype acceleration/radius/stop-distance assumptions. Same strategy is not proof of identical passage geometry: new body includes head/tail. Manual geometry and hardware pending; production map/return path graph/attack settlement not migrated.。条件：Default Legacy; optional camera wish translated to same production legacy protocol, no second avoidance policy。

例子：27 checks: free forward/reverse/turn/release traces within2mm and yaw1e-4rad, dash/quickturn parity; head-only1m opening rejected for1.6m torso;20m wall bypass;2m corridor refused turn can reverse; confirmed4m junction entered from its interior crosses right branch

输入参数ID：PAR-WORLD-ANIMAL_LAB-PROFILE-MAIN_MOVEMENT_OVERRIDES、PAR-WORLD-ANIMAL_LAB-PROFILE-BODY_SIZE_M、PAR-WORLD-ANIMAL_LAB-PROFILE-HEAD_EXTENT_M、PAR-WORLD-ANIMAL_LAB-PROFILE-TAIL_LENGTH_M、PAR-WORLD-ANIMAL_LAB-PROFILE-MAX_SLOPE_RAD、PAR-WORLD-ANIMAL_LAB-PROFILE-ROTATION_SWEEP_STEP_M。输出是上述表达式的结果；不是另一个独立维护的配置值。

代码来源：scripts/behavior/mother.gd; mother_burst.gd; scripts/animal/local_avoidance.gd; animal_motor.gd。公式状态：PROPOSED；27 main-strategy checks +63 scene contract PASS; visual/hardware UNVERIFIED。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。

#### F-P06-CHARGED-MOTION — P06同钟蓄力突进与水中跃起

阶段/轨迹唯一源p06_attack_profile.tres,动画原地;Actor每tick只选一个Motor路径。

计算顺序：duration=sum(phases_seconds);u=clamp((time-windup)/(duration-windup),0,1);pos=lerp(path[i],path[i+1],smoothstep(knot_i,knot_next,u));Motion emitslockedbasis*(posnext-posprev)splitatallcrossedknots;Motor nativecompound move_and_collide,walkable remainder slide,wallcancel;ground gravity usesexistingprofile;watercancel usesfall;identity/generation/attackid validated beforemotion

取整：PackedFloat32 profilearrays,Godotfloats;strictmarker crossing;phase1endY0;collisionmargin2xthreshold determinesairboundstate;no Inspectorboundclaim。限制：SIM waterplane andfloor-supported experimental launch,notbuoyancy/P07;noHP/interaction/P08Damage;visual/mesh/hardwarepending。条件：Only opted-inP06AnimationSet.attack_profile;emptyoldProfiles keepoldpath。

例子：Windup.3s,1.1stotal;ground1m;water1.3m,peak.25m,descendingknot.14m.Measuredground1.0000005m/water1.3002455m/rootpeak.2500877m;wallcancel/airfallunchanged.

输入参数ID：PAR-WORLD-P06-ATTACK-MOTION、PAR-PRESENTATION-P06-MOTHER-ANIMATION-OVERRIDES、PAR-WORLD-ANIMAL_LAB-PROFILE-GRAVITY_MPS2、PAR-WORLD-ANIMAL_LAB-PROFILE-COLLISION_MARGIN_M。输出是上述表达式的结果；不是另一个独立维护的配置值。

代码来源：attack_profile.gd;action_clock.gd;action_motion.gd;animal_actor.gd;animal_motor.gd;skeletal_animation_driver.gd;adaptive_gait.gd。公式状态：PROPOSED；Current29 lowerheight checksPASS;old27/63/40/25notrerun;visualUNVERIFIED。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。

#### F-P07-WATER — P07 WATER 支撑浸没滞回与受碰撞约束求解

胸腹盆三点，深度未知保持null；显式水平水体。Motor唯一写根，Animation/IK仅消费权重；坡岸先验空再推进。

计算顺序：immersion=mean(clamp((surface-footY)/bodyHeight,0,1)); wet support must be walkable and lie no lower than max(footY,surface-bodyHeight*floatFraction)-floorSnap; support=2 of 3 sample rays OR walkable torso contact with sufficient shallow evidence; enter/exit use distinct thresholds and timers; vy=clamp(vy+(k*(surface+bodyHeight*(.5-floatFraction)-y)-d*vy)*dt,-limit,+limit); lateral*=exp(-drag*dt); final pose sampled before animation and edge dispatch; waterWeight blends toward 1 in swim or remaining/start distance during wet Bank; IK=1-waterWeight; supported non-swim/non-bank Ground or Wade is classified immediately using the post-move wet sample; existing float entry/exit delays are preserved.

取整：Float SI; strict enter > .55 / exit < .35; majority >=2 of 3 support; dt in seconds; no rounding。限制：Explicit horizontal static water only. Caiman uses P06 skeleton. Jaguar and tegu remain articulated proxies. Visual/hardware UNVERIFIED.。条件：P07 standalone lab。

例子：h=.55m surface=.35m floatFraction=.65 -> equilibrium y=.2675m; supported .4m depth is Wade rather than unsupported swim

输入参数ID：PAR-WORLD-P07-WATER-ENTER_FRACTION、PAR-WORLD-P07-WATER-EXIT_FRACTION、PAR-WORLD-P07-WATER-ENTER_S、PAR-WORLD-P07-WATER-EXIT_S、PAR-WORLD-P07-WATER-SPRING_PER_S2、PAR-WORLD-P07-WATER-VERTICAL_DAMPING_PER_S、PAR-WORLD-P07-WATER-VERTICAL_LIMIT_MPS、PAR-WORLD-P07-WATER-LATERAL_DAMPING_PER_S、PAR-WORLD-P07-WATER-ACCELERATION_MPS2、PAR-WORLD-P07-WATER-SPEED_MPS、PAR-WORLD-P07-WATER-TURN_SPEED_RADPS、PAR-WORLD-P07-WATER-TURN_ACCEL_RADPS2、PAR-WORLD-P07-WATER-FLOAT_FRACTION、PAR-WORLD-P07-WATER-BLEND_S、PAR-WORLD-P07-WATER-BOTTOM_RANGE_M、PAR-WORLD-ANIMAL_LAB-PROFILE-BODY_SIZE_M、PAR-WORLD-ANIMAL_LAB-PROFILE-FLOOR_SNAP_M。输出是上述表达式的结果；不是另一个独立维护的配置值。

代码来源：scripts/animal/water_probe.gd;scripts/animal/water_motor.gd;scripts/animal/bank_transition.gd;scripts/animal/water_volume.gd;scripts/animal/water_animation_driver.gd;scripts/animal/water_lab.gd;tests/animal_water_test.gd;scripts/animal/water_settings.gd;scripts/animal/water_lab_config.gd;scripts/animal/animal_actor.gd;scripts/animal/skeletal_animation_driver.gd;scripts/animal/animation_context.gd;scripts/animal/adaptive_gait.gd。公式状态：PROPOSED；P07.5 Godot headless 77/77. Reverse shore: composite landing completes; Ground->Wade lag 13->0 ticks. Visual UNVERIFIED.。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。

#### F-P14-MOTHER-WATERLINE — Main 母体浮姿目标高度

主关卡复用 P07 计算目标高度。实际根高度由原碰撞盒的竖向扫掠决定，展示缩放只影响姿态。

计算顺序：goal_y = surface_y + body_h * (0.5 - float_fraction); dy = clamp(goal_y - current_y, -vertical_limit_mps * dt, +vertical_limit_mps * dt); sweep existing body by dy

取整：浮点米制；步长为秒；不取整。。限制：碰撞可提前停止竖移；主关卡这部分只调整水面高度。。条件：Main P06 位于原合规水域，且当前由普通 Motor 移动。。

例子：实际开场可见水面 -0.135 m，逻辑盒高 0.55 m，浸没占比 0.65，中心高度 -0.2175 m。水域资格仍使用 0.0 m 原判定阈值。

输入参数ID：PAR-WORLD-P07-WATER-FLOAT_FRACTION、PAR-WORLD-P07-WATER-VERTICAL_LIMIT_MPS、PAR-ENCOUNTERS-SPLASH_ESCAPE-WATER_HEIGHT、PAR-PRESENTATION-MAIN-SIZE-2D12A37312。输出是上述表达式的结果；不是另一个独立维护的配置值。

代码来源：scenes/level01/terrain.tscn scripts/animal/main_mother_bite.gd scripts/animal/main_mother_motor.gd scripts/level01/splash_escape.gd resources/animal/p07_water_settings.tres。公式状态：PROPOSED；Main 开场定向实测通过，实景、完整岸线和硬件 UNVERIFIED。。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。

#### F-P14-MAIN-P07-BUOYANCY — 主关卡母体 P07 竖向浮力

生产物理母体从可见平面和实际躯干取三个浸没样本，湿润时进入浮游。Main Motor 在水平路径后求竖向浮力与碰撞。

计算顺序：goal=surface+height*(0.5-float_fraction); vy_next=clamp(vy+(spring*(goal-y)-vertical_damping*vy)*dt,-limit,limit); collision-sweep(vy_next*dt); validate executed XZ and a swept landing. For sideways or upward motion, derive landing Y by a downward torso sweep toward goal. Require landing_y<=surface+height/2-safe_margin and a clear stationary torso. Reject invalid action segments before recording contact geometry. When blocked in swim, limit the physics separation vector to corner_release_speed*dt; require the corrected pose to be wet and clear, and the residual separation to decrease at the accepted step.

取整：米、秒及浮点；与 P07 实验场共享公式。。限制：生产物理母体仅选 SurfaceSwim 和 Airborne。独立 P07 与其他动物可继续使用通用陆地状态。。条件：守护副本、合场从团聚后打开下游出口起，以及 Main 开启 use_mother_p07_water 或 use_mother_p13_pose。开场重置时卸下合场的临时浮游探针。。

例子：可见水面 -0.135 m，躯干高 0.55 m，浮游占比 0.65，目标高 -0.2175 m。浅棚接触能提前挡住下沉，仍采样 SurfaceSwim。

输入参数ID：PAR-WORLD-P07-WATER-FLOAT_FRACTION、PAR-WORLD-P07-WATER-SPRING_PER_S2、PAR-WORLD-P07-WATER-VERTICAL_DAMPING_PER_S、PAR-WORLD-P07-WATER-VERTICAL_LIMIT_MPS、PAR-MOTHER-MAIN-P06-BODY-Z-BOUNDS-M、PAR-WORLD-P07-WATER-BOTTOM_RANGE_M、PAR-MOTHER-MOTHER-COLLISION_MARGIN、PAR-MOTHER-MOTHER-CORNER_RELEASE_SPEED、PAR-WORLD-ANIMAL_LAB-PROFILE-MAX_SLOPE_RAD。输出是上述表达式的结果；不是另一个独立维护的配置值。

代码来源：scripts/animal/main_mother_motor.gd scripts/animal/animal_motor.gd scripts/animal/local_avoidance.gd scripts/animal/water_probe.gd scripts/animal/water_volume.gd scripts/animal/water_settings.gd scripts/animal/main_mother_bite.gd scripts/opening/opening_downstream.gd tests/main_mother_p07_water_test.gd tests/guard_tegu_test.gd tests/opening_controls_test.gd。公式状态：PROPOSED；守护原地形回放 9/9。西侧已知悬空点落回可游位置，随后可倒游。定向岸边扑咬 56 次都回水。O31 复测合场河口浅坡。O33 守护激活前斜贴岸回放 12/12，开场控制 63/63。完整岸线、实窗和硬件 UNVERIFIED。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。

#### F-P07-BANK — P07 BANK 支撑浸没滞回与受碰撞约束求解

胸腹盆三点，深度未知保持null；显式水平水体。Motor唯一写根，Animation/IK仅消费权重；坡岸先验空再推进。

计算顺序：Validate bank via headroom, compound downcast, dry footing and swept path. direction=sign(forward); lead=headLength for forward, tailLength for reverse; reach=bodyLength/2-bodyCenterZ*direction+lead+bankReach. Heading=bodyForward*direction. Approach speed cap=max(bankSpeed,max(forward*direction,0)*swimSpeed); landing retains directional motion. Main independently sweeps its snout and requires stable dry support before Ground.

取整：Float SI; strict enter > .55 / exit < .35; majority >=2 of 3 support; dt in seconds; no rounding。限制：Explicit horizontal static water only. Caiman uses P06 skeleton. Jaguar and tegu remain articulated proxies. Visual/hardware UNVERIFIED.。条件：P07 standalone lab; Main with use_mother_p07_water or use_mother_p13_pose; G01 guard copy with the same physical-water Motor。

例子：Full forward uses 2.6 m/s for approach and horizontal settling request. Actual default held-W route measured min 2.5158 m/s over the bank and landing, versus near zero previously.

输入参数ID：PAR-WORLD-P07-WATER-BANK_REACH_M、PAR-WORLD-P07-WATER-BANK_RISE_M、PAR-WORLD-P07-WATER-BANK_SPEED_MPS、PAR-WORLD-P07-WATER-BANK_TIMEOUT_S、PAR-WORLD-P07-WATER-BANK_STABLE_S、PAR-WORLD-P07-WATER-BANK_RETRY_S、PAR-WORLD-P07-WATER-BANK_ARRIVAL_M、PAR-WORLD-P07-LAYOUT-SURFACE_POSITION_M、PAR-WORLD-P07-LAYOUT-SURFACE_SIZE_M、PAR-WORLD-P07-LAYOUT-SPAWN_POINTS_M、PAR-WORLD-P07-LAYOUT-FIXTURE_SIZES_M、PAR-WORLD-P07-LAYOUT-FIXTURE_POSITIONS_M、PAR-WORLD-P07-LAYOUT-RAMP_ANGLE_RAD、PAR-WORLD-ANIMAL_LAB-PROFILE-BODY_SIZE_M、PAR-WORLD-ANIMAL_LAB-PROFILE-FLOOR_SNAP_M、PAR-WORLD-P07-LAYOUT-CAIMAN_BODY_SIZE_M、PAR-WORLD-P07-LAYOUT-CAIMAN_HEAD_EXTENT_M、PAR-WORLD-P07-LAYOUT-CAIMAN_TAIL_LENGTH_M、PAR-WORLD-P07-WATER-SPEED_MPS、PAR-MOTHER-MAIN-P06-BODY-Z-BOUNDS-M。输出是上述表达式的结果；不是另一个独立维护的配置值。

代码来源：scripts/animal/water_probe.gd;scripts/animal/water_motor.gd;scripts/animal/bank_transition.gd;scripts/animal/water_volume.gd;scripts/animal/water_animation_driver.gd;scripts/animal/water_lab.gd;tests/animal_water_test.gd;scripts/animal/water_settings.gd;scripts/animal/water_lab_config.gd;scripts/animal/animal_actor.gd;scripts/animal/skeletal_animation_driver.gd;scripts/animal/animation_context.gd;scripts/animal/adaptive_gait.gd。公式状态：PROPOSED；P07.5 historical 77/77. P14.2c Main bank fixture 21/22: reverse dry landing passed, forward bank_head_blocked. Main planar 54/54. G01 verified SurfaceSwim and dry terrain queries. Authored shoreline traversal and visual UNVERIFIED.。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。

#### F-OPENING-BAY-TUNNEL-CLEARANCE — 绕后末端隧道净宽和顶高

外廓减去纵向贯穿的洞孔，在水面以上保留实体顶盖。

计算顺序：roof_y = shell_y + bore_offset_y + bore_size.y / 2; center_width = bore_size.x; covered_length = shell_size.z

取整：浮点米制，测量输出到两位小数。。限制：净宽指洞中央，入口处须另查岸线和通行。。条件：2026-11-22 首次末端隧道增补的历史实例。。

例子：洞顶高出水面 0.45 − 0.625 + 2.65 / 2 = 1.15 m，中央宽 3.40 m，覆盖长 5 m。

输入参数ID：PAR-WORLD-OPENING-BAY-BYPASS-TUNNEL-POSITION、PAR-WORLD-OPENING-BAY-BYPASS-TUNNEL-SHELL、PAR-WORLD-OPENING-BAY-BYPASS-TUNNEL-BORE-SIZE、PAR-WORLD-OPENING-BAY-BYPASS-TUNNEL-BORE-OFFSET。输出是上述表达式的结果；不是另一个独立维护的配置值。

代码来源：scenes/opening/opening_bay.tscn tests/opening_bay_test.gd tests/opening_controls_test.gd。公式状态：DEPRECATED；历史独立末端隧道，当前场景已拆除。留档计算案例。。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。

#### F-O02-CAVE-MOUTH — 回程洞径向净宽与顶高

原直段与东侧入洞弧共享水线净宽，洞顶和原直段同高。

计算顺序：roof_world_y = mud_y + cut_local_z; bend_width = 7.6 - 4.4

取整：浮点米制。。限制：径向宽度适用于圆弧和相切直段，固定世界 X 的洞口断面随转向变化。。条件：O01/O02 回程洞。。

例子：入洞弧径向净宽为 3.20 m，顶高 2.5−1.35=1.15 m。

输入参数ID：PAR-WORLD-OPENING-BAY-CAVE-SIZE、PAR-WORLD-OPENING-BAY-CAVE-POSITION。输出是上述表达式的结果；不是另一个独立维护的配置值。

代码来源：scenes/opening/opening_bay.tscn tests/opening_bay_test.gd。公式状态：PROPOSED；Godot 碰撞断面与完整键盘穿洞通过。人工观感 UNVERIFIED。。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。

#### F-O02-CAVE-GUIDE — 绕后与回程洞前瞻转向和随弯降速

沿实际水道的曲线取前方目标。第八幕两种教学操作都登记路线，玩家在手动转向后可继续沿路线。

计算顺序：target=sample(s+lookahead); turn=clamp(-yaw_error*gain,-1,1); slow=clamp(max(abs(yaw_error),bend)*gain,0,1); forward=min(user_forward,lerp(1,limit,slow))*max(0,cos(yaw_error)); capture_bypass = capture_distance + lookahead; backed_up ⇔ horizontal_distance_from_contact >= lookahead; recover_after ⇔ blocked_time ≥ lookahead / max(nominal_swim_speed, lookahead / 1 s)

取整：浮点弧度与米制。。限制：松开前进即停，手动转向优先。探测、后撤及再进弯均使用原母鳄碰撞和水域限制。。条件：局部洞口为 O02。第八幕结束左右教学后沿整段绕后及回程洞，护送封洞规则继续生效。。

例子：误差 0.3 rad 且未来弯角较小时，cap=0.475。满输入乘 cos(0.3) 得前进意向约 0.454。键盘由约 (-4.77, 72.92) m 从路口开始，经东侧绕行后从约 (-5.29, 45.73) m 回到主水道。 第八幕有效捕获横距为 1.2 + 0.85 = 2.05 m，脱困后撤目标距离为 0.85 m。

输入参数ID：PAR-WORLD-OPENING-BAY-CAVE-GUIDE-CAPTURE-DISTANCE-M、PAR-WORLD-OPENING-BAY-CAVE-GUIDE-LOOKAHEAD-M、PAR-WORLD-OPENING-BAY-CAVE-GUIDE-STEERING-GAIN、PAR-WORLD-OPENING-BAY-CAVE-GUIDE-FORWARD-LIMIT、PAR-WORLD-OPENING-BAY-BYPASS-ROUTE-POINTS、PAR-WORLD-OPENING-BAY-CAVE-ROUTE-POINTS、PAR-MOTHER-MOTHER-COLLISION_MARGIN、PAR-MOTHER-MOTHER-TURN_INTENT_THRESHOLD、PAR-MOTHER-MOTHER-MOVE_SPEED、PAR-MOTHER-MOTHER-FORWARD_SPEED_MULTIPLIER。输出是上述表达式的结果；不是另一个独立维护的配置值。

代码来源：scripts/opening/return_cave_guide.gd scripts/opening/opening_sequence.gd scenes/opening/opening_bay.tscn tests/opening_controls_test.gd tests/opening_ambush_test.gd scripts/opening/opening_controls.gd logs/agent_workflow/o24_bypass_clearance/summary.md。公式状态：PROPOSED；O24 实际键盘常规绕后 7/7，强偏航与贴岸从 3/7 提升至 7/7。开场控制 46/46，实窗与实体输入 UNVERIFIED。。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。

#### F-WORLD-OPENING-RIVER-JOIN — 开场与守护河口连续岸坡和床面

合场实例裁掉重叠的原湾尾段和守护外缘地形。以贴水断面的同一张三角网格生成岸坡、河床和碰撞。

计算顺序：seam_z = opening_water_z + opening_water_length / 2；row_z = seam_z + distance；west/east_x = mouth_x + row_offset；crest_y = surface_y + crest_offset；join_water = (guard_outline OR opening_inlet) AND guard_water_column；floor_y = lerp(lerp(upstream_bed_y + 0.02, surface_y − mid_depth, smoothstep(first_row, 0, distance)), surface_y − end_depth, smoothstep(2.3, last_row, distance))。

取整：坐标、断面和床深采用浮点米。断面之间为共边三角面。。限制：合场局部河口；母体与幼体仍沿原水道进入守护。。条件：开场已加载相邻的嵌入守护地图，独立守护未调用构建。。

例子：开场水域止于 Z≈106.70 m。断面从 Z≈88.70 m 持续到 Z≈123.70 m。水线从 5.59 m 加宽至 7.79 m，守护侧的河口水域矩形宽 8.35 m。下游 9.8 与 13 m 断面的岸肩分别在水下 0.65 与 0.92 m。

输入参数ID：PAR-WORLD-OPENING-RIVER-BANK-SECTIONS、PAR-WORLD-OPENING-RIVER-BED-DEPTH-M、PAR-WORLD-OPENING-RIVER-INLET-BOUNDS、PAR-WORLD-OPENING-BAY-WATER-SIZE、PAR-WORLD-OPENING-BAY-DEEP-BED-Y、PAR-WORLD-OPENING-BAY-WATER-BOTTOM-MASK、PAR-WORLD-OPENING-BAY-DOWNSTREAM-ROUTE-POINTS。输出是上述表达式的结果；不是另一个独立维护的配置值。

代码来源：scenes/opening/opening_sequence.tscn scripts/opening/opening_river_visuals.gd scripts/opening/opening_downstream.gd logs/agent_workflow/o27_natural_river_join/summary.md logs/agent_workflow/o29_guard_passages/summary.md tests/opening_controls_test.gd logs/agent_workflow/o32_join_traversal/summary.md。公式状态：PROPOSED；O32 通过连接水道 12/12、床面 387 点、原入场 4/4 与开场控制 56/56。完整实窗和设备 UNVERIFIED。。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。

### 改数值之前

先从Parameter ID查询注册表的calculation_dependencies、formula_ids、scene_overrides、use_sites和runtime_assignments。后两项含词法候选，必须核对对象身份；确认覆盖链见注册表notes和[覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)。当前所属系统改变不重建Parameter ID；重命名要保留迁移别名。

未确认：绝大多数正式设计值、未采样状态的动态最终值、真实摄像头/USB/音频体感。纯配置直接赋值的公式为N/A；未知上下限或历史为UNKNOWN，不能猜测。
<!-- PARAMETER_REGISTRY_GENERATED_END -->
