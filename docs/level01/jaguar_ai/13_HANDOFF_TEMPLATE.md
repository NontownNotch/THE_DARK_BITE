# 13 — Jaguar AI Handoff

2026-11-16 当前补充：已修主场景状态切换导航阻塞。Map空间索引、一次同步evaluate的Map/Routes批次与Jaguar A*保留原许可/最短图成本/实际移动扫掠，批次结束即清空，母体仍Dijkstra；速度、时限与阈值不调。定向headless最大切换采样约915→43ms（随机活动序列不同，不是渲染帧率/60fps保证）；新增导航32项/2667点等价及Main33/Search27/Utility119/Routine52/Combat25均0失败。人工实际流畅度WAITING_TEST，J07状态不改。批次接口/调用约束见docs/ARCHITECTURE.md与territory/encounters IMPLEMENTATION；准确命令/文件/限制：logs/agent_workflow/jaguar-hitch-summary.json。

## 2026-11-16 · 已完成Jaguar接入关卡（当前，WAITING_TEST）
- 授权：用户单独要求将目前完成部分加入关卡；按FULL做独立接入任务，不实施J08–J11，不代替J07人工PASS。只改GameLoop动态实例入口，无需改main.tscn；地形/相机/母体移动/弱敌逻辑/硬件保持原状，保留全部既有未提交成果。
- 入口：F5真实Main现在实例化scenes/level01/jaguar_actor.tscn，组合J01地图、J02 Utility、J03 Routine、J04感知、J05调查、J06战斗/母体接收器、J07搜索。旧behavior/jaguar.gd不再生产实例化；tests/jaguar_test.gd显式注入旧Actor保留历史回归，当前集成入口为tests/jaguar_main_test.gd。
- 行为：正常关卡阶段自主休息/观察/移动，真实连续视觉确认才追击，失视冻结快照搜索、声音调查、失败后重新选领地活动。INTRO/LEARN沿用现有GameLoop暂停Jaguar规则。LevelDirector.search_encounter_requested只设置遭遇请求，不灌入目标坐标。旧版搜索后返岸自动完成信号接线已移除；J10完成前SEARCH_ENCOUNTER可持续存在，不把搜索超时冒充死亡/绕过成功。
- 真实母体：MotherReceiver.top_level=true，每次更新复制母体global_transform；Encounter只用感知快照，目标永远不是幼体。accepted_hit→Actor.mother_struck→原GameLoop回调→FeedbackManager，实际HP系统仍未实现。Jaguar无receive_attack，因此本轮不虚构J09受击/击杀；母体对弱敌的原战斗不变。母体朝Jaguar攻击仍产生原落空水声，可触发听觉调查。
- 时钟/事件：NoiseEmitter.current_time()只读已有单调_clock；Actor以同一时钟供给observe/Encounter，声音深复制排队，在本帧更新后用clock验证原timestamp。Emitter已乘区域传播强度，接收端不再乘一次。禁止外部重复advance Routine/Investigation/Resolver/Receiver；无摄像头/HID直连。
- 重置接口：Encounter.reset()与Investigation.reset(clock)清状态/证据/队列/搜索与旧路径；Actor.reset_actor在原F出生、重建Routine目标与领地记忆，不重新连接信号；攻击ID和Emitter时钟保持单调。Receiver清保护/命中诊断，保留ID去重。Actor.is_chasing包含潜伏/攻击/失视/搜索，以防尚在搜索时被GameLoop误判安全；原自主返回开关及其余条件不改。
- Inspector/配置：生产子场景直接导出Routine/Perception/Investigation/Encounter/JaguarAttack/MotherReceiver参数；Search仍为Encounter运行时创建的子节点。攻击范围/前摇/active/恢复/冷却只复用已有J06五个专属覆盖2.5/.7/0/2/2.7，其余默认不调；正式UNKNOWN/PROPOSED不擅自批准。93旧ID新增生产绑定，46个Main导出值实际采样，928ID/34公式总数不变；注册表与相关生成视图同步。
- 主要5文件：scenes/level01/jaguar_actor.tscn、scripts/level01/jaguar_actor.gd、scripts/core/game_loop.gd、scripts/level01/jaguar_encounter.gd、tests/jaguar_main_test.gd；另有Investigation.reset、Emitter.current_time、旧版测试隔离、UID、必要文档/证据。完整清单/准确命令/退出码见logs/agent_workflow/jaguar-main-summary.json。
- 自动：Main集成33项0失败（单Actor、真实导航、自主行为、同钟/声音、真实母体确认/追击/失视/超时、无假完成、受击反馈、R清状态/无重复连接、阶段请求/调试输出）；J07回归27、母体Combat25、旧Jaguar44均0失败。最终headless import及真实Main120帧退出0，无脚本错误。两次失败分别为find_children默认owned=true漏掉动态节点、随机初始REST合法但断言假定2秒内移动；修正计数和等待上限后通过，无调参。未改Python、未跑全套回归。
- 限制/人工：F5视觉、地形完整遍历、追击/遮挡体验、前摇可读性、实际反馈WAITING_TEST；硬件UNVERIFIED。日志仍有user日志/根证书/编辑器设置权限错误；Combat一次material=null警告、旧版/Search退出资源泄漏警告保留，退出0不代表无错误。参数工具最终退出0、173静态/设计告警保留。源哈希/范围：evidence/jaguar_main_runtime.json；Search回归证据已刷新本轮哈希，不改J03用户证据。
- 最短5步：①F5，Enter开始、再次Enter跳过教学；F1看Jaguar状态；②正常处理弱敌，或调试U使其提前撤离，沿B/C接近D/F橙红Jaguar，观察自主活动（初始可能先REST）；③进入其视野，确认追击，利用真实沉木/根系断视，核对LOST_SIGHT→SEARCH及frozen不追随母体；④持续隐藏且不发新声，观察搜索超时后恢复领地活动；重新露面核对再次追击，近身等待前摇后闪避，听/看现有受击反馈；⑤R重开，确认出生/旧搜索/保护清除，无第二只Jaguar；本轮不能击杀或完成绕过，反馈上述五项。原键盘路径继续有效，停止不保存临时Inspector数值。
- 下一步：先人工验收本次接入和J07；J07 PASS后才J08，无自动commit/push/下载/删除。

