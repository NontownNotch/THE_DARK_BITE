# P12 接触与旧伤害接收器（2026-11-19）

P14.4b Main 以 P11 同行核心挡停前冲。许可核心在实际碰撞的同一 tick 提供候选，原 Resolver 继续检查朝向、遮挡、受击条件和一次性结算。闭颌和松口沿原时钟。

P14.4a 通过 `use_jaguar_p09` 接入 P09 实体与原 JaguarActor。原 Encounter Resolver 继续结算，骨架消费其咬合时钟，StealthHealth 保留两次伏击与重新接近。有效豹咬触发母鳄方向受击，连同原反馈事件；贴嘴与松口仍归后续批次。

P09 与 P10 在实验种子能力列表为空时使用各自合同能力。P10 短扑时钟与轨迹从独立 `p10_short_lunge_profile.tres` 加载，动画集只引用它。当前保存的 Main 已启用 P09 与 P10。

Main P10 按 `tegu_p10_pace_scale` 调整本实例速度和等待，水体设置按实例复制。速度上限读取母体当前 Motor 的持续移速。撤离停滞时按原重规划间隔查询已有出口，优先试其他合规路线。

P09 开场复用 F 观察与嗅探锚点，经 Territory 规划首段，抵达后仍由 Routine 选择下一目标。R 先恢复 Motor 实体并发布位姿，再请求路线。

P14.4b。Main P09 按原地形坐标查询追逐路线，实际身体留在碰撞解算位置；有转向进展时保留路线。开物理水体及骨架时，Main 把现有 Resolver 确认的命中交给 P11，咬合与松口跟随 P06 或 P09 时钟。P12 母鳄浮稳前只缓存一次咬击。开 P13 时豹、蜥同步地形姿态和死亡接管；蜥的死亡展示保留至 R，退出事件仍按原时机提交。

P14.3 通过 `use_tegu_p10` 选择 P10 泰加蜥。原 EnemyPlaceholder 保留路由、危险、受击与退出接口。P10 Motor 写根，GameLoop 每帧只调用一次。母鳄 P06 的咬击目标随蜥实际根移动，受击仍交给原接收器。弱敌撤离需实际抵达和区外驻留。新路径采样完死亡片段后上报移除，R 重建后重接信号，T 取消动作并保留阶段。

Main 验证短扑轨迹和游泳能力后才安装 P10。如配置无效或骨架初始化失败，仍使用旧巡逻、受击和移除。定向回归通过 Enter 进入教学并跳过，验证回退实例继续巡逻。

P14.2b 试用。Main 原 Resolver 可接母体 P06 的轨迹意向及 P08 扫掠，保持一次结算。弱敌取已有圆柱形体，豹取已有球形体。StealthHealth 只在 Resolver 接触提交时接纳新的候选路径，并保留原伏击条件。完整被咬反馈及蜥、豹 Motor 迁移后续验收。

`animal_bite_damage_lab.tscn` 复用 P11 动作、碰撞与短时被咬资源。Resolver 通过 `is_committing_contact` 限定当前提交的攻击者、目标和 ID，实验接收器经 `damage_policy` 交给原 MotherReceiver、Enemy 或 StealthHealth。同步受理后才触发短时被咬与确认反馈。StealthHealth 拒绝干扰及最后一个干扰采样帧授予伏击或重接近资格。实验感知以可见动物根和实验地形层跑原体采样射线，头颈和听觉阈值沿用旧配置；既有地图 AI 与结果链在 J09–J11 / P09 回归。无新增数值，生产适配归 P14。

水面预设在原浮稳门控内保留一击，重摆、切换、失焦或失去预设水域时清理。WaterMotor 在真实浮力接管时清除已中断跃咬的离水标志，以恢复动作资格。浮稳标准、攻击时钟及命中条件沿用。

第 6 组用 P09 `swim_bite` 原生片段。动作阶段读片段蓄力、闭颌和结束时间，前冲轨迹沿用陆地节点的水平分量。Motor 与 Resolver 使用同一派生配置。MotherReceiver 确认命中，Coordinator 从闭颌标记驱动短时贴嘴和松口。切回第 3 组恢复原陆地配置。

