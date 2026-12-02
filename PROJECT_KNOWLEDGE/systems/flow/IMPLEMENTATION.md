# 主循环、导演与守护整合

## G02 守护副本

### 给设计者

五只幼体从开场归队时的站位出发。母鳄游远时，幼体群渐渐游向她附近的水面。开阔处各自跟游、探索、歇息或靠回群体，彼此可以换位置。遇到窄道收拢，过后再散开。任一生命耗尽后按 R 重开。

### 给 Agent

`GuardLife.receiver_for(animal)` 返回随动物移动的接收器，五个幼体接收器共享同一个 `Health` 对象。攻击者以 `register_attacker(actor, resolver, species)` 绑定本轮身份和解析器。CombatResolver 在真实提交接触期间授权扣血，按攻击者实例的单调 ID 去重，每个动作最多扣一次。任一生命池归零先锁定 `active` 再发一次 `failed`，因此同帧回血和后续伤害都被拒绝。生成先核对 `GuardLoop.can_spawn()`；蜥还要核对警报门禁。

`juvenile_positions()` 读取五只的实时位置。出生点沿用开场的四个 CalibrationGroup 槽和 Regroup 点。`juvenile_water_roam.gd` 按五只的通行包络建立可达图。JuvenileGroup 用母体实时位置更新水路选择，候选目标按到母体的距离扣分，既有游动与停歇节奏驱动跨区中心。JuvenileShoal 更新每只的跟游、探索、歇息或靠拢。探索点经各自静态扫掠筛选。前向走廊遇到同伴时检查两侧净空，记住选侧并沿切向绕行。开阔处有活动目标被休息个体占用时重新选点。每步复查扫掠、同伴距离和实际群中心。按临时通行位置与个体尺寸探测窄道，临时位置用有限匹配分配。警报冻结优先，安全靠近完成后恢复独立状态。真实敌人接线归 G04/G05。

## G03 警报、喘息与团聚

### 给设计者

按 M 后用 J 试蜥、K 试豹、U 试同时逼近、L 试危险撤走。遇险时五只在群中央聚拢，各自在一小片水面内转身、短游和停歇。弱警报后喘息 8 秒，强警报后 15 秒。这段时间靠近时，幼体分散到母鳄左右两侧，面朝她绕游。回来靠近五只幼体才会回满血，并看到「轻柔团聚」。

### 给 Agent

`GuardLoop.alarm` 是唯一仲裁器。生产者用 `allows_entry` 检查移动门禁，通过 `request_entry(source, species, raises_alarm)` 提交已满足各自距离条件的请求，`entry_resolved` 返回同帧裁决。豹感知圈传 `false`，随后进入强警报圈才传 `true`。蜥生成额外检查 `can_spawn_tegu`。同帧的首次许可暂由豹优先，同种每只可获准。按实例以 `report_disposition` 通知豹出警戒圈、蜥撤至安全地带、活体离图或死亡。节点实际离场也会在帧末注销。最后一个来源解除时，若同帧有合格的同种报警请求，警报连续，纯感知申请不延长警报。

仲裁在常规物理行为及接触之后处理。最近一次解除保留一笔待结算团聚，母体到实际群中心范围内才调用 `GuardLife.restore_for_reunion`。G07 禁疗时拒绝恢复并保留这笔团聚，等解禁且安全、靠近才消费一次。喘息结束后才归来时启用原安全靠拢。失败清掉待结算与门禁。弱/强的 `alarm_started`、`alarm_ended` 和轻柔 `reunion` 经 `FeedbackManager.report_guard_event` 分送试玩文字、音效订阅和触觉订阅。触觉制作接回 FeedbackManager → DualSenseAdapter。

警报开始时 `JuvenileGroup` 锁定当刻的实际群中心、暂停跨区路线。 `JuvenileShoal` 用个体净空生成紧凑环形站位，沿用已有站位匹配及碰撞步进。个体到位后在分配的站位附近轮流观察、短游和停歇。喘息且母体在团聚半径内时，`GuardLoop` 选择环游。绕游中心取实时躯干和吻端净空。进入环游时按幼体的方位顺序分派母体后半圈站位，之后沿所属弧段往复游动，站位随母体转身而转。位移与朝向分别求解，即使步进受阻，个体也按现有转速面向母体净空中心。解除环游时以实际群中心接回路线。回血事件按解除次数结算，绕游按当刻条件更新。F7 保留单独的惊缩动作预演。

## G04 泰加蜥群

### 给设计者

按 M、N 来一组三只蜥。刚出现时幼体照常游动。第一只蜥进橙圈时，幼体缩身并亮起橙边。面前的蜥发现母鳄后很快转身，身体朝外时就开始划水游开。其他蜥仍会靠近幼体、停顿再短扑。母鳄一口有效咬击让一只倒下，另外两只迅速撤离。开阔水面上母鳄仍能追近。最后一只引发警报的蜥撤远或倒下后，幼体橙边消失。

### 给 Agent