## 2026-11-16 · J07（历史独立场景交付，人工仍WAITING_TEST）
- 前置：用户tracker中J06已PASS；FULL。仅专属Search/Encounter、Routine必要接口与独立实验台，不改Main/灰盒/母体移动/相机/硬件；J08未开始。
- 完成：失视立即停追，连续失视阈值后发一次lost_sight_requested(position)。Encounter.last_seen/last_seen_time只由真实可见快照更新；Search.begin复制冻结证据，MOVE_TO_LAST_KNOWN→SEARCH_POINT/OBSERVE，不持有母体引用。短暂真实复见重置失视计时；搜索期间必须重新连续确认才能中断至CHASE。
- 候选：优先冻结点附近已有SEARCH/OBSERVE锚点，再用Motion有限邻点（出口候选，无新随机采样）；逐段Map许可/巢穴排除、重复过滤、实际扫掠。最多3点；点间停顿并按Routine已有角度/间隔/转速观察。总时限包含前往最后已知位置；不可达、动态阻塞或路太长时可能不足2点，不保证任意地形在14s内走完。
- 结束：TIMEOUT清视觉警觉并由Utility从当前位置重新选择Routine，不回固定waypoint；有限点耗尽则原地检查至总时限，无循环重走。有效已听线索复用Investigation.score/accept_clue并转INVESTIGATE，NEW_TARGET；不得确认母体或改视觉证据。重新确认同为NEW_TARGET。end_search(KILLED/ENCOUNTER_BYPASSED)只记录原因/清移动；未来生命周期调用者须停止该遭遇的后续advance，本轮不实现死亡/绕过。
- 接口：setup签名不变，动态创建Encounter.search子节点；observe→Encounter.advance仍是唯一更新入口。Search.begin(routine,position,seen_time)/advance(delta)/finish(reason)；公开active/phase/elapsed/last_known_position/last_seen_time/checked_positions/search_end_reason。Routine._travel(delta,speed_override=-1)仅新增可选速度入口，默认路径保持原行为，搜索传现有travel_speed，保留加减速/转向/扫掠；避免潜伏速度不足以在时限内完成有限点。
- Inspector：Encounter.lost_sight_seconds；运行创建的Search.search_seconds/check_seconds（可在Remote临时调试，持久覆盖应由调用方在setup后显式设置）。候选实现分别0.6s/14s/1s，search运行clamp10–18、lost下限0、停顿下限.1；3新ID/正式UNKNOWN、PROPOSED，其他速度/角度/距离等28旧ID不调值。注册表/生成DESIGN及F-J07-SEARCH为数值视图。
- 主要5文件：scripts/level01/jaguar_search.gd、scripts/level01/jaguar_encounter.gd、scripts/level01/jaguar_routine.gd、scenes/tests/jaguar_search_test.tscn、tests/jaguar_search_test.gd；另有fixture脚本/UID、J06期望更新、参数/文档增量。完整清单、准确命令、退出码和失败记录：logs/agent_workflow/j07-summary.json。
- 自动：J07真实地形27项0失败，含短失视/复见重计时、冻结位置时间、真实抵达/移动上界/停顿转向、2–3点及可达性、14s结束/日常后续完成、重新连续确认、新声音转交和四种结束原因。J06回归32项、Routine回归52项0失败；最终headless import、新场景12帧、Main12帧退出0，无脚本解析错误。未改Python、未跑全套回归。首次Noise常量与原生类重名已修；慢速搜索点数不足后改用既有travel_speed，检查通过。
- 参数：928 ID/34公式，3新ID+28旧ID消费关系；数组嵌套导致首次param_diff退出2，修正后param_diff/validate/repo_changed/impact/docs_sync均退出0，63个正式未批准/静态提取等警告保留。默认实测与当前源码哈希见evidence/j07_search_runtime.json；未重跑原始采集。生成关联闭包，仅变化视图写入。
- 人工验收1–5均WAITING_TEST；视觉合理性、遮挡边缘搜索观感、完整关卡遍历、Main新系统集成、硬件UNVERIFIED。既有user日志/根证书/编辑器设置权限错误及退出RID/ObjectDB警告保留，退出0不代表日志无错误。
- 最短5步：①打开scenes/tests/jaguar_search_test.tscn按F6，等CHASE；②V隐藏（或R后用B根系真实遮挡），核对先停追，约.6s后MOVE_TO_LAST_KNOWN；隐藏时方向键移替身，frozen位置/时间须不变；③不发声音，观察抵达旧位置、2–3点间停顿/转向、约14s后TIMEOUT并继续日常活动；④R后重做失视，V显示在视野内替身（必要时方向键移回），连续约.7s后重返CHASE；⑤R后重做搜索，方向键移替身后P发声，看INVESTIGATE/NEW_TARGET、heard变化但frozen不变；F5→F2复核原游戏，停止不保存临时Inspector改动，反馈五项验收。
- 下一任务：用户J07人工PASS后J08；无commit/push/下载/删除，原有未提交成果保留。