# P09豹适配实验（2026-11-18）

地面 `bite` 使用全身蓄力与前探。浮游 `swim_bite` 从收胸收爪过渡到前肢扫水、胸肩带头前扑，并保留颈根抬起和后肢泳姿。两者都在原Resolver结算帧闭颌。前冲是相对Motor根的骨架表现，沿用原攻击范围、冷却及单次命中。

实验关卡原Encounter攻击时钟向AnimationDriver提供展示时间。真正受理的前摇开启上半身bite，Resolver命中时刻对应资源的close标记。取消的前摇无对应结果，收起展示。受伤、死态、重置优先，原碰撞、范围、单次命中与领地行为保持。水中实测一次命中与下颌闭合对齐。

浮游时，旧规划器读取实际根高会拒绝路径端点附着。P09实验实例在领地查询入口使用原导航表面，因此日常巡逻选点、活动锚点、追逐和搜索使用同一个高度规则。视线、距离、伤害和Motor使用实际根位姿。领地与巢穴许可仍由原路径及实际步进验证。回归在实地图浮游位置结束观察后选到C区并恢复位移，并继续验证水中CHASE。

水岸补修由原地图水面几何绑定P07水陆组件。原领地继续规划路径，逐步许可按原地图高度取样检查中点及终点，实际复合形体由Motor求解。水中前进和上岸均走同一许可端口。HUD显示实际水陆状态、地面速度与拦截理由。25项组合包含F到E岸线跨越与落水恢复。

开场移动测试使用F区已有观察与嗅探锚点，初始朝向沿其方向，R重播。适配器用水平位置确认路点，仍沿用既有容差判最终到达。实体在身体半径内越过中间路点时可推进索引，下一步仍由共享Motor检查许可与碰撞。20项组合检查覆盖真实实体完成该路线。较长巡逻仍可能收到route_not_permitted。

`jaguar_encounter_lab.tscn`实例化真实关卡，实验调度驱动旧豹决策代理和共享Motor实体。每帧通过JaguarMotionAdapter转交路径及原地转向意向，Motor求解后同步实际姿态，沿用原Territory权限。原StealthHealth成功信号驱动已接入的受伤/死亡动画，颈/胸/髋由RigMap挂接实验Area。旧CombatResolver仍使用原接收器，实验扑击在`jaguar_animation_lab.tscn`走P09 Profile。17项组合与788项动作回归通过，真实地图全程和人工视觉UNVERIFIED。

`jaguar_lab_combat.gd`仅组合原bite_adapter/CombatResolver及确认语义桥；SPACE和完整pounce预览入口均先检查空间，动作/Resolver/ActionMotion身份同步。`p09_pounce_profile.tres`拥有阶段与累计位移；新mouth_offset=(-.004741446,.038516426,-.581660509)m，源于v3牙齿中心减保留的.7m身体中心高度。未修改P08球域/扇区/遮挡或生产攻击/StealthHealth规则，不分强弱；无实际硬件输出。

`JaguarMotionAdapter`对原Routine._travel请求的实验已覆盖真实到达、许可受阻及重置；生产完整Encounter组合未替换。旧Perception43/Search27/StealthHealth41定向回归通过，原J09 evidence既有来源hash/历史核验字段保留并追加P09回归事实；不把这些受控回归当作真实关卡路线人工验收。P09动作788项含撞墙/落空/一次确认、死亡定格和force不能绕过许可。所有数值提案/正式批准分离，日志p09_continue。

# P08 接触适配接口（2026-11-18）

- **P08.4当前**：mouth_radius_m=.4、assist_range_m=1.9、assist_arc_degrees=90；新增mouth_rear_tolerance_m=.25。mouth_sweep._within_rear_limit在扇区采样和sphere接触处共同检查 `dot(targetCenter - sampledMouth, horizontalForward) >= -rearTolerance`，不把球形重叠当绕过后缘限制的理由。使用本次路径位姿，不剪掉实际经过的历史轨迹。86/86、导入/12帧exit0；9参数validate0错误/19告警。原时间/结果/World接口保持，人工视觉/手感UNVERIFIED；下方较大数值均历史。

