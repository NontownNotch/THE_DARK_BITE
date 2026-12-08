# 敌人、感知与短距离战斗

## 给设计者 · 守护副本

从平静守护开始，可以引导母鳄游动、咬击和甩水。每次从青色刷新带的水面随机选出场点，一组三只泰加蜥尽量从不同方向来，离幼体群大于 24 米、小于 30 米。它们使用主场景调好的身形、陆行、游水和短扑动作。第一只蜥游进半径 16 米的橙色警戒圈时，五只幼体才缩身并亮起橙边，触发弱警报。美洲豹从整张图中距幼体群超过 36 米的可游水域抽选出场位置，并从当地水路开始巡游。巡逻豹进入 30 米内才察觉幼体并转向。它进入幼体周围的橙色警戒圈后，幼体才亮橙边并触发强警报。幼体向已盯上母鳄的豹游去，橙圈触及豹时也会亮橙边，豹继续追母鳄。最后一只引发警报的豹一出橙圈，幼体橙边就会熄灭。同一时刻只响一种，两者同时逼近暂由豹优先。最后一个引发警报的危险解除后，弱警报喘息 8 秒、强警报喘息 15 秒，期间两种危险都不能再次逼近。

幼体平时缓慢移动。遇险便在附近聚成一小团，在群中央的一小片水面各自转身和短游，每只都亮起隔岸可见的橙色轮廓。位于母鳄正前方的泰加蜥确认看见她后，就中断接近或备攻并转身，沿通畅水路持续游向更远的藏身处，有遮挡时绕行。途中或到藏身处后再看清迎面追来的母鳄，同一只会另找地方躲。母鳄游开后，它会转身换路靠近幼体，再被发现时还能掉头躲开。位于母鳄背后的同伴仍可接近。到幼体身边前，它先减速、停顿，咬中才扣幼体群一格。同一只蜥的两次短扑至少相隔 4 秒。母鳄离幼体群中心超过 8 米时，再多等 5 秒。母鳄一次有效咬中击杀一只，首只确认死亡后，另外两只加快转向，优先朝远离母鳄的方向游，有遮挡时绕开再继续。群撤速度高于母鳄的持续速度。个体退避仍低于母鳄的持续速度。最后一只发出警报的蜥确认撤到圈外时，幼体橙边消失。蜥继续游到离母鳄至少 42 米的远处才离场，距离留待试玩。强警报时，美洲豹已经盯上幼体。它游到幼体身边至少停六秒才开始扑咬。母鳄离幼体群中心超过 8 米时，停顿延长五秒。让它看见母鳄可以引开它。母鳄躲到遮挡后，豹会立即往她最后露面的位置追，到那里再搜索。听到动静后，它游向声音位置，在周围可达的地方边游边查。搜索和后续线索调查优先于接近幼体。豹到了平时会恢复巡逻的时候，若还在幼体附近并能接近，就重新转向幼体。若幼体游出咬距或隔开了，豹得重新停足六秒。豹在橙色巢区警戒圈内第一次被咬中，会立即逃到 36 米外，带伤恢复巡逻。第二次有效咬中会倒下。豹首次在橙圈外被咬中，会游到出口活着离开。两条撤离路线上的目标速度均高于母鳄的持续速度。脱险后与幼体会合可恢复生命，持续追杀撤退者则可能被迫返航，甚至引来第二只豹。[守护流程与待选口径](../../../docs/guard_loop/PLAN.md) · [人工试玩单](../../../docs/guard_loop/PLAYTEST.md)

开局 30–45 秒，第一只巡逻豹会从远处水面出现。蜥在报警时它先在外围游。豹带伤游远再巡逻时保留原来那只。豹倒下或活着离图后，随机等 45–60 秒自动来一只。警报和喘息可以推迟自动出场。试玩菜单里，有空位时按 Y 可在远处补一只。每累计三次追杀增加一只豹，最多五只。新增的豹从已可察觉幼体的水域出现，蜥仍在报警时会等到解除。每只豹各自观察、听声和受伤，幼体仍被其中一只威胁时会保持橙边。

开场和守护副本的母鳄咬击随动作使用加宽的吻端扫掠。左右各覆盖 2.45 米，吻端前方增加 0.65 米的接触余量，也覆盖转向时的吻端回收。命中继续检查正面朝向、地形遮挡和受击条件。

### 给 Agent · 范围

G03 由副本 GuardAlarm 收口警报和喘息。G04 蜥群与原试玩来源经相同进圈许可和撤离结算，母体的吻端扫掠、P11 受击与松口按本场实体结算。G05 以同一豹实例贯穿巡逻、幼体进圈、母体遭遇和撤离。步进后以橙圈半径和幼体实时群中心逐只判定强警报，已登记豹越到圈外即解除该来源。首击去向按豹命中时相对橙圈的位置选定。圈内受击的同一只豹撤到 36 m 外后恢复巡逻，第二次合格命中沿用 J09 死亡。G06 同一在场巡逻豹可以成为停稳查询的结果，原名额在开局启动一次首刷时钟，死亡和活体离图各起独立补位时钟。G08 允许撤退豹按既有伏击和重新接近条件受击。每个豹名额独立维护演员及补位时钟，以 GuardAlarm 按来源维持同种警报。设定与相依关系见制作单和守护实现说明。

## O07 开场绕后与活体撤出

豹在甩水干扰消退后，于湾外的洞口和浅水间搜索。母鳄可以从回程洞口看它朝哪边。被确认后退回实心泥岸后，等豹移开视线再探出。正面、被确认、仍在失视或隔岸时出手都不能击退它。