## 2026-11-16 · J06（历史；现tracker已由用户标PASS）
- 前置：用户已将J04/J05标PASS；FULL，仅独立Jaguar遭遇，不改Main/母体移动/灰盒/相机/弱敌/硬件。
- 完成：DETECT_CONFIRM连续真实视线确认，STALK_MOTHER/CHASE按当前真实可见快照规划；Map许可/巢穴排除、Motion逐步扫掠，复用Routine速度/加速度/转速。失视清路停追，发一次lost_sight_requested(last_seen)，原地等J07；不读隐藏母体transform、不实现搜索。
- 战斗：专属JaguarAttack复用CombatResolver单调attack_id、方向/范围/射线/去重；原地固定方向前摇，抬头+状态/倒计时占位。失视/路径失效取消命中但保留恢复。MotherReceiver去重及保护，accepted_hit(data)可接伤害/反馈，accepted_hits可读；项目无母体生命系统，此轮不虚构HP扣除。幼体从未进入攻击目标列表，无J09伏击/死亡逻辑。
- 主要5文件：scripts/level01/jaguar_encounter.gd、jaguar_mother_receiver.gd、jaguar_encounter_test.gd、scenes/tests/jaguar_encounter_test.tscn、tests/jaguar_encounter_test.gd；另有UID、数值证据/注册表/公式/生成视图及必要文档。完整清单与准确命令见logs/agent_workflow/j06-summary.json。
- 接口：setup(routine,perception,investigation,resolver,mother_receiver)一次绑定；每物理帧observe→Encounter.advance，禁止再独立advance调查/Resolver/Receiver。MotherReceiver须绑定真实母体姿态，active_in_level/receive_attack(data)/advance(delta)，accepted_hit(data)只发接受事件。J11才接生产母体/反馈，本轮不挂Main。
- Inspector：Encounter.chase_distance/repath_seconds；MotherReceiver.protection_seconds；JaguarAttack.attack_radius/arc_degrees/windup_seconds/active_seconds/recovery_seconds/attack_cooldown/strong_strength/obstacle_mask；移动和确认沿用Routine/Perception。实现值以注册表/场景为准：追击12、刷新.25s、保护1s；专属覆盖范围2.5、前摇.7s、active0、恢复2s、总冷却2.7s。3新ID及5覆盖PROPOSED/正式UNKNOWN，20旧ID原值不变。
- 自动：headless import、实验场景12帧、Main12帧均退出0；最终32项0失败。覆盖真实路径移动上界、确认、前摇/保护/去重、根系遮挡取消、闪避、失视快照、巢穴拒绝和可配置潜伏。初始夹具越出许可岸线导致12项连带失败，改用已有岸线/地表后仅闪避断言1失败；合法取消同样进入恢复，修正断言后最终通过。未改Python，未跑全套回归。
- 参数：925ID/33公式；param_diff/param_validate/impact_check/docs_sync退出0。静态提取/动态配置警告保留，默认由Godot隔离读取。广义jaguar查询路径格式错误已改用目标20ID重做，不把错误当无变化；另核对正反公式关联。源码哈希/验证范围见evidence/j06_encounter_runtime.json；正式平衡未批准。
- 限制：既有user日志/根证书/编辑器设置权限错误及退出RID/ObjectDB警告保留；Main新系统集成、生命扣减、视觉/完整关卡/硬件UNVERIFIED。人工1确认追击、2根系断视、3前摇反应、4单次命中、5保护、6不可达/巢穴排除均WAITING_TEST。
- 最短5步：①F5→F2复核原游戏；②打开scenes/tests/jaguar_encounter_test.tscn按F6，观察青蓝替身与橙红豹，连续确认后CHASE；③等ATTACK_WINDUP抬头/倒计时，方向键移替身闪避，R重开不躲，核对accepted hits每次只+1及保护放大/恢复倒计时；④R后B放真实根系副本，看断视停追、无穿根命中；V隐藏后方向键移替身，看LOST_SIGHT冻结，V显示须重新连续确认；⑤R后N把替身移至巢穴，不能无故深入；停止不保存临时Inspector值，反馈六项。N可能因超视距直接丢失，不当作完整关卡导航证明。
- 下一任务：用户J06人工PASS后J07；无commit/push/依赖下载/删除，原有未提交改动保留。