- **P08.3当前调值**：仅`bite_settings.gd`中mouth_radius_m .6→.55、assist_range_m 2.4→2.2、assist_arc_degrees 120→110；无资源覆盖、无新参数/接口。测试合法角度由55°边界改为50°区内点，82/82通过，导入/12帧exit0。全动作/World/去重算法保持；下方较大数值为历史。具体手感与画面UNVERIFIED。

- **P08.2增量优先**：`contact_window_seconds`仅在实验由P06 duration赋值；Resolver每tick取候选，首次接受立即发hit，未中直到窗口结束才发miss，默认0仍使用原生产impact。Adapter扫全动作，超时部分裁剪；同tick实际Motor路径节点覆盖低帧水面弧线，cancel/reset关闭查询。嘴域radius=.6m与前方assist_range=2.4m/assist_arc=120°并集，后者按启用的已注册Area中心和高度容差判定；World射线验证真实目标点、嘴移动路径和嘴到目标，避免扩大代理后穿墙。`target_radius_m=.16`保持实验靶原尺寸。82/82、旧Combat25/25通过；参数8项0错误，画面/设备UNVERIFIED；旧P08.1单impact说明为历史。

- **P08.1增量优先**：`configure`从角色P06 AttackProfile映射三阶段；测试代理也默认引用同一资源。`request`忽略旧grade输入，统一调用Resolver.request_attack(normal)，强度复用既有strong_strength。bite_lab不再重写bite_snap元数据或读Shift档位，按介质请求charge_lunge/surface_charge_lunge；同步state/clock/motion三处ID，Motor身份拒绝不再误取消突进。sample检测真实动作中断，关闭pending impact并保留该次恢复/冷却。55/55及旧Combat25/25通过，细节见p08_1日志；下方P08旧短咬/时序描述为历史。

- `CombatResolver.contact_candidates: Callable` 默认空，生产旧路径不变。有效时返回接触数组；Resolver负责稳定排序、资格/弧/范围/World检查、唯一receive_attack及attack_resolved。原9项导出值、READY/WINDUP/ACTIVE/RECOVERY与旧结果/伤害字段保持。
- `bite_adapter.configure(actor)`、`register_target(target,areas,stable_actor_id,generation)`、`request(identity+grade)`、`sample(actor,delta)`、`clear()`；由AnimalActor原CombatAdapter采样端口推进一次。实验适配器跨实例单调整数映射，弱引用与generation拒绝旧目标/攻击回调；桥不向旧receive_attack强塞新字段。Actor仍只校验actor_id/generation，接收器保留旧整数去重。
- `mouth_sweep.collect(previous,current)` 使用根轨迹与Resource中的局部嘴位，显式collide_with_areas、初始重叠、旋转细分、平移cast及自体整树RID排除。低帧只扫到原impact时刻，超过旋转预算安全拒绝；未知Area不能冒充目标。先收集所有hurtbox，再由Resolver合并提交；采集后销毁/重生安全拒绝。
- `bite_event_bridge.consume(result,stamp)` 只模拟GameLoop/Noise/Feedback计数，按actor/generation与单调ID去重；无硬件/Autoload。实验bite_lab按同delta驱动P06手动AnimationTree与真实Resolver；只短咬，不启用原蓄力突咬、抓捕或生产迁移。
- 入口F6 `animal_bite_lab.tscn`；自动 `Godot --headless --path . --script res://tests/animal_bite_test.gd`：51/51，旧Combat25/25，导入及12帧启动成功。首次类型推断失败已修正，失败与环境告警保存在 `logs/agent_workflow/p08/`；画面/设备UNVERIFIED。后续使用上述候选/身份接口，P09未实施；P11才允许交互，P14才迁移生产。