`TeguPack.request_spawn` 由试玩入口调用。G06 的 `try_spawn_now` 在本帧警报裁决后尝试相同的名额、刷点和整组接纳判定。两种方式均围绕实时群中心分层随机抽取带内水面，检查圆柱净空和成员间距。优先取分散方位和有完整接近路线的点，无法预先连到最近幼体时可用具备局部水上起步的点，入场后仍由各自的 TeguApproach 选路。三点齐备才分配群 ID。场景加载时准备 P10 基础动画库和一组隐藏候补。空场逐帧补齐候补。各成员使用独立播放器、动画树和战斗状态，出场时显示并登记战斗。步进后按与警戒圈共用的实时群中心核对水平距离，合法进圈者交由 GuardAlarm 登记。`guard_status()` 分别返回实际在场数和警报种类。咬击受击区跟随实体。TeguApproach 逐只按自己的感知和母体朝向选局部路径。守护蜥的水平无偏移圆柱路径使用整段扫掠与两端重叠检查，保留守向采样。Motor 校验实际步进和同伴净空。短扑用同一 CombatResolver 向锁定幼体提交，备攻及结算均复核门禁、范围和遮挡，由 GuardLife 扣共享 1 HP。

首次在圈外接近时，每个物理帧由 `TeguPack.claim_approach_plan()` 准许一只蜥重算，其余成员仍可沿已有路线步进。`WaypointRoutes.begin_cylinder_batch()` 在单次选路内按有向线段与守向回调复用相同圆柱的碰撞及守向检查。无视觉记忆时省去守向回调，该批图搜索利用到目标的距离下界控制遍历范围。批结束清空缓存，退避后回程、圈内贴近、攻击和逐帧实体碰撞沿原判断处理。

母体按 InputGateway 的正常请求，经 P08 扫掠提交接触。守护实例以开场同样的吻端拟合方式匹配当前母体比例，粗筛半径覆盖合法扫掠。按获准成员登记 P14 核心，母体可在允许的核心前停住前冲。命中后按实际目标送入 P11 受击协调器，合法贴合及松口沿用动作时钟。一次有效命中锁定死亡，贴合结束后确认首杀，另两只同帧切到撤离，出口搜索每物理帧交给一只。接触事件经 FeedbackManager 暴露。`member_killed(group_id, enemy_id, is_first)` 为后续计数留接口。群撤先尝试外向短水路，再由当前母体位置与可达远端定路。优先保留已有离母净距，必要时使用可达绕路。母体移动后复核路线。群撤成员连续在警戒圈外达到既有确认时长且步进后仍在圈外时，上报 `SAFE_RETREAT`。GuardAlarm 在最后一个来源解除时启动喘息并发布警报结束。蜥抵达出口后才注销实体，组名额持有到最后一个成员离场。

守护蜥加快直接视觉证据累积，仍须看见母体并达到确认阈值。个体退避与首次死亡后的群撤各用自己的 P10 转向和加减速倍率，退出状态还原。个体退避尚未对齐路线时，以朝向与路线、离敌方向的两个投影中较小的正值缩放前进量。Motor 仍扫掠地形并复核同伴净空。持续水平上限取母体持续速度乘守护比例，撤离请求再取场景覆盖与该上限中较小者。P10 短扑按同一上限分配每帧的水平轨迹预算，保留实际扫掠与命中判定。

个体先尝试较远的可达退避点，全部不通时再试近处，合并已扫掠的同向路段。群撤可合并经过水面与净空扫掠的路线，渐减大转角的前进量并保留末端减速。位移受阻时试脱岸或重选路。实体离场须实际到达路点、与当前母体相距至少 42 m、处于幼体圈外且满足连续圈外时长。

个体从退避转入改路时记录曾退避。后续改路、接近或攻击准备中，若本帧仍经原感知确认母体且处在母体可守方向，直接开始新一轮退避。感知视距和遮挡仍生效。首次遇敌、已开始的退避以及局部路线净空继续使用近距阻断判定。重开清除该个体的退避记录。

## O08 自主团聚

`OpeningSequence` 用 `OpeningAmbush.is_withdrawing` 在豹开始撤游后更新 `OpeningReunion`，直到团聚结算。先核对蜥已停用、原五只幼体可见且在湾内。以原掉队者和同伴的世界位置中点更新照料点。在离湾较远、收招后持续前进且实际水平位移朝豹并远离照料点时，累计追逐时间并提前调用一次 `Mother.begin_return`。松键、暂停、转向或停住时清零。未达到追逐条件则等待 `jaguar_exited_alive` 再走原返航路径，返航提示经 `FeedbackManager`。

母鳄在湾内进入照料半径时记录本轮会合，幼体朝母鳄靠拢。会合记录只用于跳过豹离场后的默认返航。豹撤游途中再次持续追逐仍会发出返航请求，每次返航结算时清除请求并要求操作回中。豹实际离场且母幼此刻仍在湾内范围才按当前票据提交一次 `mother_reunited`，使用已有完成事件打开下游碰撞。

返航适配器以独立开场既有分支、主水道和洞道初始化正式扫掠寻路，取水深并检查岸体。Main 的 `TerrainRoot` 加载及调试节点继续只由原关调用。Shift+9 复用护送停点布置幼体，从豹岸浅滩启动同一团聚逻辑。T 与模式中断沿用原动作处理，R 清除团聚状态并复位原幼体。

## O07 绕后与活体退场