## 2026-11-16 · J05（历史；现tracker已由用户标PASS）
- 前置：执行时tracker的J02/J04已由用户标PASS，J04下段保留历史；FULL范围仅独立调查，不实现J06/SEARCH/Main挂接。
- 完成：Perception已听事件→INVESTIGATE；事件位置深复制、导航仅投影ground；兴趣由有效听觉confidence、loudness半饱和、事件age/lifetime共同决定。只有有效可达且优先级不低的新事件更新目标/重置计时。拒绝重复/过期/未来/低兴趣/不可达线索，不影响原路径。
- 接近复用Routine.request_stalk/_travel的减速、限转速及Motion逐步球体扫掠；STALK仅复用J03显式线索移动内部相位，调查对外仍是INVESTIGATE，不代表确认母体。到达事件点OBSERVE，随后最多3个可达邻点轮流SCENT_CHECK/WATER_CHECK/OBSERVE；每段重新过Map许可验证。环境允许时验收2–3邻点；不足时只检查实际可达点，不制造穿障位置。
- 无发现完成检查、总时限或动态受阻均清旧路径，由Utility从实际位置重选Routine；暂停期间区域记忆继续老化。真实mother_confirmed清移动并进入DETECT，emit detect_requested(position)；只提供J06接管接口，无攻击/追踪/丢失搜索，声音不能退出DETECT。
- 主要5文件：scripts/level01/jaguar_investigate.gd、scripts/level01/jaguar_investigate_test.gd、scenes/tests/jaguar_investigate_test.tscn、tests/jaguar_investigate_test.gd、docs/AI_HANDOFF.md。另有UID/数值证据/注册表/生成视图及必要接口文档；完整清单/命令见logs/agent_workflow/j05-summary.json。
- 接口：setup(routine,perception,clock=0)一次绑定；advance(delta)独占推进Routine或调查；score(event,effective_confidence,at_time)只读；accept_clue(event,heard_confidence)为已过Perception听觉验证的内部边界，不可绕过听觉验证直接接原始事件。生产接线receive_noise→noise_event_received→_heard，confidence取同次last_sound；全部timestamp/now同一单调秒。公开state/phase/reason/target/clue/interest/elapsed/checked_positions。
- Inspector候选默认：investigation_seconds=60s、check_seconds=2s、minimum_interest=.02、loudness_scale=12世界单位；移动继续用J03 stalk_speed1.2及减速等，不新增重复旋钮。默认远处E约38u，慢速接近约32s，再检查邻点，故总时限60；不沿用Search的14s。4新ID正式UNKNOWN/PROPOSED，9旧ID值保持；公式含已听confidence的衰减后再乘年龄，属于候选优先级模型，并非实测声压。
- 自动：headless import、新场景12帧、原Main12帧退出0；32项定向检查0失败（快照/过期/未来/重复/不可达/强弱覆盖、真实路径/近点减速/三类停留/事件+3邻点、检查完成/时限恢复、真实连续视觉中断）。源码/默认读取见parameters/evidence/j05_investigate_runtime.json；静态提取器UNVERIFIED已用源码和Godot默认核对。未改Python、未跑全套回归。
- 环境与限制：用户日志/根证书/编辑器设置权限错误仍在；自动测试退出有RID/ObjectDB资源释放警告，断言与退出码通过，不称为无错误日志。Main/视觉观感/完整关卡遍历/硬件UNVERIFIED。人工验收1水声趋近、2停留检查、3旧线索降权、4恢复常规、5视觉中断全部WAITING_TEST。
- 最短5步：①F5→F2复核原游戏；②打开scenes/tests/jaguar_investigate_test.tscn按F6，P发远处水声，观察INVESTIGATE/APPROACH，方向键移动白色声源标记但不再P，豹仍去原快照；③等待近点减速、OBSERVE/SCENT_CHECK/WATER_CHECK停留及checked增长（总计最多4点）；④看interest随年龄下降至0，O旧事件可能因过弱被听觉拒绝，等待检查结束/60s回Routine，再P验证新线索能更新；⑤R重开、P后V显示面前青蓝视觉候选，连续0.7s后DETECT停下；R可重置，停止不保存临时Inspector数值，反馈五项结果。
- 下一任务：J05人工PASS后J06；未改Main/原灰盒/相机/母体/弱敌/输入/硬件，没有下载依赖、commit/push或删除。