# 敌人、感知与战斗技术实现
J11当前：Actor新增guard_context()与semantic_event，确认/状态边沿去重，reset_actor重置报告基线；直危为真实确认/直接战斗或距离<=JaguarAttack.attack_radius，水花干扰不伪装真实确认。JaguarIntegration消费快照及事件，巢穴用原A体积，不改Encounter/搜索/导航。完整契约见flow IMPLEMENTATION与tests/jaguar_integration_test.gd；47项整合及J10/J09/Main/Feedback回归通过，人工WAITING_TEST。
## J10当前增量（2026-11-16；下方旧未实现描述为历史）
Actor动态组合JaguarBypass，配置encounter_zones=[D,E,F]、safe_zones=[A,G]；逐个调用现有语义体积contains_point(mother.global_position)，不依赖probe overlap或优先级，不改场景。GameLoop在Jaguar.advance/母体Combat.advance后调用bypass.advance，使用本帧视觉、行为与死亡结果。须请求后访问遭遇体积，再到安全体积且离开全部遭遇体积；真实visible_now/target_confirmed、STALK_MOTHER/CHASE/各ATTACK/LOST_SIGHT/HURT、disruption.active、距离<=max(encounter.chase_distance,JaguarAttack.attack_radius)均否决。默认严格>12m，复用原数字；F-J10-BYPASS登记12旧ID消费/来源/历史，旧值与批准保持。

完成先置completed再转发Actor.strong_encounter_bypassed，重入不重复；生命、感知、搜索、运动不因结果被关闭。SEARCH自然超时回Routine，未调用end_search或把超时当完成。GameLoop只连接语义结果给Director；死亡与绕过首次结果锁定，提前击杀缓存至强敌阶段推进。R清Bypass/Director结果，不重复连接，原J09防重放保留。

32项J10、41项J09、33项Main零失败，import/Main12退出0。旧异步director_test在600/6000渲染帧上限前未打印完成摘要，两次均退出0但整套结果UNVERIFIED，不计为通过；新增Director结果分支已在J10覆盖。参数validate零错误/26静态或未批准告警。视觉/完整走位/设备UNVERIFIED，五项人工WAITING_TEST，J11未实施；准确命令、证据及清单logs/agent_workflow/j10-summary.json。

## J09当前增量（2026-11-16；下方旧未实现描述为历史）
JaguarActor新增`receive_attack(data)`，只转发至动态子节点StealthHealth；不改Main场景和母体攻击输入。母体CombatResolver在唯一生效帧已验证3D距离/自身正面弧/真实射线和冷却；Health验证真实母体attacker_id、当前resolver已结算且非READY的attack_id、单调防重放、未确认、侧后扇形与硬直/重新接近门控。Health直接信任此内部结算边界，不另建攻击协议。旧Main/J08测试仅更新“无J09接收器”的过时断言。

Actor按observe→health.advance→若未硬直则encounter.advance顺序运行，Encounter仍独占正常行为更新；HURT/DEAD下拒绝_confirmed/_heard_search接管。硬直期间取消豹攻击保留冷却、不移动；结束以冻结接触点启动原Search，若此刻已有真实连续视觉确认则正常_confirmed。接触点只写Search快照，不覆盖Perception视觉记忆；搜索停留=原check_seconds×clamp(alert_check_scale,.1,1)，Search原下限.1仍生效，reset恢复setup时原值。其他感知阈值不改。

首击后须非水花干扰/恢复、真实不可见且离开母体attack_radius才rearmed；之后的新impact仍须全部条件。Actor的`stealth_hit_received(count)`、`jaguar_killed`各次有效事件只发一次；R保留Health最后已处理ID以拒旧数据，清其他状态。死亡active_in_level=false使Actor停更新、拒噪声/水花/攻击且is_chasing=false；未接J10/J11结算。F1显示count/required_hits、reapproach、hurt。Remote StealthHealth四项默认2/1.2/180/.5；均PROPOSED、运行边界与默认实读见注册表/F-J09-STEALTH。

J09 41项与J08 35/Main33/Search27/Combat25回归0失败；import/Main12退出0。受控真实Main/实际resolver与障碍fixture，不是人工走位证明；六项人工WAITING_TEST、视觉/完整遍历/硬件UNVERIFIED。精确命令/退出码/首次夹具失败保留logs/agent_workflow/j09-commands.log与j09-summary.json。无Python生产改动；项目旧venv解释器缺失，未借此安装依赖。

