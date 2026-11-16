# 敌人、感知与战斗技术实现

- Document ID: PK-M08-11-IMPLEMENTATION
- 标题：敌人、感知与战斗技术实现
- 文档版本：1.0
- 设计状态：UNKNOWN
- 实现状态：IMPLEMENTED
- 权威状态：当前用户明确原则/源码事实/历史提案分列；不以实现代批准
- 证据来源：scripts/behavior/enemy.gd:254/352；tegu_approach.gd:65；jaguar.gd:126；level01 perception/noise/combat
- 最后验证的 Git commit：296df9b2b67526bdf9a038cf0c8d9099790445b5
- 最后验证日期：2026-11-15（Asia/Hong_Kong）
- 相关模块：M08-11
- 状态对象：本系统当前原型的功能代码范围；三类文档一致，不以未验收代替代码缺口
- 验证状态：静态核对与隔离启动；整局敌人/潜行/专项回归UNVERIFIED

PerceptionComponent只产生证据：距离/FOV/身体多采样射线、怀疑、确认、听觉和有限记忆。NoiseEmitter根据母体实际速度与Combat接受后的攻击结果发NoiseEvent，不能从按键直接当实际移动，也不能让敌人读取隐藏母体位置。

Enemy是泰加蜥行为所有者，依赖Perception、Waypoints、区域、TeguApproach。后者是RefCounted入口评分/失败记忆：B/G同属west瓶颈、C是east，不拥有敌人全状态。有效压力/尝试上限可放弃，退出证明需abandoned+到达退出点+危险区外持续3s。准备扑咬约2s，ATTACK_NEST只发一次语义事件，无生命扣减。

一次有效母体命中泰加蜥，短HIT_REACT后死亡并移除；GameLoop缓存结果，queue_free后不再解引用。R使用运行时PackedScene模板重建，旧回调不能推进新实例。

旧Jaguar为GameLoop动态普通节点，Perception+JaguarMotion支持REST/NOTICE/INVESTIGATE/CHASE/LOSE_TARGET/SEARCH/RETURN_TO_BANK。遭遇请求先armed，D/F接近或线索才实际启动；禁巢半径18、活动半径80，接触攻击默认前摇0.7s、冷却2.5s、逃脱窗1.8s。receive_attack不致死。

CombatResolver控制READY/WINDUP/ACTIVE/RECOVERY，在生效帧计算当前距离/正面弧/遮挡，以attack_id与attacker_id去重，再调用目标receive_attack。attack_resolved被GameLoop用于反馈和NoiseEmitter。警报/死亡/退出均走语义信号，不把进入FLEE当完成。

真实signal和schema见../../INTERFACES.md；没有ThreatManager、幼体生命或新两次伏击类。


## J04增量（2026-11-16）
JaguarPerception继承共享PerceptionComponent，复用身体采样/真实射线/碰撞树排除；只覆盖Jaguar的18距离、120°、mask5与连续0.7s确认。不挂Main，不改弱敌。observe(observer,target,delta,{now})驱动独立JaguarEventMemory衰减；memory.last_seen_position/seen_confidence与last_heard_position/heard_confidence各自保存，last_known_confidence=max两者。确认/丢失信号不实现追击/搜索决策。继承的suspicion/state仅兼容旧调试，J04对外确认以target_confirmed为准。
NoiseEvent.create/normalize为共用Dictionary规范，附带旧world_position/radius/intensity/kind/emitter_id别名；NoiseEmitter.sample仅增加规范字段与唯一event_id，原速度/强度/节流保持。loudness单位为传播半径（世界单位），confidence为0..1，非声压；normal_swim保留旧kind并归入SLOW_MOVEMENT_WATER，fast明确独立。ATTACK_MISS/SPLASH_ESCAPE/ENVIRONMENT_DISTURBANCE用显式语义事件模拟，未自动接入母体能力。
receive_noise(event,observer,now,context,own_id)只读事件位置，实际射线遮挡乘sound_occlusion，区域noise_multiplier乘半径；拒绝自身/重复/过期/未来事件。timestamp和now必须来自同一单调秒时钟；已有Emitter的timestamp为其sample累计delta，集成者须统一时间源（隔离fixture显式重标，不声称Main接通）。Jaguar新接口用receive_noise，不用继承的旧hear_noise(listener_position)，因为后者无observer/时钟/遮挡上下文。
apply_visual_interference(observer,origin,forward,duration)只在范围/方向/真实无遮挡时设置视觉干扰计时，下次observe起停更视觉并清连续计时；不发声、不伤害、不控制动画。独立水声仍可receive_noise；完整Splash留J08。memory的_received按事件寿命清理；声音年龄先扣衰减，之后每observe继续衰减。
调试场景复制现有地形Logs/D_WestFallenTrunk与Roots/B_RootFan1，仅把副本移入实验台，原几何形状/旋转/层保留；青蓝目标、橙红观察者，射线/黄色声音传播圈、事件快照与置信度文本。不是完整关卡遍历证据。