## 2026-11-16 · J04（历史；现tracker已由用户标PASS）
- 前置：用户已将J03标PASS（保留原改动）；FULL仅感知/事件接口，不推进J05。
- 已实现：继承共享Perception身体射线/排除树，Jaguar18距离/120°/连续0.7s确认；视觉只真实可见时更新；分源记忆及置信度衰减；声音距离/实体遮挡/区域传播衰减、事件去重/年龄验证；视觉干扰独立有效范围/方向/遮挡命中接口。无完整Splash、调查或追击。
- 主要5文件：scripts/level01/jaguar_perception.gd、jaguar_event_memory.gd、noise_event.gd、scenes/tests/jaguar_perception_test.tscn、tests/jaguar_perception_test.gd；另有fixture脚本/UID、NoiseEmitter兼容字段、参数及文档。完整新增/修改清单与命令/退出码：logs/agent_workflow/j04-summary.json。
- 接口：observe(observer,target,delta,{now})；receive_noise(event,observer,now,context={},own_id=-1)->bool；apply_visual_interference(observer,origin,forward,duration)->bool；reset()。信号mother_confirmed(position)/mother_lost(position)/noise_event_received(event)。memory暴露last_seen_position/last_heard_position/seen_confidence/heard_confidence/last_known_confidence，last_sound暴露event/radius/blocked/confidence。不用继承旧hear_noise，因为其无射线/时钟上下文。
- NoiseEvent.create/normalize统一event_id/type/position/loudness/timestamp/confidence/source_id并保留双向旧别名；loudness是世界单位半径，非声压。Emitter.sample原阈值/强度/节流不变，新增规范字段；normal_swim保留kind并归SLOW_MOVEMENT_WATER。timestamp与now必须同一单调秒时钟；fixture显式重标Emitter本地累计时钟；Main尚未接新接口，不声称已有全局时钟。
- Inspector：继承sight_distance18/fov_degrees120/occluder_mask5、眼高/体样本；新增confirmation_seconds=.7/confidence_decay=.15每秒/noise_lifetime=6秒/sound_occlusion=.35/splash_range=4/splash_angle=100。duration由接口调用提供；2.5秒仅测试事件，无正式能力。确认只由continuous_visible触发，声音不能确认或改last_seen；每物理帧observe驱动记忆衰减。
- 自动：import退出0；新场景12帧、Main12帧退出0；最终43项0失败（真实地形根系/沉木副本、同距离出遮挡重确认、快慢噪声、快照、衰减、时间与重复、碰撞排除、双通道与恢复）；共享perception_test 47项0失败。首次测试辅助默认时间哨兵有误导致1失败，已修复并通过。无Python改动/全套回归。环境证书/用户日志/编辑器设置权限错误仍存在。
- 数值：918ID/31公式；9新ID/1公式为PROPOSED、正式UNKNOWN；12旧ID仅消费/公式关联，旧值保持。源码核对+隔离9默认读取见parameters/evidence/j04_perception_runtime.json；静态提取器UNVERIFIED不伪装通过。生成encounters/world闭包视图与INDEX，未重采集。
- 人工验收1–6全部WAITING_TEST；视觉、实际操作、原关卡完整遍历/硬件UNVERIFIED。实验台复制现有Logs/D_WestFallenTrunk与Roots/B_RootFan1碰撞几何/旋转/层，仅移动副本；不能视作原关卡逐点遮挡证明。
- 最短5步：①原F5→F2复核旧游戏；②打开scenes/tests/jaguar_perception_test.tscn按F6，1开阔，核对0.7秒后confirmed；③2沉木/3根系核对occluded，方向键将青蓝目标移出遮挡，须重新连续确认；④1后S/F比较同位置radius/confidence，P/E/M发水花/环境/落空声再移动目标，黄色传播圈与heard位置留在事件处，移到视距外等置信度衰减；⑤1后V只干扰视觉2.5秒且不发声，再P证明水声独立，恢复须重新确认；停止不保存临时Inspector改值，反馈六项结果。
- 下一任务：J04人工PASS后J05。Main/原地形/相机/母体/弱敌/硬件未改；无下载、依赖、commit/push/删除。