## J08当前增量（2026-11-16）
SplashEscape由GameLoop动态组合，经InputGateway的splash_escape意向调用；更新顺序noise.sample→splash.advance→Jaguar.observe/Encounter.advance→queued hearing。仅正常可防御阶段/非RETURN/有焦点/非校准使用；请求和释放都检查语义allowed_zones及Routes实际碰撞顶面，不将高处岩石/根系当水。参数只在注册表及生成设计视图维护。
JaguarActor.receive_splash复用J04实际射线/3D距离/扇形，只命中目标立即清视觉确认。Encounter独占推进JaguarDisruption：挂起常规行为，取消扑咬待命中但保留冷却；后退路径复用Map许可/巢穴与Motion每步扫掠，维持面朝水花，受阻可原地惊扰。干扰期冻结视觉证据；RECOVERING转向水花连续观察，恢复结束且连续视觉确认才追击；否则按已听快照经Investigation评分/路径调查，不可达且曾确认则冻结视觉点Search，未确认则重选Routine。无伤害/J09计数，无弱敌强制致盲。
NoiseEmitter.emit_splash沿原总线发送兼容快照，唯一ID/同钟/位置深副本/传播一次；SplashEscapeEffects仅本地CPU水滴及原水声，无直接硬件调用。F1显示冷却/命中/事件/反应计时，R清全部新状态；Main场景、母体移动和手柄映射未改。9新候选ID/1公式，12旧ID仅消费；35定向+254相关回归0失败，import/Main12退出0。七项人工WAITING_TEST，视觉/音效/硬件UNVERIFIED。接口/Inspector/六步F5见Jaguar 13当前交接，命令/清单logs/agent_workflow/j08-summary.json。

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
JaguarEncounter.setup(routine,perception,investigation,resolver,mother_receiver)接J05 detect_requested。顺序必须observe→Encounter.advance，后者独占推进调查/战斗/接收器。确认前DETECT_CONFIRM停留，确认后按距离STALK_MOTHER/CHASE，只消费Perception真实可见快照；Map每次重规划验证许可与巢穴排除，Motion每步扫掠。速度/加速度/转速复用Routine导出值。失视时冻结最后真实目击位置，并每轮发一次 lost_sight_requested(position)。交给 J07 后可由合法声音线索接管搜索。
专属JaguarAttack复用CombatResolver，场景覆盖值及新参数详见注册表/生成DESIGN；Main和共享默认均不改。前摇原地固定方向，以抬头+状态倒计时占位显示；结算重新检查距离、扇形、无遮挡。失视或目标路径失效取消待命中但保留恢复，不进行穿墙位移。MotherReceiver仅绑定母体，以attacker_id/attack_id单调去重，保护期拒绝的ID也消费；accepted_hit(data)是伤害/反馈最小语义接口，accepted_hits仅诊断，无母体HP/失败系统。不从碰撞逐帧伤害。
32项定向检查通过；初始实验点越出许可岸线导致连带失败，改用已有jaguar_shore实际地表；闪避进入不可达位置为取消并恢复，测试按此校验。人工六项WAITING_TEST。Main未挂接、J07搜索/J09伏击/死亡/J11反馈集成不实现；视觉/完整遍历/硬件UNVERIFIED。

## J07增量（2026-11-16；上段为J06历史）
Encounter 在 setup 内创建 Search。守护副本生成豹时令 lost_sight_seconds 为 0，失视当帧将冻结的真实目击位置和时间交给 Search 并推进首步，成功规划时沿用原移动速度。失视取消待命中，攻击冷却与搜索并行推进。正数阈值在连续失视达标且攻击恢复完成后启动搜索。Search不持有母体节点：先MOVE_TO_LAST_KNOWN，再最多3个SEARCH_POINT，中间OBSERVE停顿并转向；优先附近现有SEARCH/OBSERVE锚点，再用Motion有限可达邻点，Map逐段复查许可/巢穴，Motion每步扫掠，无法到达就等待或跳过。Routine._travel(delta,speed_override=-1)保持默认行为，Search传现有travel_speed；各段仍收速、限转速，无瞬移。总时限包含接近。守护副本的末次目击路线不可达或行进中受阻时，从豹实际位置筛查附近可达点。替代点耗尽后结束搜索并交回守护流程。动态阻塞或远距离可使实际检查不足两点。
重新连续视觉确认清Search并恢复追击；新有效声音经既有Investigation评分/路径/年龄门槛转调查，search_end_reason=NEW_TARGET，不改视觉快照。TIMEOUT降低视觉警觉，通过Investigation._resume重新Utility选择，不恢复旧路线。end_search仅记录KILLED/ENCOUNTER_BYPASSED、清移动；未来生命周期调用者负责停止后续advance，无J09/J10实现。更新顺序仍observe→Encounter.advance，禁止重复推进。
3新候选ID及F-J07-SEARCH，28旧ID仅消费关联，数值/算例见生成DESIGN。独立Search实验台继承J06夹具，V可见性、方向键替身、B根系、P已听线索、R重开；Main不变。27项0失败，J06回归32项、Routine52项0失败；人工五项WAITING_TEST。准确命令、环境警告、参数数组嵌套修复及限制见logs/agent_workflow/j07-summary.json与Jaguar 13当前交接。