开场第一次合格侧后咬中后，豹沿主水道游过浅滩，活着往上游撤走。抵达上游水路终点才解除威胁。重复攻击不会再触发这次撤离。[绕后试玩](../../../docs/opening/PLAYTEST.md#o07-绕后与活体退场)

母鳄绕行时，豹沿西侧主水道朝避难湾的幼体群推进。母鳄从西口出洞后，豹继续向下游游到空气墙前，面向水道下游。母鳄可沿同一条水道从背后靠近。

豹到达避难湾时，靠得最近的幼体发出警报。豹盯住它，短暂停留后扑咬。豹确认看见母鳄时会取消尚未命中的幼体扑咬，按正式遭遇逻辑追击，收招后能再次扑咬。母鳄脱离视野后，豹搜索最后看见她的位置。重新看清便恢复追击，搜不到就回湾，重新等待并攻击幼体。母鳄可利用泥岸遮挡，从侧后重新接近。

## O06 开场甩水

母鳄在真实水域对准豹的眼前甩水。水花掠过远处、打偏或被岸挡住时，可见水花，豹仍保持视觉。眼前被水扫中时，豹偏头，短暂失去视觉追踪。玩家可趁它偏头撤走。若打偏，可在浅水等下一次甩水。[甩水试玩](../../../docs/opening/PLAYTEST.md#o06-甩水与护送)

护送期间，豹重新确认母鳄后会缓慢追赶，够得到她的躯干时就扑咬。母鳄可攻击、快转或再次甩水。水花真正命中后，豹暂时再次失视，尚未命中的扑咬随之中止。幼体继续向湾内游。

## P 系列设计｜两种威胁，一套咬击

- **泰加蜥（P10、P14）**。它会沿水路换入口试探巢穴，靠近后先警戒，再短扑。持续施压会迫使它撤离，受阻时可改走其他出口。实际抵达出口并离开威胁范围才算撤离。母鳄有效咬中也可解除威胁。主关卡蜥的接近更积极，撤离更快。
- **美洲豹（P09、P12、P14）**。陆上可扑咬，水面会划水前探咬击。母鳄需要从侧后、视线未确认时伏击；第二次要先脱离豹视线和近战范围，再重新接近。正面、隔墙和水花干扰期间的攻击无法积累伏击进度。也可以避开豹并沿安全路线撤出，豹会活着留在领地。
- **咬击与遮挡（P06、P08、P11、P14）**。母鳄可咬蜥和豹，豹只攻击母鳄。P08 实验版从动作开始到结束检查嘴经过的范围，给正前方少量余量。主关卡沿用原命中规则和关卡结果，确认命中后才有贴嘴、松软和自动松口。近身撞到合规目标时，前冲可被挡停，闭颌和收势继续。每口至多结算一次，墙体能挡住攻击。持续含咬、拖拽、争夺和翻滚已移出玩法范围。

在咬合实验场可分别对照三组陆地和水面配对。主关卡重点复核 E 区蜥的接近与撤退、F 区豹的扑咬及伏击机会，以及贴嘴到松口的连贯性。场景自动验收已通过，画面与整局手感待人工验收。

独立浅湾的操作入口可练习咬合和甩水。白木救援里，蜥短走入水后游到掉队幼体面前等玩家。母鳄朝蜥接近，在吻端留出空隙的咬合位停住。实际突咬接触后，蜥沿来路退上岸，掉队幼体同时游回原浅滩。接近和撤离的水段各缩时一半。蜥退离白木且幼体到队后，母鳄先快转，随后揭示豹。

另一岸的豹会在跟随镜头里走入浅水。触水后开始划水，到位时浮在水面。它看清母鳄，等双方进入攻击范围，先留一次出手机会。它发现母鳄后，她的咬合无法造成伤害。豹在她收招后或窗口超时后沿水面前探咬击。玩家后退时，豹咬空会游回原处。母鳄挨咬后侧退浅水并恢复行动。幼体留在远处浅滩。[开场试玩单](../../../docs/opening/PLAYTEST.md)

[遭遇与主关卡接入记录](../../../docs/TDB_ANIMAL_SYSTEM_PLAN/STATUS.md) · [六组咬合复现](../../../docs/TDB_ANIMAL_SYSTEM_PLAN/WINDOWS_ACCEPTANCE.md)

## P12 咬合伤害（2026-11-19）

主关卡可选用美洲豹 P09 骨架。豹仍按既有感知、原路线许可、两次合格伏击及合法绕过规则参与遭遇。豹确认咬到母鳄时，母鳄按来袭方向播放受击反馈。

主关卡启用物理水面和骨架时，确认咬击会触发短暂贴嘴与自动松口。母鳄入水尚未浮稳时可缓存一次咬击，浮稳后出招。P13 启用时，豹和蜥的死亡动作结束后由限位物理骨接管。

母鳄前冲碰到合规目标的躯干核心时会停住，闭颌、恢复和松口继续按原攻击时钟播放。命中仍须通过朝向、遮挡和受击资格检查。

新增第 6 组水面配对。美洲豹贴着水面前冲，咬住面向它的母鳄，受理后沿原游泳咬击动作松口。鳄鱼短时贴嘴并松软摆动，恢复后继续浮游。美洲豹仍只攻击鳄鱼。

母鳄的咬合可接触蜥和豹，豹的扑咬只接触鳄鱼。豹的伏击要经过侧后、未确认、非视觉干扰和重新接近检查。墙后接触无效。受理后才按攻击时钟进入短时贴嘴和松软骨姿，随后自动松口。母鳄被扑咬后保持原生命和关卡结果。弱敌真实撤离与死亡、豹绕过与死亡分别记录，搜索结束只更新诊断。

## P11 咬合反馈（2026-11-18）

近身贴碰撞箱时，合规攻击目标可以挡停前冲，但闭颌与恢复继续沿原攻击钟推进。豹的起扑预检排除合规目标的身体，墙面、其他实体和落地支撑仍参加预检；实际 Motor 继续与目标相撞。命中仍由嘴域、朝向和遮挡判定。

母鳄可咬泰加蜥和美洲豹，美洲豹只咬鳄鱼。攻击沿用原动作和命中结算。确认命中后，目标短暂失去主动移动，按闭颌时钟松软下垂，并在嘴部净空且距离够近时随嘴短暂贴合。动作自动松口，受击双方重置、死亡、切换、失焦或介质失效即结束反馈。P11 取消可操作的持续含咬、拖拽、争夺、挣脱和翻滚。

## P10 泰加蜥实验（2026-11-18）

在原地图水道中，相邻方向接近且距离较短的路点可一起用于转向，避免浮游惯性让蜥蜴绕回每个采样点。终点仍按原精度验实际抵达。靠近巢穴后先警戒，再用同一短扑曲线驱动水面划水和闭颌；伤害由 Resolver 根据实际路径结算。原路线许可、警戒时长和退出条件继续沿用。

原 AI 继续比较巢穴入口、观察守护压力并决定是否撤离。独立实验的 AI 只提交朝向和移动意向，实体经 Motor 加减速和整身碰撞后反馈真实到达。FLEE 可展示奔跑，只有到达出口并连续身处巢穴威胁区外，才提交原退出结果。准备扑幼体用警戒姿势，原事件仍只表达威胁，短扑的实验靶命中由 Resolver 结算。一次动作只提交一次结果，隔墙、死亡和重置关掉查询。

## P09 豹扑击与原 AI 实验（2026-11-18）

关卡版实验可用键盘移动母体，观察新豹模型在原领地规则下确认、追踪和失视搜索。母体的有效伏击驱动豹的硬直和受伤动画，重置同时清理两侧状态。扑击的撞墙、挥空与一次命中在动作实验场单独复现。

独立豹入口使用原确认/搜索/潜行接口，保留原AI参数和禁水许可。新扑击由共享结算器消费整段实际运动的嘴域，沿用单目标、一次结果、normal兼容载荷及World遮挡；预检查失败不分配攻击ID，途中撞墙、死亡、重置均关闭查询/位移。嘴偏移来自v3牙齿中心与现有身体中心的差，其他P08嘴域阈值不另调；不将实验靶诊断计数当母体HP或关卡结果。人工敌人观感和硬件仍待验。

## P08.4 继续收紧前侧后命中（2026-11-18）

按用户继续缩小前方、侧方、后方的要求：前方辅助距离2.2→1.9米，总角110→90°（左右各45°），嘴域半径0.55→0.4米，关联高度容差同步±0.4米。此外增加嘴后容差0.25米：扇区和球形扫掠都按各采样嘴位检查目标Area中心的纵向投影，超过嘴后0.25米拒绝；这样根中心起算的扇区不会继续覆盖嘴后大段区域。原靶体尺寸、整个P06动作及实际经过路径保持。

86/86定向通过，含40°区内辅助/隔墙、75°角外、嘴后0.125米可中而0.4米即使球域重叠也拒绝，以及低帧水面弧线。新嘴后参数为稳定ID，具体数值PROPOSED、正式UNKNOWN；视觉/手感/设备UNVERIFIED。下方P08.3及更旧数值为历史。

## 历史 P08.3 轻微收窄

按用户“略微减少前方与侧方”要求，当前辅助前方距离2.4→2.2米、总角120→110°（左右各55°），嘴域半径0.6→0.55米，三项约缩8.3%。高度容差复用嘴域半径，因此同步为±0.55米。仍覆盖整个P06动作及实际运动嘴域、保留角度容错/遮挡/单口单目标；不改变动作、靶体或时长。82/82定向通过，含50°辅助命中、隔墙和低帧弧线；手感/视觉UNVERIFIED，具体数值仍PROPOSED。下方P08.2较大数值为历史。

## 历史 P08.2 全动作宽容命中

命中不再限定一次impact或严格嘴部重叠。从P06动作开始到动作结束持续检测，包含蓄力、咬合/跃起和恢复段；找到首个合法目标立即结算一次，整段未中才在结束时发一次miss。每口仍只有一个目标、结果与主要反馈，重置/中断立即关闭查询。

当前提案：嘴域扫掠半径0.16→0.6米；沿角色实际运动路径扫掠，同时叠加前方2.4米、总角120°（左右各60°）的辅助扇区。辅助区域使用注册受击Area中心及嘴部高度±0.6米容差；目标不必严格碰到嘴。Resolver仍保留原距离上限，并沿真实目标方向及嘴部路径检查World遮挡，不允许隔墙或背后吸附。原靶半径0.16米独立保留，扩大的是攻击容差。

Motor只读提供本tick实际执行的路径节点；低帧跃起检查弧线节点，不能用首尾直线丢掉中间经过的范围。嘴部代理仍不是逐骨精确碰撞。82/82新定向与旧Combat25/25通过；包含55°容错/75°拒绝、早期与恢复段、动作结束、低帧弧线目标和辅助区真实方向遮挡。具体数值为PROPOSED、正式UNKNOWN；视觉/手感/设备待人工。Inspector仍使用CombatAdapter.settings，P06动作和统一档位保持。

以下P08.1动作统一规则仍适用，旧单impact说明由本次全动作窗口替代。

用户裁定所有攻击复用P06更新动作且不分强弱。独立入口 `scenes/tests/animal_bite_lab.tscn`：空格启动陆地蓄力突咬，SurfaceSwim按钮切换后同一空格启动水面跃起攻击；原bite_snap旁路与Shift分档已移除。动作阶段、根位移和取消规则使用原P06 AttackProfile。橙红靶含两个Area，触及多个受击区只接收一次。WASD接近/远离，TAB换母体，R重置。

实验嘴部仍是根局部逻辑球形代理；旋转细分、平移扫掠与初始重叠先收集候选，Resolver再按路径/稳定ID提交一个合法目标。P08时序由P06阶段直接映射，在active_start采样一次impact，不启用连续伤害。统一载荷grade=normal，强度复用既有strong_strength数值来源；这个旧字段名仅兼容内部参数，不提供强攻击选项。动画、Motor与Resolver使用同一attack_id和物理delta，受阻取消同步关闭接触。

场景只模拟结果/噪声/反馈计数，没有实体输出或正式HP。55/55定向及旧Combat25/25通过，含原强弱输入归一、实际P06陆地完整位移、水面动作选择、时序及取消。靶点高度由地面顶面+角色半高+嘴部偏移推导，避免角色落地后脱离初始悬空靶。画面、真实嘴部贴合和设备 **UNVERIFIED**。Inspector嘴代理仍在CombatAdapter.settings；攻击从角色profile.attack_profile读取，既有资源数值与正式批准状态保持。

## 既有关卡规则

J11当前：J08/J09/J10已由用户在tracker标PASS。豹确认/追击/失锁/搜索/水花/恢复/巡逻发语义反馈；搜索母体不等于幼体危险，只有活豹实际进入A才触发巢穴入侵提示。防御及仍在搜索不算放弃后的追杀；日常/调查中持续外向追逐才触发既有守护边界。下降后的安全回归复用原母体能力，不修改豹行为/母体运动/地形。47项整合通过，六项人工WAITING_TEST；J12未开始，完整遍历/硬件UNVERIFIED。接口与公式见flow系统。

2026-11-16 改键修复：原F8会触发编辑器停止运行，现用H（定向检查项目现有绑定未占用）；按钮与文档同步。改键17项/Input126均0失败，import/Main12退出0；旧16项/47感知为前序结果。本次真实编辑器操作UNVERIFIED；命令logs/agent_workflow/noise-key-h-commands.log。

- Document ID: PK-M08-11-DESIGN
- 标题：敌人、感知与短距离战斗
- 文档版本：1.2
- 设计状态：UNKNOWN
- 实现状态：IMPLEMENTED（Jaguar J01–J09已接入；tracker J06–J08用户PASS，J09人工WAITING_TEST）
- 权威状态：当前用户明确原则/源码事实/历史提案分列；不以实现代批准
- 证据来源：enemy/tegu_approach、jaguar_actor场景/脚本、Routine/Perception/Investigate/Encounter/Search、noise/combat；Jaguar当前交接与运行证据
- 最后核对的 Git commit：2c563d30d15916aed95ba79c4ebd8de76e4e6dc5 + 未提交的J01–J07/关卡接入/F4修复；296df9b为历史数值调查基线
- 最后核对日期：2026-11-16（J08定向运行证据另记；不重写旧采样为本轮实测）
- 相关模块：M08–11、M17、M20–24；Routine/Utility另见territory系统
- 状态对象：当前生产原型行为、历史实现与尚未实现能力分别说明；实现事实不等于正式设计批准
- 验证状态：已有Main集成33项、Search27项、母体Combat25项及旧Actor44项通过记录；F4输入回归6项通过。J07/关卡接入人工WAITING_TEST，整局遍历/视觉/硬件UNVERIFIED

这些系统让威胁对“看见母体”和“听见水声”作出不同反应，而非永远知道玩家的位置。玩家可以接近、威慑、利用遮挡脱离；守护目标不等于必须杀光敌人。具体遭遇规则是当前实现，历史批准记录不足。

调试游戏中可按H或点击屏幕“H: 移动噪声开/关”切换主角移动发声，方便隔离测试背后接近；键盘和MediaPipe移动共用此开关。默认发声，R恢复发声；静音只阻止新的移动NoiseEvent，原声音时钟继续、旧线索仍有效、视觉仍正常。攻击和水花继续发声，不更改普通声音半径/阈值/传播公式，也不关闭环境音效或触觉。仅debug build开放操作；发布版无按钮、H无效。16项定向、输入126/感知47回归0失败，import/Main12退出0；按键和按钮真实显示/摄像头/硬件体验UNVERIFIED。

## 弱敌泰加蜥

主关卡的泰加蜥更快接近幼体，持续有效威慑后更早撤离。撤离卡住会尝试其他可达出口。撤离速度以母鳄最大持续移动速度为上限。

主关卡可试用 P10 骨架和运动。原遭遇仍决定接近、换入口、发出幼体预警和有效撤离。水面短扑在原警报倒计时后触发。受到母鳄有效攻击时先播放受击和死亡，再移除并提交弱敌死亡结果。

泰加蜥从岸边活动并尝试接近幼体。它发现母体会躲避、重新考虑入口；一次绕开不表示已经放弃。持续有效靠近、阻断或近距离威慑可使它放弃；它实际走到退出点并在幼体危险范围外停留约3秒，才算非杀伤解除。也可以有效攻击杀死它。

扑向幼体前有准备窗口，玩家可以干预；最后扑咬当前只是警报事件，没有幼体血量或失败后果。这是未完成边界，不能把“看见警报”描述为已实现完整幼体安全系统。

## 当前生产美洲豹（J01–J07）

F5主关卡由GameLoop动态创建`scenes/level01/jaguar_actor.tscn`，已组合领地数据、记忆/Utility目标选择、日常活动、感知、调查、遭遇与搜索。无更高优先级线索时，美洲豹自主选择可达的领地活动目标，在移动、休息、观察、嗅闻和水边检查之间切换；不会固定沿同一组waypoint循环。INTRO/LEARN沿用关卡现有暂停规则。

声音只提供发生时的位置与不确定线索，进入INVESTIGATE；母体移动不会拖动旧声源位置。真实连续视觉确认后才进入STALK_MOTHER/CHASE。听觉不能确认母体，也不能替换最后视觉快照；声音事件与感知使用同一单调时钟，环境传播不重复计算。

守护副本失视当帧前往最后真实目击位置，保留可达路线上的原行进速度。未命中的攻击取消，冷却可随移动继续。采用正数失视阈值的关卡在阈值和攻击恢复结束后开始搜索。搜索冻结末次真实视觉位置及时间，先前往该位置，再检查有限的可达搜索点。点位优先来自附近观察/搜索锚点及导航邻点，逐段验证许可、巢穴排除与碰撞，点间停顿并检查方向，不读取隐藏母体的实时transform。搜索期限包含接近过程；路径不可达、受阻或过长时，实际检查点数可能减少。

搜索中重新连续视觉确认会恢复追击；新有效声音可转入调查，但保留视觉证据的独立含义。总时限到达后降低视觉警觉，由Utility重新选择领地活动；不固定返岸、不把搜索失败当作击杀、绕过或遭遇完成。J09死亡使用`KILLED`结束搜索；J10成功绕过保留自然搜索生命周期，无需强制结束搜索。

美洲豹攻击有固定方向的原地前摇，结算检查距离、扇形、实体遮挡及攻击ID，只结算一次；失视或路径失效取消待命中但保留恢复。MotherReceiver跟随真实母体姿态，处理受击去重及保护窗口，将接受事件交给现有FeedbackManager；没有母体生命扣减。母体现有Space/L2+R2攻击经同一CombatResolver进入Jaguar的J09专属接收器。

## J09：两次伏击（已实现，六项人工WAITING_TEST）

只有豹尚未确认母体、距离/母体攻击朝向/真实障碍/冷却均有效，且母体在豹侧后扇形内、豹不在受伤硬直或死亡时，才算伏击。首击显示1/2，原地受伤约1.2秒，打断豹待结算攻击但保留冷却；随后搜索受击时的冻结接触位置。接触是可靠的事件线索，不伪造视觉确认，也不沿隐藏母体实时坐标搜索。若硬直结束已有真实连续视觉确认，则恢复正常追击。

首击提高搜索观察频率：默认每个点的检查停留由1秒乘0.5变成0.5秒，听觉/视觉阈值保持。第二击前必须在非水花失明/恢复期间，真实失去视线且离开母体近战范围，再从侧后方接近；仅原地连按或水花致盲不能重置机会。不要求回到巡逻，SEARCH期间也可完成第二击。正面普通攻击不计数、不致死，继续产生原有攻击水声。

第二次有效伏击显示2/2，进入DEAD，停止感知/移动/攻击并只发送一次`jaguar_killed`。R重开恢复0/2、警觉倍率、搜索及活动，攻击ID保持单调以拒绝旧事件。J10把死亡语义接入现有强敌阶段推进；完整J11守护/反馈仍未实施。侧后完整扇形180°、搜索倍率0.5是实现提案；正式设计值仍UNKNOWN，人工平衡未批准。可调项见下方生成数值视图。

## J10：存活绕过（已实现，五项人工WAITING_TEST）

玩家可不攻击美洲豹，进入北部D/E/F后，经已有B/C通路抵达G庇护或A巢穴完成遭遇。抵达时必须真正离开所有北部遭遇体积，不在豹的真实视野或确认状态，不处于直接追击/攻击、失视容错、硬直或水花干扰/恢复，并远于当前追击距离与豹攻击距离的较大值（默认严格大于12m）。检查母体中心点，重叠区逐个检查，不凭区域优先级判断安全。边界、位置和距离继续使用原场景/参数，没有移动灰盒或新建通路；这是实现提案，完整路线与平衡待人工验证。

出生就在安全区、只退到B/C、躲开一次攻击或等搜索超时都不算绕过。满足后一次发送`strong_encounter_bypassed`，豹仍活着，保留自主搜索/领地行为；SEARCH可在母体实际安全撤离后完成遭遇，然后自然恢复日常。Director把绕过与两次伏击死亡分别记录为bypassed/killed，两者任一推进现有THREAT_FADING。先击杀再进入强敌阶段也会消费合法死亡结果；R清路线证据和结果。此处不代表完整守护、胜败或返回段已实现。

R重开清理旧视觉/声音证据、搜索、攻击阶段和受击保护，回到原F出生位置并重新建立领地活动；不重复连接信号，攻击ID和声音时钟保持单调。生产领地调试层不消费F4，全图键由CameraRig处理；独立领地实验台仍可使用自己的调试键。

## 历史实现与未完成边界

状态切换的导航检查使用等价空间索引；一次同步领地重选可共享本次许可与图边检查结果，调用返回即清空，不跨帧沿用。Jaguar路径搜索使用不改变最短图成本的A*顺序，母体保持原Dijkstra顺序；实际移动仍逐步扫掠。该修复不调整速度、时限、警觉阈值或导航许可，也不改变上面的行为循环。性能计时和等价性证据见`parameters/evidence/jaguar_navigation_runtime.json`及`logs/agent_workflow/jaguar-hitch-summary.json`；headless计时不等于实际画面帧率验收。

`scripts/behavior/jaguar.gd`的旧版“返岸即解除遭遇、母体命中使其退缩”已退出生产入口，仅由显式旧Actor测试保留。下方旧Jaguar参数及早期`Main/Jaguar`采样是历史证据，不能当作当前生产Actor的配置或行为。

J08 水花、J09 两次伏击、J10 绕过和 J11 守护返航衔接均已接入主关卡。J06 至 J09 的原有验收以任务表为准。P14 的完整遭遇和返航体验仍待人工验收。

玩家可以按 Q 或在摄像头模式快速左右摇头请求 J08 水花。两个操作使用相同的水域、前摇和冷却规则。

## 攻击怎样发生

Space或双扳机请求攻击后有前摇，真正生效时按当前距离、正前方范围和实体遮挡判断。攻击不会隔墙命中，也不会因为同一次动作连续帧重复伤害。挥空仍会制造可听水声。

~~~mermaid
flowchart LR
  R["自主领地活动"] --> I["调查声音快照"]
  N["有效水声线索"] --> I
  V["真实视线证据"] --> C["确认母体"]
  I --> C
  R --> C
  C --> P["潜伏/追击及单次攻击"]
  P --> L["失视后冻结位置和时间"]
  L --> S["前往最后已知位置及有限搜索"]
  S -->|重新连续确认| C
  S -->|新有效声音| I
  S -->|超时降警觉| R
~~~

图中进入C始终需要真实连续视觉确认，声音本身不构成确认。行为接口与更新顺序见[IMPLEMENTATION.md](IMPLEMENTATION.md)；参数以以下注册表生成视图为准，完整验收及限制见[当前交接](../../../docs/level01/jaguar_ai/13_HANDOFF_TEMPLATE.md)。

<!-- PARAMETER_REGISTRY_GENERATED_BEGIN -->
## 数值档案（单一注册表生成）

整理日期：2026-11-16；历史调查基线296df9b（采样2026-11-15）。后续增量的实际commit、源码哈希、采样日期与验证范围以注册表及COVERAGE_AND_VALIDATION为准，不把调查基线当作所有条目的当前版本。

当前生产Jaguar已组合J01–J10；J10复用原D/E/F→A/G体积和max(追击距离,豹攻击半径)作安全脱离判定，存活绕过与两次伏击死亡分别推进THREAT_FADING，五项人工WAITING_TEST。搜索失败不等于遭遇完成，豹可继续自然搜索/领地行为。J11最小守护/反馈/自主回归已接入，六项人工WAITING_TEST，母体无HP系统。下方旧Jaguar及早期Main采样为历史；母体CombatResolver与JaguarAttack的实例覆盖须分别查看，新增公式PROPOSED不代替正式批准。

本节仅由[PARAMETERS.json](../../parameters/PARAMETERS.json)生成，禁止在这里另改一份数值。完整27项以上字段（类型、最小/最大、步长、场景节点、行号、依赖、历史、来源、备注）均按Parameter ID查注册表。正式设计值UNKNOWN表示没有独立批准证据；实现值不能自行升级为正式值。

实现状态VERIFIED仅覆盖条目明确记录的验证范围。运行时列汇集不同日期、对象和范围的证据，既有历史隔离INTRO/J01数据，也有后续Jaguar实验台及真实Main组合的隔离检查；必须结合每条runtime_effective_value的context、node、source与scope读取，不能混成单一当前值，也不代表整局动态流程、视觉或硬件通过。OVERRIDDEN表示某些实例有覆盖，须按上下文读，不能全局替换。

### 怎样读表

类别：A玩法，C战斗，E敌人与AI，G移动物理，H场景碰撞动画，I界面/视觉与感官表现，J技术配置，K调试。位置、索引、协议号与文件统计不是通用平衡旋钮。范围如来自export_range只约束Inspector编辑提示，代码另有clamp时才是运行限制。

### 类别 C

| ID／名称／用途 | 默认 → 当前实现 | 运行时有效值 | 单位／范围 | 增大／减小 | 设计／实现状态 |
|---|---|---|---|---|---|
| <a id="par-encounters-combat_resolver-active_seconds"></a>**PAR-ENCOUNTERS-COMBAT_RESOLVER-ACTIVE_SECONDS**<br>攻击生效阶段时长<br>配置攻击生效阶段时长；适用对象与分支见来源、使用条件和关联公式。 | 0.18 → 0.18 | O05 开场豹反扑=0; Main/CombatResolver=0.18; J06_ISOLATED_REAL_TERRAIN_NOT_MAIN=0.0; MAIN_COMPOSED_J01_J07_REAL_TERRAIN_KEYBOARD_NO_HARDWARE=0.0; O02 独立浅湾键盘定向=0.2 | s<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-encounters-combat_resolver-arc_degrees"></a>**PAR-ENCOUNTERS-COMBAT_RESOLVER-ARC_DEGREES**<br>攻击正面扇形总角度<br>配置攻击正面扇形总角度；适用对象与分支见来源、使用条件和关联公式。 | 90.0 → 90.0 | Main/CombatResolver=90.0; J06_ISOLATED_REAL_TERRAIN_NOT_MAIN=90.0; MAIN_COMPOSED_J01_J07_REAL_TERRAIN_KEYBOARD_NO_HARDWARE=90.0 | degree<br>1.0…179.0 | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-encounters-combat_resolver-attack_cooldown"></a>**PAR-ENCOUNTERS-COMBAT_RESOLVER-ATTACK_COOLDOWN**<br>攻击冷却<br>配置攻击冷却；适用对象与分支见来源、使用条件和关联公式。 | 0.8 → 0.8 | O05 开场豹反扑=1.1; Main/CombatResolver=0.8; J06_ISOLATED_REAL_TERRAIN_NOT_MAIN=2.7; MAIN_COMPOSED_J01_J07_REAL_TERRAIN_KEYBOARD_NO_HARDWARE=2.7; O02 独立浅湾键盘定向=0.8 | UNKNOWN<br>UNKNOWN | ↑相应动作/更新更迟或更少；与其他阶段总时长同时约束。<br>↓更早/更频繁；不保证能绕过其他冷却或释放门槛。 | UNKNOWN / VERIFIED |
| <a id="par-encounters-combat_resolver-attack_radius"></a>**PAR-ENCOUNTERS-COMBAT_RESOLVER-ATTACK_RADIUS**<br>攻击有效距离<br>配置攻击有效距离；适用对象与分支见来源、使用条件和关联公式。 | 2.8 → 2.8 | O05 开场豹反扑=2.8; Main/CombatResolver=2.8; J06_ISOLATED_REAL_TERRAIN_NOT_MAIN=2.5; MAIN_COMPOSED_J01_J07_REAL_TERRAIN_KEYBOARD_NO_HARDWARE=2.5; O04 独立开场=4.8463; G04_GUARD_SWIM_SEED37=5.13886; O23 开场和守护副本母鳄=5.79651701450348 | m（按当前世界坐标约定）<br>UNKNOWN | ↑扩大对应查询/到达/影响范围；不同用途对难度可能相反，按公式判断。<br>↓缩小对应范围；可能改变识别、退出证明或可达性。 | UNKNOWN / VERIFIED |
| <a id="par-encounters-combat_resolver-recovery_seconds"></a>**PAR-ENCOUNTERS-COMBAT_RESOLVER-RECOVERY_SECONDS**<br>攻击恢复阶段时长<br>配置攻击恢复阶段时长；适用对象与分支见来源、使用条件和关联公式。 | 0.45 → 0.45 | O05 开场豹反扑=0.45; Main/CombatResolver=0.45; J06_ISOLATED_REAL_TERRAIN_NOT_MAIN=2.0; MAIN_COMPOSED_J01_J07_REAL_TERRAIN_KEYBOARD_NO_HARDWARE=2.0; O02 独立浅湾键盘定向=0.6 | s<br>UNKNOWN | ↑相应动作/更新更迟或更少；与其他阶段总时长同时约束。<br>↓更早/更频繁；不保证能绕过其他冷却或释放门槛。 | UNKNOWN / VERIFIED |
| <a id="par-encounters-combat_resolver-strong_strength"></a>**PAR-ENCOUNTERS-COMBAT_RESOLVER-STRONG_STRENGTH**<br>强攻击语义强度<br>配置强攻击语义强度；适用对象与分支见来源、使用条件和关联公式。 | 1.0 → 1.0 | Main/CombatResolver=1.0; J06_ISOLATED_REAL_TERRAIN_NOT_MAIN=1.0; MAIN_COMPOSED_J01_J07_REAL_TERRAIN_KEYBOARD_NO_HARDWARE=1.0 | 无量纲（含比例/权重/门槛，非全部0–1）<br>0.0…1.0 | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-encounters-combat_resolver-weak_strength"></a>**PAR-ENCOUNTERS-COMBAT_RESOLVER-WEAK_STRENGTH**<br>弱攻击语义强度<br>配置弱攻击语义强度；适用对象与分支见来源、使用条件和关联公式。 | 0.5 → 0.5 | Main/CombatResolver=0.5; MAIN_COMPOSED_J01_J07_REAL_TERRAIN_KEYBOARD_NO_HARDWARE=0.5 | 无量纲（含比例/权重/门槛，非全部0–1）<br>0.0…1.0 | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-encounters-combat_resolver-windup_seconds"></a>**PAR-ENCOUNTERS-COMBAT_RESOLVER-WINDUP_SECONDS**<br>攻击前摇<br>配置攻击前摇；适用对象与分支见来源、使用条件和关联公式。 | 0.15 → 0.15 | O05 开场豹反扑=0.65; Main/CombatResolver=0.15; J06_ISOLATED_REAL_TERRAIN_NOT_MAIN=0.7; MAIN_COMPOSED_J01_J07_REAL_TERRAIN_KEYBOARD_NO_HARDWARE=0.7; O02 独立浅湾键盘定向=0.3 | s<br>UNKNOWN | ↑相应动作/更新更迟或更少；与其他阶段总时长同时约束。<br>↓更早/更频繁；不保证能绕过其他冷却或释放门槛。 | UNKNOWN / VERIFIED |
| <a id="par-encounters-enemy-attack_prepare_seconds"></a>**PAR-ENCOUNTERS-ENEMY-ATTACK_PREPARE_SECONDS**<br>扑向幼体准备窗口<br>配置扑向幼体准备窗口；适用对象与分支见来源、使用条件和关联公式。 | 2.0 → 2.0 | Main/EnemyPlaceholder=2.0 | s<br>0.5…10.0 | ↑相应动作/更新更迟或更少；与其他阶段总时长同时约束。<br>↓更早/更频繁；不保证能绕过其他冷却或释放门槛。 | UNKNOWN / VERIFIED |
| <a id="par-encounters-enemy-hit_react_seconds"></a>**PAR-ENCOUNTERS-ENEMY-HIT_REACT_SECONDS**<br>弱敌受击后移除等待<br>配置弱敌受击后移除等待；适用对象与分支见来源、使用条件和关联公式。 | 0.18 → 0.18 | Main/EnemyPlaceholder=0.18 | s<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-encounters-jaguar-attack_cooldown"></a>**PAR-ENCOUNTERS-JAGUAR-ATTACK_COOLDOWN**<br>攻击冷却<br>配置攻击冷却；适用对象与分支见来源、使用条件和关联公式。 | 2.5 → 2.5 | Main/Jaguar=2.5 | UNKNOWN<br>UNKNOWN | ↑相应动作/更新更迟或更少；与其他阶段总时长同时约束。<br>↓更早/更频繁；不保证能绕过其他冷却或释放门槛。 | UNKNOWN / VERIFIED |
| <a id="par-encounters-jaguar-attack_range"></a>**PAR-ENCOUNTERS-JAGUAR-ATTACK_RANGE**<br>旧美洲豹接触攻击距离<br>配置旧美洲豹接触攻击距离；适用对象与分支见来源、使用条件和关联公式。 | 2.0 → 2.0 | Main/Jaguar=2.0 | UNKNOWN<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-encounters-jaguar-attack_windup"></a>**PAR-ENCOUNTERS-JAGUAR-ATTACK_WINDUP**<br>旧美洲豹攻击前摇<br>配置旧美洲豹攻击前摇；适用对象与分支见来源、使用条件和关联公式。 | 0.7 → 0.7 | Main/Jaguar=0.7 | UNKNOWN<br>UNKNOWN | ↑相应动作/更新更迟或更少；与其他阶段总时长同时约束。<br>↓更早/更频繁；不保证能绕过其他冷却或释放门槛。 | UNKNOWN / VERIFIED |
| <a id="par-encounters-noise_emitter-attack_interval"></a>**PAR-ENCOUNTERS-NOISE_EMITTER-ATTACK_INTERVAL**<br>攻击水声发送间隔<br>配置攻击水声发送间隔；适用对象与分支见来源、使用条件和关联公式。 | 0.8 → 0.8 | Main/NoiseEmitter=0.0 | s<br>UNKNOWN | ↑相应动作/更新更迟或更少；与其他阶段总时长同时约束。<br>↓更早/更频繁；不保证能绕过其他冷却或释放门槛。 | UNKNOWN / OVERRIDDEN |
| <a id="par-encounters-noise_emitter-attack_radius"></a>**PAR-ENCOUNTERS-NOISE_EMITTER-ATTACK_RADIUS**<br>攻击有效距离<br>配置攻击有效距离；适用对象与分支见来源、使用条件和关联公式。 | 12.0 → 12.0 | Main/NoiseEmitter=12.0 | m（按当前世界坐标约定）<br>UNKNOWN | ↑扩大对应查询/到达/影响范围；不同用途对难度可能相反，按公式判断。<br>↓缩小对应范围；可能改变识别、退出证明或可达性。 | UNKNOWN / VERIFIED |

### 类别 E

| ID／名称／用途 | 默认 → 当前实现 | 运行时有效值 | 单位／范围 | 增大／减小 | 设计／实现状态 |
|---|---|---|---|---|---|
| <a id="par-encounters-enemy-abandon_pressure_seconds"></a>**PAR-ENCOUNTERS-ENEMY-ABANDON_PRESSURE_SECONDS**<br>放弃巢穴目标所需压力时间<br>配置放弃巢穴目标所需压力时间；适用对象与分支见来源、使用条件和关联公式。 | 3.0 → 3.0 | Main/EnemyPlaceholder=3.0 | s<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-encounters-enemy-approach_block_radius"></a>**PAR-ENCOUNTERS-ENEMY-APPROACH_BLOCK_RADIUS**<br>接近路线最低避让半径<br>配置接近路线最低避让半径；适用对象与分支见来源、使用条件和关联公式。 | 3.0 → 3.0 | Main/EnemyPlaceholder=3.0 | m（按当前世界坐标约定）<br>0.1…10.0 | ↑扩大对应查询/到达/影响范围；不同用途对难度可能相反，按公式判断。<br>↓缩小对应范围；可能改变识别、退出证明或可达性。 | UNKNOWN / VERIFIED |
| <a id="par-encounters-enemy-approach_caution_distance"></a>**PAR-ENCOUNTERS-ENEMY-APPROACH_CAUTION_DISTANCE**<br>接近路线风险影响距离<br>配置接近路线风险影响距离；适用对象与分支见来源、使用条件和关联公式。 | 12.0 → 12.0 | Main/EnemyPlaceholder=12.0 | m（按当前世界坐标约定）<br>1.0…30.0 | ↑扩大对应查询/到达/影响范围；不同用途对难度可能相反，按公式判断。<br>↓缩小对应范围；可能改变识别、退出证明或可达性。 | UNKNOWN / VERIFIED |
| <a id="par-encounters-enemy-approach_exposure_weight"></a>**PAR-ENCOUNTERS-ENEMY-APPROACH_EXPOSURE_WEIGHT**<br>路线暴露惩罚权重<br>配置路线暴露惩罚权重；适用对象与分支见来源、使用条件和关联公式。 | 0.4 → 0.4 | Main/EnemyPlaceholder=0.4 | 无量纲（含比例/权重/门槛，非全部0–1）<br>0.0…10.0 | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-encounters-enemy-approach_failure_memory_seconds"></a>**PAR-ENCOUNTERS-ENEMY-APPROACH_FAILURE_MEMORY_SECONDS**<br>失败入口记忆时间<br>配置失败入口记忆时间；适用对象与分支见来源、使用条件和关联公式。 | 90.0 → 90.0 | Main/EnemyPlaceholder=90.0 | s<br>5.0…180.0 | ↑信息/阶段保留更久，通常更难及时脱离；仍有分支门控。<br>↓更早忘记/结束；可能降低持续压力。 | UNKNOWN / VERIFIED |
| <a id="par-encounters-enemy-approach_failure_penalty"></a>**PAR-ENCOUNTERS-ENEMY-APPROACH_FAILURE_PENALTY**<br>重复失败入口惩罚<br>配置重复失败入口惩罚；适用对象与分支见来源、使用条件和关联公式。 | 20.0 → 20.0 | Main/EnemyPlaceholder=20.0 | UNKNOWN<br>0.0…100.0 | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-encounters-enemy-approach_failure_reset_distance"></a>**PAR-ENCOUNTERS-ENEMY-APPROACH_FAILURE_RESET_DISTANCE**<br>母体移动清除失败记忆距离<br>配置母体移动清除失败记忆距离；适用对象与分支见来源、使用条件和关联公式。 | 3.0 → 3.0 | Main/EnemyPlaceholder=3.0 | m（按当前世界坐标约定）<br>0.5…10.0 | ↑扩大对应查询/到达/影响范围；不同用途对难度可能相反，按公式判断。<br>↓缩小对应范围；可能改变识别、退出证明或可达性。 | UNKNOWN / VERIFIED |
| <a id="par-encounters-enemy-approach_replan_seconds"></a>**PAR-ENCOUNTERS-ENEMY-APPROACH_REPLAN_SECONDS**<br>接近路径重规划间隔<br>配置接近路径重规划间隔；适用对象与分支见来源、使用条件和关联公式。 | 1.0 → 1.0 | Main/EnemyPlaceholder=1.0 | s<br>0.1…10.0 | ↑相应动作/更新更迟或更少；与其他阶段总时长同时约束。<br>↓更早/更频繁；不保证能绕过其他冷却或释放门槛。 | UNKNOWN / VERIFIED |
| <a id="par-encounters-enemy-approach_risk_weight"></a>**PAR-ENCOUNTERS-ENEMY-APPROACH_RISK_WEIGHT**<br>靠近母体的路线风险权重<br>配置靠近母体的路线风险权重；适用对象与分支见来源、使用条件和关联公式。 | 2.0 → 2.0 | Main/EnemyPlaceholder=2.0 | 无量纲（含比例/权重/门槛，非全部0–1）<br>0.0…10.0 | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-encounters-enemy-approach_safety_margin"></a>**PAR-ENCOUNTERS-ENEMY-APPROACH_SAFETY_MARGIN**<br>守卫区额外安全边距<br>配置守卫区额外安全边距；适用对象与分支见来源、使用条件和关联公式。 | 0.5 → 0.5 | Main/EnemyPlaceholder=0.5 | UNKNOWN<br>0.1…5.0 | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-encounters-enemy-approach_sample_distance"></a>**PAR-ENCOUNTERS-ENEMY-APPROACH_SAMPLE_DISTANCE**<br>路线风险采样间距<br>配置路线风险采样间距；适用对象与分支见来源、使用条件和关联公式。 | 1.0 → 1.0 | Main/EnemyPlaceholder=1.0 | m（按当前世界坐标约定）<br>0.1…5.0 | ↑扩大对应查询/到达/影响范围；不同用途对难度可能相反，按公式判断。<br>↓缩小对应范围；可能改变识别、退出证明或可达性。 | UNKNOWN / VERIFIED |
| <a id="par-encounters-enemy-approach_speed"></a>**PAR-ENCOUNTERS-ENEMY-APPROACH_SPEED**<br>弱敌接近幼体速度<br>配置弱敌接近幼体速度；适用对象与分支见来源、使用条件和关联公式。 | 3.0 → 3.0 | Main/EnemyPlaceholder=3.0 | m/s<br>UNKNOWN | ↑相应速度/变化率/幅度更高；须区分控制输入、角色速度和反馈幅度。<br>↓相应变化更慢/更弱；实际结果还受限幅、状态、碰撞约束。 | UNKNOWN / VERIFIED |
| <a id="par-encounters-enemy-approach_switch_cost"></a>**PAR-ENCOUNTERS-ENEMY-APPROACH_SWITCH_COST**<br>换入口额外成本<br>配置换入口额外成本；适用对象与分支见来源、使用条件和关联公式。 | 2.0 → 2.0 | Main/EnemyPlaceholder=2.0 | UNKNOWN<br>0.0…10.0 | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-encounters-enemy-cover_score_multiplier"></a>**PAR-ENCOUNTERS-ENEMY-COVER_SCORE_MULTIPLIER**<br>弱敌避让掩体奖励倍数<br>避让候选有遮挡时额外加evade_distance的2倍 | 2.0 → 2.0 | UNVERIFIED | 无量纲<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / IMPLEMENTED |
| <a id="par-encounters-enemy-effective_block_distance"></a>**PAR-ENCOUNTERS-ENEMY-EFFECTIVE_BLOCK_DISTANCE**<br>有效守卫阻断距离<br>配置有效守卫阻断距离；适用对象与分支见来源、使用条件和关联公式。 | 5.0 → 5.0 | Main/EnemyPlaceholder=5.0 | m（按当前世界坐标约定）<br>UNKNOWN | ↑扩大对应查询/到达/影响范围；不同用途对难度可能相反，按公式判断。<br>↓缩小对应范围；可能改变识别、退出证明或可达性。 | UNKNOWN / VERIFIED |
| <a id="par-encounters-enemy-evade_distance"></a>**PAR-ENCOUNTERS-ENEMY-EVADE_DISTANCE**<br>弱敌避让目标距离<br>配置弱敌避让目标距离；适用对象与分支见来源、使用条件和关联公式。 | 8.0 → 8.0 | Main/EnemyPlaceholder=8.0 | m（按当前世界坐标约定）<br>UNKNOWN | ↑扩大对应查询/到达/影响范围；不同用途对难度可能相反，按公式判断。<br>↓缩小对应范围；可能改变识别、退出证明或可达性。 | UNKNOWN / VERIFIED |
| <a id="par-encounters-enemy-evade_replan_seconds"></a>**PAR-ENCOUNTERS-ENEMY-EVADE_REPLAN_SECONDS**<br>避让重规划间隔<br>配置避让重规划间隔；适用对象与分支见来源、使用条件和关联公式。 | 1.0 → 1.0 | Main/EnemyPlaceholder=1.0 | s<br>0.1…10.0 | ↑相应动作/更新更迟或更少；与其他阶段总时长同时约束。<br>↓更早/更频繁；不保证能绕过其他冷却或释放门槛。 | UNKNOWN / VERIFIED |
| <a id="par-encounters-enemy-evade_sample_distance"></a>**PAR-ENCOUNTERS-ENEMY-EVADE_SAMPLE_DISTANCE**<br>弱敌避让采样距离<br>配置弱敌避让采样距离；适用对象与分支见来源、使用条件和关联公式。 | 1.0 → 1.0 | Main/EnemyPlaceholder=1.0 | m（按当前世界坐标约定）<br>UNKNOWN | ↑扩大对应查询/到达/影响范围；不同用途对难度可能相反，按公式判断。<br>↓缩小对应范围；可能改变识别、退出证明或可达性。 | UNKNOWN / VERIFIED |
| <a id="par-encounters-enemy-evade_threat_move_distance"></a>**PAR-ENCOUNTERS-ENEMY-EVADE_THREAT_MOVE_DISTANCE**<br>威胁移动触发避让重规划距离<br>配置威胁移动触发避让重规划距离；适用对象与分支见来源、使用条件和关联公式。 | 1.0 → 1.0 | Main/EnemyPlaceholder=1.0 | m（按当前世界坐标约定）<br>0.1…10.0 | ↑扩大对应查询/到达/影响范围；不同用途对难度可能相反，按公式判断。<br>↓缩小对应范围；可能改变识别、退出证明或可达性。 | UNKNOWN / VERIFIED |
| <a id="par-encounters-enemy-fade_seconds"></a>**PAR-ENCOUNTERS-ENEMY-FADE_SECONDS**<br>旧威胁淡出时长<br>配置旧威胁淡出时长；适用对象与分支见来源、使用条件和关联公式。 | 1.5 → 1.5 | Main/EnemyPlaceholder=1.5 | s<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / PARTIAL |
| <a id="par-encounters-enemy-flee_speed"></a>**PAR-ENCOUNTERS-ENEMY-FLEE_SPEED**<br>弱敌撤离速度<br>配置弱敌撤离速度；适用对象与分支见来源、使用条件和关联公式。 | 4.0 → 4.0 | Main/EnemyPlaceholder=4.0 | m/s<br>UNKNOWN | ↑相应速度/变化率/幅度更高；须区分控制输入、角色速度和反馈幅度。<br>↓相应变化更慢/更弱；实际结果还受限幅、状态、碰撞约束。 | UNKNOWN / VERIFIED |
| <a id="par-encounters-enemy-max_approach_attempts"></a>**PAR-ENCOUNTERS-ENEMY-MAX_APPROACH_ATTEMPTS**<br>弱敌实际接近尝试上限<br>配置弱敌实际接近尝试上限；适用对象与分支见来源、使用条件和关联公式。 | 3 → 3 | Main/EnemyPlaceholder=3 | 计数<br>1…10 | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-encounters-enemy-max_blocked_attempts"></a>**PAR-ENCOUNTERS-ENEMY-MAX_BLOCKED_ATTEMPTS**<br>阻断次数上限<br>配置阻断次数上限；适用对象与分支见来源、使用条件和关联公式。 | 3 → 3 | Main/EnemyPlaceholder=3 | 计数<br>1…10 | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-encounters-enemy-movement_alignment_degrees"></a>**PAR-ENCOUNTERS-ENEMY-MOVEMENT_ALIGNMENT_DEGREES**<br>敌人允许起步的朝向误差<br>配置敌人允许起步的朝向误差；适用对象与分支见来源、使用条件和关联公式。 | 15.0 → 15.0 | Main/EnemyPlaceholder=15.0 | degree<br>1.0…45.0 | ↑抬高对应比较门槛；进入/退出和大于/小于判定不能混同。<br>↓降低比较门槛，可能更易触发或更难退出；详见源码条件。 | UNKNOWN / VERIFIED |
| <a id="par-encounters-enemy-movement_turn_degrees_per_second"></a>**PAR-ENCOUNTERS-ENEMY-MOVEMENT_TURN_DEGREES_PER_SECOND**<br>敌人移动转向速度<br>配置敌人移动转向速度；适用对象与分支见来源、使用条件和关联公式。 | 180.0 → 180.0 | Main/EnemyPlaceholder=180.0 | degree/s<br>1.0…360.0 | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-encounters-enemy-nest_danger_radius"></a>**PAR-ENCOUNTERS-ENEMY-NEST_DANGER_RADIUS**<br>幼体危险圈半径<br>配置并显示幼体危险圈半径。G04 用于蜥进圈警报与群撤，G05 用于豹逐只进出圈的强警报和首击去向。 O17 第八幕整群警报复用同一半径。 | 16.0 → 16.0 | Main/EnemyPlaceholder=16; G04 main_guard.tscn 真实入场成员与橙圈=16; G05 main_guard.tscn 真实豹进出橙圈=16; O17 opening_sequence.tscn 第八幕整群警报=16 | m（按当前世界坐标约定）<br>UNKNOWN | ↑扩大对应查询/到达/影响范围；不同用途对难度可能相反，按公式判断。<br>↓缩小对应范围；可能改变识别、退出证明或可达性。 | UNKNOWN / VERIFIED |
| <a id="par-encounters-enemy-offspring_stop_radius"></a>**PAR-ENCOUNTERS-ENEMY-OFFSPRING_STOP_RADIUS**<br>弱敌距巢停止接近半径<br>配置弱敌距巢停止接近半径；适用对象与分支见来源、使用条件和关联公式。 | 3.2 → 3.2 | Main/EnemyPlaceholder=3.2 | m（按当前世界坐标约定）<br>UNKNOWN | ↑扩大对应查询/到达/影响范围；不同用途对难度可能相反，按公式判断。<br>↓缩小对应范围；可能改变识别、退出证明或可达性。 | UNKNOWN / VERIFIED |
| <a id="par-encounters-enemy-pause_seconds"></a>**PAR-ENCOUNTERS-ENEMY-PAUSE_SECONDS**<br>巡游停顿时间<br>配置巡游停顿时间；适用对象与分支见来源、使用条件和关联公式。 | 0.5 → 0.5 | Main/EnemyPlaceholder=0.5 | s<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-encounters-enemy-pressure_memory_seconds"></a>**PAR-ENCOUNTERS-ENEMY-PRESSURE_MEMORY_SECONDS**<br>压力证据保留时间<br>配置压力证据保留时间；适用对象与分支见来源、使用条件和关联公式。 | 1.0 → 1.0 | Main/EnemyPlaceholder=1.0 | s<br>UNKNOWN | ↑信息/阶段保留更久，通常更难及时脱离；仍有分支门控。<br>↓更早忘记/结束；可能降低持续压力。 | UNKNOWN / VERIFIED |
| <a id="par-encounters-enemy-pressure_motion_distance"></a>**PAR-ENCOUNTERS-ENEMY-PRESSURE_MOTION_DISTANCE**<br>有效逼近位移门槛<br>配置有效逼近位移门槛；适用对象与分支见来源、使用条件和关联公式。 | 0.15 → 0.15 | Main/EnemyPlaceholder=0.15 | m（按当前世界坐标约定）<br>UNKNOWN | ↑扩大对应查询/到达/影响范围；不同用途对难度可能相反，按公式判断。<br>↓缩小对应范围；可能改变识别、退出证明或可达性。 | UNKNOWN / VERIFIED |
| <a id="par-encounters-enemy-reposition_seconds"></a>**PAR-ENCOUNTERS-ENEMY-REPOSITION_SECONDS**<br>弱敌重新考虑接近等待<br>配置弱敌重新考虑接近等待；适用对象与分支见来源、使用条件和关联公式。 | 1.5 → 1.5 | Main/EnemyPlaceholder=1.5 | s<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-encounters-enemy-resolved_seconds"></a>**PAR-ENCOUNTERS-ENEMY-RESOLVED_SECONDS**<br>危险圈外确认撤离时间<br>配置危险圈外确认撤离时间；适用对象与分支见来源、使用条件和关联公式。 | 3.0 → 3.0 | Main/EnemyPlaceholder=3.0 | s<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-encounters-enemy-risk_memory_seconds"></a>**PAR-ENCOUNTERS-ENEMY-RISK_MEMORY_SECONDS**<br>弱敌风险记忆时间<br>配置弱敌风险记忆时间；适用对象与分支见来源、使用条件和关联公式。 | 2.0 → 2.0 | Main/EnemyPlaceholder=2.0 | s<br>UNKNOWN | ↑信息/阶段保留更久，通常更难及时脱离；仍有分支门控。<br>↓更早忘记/结束；可能降低持续压力。 | UNKNOWN / VERIFIED |
| <a id="par-encounters-enemy-suspicious_seconds"></a>**PAR-ENCOUNTERS-ENEMY-SUSPICIOUS_SECONDS**<br>弱敌疑虑等待时间<br>配置弱敌疑虑等待时间；适用对象与分支见来源、使用条件和关联公式。 | 1.2 → 1.2 | Main/EnemyPlaceholder=1.2 | s<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-encounters-enemy-travel_score_penalty"></a>**PAR-ENCOUNTERS-ENEMY-TRAVEL_SCORE_PENALTY**<br>弱敌避让路程成本权重<br>避让评分中减traveled*0.1，偏好不必走太远的安全点 | 0.1 → 0.1 | UNVERIFIED | 无量纲<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / IMPLEMENTED |
| <a id="par-encounters-enemy-vigilance_degrees_per_second"></a>**PAR-ENCOUNTERS-ENEMY-VIGILANCE_DEGREES_PER_SECOND**<br>弱敌驻足观察转速<br>配置弱敌驻足观察转速；适用对象与分支见来源、使用条件和关联公式。 | 90.0 → 90.0 | Main/EnemyPlaceholder=90.0 | degree/s<br>1.0…360.0 | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-encounters-enemy-wander_speed"></a>**PAR-ENCOUNTERS-ENEMY-WANDER_SPEED**<br>弱敌岸边巡游速度<br>配置弱敌岸边巡游速度；适用对象与分支见来源、使用条件和关联公式。 | 1.6 → 1.6 | Main/EnemyPlaceholder=1.6 | m/s<br>UNKNOWN | ↑相应速度/变化率/幅度更高；须区分控制输入、角色速度和反馈幅度。<br>↓相应变化更慢/更弱；实际结果还受限幅、状态、碰撞约束。 | UNKNOWN / VERIFIED |
| <a id="par-encounters-enemy-waypoint_tolerance"></a>**PAR-ENCOUNTERS-ENEMY-WAYPOINT_TOLERANCE**<br>抵达路点容差<br>配置抵达路点容差；适用对象与分支见来源、使用条件和关联公式。 | 0.04 → 0.04 | Main/EnemyPlaceholder=0.04 | m（按当前世界坐标约定）<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-encounters-jaguar_disruption-recovery_seconds"></a>**PAR-ENCOUNTERS-JAGUAR_DISRUPTION-RECOVERY_SECONDS**<br>J08水花 recovery_seconds<br>Splash Escape semantic ability / Jaguar targeted disorientation; existing movement and hardware unchanged | 1.0 → 1.0 | J08_REAL_MAIN_KEYBOARD_NO_HARDWARE=1.0 | s<br>UNKNOWN | ↑See F-J08-SPLASH branch, not uniformly monotonic<br>↓See F-J08-SPLASH runtime bounds | PROPOSED / VERIFIED |
| <a id="par-encounters-jaguar_disruption-retreat_seconds"></a>**PAR-ENCOUNTERS-JAGUAR_DISRUPTION-RETREAT_SECONDS**<br>J08水花 retreat_seconds<br>Splash Escape semantic ability / Jaguar targeted disorientation; existing movement and hardware unchanged | 0.4 → 0.4 | J08_REAL_MAIN_KEYBOARD_NO_HARDWARE=0.4 | s<br>UNKNOWN | ↑See F-J08-SPLASH branch, not uniformly monotonic<br>↓See F-J08-SPLASH runtime bounds | PROPOSED / VERIFIED |
| <a id="par-encounters-jaguar_encounter-chase_distance"></a>**PAR-ENCOUNTERS-JAGUAR_ENCOUNTER-CHASE_DISTANCE**<br>J06遭遇 chase_distance<br>J06独立母体遭遇；Main未接，非正式平衡批准 | 12 → 12 | J06_ISOLATED_REAL_TERRAIN_NOT_MAIN=12; MAIN_COMPOSED_J01_J07_REAL_TERRAIN_KEYBOARD_NO_HARDWARE=12.0 | world units<br>UNKNOWN | ↑chase扩大主动追击范围；repath增大则目标刷新更慢；protection增大则连续受击更稀疏<br>↓相反；运行下限仍适用 | PROPOSED / VERIFIED |
| <a id="par-encounters-jaguar_encounter-lost_sight_seconds"></a>**PAR-ENCOUNTERS-JAGUAR_ENCOUNTER-LOST_SIGHT_SECONDS**<br>J07搜索 lost_sight_seconds<br>J07 frozen visual evidence search in the isolated lab, Main and O07 | 0.6 → 0.6 | J07_ISOLATED_REAL_TERRAIN_NOT_MAIN=0.6; MAIN_COMPOSED_J01_J07_REAL_TERRAIN_KEYBOARD_NO_HARDWARE=0.6; O07_INDEPENDENT_OPENING=0.6 | s<br>UNKNOWN | ↑Longer loss tolerance / search deadline / observation dwell respectively<br>↓Shorter respective duration, subject to runtime lower bound | PROPOSED / VERIFIED |
| <a id="par-encounters-jaguar_encounter-repath_seconds"></a>**PAR-ENCOUNTERS-JAGUAR_ENCOUNTER-REPATH_SECONDS**<br>J06遭遇 repath_seconds<br>J06独立母体遭遇；Main未接，非正式平衡批准 | 0.25 → 0.25 | J06_ISOLATED_REAL_TERRAIN_NOT_MAIN=0.25; MAIN_COMPOSED_J01_J07_REAL_TERRAIN_KEYBOARD_NO_HARDWARE=0.25 | s<br>UNKNOWN | ↑chase扩大主动追击范围；repath增大则目标刷新更慢；protection增大则连续受击更稀疏<br>↓相反；运行下限仍适用 | PROPOSED / VERIFIED |
| <a id="par-encounters-jaguar_investigate-check_seconds"></a>**PAR-ENCOUNTERS-JAGUAR_INVESTIGATE-CHECK_SECONDS**<br>J05 每点检查时长<br>只调查已听见事件快照；不实现SEARCH或J06战斗，不接Main | 2.0 → 2.0 | J05_ISOLATED_REAL_TERRAIN_NOT_MAIN=2.0; MAIN_COMPOSED_J01_J07_REAL_TERRAIN_KEYBOARD_NO_HARDWARE=2.0 | s<br>UNKNOWN | ↑对应公式分支；总时限更久、检查更久、兴趣门槛更高、半饱和更大使同声源兴趣更低<br>↓反向且受运行floor约束 | PROPOSED / VERIFIED |
| <a id="par-encounters-jaguar_investigate-investigation_seconds"></a>**PAR-ENCOUNTERS-JAGUAR_INVESTIGATE-INVESTIGATION_SECONDS**<br>J05 调查总时限<br>只调查已听见事件快照；不实现SEARCH或J06战斗，不接Main | 60.0 → 60.0 | J05_ISOLATED_REAL_TERRAIN_NOT_MAIN=60.0; MAIN_COMPOSED_J01_J07_REAL_TERRAIN_KEYBOARD_NO_HARDWARE=60.0 | s<br>UNKNOWN | ↑对应公式分支；总时限更久、检查更久、兴趣门槛更高、半饱和更大使同声源兴趣更低<br>↓反向且受运行floor约束 | PROPOSED / VERIFIED |
| <a id="par-encounters-jaguar_investigate-loudness_scale"></a>**PAR-ENCOUNTERS-JAGUAR_INVESTIGATE-LOUDNESS_SCALE**<br>J05 声音半饱和半径<br>只调查已听见事件快照；不实现SEARCH或J06战斗，不接Main | 12.0 → 12.0 | J05_ISOLATED_REAL_TERRAIN_NOT_MAIN=12.0; MAIN_COMPOSED_J01_J07_REAL_TERRAIN_KEYBOARD_NO_HARDWARE=12.0 | world unit<br>UNKNOWN | ↑对应公式分支；总时限更久、检查更久、兴趣门槛更高、半饱和更大使同声源兴趣更低<br>↓反向且受运行floor约束 | PROPOSED / VERIFIED |
| <a id="par-encounters-jaguar_investigate-minimum_interest"></a>**PAR-ENCOUNTERS-JAGUAR_INVESTIGATE-MINIMUM_INTEREST**<br>J05 最低调查兴趣<br>只调查已听见事件快照；不实现SEARCH或J06战斗，不接Main | 0.02 → 0.02 | J05_ISOLATED_REAL_TERRAIN_NOT_MAIN=0.02; MAIN_COMPOSED_J01_J07_REAL_TERRAIN_KEYBOARD_NO_HARDWARE=0.02 | ratio<br>UNKNOWN | ↑对应公式分支；总时限更久、检查更久、兴趣门槛更高、半饱和更大使同声源兴趣更低<br>↓反向且受运行floor约束 | PROPOSED / VERIFIED |
| <a id="par-encounters-jaguar_mother_receiver-protection_seconds"></a>**PAR-ENCOUNTERS-JAGUAR_MOTHER_RECEIVER-PROTECTION_SECONDS**<br>J06遭遇 protection_seconds<br>J06独立母体遭遇；Main未接，非正式平衡批准 | 1 → 1 | J06_ISOLATED_REAL_TERRAIN_NOT_MAIN=1; MAIN_COMPOSED_J01_J07_REAL_TERRAIN_KEYBOARD_NO_HARDWARE=1.0 | s<br>UNKNOWN | ↑chase扩大主动追击范围；repath增大则目标刷新更慢；protection增大则连续受击更稀疏<br>↓相反；运行下限仍适用 | PROPOSED / VERIFIED |
| <a id="par-encounters-jaguar_motion-nest_exclusion_radius"></a>**PAR-ENCOUNTERS-JAGUAR_MOTION-NEST_EXCLUSION_RADIUS**<br>禁入幼体区半径<br>配置禁入幼体区半径；适用对象与分支见来源、使用条件和关联公式。 | 18.0 → 18.0 | Main/Jaguar/JaguarMotion=18.0; MAIN_COMPOSED_J01_J07_REAL_TERRAIN_KEYBOARD_NO_HARDWARE=18.0 | m（按当前世界坐标约定）<br>UNKNOWN | ↑扩大对应查询/到达/影响范围；不同用途对难度可能相反，按公式判断。<br>↓缩小对应范围；可能改变识别、退出证明或可达性。 | UNKNOWN / VERIFIED |
| <a id="par-encounters-jaguar_motion-search_offset"></a>**PAR-ENCOUNTERS-JAGUAR_MOTION-SEARCH_OFFSET**<br>搜索点偏移距离<br>配置搜索点偏移距离；适用对象与分支见来源、使用条件和关联公式。 | 2.0 → 2.0 | Main/Jaguar/JaguarMotion=2.0; MAIN_COMPOSED_J01_J07_REAL_TERRAIN_KEYBOARD_NO_HARDWARE=2.0 | UNKNOWN<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-encounters-jaguar_motion-territory_radius"></a>**PAR-ENCOUNTERS-JAGUAR_MOTION-TERRITORY_RADIUS**<br>旧美洲豹活动半径<br>配置旧美洲豹活动半径；适用对象与分支见来源、使用条件和关联公式。 | 80.0 → 80.0 | Main/Jaguar/JaguarMotion=80.0; MAIN_COMPOSED_J01_J07_REAL_TERRAIN_KEYBOARD_NO_HARDWARE=80.0 | m（按当前世界坐标约定）<br>UNKNOWN | ↑扩大对应查询/到达/影响范围；不同用途对难度可能相反，按公式判断。<br>↓缩小对应范围；可能改变识别、退出证明或可达性。 | UNKNOWN / VERIFIED |
| <a id="par-encounters-jaguar_motion-waypoint_tolerance"></a>**PAR-ENCOUNTERS-JAGUAR_MOTION-WAYPOINT_TOLERANCE**<br>抵达路点容差<br>配置抵达路点容差；适用对象与分支见来源、使用条件和关联公式。 | 0.015 → 0.015 | Main/Jaguar/JaguarMotion=0.015; MAIN_COMPOSED_J01_J07_REAL_TERRAIN_KEYBOARD_NO_HARDWARE=0.015 | m（按当前世界坐标约定）<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-encounters-jaguar_perception-confidence_decay"></a>**PAR-ENCOUNTERS-JAGUAR_PERCEPTION-CONFIDENCE_DECAY**<br>J04感知 confidence_decay<br>J04独立Jaguar适配层；Main与弱敌规则未改。 | 0.15 → 0.15 | J04_ISOLATED_COLLISION_COPIES_NOT_MAIN=0.15; MAIN_COMPOSED_J01_J07_REAL_TERRAIN_KEYBOARD_NO_HARDWARE=0.15 | confidence/s<br>UNKNOWN | ↑按F-J04-PERCEPTION对应分支解释；非统一单调<br>↓按对应分支及运行clamp解释 | PROPOSED / VERIFIED |
| <a id="par-encounters-jaguar_perception-confirmation_seconds"></a>**PAR-ENCOUNTERS-JAGUAR_PERCEPTION-CONFIRMATION_SECONDS**<br>J04感知 confirmation_seconds<br>J04独立Jaguar适配层；Main与弱敌规则未改。 | 0.7 → 0.7 | J04_ISOLATED_COLLISION_COPIES_NOT_MAIN=0.7; MAIN_COMPOSED_J01_J07_REAL_TERRAIN_KEYBOARD_NO_HARDWARE=0.7 | s<br>UNKNOWN | ↑按F-J04-PERCEPTION对应分支解释；非统一单调<br>↓按对应分支及运行clamp解释 | PROPOSED / VERIFIED |
| <a id="par-encounters-jaguar_perception-fov_degrees"></a>**PAR-ENCOUNTERS-JAGUAR_PERCEPTION-FOV_DEGREES**<br>J04感知 fov_degrees<br>J04独立Jaguar适配层；Main与弱敌规则未改。 | 120.0 → 120.0 | J04_ISOLATED_COLLISION_COPIES_NOT_MAIN=120.0; MAIN_COMPOSED_J01_J07_REAL_TERRAIN_KEYBOARD_NO_HARDWARE=120.0 | deg<br>UNKNOWN | ↑按F-J04-PERCEPTION对应分支解释；非统一单调<br>↓按对应分支及运行clamp解释 | PROPOSED / VERIFIED |
| <a id="par-encounters-jaguar_perception-noise_lifetime"></a>**PAR-ENCOUNTERS-JAGUAR_PERCEPTION-NOISE_LIFETIME**<br>J04感知 noise_lifetime<br>J04独立Jaguar适配层；Main与弱敌规则未改。 | 6.0 → 6.0 | J04_ISOLATED_COLLISION_COPIES_NOT_MAIN=6.0; MAIN_COMPOSED_J01_J07_REAL_TERRAIN_KEYBOARD_NO_HARDWARE=6.0 | s<br>UNKNOWN | ↑按F-J04-PERCEPTION对应分支解释；非统一单调<br>↓按对应分支及运行clamp解释 | PROPOSED / VERIFIED |
| <a id="par-encounters-jaguar_perception-occluder_mask"></a>**PAR-ENCOUNTERS-JAGUAR_PERCEPTION-OCCLUDER_MASK**<br>J04感知 occluder_mask<br>J04独立Jaguar适配层；Main与弱敌规则未改。 | 5 → 5 | J04_ISOLATED_COLLISION_COPIES_NOT_MAIN=5; MAIN_COMPOSED_J01_J07_REAL_TERRAIN_KEYBOARD_NO_HARDWARE=5 | ratio/bitmask<br>UNKNOWN | ↑按F-J04-PERCEPTION对应分支解释；非统一单调<br>↓按对应分支及运行clamp解释 | PROPOSED / VERIFIED |
| <a id="par-encounters-jaguar_perception-sight_distance"></a>**PAR-ENCOUNTERS-JAGUAR_PERCEPTION-SIGHT_DISTANCE**<br>J04感知 sight_distance<br>J04独立Jaguar适配层；Main与弱敌规则未改。 | 18.0 → 18.0 | J04_ISOLATED_COLLISION_COPIES_NOT_MAIN=18.0; MAIN_COMPOSED_J01_J07_REAL_TERRAIN_KEYBOARD_NO_HARDWARE=18.0 | world unit<br>UNKNOWN | ↑按F-J04-PERCEPTION对应分支解释；非统一单调<br>↓按对应分支及运行clamp解释 | PROPOSED / VERIFIED |
| <a id="par-encounters-jaguar_perception-sound_occlusion"></a>**PAR-ENCOUNTERS-JAGUAR_PERCEPTION-SOUND_OCCLUSION**<br>J04感知 sound_occlusion<br>J04独立Jaguar适配层；Main与弱敌规则未改。 | 0.35 → 0.35 | J04_ISOLATED_COLLISION_COPIES_NOT_MAIN=0.35; MAIN_COMPOSED_J01_J07_REAL_TERRAIN_KEYBOARD_NO_HARDWARE=0.35 | ratio/bitmask<br>UNKNOWN | ↑按F-J04-PERCEPTION对应分支解释；非统一单调<br>↓按对应分支及运行clamp解释 | PROPOSED / VERIFIED |
| <a id="par-encounters-jaguar_perception-splash_angle"></a>**PAR-ENCOUNTERS-JAGUAR_PERCEPTION-SPLASH_ANGLE**<br>J04感知 splash_angle<br>J04独立Jaguar适配层；Main与弱敌规则未改。 | 100.0 → 100.0 | J04_ISOLATED_COLLISION_COPIES_NOT_MAIN=100.0; MAIN_COMPOSED_J01_J07_REAL_TERRAIN_KEYBOARD_NO_HARDWARE=100.0 | deg<br>UNKNOWN | ↑按F-J04-PERCEPTION对应分支解释；非统一单调<br>↓按对应分支及运行clamp解释 | PROPOSED / VERIFIED |
| <a id="par-encounters-jaguar_perception-splash_range"></a>**PAR-ENCOUNTERS-JAGUAR_PERCEPTION-SPLASH_RANGE**<br>J04感知 splash_range<br>J04独立Jaguar适配层；Main与弱敌规则未改。 | 4.0 → 4.0 | J04_ISOLATED_COLLISION_COPIES_NOT_MAIN=4.0; MAIN_COMPOSED_J01_J07_REAL_TERRAIN_KEYBOARD_NO_HARDWARE=4.0 | world unit<br>UNKNOWN | ↑按F-J04-PERCEPTION对应分支解释；非统一单调<br>↓按对应分支及运行clamp解释 | PROPOSED / VERIFIED |
| <a id="par-encounters-jaguar_search-check_seconds"></a>**PAR-ENCOUNTERS-JAGUAR_SEARCH-CHECK_SECONDS**<br>J07搜索 check_seconds<br>J07 frozen evidence search; isolated lab, Main not integrated | 1 → 1 | J07_ISOLATED_REAL_TERRAIN_NOT_MAIN=1; MAIN_COMPOSED_J01_J07_REAL_TERRAIN_KEYBOARD_NO_HARDWARE=1; J09_WOUNDED_SEARCH=0.5 | s<br>UNKNOWN | ↑Longer loss tolerance / search deadline / observation dwell respectively<br>↓Shorter respective duration, subject to runtime lower bound | PROPOSED / VERIFIED |
| <a id="par-encounters-jaguar_search-search_seconds"></a>**PAR-ENCOUNTERS-JAGUAR_SEARCH-SEARCH_SECONDS**<br>J07搜索 search_seconds<br>J07 frozen visual evidence search in the isolated lab, Main and O07 | 14 → 14 | J07_ISOLATED_REAL_TERRAIN_NOT_MAIN=14; MAIN_COMPOSED_J01_J07_REAL_TERRAIN_KEYBOARD_NO_HARDWARE=14.0; O07_INDEPENDENT_OPENING=14 | s<br>10…18 | ↑Longer loss tolerance / search deadline / observation dwell respectively<br>↓Shorter respective duration, subject to runtime lower bound | PROPOSED / VERIFIED |
| <a id="par-encounters-jaguar_stealth_health-alert_check_scale"></a>**PAR-ENCOUNTERS-JAGUAR_STEALTH_HEALTH-ALERT_CHECK_SCALE**<br>J09 受伤搜索检查停留倍率<br>Jaguar two valid stealth impacts, wounded search and fresh reapproach gate | 0.5 → 0.5 | J09_REAL_MAIN_KEYBOARD_NO_HARDWARE=0.5 | ratio<br>UNKNOWN | ↑See F-J08-SPLASH branch, not uniformly monotonic<br>↓See F-J08-SPLASH runtime bounds | PROPOSED / VERIFIED |
| <a id="par-encounters-jaguar_stealth_health-ambush_angle"></a>**PAR-ENCOUNTERS-JAGUAR_STEALTH_HEALTH-AMBUSH_ANGLE**<br>J09 以豹背向为中心的完整侧后扇形<br>Main 两次伏击的侧后弧。开场使用同一判定及默认角，首次合格命中启动撤出。 | 180 → 180 | O07_INDEPENDENT_OPENING=180; J09_REAL_MAIN_KEYBOARD_NO_HARDWARE=180 | degrees<br>UNKNOWN | ↑See F-J08-SPLASH branch, not uniformly monotonic<br>↓See F-J08-SPLASH runtime bounds | PROPOSED / VERIFIED |
| <a id="par-encounters-jaguar_stealth_health-required_hits"></a>**PAR-ENCOUNTERS-JAGUAR_STEALTH_HEALTH-REQUIRED_HITS**<br>J09 两次伏击目标<br>Jaguar two valid stealth impacts, wounded search and fresh reapproach gate | 2 → 2 | J09_REAL_MAIN_KEYBOARD_NO_HARDWARE=2 | hits<br>UNKNOWN | ↑See F-J08-SPLASH branch, not uniformly monotonic<br>↓See F-J08-SPLASH runtime bounds | PROPOSED / VERIFIED |
| <a id="par-encounters-jaguar_stealth_health-stagger_seconds"></a>**PAR-ENCOUNTERS-JAGUAR_STEALTH_HEALTH-STAGGER_SECONDS**<br>J09 首次伏击硬直<br>Jaguar two valid stealth impacts, wounded search and fresh reapproach gate | 1.2 → 1.2 | J09_REAL_MAIN_KEYBOARD_NO_HARDWARE=1.2 | s<br>UNKNOWN | ↑See F-J08-SPLASH branch, not uniformly monotonic<br>↓See F-J08-SPLASH runtime bounds | PROPOSED / VERIFIED |
| <a id="par-encounters-jaguar-chase_speed"></a>**PAR-ENCOUNTERS-JAGUAR-CHASE_SPEED**<br>旧美洲豹追击速度<br>配置旧美洲豹追击速度；适用对象与分支见来源、使用条件和关联公式。 | 3.1 → 3.1 | Main/Jaguar=3.1 | m/s<br>UNKNOWN | ↑相应速度/变化率/幅度更高；须区分控制输入、角色速度和反馈幅度。<br>↓相应变化更慢/更弱；实际结果还受限幅、状态、碰撞约束。 | UNKNOWN / VERIFIED |
| <a id="par-encounters-jaguar-encounter_entry_radius"></a>**PAR-ENCOUNTERS-JAGUAR-ENCOUNTER_ENTRY_RADIUS**<br>强敌遭遇接近触发半径<br>配置强敌遭遇接近触发半径；适用对象与分支见来源、使用条件和关联公式。 | 22.0 → 22.0 | Main/Jaguar=22.0 | m（按当前世界坐标约定）<br>UNKNOWN | ↑扩大对应查询/到达/影响范围；不同用途对难度可能相反，按公式判断。<br>↓缩小对应范围；可能改变识别、退出证明或可达性。 | UNKNOWN / VERIFIED |
| <a id="par-encounters-jaguar-escape_seconds"></a>**PAR-ENCOUNTERS-JAGUAR-ESCAPE_SECONDS**<br>旧美洲豹攻击后逃脱窗口<br>配置旧美洲豹攻击后逃脱窗口；适用对象与分支见来源、使用条件和关联公式。 | 1.8 → 1.8 | Main/Jaguar=1.8 | s<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-encounters-jaguar-investigate_speed"></a>**PAR-ENCOUNTERS-JAGUAR-INVESTIGATE_SPEED**<br>旧美洲豹调查速度<br>配置旧美洲豹调查速度；适用对象与分支见来源、使用条件和关联公式。 | 2.4 → 2.4 | Main/Jaguar=2.4 | m/s<br>UNKNOWN | ↑相应速度/变化率/幅度更高；须区分控制输入、角色速度和反馈幅度。<br>↓相应变化更慢/更弱；实际结果还受限幅、状态、碰撞约束。 | UNKNOWN / VERIFIED |
| <a id="par-encounters-jaguar-investigation_seconds"></a>**PAR-ENCOUNTERS-JAGUAR-INVESTIGATION_SECONDS**<br>旧美洲豹调查预算<br>配置旧美洲豹调查预算；适用对象与分支见来源、使用条件和关联公式。 | 25.0 → 25.0 | Main/Jaguar=25.0 | s<br>UNKNOWN | ↑信息/阶段保留更久，通常更难及时脱离；仍有分支门控。<br>↓更早忘记/结束；可能降低持续压力。 | UNKNOWN / VERIFIED |
| <a id="par-encounters-jaguar-notice_seconds"></a>**PAR-ENCOUNTERS-JAGUAR-NOTICE_SECONDS**<br>旧美洲豹察觉等待<br>配置旧美洲豹察觉等待；适用对象与分支见来源、使用条件和关联公式。 | 0.7 → 0.7 | Main/Jaguar=0.7 | s<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-encounters-jaguar-replan_seconds"></a>**PAR-ENCOUNTERS-JAGUAR-REPLAN_SECONDS**<br>旧美洲豹重规划间隔<br>配置旧美洲豹重规划间隔；适用对象与分支见来源、使用条件和关联公式。 | 0.65 → 0.65 | Main/Jaguar=0.65 | s<br>UNKNOWN | ↑相应动作/更新更迟或更少；与其他阶段总时长同时约束。<br>↓更早/更频繁；不保证能绕过其他冷却或释放门槛。 | UNKNOWN / VERIFIED |
| <a id="par-encounters-jaguar-safe_seconds"></a>**PAR-ENCOUNTERS-JAGUAR-SAFE_SECONDS**<br>旧美洲豹安全失线确认时间<br>配置旧美洲豹安全失线确认时间；适用对象与分支见来源、使用条件和关联公式。 | 2.5 → 2.5 | Main/Jaguar=2.5 | s<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-encounters-jaguar-search_seconds"></a>**PAR-ENCOUNTERS-JAGUAR-SEARCH_SECONDS**<br>旧美洲豹搜索预算<br>配置旧美洲豹搜索预算；适用对象与分支见来源、使用条件和关联公式。 | 14.0 → 14.0 | Main/Jaguar=14.0 | s<br>UNKNOWN | ↑信息/阶段保留更久，通常更难及时脱离；仍有分支门控。<br>↓更早忘记/结束；可能降低持续压力。 | UNKNOWN / VERIFIED |
| <a id="par-encounters-noise_emitter-fast_radius"></a>**PAR-ENCOUNTERS-NOISE_EMITTER-FAST_RADIUS**<br>快速水声半径<br>配置快速水声半径；适用对象与分支见来源、使用条件和关联公式。 | 15.0 → 15.0 | Main/NoiseEmitter=15.0 | m（按当前世界坐标约定）<br>UNKNOWN | ↑扩大对应查询/到达/影响范围；不同用途对难度可能相反，按公式判断。<br>↓缩小对应范围；可能改变识别、退出证明或可达性。 | UNKNOWN / VERIFIED |
| <a id="par-encounters-noise_emitter-fast_speed"></a>**PAR-ENCOUNTERS-NOISE_EMITTER-FAST_SPEED**<br>快速分档速度下界<br>配置快速分档速度下界；适用对象与分支见来源、使用条件和关联公式。 | 4.0 → 4.0 | Main/NoiseEmitter=4.0 | m/s<br>UNKNOWN | ↑相应速度/变化率/幅度更高；须区分控制输入、角色速度和反馈幅度。<br>↓相应变化更慢/更弱；实际结果还受限幅、状态、碰撞约束。 | UNKNOWN / VERIFIED |
| <a id="par-encounters-noise_emitter-minimum_speed"></a>**PAR-ENCOUNTERS-NOISE_EMITTER-MINIMUM_SPEED**<br>最低有效移动速度<br>配置最低有效移动速度；适用对象与分支见来源、使用条件和关联公式。 | 0.1 → 0.1 | Main/NoiseEmitter=0.1 | m/s<br>UNKNOWN | ↑相应速度/变化率/幅度更高；须区分控制输入、角色速度和反馈幅度。<br>↓相应变化更慢/更弱；实际结果还受限幅、状态、碰撞约束。 | UNKNOWN / VERIFIED |
| <a id="par-encounters-noise_emitter-normal_radius"></a>**PAR-ENCOUNTERS-NOISE_EMITTER-NORMAL_RADIUS**<br>普通水声半径<br>配置普通水声半径；适用对象与分支见来源、使用条件和关联公式。 | 8.0 → 8.0 | Main/NoiseEmitter=8.0 | m（按当前世界坐标约定）<br>UNKNOWN | ↑扩大对应查询/到达/影响范围；不同用途对难度可能相反，按公式判断。<br>↓缩小对应范围；可能改变识别、退出证明或可达性。 | UNKNOWN / VERIFIED |
| <a id="par-encounters-noise_emitter-slow_radius"></a>**PAR-ENCOUNTERS-NOISE_EMITTER-SLOW_RADIUS**<br>慢行水声半径<br>配置慢行水声半径；适用对象与分支见来源、使用条件和关联公式。 | 3.0 → 3.0 | Main/NoiseEmitter=3.0 | m（按当前世界坐标约定）<br>UNKNOWN | ↑扩大对应查询/到达/影响范围；不同用途对难度可能相反，按公式判断。<br>↓缩小对应范围；可能改变识别、退出证明或可达性。 | UNKNOWN / VERIFIED |
| <a id="par-encounters-noise_emitter-slow_speed"></a>**PAR-ENCOUNTERS-NOISE_EMITTER-SLOW_SPEED**<br>慢行分档速度上界<br>配置慢行分档速度上界；适用对象与分支见来源、使用条件和关联公式。 | 1.5 → 1.5 | Main/NoiseEmitter=1.5 | m/s<br>UNKNOWN | ↑相应速度/变化率/幅度更高；须区分控制输入、角色速度和反馈幅度。<br>↓相应变化更慢/更弱；实际结果还受限幅、状态、碰撞约束。 | UNKNOWN / VERIFIED |
| <a id="par-encounters-noise_emitter-swim_intensities"></a>**PAR-ENCOUNTERS-NOISE_EMITTER-SWIM_INTENSITIES**<br>慢中快水声强度档<br>影响听觉怀疑增长；水声半径另行配置 | [0.25,0.6,1.0] → [0.25,0.6,1.0] | UNVERIFIED | 归一化强度<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / IMPLEMENTED |
| <a id="par-encounters-perception_component-body_samples"></a>**PAR-ENCOUNTERS-PERCEPTION_COMPONENT-BODY_SAMPLES**<br>母体身体视线采样偏移<br>配置母体身体视线采样偏移；适用对象与分支见来源、使用条件和关联公式。 | PackedVector3Array([Vector3(0, 0.15, 0), Vector3(0, 0.15, -1.1)]) → PackedVector3Array([Vector3(0, 0.15, 0), Vector3(0, 0.15, -1.1)]) | Main/EnemyPlaceholder/PerceptionComponent=PackedVector3Array(0, 0.15, 0, 0, 0.15, -1.1); Main/Jaguar/PerceptionComponent=PackedVector3Array(0, 0.15, 0, 0, 0.15, -1.1) | 计数<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-encounters-perception_component-confirm_enter"></a>**PAR-ENCOUNTERS-PERCEPTION_COMPONENT-CONFIRM_ENTER**<br>确认母体进入门槛<br>配置确认母体进入门槛；适用对象与分支见来源、使用条件和关联公式。 | 80.0 → 80.0 | Main/EnemyPlaceholder/PerceptionComponent=80.0; Main/Jaguar/PerceptionComponent=80.0 | 怀疑点<br>UNKNOWN | ↑抬高对应比较门槛；进入/退出和大于/小于判定不能混同。<br>↓降低比较门槛，可能更易触发或更难退出；详见源码条件。 | UNKNOWN / VERIFIED |
| <a id="par-encounters-perception_component-confirm_exit"></a>**PAR-ENCOUNTERS-PERCEPTION_COMPONENT-CONFIRM_EXIT**<br>确认母体退出门槛<br>配置确认母体退出门槛；适用对象与分支见来源、使用条件和关联公式。 | 60.0 → 60.0 | Main/EnemyPlaceholder/PerceptionComponent=60.0; Main/Jaguar/PerceptionComponent=60.0 | 怀疑点<br>UNKNOWN | ↑抬高对应比较门槛；进入/退出和大于/小于判定不能混同。<br>↓降低比较门槛，可能更易触发或更难退出；详见源码条件。 | UNKNOWN / VERIFIED |
| <a id="par-encounters-perception_component-confirmation_grace"></a>**PAR-ENCOUNTERS-PERCEPTION_COMPONENT-CONFIRMATION_GRACE**<br>失线确认宽限<br>配置失线确认宽限；适用对象与分支见来源、使用条件和关联公式。 | 0.4 → 0.4 | Main/EnemyPlaceholder/PerceptionComponent=0.4; Main/Jaguar/PerceptionComponent=0.4 | UNKNOWN<br>UNKNOWN | ↑信息/阶段保留更久，通常更难及时脱离；仍有分支门控。<br>↓更早忘记/结束；可能降低持续压力。 | UNKNOWN / VERIFIED |
| <a id="par-encounters-perception_component-decay_delay"></a>**PAR-ENCOUNTERS-PERCEPTION_COMPONENT-DECAY_DELAY**<br>怀疑衰减前等待<br>配置怀疑衰减前等待；适用对象与分支见来源、使用条件和关联公式。 | 0.8 → 0.8 | Main/EnemyPlaceholder/PerceptionComponent=0.8; Main/Jaguar/PerceptionComponent=0.8 | s<br>UNKNOWN | ↑相应动作/更新更迟或更少；与其他阶段总时长同时约束。<br>↓更早/更频繁；不保证能绕过其他冷却或释放门槛。 | UNKNOWN / VERIFIED |
| <a id="par-encounters-perception_component-decay_rate"></a>**PAR-ENCOUNTERS-PERCEPTION_COMPONENT-DECAY_RATE**<br>怀疑每秒衰减<br>配置怀疑每秒衰减；适用对象与分支见来源、使用条件和关联公式。 | 18.0 → 18.0 | Main/EnemyPlaceholder/PerceptionComponent=18.0; Main/Jaguar/PerceptionComponent=18.0 | 怀疑点/s<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-encounters-perception_component-eye_offset"></a>**PAR-ENCOUNTERS-PERCEPTION_COMPONENT-EYE_OFFSET**<br>眼部射线起点偏移<br>配置眼部射线起点偏移；适用对象与分支见来源、使用条件和关联公式。 | Vector3(0, 0.3, 0) → Vector3(0, 0.3, 0) | Main/EnemyPlaceholder/PerceptionComponent=Vector3(0, 0.3, 0); Main/Jaguar/PerceptionComponent=Vector3(0, 0.3, 0) | 混合/世界坐标；分量见源属性语义<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-encounters-perception_component-fov_degrees"></a>**PAR-ENCOUNTERS-PERCEPTION_COMPONENT-FOV_DEGREES**<br>视锥总角度<br>配置视锥总角度；适用对象与分支见来源、使用条件和关联公式。 | 110.0 → 110.0 | Main/EnemyPlaceholder/PerceptionComponent=110.0; Main/Jaguar/PerceptionComponent=110.0 | degree<br>1…179 | ↑扩大对应查询/到达/影响范围；不同用途对难度可能相反，按公式判断。<br>↓缩小对应范围；可能改变识别、退出证明或可达性。 | UNKNOWN / VERIFIED |
| <a id="par-encounters-perception_component-hearing_gain"></a>**PAR-ENCOUNTERS-PERCEPTION_COMPONENT-HEARING_GAIN**<br>听声怀疑增长系数<br>配置听声怀疑增长系数；适用对象与分支见来源、使用条件和关联公式。 | 28.0 → 28.0 | Main/EnemyPlaceholder/PerceptionComponent=28.0; Main/Jaguar/PerceptionComponent=28.0 | 怀疑点<br>UNKNOWN | ↑相应速度/变化率/幅度更高；须区分控制输入、角色速度和反馈幅度。<br>↓相应变化更慢/更弱；实际结果还受限幅、状态、碰撞约束。 | UNKNOWN / VERIFIED |
| <a id="par-encounters-perception_component-investigate_enter"></a>**PAR-ENCOUNTERS-PERCEPTION_COMPONENT-INVESTIGATE_ENTER**<br>调查进入门槛<br>配置调查进入门槛；适用对象与分支见来源、使用条件和关联公式。 | 50.0 → 50.0 | Main/EnemyPlaceholder/PerceptionComponent=50.0; Main/Jaguar/PerceptionComponent=50.0 | 怀疑点<br>UNKNOWN | ↑抬高对应比较门槛；进入/退出和大于/小于判定不能混同。<br>↓降低比较门槛，可能更易触发或更难退出；详见源码条件。 | UNKNOWN / VERIFIED |
| <a id="par-encounters-perception_component-investigate_exit"></a>**PAR-ENCOUNTERS-PERCEPTION_COMPONENT-INVESTIGATE_EXIT**<br>调查退出门槛<br>配置调查退出门槛；适用对象与分支见来源、使用条件和关联公式。 | 38.0 → 38.0 | Main/EnemyPlaceholder/PerceptionComponent=38.0; Main/Jaguar/PerceptionComponent=38.0 | 怀疑点<br>UNKNOWN | ↑抬高对应比较门槛；进入/退出和大于/小于判定不能混同。<br>↓降低比较门槛，可能更易触发或更难退出；详见源码条件。 | UNKNOWN / VERIFIED |
| <a id="par-encounters-perception_component-memory_seconds"></a>**PAR-ENCOUNTERS-PERCEPTION_COMPONENT-MEMORY_SECONDS**<br>最后位置记忆时间<br>配置最后位置记忆时间；适用对象与分支见来源、使用条件和关联公式。 | 6.0 → 6.0 | Main/EnemyPlaceholder/PerceptionComponent=6.0; Main/Jaguar/PerceptionComponent=6.0 | s<br>UNKNOWN | ↑信息/阶段保留更久，通常更难及时脱离；仍有分支门控。<br>↓更早忘记/结束；可能降低持续压力。 | UNKNOWN / VERIFIED |
| <a id="par-encounters-perception_component-near_distance"></a>**PAR-ENCOUNTERS-PERCEPTION_COMPONENT-NEAR_DISTANCE**<br>近距离高感知门槛<br>配置近距离高感知门槛；适用对象与分支见来源、使用条件和关联公式。 | 2.0 → 2.0 | Main/EnemyPlaceholder/PerceptionComponent=2.0; Main/Jaguar/PerceptionComponent=2.0 | m（按当前世界坐标约定）<br>UNKNOWN | ↑扩大对应查询/到达/影响范围；不同用途对难度可能相反，按公式判断。<br>↓缩小对应范围；可能改变识别、退出证明或可达性。 | UNKNOWN / VERIFIED |
| <a id="par-encounters-perception_component-near_gain"></a>**PAR-ENCOUNTERS-PERCEPTION_COMPONENT-NEAR_GAIN**<br>近距离怀疑增长<br>配置近距离怀疑增长；适用对象与分支见来源、使用条件和关联公式。 | 400.0 → 400.0 | Main/EnemyPlaceholder/PerceptionComponent=400.0; Main/Jaguar/PerceptionComponent=400.0 | 怀疑点/s<br>UNKNOWN | ↑相应速度/变化率/幅度更高；须区分控制输入、角色速度和反馈幅度。<br>↓相应变化更慢/更弱；实际结果还受限幅、状态、碰撞约束。 | UNKNOWN / VERIFIED |
| <a id="par-encounters-perception_component-sight_distance"></a>**PAR-ENCOUNTERS-PERCEPTION_COMPONENT-SIGHT_DISTANCE**<br>最大视距<br>配置最大视距；适用对象与分支见来源、使用条件和关联公式。 | 12.0 → 12.0 | Main/EnemyPlaceholder/PerceptionComponent=12.0; Main/Jaguar/PerceptionComponent=18.0 | m（按当前世界坐标约定）<br>UNKNOWN | ↑扩大对应查询/到达/影响范围；不同用途对难度可能相反，按公式判断。<br>↓缩小对应范围；可能改变识别、退出证明或可达性。 | UNKNOWN / OVERRIDDEN |
| <a id="par-encounters-perception_component-sight_gain"></a>**PAR-ENCOUNTERS-PERCEPTION_COMPONENT-SIGHT_GAIN**<br>普通视觉怀疑增长<br>配置普通视觉怀疑增长；适用对象与分支见来源、使用条件和关联公式。 | 120.0 → 120.0 | Main/EnemyPlaceholder/PerceptionComponent=120.0; Main/Jaguar/PerceptionComponent=120.0 | 怀疑点/s<br>UNKNOWN | ↑相应速度/变化率/幅度更高；须区分控制输入、角色速度和反馈幅度。<br>↓相应变化更慢/更弱；实际结果还受限幅、状态、碰撞约束。 | UNKNOWN / VERIFIED |
| <a id="par-encounters-perception_component-suspicion_cap"></a>**PAR-ENCOUNTERS-PERCEPTION_COMPONENT-SUSPICION_CAP**<br>怀疑值上限<br>怀疑值封顶；不是敌人血量 | 100.0 → 100.0 | UNVERIFIED | 怀疑点<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / IMPLEMENTED |
| <a id="par-encounters-perception_component-suspicious_enter"></a>**PAR-ENCOUNTERS-PERCEPTION_COMPONENT-SUSPICIOUS_ENTER**<br>疑虑进入门槛<br>配置疑虑进入门槛；适用对象与分支见来源、使用条件和关联公式。 | 20.0 → 20.0 | Main/EnemyPlaceholder/PerceptionComponent=20.0; Main/Jaguar/PerceptionComponent=20.0 | 怀疑点<br>UNKNOWN | ↑抬高对应比较门槛；进入/退出和大于/小于判定不能混同。<br>↓降低比较门槛，可能更易触发或更难退出；详见源码条件。 | UNKNOWN / VERIFIED |
| <a id="par-encounters-perception_component-suspicious_exit"></a>**PAR-ENCOUNTERS-PERCEPTION_COMPONENT-SUSPICIOUS_EXIT**<br>疑虑退出门槛<br>配置疑虑退出门槛；适用对象与分支见来源、使用条件和关联公式。 | 12.0 → 12.0 | Main/EnemyPlaceholder/PerceptionComponent=12.0; Main/Jaguar/PerceptionComponent=12.0 | 怀疑点<br>UNKNOWN | ↑抬高对应比较门槛；进入/退出和大于/小于判定不能混同。<br>↓降低比较门槛，可能更易触发或更难退出；详见源码条件。 | UNKNOWN / VERIFIED |
| <a id="par-encounters-splash_escape-allowed_zones"></a>**PAR-ENCOUNTERS-SPLASH_ESCAPE-ALLOWED_ZONES**<br>J08水花 allowed_zones<br>Splash Escape semantic ability / Jaguar targeted disorientation; existing movement and hardware unchanged | ["A","B","C","D","E","F","G"] → ["A","B","C","D","E","F","G"] | J08_REAL_MAIN_KEYBOARD_NO_HARDWARE=A B C D E F G | zone IDs<br>UNKNOWN | ↑See F-J08-SPLASH branch, not uniformly monotonic<br>↓See F-J08-SPLASH runtime bounds | PROPOSED / VERIFIED |
| <a id="par-encounters-splash_escape-cooldown_seconds"></a>**PAR-ENCOUNTERS-SPLASH_ESCAPE-COOLDOWN_SECONDS**<br>J08水花 cooldown_seconds<br>Splash Escape semantic ability / Jaguar targeted disorientation; existing movement and hardware unchanged | 9.0 → 9.0 | J08_REAL_MAIN_KEYBOARD_NO_HARDWARE=9.0; O02 独立浅湾键盘定向=9 | s<br>UNKNOWN | ↑See F-J08-SPLASH branch, not uniformly monotonic<br>↓See F-J08-SPLASH runtime bounds | PROPOSED / VERIFIED |
| <a id="par-encounters-splash_escape-interference_seconds"></a>**PAR-ENCOUNTERS-SPLASH_ESCAPE-INTERFERENCE_SECONDS**<br>J08水花 interference_seconds<br>Splash Escape semantic ability / Jaguar targeted disorientation; existing movement and hardware unchanged | 2.5 → 2.5 | J08_REAL_MAIN_KEYBOARD_NO_HARDWARE=2.5 | s<br>UNKNOWN | ↑See F-J08-SPLASH branch, not uniformly monotonic<br>↓See F-J08-SPLASH runtime bounds | PROPOSED / VERIFIED |
| <a id="par-encounters-splash_escape-noise_radius"></a>**PAR-ENCOUNTERS-SPLASH_ESCAPE-NOISE_RADIUS**<br>J08水花 noise_radius<br>Splash Escape semantic ability / Jaguar targeted disorientation; existing movement and hardware unchanged | 24.0 → 24.0 | J08_REAL_MAIN_KEYBOARD_NO_HARDWARE=24.0 | world unit<br>UNKNOWN | ↑See F-J08-SPLASH branch, not uniformly monotonic<br>↓See F-J08-SPLASH runtime bounds | PROPOSED / VERIFIED |
| <a id="par-encounters-splash_escape-water_height"></a>**PAR-ENCOUNTERS-SPLASH_ESCAPE-WATER_HEIGHT**<br>J08水花 water_height<br>Splash Escape semantic ability / Jaguar targeted disorientation; existing movement and hardware unchanged | 0.0 → 0.0 | J08_REAL_MAIN_KEYBOARD_NO_HARDWARE=0.0 | world unit<br>UNKNOWN | ↑See F-J08-SPLASH branch, not uniformly monotonic<br>↓See F-J08-SPLASH runtime bounds | PROPOSED / VERIFIED |
| <a id="par-encounters-splash_escape-windup_seconds"></a>**PAR-ENCOUNTERS-SPLASH_ESCAPE-WINDUP_SECONDS**<br>J08水花 windup_seconds<br>Splash Escape semantic ability / Jaguar targeted disorientation; existing movement and hardware unchanged | 0.2 → 0.2 | J08_REAL_MAIN_KEYBOARD_NO_HARDWARE=0.2; O02 独立浅湾键盘定向=0.2 | s<br>UNKNOWN | ↑See F-J08-SPLASH branch, not uniformly monotonic<br>↓See F-J08-SPLASH runtime bounds | PROPOSED / VERIFIED |
| <a id="par-encounters-tegu_approach-min_samples"></a>**PAR-ENCOUNTERS-TEGU_APPROACH-MIN_SAMPLES**<br>每段风险最少采样数<br>采样数ceil后至少1，避免短路段无风险成本 | 1 → 1 | UNVERIFIED | 次/段<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / IMPLEMENTED |
| <a id="par-historical-jaguar_motion-patrol_pause_seconds"></a>**PAR-HISTORICAL-JAGUAR_MOTION-PATROL_PAUSE_SECONDS**<br>历史六点巡逻试作：PATROL_PAUSE_SECONDS<br>763ecdea树的旧J01试作，未进入当前主线；不等于当前J01领地模块 | N/A（当前无定义） → N/A（当前文件无此参数） | UNVERIFIED（历史报告不当本轮运行） | s<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / NOT_IMPLEMENTED |
| <a id="par-historical-jaguar_motion-patrol_retry_seconds"></a>**PAR-HISTORICAL-JAGUAR_MOTION-PATROL_RETRY_SECONDS**<br>历史六点巡逻试作：PATROL_RETRY_SECONDS<br>763ecdea树的旧J01试作，未进入当前主线；不等于当前J01领地模块 | N/A（当前无定义） → N/A（当前文件无此参数） | UNVERIFIED（历史报告不当本轮运行） | s<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / NOT_IMPLEMENTED |
| <a id="par-historical-jaguar_motion-patrol_speed"></a>**PAR-HISTORICAL-JAGUAR_MOTION-PATROL_SPEED**<br>历史六点巡逻试作：PATROL_SPEED<br>763ecdea树的旧J01试作，未进入当前主线；不等于当前J01领地模块 | N/A（当前无定义） → N/A（当前文件无此参数） | UNVERIFIED（历史报告不当本轮运行） | m/s<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / NOT_IMPLEMENTED |

### 类别 H

| ID／名称／用途 | 默认 → 当前实现 | 运行时有效值 | 单位／范围 | 增大／减小 | 设计／实现状态 |
|---|---|---|---|---|---|
| <a id="par-encounters-main-tegu-p10-pace-scale"></a>**PAR-ENCOUNTERS-MAIN-TEGU-P10-PACE-SCALE**<br>Main 泰加蜥活动倍率<br>提高巡逻、接近、撤离和转向响应，缩短有效威慑与重新选择入口的等待。 | 1.35 → 1.35 | Main 巡逻 2.16 m/s、接近 4.05 m/s、逃离请求上限 4.50 m/s、持续有效压力 2.22 s。 | 倍率<br>1.0…UNKNOWN | ↑加快活动与响应，移动速度受母体上限约束。<br>↓延长等待并降低移动请求，倍率最低 1。 | PROPOSED：撤离速度不得超过母体最大持续移动速度；具体倍率 PROPOSED / VERIFIED |
| <a id="par-encounters-opening-rescue-tegu-approach-speed-mps"></a>**PAR-ENCOUNTERS-OPENING-RESCUE-TEGU-APPROACH-SPEED-MPS**<br>开场蜥沿岸接近速度<br>仅白木救援，蜥从岸上朝浅水推进。 | 2.2 → 2.2 | 独立开场键盘场景回归覆盖行为；节奏和观感由设计者验收（UNVERIFIED）。 | m/s<br>UNKNOWN | ↑更快靠近幼体<br>↓更晚靠近幼体 | PROPOSED / IMPLEMENTED |
| <a id="par-encounters-opening-rescue-tegu-hurtbox-size"></a>**PAR-ENCOUNTERS-OPENING-RESCUE-TEGU-HURTBOX-SIZE**<br>白木蜥咬结合格接触盒<br>参考继承的新湾蜥尺寸，交给生产咬合扫掠，注册层沿用现有资源。 | Vector3(0.59, 0.37, 1.57) → Vector3(0.59, 0.37, 1.57) | 独立开场键盘场景回归覆盖行为；节奏和观感由设计者验收（UNVERIFIED）。 | m<br>UNKNOWN | ↑扩大物理扫掠的目标体积<br>↓缩小物理扫掠的目标体积 | PROPOSED / IMPLEMENTED |
| <a id="par-encounters-opening-rescue-tegu-recoil-seconds"></a>**PAR-ENCOUNTERS-OPENING-RESCUE-TEGU-RECOIL-SECONDS**<br>开场蜥受击缩身时间<br>正面蜥在原有受击短动作结束后播放死亡动作。 | 0.30 → 0.30 | 正面蜥在原有受击短动作结束后播放死亡动作。 定向回放与实际窗口验收分列。 | s<br>UNKNOWN | ↑受击姿态停留更久<br>↓较快开始撤离 | PROPOSED / IMPLEMENTED |
| <a id="par-encounters-opening-rescue-tegu-retreat-speed-mps"></a>**PAR-ENCOUNTERS-OPENING-RESCUE-TEGU-RETREAT-SPEED-MPS**<br>开场蜥撤离速度<br>开场蜥离开水面后的岸段撤离速度。水面撤退用独立速度。 | 3.0 → 3.0 | 独立开场键盘场景回归覆盖行为；节奏和观感由设计者验收（UNVERIFIED）。 | m/s<br>UNKNOWN | ↑更快到达出口<br>↓撤离画面持续更久 | PROPOSED / IMPLEMENTED |
| <a id="par-encounters-opening-rescue-tegu-waypoints"></a>**PAR-ENCOUNTERS-OPENING-RESCUE-TEGU-WAYPOINTS**<br>白木蜥靠近与撤离点<br>正面蜥沿原路线逼近，在原就位点受击死亡。旧 Exit 标记用于后续跳幕摆位。 | Spawn (-7.55, 0.735, 20.2), Shore (-6.68, 0.735, 19.65), WaterEntry (-6.32, 0.19, 19.65), Threat (-3.65, 0.19, 13.05), Exit (-9.6, 0.735, 20…（完整值见注册表） → Spawn (-7.55, 0.735, 20.2), Shore (-6.68, 0.735, 19.65), WaterEntry (-6.32, 0.19, 19.65), Threat (-3.65, 0.19, 13.05), Exit (-9.6, 0.735, 20.2) | 正面蜥沿原路线逼近，在原就位点受击死亡。旧 Exit 标记用于后续跳幕摆位。 定向回放与实际窗口验收分列。 | m<br>UNKNOWN | ↑按岸线与动作覆盖调整<br>↓按岸线与动作覆盖调整 | PROPOSED / IMPLEMENTED |
| <a id="par-encounters-opening-rescue-tegu-east-route"></a>**PAR-ENCOUNTERS-OPENING-RESCUE-TEGU-EAST-ROUTE**<br>白木东岸泰加蜥侧翼路点<br>侧翼实际逼近掉队幼体。正面蜥死亡后，逆序沿同一路线撤到起点。 | Start (7, 0.735, 11.3), Bank (3.7, 0.735, 11.3), WaterEntry (3.05, 0.19, 11.3), Pressure (1.05, 0.19, 12.25) → Start (7, 0.735, 11.3), Bank (3.7, 0.735, 11.3), WaterEntry (3.05, 0.19, 11.3), Pressure (1.05, 0.19, 12.25) | 湿段 25 个样本均可游。就位距警报点约 3.20 m，退到岸上起点时约 9.05 m。 实窗 UNVERIFIED。 | m<br>UNKNOWN | ↑按岸线和相机观察重新验证通行。<br>↓按岸线和相机观察重新验证通行。 | PROPOSED / VERIFIED |
| <a id="par-encounters-opening-rescue-tegu-upstream-route"></a>**PAR-ENCOUNTERS-OPENING-RESCUE-TEGU-UPSTREAM-ROUTE**<br>白木上游泰加蜥侧翼路点<br>侧翼实际逼近掉队幼体。正面蜥死亡后，逆序沿同一路线撤到起点。 | Start (-1.55, 0.19, 1.4), Pressure (-1.15, 0.19, 8.75) → Start (-1.55, 0.19, 1.4), Pressure (-1.15, 0.19, 8.75) | 湿段 25 个样本均可游。就位距警报点约 2.85 m，退到上游起点时约 10.06 m。 实窗 UNVERIFIED。 | m<br>UNKNOWN | ↑按岸线和相机观察重新验证通行。<br>↓按岸线和相机观察重新验证通行。 | PROPOSED / VERIFIED |
| <a id="par-encounters-opening-tegu-swim-approach-speed-mps"></a>**PAR-ENCOUNTERS-OPENING-TEGU-SWIM-APPROACH-SPEED-MPS**<br>开场蜥水中接近速度<br>确认入水后沿水面游向就位点并持续面向掉队幼体。 | 2.9 → 2.9 | 同一水段用时约减半，从 4.91 s 到 2.46 s；固定帧动作检查通过。 | m/s<br>UNKNOWN | ↑更快游到就位点<br>↓水中接近持续更久 | PROPOSED / IMPLEMENTED |
| <a id="par-encounters-opening-tegu-swim-retreat-speed-mps"></a>**PAR-ENCOUNTERS-OPENING-TEGU-SWIM-RETREAT-SPEED-MPS**<br>开场蜥水中撤离速度<br>蜥受到实际咬击后，从就位点沿水面回到入水点。 | 6.0 → 6.0 | 原水段约 2.37→1.19 s，定向摄取位移帧验证；不含受击反应时间。 | m/s<br>UNKNOWN | ↑水中撤离更快<br>↓水中撤离更慢 | PROPOSED / IMPLEMENTED |
| <a id="par-encounters-p08-bite-assist_arc_degrees"></a>**PAR-ENCOUNTERS-P08-BITE-ASSIST_ARC_DEGREES**<br>P08命中容差 assist_arc_degrees<br>Forgiving full-action swept mouth and forward sector; target geometry is separate from attack tolerance. | 90.0 → 90.0 | UNVERIFIED numeric property dump; new defaults exercised in P08.4 86 behavior checks | deg<br>UNKNOWN | ↑UNKNOWN<br>↓UNKNOWN | PROPOSED / IMPLEMENTED |
| <a id="par-encounters-p08-bite-assist_range_m"></a>**PAR-ENCOUNTERS-P08-BITE-ASSIST_RANGE_M**<br>P08命中容差 assist_range_m<br>Forgiving full-action swept mouth and forward sector; target geometry is separate from attack tolerance. | 1.9 → 1.9 | UNVERIFIED numeric property dump; new defaults exercised in P08.4 86 behavior checks | m<br>UNKNOWN | ↑UNKNOWN<br>↓UNKNOWN | PROPOSED / IMPLEMENTED |
| <a id="par-encounters-p08-bite-hurtbox_mask"></a>**PAR-ENCOUNTERS-P08-BITE-HURTBOX_MASK**<br>P08实验咬击 hurtbox_mask<br>Independent P08 logic mouth sweep. Resource is sole runtime entry; no production migration. | 128 → 128 | UNVERIFIED numeric property dump; current defaults exercised by P08.2 82 behavior checks | bitmask<br>UNKNOWN | ↑UNKNOWN<br>↓UNKNOWN | PROPOSED / IMPLEMENTED |
| <a id="par-encounters-p08-bite-max_rotation_steps"></a>**PAR-ENCOUNTERS-P08-BITE-MAX_ROTATION_STEPS**<br>P08实验咬击 max_rotation_steps<br>Independent P08 logic mouth sweep. Resource is sole runtime entry; no production migration. | 128 → 128 | UNVERIFIED numeric property dump; current defaults exercised by P08.2 82 behavior checks | count<br>UNKNOWN | ↑UNKNOWN<br>↓UNKNOWN | PROPOSED / IMPLEMENTED |
| <a id="par-encounters-p08-bite-mouth_offset_m"></a>**PAR-ENCOUNTERS-P08-BITE-MOUTH_OFFSET_M**<br>P08实验咬击 mouth_offset_m<br>Independent P08 logic mouth sweep. Resource is sole runtime entry; no production migration. | Vector3(0, 0, -1.3) → Vector3(0, 0, -1.3) | UNVERIFIED numeric property dump; current defaults exercised by P08.2 82 behavior checks。O04 资源副本的 Z 根据吻端包络计算，本次为 -3.5875 m，开场实际命中通过。 | m<br>UNKNOWN | ↑UNKNOWN<br>↓UNKNOWN | PROPOSED / IMPLEMENTED |
| <a id="par-encounters-p08-bite-mouth_half_width_m"></a>**PAR-ENCOUNTERS-P08-BITE-MOUTH_HALF_WIDTH_M**<br>开场与守护母鳄咬击扫掠半宽<br>咬击左右覆盖超过游动吻端摆幅。 | 0.0 → 默认 0 m；开场及守护 2.45 m | O23 开场和守护副本母鳄=2.45 | m<br>UNKNOWN | ↑扩宽两侧覆盖，仍按正面弧和遮挡结算。<br>↓缩窄两侧覆盖。 | PROPOSED / VERIFIED |
| <a id="par-encounters-p08-bite-mouth_radius_m"></a>**PAR-ENCOUNTERS-P08-BITE-MOUTH_RADIUS_M**<br>母鳄吻端半径和前向余量<br>P08 球形吻端半径。开场与守护使用该值控制加宽扫掠的向前余量、垂直半高与采样步距。 | 0.4 → 0.4 m 默认，0.65 m 开场和守护覆盖 | O23 开场和守护副本母鳄=0.65 | m<br>UNKNOWN | ↑UNKNOWN<br>↓UNKNOWN | PROPOSED / IMPLEMENTED |
| <a id="par-encounters-p08-bite-mouth_rear_tolerance_m"></a>**PAR-ENCOUNTERS-P08-BITE-MOUTH_REAR_TOLERANCE_M**<br>母鳄吻端后缘容差<br>从采样吻端向身体收回的容差，在开场与守护也决定宽扫掠盒后缘。 | 0.25 → 0.25 m 默认，1.2 m 开场和守护覆盖 | O23 开场和守护副本母鳄=1.2 | m<br>UNKNOWN | ↑UNKNOWN<br>↓UNKNOWN | PROPOSED / IMPLEMENTED |
| <a id="par-encounters-p08-bite-rotation_step_rad"></a>**PAR-ENCOUNTERS-P08-BITE-ROTATION_STEP_RAD**<br>P08实验咬击 rotation_step_rad<br>Independent P08 logic mouth sweep. Resource is sole runtime entry; no production migration. | 0.08 → 0.08 | UNVERIFIED numeric property dump; current defaults exercised by P08.2 82 behavior checks | rad<br>UNKNOWN | ↑UNKNOWN<br>↓UNKNOWN | PROPOSED / IMPLEMENTED |
| <a id="par-encounters-p08-bite-target_radius_m"></a>**PAR-ENCOUNTERS-P08-BITE-TARGET_RADIUS_M**<br>P08命中容差 target_radius_m<br>Forgiving full-action swept mouth and forward sector; target geometry is separate from attack tolerance. | 0.16 → 0.16 | UNVERIFIED standalone numeric dump; defaults exercised in P08.2 82 behavior checks | m<br>UNKNOWN | ↑UNKNOWN<br>↓UNKNOWN | PROPOSED / IMPLEMENTED |
| <a id="par-encounters-perception_test-size-425afa61a1"></a>**PAR-ENCOUNTERS-PERCEPTION_TEST-SIZE-425AFA61A1**<br>场景属性：size<br>配置SubResource/ObserverShape的size；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → Vector3(1, 0.65, 1.2) | UNVERIFIED | m（当前世界坐标约定）<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-encounters-perception_test-size-5f9c3d9d7e"></a>**PAR-ENCOUNTERS-PERCEPTION_TEST-SIZE-5F9C3D9D7E**<br>场景属性：size<br>配置SubResource/MotherMesh的size；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → Vector3(1.6, 0.55, 2.8) | UNVERIFIED | m（当前世界坐标约定）<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-encounters-perception_test-size-8b7ea321b6"></a>**PAR-ENCOUNTERS-PERCEPTION_TEST-SIZE-8B7EA321B6**<br>场景属性：size<br>配置SubResource/WaterMesh的size；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → Vector3(95, 0.1, 75) | UNVERIFIED | m（当前世界坐标约定）<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-encounters-perception_test-size-97b2131c3a"></a>**PAR-ENCOUNTERS-PERCEPTION_TEST-SIZE-97B2131C3A**<br>场景属性：size<br>配置Camera的size；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → 32.0 | UNVERIFIED | m（当前世界坐标约定）<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-encounters-perception_test-size-d2af613a33"></a>**PAR-ENCOUNTERS-PERCEPTION_TEST-SIZE-D2AF613A33**<br>场景属性：size<br>配置SubResource/ObserverMesh的size；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → Vector3(1, 0.65, 1.2) | UNVERIFIED | m（当前世界坐标约定）<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |

### 类别 J

| ID／名称／用途 | 默认 → 当前实现 | 运行时有效值 | 单位／范围 | 增大／减小 | 设计／实现状态 |
|---|---|---|---|---|---|
| <a id="par-encounters-combat_resolver-obstacle_mask"></a>**PAR-ENCOUNTERS-COMBAT_RESOLVER-OBSTACLE_MASK**<br>实体障碍查询位标<br>配置实体障碍查询位标；适用对象与分支见来源、使用条件和关联公式。 | 5 → 5 | Main/CombatResolver=5; J06_ISOLATED_REAL_TERRAIN_NOT_MAIN=5; MAIN_COMPOSED_J01_J07_REAL_TERRAIN_KEYBOARD_NO_HARDWARE=5 | bitmask（位标）<br>N/A…N/A | ↑N/A（编码/选择值，不能按大或小调平衡）<br>↓N/A（编码/选择值，不能按大或小调平衡） | UNKNOWN / VERIFIED |
| <a id="par-encounters-enemy-obstacle_mask"></a>**PAR-ENCOUNTERS-ENEMY-OBSTACLE_MASK**<br>实体障碍查询位标<br>配置实体障碍查询位标；适用对象与分支见来源、使用条件和关联公式。 | 1 → 1 | Main/EnemyPlaceholder=1 | bitmask（位标）<br>N/A…N/A | ↑N/A（编码/选择值，不能按大或小调平衡）<br>↓N/A（编码/选择值，不能按大或小调平衡） | UNKNOWN / VERIFIED |
| <a id="par-encounters-noise_emitter-swim_interval"></a>**PAR-ENCOUNTERS-NOISE_EMITTER-SWIM_INTERVAL**<br>移动水声发送间隔<br>配置移动水声发送间隔；适用对象与分支见来源、使用条件和关联公式。 | 0.4 → 0.4 | Main/NoiseEmitter=0.4 | bitmask（位标）<br>N/A…N/A | ↑N/A（编码/选择值，不能按大或小调平衡）<br>↓N/A（编码/选择值，不能按大或小调平衡） | UNKNOWN / VERIFIED |
| <a id="par-encounters-p09-bite-mouth_offset_m"></a>**PAR-ENCOUNTERS-P09-BITE-MOUTH_OFFSET_M**<br>mouth_offset_m（P09实验）<br>Experimental P09 mouth proxy reused by the P11/P12 pairing lab, including the water pairing | Inherited bite_settings.gd mouth_offset_m=Vector3(0,0,-1.3); this P09 Resource explicitly overrides it → Vector3(-0.004741446, 0.038516426, -0.581660509) | P09 land pounce and P12 Jaguar surface bite confirm one unobstructed hit; visual/hardware UNVERIFIED. | m (actor local)<br>N/A mixed units…N/A mixed units | ↑Depends on the selected field; no monotonic difficulty claim<br>↓Depends on the selected field; no monotonic difficulty claim | PROPOSED / IMPLEMENTED |
| <a id="par-encounters-p10-tegu-attack_profile"></a>**PAR-ENCOUNTERS-P10-TEGU-ATTACK_PROFILE**<br>泰加蜥短扑时序与累计轨迹<br>P10 independent Tegu experiment | N/A; experiment resource or exported property is the single tuning source → [0.10,0.10,0.35] s and 0.32 m forward range shared by ground and surface. Surface selects swim_lunge_short and uses the same cumulative land knots. | Existing 0.55 s short-lunge clock restored. Verified P10 swept contact and Main warning-to-surface-lunge. | s / m / normalized phase<br>N/A…N/A | ↑Depends on field<br>↓Depends on field | PROPOSED / IMPLEMENTED |
| <a id="par-encounters-p10-tegu-mouth_proxy"></a>**PAR-ENCOUNTERS-P10-TEGU-MOUTH_PROXY**<br>泰加蜥短扑嘴域<br>P10 independent Tegu experiment | N/A; experiment resource or exported property is the single tuning source → Offset (0,0.06,-0.57); sweep radius .09; forward assist range zero; rear tolerance .09; lab target radius .09. | Ground offset (0,0.06,-0.57) m; surface Y adds the P10.1 display lift to 0.16 m. Sweep radius, assist range, rear tolerance and target radius retain their resource values. | m<br>N/A…N/A | ↑Depends on field<br>↓Depends on field | PROPOSED / IMPLEMENTED |
| <a id="par-encounters-perception_component-occluder_mask"></a>**PAR-ENCOUNTERS-PERCEPTION_COMPONENT-OCCLUDER_MASK**<br>视线遮挡查询位标<br>配置视线遮挡查询位标；适用对象与分支见来源、使用条件和关联公式。 | 4 → 4 | Main/EnemyPlaceholder/PerceptionComponent=4; Main/Jaguar/PerceptionComponent=5 | bitmask（位标）<br>N/A…N/A | ↑N/A（编码/选择值，不能按大或小调平衡）<br>↓N/A（编码/选择值，不能按大或小调平衡） | UNKNOWN / OVERRIDDEN |
| <a id="par-encounters-perception_test-collision_layer-17852b2de3"></a>**PAR-ENCOUNTERS-PERCEPTION_TEST-COLLISION_LAYER-17852B2DE3**<br>场景属性：collision_layer<br>配置Observer的collision_layer；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → 4 | UNVERIFIED | bitmask（位标）<br>N/A…N/A | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-encounters-perception_test-collision_mask-01d5cbfb80"></a>**PAR-ENCOUNTERS-PERCEPTION_TEST-COLLISION_MASK-01D5CBFB80**<br>相机障碍查询位标<br>配置相机障碍查询位标；适用对象与分支见来源、使用条件和关联公式。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → 0 | UNVERIFIED | bitmask（位标）<br>N/A…N/A | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-encounters-perception_test-layer-74e0e84087"></a>**PAR-ENCOUNTERS-PERCEPTION_TEST-LAYER-74E0E84087**<br>场景属性：layer<br>配置DebugOverlay的layer；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → 10 | UNVERIFIED | bitmask（位标）<br>N/A…N/A | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |

### 类别 K

| ID／名称／用途 | 默认 → 当前实现 | 运行时有效值 | 单位／范围 | 增大／减小 | 设计／实现状态 |
|---|---|---|---|---|---|
| <a id="par-encounters-perception_test-albedo_color-0f0721b6b5"></a>**PAR-ENCOUNTERS-PERCEPTION_TEST-ALBEDO_COLOR-0F0721B6B5**<br>场景属性：albedo_color<br>配置SubResource/Orange的albedo_color；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → Color(0.92, 0.28, 0.055, 1) | UNVERIFIED | RGBA分量<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-encounters-perception_test-albedo_color-ab296515e5"></a>**PAR-ENCOUNTERS-PERCEPTION_TEST-ALBEDO_COLOR-AB296515E5**<br>场景属性：albedo_color<br>配置SubResource/Cyan的albedo_color；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → Color(0.06, 0.25, 0.4, 1) | UNVERIFIED | RGBA分量<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-encounters-perception_test-albedo_color-f36953f07f"></a>**PAR-ENCOUNTERS-PERCEPTION_TEST-ALBEDO_COLOR-F36953F07F**<br>场景属性：albedo_color<br>配置SubResource/WaterMaterial的albedo_color；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → Color(0.035, 0.12, 0.18, 1) | UNVERIFIED | RGBA分量<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-encounters-perception_test-current-062fba02ac"></a>**PAR-ENCOUNTERS-PERCEPTION_TEST-CURRENT-062FBA02AC**<br>场景属性：current<br>配置Camera的current；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → true | UNVERIFIED | N/A（开关）<br>N/A…N/A | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-encounters-perception_test-light_energy-eb62cb6e6b"></a>**PAR-ENCOUNTERS-PERCEPTION_TEST-LIGHT_ENERGY-EB62CB6E6B**<br>场景属性：light_energy<br>配置Sun的light_energy；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → 1.6 | UNVERIFIED | UNKNOWN<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-encounters-perception_test-offset_left-f7dd8b1914"></a>**PAR-ENCOUNTERS-PERCEPTION_TEST-OFFSET_LEFT-F7DD8B1914**<br>场景属性：offset_left<br>配置DebugOverlay/Panel的offset_left；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → 16.0 | UNVERIFIED | UNKNOWN<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-encounters-perception_test-offset_top-e3faaf221f"></a>**PAR-ENCOUNTERS-PERCEPTION_TEST-OFFSET_TOP-E3FAAF221F**<br>场景属性：offset_top<br>配置DebugOverlay/Panel的offset_top；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → 16.0 | UNVERIFIED | UNKNOWN<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-encounters-perception_test-position-1ca2ba99cf"></a>**PAR-ENCOUNTERS-PERCEPTION_TEST-POSITION-1CA2BA99CF**<br>场景属性：position<br>配置MotherPlaceholder的position；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → Vector3(-5, 0.35, -28) | UNVERIFIED | 混合/世界坐标；分量见源属性语义<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-encounters-perception_test-position-226ea870ee"></a>**PAR-ENCOUNTERS-PERCEPTION_TEST-POSITION-226EA870EE**<br>场景属性：position<br>配置Observer的position；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → Vector3(-13, 0.35, -28) | UNVERIFIED | 混合/世界坐标；分量见源属性语义<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-encounters-perception_test-position-284a27712e"></a>**PAR-ENCOUNTERS-PERCEPTION_TEST-POSITION-284A27712E**<br>场景属性：position<br>配置Water的position；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → Vector3(-0.5, -0.24, -22.5) | UNVERIFIED | 混合/世界坐标；分量见源属性语义<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-encounters-perception_test-projection-d561923055"></a>**PAR-ENCOUNTERS-PERCEPTION_TEST-PROJECTION-D561923055**<br>场景属性：projection<br>配置Camera的projection；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → 1 | UNVERIFIED | UNKNOWN<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-encounters-perception_test-rotation-fe813052ff"></a>**PAR-ENCOUNTERS-PERCEPTION_TEST-ROTATION-FE813052FF**<br>场景属性：rotation<br>配置Sun的rotation；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → Vector3(-0.9, -0.4, 0) | UNVERIFIED | 混合/世界坐标；分量见源属性语义<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-encounters-perception_test-theme_override_font_sizes_font_size-5a7b8760ea"></a>**PAR-ENCOUNTERS-PERCEPTION_TEST-THEME_OVERRIDE_FONT_SIZES_FONT_SIZE-5A7B8760EA**<br>场景属性：theme_override_font_sizes/font_size<br>配置DebugOverlay/Panel/Status的theme_override_font_sizes/font_size；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → 18 | UNVERIFIED | UNKNOWN<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |

### 本系统公式与计算案例

下列例子是说明运算步骤，不是新批准的设计值。每个公式的参数依赖由FORMULAS.json中的Parameter ID关联；同一参数修改后必须复核所有引用它的公式。

#### F-P12-JAGUAR-SURFACE-BITE — 水面豹咬的片段时钟与根位移



计算顺序：phase_seconds=[load, close-load, duration-close]; water_knot=land_knot-Vector3.UP*land_knot.y

取整：动作时长按浮点运算，采样跟随物理 tick。。限制：仅水面配对。前冲受地形和动物核心阻挡，保持原嘴域、受击净空和距离限制。。条件：P11/P12 咬合实验场的第六组配对。。

例子：已有 .50 s 蓄力、.68 s 闭颌及 1.0 s 总时长，分段为 .50/.18/.32 s。投影终点为 2 m 前方，实际行进受碰撞限制。

输入参数ID：PAR-PRESENTATION-P09-BITE_LOAD_METADATA、PAR-WORLD-P09-POUNCE-PROFILE、PAR-ENCOUNTERS-P09-BITE-MOUTH_OFFSET_M。输出是上述表达式的结果；不是另一个独立维护的配置值。

代码来源：resources/animal/jaguar_p09_v1.tres resources/animal/p09_pounce_profile.tres scripts/animal/bite_reaction_lab.gd scripts/animal/bite_adapter.gd。公式状态：PROPOSED；IMPLEMENTED_TARGETED_CHECKS。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。

#### F-P10-TEGU-MOTION — 泰加蜥路径减速、实际步态与短扑同钟

原 AI 路线决策产生朝向及速度意向，实体碰撞后的位置和连续越区时间决定原退出语义。步态取实际前进速度，攻击同钟推进显式轨迹与嘴域查询。

计算顺序：request_mps=min(ai_speed_mps,medium_max_mps,sqrt(2*medium_braking_mps2*aim_range_m),aim_range_m/dt); land_speed=move_toward(last_speed,request_mps,rate_mps2*dt); cycle_hz=abs(measured_velocity dot forward)/(mixed_stride_m*display_scale); duration_s=sum(phases_seconds); displacement=locked_basis*(cumulative(t)-cumulative(prev)); surface_mouth_y=base_mouth_y+surface_reveal_m; exit=abandoned AND arrived AND continuous_outside>=resolved_seconds

取整：Float32 authored profile marks; normalized phase [0,1]; collision before contact。限制：One complete authored map approach and exit verified. Visual and hardware UNVERIFIED.。条件：Independent P10 lab, P07 visuals, and Main with use_tegu_p10; no new production tuning values.。

例子：0.10 + 0.10 + 0.35 = 0.55 s; surface mouth Y=0.06+0.10=0.16 m. Tested D–G approach traveled 69.06 m; confirmed E exit ended within the original 0.04 m tolerance.

输入参数ID：PAR-PRESENTATION-P10-TEGU-CLIP_METADATA、PAR-PRESENTATION-P10-TEGU-REVIEW_SCALES、PAR-ENCOUNTERS-P10-TEGU-ATTACK_PROFILE、PAR-ENCOUNTERS-P10-TEGU-MOUTH_PROXY、PAR-ENCOUNTERS-ENEMY-WANDER_SPEED、PAR-ENCOUNTERS-ENEMY-APPROACH_SPEED、PAR-ENCOUNTERS-ENEMY-FLEE_SPEED、PAR-ENCOUNTERS-ENEMY-WAYPOINT_TOLERANCE、PAR-WORLD-P07-WATER-SPEED_MPS、PAR-WORLD-P07-WATER-ACCELERATION_MPS2、PAR-ENCOUNTERS-ENEMY-MOVEMENT_ALIGNMENT_DEGREES、PAR-ENCOUNTERS-ENEMY-MOVEMENT_TURN_DEGREES_PER_SECOND、PAR-ENCOUNTERS-ENEMY-RESOLVED_SECONDS、PAR-PRESENTATION-P10-TEGU-SURFACE_REVEAL_M。输出是上述表达式的结果；不是另一个独立维护的配置值。

代码来源：scripts/animal/tegu_motor.gd scripts/animal/tegu_ai_port.gd scripts/animal/tegu_clip_builder.gd scripts/animal/tegu_combat.gd resources/animal/p10_short_lunge_profile.tres scripts/animal/tegu_lab.gd scripts/core/game_loop.gd tests/main_tegu_p10_test.gd。公式状态：PROPOSED；IMPLEMENTED_TARGETED_CHECKS。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。

#### F-COMBAT-CYCLE — 攻击时段与冷却合并

前摇、生效和恢复时段会合计；冷却不能比整个动作更短。

计算顺序：duration=max(0.01,windup+active+recovery); remaining=max(attack_cooldown,duration); elapsed>=windup时仅resolve一次; 输入层还要求双释放/网关冷却

取整：时间按非负dt累加，>=比较，结果受物理帧量化。限制：以表达式中的clamp/min/max及使用条件为准。条件：当前源码分支；动态场景结果不据此冒充实测。

例子：默认动作合计0.78s，冷却0.8s，所以战斗层最短间隔0.8s；改恢复到0.7s则合计1.03s，冷却也至少1.03s。

输入参数ID：PAR-ENCOUNTERS-COMBAT_RESOLVER-WINDUP_SECONDS、PAR-ENCOUNTERS-COMBAT_RESOLVER-ACTIVE_SECONDS、PAR-ENCOUNTERS-COMBAT_RESOLVER-RECOVERY_SECONDS、PAR-ENCOUNTERS-COMBAT_RESOLVER-ATTACK_COOLDOWN、PAR-INPUT-INPUT_GATEWAY-ATTACK_COOLDOWN。输出是上述表达式的结果；不是另一个独立维护的配置值。

代码来源：scripts/level01/combat_resolver.gd:request_attack/_duration/advance。公式状态：UNKNOWN；UNVERIFIED（除另列启动采样值外）。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。

#### F-COMBAT-ARC — 当前距离、正面弧和遮挡命中

只有生效时仍在范围内、在正面并且没有实体挡住，才交给目标处理命中。

计算顺序：3D_distance<=attack_radius; horizontal_forward·horizontal_offset>=cos(deg_to_rad(arc_degrees/2)); ray无遮挡; 同attack_id/attacker_id目标去重

取整：浮点计算；未显式取整。限制：以表达式中的clamp/min/max及使用条件为准。条件：当前源码分支；动态场景结果不据此冒充实测。

例子：90°扇形对应左右各45°、点积门槛约0.7071；语义强度0.5/1不是扣血数值，弱敌一次有效命中即走死亡流程，旧Jaguar不扣血。

输入参数ID：PAR-ENCOUNTERS-COMBAT_RESOLVER-ATTACK_RADIUS、PAR-ENCOUNTERS-COMBAT_RESOLVER-ARC_DEGREES、PAR-ENCOUNTERS-COMBAT_RESOLVER-OBSTACLE_MASK、PAR-ENCOUNTERS-COMBAT_RESOLVER-WEAK_STRENGTH、PAR-ENCOUNTERS-COMBAT_RESOLVER-STRONG_STRENGTH。输出是上述表达式的结果；不是另一个独立维护的配置值。

代码来源：scripts/level01/combat_resolver.gd:_resolve。公式状态：UNKNOWN；UNVERIFIED（除另列启动采样值外）。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。

#### F-AI-SIGHT — 视觉怀疑增长、衰减与迟滞

看清身体任一采样点就增长怀疑，近距离更快；进入和退出门槛不同，防止状态抖动。

计算顺序：visible需视距/视锥/射线通过; gain=near_gain if d<=near_distance else sight_gain; suspicion=min(100,suspicion+gain*clamp(cover,0.05,2)*dt); 无新视听且超过decay_delay后max(0,suspicion-decay_rate*dt); confirm需视觉且>=confirm_enter，失线超过grace或低于confirm_exit清除

取整：浮点计算；未显式取整。限制：以表达式中的clamp/min/max及使用条件为准。条件：当前源码分支；动态场景结果不据此冒充实测。

例子：从0到确认80，非近距且持续无遮挡：普通cover=1约0.667s，B=.55约1.212s，C=1.2约0.556s；不含先转身/入视距的时间。

输入参数ID：PAR-ENCOUNTERS-PERCEPTION_COMPONENT-SIGHT_DISTANCE、PAR-ENCOUNTERS-PERCEPTION_COMPONENT-FOV_DEGREES、PAR-ENCOUNTERS-PERCEPTION_COMPONENT-SIGHT_GAIN、PAR-ENCOUNTERS-PERCEPTION_COMPONENT-NEAR_DISTANCE、PAR-ENCOUNTERS-PERCEPTION_COMPONENT-NEAR_GAIN、PAR-ENCOUNTERS-PERCEPTION_COMPONENT-CONFIRM_ENTER、PAR-ENCOUNTERS-PERCEPTION_COMPONENT-CONFIRM_EXIT、PAR-ENCOUNTERS-PERCEPTION_COMPONENT-CONFIRMATION_GRACE、PAR-ENCOUNTERS-PERCEPTION_COMPONENT-DECAY_RATE、PAR-ENCOUNTERS-PERCEPTION_COMPONENT-DECAY_DELAY、PAR-ENCOUNTERS-PERCEPTION_COMPONENT-SUSPICIOUS_ENTER、PAR-ENCOUNTERS-PERCEPTION_COMPONENT-SUSPICIOUS_EXIT、PAR-ENCOUNTERS-PERCEPTION_COMPONENT-INVESTIGATE_ENTER、PAR-ENCOUNTERS-PERCEPTION_COMPONENT-INVESTIGATE_EXIT、PAR-WORLD-SEMANTIC_ZONE-COVER_MULTIPLIER。输出是上述表达式的结果；不是另一个独立维护的配置值。

代码来源：scripts/level01/perception_component.gd:observe/_update_state。公式状态：UNKNOWN；UNVERIFIED（除另列启动采样值外）。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。

#### F-AI-HEARING — 水声分档及听声怀疑

实际移动速度决定水声档，区域改变传播半径；听到声音只调查事件发生位置，不能直接确认母体。

计算顺序：slow if v<=slow_speed; fast if v>=fast_speed; else normal; radius=max(0,base_radius*noise_multiplier); intensity=.25/.6/1; hearing_delta=hearing_gain*intensity*lerp(1,.4,d/radius); suspicion=max(old,min(confirm_enter-1,old+delta))

取整：浮点计算；未显式取整。限制：以表达式中的clamp/min/max及使用条件为准。条件：当前源码分支；动态场景结果不据此冒充实测。

例子：快速基础15m，在C倍率1.35时半径20.25m，在B倍率.65时9.75m；听觉上限通常79，不等于视觉确认。

输入参数ID：PAR-ENCOUNTERS-NOISE_EMITTER-SLOW_SPEED、PAR-ENCOUNTERS-NOISE_EMITTER-FAST_SPEED、PAR-ENCOUNTERS-NOISE_EMITTER-SLOW_RADIUS、PAR-ENCOUNTERS-NOISE_EMITTER-NORMAL_RADIUS、PAR-ENCOUNTERS-NOISE_EMITTER-FAST_RADIUS、PAR-ENCOUNTERS-NOISE_EMITTER-ATTACK_RADIUS、PAR-ENCOUNTERS-NOISE_EMITTER-SWIM_INTERVAL、PAR-ENCOUNTERS-NOISE_EMITTER-ATTACK_INTERVAL、PAR-ENCOUNTERS-PERCEPTION_COMPONENT-HEARING_GAIN、PAR-ENCOUNTERS-PERCEPTION_COMPONENT-CONFIRM_ENTER、PAR-WORLD-SEMANTIC_ZONE-NOISE_MULTIPLIER。输出是上述表达式的结果；不是另一个独立维护的配置值。

代码来源：scripts/level01/noise_emitter.gd:sample；perception_component.gd:hear_noise。公式状态：UNKNOWN；UNVERIFIED（除另列启动采样值外）。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。

#### F-AI-ROUTESCORE — 弱敌入口评分与失败学习

弱敌比较路线长度、靠近已知母体的风险、暴露与失败记忆；不是纯随机换路。

计算顺序：clearance=max(block_radius,effective_block_distance+safety_margin); n=max(1,ceil(segment_length/sample_distance)); score=sum(length)+sum(length/n*(max(0,1-distance/caution_distance)*risk_weight+exposed*exposure_weight)); 再加失败惩罚和换入口成本

取整：路线采样数ceil，至少1；示例假定整段风险相同，真实逐点累计。限制：以表达式中的clamp/min/max及使用条件为准。条件：当前源码分支；动态场景结果不据此冒充实测。

例子：当前守卫避让半径max(3,5+.5)=5.5m。10m路线在距离6m处且无遮挡，风险加成约10*((1-6/12)*2+.4)=14，连同基础路长24，再加失败20/换路2（若适用）。

输入参数ID：PAR-ENCOUNTERS-ENEMY-APPROACH_BLOCK_RADIUS、PAR-ENCOUNTERS-ENEMY-EFFECTIVE_BLOCK_DISTANCE、PAR-ENCOUNTERS-ENEMY-APPROACH_SAFETY_MARGIN、PAR-ENCOUNTERS-ENEMY-APPROACH_SAMPLE_DISTANCE、PAR-ENCOUNTERS-ENEMY-APPROACH_CAUTION_DISTANCE、PAR-ENCOUNTERS-ENEMY-APPROACH_RISK_WEIGHT、PAR-ENCOUNTERS-ENEMY-APPROACH_EXPOSURE_WEIGHT、PAR-ENCOUNTERS-ENEMY-APPROACH_FAILURE_PENALTY、PAR-ENCOUNTERS-ENEMY-APPROACH_SWITCH_COST、PAR-ENCOUNTERS-ENEMY-APPROACH_FAILURE_MEMORY_SECONDS、PAR-ENCOUNTERS-ENEMY-APPROACH_FAILURE_RESET_DISTANCE。输出是上述表达式的结果；不是另一个独立维护的配置值。

代码来源：scripts/behavior/tegu_approach.gd:clearance/_score/choose。公式状态：UNKNOWN；UNVERIFIED（除另列启动采样值外）。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。

#### F-AI-RESOLVE — 弱敌解除的复合条件

逃远一次不算解除，必须放弃、到退出点，并在危险圈外连续停留。

计算顺序：resolved=abandoned AND at_exit AND outside_timer>=resolved_seconds; 回到危险圈清outside_timer; 实际接近达到max_approach_attempts则不启动下一轮

取整：浮点计算；未显式取整。限制：以表达式中的clamp/min/max及使用条件为准。条件：当前源码分支；动态场景结果不据此冒充实测。

例子：默认3次包含首次接近，不是再额外重试3次；危险圈外2.9秒后返回圈内，确认计时从零开始。

输入参数ID：PAR-ENCOUNTERS-ENEMY-NEST_DANGER_RADIUS、PAR-ENCOUNTERS-ENEMY-RESOLVED_SECONDS、PAR-ENCOUNTERS-ENEMY-MAX_APPROACH_ATTEMPTS、PAR-ENCOUNTERS-ENEMY-MAX_BLOCKED_ATTEMPTS、PAR-ENCOUNTERS-ENEMY-ABANDON_PRESSURE_SECONDS、PAR-ENCOUNTERS-ENEMY-ATTACK_PREPARE_SECONDS。输出是上述表达式的结果；不是另一个独立维护的配置值。

代码来源：scripts/behavior/enemy.gd:_update_exit/advance。公式状态：UNKNOWN；UNVERIFIED（除另列启动采样值外）。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。

#### F-J04-PERCEPTION — J04连续视觉、声音快照与置信度

复用真实体点射线；声音不确认目标/不写视觉位置；水花命中和水声分别调用

计算顺序：visible=range && FOV && any clear body ray && !interference; continuous=visible?continuous+max(dt,0):0; confirmed=visible && continuous>=max(confirm_seconds,0); radius=loudness*max(zone_multiplier,0); age=now-timestamp; heard=max(0,clamp(confidence,0,1)*(1-distance/radius)*(blocked?clamp(sound_occlusion,0,1):1)-age*max(decay,0)); memory=max(0,memory-max(dt,0)*max(decay,0)); known=max(seen,heard)

取整：float, no integer rounding。限制：confidence [0,1]; nonnegative time/radius/decay; no hidden target position from hearing。条件：J04 isolated scene; explicit shared monotonic seconds; no Main integration。

例子：At distance6, radius15, confidence1, age0: clear=.6; occluded .35 => .21; after1s decay .15 => .06. Continuous .35+.35 confirms; intervening occlusion resets to0.

输入参数ID：PAR-ENCOUNTERS-JAGUAR_PERCEPTION-CONFIDENCE_DECAY、PAR-ENCOUNTERS-JAGUAR_PERCEPTION-CONFIRMATION_SECONDS、PAR-ENCOUNTERS-JAGUAR_PERCEPTION-FOV_DEGREES、PAR-ENCOUNTERS-JAGUAR_PERCEPTION-NOISE_LIFETIME、PAR-ENCOUNTERS-JAGUAR_PERCEPTION-OCCLUDER_MASK、PAR-ENCOUNTERS-JAGUAR_PERCEPTION-SIGHT_DISTANCE、PAR-ENCOUNTERS-JAGUAR_PERCEPTION-SOUND_OCCLUSION、PAR-ENCOUNTERS-JAGUAR_PERCEPTION-SPLASH_ANGLE、PAR-ENCOUNTERS-JAGUAR_PERCEPTION-SPLASH_RANGE、PAR-ENCOUNTERS-PERCEPTION_COMPONENT-EYE_OFFSET、PAR-ENCOUNTERS-PERCEPTION_COMPONENT-BODY_SAMPLES、PAR-ENCOUNTERS-NOISE_EMITTER-SLOW_RADIUS、PAR-ENCOUNTERS-NOISE_EMITTER-NORMAL_RADIUS、PAR-ENCOUNTERS-NOISE_EMITTER-FAST_RADIUS、PAR-ENCOUNTERS-NOISE_EMITTER-ATTACK_RADIUS、PAR-ENCOUNTERS-NOISE_EMITTER-MINIMUM_SPEED、PAR-ENCOUNTERS-NOISE_EMITTER-SLOW_SPEED、PAR-ENCOUNTERS-NOISE_EMITTER-FAST_SPEED、PAR-ENCOUNTERS-NOISE_EMITTER-SWIM_INTERVAL、PAR-ENCOUNTERS-NOISE_EMITTER-SWIM_INTENSITIES、PAR-WORLD-SEMANTIC_ZONE-NOISE_MULTIPLIER。输出是上述表达式的结果；不是另一个独立维护的配置值。

代码来源：jaguar_perception.gd / jaguar_event_memory.gd / shared perception_component.gd / noise_emitter.gd。公式状态：PROPOSED；43 isolated checks passed; gameplay/manual UNVERIFIED。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。

#### F-J05-INVESTIGATE — J05声音调查优先级与有限检查

仅保存已听声源；真实视觉确认独占中断；不冒充SEARCH

计算顺序：interest=clamp(heard_confidence,0,1)*loudness/(loudness+max(.01,loudness_scale))*clamp(1-age/max(.01,noise_lifetime),0,1); accept=candidate>max(0,minimum_interest) && candidate>=current_interest && reachable; timeout=elapsed>=max(.1,investigation_seconds); check=max(.1,check_seconds); movement=J03 explicit clue slowdown/sweep

取整：float, no integer time rounding; 3 nearby samples is existing Motion sampler cap, not new search system。限制：future/nonfinite/expired/zero confidence rejected; per-check floor .1s; no dynamic player lookup; 0 reachable neighbors remains bounded。条件：Independent lab; explicit monotonic clock; heard confidence already attenuated by Perception。

例子：loudness60, effective confidence.5, scale12, lifetime6: fresh interest=.416667; age3 => .208333; age6 =>0. Default total60s/check2s; slow speed1.2u/s needs about32s for38u before nearby checks.

输入参数ID：PAR-ENCOUNTERS-JAGUAR_INVESTIGATE-CHECK_SECONDS、PAR-ENCOUNTERS-JAGUAR_INVESTIGATE-INVESTIGATION_SECONDS、PAR-ENCOUNTERS-JAGUAR_INVESTIGATE-LOUDNESS_SCALE、PAR-ENCOUNTERS-JAGUAR_INVESTIGATE-MINIMUM_INTEREST、PAR-ENCOUNTERS-JAGUAR_MOTION-WAYPOINT_TOLERANCE、PAR-ENCOUNTERS-JAGUAR_MOTION-SEARCH_OFFSET、PAR-TERRITORY-JAGUAR_ROUTINE-ACCELERATION、PAR-TERRITORY-JAGUAR_ROUTINE-BLOCKED_SECONDS、PAR-TERRITORY-JAGUAR_ROUTINE-MINIMUM_SPEED_RATIO、PAR-TERRITORY-JAGUAR_ROUTINE-SLOWDOWN_DISTANCE、PAR-TERRITORY-JAGUAR_ROUTINE-STALK_SPEED、PAR-TERRITORY-JAGUAR_ROUTINE-TURN_SPEED、PAR-ENCOUNTERS-JAGUAR_PERCEPTION-NOISE_LIFETIME。输出是上述表达式的结果；不是另一个独立维护的配置值。

代码来源：jaguar_investigate.gd / jaguar_routine.gd / jaguar_motion.gd / jaguar_perception.gd。公式状态：PROPOSED；32 checks / real terrain defaults; Main/manual/hardware UNVERIFIED。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。

#### F-J06-ENCOUNTER — J06母体遭遇与单次攻击保护



计算顺序：continuous_true_vision >= confirmation_seconds; Chase iff distance <= max(0,chase_distance); repath every max(.01,repath_seconds); attack within attack_radius, arc and clear ray; cycle=max(.01,windup+active+recovery,attack_cooldown); protection=max(0,protection_seconds)

取整：float seconds/units; integer monotonic attack_id; no integer time rounding。限制：Jaguar-specific lab and production scene overrides only; mother/shared defaults unchanged; no collider contact callback damage; no lunge through geometry; loss grace/search governed by F-J07-SEARCH。条件：Single owner: observe then Encounter.advance, never separately advance Investigation/Resolver/Receiver; MotherReceiver bound to mother only。

例子：J06 resolver .7 + 0 + 2 = 2.7s cycle, max with cooldown2.7 =2.7; hit at .7, recovery2s; protection1s; IDs consumed even while protected; original Main .15/.18/.45/.8 unchanged.

输入参数ID：PAR-ENCOUNTERS-COMBAT_RESOLVER-ATTACK_RADIUS、PAR-ENCOUNTERS-COMBAT_RESOLVER-ARC_DEGREES、PAR-ENCOUNTERS-COMBAT_RESOLVER-WINDUP_SECONDS、PAR-ENCOUNTERS-COMBAT_RESOLVER-ACTIVE_SECONDS、PAR-ENCOUNTERS-COMBAT_RESOLVER-RECOVERY_SECONDS、PAR-ENCOUNTERS-COMBAT_RESOLVER-ATTACK_COOLDOWN、PAR-ENCOUNTERS-COMBAT_RESOLVER-STRONG_STRENGTH、PAR-ENCOUNTERS-COMBAT_RESOLVER-OBSTACLE_MASK、PAR-ENCOUNTERS-JAGUAR_MOTION-TERRITORY_RADIUS、PAR-ENCOUNTERS-JAGUAR_MOTION-NEST_EXCLUSION_RADIUS、PAR-ENCOUNTERS-JAGUAR_MOTION-WAYPOINT_TOLERANCE、PAR-TERRITORY-JAGUAR_TERRITORY_MAP-NEST_EXCLUSION_RADIUS、PAR-TERRITORY-JAGUAR_ROUTINE-ACCELERATION、PAR-TERRITORY-JAGUAR_ROUTINE-STALK_SPEED、PAR-TERRITORY-JAGUAR_ROUTINE-TRAVEL_SPEED、PAR-TERRITORY-JAGUAR_ROUTINE-TURN_SPEED、PAR-ENCOUNTERS-JAGUAR_PERCEPTION-CONFIRMATION_SECONDS、PAR-ENCOUNTERS-JAGUAR_PERCEPTION-FOV_DEGREES、PAR-ENCOUNTERS-JAGUAR_PERCEPTION-OCCLUDER_MASK、PAR-ENCOUNTERS-JAGUAR_PERCEPTION-SIGHT_DISTANCE、PAR-ENCOUNTERS-JAGUAR_ENCOUNTER-CHASE_DISTANCE、PAR-ENCOUNTERS-JAGUAR_ENCOUNTER-REPATH_SECONDS、PAR-ENCOUNTERS-JAGUAR_MOTHER_RECEIVER-PROTECTION_SECONDS。输出是上述表达式的结果；不是另一个独立维护的配置值。

代码来源：jaguar_encounter.gd / jaguar_mother_receiver.gd / combat_resolver.gd / jaguar_encounter_test.tscn / existing Map/Motion/Routine/Perception / scenes/level01/jaguar_actor.tscn / jaguar_actor.gd / tests/jaguar_main_test.gd。公式状态：PROPOSED；Historical32 isolated encounter checks; this integration33 real-Main and27 Search checks zero failures; visual/manual/hardware UNVERIFIED。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。

#### F-J07-SEARCH — J07 loss grace and finite snapshot search



计算顺序：unseen += dt only while not visible, reset on true visibility; begin after unseen >= max(0,lost_sight_seconds) and combat ready; elapsed includes approach; timeout at clamp(search_seconds,10,18); dwell=max(.1,check_seconds); movement=Routine._travel(dt,travel_speed)

取整：float seconds/world units; no integer time rounding; at most one physics-frame deadline overshoot。限制：Search runtime clamp10..18, lost>=0, dwell>=.1; pauses/approach count toward total; fewer than2 points possible if unreachable or approach consumes deadline; attack recovery retains its cooldown before search begins。条件：Single owner Encounter.advance; caller observes first; no direct mother transform; Main unchanged。

例子：At 60Hz: .5s hidden -> stopped LOST_SIGHT; >=.6s hidden -> MOVE_TO_LAST_KNOWN; 14s total search -> TIMEOUT; exact visual snapshot/time preserved while hidden mother moves.

输入参数ID：PAR-TERRITORY-JAGUAR_TERRITORY-SEARCH_ANCHORS-4A712C53B7、PAR-TERRITORY-JAGUAR_TERRITORY-OBSERVATION_ANCHORS-869A0B7BE0、PAR-TERRITORY-JAGUAR_TERRITORY-OBSERVATION_ANCHORS-85EB4710FC、PAR-TERRITORY-JAGUAR_TERRITORY-SEARCH_ANCHORS-F5F0A42F30、PAR-TERRITORY-JAGUAR_TERRITORY-OBSERVATION_ANCHORS-E7BF1EC9B0、PAR-TERRITORY-JAGUAR_TERRITORY-SEARCH_ANCHORS-8DEDDC02BB、PAR-TERRITORY-JAGUAR_ROUTINE-ACCELERATION、PAR-TERRITORY-JAGUAR_ROUTINE-BLOCKED_SECONDS、PAR-TERRITORY-JAGUAR_ROUTINE-GLANCE_ANGLE、PAR-TERRITORY-JAGUAR_ROUTINE-GLANCE_INTERVAL、PAR-TERRITORY-JAGUAR_ROUTINE-MINIMUM_SPEED_RATIO、PAR-TERRITORY-JAGUAR_ROUTINE-OBSERVE_SECONDS、PAR-TERRITORY-JAGUAR_ROUTINE-RANDOM_SEED、PAR-TERRITORY-JAGUAR_ROUTINE-REST_SECONDS、PAR-TERRITORY-JAGUAR_ROUTINE-SCENT_SECONDS、PAR-TERRITORY-JAGUAR_ROUTINE-SLOWDOWN_DISTANCE、PAR-TERRITORY-JAGUAR_ROUTINE-STALK_SPEED、PAR-TERRITORY-JAGUAR_ROUTINE-TRAVEL_SPEED、PAR-TERRITORY-JAGUAR_ROUTINE-TURN_SPEED、PAR-TERRITORY-JAGUAR_ROUTINE-WATER_SECONDS、PAR-ENCOUNTERS-JAGUAR_MOTION-TERRITORY_RADIUS、PAR-ENCOUNTERS-JAGUAR_MOTION-NEST_EXCLUSION_RADIUS、PAR-ENCOUNTERS-JAGUAR_MOTION-WAYPOINT_TOLERANCE、PAR-ENCOUNTERS-JAGUAR_MOTION-SEARCH_OFFSET、PAR-TERRITORY-JAGUAR_TERRITORY_MAP-NEST_EXCLUSION_RADIUS、PAR-ENCOUNTERS-JAGUAR_PERCEPTION-CONFIDENCE_DECAY、PAR-ENCOUNTERS-JAGUAR_PERCEPTION-CONFIRMATION_SECONDS、PAR-ENCOUNTERS-JAGUAR_PERCEPTION-NOISE_LIFETIME、PAR-ENCOUNTERS-JAGUAR_ENCOUNTER-LOST_SIGHT_SECONDS、PAR-ENCOUNTERS-JAGUAR_SEARCH-SEARCH_SECONDS、PAR-ENCOUNTERS-JAGUAR_SEARCH-CHECK_SECONDS。输出是上述表达式的结果；不是另一个独立维护的配置值。

代码来源：jaguar_search.gd / jaguar_encounter.gd / jaguar_routine.gd / Motion / Map / Perception。公式状态：PROPOSED；27 isolated real-terrain checks / zero failures; manual/Main/hardware UNVERIFIED。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。

#### F-J08-SPLASH — J08 targeted splash, recovery and shared noise



计算顺序：accept when cooldown==0 and not pending and zone in allowed_zones and Routes._surface(mother).y-jaguar_height<=water_height; windup=max(0,windup_seconds), cooldown=max(0,cooldown_seconds) starts at accepted press; release rechecks water; hit via existing J04 distance<=splash_range, dot>=cos(splash_angle/2), clear actual ray; visual_interference=max(old,max(0,interference_seconds)); noise_radius*zone.noise_multiplier once

取整：float seconds/world units; frame-quantized transitions, up to one physics frame overshoot per phase; whole accepted windup starts on following tick。限制：Water means allowed semantic point plus existing actual collision top at/below configured water level; no raw zone-as-water shortcut; no exact depth simulation. Full 3D distance and dot per existing J04 eye-ray hit. Reachability can prevent retreat or sound investigation.。条件：GameLoop advances ability after shared NoiseEmitter time, before Jaguar observe/Encounter, then queued hearing; no direct mother pose read by disruption beyond caster emission snapshot。

例子：60Hz default: accepted press, ~.2s windup then target hit; .4s swept retreat within 2.5s visual block; >=1s recovery observation; hidden mother -> investigate frozen splash point, stationary visible mother -> re-confirm; next accepted press >=9s after first.

输入参数ID：PAR-ENCOUNTERS-JAGUAR_PERCEPTION-SPLASH_RANGE、PAR-ENCOUNTERS-JAGUAR_PERCEPTION-SPLASH_ANGLE、PAR-ENCOUNTERS-JAGUAR_PERCEPTION-CONFIRMATION_SECONDS、PAR-ENCOUNTERS-JAGUAR_PERCEPTION-OCCLUDER_MASK、PAR-ENCOUNTERS-JAGUAR_PERCEPTION-NOISE_LIFETIME、PAR-ENCOUNTERS-JAGUAR_PERCEPTION-CONFIDENCE_DECAY、PAR-ENCOUNTERS-JAGUAR_PERCEPTION-SOUND_OCCLUSION、PAR-ENCOUNTERS-PERCEPTION_COMPONENT-EYE_OFFSET、PAR-WORLD-WAYPOINT_ROUTES-OBSTACLE_MASK、PAR-WORLD-WAYPOINT_ROUTES-JAGUAR_HEIGHT、PAR-TERRITORY-JAGUAR_ROUTINE-STALK_SPEED、PAR-TERRITORY-JAGUAR_ROUTINE-TURN_SPEED、PAR-ENCOUNTERS-SPLASH_ESCAPE-WINDUP_SECONDS、PAR-ENCOUNTERS-SPLASH_ESCAPE-INTERFERENCE_SECONDS、PAR-ENCOUNTERS-SPLASH_ESCAPE-COOLDOWN_SECONDS、PAR-ENCOUNTERS-SPLASH_ESCAPE-NOISE_RADIUS、PAR-ENCOUNTERS-SPLASH_ESCAPE-WATER_HEIGHT、PAR-ENCOUNTERS-SPLASH_ESCAPE-ALLOWED_ZONES、PAR-ENCOUNTERS-JAGUAR_DISRUPTION-RETREAT_SECONDS、PAR-ENCOUNTERS-JAGUAR_DISRUPTION-RECOVERY_SECONDS、PAR-INPUT-INPUT_GATEWAY-SPLASH_KEY。输出是上述表达式的结果；不是另一个独立维护的配置值。

代码来源：scripts/level01/splash_escape.gd / scripts/level01/splash_escape_effects.gd / scripts/level01/jaguar_disruption.gd / scripts/level01/jaguar_perception.gd / scripts/level01/jaguar_actor.gd / scripts/level01/jaguar_encounter.gd / scripts/core/input_gateway.gd / scripts/core/game_loop.gd / scripts/level01/noise_emitter.gd / tests/jaguar_splash_test.gd。公式状态：PROPOSED；35 J08 checks/0 failures and 254 related regression checks/0 failures; manual visual/audio/hardware UNVERIFIED。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。

#### F-J09-STEALTH — 两次有效伏击、首击硬直与重新接近

母体CombatResolver先验证冷却/前摇/距离/母体正面弧/障碍并交付单次impact，Jaguar再验证未确认、侧后角及重新接近。

计算顺序：required=max(2,required_hits); rear_dot>=cos(deg_to_rad(clamp(ambush_angle,0,180)*.5))-1e-6; count+=1; stagger=max(0,stagger_seconds); wounded_check=base_check*clamp(alert_check_scale,.1,1); pause=max(.1,wounded_check)

取整：required_hits integer; floats otherwise; coincident horizontal positions rejected; 1e-6 cone dot numerical tolerance。限制：See expression; required minimum2 prevents one-hit kill via Inspector。条件：Production Jaguar trusted semantic receiver; no HP/hardware API。

例子：Rear unconfirmed in2.8m with valid mother arc and clear ray ->1/2; stationary repeat rejects; depart unseen beyond2.8m then reapproach during Search ->2/2 DEAD. Frontal/confirmed/cover reject.

输入参数ID：PAR-ENCOUNTERS-COMBAT_RESOLVER-ATTACK_RADIUS、PAR-ENCOUNTERS-COMBAT_RESOLVER-ARC_DEGREES、PAR-ENCOUNTERS-COMBAT_RESOLVER-WINDUP_SECONDS、PAR-ENCOUNTERS-COMBAT_RESOLVER-ACTIVE_SECONDS、PAR-ENCOUNTERS-COMBAT_RESOLVER-RECOVERY_SECONDS、PAR-ENCOUNTERS-COMBAT_RESOLVER-ATTACK_COOLDOWN、PAR-ENCOUNTERS-COMBAT_RESOLVER-WEAK_STRENGTH、PAR-ENCOUNTERS-COMBAT_RESOLVER-STRONG_STRENGTH、PAR-ENCOUNTERS-COMBAT_RESOLVER-OBSTACLE_MASK、PAR-ENCOUNTERS-JAGUAR_SEARCH-CHECK_SECONDS、PAR-ENCOUNTERS-JAGUAR_STEALTH_HEALTH-REQUIRED_HITS、PAR-ENCOUNTERS-JAGUAR_STEALTH_HEALTH-STAGGER_SECONDS、PAR-ENCOUNTERS-JAGUAR_STEALTH_HEALTH-AMBUSH_ANGLE、PAR-ENCOUNTERS-JAGUAR_STEALTH_HEALTH-ALERT_CHECK_SCALE、PAR-ENCOUNTERS-JAGUAR_PERCEPTION-CONFIRMATION_SECONDS、PAR-ENCOUNTERS-SPLASH_ESCAPE-INTERFERENCE_SECONDS、PAR-ENCOUNTERS-JAGUAR_DISRUPTION-RECOVERY_SECONDS。输出是上述表达式的结果；不是另一个独立维护的配置值。

代码来源：scripts/level01/jaguar_stealth_health.gd / scripts/level01/jaguar_actor.gd / scripts/level01/jaguar_encounter.gd / scripts/level01/combat_resolver.gd / scripts/level01/jaguar_search.gd / tests/jaguar_stealth_test.gd。公式状态：PROPOSED；41 scoped checks and120 related regressions pass; six manual WAITING_TEST; visual/traversal/hardware UNVERIFIED。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。

#### F-J10-BYPASS — Existing semantic route proof and safe exit veto

Center-point containment in all configured volumes, independent of exposure priority; no probe radius expansion. Search may continue naturally. Death and bypass are mutually exclusive director outcomes.

计算顺序：requested AND alive AND visited(D|E|F) AND inside(A|G) AND outside(D|E|F) AND !visible_now AND !target_confirmed AND !direct_combat AND !disruption AND distance3D(mother,jaguar)>max(chase_distance,JaguarAttack.attack_radius)

取整：None。限制：Existing volume.contains_point includes boundary; distance equality rejects。条件：Production Main/Jaguar/Bypass; no new numeric parameter or runtime clamp。

例子：Visit D then B then G, hidden and >max(12,2.5)=12m away -> bypass while alive. G at distance12m -> reject. Search timeout in B -> reject.

输入参数ID：@{value=System.Object[]; Count=12}。输出是上述表达式的结果；不是另一个独立维护的配置值。

代码来源：scripts/level01/jaguar_bypass.gd / scripts/level01/level_director.gd / scripts/level01/jaguar_actor.gd / scripts/core/game_loop.gd / scenes/level01/gameplay_zones.tscn / tests/jaguar_bypass_test.gd。公式状态：PROPOSED；32 controlled real Main checks/0 failures; manual traversal/visual/hardware UNVERIFIED; no old numeric defaults or approvals changed。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。

#### F-P08-BITE — P08 impact嘴部扫掠与旧事件桥

Only CombatResolver commits. Collect all Area contacts before stable sort; one accepted target. Existing timing/arc/world/strength retained.

计算顺序：T=P06 AttackProfile.duration_seconds; window=[0,T]. Each tick query actual Motor path knots, or linear root segment clipped to T. Pose subdivisions N=max(1,ceil(rotation/rotationStep),ceil(translation/mouthRadius)); reject above existing budget. Candidates=mouth sphere sweep(radius=.4) union forward sector(distance<=assistRange, abs(height-mouthY)<=mouthRadius, angle<=assistArc/2). Respect enabled registered Area/mask, actor generation and self RID exclusion. Sort pathFraction,stableActorId; Resolver checks range/arc and World root->actualTarget, sweptMouth, mouth->actualTarget. First accepted target publishes one hit; otherwise publish one miss at T, no early miss or post-window damage. Both sphere and sector require dot(targetCenter-mouthPosition,horizontalForward) >= -mouthRearTolerance at the sampled pose.

取整：ceil rotational subdivisions; float linear interpolation; delta <= 0 does not advance time。限制：Exact new seeds PROPOSED; visuals/hardware UNVERIFIED. Assist uses Area centers and bounded height. Existing resolver attack_radius remains final cap; World cannot be bypassed. No production migration.。条件：P08 independent lab。

例子：Target at1.7m/40deg is assisted without mouth overlap;75deg rejected. radius=.4m, front range=1.9m, full arc=90deg. Sector and sphere both reject target center rear projection beyond.25m from sampled mouth; inside .125m rear is allowed. Full action/path and one result preserved.

输入参数ID：PAR-ENCOUNTERS-P08-BITE-MOUTH_OFFSET_M、PAR-ENCOUNTERS-P08-BITE-MOUTH_RADIUS_M、PAR-ENCOUNTERS-P08-BITE-ROTATION_STEP_RAD、PAR-ENCOUNTERS-P08-BITE-HURTBOX_MASK、PAR-ENCOUNTERS-P08-BITE-MAX_ROTATION_STEPS、PAR-ENCOUNTERS-COMBAT_RESOLVER-WINDUP_SECONDS、PAR-ENCOUNTERS-COMBAT_RESOLVER-ACTIVE_SECONDS、PAR-ENCOUNTERS-COMBAT_RESOLVER-RECOVERY_SECONDS、PAR-ENCOUNTERS-COMBAT_RESOLVER-ATTACK_COOLDOWN、PAR-ENCOUNTERS-COMBAT_RESOLVER-ATTACK_RADIUS、PAR-ENCOUNTERS-COMBAT_RESOLVER-ARC_DEGREES、PAR-ENCOUNTERS-COMBAT_RESOLVER-OBSTACLE_MASK、PAR-ENCOUNTERS-COMBAT_RESOLVER-STRONG_STRENGTH、PAR-WORLD-P06-ATTACK-MOTION、PAR-WORLD-ANIMAL_LAB-CONFIG-FIXTURE_POSITIONS_M、PAR-WORLD-ANIMAL_LAB-CONFIG-FIXTURE_SIZES_M、PAR-WORLD-ANIMAL_LAB-PROFILE-BODY_SIZE_M、PAR-ENCOUNTERS-P08-BITE-ASSIST_RANGE_M、PAR-ENCOUNTERS-P08-BITE-ASSIST_ARC_DEGREES、PAR-ENCOUNTERS-P08-BITE-TARGET_RADIUS_M、PAR-ENCOUNTERS-P08-BITE-MOUTH_REAR_TOLERANCE_M。输出是上述表达式的结果；不是另一个独立维护的配置值。

代码来源：scripts/animal/bite_settings.gd;resources/animal/p08_bite_settings.tres;scripts/animal/mouth_sweep.gd;scripts/animal/bite_adapter.gd;scripts/animal/bite_event_bridge.gd;scripts/animal/bite_lab.gd;scripts/animal/bite_target.gd;scripts/level01/combat_resolver.gd;tests/animal_bite_test.gd;resources/animal/p06_attack_profile.tres;scripts/animal/animal_motor.gd。公式状态：PROPOSED；P08.4 86/86 headless, import/startup12 exit0; 40deg assist + cover, explicit mouth-rear cap, full-action timing and water arc retained. Visual/feel/hardware UNVERIFIED.。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。

#### F-P14-MAIN-TEGU-PACE — Main 泰加蜥活动倍率与撤离速度上限



计算顺序：pace=max(1,tegu_p10_pace_scale); cap=max(0,mother.move_speed*max(1,mother.forward_speed_multiplier)); goal=min(base_speed*pace,cap); wait=base_wait/pace; allowable_swim_velocity_xz=limit_length(planar_request,cap)

取整：No rounding at runtime; evidence shown to 0.001 m/s.。限制：Uses continuous movement only. Threat resolution still requires actual exit and outside dwell.。条件：Main with use_tegu_p10.。

例子：min(4.0*1.35,3.0*1.5)=4.5 m/s; measured escape peak 3.184 m/s on the authored route.

输入参数ID：PAR-ENCOUNTERS-MAIN-TEGU-P10-PACE-SCALE、PAR-ENCOUNTERS-ENEMY-WANDER_SPEED、PAR-ENCOUNTERS-ENEMY-APPROACH_SPEED、PAR-ENCOUNTERS-ENEMY-FLEE_SPEED、PAR-ENCOUNTERS-ENEMY-ABANDON_PRESSURE_SECONDS、PAR-ENCOUNTERS-ENEMY-PAUSE_SECONDS、PAR-ENCOUNTERS-ENEMY-REPOSITION_SECONDS、PAR-ENCOUNTERS-ENEMY-APPROACH_REPLAN_SECONDS、PAR-MOTHER-MOTHER-MOVE_SPEED、PAR-MOTHER-MOTHER-FORWARD_SPEED_MULTIPLIER。输出是上述表达式的结果；不是另一个独立维护的配置值。

代码来源：scripts/behavior/enemy.gd scripts/behavior/mother.gd scripts/core/game_loop.gd scripts/animal/tegu_ai_port.gd scripts/animal/water_motor.gd。公式状态：PROPOSED；VERIFIED_TARGETED_MAIN。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。

#### F-G04-MOTHER-BITE-FIT — 开场和守护母鳄吻端拟合、咬击范围与受击



计算顺序：吻端 Z = P11 母体头盒前缘 Z × 当前展示比例。宽扫掠盒横向 ±half_width，高度 ±radius，局部 Z 范围 [mouth_z - radius, mouth_z + rear_tolerance]。粗筛半径 = max(默认半径, 吻端盒最远角距离 + 目标包络半对角 + 偏移长度)。

取整：米、秒，实际计算使用浮点数。。限制：粗筛半径用于排除候选。实际命中由动画根位移、方向、目标形状及遮挡决定。贴合要求同介质及净空。。条件：开场和守护母鳄。守护 P10 蜥的 P11 贴合按既有接触逻辑触发。。

例子：展示比例 2.5 时吻端 Z = −3.5875 m。扫掠横向 ±2.45 m，纵向 −4.2375 至 −2.3875 m，高度 ±0.65 m。实测吻端最大偏侧 2.14 m、方向角 39.25°；白木粗筛实读约 5.7965 m。

输入参数ID：PAR-ENCOUNTERS-P08-BITE-MOUTH_OFFSET_M、PAR-ENCOUNTERS-P08-BITE-MOUTH_RADIUS_M、PAR-ENCOUNTERS-P08-BITE-ASSIST_RANGE_M、PAR-ENCOUNTERS-COMBAT_RESOLVER-ATTACK_RADIUS、PAR-WORLD-P11-HULL-CAIMAN、PAR-WORLD-P11-PEER-CORE-HORIZONTAL-RATIO、PAR-PRESENTATION-P11-BITE-REACTION-REACH_M、PAR-PRESENTATION-P11-BITE-REACTION-SECONDS、PAR-PRESENTATION-P11-BITE-REACTION-LIMP_ANGLE_RAD、PAR-PRESENTATION-MAIN-MOTHER-P06-VISUAL-SCALE、PAR-ENCOUNTERS-ENEMY-HIT_REACT_SECONDS、PAR-ENCOUNTERS-GUARD-TEGU-BODY-SIZE-M、PAR-ENCOUNTERS-P08-BITE-MOUTH_HALF_WIDTH_M、PAR-ENCOUNTERS-P08-BITE-MOUTH_REAR_TOLERANCE_M。输出是上述表达式的结果；不是另一个独立维护的配置值。

代码来源：scripts/animal/main_mother_bite.gd scripts/animal/main_bite_reactions.gd scripts/guard_loop/guard_tegu.gd scripts/guard_loop/guard_tegu_pack.gd resources/animal/p11_collision_fit.tres resources/animal/p11_bite_reaction.tres tests/guard_tegu_test.gd resources/animal/guard_mother_bite_settings.tres scripts/guard_loop/guard_loop.gd scripts/animal/bite_settings.gd scripts/animal/mouth_sweep.gd scripts/opening/opening_rescue.gd logs/agent_workflow/o23_mother_bite_reach/summary.md。公式状态：PROPOSED；Godot 4.7.2 60 Hz。两场景各三档游速、双向各采样 240 帧。两场景实际咬合的左右、前方、遮挡、侧向超界和背后定向 12/12。实窗和设备 UNVERIFIED。。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。

### 改数值之前

先从Parameter ID查询注册表的calculation_dependencies、formula_ids、scene_overrides、use_sites和runtime_assignments。后两项含词法候选，必须核对对象身份；确认覆盖链见注册表notes和[覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)。当前所属系统改变不重建Parameter ID；重命名要保留迁移别名。

未确认：绝大多数正式设计值、未采样状态的动态最终值、真实摄像头/USB/音频体感。纯配置直接赋值的公式为N/A；未知上下限或历史为UNKNOWN，不能猜测。
<!-- PARAMETER_REGISTRY_GENERATED_END -->