## 2026-11-16 · J03（历史；现tracker已由用户标PASS）
- 前置：用户tracker已将J02标PASS；FULL范围仅领地执行模块，未实现J04。
- 完成：功能锚点可达抽样→真实TRAVEL→REST/OBSERVE/SCENT_CHECK/WATER_CHECK→完成后Utility重选；无固定巡逻路线。按剩余路径距离/转弯收速与有限转速；旧JaguarMotion逐步球体扫掠保持。动作内只推进memory时钟，不中途重选；真实到达record_visit。受阻/无候选限时观察后重试。STALK仅显式有效可达clue_position，不接感知/母体实时位置。
- 接口：JaguarRoutine.setup(actor,map,director,motion)、begin_zone(id)->bool、advance(delta)、request_stalk(clue_position)->bool；公开state/zone_id/speed/remaining/duration/reason/completed供调试，无新增业务信号。新增最小执行层复用既有Map/Director/Motion，Main与共享接口不改。
- 新主要文件：scripts/level01/jaguar_routine.gd、scripts/level01/jaguar_routine_test.gd、scenes/tests/jaguar_routine_test.tscn、tests/jaguar_routine_test.gd、PROJECT_KNOWLEDGE/parameters/evidence/j03_routine_runtime.json；UID由Godot生成，完整清单见logs/agent_workflow/j03-summary.json。
- Inspector：Routine的observe_seconds(3,6)、scent_seconds(2,4)、water_seconds(4,7)、rest_seconds(6,12)；travel_speed/stalk_speed/acceleration/turn_speed/slowdown_distance/minimum_speed_ratio/blocked_seconds/glance_interval/glance_angle/random_seed。准确默认/执行边界见注册表14ID与生成territory DESIGN，不批准正式平衡。
- 自动：import/新场景12帧退出0；定向最终52项0失败，含真实地形四动作/时长/不移动/到达记忆/旋转与位移上界/完成重选，静态与规划后动态阻挡/无目标重试/无随机STALK/自主多轮。Main12帧退出0。无Python变更，无全套回归。既有证书/用户日志/编辑器设置权限错误保留。
- 精确命令（项目根）：`& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --editor --import`；同程序`--headless --path . res://scenes/tests/jaguar_routine_test.tscn --quit-after 12`；`--headless --path . --script tests/jaguar_routine_test.gd --quit-after 600`；`--headless --path . res://scenes/main.tscn --quit-after 12`；退出码与工具命令见logs/agent_workflow/j03-summary.json。
- 数值：14新ID/1公式，18旧ID仅增消费关联/历史且旧实现值保持；909ID/30公式。静态工具对14导出声明提取不支持（包括标量），已查源码并隔离读取默认；工具UNVERIFIED不冒称静态通过。正式UNKNOWN、新默认PROPOSED；只生成territory视图及全ID索引。
- 人工验收1–5全部WAITING_TEST；视觉/自然节奏/真实操作/硬件UNVERIFIED。Main仍旧Jaguar，新行为在F6隔离场景。
- 最短5步：①F5→F2复核原游戏；②打开scenes/tests/jaguar_routine_test.tscn按F6，F4看区域，Remote选Routine查看状态/速度/时间；③依次按1/2/3/4（F/E/D/C），每次等抵达，核对休息/嗅闻/观察/水面检查占位，无瞬移穿障；F含四动作，可临时清空fixture F其他活动锚点单验REST；④不按键观察至少4次活动完成，重开三次比较目标与停走节奏；⑤0切C阻挡再4核对拒绝/停留/重试，再0恢复；停止不保存临时参数，反馈J03结果。
- 下一步：J03人工PASS后J04；Main/灰盒/相机/母体/弱敌/硬件/共享导航保持；无commit/push/下载/删除。