## 已完成模块接入Main（2026-11-16；上段为独立交付历史）
用户单独授权接入已完成能力，不推进J08–J11。GameLoop通过scenes/level01/jaguar_actor.tscn创建生产Actor，旧AI不再运行，main.tscn未改。Actor只组合已有模块，供真实母体姿态、同钟声音快照及重置；Encounter仍独占推进。MotherReceiver为top_level节点，每帧绑定真实母体transform，accepted_hit通过mother_struck进入原GameLoop/FeedbackManager；无HP和Jaguar receive_attack，不伪装J09击杀。GameLoop安全检查改用is_chasing（含STALK/攻击/失视/搜索）；不改返回开关或阈值。搜索失败只恢复Routine，移除旧自动返岸完成信号接线，SEARCH_ENCOUNTER不代表遭遇完成。
NoiseEmitter.current_time()供已有单调时钟，Actor先observe→Encounter.advance再处理本帧排队声音，事件仍为发送时深副本；环境传播在Emitter处理一次，Perception不二次乘系数。Encounter.reset/Investigation.reset(clock)提供R清理，Actor回F并重新初始化领地目标/记忆，清感知、搜索、队列、保护与诊断；信号只setup一次，攻击ID保持单调。生产场景复用J06五个攻击覆盖，其余默认值不改；93绑定、46属性采样及当前源码哈希见evidence/jaguar_main_runtime.json，数值视图由注册表生成。
tests/jaguar_main_test.gd真实Main集成33项0失败；Search27、母体Combat25、旧Actor显式隔离44项均0失败，最终import/Main120帧退出0。旧版测试不是当前AI的行为证明；未跑全套。F5人工验收/完整遍历/视觉/硬件UNVERIFIED，日志权限/证书/资源与material警告保留；J07仍WAITING_TEST。接口/五步验收和准确日志入口见Jaguar 13当前交接。

## Jaguar状态切换阻塞修复（2026-11-16）
实测689段水道的许可线性扫描在一次F→G查询中占约226ms/245ms；多个候选同步查询令主场景领地动作完成→行进帧达约915ms。Map按既有连接宽度/角色半径导出空间索引分辨率，仍做原精确距离/区域/禁行/巢穴判断；只在单次查询或一次同步批次中快照语义Area变换及许可结果。Director.evaluate包裹begin_path_batch/end_path_batch；Map向Routes转交begin_jaguar_batch/end_jaguar_batch，共享本次图点高度与图内边检查，虚拟起终点按实际坐标区分，批次返回清空；不跨帧缓存、不跳过移动扫掠。Jaguar用欧氏下界A*减少无关展开，母体仍原Dijkstra顺序；权重、成本公式、范围与时限不变。
同一真实Main headless逻辑采样的最大切换约43ms（此前915ms，非GPU帧率承诺）。新增导航32项覆盖2667个位置与原线性许可一致、批次/独立实际路径一致、禁行即时生效、语义区变换及A*/Dijkstra最短图成本；Main33/Search27/Utility119/Routine52/Combat25全部0失败。人工实际画面/完整遍历仍UNVERIFIED；准确命令、阶段计时、源哈希与限制见logs/agent_workflow/jaguar-hitch-summary.json和parameters/evidence/jaguar_navigation_runtime.json。旧证据按原字节保留，本轮另记，不调数值或批准设计。