`opening_ambush.gd` 从护送或 Shift+8 接管同一只开场豹。失视恢复后用 `JaguarPerception` 的实际体点射线更新确认，在开场场景中的两个观察点间搜索。回程洞的西口是观察位置，`MudBank` 的实体碰撞同时参与感知和攻击遮挡。

从真实入湾或 Shift+8 开始第 8 幕时，`OpeningSequence` 启动一次避难湾回望，同时沿原护送延伸曲线请求前进。以原跟随姿态为起点，朝回程洞西口和豹眼间的中点取景。根节点抵达原停点容差范围时停止引导并清除运动。回镜等到实际到位，Enter 将剩余演出排到到位时直接切回。重置清理两段流程。

跟随镜头恢复后，路口复用开场暂停渐暗和教学输入隔离。`InputGateway` 的新前进意向选择连续绕后引导，由实际停点接上既有曲线并在西口恢复普通前进。新侧向输入仍通过母体转向门槛解除暂停，交给原 Motor。

解除路口暂停后，`OpeningEscort.steer` 在第 8 幕放行原甩水意向，复用 `SplashEscape` 的前摇和冷却、`wet_at` 的水域检查及 `JaguarPerception` 的范围、角度和遮挡。有效干扰进入原失视分支，取消未结算扑咬。侧后咬合已结算后，水花仍可释放，豹继续按原路径撤离。

独立开场在岔口下游的 `DownstreamGate` 只包含静态碰撞体，复用实体障碍层。`OpeningAmbush` 成功取得上游路线并开始撤游时，`OpeningSequence` 同帧清空该层。撤游已发生的状态保留到重开，因此豹退出与团聚都沿用开放状态。直接跳到第 9 幕的排演仍在完成时开放。R 清除撤游记录并恢复碰撞层。

绕后路线以母体实际进入首个内侧路点范围为起点。豹以独立接近比例乘原潜行速度，沿 `Coast` 推进到避难湾。顶部实际挡住射线时记录东半段进洞，母体从西半段出洞后才开放 `Downstream` 的第一个湾外路点。驶往该停点时用原潜行速度。无窗口键盘回放在西口跟随镜头交回时检查豹的下游领先和视线。

`OpeningRefugeThreat` 在豹实际到湾后选择最近的在场幼体，沿用观察时长下限等待，用原水中扑咬、Resolver 和幼体警报结算。逐物理帧先核母体视觉确认，确认时取消尚未结算的幼体扑咬。`OpeningJaguarEncounter` 复用 `JaguarEncounter`、`JaguarMotion` 与 `JaguarSearch` 的追咬、冷却及失视规则，以原 Coast 路点、水域和碰撞扫掠提供可达路径。开场继续用水中扑咬和真实躯干接触。搜索超时恢复日常时，先重置本次幼体告警和等待，豹实际走回湾才开始新一轮。每轮警报独立去重，累计命中在跳幕或 R 后清空。实际离场清理警报。

生产 `CombatResolver` 先验证咬合提交，开场在接触当帧刷新视线，再复用 `JaguarStealthHealth.is_in_ambush_arc`。首个合格攻击 ID 提交一次 `jaguar_ambush_hit`。收招后，豹用现有可达路径接入上游侧 `Coast` 路点，以浮姿高度逐点逆行。实际碰撞步进抵达 `Coast` 首点的现有位置容差时，才提交一次 `jaguar_exited_alive`。R 清理两道开场结果。Main 继续使用原两次伏击、死亡与绕过判定。

## O06 甩水与护送

`opening_escort.gd` 在第 6 幕消费生产 SplashEscape 释放且开场豹 JaguarPerception 接受的同一击。水深采样加岸体射线排除水面下仍有底床的干岸。豹在视觉中断后回看甩水位置，重新确认仍需真实视线持续成立。确认致盲即启动护送，恢复追踪后幼体继续前进。

第 6 幕首次进入时，`OpeningSequence` 复用前几幕的暂停和暗层，暂时关闭键盘快捷键。`InputGateway` 在暂停中只采集一次新的甩水意向，交给第一个恢复的物理帧。首次甩水前摇期间只提交中立移动意向，并让输入网关观察已松开的操作，使命中后新按的 W 能被识别。解除暂停时清掉字幕，甩水成败及护送仍走原判定。