## 2026-11-16 · J02（历史；现tracker已由用户标PASS）
- 前置：用户tracker将J01标PASS并要求J02；代码已完成，人工WAITING_TEST，J03未开始。
- 已做：每区访问/陈旧度/近期惩罚/兴趣记忆；归一化评分、真实路径成本、Top候选加权抽选、当前/前驱/不可达排除、目标保持/滞回、节流重算、无目标HOLD_OBSERVE；独立面板显示各项贡献与原因。
- 新增4脚本及UID、1场景、1数值证据JSON；更新任务/交接和领地知识/数值文档。关键5文件：`scripts/level01/jaguar_territory_director.gd`、`scripts/level01/jaguar_territory_memory.gd`、`scenes/tests/jaguar_utility_test.tscn`、`tests/jaguar_utility_test.gd`、`docs/AI_HANDOFF.md`。无删除、commit/push、下载；原Main/灰盒/相机/母体/弱敌/硬件/导航/导演/守护未改。
- 接口：memory.reset/advance/visit/add_interest/state；director.setup(map,initial_zone)、advance(delta,from,behavior_finished)、record_visit(id)、evaluate(from)、selection()；返回zone_id/action/position/points/reason；candidates含输入/贡献/总分/排除原因，无新信号。record_visit由到达调用者负责，当前区按最后显式到达维护。
- Inspector：Director内效用/惩罚权重、归一化距离、候选数、重算周期、分差/保持时间/最低分/种子；memory内陈旧度/近期/兴趣时窗。数值只从PARAMETERS.json生成文档视图；正式值UNKNOWN，新默认PROPOSED，不能当平衡批准。
- 自动：import、新场景12帧、原Main12帧均退出0；最终定向119项/0失败，含独立算例、三种种子序列/复现、不折返、无目标、保持到期、真实C实体阻挡。三组序列是地图double中的逻辑序列；测试模拟到达未移动角色。
  - `& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --editor --import`
  - `& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . res://scenes/tests/jaguar_utility_test.tscn --quit-after 12`
  - `& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --script tests/jaguar_utility_test.gd --quit-after 600`
  - `& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . res://scenes/main.tscn --quit-after 12`
- 数值：新增20 ID（17项默认读取、3项布局仅静态）、19项旧区域字段增加消费关联、3公式；895 ID/29公式，无重复/悬空/反向关联缺失，旧875项实现值未变。render_designs仅重生成territory与全ID索引，其余7系统Design哈希不变；证据/命令见parameters/COVERAGE_AND_VALIDATION.md。
- 限制：未接Main、未执行新巡逻/日常/观察动画；HOLD_OBSERVE是可读意向，J03才执行动作。Python未改，未跑全套回归；证书/日志/编辑器设置错误及忽略既存验证副本提示保留；视觉/物理巡逻/硬件UNVERIFIED。
- 最终范围：`git -c safe.directory=C:/KAIXIN/the-dark-bite diff --check` →0；`git -c safe.directory=C:/KAIXIN/the-dark-bite diff --exit-code -- project.godot scenes scripts tests bridge assets config` →0（新增文件另列status，既有玩法未改）；根handoff12行。JSON新增空白曾使diff检查退出2，清理后退出0，不涉及数值变更；Godot定向命令总耗时低于5分钟。
- 人工5步：①F5→F2核对原操作；②新utility测试场景F6，在Inspector查看Director/memory，F4看区域；③V模拟到达，R重开三次比较逻辑序列，确认球未瞬移；④I注入C兴趣，观察衰减/陈旧度；R回F后0阻挡C确认不可达排除，再0恢复；⑤其他权重保持默认，临时把minimum_score设到Inspector最大值，应HOLD_OBSERVE，停止不保存改值，反馈J02验收。
- 下一任务：用户PASS后J03；只读本交接/tracker、J03提示、相关规格与director/memory/J01地图。原旧Jaguar及Q/Return差异保持，不恢复历史六点巡逻。

## 2026-11-15 · J01（历史）
- 前置：用户已在tracker将J00标PASS；当前J01为WAITING_TEST，J02未开始。
- 已完成：A–G Resource配置、五类行为锚点、陆地/浅水/游泳许可、自定义waypoint适配、只读调试及隔离F6测试；无巡逻/Utility决策，无正式遭遇挂接。
- 新增4个Jaguar专属脚本及4个Godot UID、2个场景；修改tracker、映射及两份handoff。关键文件：`scenes/level01/jaguar_territory.tscn`、`scenes/tests/jaguar_territory_test.tscn`、`scripts/level01/jaguar_territory_map.gd`、`scripts/level01/jaguar_territory_zone.gd`、`docs/AI_HANDOFF.md`；无删除，无既有玩法文件修改。
- 接口：setup(routes,zones,nest)、get_zone(id)、ground(local_position)、allowed(point)、request_path(from,to)、path_to_zone(from,id)、validate()；report含区域/锚点ok与reason，connections含实际路径；无新信号。
- Inspector：Territory.zones展开配置ID/role/三项0–1权重/movement flags/语义路径/导航路径/各类锚点；导航采样Y，不盲用地标Y；地图参数含shallow_water_routes/swim_routes、connector_half_width、land_surface_height、nest_exclusion_radius；调试debug_visible/label_height，fixture.probe_speed。
- 自动：以下命令均在项目根执行，退出码均0；最终56项/0失败，测试含核心连续扫掠移动、所有17个锚点、零许可/禁游泳/关闭水道/实体阻挡/无瞬移及F4开关；B/G可达，A有意无日常锚点。
  - `& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --editor --import`
  - `& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . res://scenes/tests/jaguar_territory_test.tscn --quit-after 12`
  - `& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . res://scenes/tests/jaguar_territory_test.tscn --quit-after 600 -- --verify-territory`
  - `& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . res://scenes/main.tscn --quit-after 12`