## J05 增量（2026-11-16）
JaguarInvestigate.setup(routine,perception,clock)仅绑定一次，接noise_event_received及mother_confirmed；advance独占推进Routine或调查。accept_clue为已听觉验证的内部入口，正常由Perception.receive_noise先检查距离/遮挡/年龄/去重再发信号；有效confidence取同次last_sound。只存事件深副本，导航ground投影不改target，完全不持有母体节点。新线索兴趣不低于当前、超过门槛且可达才替换并重置调查时钟。
复用Routine.request_stalk/_travel进行低速、收速、扫掠；内部STALK仅显式线索移动，对外INVESTIGATE。到达停OBSERVE，每点定时，Motion.search_points提供最多3个邻点，Map重新验证每段许可，不足时只走真实可达点。超时/受阻/检查完成重新Utility选点；暂停期间区域记忆继续老化。真实视觉确认清路径/速度，DETECT并emit detect_requested(position)供J06接管；无SEARCH/攻击，不接受声音覆盖DETECT。
新增4个导出候选参数与F-J05-INVESTIGATE，9个旧ID仅消费关系；值/公式见生成DESIGN与注册表，不建立第二套配置。独立scenes/tests/jaguar_investigate_test.tscn组合J03真实地形夹具，P水声、O旧声、方向键移动声源、V面前视觉候选、R重开。Main不变。32项定向通过，人工1–5 WAITING_TEST；退出RID/ObjectDB警告保留。完整限制与5步操作见Jaguar 13当前交接。

## J06增量（2026-11-16）
JaguarEncounter.setup(routine,perception,investigation,resolver,mother_receiver)接J05 detect_requested。顺序必须observe→Encounter.advance，后者独占推进调查/战斗/接收器。确认前DETECT_CONFIRM停留，确认后按距离STALK_MOTHER/CHASE，只消费Perception真实可见快照；Map每次重规划验证许可与巢穴排除，Motion每步扫掠。速度/加速度/转速复用Routine导出值。失视立即清路径，lost_sight_requested(position)每次失视发一次冻结快照；J07前原地等待，声音不接管已确认遭遇。
专属JaguarAttack复用CombatResolver，场景覆盖值及新参数详见注册表/生成DESIGN；Main和共享默认均不改。前摇原地固定方向，以抬头+状态倒计时占位显示；结算重新检查距离、扇形、无遮挡。失视或目标路径失效取消待命中但保留恢复，不进行穿墙位移。MotherReceiver仅绑定母体，以attacker_id/attack_id单调去重，保护期拒绝的ID也消费；accepted_hit(data)是伤害/反馈最小语义接口，accepted_hits仅诊断，无母体HP/失败系统。不从碰撞逐帧伤害。
32项定向检查通过；初始实验点越出许可岸线导致连带失败，改用已有jaguar_shore实际地表；闪避进入不可达位置为取消并恢复，测试按此校验。人工六项WAITING_TEST。Main未挂接、J07搜索/J09伏击/死亡/J11反馈集成不实现；视觉/完整遍历/硬件UNVERIFIED。