救援后归队的五只幼体沿 `Bay/Routes/Juveniles` 两侧交错自行前进，分别在湾内停点等候。护送正向意向直接朝曲线下游点制导，取原看前距离加水平离线距离作为沿线采样偏移，从当前位置边游边调整朝向。以 `Bay/Marks/Refuge` 的沿线投影作为护送期间的前进终点。步进及碰撞由生产 Motor 决定。豹重新确认母鳄后以潜行速度追赶，靠近实际躯干边缘时调用既有扑咬和受击反馈。母鳄和五只幼体全到湾内才提交 `all_juveniles_in_refuge`，将 `care_position` 切到湾内。R 复位队形和照料点。验收步骤见[试玩单](../../../docs/opening/PLAYTEST.md#o06-甩水与护送)。

护送过滤手动转向，保留生产攻击、快转和甩水意向。甩水再次命中时沿用原视觉干扰和冷却，取消豹尚未结算的扑咬。回程洞封闭体由现有开挖多边形和深度生成，护送期间采用泥岸碰撞层，换幕时解除。

照料交接时延续已在施加的前进意向。开场第 8 幕的接近段使用幼体曲线的运行时副本，末尾接到 `Bay/Marks/BypassEntrance`。母体躯干前角与碰撞余量决定停止提前量，用同一前进限速留出余量。幼体继续在湾内等候。此段由输入意向与生产 Motor、地形碰撞驱动，暂停咬合和手动转向，保留后退。几何和排演仍用原独立场景。

幼体的出发间隔和停点偏移从现有跟随间距和五个相对位置计算。左右摆动以实际路线进度推进，相位按队列错开。进湾前融去摆动并逐渐减速，仍按实体到达判定。

## O05 逐幕试玩

独立开场的 InputGateway 仅在调试运行处理 Shift+1–9。OpeningSequence 清理旧镜头、暂停、动作、反馈和动物状态后，使用新轮票据从所选幕开始。`opening_beat_preview.gd` 用白木、豹岸和湾内已有锚点建立试玩布置。第 1–7 幕可操作，第 8–9 幕提供排演位置。R 恢复正常开场。

## O05 另一岸反扑

`opening_counter.gd` 在蜥撤离、幼体归队、母鳄收招后等待快转。第 3 幕读取生产 MotherBurst 和实际母体姿态，完整半转且面向豹岸后进入第 4 幕，跟随视角连续。豹沿岸经过浅滩路点。母鳄有前进意向时由生产 Motor 朝豹接近，正向步长以双方较短的可达距离为上限。豹入水期间还预留最终入水点的距离。母鳄攻击保留原地扫掠，不前冲。

快转首轮提示复用场景树暂停与暗层。InputGateway 仅读取新的键盘 E 或双肩键边沿，下一正常物理帧交给生产 MotherBurst。转动过程中只给中立意向，快转撞停后回到调整站位提示。

第 4 幕常规遭遇无字幕。豹确认母鳄且双方到位时，导演开始先手窗口。窗口内只认母鳄实际开始的攻击，显示一次免伤字幕并等待攻击 Resolver 和动作时钟结束，随后清字幕并反击。超时路径直接反击。开场豹从首次视觉确认到本轮重置持续拒绝母鳄命中。前进、重试及调试排演状态在操作栏。

`opening_jaguar.gd` 使用新湾岸边锚点及 P09 模型。入水检查球体下缘与水面，触水后用 `swim`，停下用 `float_idle`，攻击用 `swim_bite`，让闭颌帧对齐现有 Resolver 的接触时点。攻击轨迹保留水平扫掠并锁定在浮水高度。JaguarPerception 的持续确认边沿送交 O03 事件表。碰撞、距离、扇形和遮挡仍可使咬击失败。CombatResolver 的每次攻击 ID 只由 JaguarMotherReceiver 接收一次。咬空后游回入水点，由新的接近意向和实际前进触发下一次攻击。

命中触发已有母鳄受击姿态与 FeedbackManager。浅水侧退由 MainMotherMotor 的生产包络扫掠提交世界位移。确认实际侧退、落点水深及豹动作恢复后才进入第 6 幕，重新接收玩家移动。Main 的豹 Actor、领地、关卡结果及两张旧地形场景仍沿用原接线。

## O04 白木救援

第一步为 `calibration_ready`。浅滩待机时维持正常跟随，四只幼体按场景站位面向母体。InputGateway 确认摄像头就绪时启动独立五秒计时器，中断、重校准或重开会清掉计时。就绪后从实时跟随视角推镜。四只幼体全段留在浅滩开场站位，推镜和交回时母鳄也保持开场位置。

`opening_sequence.gd` 从推镜时长减去蜥沿原路线的预计行进时间，再留一个物理帧，安排同一 Tween 的蜥出场回调。重开时原 Tween 和待执行回调一同取消。推镜期间顶部目标提示为空。跨入水点时，`opening_rescue.gd` 采样水底和水面以上的岸体，首次确认入水才提交 O03 危险事件。蜥抵达并面对幼体后，在同一物理帧切回跟随并暂停场景树。

两次教学共用场景树暂停、InputGateway 轮询及暗层。独立开场的界面层采用始终处理模式，摄像头预览的同级画布和 HTTP 请求继承调试界面的过程模式。切回后显示「低头以前进」，正向输入恢复场景并收起字幕。母鳄实际到位后显示「按下 L2 + R2 以攻击」。新的一次空格或双扳机意向被交给下一次正常物理帧并请求生产咬合。直到 Resolver 和动作时钟结束，仅传递攻击反馈所需的扳机松开状态。重开或离场清理渐变、遮罩、信号和暂停。

等待及推进 `tegu_approached` 时调用 InputGateway 的仅前进模式。正向意向制导朝向和速度，局部转向、避障和碰撞仍由生产 Motor 承担。停距叠加母鳄前缘、蜥展示包络与受击盒在接近方向的近边投影及预留空隙。减速范围内按剩余距离平方根限制前进意向。到停距并对准后送达 `tegu_approached`，暂停等待新的攻击意向。开场使用扫掠设置副本，吻端按展示倍率拟合。Resolver 的开场根节点粗筛覆盖该吻端及蜥盒。

`opening_tegu.gd` 重开时以新出生代绑定当前蜥的咬合区域。到位后才开放受击。结算读取生产 Resolver 的攻击 ID，并与蜥受理的同一次 ID 核对，错过可重试。真实命中后，幼体以配置游速游向会合点，与蜥的撤离并行。命中动作恢复后，OpeningSequence 只向生产控制循环提交暂停移动的意向，画面、界面和撤离照常处理。蜥实际到岸上出口且脱离原警报点的警戒范围时解除白木警报。幼体实际抵达的结果在撤离步骤之后提交，两项都满足后，跟随视角显示幼体群警报占位字幕。R 重置动物与接触注册，T 保留遭遇状态。命中仍检查扫掠和遮挡。检查与未验项见[试玩单](../../../docs/opening/PLAYTEST.md)。

## O03 独立开场

`opening_sequence.tscn` 继承新湾控制入口。`opening_flow.gd` 持有节拍，遭遇生产者提交行动结果。母体通过 `MainMotherBite.bind_actor` 使用新湾水面，`SplashEscape.setup` 使用新湾水深回调，跟随镜头显式配置母体与相机路径。InputGateway 提供键盘开始、R、T 和动作意向。反馈仍从 OpeningControls 经 FeedbackManager 发给 DualSenseAdapter。

结果生产者以对应的 `ticket()`（轮、幕、步骤）及唯一来源事件 ID 调用 `report(scope, kind, event_id, succeeded)`。流程校验票据、去重及期待结果，丢弃乱序。失败更新提示，切幕和镜头归还要求输入回中。救援幕内的步骤可衔接当前动作。R 清理镜头、动作、噪声与反馈，开始新轮。T 中断母鳄操作并校准。当前排演完成到第 5 幕。

| 幕 | 进入与提示 | 发送者 → 流程的实际结果（按序） | 重试与清理 |
|---|---|---|---|
| 1 掉队 | 豹岸浅滩跟随视角等校准 | 输入就绪 `calibration_ready` → 推近白木 → 蜥入水 `juvenile_danger_started` | 蜥游到位并面向幼体时交回跟随 |
| 2 救回 | 两次渐暗暂停分别等待前进和攻击 | 接近观察 `tegu_approached` → 本次蜥受理命中 `tegu_hit` 后开始并行归队和撤离 → 先提交 `tegu_withdrawn` 再提交 `juveniles_regrouped` | 收招后锁住母鳄位置和朝向。撤离与归队俱全才显示幼体群警报 |
| 3 第二个危险 | 跟随镜头暂停渐暗，只等 E 或 L1+R1 | 实际完成快转 `turn_completed_facing_jaguar` | 撞停可重试，转完沿用跟随视角 |
| 4 迎敌 | 豹沿岸入水，母鳄同时可前进 | 实际接近且双方均在攻击范围 `jaguar_approached` | 停距取双方可达范围的交集。允许前后、原地攻击、快转 |
| 5 正面受挫 | 看豹前兆，受击后等恢复 | 豹反扑实际命中 `jaguar_counter_hit` → 母体实际在浅水恢复 `mother_recovered_in_shallows` | 扑空重新接近；恢复后清掉旧动作 |
| 6 甩水 | 浅水里对豹甩水 | 豹接收器确认视觉干扰 `jaguar_sight_disrupted` | 干地、打偏、冷却可重试；水花释放本身未过关 |
| 7 护送 | 母幼各自入湾，先到者在湾里等候 | 护送观察据逐只抵达确认 `all_juveniles_in_refuge` | 仍缺一只则继续等待或回头；超窗由本幕玩法恢复干扰机会 |
| 8 绕后 | 走遮挡路线并观察朝向 | 感知与战斗确认合法命中 `jaguar_ambush_hit` → 活豹抵达退场路终点 `jaguar_exited_alive` | 暴露后退回遮挡重试；实际离场才解除威胁 |
| 9 团聚 | 松手等母鳄 | 返航观察确认幼体到齐、威胁解除且已团聚 `mother_reunited` | 已在照料范围可确认；完成只发一次 |

### O03 开场事件表

| 事件 | 发送者 | 发送时机 | 接收者 | 空缺替代 |
|---|---|---|---|---|
| 幼体危险开始 `danger_changed(active=true)` | O04 真实幼体危险观察，经 `OpeningSequence.report_juvenile_danger` | 蜥确认入水时捕获票据并生成稳定事件 ID | OpeningFlow、屏幕字母、位置水纹、可选短鸣和 FeedbackManager | 静音保留字母及水纹。观察者缺失时留在第一幕 |
| 幼体危险解除 `danger_changed(active=false)` | 同一危险观察者 | 同一威胁实际离开/解除，角色释放前送达 | 字母、水纹、短鸣与 FeedbackManager 清理相应线索；其他威胁仍可保留提示 | 缺解除事件时等待真实结果。离幕或重开清理残留 |
| 豹发现 `jaguar_discovered` | O05 豹的 `JaguarPerception.mother_confirmed` → `events.report_jaguar_sight` | 对该对象本轮首次持续视觉确认 | `jaguar_sight_changed` → 开场事件观察者 | 反扑等待实际视觉确认 |
| 豹失视 `jaguar_lost_sight` | `JaguarPerception.mother_lost` → 同一接口 | 上一次已确认，现因遮挡或干扰失去确认；携带最后所见位置 | 同一信号 → 后续失视 / 遮挡判定 | 继续等真实失视 |
| 豹重新确认 `jaguar_reconfirmed` | `JaguarPerception.mother_confirmed` → 同一接口 | 对同一对象曾失视，再次持续确认 | 同一信号 → 后续追踪 / 暴露判定 | 等待实际重新确认 |
| AI 声学线索 `OFFSPRING_WARNING` | 真实危险观察者显式提供玩法可听半径，由 OpeningSequence 转交 NoiseEmitter | 危险开始被受理且提供正的可听半径时单独发出 | `noise_emitted` → 未来豹听觉，按 `opening_ticket` 检查现轮现幕 | 当前可听半径缺省为 0。无 AI 线索时视觉感知仍可工作 |

危险事件携带 `ticket`、`id`、`juvenile`、`threat`、世界坐标 `position`、`active` 和文本字段 `label`。首次警报结算再分发反馈，避免切幕打断首次反馈；掉队至救回只携带已受理的危险状态。其他幕边界清理定位和短鸣，R 也清理重复 ID、触觉、噪声快照和感知状态。旧轮和旧幕事件直接拒绝，生产者保留观察时票据。视觉确认的有效状态可跨幕延续，每条投递仍须属于当前轮幕。

给 `OpeningSequence.juvenile_call` 指定正式 AudioStream 即可换音轨，留空则断开短鸣订阅。开场触觉只走 FeedbackManager → DualSenseAdapter。AI 声学线索有自己的 NoiseEmitter 事件，关联同一危险 ID，其通知所在的轮幕用于筛选。真实幼体危险来自 O04，豹视觉来自 O05。带替身的事件单测与真实场景回放分别运行。

## J11 当前接线（覆盖下方历史缺口）
GameLoop动态添加JaguarIntegration，不改main.tscn。Actor.guard_context()只读返回active/direct/position/state/search_end；semantic_event按确认边沿及状态变化转发jaguar_confirmed/chase/lost_target/search/splash/recovering/patrol。Integration消费这些语义接口，不修改Encounter状态或导航。nest_danger仅活豹中心进入A；真实确认、直接战斗或豹攻击范围内接触阻止新回归请求。搜索不等于幼体危险，也不计已放弃后的追杀。

无直接危险、弱敌已解除、未暂停且距离>return_distance时，强敌THREAT_FADING或此前直接威胁下降或持续外向追逐请求Mother.begin_return。追逐复用pursuit_alignment/pursuit_seconds，仅ROUTINE/INVESTIGATE且真实前进向豹、远离幼体；RETURN不计数。Director.report_jaguar_search_ended仅存诊断；report_mother_return_started只在THREAT_FADING进入RETURN，真实到达后report_mother_returned进入COMPLETE，均去重。之前的安全回归不制造强敌结果。R清计数/诊断/结果/注意/母体返回，不重复接线。

反馈边沿经FeedbackManager别名复用原profile；下降每fade_interval输出threat_fade，权重按dt/max(warning_interval,fade_interval)趋零；最终输出受优先级抑制时重试。47项定向与J10 32/J09 41/Main33/Feedback51均0失败；人工六项WAITING_TEST，完整路线/声音体感/硬件UNVERIFIED。Inspector无新增数值参数，34旧ID只增消费与历史，2公式PROPOSED。

## J10 当前接线（2026-11-16；覆盖下方旧Jaguar/cleared描述）
GameLoop将Actor.jaguar_killed接Director.report_jaguar_killed，将Actor.strong_encounter_bypassed接report_strong_encounter_bypassed；每帧在Jaguar感知/行为及母体Combat后评估Bypass。Director.strong_outcome首次锁定为strong_encounter_killed或strong_encounter_bypassed，SEARCH_ENCOUNTER进THREAT_FADING，之前合法击杀仅缓存，进入强敌阶段再消费；INTRO/LEARN和重复结果拒绝。旧report_strong_encounter_cleared仅在已有结果时接受，搜索超时不算完成。目标文字与F1区分存活绕过/死亡。R清结果；早期snapshot仍非世界存档，J11守护/返回/反馈未扩展。

J10 32项、J09 41及Main33回归零失败，import/Main12退出0。旧异步导演整套测试在600/6000渲染帧上限均未完成摘要，UNVERIFIED；新结果分支有J10定向覆盖。完整通行/守护/视觉/硬件UNVERIFIED，五项人工WAITING_TEST，详情Jaguar13当前交接及logs/agent_workflow/j10-summary.json。

- Document ID: PK-M04-12-X01-X02-IMPLEMENTATION
- 标题：主循环、导演与未接通守护技术
- 文档版本：1.0
- 设计状态：CONFLICT
- 实现状态：PARTIAL
- 权威状态：当前用户明确原则/源码事实/历史提案分列；不以实现代批准
- 证据来源：game_loop.gd；level_director.gd；objective_ui.gd；enemy生命周期
- 最后验证的 Git commit：296df9b2b67526bdf9a038cf0c8d9099790445b5
- 最后验证日期：2026-11-15（Asia/Hong_Kong）
- 相关模块：M04-12-X01-X02
- 状态对象：本系统当前原型的功能代码范围；三类文档一致，不以未验收代替代码缺口
- 验证状态：副本Main12帧启动；完整守护/胜败/通关UNVERIFIED

GameLoop组合角色/反馈/导演/噪声/战斗，管理交互state GUARD/ALERT/APPROACH/DISENGAGE/RETURN与弱敌结果缓存。LevelDirector独占关卡phase/目标，二者不是同一状态机。

Director生产路径：INTRO→LEARN→GUARD→WARNING→APPROACH→FIRST_RESOLVED→SEARCH_ENCOUNTER→THREAT_FADING→RETURN→COMPLETE（最后两阶段需实际请求/到达）；FAILED仍未实施。教学记录W/S/A/D/攻击bitmask、累计距离≥1.5、离巢≥3.2；FIRST_RESOLVED默认2.5s后请求强敌遭遇。

ObjectiveUI只订阅objective_changed，不推进阶段。Director.semantic_event送Feedback，search_encounter_requested送旧Jaguar，cleared回报推动THREAT_FADING。

幼体中心由两个静态Placeholder位置平均；没有幼体脚本/生命。Enemy准备扑幼体只发语义事件。GameLoop返回门控默认false；启用仍需确认解除及持续实际向逃敌追逐。

Director.snapshot/restore只保存早期阶段/教学统计；不保存敌人/位置/世界，也未接FileAccess。R reset_loop重置现有角色/流程；弱敌节点释放后从运行时PackedScene模板重建，保留原配置并重连一次。没有业务落盘、世界检查点、OutcomeManager或场景切换。

现有主流程的退场/重试都在同场景中完成。旧guardianship、ThreatManager、Outcome/Checkpoint类名属于建议，不能据文档图创建或调用不存在对象。

## G05 巡逻豹与撤离

### 给设计者

守在幼体旁时，按 M、Y 让豹从超过 36 米处巡来。B 显示 30 米感知圈、36 米刷新内界和本次抽到的位置。先看到豹转向幼体，再看它游进橙圈时幼体亮起橙边。最后一只引发警报的豹一游出橙圈，幼体橙边就熄灭。豹进入橙色巢区警戒圈后，从侧后咬中一次。看同一只豹立即游到 36 米之外，带伤继续巡逻。再次有效咬中时它会倒下。重开后在豹仍在橙圈外时从侧后咬中，跟看它游到西侧水口活着离场。豹倒下或离场后，等喘息结束可按 Y 再来一只。水中按 Q 可短暂打断追击。听到水声的豹会游到声音附近，接着边游边查。

### 给 Agent

`GuardJaguarEncounter` 每实例持有一个豹名额及遭遇起因。副本通过 `JaguarActor.guard_port` 采用 GuardMap 边界、原扫掠路线和 P09 Motor。母体确认、追击、失视搜索、甩水以及 J09 受伤和重新武装仍走原执行链。守护声音调查在最终路段以实际水平位置进入巡逻接近半径时接续邻点。`JaguarMotion.search_points` 和 `JaguarRoutine.request_stalk` 接收可选路径查询，守护调查传入限制在线索邻域的 Territory 查询，实体 Motor 继续逐步扫掠。扑幼体的准备和碰撞结算分别复核许可、实际接触与同一接收器。母体遭遇的接收器在 CombatResolver 提交期间委托 GuardLife，统一扣血和去重。

试玩菜单 Y 与按钮都经 `GuardJaguarEncounter.request_spawn()`。当前预演允许且活豹名额为空时，在下一物理帧尝试合法远点。两条补位路径都以整张水面为取样范围，核对距离、水域净空和本地首段水路。B 预览复用本次候选，生成时重新验证。豹先沿本地路线游开，随后用现有路线器寻找通往幼体所在水域的路，进圈仍受警报和喘息限制。同一只活豹退远后保留名额。开局由 `GuardEncounterClock.bind()` 给原名额安排首豹，按 `first_spawn_seconds` 加一次统一的随机增量。首刷按普通远点校验，进圈仍受警报和喘息限制。死亡和活体离图从处置事件起，以对应基础间隔加一次额外抽样算补位截止。自动补位到点再核对警报、喘息和刷点，暂时受阻沿用原截止。Y 成功填补时消费该名额的自动刷豹截止。重开为原名额重抽首刷等待。J/K/U 仍启动旧警报预演。

`GuardSortie.observe_motion` 以实际水平位移和偏航变化判断停稳。在 `GuardAlarm.frame_resolved` 后以 `query_patrol` 查询，记录结果当刻的位置，并通过 `sense_result` 将位置送到 `FeedbackManager.guard_sense_location_reported(world_position)`。该信号可供以后制作声音和触觉。试玩文字以记录位置计算相对方位。幼体在警报中或被豹追踪、输入中断及 `sensing_disabled` 均阻断新查询。

`GuardEncounterClock` 在相同帧末读取实时群中心。离巢首帧和仍在外的普通离巢帧都可复核警报门禁及同一实体是否仍在巡逻。母体实际水平步进与从该步起点指向记录豹位的水平向量夹角须不超过 `sortie_half_angle_degrees`。跨界首帧还须增加离幼体群中心的距离。普通离巢时新感知到的豹可以通过后续步进锁定，静止只记录方位。回巢或豹失效时清除。移动沿 InputGateway 与母体局部避让。

首次选中留守、出击离巢或普通离巢时各自记录单调时间与一笔随机额外等待。同一情境重新选中时沿用原截止点。刷新和 UI 只读当前选择，仍须复核警报、喘息、单组名额与刷点。刷点重试间隔也经过切换保留。整组成功入场后清本轮记录，已刷蜥后的同次离巢保持已用名额，直至有效重置事件。

`GuardJaguarEncounter.sortie_succeeded` 在确认出击目标撤至安全区、活体离图或死亡时发出。第一口有效命中触发撤退时记录出击归因，即使母体先回巢，稍后确认撤离仍算出击成功。`GuardEncounterClock` 收到 `GuardAlarm.alarm_ended` 后挂起重置，每次仲裁结束按 `respite_remaining()` 检查到期。等待期间仍保留旧记录，若母体从内跨外的实际水平步进首次判为 `AWAY`，则提前清空三种记录并从帧末情境重新计时。提前结算会消费本次待重置。等待期间收到的出击成功并入本次重置。豹补位与喘息继续各自计时。公式见参数注册表。

J09 有效首击当帧按豹的位置相对橙圈判定 `SAFE_RETREAT` 或 `LEFT_MAP`。清除首击驻留，受伤展示可随撤离播放。实际完成后以 `disposition_changed(actor, disposition)` 报告。守护豹提交水路移动时，P09 水中 Motor 可沿路径先移开再完成受阻转身。巡逻、追击、失视搜索和撤离统一读取浮力平衡高度的净空，实体碰撞和移动许可照常复核。圈内首击后，豹实际游到距实时幼体群严格超过 36 m 才恢复原巡逻，保留受伤记录。水中撤离优先按实际游泳高度检查水下净空。活体离场先沿既有巡逻水道绕过遮挡，再到出口。J09 击杀单报 `DEAD`。撤游时依旧复核重新接近和侧后伏击。验证见 [试玩单](../../../docs/guard_loop/PLAYTEST.md)。

## G07 过度追逐与自主回归

### 给设计者

咬倒第一只蜥后，挑一只撤游的蜥持续追。也可以重开后咬伤一只豹，追着它游。留意母鳄是否掉头游回幼体，以及靠近后血量和感知何时恢复。再试中途停住或从旁边游过，比较两次回来的表现。

### 给 Agent

`GuardPursuit` 读取蜥群首杀后的 FLEE 成员、仍在场的守护撤退豹、InputGateway 的前进意向及母体移动后真实水平位移。达线只接受一次请求。守护根节点取消在途攻击和甩水，调用 `Mother.begin_return` 并在物理帧更新实时群中心。Mother Motor 在群中心移出既有路径到达余量时重新规划。确认路径不可达后释放移动给玩家，禁用期限继续。RETURN 期间移动导航优先，禁止新攻击与甩水。

禁用期限从请求时刻开始，读取同一守护时钟。禁疗同时覆盖 `heal` 和 `restore_for_reunion`。GuardSortie 暂停主动感知查询并清空旧方位，解禁后走原静止、警报和真实巡逻豹检查。返航开始以 `FeedbackManager.report_guard_event(&"forced_return", &"guard")` 发送语义事件供订阅。场景重载清除连续计时、期限、导航和旧位置信息。

## G08 越界次数与额外美洲豹

### 给设计者

追咬撤游的泰加蜥和逃豹会分别更新菜单计数。每累计三次，留意幼体附近新来的豹，场上最多五只。蜥警报在响时，新豹会等到解除。几只豹同时威胁幼体时，驱退其中一只后继续看幼体的橙边。按 R 重开可重新感知远处巡逻豹。

### 给 Agent

`GuardPursuit.begin_attack` 在输入意向被受理时保存攻击编号及在撤实体。蜥在接触提交前复核 FLEE，群组只消费首杀之后已合格的首次确认死亡。豹由 `JaguarActor.receive_attack` 委托独立名额的 `receive_ambush`，以接触前撤退和原 `JaguarStealthHealth` 接收结果计每次攻击至多一分。

首次越界结束现有出击记忆，禁用 GuardSortie 感知和 GuardAlarm 当前及后续喘息，经 FeedbackManager 发 `pursuit_limit_reached`。每完整达到一次临界间隔增加一个名额，总量含原名额最多五个。额外名额由 GuardJaguarEncounter 复用同一场景配置独立实例化，普通补位逐名额运行。所有待近刷名额在 `frame_resolved` 后按原警报许可逐个尝试，按当刻群中心核对近刷点及在场同伴净空。各豹独立接收感知、噪声、甩水和命中，警报仲裁按同种有效来源实例追踪。重载场景清除累计、越界和额外名额。见 [验收](../../../docs/guard_loop/PLAYTEST.md)。