- 未通过/限制：无自动失败；有既有证书库/用户日志/编辑器设置权限错误。Python未改；未跑全套回归。视觉、人工遍历、真实水深/行为锚点适宜度、硬件均UNVERIFIED；当前测试球不代表新AI完成。
- 最终范围：`git -c safe.directory=C:/KAIXIN/the-dark-bite diff --check` →0；`git -c safe.directory=C:/KAIXIN/the-dark-bite diff --exit-code -- project.godot scenes scripts bridge assets config tests` →0（既有受控项目文件不变）；新文件另查status，仅上述专属脚本/UID/场景。4文档及6个新主文件无行尾空白，根handoff12行；自动测试低于5分钟。
- 人工5步：①F5→F2→Enter两次复核原操作/相机；②打开新测试场景F6；③Inspector检查zones，F4切边界/ID/用途/锚点/连接；④按2→3→4→1依次等球到达，5/6查B/G，不能瞬移；⑤按0放置C障碍、再4应拒绝且给原因，再0/4恢复，停止后反馈J01验收。
- 下一步：用户PASS后才J02；只读本交接/tracker、J02提示、01/02/03规格及上述领地数据/接口。Main、地形、母体、相机、弱敌、输入、硬件、导演/守护均未改；Q冲突与旧Search/Return差异仍留待对应任务。

## 2026-11-15 · J00
- 状态：WAITING_TEST；审计与映射完成，人工未验收，J01未开始。
- 主场景：`scenes/main.tscn`；灰盒：`scenes/level01/terrain.tscn`；区域：`scenes/level01/gameplay_zones.tscn`。
- 已有Jaguar：`scripts/behavior/jaguar.gd`、`scripts/level01/jaguar_motion.gd`，Main动态创建球体，无独立场景；旧调查/追击/搜索存在，本包完整AI未实现。
- 修改4文件：本目录 `16_PROJECT_MAPPING_TEMPLATE.md`、`12_TASK_TRACKER.md`、本文件及 `docs/AI_HANDOFF.md`；新增/删除0、玩法脚本/场景0、接口/Inspector变化0。
- 可复用：waypoint、区域、Perception、NoiseEmitter、CombatResolver、InputGateway、FeedbackManager；真实路径/信号/碰撞层见映射。
- 未完成：领地数据/Utility/Routine、水花、两次潜行命中、killed/bypassed、完整Guardianship；旧调查转Search、Q急转冲突、return默认关闭等仅记录。
- 根目录命令：`& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --editor --import` →0；同程序 `--headless --path . res://scenes/main.tscn --quit-after 12` →0。
- 自动结果：导入/短启动退出0，无脚本报错；证书库读取、user日志/编辑器设置写入有环境错误；Python未改，语法检查不适用；未跑全套测试。
- 路径检查：PowerShell正则提取映射中42条唯一文件路径并Test-Path，41条存在，1条明确标为拟议的scenes/level01/jaguar.tscn不存在，意外缺失0；四文档行尾空白0，根handoff为12行，检查命令退出0。
- `git -c safe.directory=C:/KAIXIN/the-dark-bite diff --check` →0；`git -c safe.directory=C:/KAIXIN/the-dark-bite diff --exit-code -- project.godot scenes scripts bridge assets config tests` →0；初始/最终status均无玩法目录未跟踪文件。Jaguar文档和prompts原为未跟踪目录，保持原状；未改prompts。
- 人工验收WAITING_TEST；游玩、音效/视觉、摄像头/手柄UNVERIFIED；A–G锚点及体型通行NEED_USER_CONFIRMATION。5项J00验收中路径/无玩法变更/J01范围已静态核对，F5外观与真实地图通行待人工。
- 下一任务J01仅在J00人工PASS后；读取AGENTS、handoff/tracker/映射、J01提示、01/02/03规格及区域/waypoint/地形相关范围；先做专属数据与隔离调试，不改Main/共享系统。
- 最短人工操作：F5→F2→Enter两次→WASD/Space/方向键；F1/F3核对区域；查Landmarks/沉木及B/D/E/F/G待确认点；Remote核对旧Jaguar；停止后查仅4份文档变化并反馈。详细5步见映射末尾。

## 保留的前序摘要
- 上一任务将观察备用键J/L/I/K改为方向键；J/K/L仍是导演调试。此前输入126/0、镜头60/0及import/12帧启动退出0为历史结果，本轮未重跑输入/镜头测试。
- 不可破坏：灰盒/主场景/相机/灯光、母体移动、MediaPipe、DualSense、InputGateway、弱敌与现有守护；不commit/push、不下载、不自动修复本轮玩法差异。