## J07增量（2026-11-16；上段为J06历史）
Encounter在setup内创建Search，失视立即停追，连续阈值到达且攻击恢复完成后发一次lost_sight_requested并传冻结真实视觉位置/时间。Search不持有母体节点：先MOVE_TO_LAST_KNOWN，再最多3个SEARCH_POINT，中间OBSERVE停顿并转向；优先附近现有SEARCH/OBSERVE锚点，再用Motion有限可达邻点，Map逐段复查许可/巢穴，Motion每步扫掠，无法到达就等待或跳过。Routine._travel(delta,speed_override=-1)保持默认行为，Search传现有travel_speed；各段仍收速、限转速，无瞬移。总时限包含接近，点耗尽不循环；动态阻塞或远距离可使实际检查不足2点。
重新连续视觉确认清Search并恢复追击；新有效声音经既有Investigation评分/路径/年龄门槛转调查，search_end_reason=NEW_TARGET，不改视觉快照。TIMEOUT降低视觉警觉，通过Investigation._resume重新Utility选择，不恢复旧路线。end_search仅记录KILLED/ENCOUNTER_BYPASSED、清移动；未来生命周期调用者负责停止后续advance，无J09/J10实现。更新顺序仍observe→Encounter.advance，禁止重复推进。
3新候选ID及F-J07-SEARCH，28旧ID仅消费关联，数值/算例见生成DESIGN。独立Search实验台继承J06夹具，V可见性、方向键替身、B根系、P已听线索、R重开；Main不变。27项0失败，J06回归32项、Routine52项0失败；人工五项WAITING_TEST。准确命令、环境警告、参数数组嵌套修复及限制见logs/agent_workflow/j07-summary.json与Jaguar 13当前交接。

## 已完成模块接入Main（2026-11-16；上段为独立交付历史）
用户单独授权接入已完成能力，不推进J08–J11。GameLoop通过scenes/level01/jaguar_actor.tscn创建生产Actor，旧AI不再运行，main.tscn未改。Actor只组合已有模块，供真实母体姿态、同钟声音快照及重置；Encounter仍独占推进。MotherReceiver为top_level节点，每帧绑定真实母体transform，accepted_hit通过mother_struck进入原GameLoop/FeedbackManager；无HP和Jaguar receive_attack，不伪装J09击杀。GameLoop安全检查改用is_chasing（含STALK/攻击/失视/搜索）；不改返回开关或阈值。搜索失败只恢复Routine，移除旧自动返岸完成信号接线，SEARCH_ENCOUNTER不代表遭遇完成。
NoiseEmitter.current_time()供已有单调时钟，Actor先observe→Encounter.advance再处理本帧排队声音，事件仍为发送时深副本；环境传播在Emitter处理一次，Perception不二次乘系数。Encounter.reset/Investigation.reset(clock)提供R清理，Actor回F并重新初始化领地目标/记忆，清感知、搜索、队列、保护与诊断；信号只setup一次，攻击ID保持单调。生产场景复用J06五个攻击覆盖，其余默认值不改；93绑定、46属性采样及当前源码哈希见evidence/jaguar_main_runtime.json，数值视图由注册表生成。
tests/jaguar_main_test.gd真实Main集成33项0失败；Search27、母体Combat25、旧Actor显式隔离44项均0失败，最终import/Main120帧退出0。旧版测试不是当前AI的行为证明；未跑全套。F5人工验收/完整遍历/视觉/硬件UNVERIFIED，日志权限/证书/资源与material警告保留；J07仍WAITING_TEST。接口/五步验收和准确日志入口见Jaguar 13当前交接。

## Jaguar状态切换阻塞修复（2026-11-16）
实测689段水道的许可线性扫描在一次F→G查询中占约226ms/245ms；多个候选同步查询令主场景领地动作完成→行进帧达约915ms。Map按既有连接宽度/角色半径导出空间索引分辨率，仍做原精确距离/区域/禁行/巢穴判断；只在单次查询或一次同步批次中快照语义Area变换及许可结果。Director.evaluate包裹begin_path_batch/end_path_batch；Map向Routes转交begin_jaguar_batch/end_jaguar_batch，共享本次图点高度与图内边检查，虚拟起终点按实际坐标区分，批次返回清空；不跨帧缓存、不跳过移动扫掠。Jaguar用欧氏下界A*减少无关展开，母体仍原Dijkstra顺序；权重、成本公式、范围与时限不变。
同一真实Main headless逻辑采样的最大切换约43ms（此前915ms，非GPU帧率承诺）。新增导航32项覆盖2667个位置与原线性许可一致、批次/独立实际路径一致、禁行即时生效、语义区变换及A*/Dijkstra最短图成本；Main33/Search27/Utility119/Routine52/Combat25全部0失败。人工实际画面/完整遍历仍UNVERIFIED；准确命令、阶段计时、源哈希与限制见logs/agent_workflow/jaguar-hitch-summary.json和parameters/evidence/jaguar_navigation_runtime.json。旧证据按原字节保留，本轮另记，不调数值或批准设计。
