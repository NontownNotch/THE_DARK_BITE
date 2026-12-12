# 关卡目标、守护与结果

## 给设计者 · 守护副本

从平静守护开始，五只幼体结伴穿游相连的水道和水湾。母鳄游远时，幼体群渐渐朝她附近的水域移动。靠近后会在有余地的水面活动，能同时看到个体跟游、换位和停歇。它们各自在群中心附近活动，窄道前收拢，通过后再散开。可以引导母鳄离开幼体旁的起点，沿原地图游向岸边。母鳄有 9 点生命，五只幼体共用暂定 3 点的群体生命。豹咬中母鳄或任一幼体时扣对应生命 3 点，蜥咬中任一幼体时扣群体生命 1 点，咬空无伤。任一条生命归零就结束本局。按 R 重开，母鳄和五只幼体回到起点，两条生命恢复满值。[守护试玩](../../../docs/guard_loop/PLAYTEST.md)

警报令群体停止迁移。五只幼体往遇险时的群中央聚拢，随后在一小片水面内各自转身、短游和停歇。豹首次在橙色巢区警戒圈内被咬中，会立刻逃到 36 米外，带伤再巡逻。第二次有效咬中会倒下。圈外首击使豹活着撤到地图出口。最后一个危险离开后，喘息期间母鳄靠近时，幼体分散到她左右两侧，面朝她沿身边可游的水面绕行。母鳄游远或喘息结束后恢复群游。脱险后靠近可使双方回满，每次只恢复一次，母鳄在远处可以稍后回来。久追触发返航时，等禁用结束并确认仍然安全、仍靠近幼体才回满。若先倒下，本局结束。

平静时母鳄停稳就会感知远处的巡逻豹。试玩菜单显示豹的方位，正式方位提示留给声音和震动。母鳄继续等玩家引导。离开幼体时，朝豹位游和侧向绕障都可以判为出击，首次倒数是 45–60 秒。留守首次倒数 30–45 秒，普通离巢首次倒数 15–30 秒。普通离巢后才遇豹时，停稳感知再朝豹游也可改判出击。回到同一种情境会继续原来的倒数。刷出一组会清掉旧倒数。没有进入团聚时段的出击击退或击杀也会立即重新计时。警报解除后等团聚时段走完，才按当时情境重新计时。团聚期间从幼体身边游出去、判作普通离巢时则立即重新计时，团聚结束时继续这笔倒数。解除时已经在外或在团聚期间出击，都等团聚时段结束。到点时须仍在该情境，警报和喘息会推迟出场。同一时间只会有一组泰加蜥。[三种走法](../../../docs/guard_loop/PLAYTEST.md)

试玩菜单可暂停泰加蜥自动生成倒计时，再以剩余时间恢复。留守与离巢仍各自记账，N 仍可手动叫来一组。

离幼体较远时，持续引导母鳄追一只在首杀后撤游的蜥或一只逃豹，追足 4 秒后母鳄会掉头，自己选水路回到幼体此刻的位置。松手、停住或从侧面路过会中断追逐。母鳄掉头后有一段时间不能回血或主动感知。中途收手后可照常团聚。[追逐试玩](../../../docs/guard_loop/PLAYTEST.md)

试玩菜单分开记录追杀撤游蜥和咬中逃豹。每组蜥的第一杀豁免，咬空没有记录。合计首次达到三次后，本局失去主动感知，警报解除后不再喘息。每累计三次多来一只豹，最多五只。重开清掉这两栏和越界后果。[越界试玩](../../../docs/guard_loop/PLAYTEST.md)

## 给 Agent · 守护副本

`scenes/guard_loop/main_guard.tscn` 由 `guard_loop.gd` 装配，从 GUARD 开始，母体或群体生命归零进入 FAILED。调试菜单和 InputGateway 的重开请求走同一场景重载。GuardMap 提供五个起点和水域通行查询，JuvenileGroup 引导群体跨区，JuvenileShoal 管理个体状态、离群半径和窄道收拢。守护目标读取五只的实时位置，解析器确认实际接触后扣同一群体生命，按攻击者和攻击编号去重。

G07 复用 Mother RETURN 并实时追踪群中心。持续追逐时长确认为 4 秒，方向、距离和禁用期限的试玩值记录在 `F-G07-GUARD-PURSUIT`。路线、禁用和恢复规则见[实现](IMPLEMENTATION.md#g07-过度追逐与自主回归)。

G08 以 `F-G08-GUARD-PURSUIT-LIMIT` 判定本局越界和逐档解锁。两类确认结果共用界限。GuardSortie 的本局门禁与 G07 的限时禁疗并行，GuardAlarm 在首次达线时移除当前及后续喘息时窗，保留来源仲裁。

## 独立开场教学

掉队幼体呼救，玩家靠近并咬退泰加蜥。美洲豹从另一岸逼近，母鳄转身迎敌却被逼回浅水。玩家甩水扰乱豹的视线，护送幼体入湾，再借岸边遮挡绕后击退豹。豹开始撤游就开放下游水道。威胁解除后，母鳄自主游回幼体身边。[九幕排演与试玩入口](../../../docs/opening/DESIGN.md)

O01 先开放新湾试走。可从白木转向豹岸，沿浅滩进芦苇湾，再游到下游；也可沿泥岸外侧绕行后原路返湾。正式遭遇按九幕逐步接入。

九幕共用独立入口。键盘按 Enter 确认开场，随后松开提前按住的键再行动。幼体在等待教学操作时受保护，失手留在当前一步并可重试。R 回到第一幕，T 重校准并保留当前进度。

调试运行可以按 Shift 和数字 1–9 从对应幕试玩。R 重新从正常开场开始。[跳幕试玩单](../../../docs/opening/PLAYTEST.md#跳幕试玩)

第 1–2 幕先在豹岸浅滩等待校准。浅滩四只幼体从第一幕出现起，就在原群中心周围各自短游、转向和错开停歇。未按 Enter 或姿势未校准时也继续，摄像头就绪后保留五秒跟随视角。镜头从母鳄背后缓慢推近白木，三只泰加蜥沿西岸、东岸和上游水道逼近。正面蜥入水时右上显示 **A**，掉队幼体回望并激起水纹。三只就位后交回跟随并暂停，显示「低头以前进」。低头或按 W 后无字幕接近。母鳄在蜥前停住时再次暂停渐暗，显示「按下 L2 + R2 以攻击」。双扳机或空格直接开始咬合。掉队幼体在咬中时起游，以较缓的速度游回四只同伴身边。正面蜥被实际咬中后死亡，两只侧翼蜥沿各自路线撤离。收招后母鳄留在原地。两只侧翼蜥都撤远时，白木弱警报解除。

第 3 幕等白木解警和幼体归队后，默认安静两秒。豹在另一岸现身，五只幼体进入强警报。强警报播放约 3 秒后，画面才定格渐暗，显示「按下 L1 + R1 快速转身」。按 E 或同时按 L1+R1，母鳄在跟随镜头内快转。转完后沿用跟随视角，豹沿岸入水并开始划水，玩家可以同时前进。母鳄自动朝豹接近，在双方攻击范围内止步。豹浮在水面盯住母鳄后前探咬击，咬空会游回，咬中后母鳄侧退浅水并恢复行动。按 R 可重来。[开场试玩单](../../../docs/opening/PLAYTEST.md)

第 4 幕起由动物动作和镜头表现遭遇，操作栏继续显示按键。双方进入攻击范围后，豹留出先手窗口。母鳄先出手时显示「被美洲豹发现后，攻击无法对美洲豹造成伤害」，豹等母鳄收招才反击。玩家等到窗口结束时，豹直接反击，画面无字幕。

白木掉队幼体遇险时触发弱警报，以右上角 **A** 和水纹标出位置。浅滩和第 8 幕避难湾均由整群触发强警报，所有幼体亮边。豹首次进入圈或开始撤游后，警报按守护橙圈判定。美洲豹游出圈时描边、循环求救声和方向触觉解除，再次进入则恢复。出圈解警后，母鳄在湾内靠近实时群中心可触发轻柔团聚。生命恢复、幼体环游和方向声触觉复用守护。豹到上游终点才推进第九幕。重开清除报警及团聚状态。

第 6 幕在浅水暂停并显示「快速摇头以甩起水花致盲敌人」。暂停期间只接受 Q 或已校准的快速摇头。解除暂停时收起字幕并发起甩水，打偏可在浅水重试。确认致盲后，救援后的五只幼体快速游向芦苇湾。发出前进意向时，母鳄从当前位置直接朝下游游，可游在幼体之间或先到湾里。母鳄可沿水道前进或后退，也可咬合、快转和再次甩水。左右手动转向锁定，回程洞在护送期间封闭。豹恢复视力并重新看见母鳄会慢慢追来，追到后扑咬。等母鳄和五只幼体都进湾，幼体伏低，照料点转入湾内。[甩水与护送试玩](../../../docs/opening/PLAYTEST.md#o06-甩水与护送)

逃离时，路线依次带动五只幼体前进。出发前幼体可以短游，前往避难湾时各自调整前后间距和左右位置。

浅滩到避难湾缩短约三分之一。五只幼体沿原水道撤离，个体在移动的群中心周围短游、转向、避让。狭窄处收紧活动范围，实际到湾后继续在原群中心附近活动。

照料交接后，继续按 W，母鳄沿主水道穿过芦苇湾，停在绕后路口前。五只幼体留在湾里，母鳄可以后退再接近。入窄道后的绕后玩法留待第 8 幕接入。

第 8 幕保留湾内五只幼体。母鳄和幼体到齐后，镜头缓慢回望正在洞外前进的豹。母鳄同时自行游到绕后路口，停稳后回镜并暂停。按住 W 可让她沿窄道和回程洞自动转弯，回到主水道。左右移身或 A/D 可手动接管。首次有效的侧后咬合后，豹沿主水道活着游向上游。它抵达上游水路终点后，独立开场才进入团聚幕。[绕后试玩](../../../docs/opening/PLAYTEST.md#o07-绕后与活体退场)

玩家接管后可以走主水道和绕后路线。豹开始沿上游撤游时，下游的空气墙立即解除，按 R 重开后恢复。

母鳄进入绕后路线后，豹沿主水道放慢速度接近幼体群。母鳄从西口出来时，豹在前方朝避难湾游，可沿主水道跟上寻找侧后伏击机会。豹到湾后先等，再扑咬一只幼体。确认看见母鳄时，豹持续追咬。在水里朝近处无遮挡的豹甩水，可以让它短暂失视并打断尚未命中的扑咬。失视则搜索最后目击处，搜不到就回湾继续攻击幼体。

豹撤游时，母鳄发现玩家持续追向豹、越游越远离幼体，会提前掉头返湾。玩家松手等待时，母鳄在豹实际游出上游后才返航。玩家可先自行游回湾内与幼体会合。如果再次持续追向仍在水里的豹，她会再次返湾。照料目标取救回的幼体和原同伴此刻的位置。五只到齐并完成安全团聚后即可启程。提前回湾时，团聚效果结束即可带队，豹继续退场。确认实际团聚和豹退场后结算开场并启动刷新倒数。母幼实际进入守护水域后才开放遭遇。[团聚试玩](../../../docs/opening/PLAYTEST.md#o08-自主团聚)

## P 系列设计｜从幼体报警到回巢（P12、P14、P15）

1. **守护与报警**。开场教学后回到巢边。两只幼体平时待机，有巢区警报时转为警觉。母鳄的照料位置是两只幼体出生位置的中点。
2. **处理泰加蜥与美洲豹**。先回应泰加蜥对巢区的威胁。成功咬击或施压让它真正撤出后，再处理美洲豹。豹可以通过两次符合条件的伏击解除，也可以利用遮挡与安全路线活着绕过。
3. **让母鳄自己回来**。威胁淡出、母鳄离巢过远时，等她沿水道回到照料范围。美洲豹搜索结束本身不会完成强敌阶段。R 可重演，T 重校准并保留关卡进度。

主关卡已有自动组合验收。人工用键盘分别走「伏击」和「绕过」两条路线，观察幼体警报、弱敌实际撤出或死亡、母鳄实际返航和最终提示。Windows 正式 EXE 与实体设备仍待验。

[主关卡验收](../../../docs/TDB_ANIMAL_SYSTEM_PLAN/STATUS.md) · [Windows 实机脚本](../../../docs/TDB_ANIMAL_SYSTEM_PLAN/WINDOWS_ACCEPTANCE.md)

- Document ID: PK-M04-12-X01-X02-DESIGN
- 标题：关卡目标、守护与结果
- 文档版本：1.1
- 设计状态：CONFLICT
- 实现状态：PARTIAL
- 权威状态：当前用户明确原则/源码事实/历史提案分列；不以实现代批准
- 证据来源：当前用户AGENTS；GameLoop/LevelDirector；Level01 08/09、tracker
- 最后验证的 Git commit：296df9b2b67526bdf9a038cf0c8d9099790445b5
- 最后验证日期：2026-11-16（文档一致性；数值采样2026-11-15）
- 相关模块：M04-12-X01-X02
- 状态对象：本系统当前原型的功能代码范围；三类文档一致，不以未验收代替代码缺口
- 验证状态：副本Main12帧启动；完整守护/胜败/通关UNVERIFIED

这个系统告诉玩家“现在发生了什么、为什么要靠近或停手”。已确认的核心不是杀敌计数，而是让母体照料幼体并在威胁消退后返回。

## 当前可体验的流程

开始介绍→学习移动与威慑→守护→幼体报警→接近弱敌→弱敌确实撤离或死亡→生产美洲豹遭遇→存活绕过或两次伏击击杀→威胁淡出→母体自主返回→抵达照料范围后本阶段演示结束，R重试。没有新增世界存档或正式胜败系统。

教学会观察前后左右与攻击意向，并要求实际走一段路；Enter可跳过。弱敌“逃了一下”不会马上让任务完成，必须有确认退出或死亡。J10美洲豹解除只消费合法jaguar_killed或strong_encounter_bypassed；搜索结束和弱敌解除不代替强敌结果。Director保留互斥strong_outcome，目标文字与F1区分仍存活/已死亡；提前击杀会等强敌阶段才推进，R清结果。

绕过需先在强敌请求后进入D/E/F，再经现有B/C路线抵A/G，并处于北部体积外、没有真实可见/确认或直接追击攻击、无水花干扰且足够远离豹。豹可保持搜索并自然恢复巡逻，不必杀死或引离地图。仅躲一次攻击、退到通路或初始安全区不能完成。具体边界与距离复用现有参数，见encounters DESIGN及F-J10-BYPASS；五项人工WAITING_TEST。

## 目标体验与缺口

J11以最小JaguarIntegration接通守护边界：搜索母体不增加幼体直接危险；只有活豹实际进入现有A巢穴体积才报警。当前豹只攻击母体，不虚构攻击幼体或幼体血量。正面防御、攻击恢复及仍在搜索均不计过度追杀；已放弃直接目标后，在日常/调查状态持续向豹移动且继续远离幼体，才累计既有追逐时长并请求返回。

弱敌已解除、无直接危险且母幼距离超过照料门槛时，合法强敌结果、此前直接威胁消退或持续过度追逐均可请求原Mother.begin_return。远处搜索/巡逻不永久阻止回归；近距豹、真实确认/直接战斗、巢穴入侵仍阻止新请求。校准/失焦推迟请求，原RETURN输入优先级与局部路线不改。旧弱敌pursuit_return_enabled仍关闭，J11独立消费语义条件，不修改旧开关或运动参数。

~~~mermaid
flowchart LR
  A["介绍/学习"] --> B["守护/报警"]
  B --> C["弱敌接近与解除"]
  C --> D["强敌存活绕过或两次伏击击杀"]
  D --> E["威胁淡出"]
  E --> F["安全且离巢过远：自主返回"]
  F --> G["抵达照料范围：本阶段完成/R重试"]
~~~

例如玩家让泰加蜥撤离后引来美洲豹，借遮挡脱离直接追击；搜索可以继续，母体在安全且离幼体过远时请求原路线返回。搜索结束不会制造绕过结果；只有合法击杀/绕过后的回归抵达才推进Director.COMPLETE。完整路线通行由人类在Godot验证。

## 未确定事项

J11自动47项通过，六项人工WAITING_TEST。完整胜败条件/检查点范围仍需负责人确认；J12保持TODO。R清结果、搜索诊断、追杀计数、注意权重和回归状态，不能当存档加载。

<!-- PARAMETER_REGISTRY_GENERATED_BEGIN -->
## 数值档案（单一注册表生成）

整理日期：2026-11-16；历史调查基线296df9b（采样2026-11-15）。后续增量的实际commit、源码哈希、采样日期与验证范围以注册表及COVERAGE_AND_VALIDATION为准，不把调查基线当作所有条目的当前版本。

J11复用既有门槛接通Jaguar守护/自主回归；旧弱敌返航开关仍关闭。无幼体血量/正式胜败；搜索不伪造强敌结果，回归只调用原Mother能力。新增公式PROPOSED不代表平衡批准。

本节仅由[PARAMETERS.json](../../parameters/PARAMETERS.json)生成，禁止在这里另改一份数值。完整27项以上字段（类型、最小/最大、步长、场景节点、行号、依赖、历史、来源、备注）均按Parameter ID查注册表。正式设计值UNKNOWN表示没有独立批准证据；实现值不能自行升级为正式值。

实现状态VERIFIED仅覆盖条目明确记录的验证范围。运行时列汇集不同日期、对象和范围的证据，既有历史隔离INTRO/J01数据，也有后续Jaguar实验台及真实Main组合的隔离检查；必须结合每条runtime_effective_value的context、node、source与scope读取，不能混成单一当前值，也不代表整局动态流程、视觉或硬件通过。OVERRIDDEN表示某些实例有覆盖，须按上下文读，不能全局替换。

### 怎样读表

类别：A玩法，C战斗，E敌人与AI，G移动物理，H场景碰撞动画，I界面/视觉与感官表现，J技术配置，K调试。位置、索引、协议号与文件统计不是通用平衡旋钮。范围如来自export_range只约束Inspector编辑提示，代码另有clamp时才是运行限制。

### 类别 A

| ID／名称／用途 | 默认 → 当前实现 | 运行时有效值 | 单位／范围 | 增大／减小 | 设计／实现状态 |
|---|---|---|---|---|---|
| <a id="par-flow-game_loop-guard_seconds"></a>**PAR-FLOW-GAME_LOOP-GUARD_SECONDS**<br>弱敌开始接近前等待<br>配置弱敌开始接近前等待；适用对象与分支见来源、使用条件和关联公式。 | 2.0 → 2.0 | Main=2.0 | s<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-flow-game_loop-pursuit_alignment"></a>**PAR-FLOW-GAME_LOOP-PURSUIT_ALIGNMENT**<br>追敌方向点积门槛<br>配置追敌方向点积门槛；适用对象与分支见来源、使用条件和关联公式。 | 0.75 → 0.75 | Main=0.75; J11_MAIN_KEYBOARD_CONTROLLED=0.75 | 无量纲（含比例/权重/门槛，非全部0–1）<br>0.0…1.0 | ↑抬高对应比较门槛；进入/退出和大于/小于判定不能混同。<br>↓降低比较门槛，可能更易触发或更难退出；详见源码条件。 | UNKNOWN / VERIFIED |
| <a id="par-flow-game_loop-pursuit_return_enabled"></a>**PAR-FLOW-GAME_LOOP-PURSUIT_RETURN_ENABLED**<br>追逐触发返航开关<br>配置追逐触发返航开关；适用对象与分支见来源、使用条件和关联公式。 | false → false | Main=False | N/A（开关）<br>N/A…N/A | ↑true启用该分支；是否有生产调用见条件。<br>↓false关闭该分支，不等同删除实现。 | UNKNOWN / VERIFIED |
| <a id="par-flow-game_loop-pursuit_seconds"></a>**PAR-FLOW-GAME_LOOP-PURSUIT_SECONDS**<br>持续过追逐判定时间<br>配置持续过追逐判定时间；适用对象与分支见来源、使用条件和关联公式。 | 1.2 → 1.2 | Main=1.2; J11_MAIN_KEYBOARD_CONTROLLED=1.2 | s<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-flow-game_loop-return_distance"></a>**PAR-FLOW-GAME_LOOP-RETURN_DISTANCE**<br>追逐返航距离门槛<br>配置追逐返航距离门槛；适用对象与分支见来源、使用条件和关联公式。 | 8.0 → 8.0 | Main=8.0; J11_MAIN_KEYBOARD_CONTROLLED=8.0 | m（按当前世界坐标约定）<br>UNKNOWN | ↑扩大对应查询/到达/影响范围；不同用途对难度可能相反，按公式判断。<br>↓缩小对应范围；可能改变识别、退出证明或可达性。 | UNKNOWN / VERIFIED |
| <a id="par-flow-game_loop-return_home_radius"></a>**PAR-FLOW-GAME_LOOP-RETURN_HOME_RADIUS**<br>返航结束幼体半径<br>配置返航结束幼体半径；适用对象与分支见来源、使用条件和关联公式。 | 3.2 → 3.2 | Main=3.2; J11_MAIN_KEYBOARD_CONTROLLED=3.2 | m（按当前世界坐标约定）<br>UNKNOWN | ↑扩大对应查询/到达/影响范围；不同用途对难度可能相反，按公式判断。<br>↓缩小对应范围；可能改变识别、退出证明或可达性。 | UNKNOWN / VERIFIED |
| <a id="par-flow-game_loop-safe_threat"></a>**PAR-FLOW-GAME_LOOP-SAFE_THREAT**<br>旧安全威胁门槛<br>配置旧安全威胁门槛；适用对象与分支见来源、使用条件和关联公式。 | 0.15 → 0.15 | Main=0.15 | UNKNOWN<br>0.0…1.0 | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / PARTIAL |
| <a id="par-flow-level_director-first_resolved_seconds"></a>**PAR-FLOW-LEVEL_DIRECTOR-FIRST_RESOLVED_SECONDS**<br>弱敌解除后强敌请求等待<br>配置弱敌解除后强敌请求等待；适用对象与分支见来源、使用条件和关联公式。 | 2.5 → 2.5 | Main/LevelDirector=2.5 | s<br>0.1…10.0 | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-flow-level_director-learn_distance"></a>**PAR-FLOW-LEVEL_DIRECTOR-LEARN_DISTANCE**<br>教学要求累计路程<br>配置教学要求累计路程；适用对象与分支见来源、使用条件和关联公式。 | 1.5 → 1.5 | Main/LevelDirector=1.5 | m（按当前世界坐标约定）<br>UNKNOWN | ↑扩大对应查询/到达/影响范围；不同用途对难度可能相反，按公式判断。<br>↓缩小对应范围；可能改变识别、退出证明或可达性。 | UNKNOWN / VERIFIED |
| <a id="par-flow-level_director-learn_nest_radius"></a>**PAR-FLOW-LEVEL_DIRECTOR-LEARN_NEST_RADIUS**<br>教学要求离巢距离<br>配置教学要求离巢距离；适用对象与分支见来源、使用条件和关联公式。 | 3.2 → 3.2 | Main/LevelDirector=3.2 | m（按当前世界坐标约定）<br>UNKNOWN | ↑扩大对应查询/到达/影响范围；不同用途对难度可能相反，按公式判断。<br>↓缩小对应范围；可能改变识别、退出证明或可达性。 | UNKNOWN / VERIFIED |

### 类别 H

| ID／名称／用途 | 默认 → 当前实现 | 运行时有效值 | 单位／范围 | 增大／减小 | 设计／实现状态 |
|---|---|---|---|---|---|
| <a id="par-flow-opening-ambush-refuge-approach-speed-ratio"></a>**PAR-FLOW-OPENING-AMBUSH-REFUGE-APPROACH-SPEED-RATIO**<br>第 8 幕豹接近避难湾速度比例<br>减慢母鳄绕后期间豹沿主水道接近幼体的速度，并保留它在母鳄出西口时的下游领先。 | 0.7 → 0.7 | 基础 1.2 m/s × 0.7 = 0.84 m/s；60 Hz 正常键盘回放实测约 0.84 m/s，母鳄出西口时豹在通向避难湾方向领先约 10.7 m。 | 无量纲<br>0…1 | ↑向湾游得更快，母鳄出洞时通常离得更远。<br>↓向湾游得更慢，出洞领先距离缩短。 | PROPOSED / VERIFIED |
| <a id="par-flow-opening-calibration-group-slots"></a>**PAR-FLOW-OPENING-CALIBRATION-GROUP-SLOTS**<br>豹岸浅滩幼体待机摆位<br>四只幼体在浅滩原地面向母鳄，白木警报和归队阶段沿用原始站位。 | 中心 (0.65, 0.2, 27.1)；局部 (-1.55, 0, -0.56)、(1.58, 0, -1.02)、(-0.78, 0, 1.24)、(0.44, 0, 0.57) → 中心 (0.65, 0.2, 27.1)；局部 (-1.55, 0, -0.56)、(1.58, 0, -1.02)、(-0.78, 0, 1.24)、(0.44, 0, 0.57) | 静音窗口回放及定向检查确认四只在警报与归队前后留在初始位置。 | m<br>UNKNOWN | ↑按相对浅滩与跟随取景调整<br>↓按相对浅滩与跟随取景调整 | PROPOSED / IMPLEMENTED |
| <a id="par-flow-opening-calibration-juvenile-count"></a>**PAR-FLOW-OPENING-CALIBRATION-JUVENILE-COUNT**<br>豹岸校准幼体数量<br>校准等待时浅滩幼体的总数，从场景站位得出。白木旁的掉队幼体单独计。 | 4 → 4 | 开场四只幼体在浅滩原地面向母体，白木旁另有一只掉队者。五只归队后持续保留，定向回放确认五只各自入湾。 | 只<br>N/A…N/A | ↑增加浅滩幼体及会合人数<br>↓减少浅滩幼体及会合人数 | CONFIRMED：4 / VERIFIED |
| <a id="par-flow-opening-calibration-mother-position"></a>**PAR-FLOW-OPENING-CALIBRATION-MOTHER-POSITION**<br>豹岸校准母体起点<br>母鳄停在浅滩稍下游，运镜交回时保持原位。玩家给出意向后才移动。 | Vector3(0.65, 0.18, 32.05) → Vector3(0.65, 0.18, 32.05) | 舞台无位移；跟随镜头从相同位置交回输入，W 完成实际接近。 | m<br>UNKNOWN | ↑按相对浅滩与正常取景核对<br>↓按相对浅滩与正常取景核对 | PROPOSED / IMPLEMENTED |
| <a id="par-flow-opening-calibration-swim-curve"></a>**PAR-FLOW-OPENING-CALIBRATION-SWIM-CURVE**<br>豹岸浅滩幼体校准游线<br>旧版浅滩闭合游线，已由 PAR-FLOW-OPENING-CALIBRATION-GROUP-SLOTS 静态站位替代。 | (-0.8, 0.2, 27.1) → (0.65, 0.2, 26.07) → (2.1, 0.2, 27.1) → (0.65, 0.2, 28.13) → 起点；切线场景内定义 → N/A，已停用 | 原曲线保留为历史证据，现使用固定站位。 | m<br>UNKNOWN | ↑按相对浅滩与正常取景核对<br>↓按相对浅滩与正常取景核对 | DEPRECATED / NOT_IMPLEMENTED |
| <a id="par-flow-opening-escort-follow-gap-m"></a>**PAR-FLOW-OPENING-ESCORT-FOLLOW-GAP-M**<br>开场护送幼体间距目标<br>母鳄沿线看前距离、导向基准、个体跟进距离和守护入口实际到达范围。 | 2.0 → 2.0 | 仍为 2.0 m。个体偏移限于间距和身体半径较小值，河口允许实际队尾在线后一个原间距内。 实窗 UNVERIFIED。 | m<br>UNKNOWN | ↑UNKNOWN<br>↓UNKNOWN | PROPOSED / IMPLEMENTED |
| <a id="par-flow-opening-escort-formation-weave-ratio"></a>**PAR-FLOW-OPENING-ESCORT-FORMATION-WEAVE-RATIO**<br>开场护送幼体横向摆幅<br>名义水路横向变化，实际位移受个体泳动、地形和同伴净空影响。 | 0.10 → 0.10 | 0.10，参考轨迹摆动与真实个体偏移分开。 实窗 UNVERIFIED。 | 跟随间距倍数<br>0.0…0.25 | ↑UNKNOWN<br>↓UNKNOWN | PROPOSED / IMPLEMENTED |
| <a id="par-flow-opening-escort-juvenile-formation"></a>**PAR-FLOW-OPENING-ESCORT-JUVENILE-FORMATION**<br>开场护送幼体相对队形<br>保留五条名义水路及调试落点。实际幼体由守护式个体游动调整，只在净空允许时跟随参考位置。 | [[0,-0.15],[0.32,0.48],[0.85,-0.52],[1.45,0.52],[2.18,-0.24]] → [[0,-0.15],[0.32,0.48],[0.85,-0.52],[1.45,0.52],[2.18,-0.24]] | 原数组保留为路线参考，不作为实时阵型或实际到达坐标。 实窗 UNVERIFIED。 | 跟随间距倍数<br>UNKNOWN | ↑UNKNOWN<br>↓UNKNOWN | PROPOSED / IMPLEMENTED |
| <a id="par-flow-opening-escort-swim-speed-mps"></a>**PAR-FLOW-OPENING-ESCORT-SWIM-SPEED-MPS**<br>开场护送幼体游速<br>沿既有护送与下游水路推进参考位置及随路线行进的上限。 | 5.0 → 5.0 | 5.0 m/s 的路线输送上限。个体横移另外沿用守护短游上限。 实窗 UNVERIFIED。 | m/s<br>UNKNOWN | ↑UNKNOWN<br>↓UNKNOWN | PROPOSED / IMPLEMENTED |
| <a id="par-flow-opening-rescue-alarm-distance-m"></a>**PAR-FLOW-OPENING-RESCUE-ALARM-DISTANCE-M**<br>白木蜥撤离警戒距离<br>逐只核对两个幸存者的真实出口和离开原警报点的水平距离。 | 3.4 → 3.4 | 逐只核对两个幸存者的真实出口和离开原警报点的水平距离。 定向回放与实际窗口验收分列。 | m<br>UNKNOWN | ↑撤离后需离白木原警报点更远才解除<br>↓撤离后较近处可解除 | PROPOSED / IMPLEMENTED |
| <a id="par-flow-opening-rescue-alarm-read-seconds"></a>**PAR-FLOW-OPENING-RESCUE-ALARM-READ-SECONDS**<br>白木警报阅读时间<br>历史固定停留时长。蜥正对幼体到位后立即交接。 | 2.8 → N/A，已停用 | 历史固定停留时长。蜥正对幼体到位后立即交接。 | s<br>UNKNOWN | ↑警报画面停留更久<br>↓较早交回镜头和操作 | DEPRECATED / NOT_IMPLEMENTED |
| <a id="par-flow-opening-rescue-juvenile-swim-speed-mps"></a>**PAR-FLOW-OPENING-RESCUE-JUVENILE-SWIM-SPEED-MPS**<br>白木幼体归队游速<br>本次咬合真实命中后，掉队幼体以此速度往浅滩游，最后一帧落在会合点。 | 8.0 → 8.0 | 独立开场键盘及模拟双扳机均测得约 14.59 m 用 110 物理帧（1.8333 s，60 Hz）。视觉节奏仍待人工验收。 | m/s<br>UNKNOWN | ↑同一路径更早归队<br>↓同一路径更晚归队 | PROPOSED / VERIFIED |
| <a id="par-flow-opening-rescue-juvenile-waypoints"></a>**PAR-FLOW-OPENING-RESCUE-JUVENILE-WAYPOINTS**<br>白木救援会合点<br>掉队幼体在浅滩的会合点；其他四只保持开场站位。 | Regroup (0.6, 0.2, 25.8) → Regroup (0.6, 0.2, 25.8) | 掉队者在命中后起游并实际到点，四只仍在开场阵型。蜥撤离且幼体归队后显示幼体群警报字幕。 | m<br>UNKNOWN | ↑按构图与间距调整<br>↓按构图与间距调整 | PROPOSED / IMPLEMENTED |
| <a id="par-flow-opening-reunion-radius-m"></a>**PAR-FLOW-OPENING-REUNION-RADIUS-M**<br>开场团聚照料半径<br>母鳄离湾内两只幼体的中点超过此距离时才可请求返航，实际进入芦苇湾照料范围时核对会合。 | 3.2 → 3.2 | 3.2 m；在 60 Hz 真实水道回放于湾内进入范围并结束；在范围内的母鳄也可不经远程返航直接团聚。 | m<br>UNKNOWN | ↑扩大照料范围，在湾内较早就近团聚。<br>↓母鳄需要游得更靠近幼体才团聚。 | PROPOSED / VERIFIED |
| <a id="par-flow-opening-whitewood-shoal-distance"></a>**PAR-FLOW-OPENING-WHITEWOOD-SHOAL-DISTANCE**<br>独立开场浅滩到白木距离<br>按原浅滩标记与白木中心的水平直线距衡量，旧入口与浅滩地形保持原样。 | 21.8332 m → 21.8332 m | 原 43.6657 m → 21.8332 m，场景断言在双倍差 0.02 m 以内。 | m<br>UNKNOWN | ↑适用场景内增加数值<br>↓适用场景内减少数值 | CONFIRMED：原距离的 50% / VERIFIED |
| <a id="par-flow-opening-withdrawal-pursuit-alignment"></a>**PAR-FLOW-OPENING-WITHDRAWAL-PURSUIT-ALIGNMENT**<br>开场退场期追逐朝向对齐度<br>实际水平位移与母鳄指向撤离美洲豹的单位向量点积下限。 | 0.75 → 0.75 | 0.75，未配置场景覆盖。 | 无量纲余弦<br>0…1 | ↑须更正面朝向撤离中的豹。<br>↓侧向位移更可能被计为追逐。 | PROPOSED / IMPLEMENTED |
| <a id="par-flow-opening-withdrawal-pursuit-distance-m"></a>**PAR-FLOW-OPENING-WITHDRAWAL-PURSUIT-DISTANCE-M**<br>开场退场期追逐离幼体距离<br>严格超过此平面距离时才累计追逐。 | 8.0 → 8.0 | 8.0，未配置场景覆盖。 | m<br>UNKNOWN | ↑母鳄离湾更远才开始累计。<br>↓母鳄在更靠近湾时可开始累计。 | PROPOSED / IMPLEMENTED |
| <a id="par-flow-opening-withdrawal-pursuit-seconds"></a>**PAR-FLOW-OPENING-WITHDRAWAL-PURSUIT-SECONDS**<br>开场退场期追逐连续时间<br>实际朝退场美洲豹前进且远离幼体的连续合格时长。 | 1.2 → 1.2 | 1.2，未配置场景覆盖。 | s<br>UNKNOWN | ↑需要持续更久才提前返航。<br>↓较短追逐可能触发提前返航。 | PROPOSED / IMPLEMENTED |

### 类别 I

| ID／名称／用途 | 默认 → 当前实现 | 运行时有效值 | 单位／范围 | 增大／减小 | 设计／实现状态 |
|---|---|---|---|---|---|
| <a id="par-flow-opening-camera-ready-hold-seconds"></a>**PAR-FLOW-OPENING-CAMERA-READY-HOLD-SECONDS**<br>摄像头校准成功后停留<br>摄像头就绪后，开场保留普通跟随视角，再切白木特写。改模式、重校准、重开及追踪中断会清除未完成停留。 | 5.0 → 5.0 | 模拟摄像头包验证 4.9 s 仍在浅滩，届满后切镜。实机 UNVERIFIED。 | s<br>UNKNOWN | ↑适用场景内增加数值<br>↓适用场景内减少数值 | CONFIRMED：5.0 / VERIFIED |
| <a id="par-flow-opening-jaguar-launch-position"></a>**PAR-FLOW-OPENING-JAGUAR-LAUNCH-POSITION**<br>开场豹反扑起点<br>已有浅滩锚点提供豹入水及反扑的水平坐标，根高度取水面与身体浮姿。 | Vector3(3.15, 0, 30.65) → Vector3(3.15, 0, 30.65) | 浅水起扑根高度由浮姿推导为 -0.105 m。Godot 4.7.2 回放实测此处水深约 0.25 m。人工观感 UNVERIFIED。 | m<br>UNKNOWN | ↑沿相应世界坐标轴移动锚点。<br>↓沿相应世界坐标轴反向移动锚点。 | PROPOSED / IMPLEMENTED |
| <a id="par-flow-opening-jaguar-response-window-seconds"></a>**PAR-FLOW-OPENING-JAGUAR-RESPONSE-WINDOW-SECONDS**<br>开场面对豹的先手窗口<br>双方进入攻击范围且豹持续确认母鳄后，等待母鳄开始一次实际攻击。超时直接反击，若母鳄出手则等其收招再反击。 | 2.0 → 2.0 | 2.0 s 默认，60 Hz 键盘回放验证超时反击和窗口内出手延后反击。窗口节奏与字幕观感 UNVERIFIED。 | s<br>0…UNKNOWN | ↑母鳄有更久的先手时间。<br>↓母鳄的先手时间更短，等待时豹更早反击。 | PROPOSED / IMPLEMENTED |
| <a id="par-flow-opening-jaguar-shallows-position"></a>**PAR-FLOW-OPENING-JAGUAR-SHALLOWS-POSITION**<br>开场母鳄侧退浅水参考点<br>浅水备用落点。其实际水深加碰撞余量用于验证豹入水和母鳄恢复。原侧退目标超出甩水射程时也使用此点。 | Vector3(0.6, 0, 28.1) → Vector3(0.6, 0, 28.1) | Godot 4.7.2 回放确认约 0.25 m 浅水可起扑。O06 一条键盘反扑路线的恢复点离豹眼约 3.195 m，首次甩水真实命中。人工观感 UNVERIFIED。 | m<br>UNKNOWN | ↑沿相应世界坐标轴移动锚点。<br>↓沿相应世界坐标轴反向移动锚点。 | PROPOSED / IMPLEMENTED |
| <a id="par-flow-opening-jaguar-shore-position"></a>**PAR-FLOW-OPENING-JAGUAR-SHORE-POSITION**<br>开场豹入水前的岸边路点<br>豹经过岸边，再沿同一岸高走到浅水路点上方后下沉入水。 | Vector3(4.95, 0.57, 29.9) → Vector3(4.95, 0.57, 29.9) | 岸边锚点另加豹碰撞球半径，生产场景跟随镜头回放验证由岸入水。人工观感 UNVERIFIED。 | m<br>UNKNOWN | ↑沿对应世界坐标正向移动岸边路点。<br>↓沿对应世界坐标负向移动岸边路点。 | PROPOSED / IMPLEMENTED |
| <a id="par-flow-opening-jaguar-warning-lead-seconds"></a>**PAR-FLOW-OPENING-JAGUAR-WARNING-LEAD-SECONDS**<br>开场强警报到快转提示间隔<br>豹可见且已成为实际强警报来源后，持续警报才暂停快转教学。 | 3.0 → 3.0 | 默认 3.0 s。60 Hz 完整键盘回放从强警报开始到快转暂停相隔 182 个物理帧，期间采到 181 个持续报警且未暂停的帧。实窗与设备 UNVERIFIED。 | s<br>0.0…5.0 | ↑本段停留更长。<br>↓本段更早结束。 | CONFIRMED：3.0 / VERIFIED |
| <a id="par-flow-opening-rescue-bite-gap-m"></a>**PAR-FLOW-OPENING-RESCUE-BITE-GAP-M**<br>白木救援咬合前外缘间距<br>接近教学停住时，在母鳄吻端与泰加蜥朝母鳄的外缘之间预留空隙。 | 0.25 → 0.25 | 定向回放中心间距 4.4489 m，吻部碰撞包络至蜥受击盒的水平间隔 0.2378 m。实咬命中。 | m<br>UNKNOWN | ↑更早停住，过大时可能超出实际突咬行程<br>↓停点更近，过小时可能会发生外缘重叠 | PROPOSED / IMPLEMENTED |
| <a id="par-flow-opening-reveal-seconds"></a>**PAR-FLOW-OPENING-REVEAL-SECONDS**<br>开场揭示时长（避难湾回望）<br>避难湾回望的基础时长。母鳄到路口停稳后才执行回镜。 | 4.0 → 4.0 | 正常回望以 4.0 s 为基础。母鳄尚在游行时延长取景，到路口才回镜。Enter 略过等待到位后直接切回。窗口观感 UNVERIFIED。 | s<br>UNKNOWN | ↑延长避难湾回望。<br>↓缩短避难湾回望。 | PROPOSED / VERIFIED |
| <a id="par-flow-opening-whitewood-quiet-before-jaguar-seconds"></a>**PAR-FLOW-OPENING-WHITEWOOD-QUIET-BEFORE-JAGUAR-SECONDS**<br>白木解警到豹现身间隔<br>弱警报实际结束且掉队幼体归队后，第 3 幕持续安静到豹现身。 | 2.0 → 2.0 | 默认 2.0 s。60 Hz 全流程弱警报结束到强警报开始相隔 123 帧，含归队和警报仲裁帧。 实窗与设备 UNVERIFIED。 | s<br>0.0…10.0 | ↑本段停留更长。<br>↓本段更早结束。 | PROPOSED / VERIFIED |

### 类别 J

| ID／名称／用途 | 默认 → 当前实现 | 运行时有效值 | 单位／范围 | 增大／减小 | 设计／实现状态 |
|---|---|---|---|---|---|
| <a id="par-flow-level_director-all_actions"></a>**PAR-FLOW-LEVEL_DIRECTOR-ALL_ACTIONS**<br>教学五动作完成位标<br>配置教学五动作完成位标；适用对象与分支见来源、使用条件和关联公式。 | (1 << 5) - 1 → (1 << 5) - 1 | Main/LevelDirector=31 | bitmask（位标）<br>N/A…N/A | ↑N/A（编码/选择值，不能按大或小调平衡）<br>↓N/A（编码/选择值，不能按大或小调平衡） | UNKNOWN / VERIFIED |

### 本系统公式与计算案例

下列例子是说明运算步骤，不是新批准的设计值。每个公式的参数依赖由FORMULAS.json中的Parameter ID关联；同一参数修改后必须复核所有引用它的公式。

#### F-FLOW-OPENING-REUNION — 开场返航和团聚

第八幕解警后，母鳄靠近湾内全部幼体便可触发守护团聚效果。团聚效果结束后立即可带队，持续游动意向保留。豹退场时结算已完成的团聚。

计算顺序：照料点 = (掉队幼体现址 + 同伴现址) / 2。平面距离 > 照料半径且无进行中的返航时，持续追逐撤游的豹，或豹已退场且尚未会合，均可请求返航。距离 ≤ 照料半径且母体在湾内时会合。 团聚效果使用五只幼体实时位置均值及守护团聚半径。

取整：m、m/s、s；距离取平面长度，按物理帧更新，无整米取整。。限制：只在开场避难湾生效。一次解警最多结算一次，报警和远处不结算。已完成教学后游离避难湾则结束效果。。条件：豹实际开始上游撤游后，或 Shift+9 按已撤离状态排演。实际团聚结束后开放连续水道。豹抵达出口且母幼已实际会合后结算开场并开始刷新倒数，母幼实际抵达守护水域后才允许刷新。下游碰撞按 F-WORLD-OPENING-DOWNSTREAM-GATE 更新。。

例子：豹开始撤游后，母鳄离幼体超过 8 m，持续 1.2 s 按前进且实际位移朝豹、远离幼体，才在退场结束前请求返回。豹岸排演目标约 (-5.51, 64.02) m，照料半径 3.2 m。原长返航回放剩余游程约 31.74 m，单帧最大平面步长约 0.06 m。 当前配置下豹仍在上游撤游且已经出圈时，母鳄可在避难湾进入 3.2 m 群中心范围，生命 8/2 恢复至 9/3。

输入参数ID：PAR-FLOW-OPENING-REUNION-RADIUS-M、PAR-FLOW-OPENING-WITHDRAWAL-PURSUIT-DISTANCE-M、PAR-FLOW-OPENING-WITHDRAWAL-PURSUIT-SECONDS、PAR-FLOW-OPENING-WITHDRAWAL-PURSUIT-ALIGNMENT、PAR-FLOW-OPENING-CALIBRATION-JUVENILE-COUNT、PAR-FLOW-OPENING-ESCORT-JUVENILE-FORMATION、PAR-FLOW-OPENING-ESCORT-SWIM-SPEED-MPS、PAR-WORLD-OPENING-BAY-JUVENILE-SIZE、PAR-WORLD-OPENING-BAY-REFUGE-BED-Y、PAR-WORLD-OPENING-BAY-COAST-ROUTE-POINTS、PAR-WORLD-OPENING-BAY-DOWNSTREAM-ROUTE-POINTS、PAR-WORLD-OPENING-BAY-BYPASS-ROUTE-POINTS、PAR-WORLD-OPENING-BAY-CAVE-ROUTE-POINTS、PAR-FLOW-OPENING-JAGUAR-SHALLOWS-POSITION、PAR-WORLD-WAYPOINT_ROUTES-ATTACHMENT_DISTANCE、PAR-MOTHER-MOTHER-OBSTACLE_MASK、PAR-MOTHER-MOTHER-RETURN_SPEED、PAR-MOTHER-MOTHER-WAYPOINT_TOLERANCE、PAR-MOTHER-MOTHER-PATH_STALL_SECONDS、PAR-FLOW-GUARD-REUNION-RADIUS-M、PAR-FLOW-GUARD-STRONG-RESPITE-SECONDS、PAR-FLOW-GUARD-LIFE-MOTHER-MAX-HP、PAR-FLOW-GUARD-LIFE-JUVENILE-MAX-HP、PAR-FLOW-JUVENILE-GROUP-CORNER-LOOKAHEAD-M、PAR-FLOW-JUVENILE-GROUP-PACE-PERIOD-S、PAR-FEEDBACK-REUNION-CALL-GAP-SECONDS、PAR-FEEDBACK-GUARD-REUNION-HAPTIC-GAIN。输出是上述表达式的结果；不是另一个独立维护的配置值。

代码来源：scripts/opening/opening_reunion.gd / scripts/opening/opening_sequence.gd / scripts/opening/opening_escort.gd / scripts/behavior/mother.gd / scripts/level01/waypoint_routes.gd / tests/opening_reunion_test.gd / scripts/opening/opening_juveniles.gd / logs/agent_workflow/o15_opening_shoal/summary.md / scripts/guard_loop/guard_loop.gd / scripts/guard_loop/guard_alarm.gd / scripts/guard_loop/guard_life.gd / scripts/guard_loop/juvenile_group.gd / logs/agent_workflow/o19_opening_reunion/summary.md / scripts/opening/opening_downstream.gd / tests/opening_ambush_test.gd / logs/agent_workflow/o22_reunion_departure/summary.md。公式状态：PROPOSED；O15 无窗口回放验证长途返航、近距实到及单次结束。实窗与设备 UNVERIFIED。 O19 定向验证出圈后早到/迟到、健康恢复、环游、声音请求和模拟触觉、重新报警打断。O22 用可控时钟和键盘回放验证团聚结束即开放下游，豹未离场时原五只可跟队。豹实际离场后只结算一次。实窗及设备 UNVERIFIED。。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。

#### F-FLOW-OPENING-AMBUSH — 开场侧后咬合与活体撤出

第 8 幕五只幼体发出强警报。豹第一次进圈或开始撤游后，按守护的橙圈边界开启或解除警报。实际离场依旧推进团聚。

计算顺序：合格 = CombatResolver 真实提交 ∧ 非连续确认 ∧ 非视觉干扰 ∧ dot(单位化XZ背向, 单位化XZ入射) ≥ cos(radians(clamp(总角, 0, 180) / 2)) − 原容差。撤离移动步长 ≤ 行进速度 × dt；出口取 Coast 首点的 X/Z，Y 取原水中浮姿高度。 警报半径沿用守护配置，r = length((豹实际位置 − 五只幼体平均位置).xz)。启用范围判定后，r <= 警报半径时整群报警，r > 警报半径时解除。

取整：距离 m，时间 s，角度从度换弧度，位置按浮点物理帧推进。。限制：横向重合无侧后方向；侧后总角限在 [0,180]。考察实际受阻位移，出圈解除警报，实际离场推进剧情。只在第 8 幕消费首次合格命中。。条件：独立开场的第 8 幕。旧关独立测试保留两次伏击及绕过。。

例子：接近 1.2 × 0.7 = 0.84 m/s，60 Hz 步长上限约 0.014 m。键盘连续回放在母鳄出西口时，豹比洞口沿下游领先约 10.7 m。原观察区间 3–6 s，开场等待取 3 s。默认失视门槛 0.6 s，搜索时长 clamp(14 s, 10 s, 18 s) = 14 s。180° 的一半是 90°，正后方点积 1。下游目标 Z=75.7 m，空气墙迎水面 Z=77.2 m。3.0 m/s × 1/60 s = 0.05 m 的单帧撤离步长上限，沿既有水路抵达 X=0、Z=-8 m。 当前警报圈半径为 16 m，距离从 15.99 m 增至 16.02 m 时解除；豹继续游向上游终点。

输入参数ID：PAR-WORLD-OPENING-BAY-AMBUSH-WATCH-POSITION、PAR-WORLD-OPENING-BAY-AMBUSH-WATCH-YAW、PAR-WORLD-OPENING-BAY-AMBUSH-SHOAL-POSITION、PAR-FLOW-OPENING-AMBUSH-REFUGE-APPROACH-SPEED-RATIO、PAR-WORLD-OPENING-BAY-COAST-ROUTE-POINTS、PAR-WORLD-OPENING-BAY-DOWNSTREAM-ROUTE-POINTS、PAR-WORLD-OPENING-BAY-CAVE-CENTER-POSITION、PAR-WORLD-OPENING-BAY-BYPASS-ROUTE-POINTS、PAR-WORLD-OPENING-BAY-DOWNSTREAM-GATE-POSITION、PAR-WORLD-OPENING-BAY-DOWNSTREAM-GATE-SIZE、PAR-WORLD-OPENING-BAY-CAVE-ROUTE-POINTS、PAR-WORLD-OPENING-BAY-BYPASS-MUD-OUTLINE、PAR-WORLD-OPENING-BAY-CAVE-POSITION、PAR-ENCOUNTERS-JAGUAR_STEALTH_HEALTH-AMBUSH_ANGLE、PAR-ENCOUNTERS-JAGUAR_PERCEPTION-CONFIRMATION_SECONDS、PAR-ENCOUNTERS-JAGUAR_PERCEPTION-FOV_DEGREES、PAR-ENCOUNTERS-JAGUAR_PERCEPTION-SIGHT_DISTANCE、PAR-ENCOUNTERS-JAGUAR_PERCEPTION-OCCLUDER_MASK、PAR-ENCOUNTERS-JAGUAR_ENCOUNTER-CHASE_DISTANCE、PAR-ENCOUNTERS-JAGUAR_ENCOUNTER-REPATH_SECONDS、PAR-ENCOUNTERS-JAGUAR_ENCOUNTER-LOST_SIGHT_SECONDS、PAR-ENCOUNTERS-JAGUAR_SEARCH-SEARCH_SECONDS、PAR-ENCOUNTERS-JAGUAR_SEARCH-CHECK_SECONDS、PAR-ENCOUNTERS-JAGUAR_MOTION-SEARCH_OFFSET、PAR-ENCOUNTERS-JAGUAR_MOTION-WAYPOINT_TOLERANCE、PAR-ENCOUNTERS-COMBAT_RESOLVER-OBSTACLE_MASK、PAR-ENCOUNTERS-COMBAT_RESOLVER-ATTACK_RADIUS、PAR-ENCOUNTERS-COMBAT_RESOLVER-ARC_DEGREES、PAR-ENCOUNTERS-JAGUAR_MOTHER_RECEIVER-PROTECTION_SECONDS、PAR-ENCOUNTERS-SPLASH_ESCAPE-WINDUP_SECONDS、PAR-ENCOUNTERS-SPLASH_ESCAPE-INTERFERENCE_SECONDS、PAR-ENCOUNTERS-SPLASH_ESCAPE-COOLDOWN_SECONDS、PAR-ENCOUNTERS-JAGUAR_PERCEPTION-SPLASH_RANGE、PAR-ENCOUNTERS-JAGUAR_PERCEPTION-SPLASH_ANGLE、PAR-MOTHER-MOTHER-TURN_INTENT_THRESHOLD、PAR-TERRITORY-JAGUAR_ROUTINE-STALK_SPEED、PAR-TERRITORY-JAGUAR_ROUTINE-TRAVEL_SPEED、PAR-TERRITORY-JAGUAR_ROUTINE-ACCELERATION、PAR-TERRITORY-JAGUAR_ROUTINE-TURN_SPEED、PAR-TERRITORY-JAGUAR_ROUTINE-OBSERVE_SECONDS、PAR-FLOW-OPENING-JAGUAR-LAUNCH-POSITION、PAR-WORLD-ANIMAL_LAB-PROFILE-BODY_SIZE_M、PAR-ENCOUNTERS-ENEMY-NEST_DANGER_RADIUS。输出是上述表达式的结果；不是另一个独立维护的配置值。

代码来源：scripts/opening/opening_ambush.gd / scripts/opening/opening_jaguar_encounter.gd / scripts/opening/opening_refuge_threat.gd / scripts/opening/opening_escort.gd / scripts/opening/opening_jaguar.gd / scripts/level01/jaguar_encounter.gd / scripts/level01/jaguar_motion.gd / scripts/level01/jaguar_search.gd / scripts/level01/jaguar_stealth_health.gd / scripts/level01/jaguar_perception.gd / scripts/level01/combat_resolver.gd / scripts/level01/splash_escape.gd / scenes/opening/opening_sequence.tscn / scenes/opening/opening_bay.tscn / tests/opening_ambush_test.gd / scripts/opening/opening_sequence.gd / scripts/guard_loop/guard_tegu_pack.gd / tests/opening_events_test.gd / logs/agent_workflow/o17_refuge_alarm/summary.md。公式状态：PROPOSED；Godot 4.7.2 无窗口回放覆盖连续扑咬、最后目击点搜索、超时回湾扑咬及两处合法伏击后沿水路撤到上游首点。窗口观感与设备 UNVERIFIED。 O17 无窗口回放覆盖整群报警、边界解警与重新入圈。实窗与设备 UNVERIFIED。。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。

#### F-FLOW-OPENING-SPLASH-ESCORT — 开场甩水、母幼护送与入湾



计算顺序：湿地 = 正水深且水线与当前身体上方之间没有岸体。失视成立 = 生产甩水释放且 JaguarPerception 接受且 interference > 0，随后启动护送。幼体参考路线终点 = 终点 − gap × 个体后距比例，出发延时 = gap × 个体后距比例 / 游速。护送正向看前距离 = gap + 到路线最近点的水平距离。母体朝向进度 = min(母体进度 + 看前距离, 终点)，alignment = max(0, cos(朝向误差))。剩余距离 = 避难湾标记的沿线投影 − 母体进度。母体前进输出 = min(正向意向, clamp(剩余距离 / max(持续速度上限 × dt, 碰撞余量), 0, 1)) × alignment，后退输出 = 负向意向 × alignment。豹重新确认后追赶步长上限 = 潜行速度 × dt × max(0, 朝向对齐度)。

取整：距离 m、角度换弧度、时间 s。逐物理帧检测过界与位置到达，无整米取整。。限制：实际五只都进湾且参考进度到达，母鳄也在湾内才交接。下游以母鳄实际进入、各幼体确在守护水中且投影达到入口尾段为准。下游最低投影 = 入口终点 − gap × (1 + 原尾部参考后距系数)。游速、失视和冷却沿用原限值。。条件：独立开场第 6–7 幕及交接后的绕后入口接近段。。

例子：浅滩到湾的中心距 = hypot(4.8, 34.2) ≈ 34.54 m。gap 2 m、游速 5 m/s 时五条参考终点沿线为 73.07–77.43 m。三条定向键盘回放按 W 后 12 帧向下游实际移动约 0.18–0.76 m。两种先后顺序均可完成入湾交接。躯干尺寸与余量给出约 1.84 m 的路口提前量。开场常规目标臂长 4.2 m，护送时加 3.0 m 至 7.2 m，交接后恢复 4.2 m。

输入参数ID：PAR-FLOW-OPENING-CALIBRATION-JUVENILE-COUNT、PAR-FLOW-OPENING-ESCORT-SWIM-SPEED-MPS、PAR-FLOW-OPENING-ESCORT-FOLLOW-GAP-M、PAR-FLOW-OPENING-ESCORT-JUVENILE-FORMATION、PAR-FLOW-OPENING-ESCORT-FORMATION-WEAVE-RATIO、PAR-PRESENTATION-OPENING-ESCORT-CAMERA-EXTRA-ARM-M、PAR-ENCOUNTERS-SPLASH_ESCAPE-WINDUP_SECONDS、PAR-ENCOUNTERS-SPLASH_ESCAPE-INTERFERENCE_SECONDS、PAR-ENCOUNTERS-SPLASH_ESCAPE-COOLDOWN_SECONDS、PAR-ENCOUNTERS-JAGUAR_PERCEPTION-SPLASH_RANGE、PAR-ENCOUNTERS-JAGUAR_PERCEPTION-SPLASH_ANGLE、PAR-ENCOUNTERS-JAGUAR_PERCEPTION-CONFIRMATION_SECONDS、PAR-ENCOUNTERS-JAGUAR_PERCEPTION-OCCLUDER_MASK、PAR-ENCOUNTERS-JAGUAR_PERCEPTION-FOV_DEGREES、PAR-ENCOUNTERS-PERCEPTION_COMPONENT-EYE_OFFSET、PAR-TERRITORY-JAGUAR_ROUTINE-TURN_SPEED、PAR-TERRITORY-JAGUAR_ROUTINE-STALK_SPEED、PAR-ENCOUNTERS-COMBAT_RESOLVER-ATTACK_RADIUS、PAR-ENCOUNTERS-COMBAT_RESOLVER-ARC_DEGREES、PAR-ENCOUNTERS-JAGUAR_MOTHER_RECEIVER-PROTECTION_SECONDS、PAR-MOTHER-OPENING-P06-BODY-WIDTH-SCALE、PAR-MOTHER-OPENING-P06-BODY-Z-BOUNDS-M、PAR-MOTHER-MOTHER-MOVE_SPEED、PAR-MOTHER-MOTHER-FORWARD_SPEED_MULTIPLIER、PAR-MOTHER-MOTHER-TURN_SPEED、PAR-MOTHER-MOTHER-QUICK_TURN_SECONDS、PAR-MOTHER-MOTHER-BURST_COOLDOWN、PAR-MOTHER-MOTHER-COLLISION_MARGIN、PAR-WORLD-OPENING-BAY-CAVE-SIZE、PAR-WORLD-OPENING-BAY-CAVE-POSITION、PAR-WORLD-OPENING-BAY-WATER-BOTTOM-MASK、PAR-WORLD-OPENING-BAY-REFUGE-BED-Y、PAR-WORLD-OPENING-BAY-REFUGE-POSITION、PAR-WORLD-OPENING-BAY-BYPASS-ENTRY-POSITION、PAR-PRESENTATION-CAMERA_RIG-DEFAULT_PROFILE、PAR-FLOW-JUVENILE-GROUP-SWIM-SPEED-MPS、PAR-FLOW-JUVENILE-GROUP-SWIM-ACCEL-MPS2、PAR-FLOW-JUVENILE-GROUP-TURN-SPEED-DEGREES、PAR-FLOW-JUVENILE-GROUP-MEMBER-RADIUS-M、PAR-FLOW-JUVENILE-GROUP-MEMBER-ACTIVITY-SECONDS、PAR-FLOW-JUVENILE-GROUP-PAUSE-SECONDS、PAR-FLOW-JUVENILE-GROUP-ALARM-WANDER-M、PAR-FLOW-JUVENILE-GROUP-PASSAGE-READY-M、PAR-FLOW-JUVENILE-GROUP-MEMBER-AVOID-TURNS。输出是上述表达式的结果；不是另一个独立维护的配置值。

代码来源：scripts/opening/opening_escort.gd / scripts/opening/opening_rescue.gd / scripts/opening/opening_jaguar.gd / scripts/behavior/mother.gd / scripts/level01/combat_resolver.gd / scripts/level01/jaguar_mother_receiver.gd / scenes/opening/opening_bay.tscn / scripts/level01/splash_escape.gd / scripts/level01/jaguar_perception.gd / tests/opening_escort_test.gd / scripts/opening/opening_juveniles.gd / scripts/opening/opening_downstream.gd / scripts/guard_loop/juvenile_shoal.gd / logs/agent_workflow/o15_opening_shoal/summary.md。公式状态：PROPOSED；O15 无窗口回放验证原护送与实际入场，避难湾强警报可独立转向和短游，实际群中心保持。实窗与设备 UNVERIFIED。。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。

#### F-FLOW-OPENING-JAGUAR-COUNTER — 浅水接近、双方停距与反扑恢复

白木解警且幼体归队后先留出安静间隔。豹现身后产生强警报，实际报警持续达到提示时长后才暂停快转。

计算顺序：mother_reach = min(resolver_radius, snout_offset + mouth_radius + jaguar_body_radius); jaguar_reach_to_root = jaguar_radius + torso_front; reach = min(mother_reach, jaguar_reach_to_root); stop_xz = sqrt(max(0, reach^2 - height_gap^2)); forward_cap = clamp((distance_xz - stop_xz + collision_margin) / max(max_speed * dt, collision_margin), 0, 1); water_root_y = surface_y + body_height * (0.5 - float_fraction); response_remaining_next = max(0, response_remaining - dt); water_bite_offset_y = 0; water_bite_xz = min(profile_water_end_xz, stalk_speed * travel_time); clip_time_at_contact = swim_bite.close; recoil_speed = torso_length / recovery 白木解警到豹现身累计无报警 dt；强警报生效到快转累计实际报警 dt。

取整：距离以米计，时间以秒计。扇形总角度减半再从度换成弧度。逐物理帧跨过相应边界时结算，无整米取整。。限制：前进和扑行系数限幅 [0,1]。入水和恢复要求深度为正，且不超过参考深度加现有碰撞余量。。条件：独立开场第 3–5 幕。旧关沿用原实例值和判定。。

例子：母鳄吻端 3.5875 m + 扫掠半径 0.40 m + 豹碰撞半径 0.35 m = 4.3375 m。回放停点根距 4.3275 m，豹到母鳄躯干前缘 2.5787 m，属于豹的 2.80 m 范围。扑行 0.40 s × 1.2 m/s = 0.48 m，蓄力 0.25 s。侧退计划速度 1.60 m ÷ 0.45 s ≈ 3.56 m/s。O06 一条回放路线使用备用目标后，实际恢复点到豹眼由约 4.154 m 变为约 3.195 m，符合原射程 4.0 m。 安静时长 2.0 s，强警报前置 3.0 s（60 Hz 下为 180 个累计步）。 O23 吻端前向扩至 0.65 m，母鳄正前估距为 4.5875 m。实际停点仍取双方伸及距离的较小值。

输入参数ID：PAR-FLOW-OPENING-JAGUAR-LAUNCH-POSITION、PAR-FLOW-OPENING-JAGUAR-SHORE-POSITION、PAR-FLOW-OPENING-JAGUAR-SHALLOWS-POSITION、PAR-FLOW-OPENING-JAGUAR-RESPONSE-WINDOW-SECONDS、PAR-ENCOUNTERS-COMBAT_RESOLVER-ATTACK_RADIUS、PAR-ENCOUNTERS-COMBAT_RESOLVER-ARC_DEGREES、PAR-ENCOUNTERS-COMBAT_RESOLVER-WINDUP_SECONDS、PAR-ENCOUNTERS-COMBAT_RESOLVER-ACTIVE_SECONDS、PAR-ENCOUNTERS-COMBAT_RESOLVER-RECOVERY_SECONDS、PAR-ENCOUNTERS-COMBAT_RESOLVER-ATTACK_COOLDOWN、PAR-ENCOUNTERS-JAGUAR_PERCEPTION-CONFIRMATION_SECONDS、PAR-ENCOUNTERS-JAGUAR_PERCEPTION-SPLASH_RANGE、PAR-ENCOUNTERS-JAGUAR_MOTHER_RECEIVER-PROTECTION_SECONDS、PAR-MOTHER-MOTHER-QUICK_TURN_SECONDS、PAR-MOTHER-MOTHER-COLLISION_MARGIN、PAR-MOTHER-OPENING-P06-BODY-Z-BOUNDS-M、PAR-MOTHER-MOTHER-MOVE_SPEED、PAR-MOTHER-MOTHER-FORWARD_SPEED_MULTIPLIER、PAR-ENCOUNTERS-P08-BITE-MOUTH_OFFSET_M、PAR-ENCOUNTERS-P08-BITE-MOUTH_RADIUS_M、PAR-TERRITORY-JAGUAR_ROUTINE-STALK_SPEED、PAR-WORLD-ANIMAL_LAB-PROFILE-BODY_SIZE_M、PAR-WORLD-P07-WATER-FLOAT_FRACTION、PAR-PRESENTATION-P09-BITE_LOAD_METADATA、PAR-PRESENTATION-P09-JAGUAR-ANIMATION-METADATA、PAR-WORLD-P09-POUNCE-PROFILE、PAR-FLOW-OPENING-WHITEWOOD-QUIET-BEFORE-JAGUAR-SECONDS、PAR-FLOW-OPENING-JAGUAR-WARNING-LEAD-SECONDS。输出是上述表达式的结果；不是另一个独立维护的配置值。

代码来源：scenes/opening/opening_sequence.tscn / scenes/opening/opening_bay.tscn / resources/animal/jaguar_p09_v1.tres / scripts/opening/opening_sequence.gd / scripts/opening/opening_counter.gd / scripts/opening/opening_jaguar.gd / scripts/animal/main_mother_motor.gd / tests/opening_rescue_test.gd / tests/opening_escort_test.gd / scripts/guard_loop/guard_alarm.gd / tests/opening_ambush_test.gd / logs/agent_workflow/o21_whitewood_alarm_handoff/summary.md / resources/animal/guard_mother_bite_settings.tres / logs/agent_workflow/o23_mother_bite_reach/summary.md。公式状态：PROPOSED；60 Hz 开场回放实测水咬闭颌与接触对齐、未出手约 2 s 后直接反击。窗口内出手时，原定截止时点可以跨过，豹要等母鳄完成收招。实际前向接触被拒绝。人工画面与设备 UNVERIFIED。 O21 曾验证 123 帧解警至强警报间隔及 37 帧未暂停强警报。2026-12-10 在 60 Hz 完整回放再次测得 123 帧解警至强警报间隔，以及新时长下 181 帧未暂停强警报。实窗和设备 UNVERIFIED。。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。

#### F-FLOW-OPENING-WHITEWOOD-SHOAL-DISTANCE — 浅滩到白木按平面距离减半



计算顺序：d = hypot(Shoal.x - Whitewood.x, Shoal.z - Whitewood.z); d_new ≈ d_old / 2

取整：场景落点 Z 使用 9.5 m，距离展示至四位小数。。限制：仅独立开场。浅滩标记固定，使用水平距离。。条件：白木救援 O04 正式开场，其他入口保留原摆位。。

例子：浅滩标记 (0.1, 31)，白木从 (-3.7, -12.5) 移到 (-3.7, 9.5)，距离从 43.6657 m 变为 21.8332 m。

输入参数ID：PAR-FLOW-OPENING-WHITEWOOD-SHOAL-DISTANCE。输出是上述表达式的结果；不是另一个独立维护的配置值。

代码来源：scenes/opening/opening_bay.tscn / scenes/opening/opening_sequence.tscn / tests/opening_rescue_test.gd。公式状态：CONFIRMED；关联场景距离断言通过。。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。

#### F-FLOW-OPENING-CALIBRATION-SWIM — 校准等待时幼体的绕游间距



计算顺序：s=fposmod(s+v*dt,L); spacing=L/N; juvenile_s(i)=fposmod(s+i*spacing,L)

取整：连续曲线采样，无整数和按帧取整。。限制：偏移位于 [0,L)，L 取实际烘焙曲线长度。。条件：历史：旧豹岸校准等待。2026-11-23 改为静态站位后停用。。

例子：每一物理帧在 60 Hz 前进约 0.0275 m。四只幼体之间各隔四分之一圈。

输入参数ID：PAR-FLOW-OPENING-CALIBRATION-SWIM-CURVE、PAR-FLOW-OPENING-CALIBRATION-JUVENILE-COUNT、PAR-FLOW-OPENING-RESCUE-JUVENILE-SWIM-SPEED-MPS。输出是上述表达式的结果；不是另一个独立维护的配置值。

代码来源：scenes/opening/opening_sequence.tscn / scripts/opening/opening_rescue.gd / tests/opening_rescue_test.gd。公式状态：DEPRECATED；旧闭合游线历史证据。当前等待用静态站位。。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。

#### F-FLOW-OPENING-WHITEWOOD-RESCUE — 白木救援警戒、引导与撤离判定

白木段由三只原型泰加蜥围近。镜头面向掉队幼体及三只就位点的平均位置。真实咬中正面蜥后，该蜥原地死亡，两侧蜥沿各自路线撤到出口。 最后一只侧翼撤远后解除弱警报，幼体归队后安排安静间隔。

计算顺序：approach_delay = max(0, push_seconds - (land_distance / land_speed + swim_distance / swim_speed) + physics_step); alarm: reached_water_entry && depth > 0 && no_bank_over_water; shot ends: all three reach pressure marks; exit: each surviving flank is at its own exit and d_xz(flank, original_alarm_point) > alarm_distance; snout = -caiman_head_box.min_z * visual_scale; stop = max(torso_front, snout) + projected_near_edge(tegu_display_box union hurtbox) + bite_gap; teach: d_xz(mother, tegu) <= stop && facing_dot >= cos(turn_intent_threshold); forward_out = min(forward_in, sqrt(clamp((d_xz - stop) / waypoint_tolerance, 0, 1))) * max(cos(yaw_error), 0); opening_mouth_z = -snout; opening_resolver_radius = max(default_radius, opening_mouth_box_bound_radius + length(hurtbox_size)/2); regroup_position_next = move_toward(juvenile_position, regroup_point, juvenile_swim_speed_mps * physics_step); hold_mother: confirmed_hit && attack_recovered; quiet_start: both flanks exited, the juvenile regrouped, and GuardAlarm resolved empty

取整：位置按每个物理帧平移，无整米取整。归队在到点的物理帧判定。贴近门槛包含等号，撤离必须超过门槛。。限制：转向与前进意向限幅。接近期间屏蔽手动转向、后退、咬合、快转和甩水。松开前进则停止水平移动。正式咬合阶段依原规则受理手动操作。。条件：独立开场第 1–2 幕白木群蜥遭遇。。

例子：母鳄吻端 1.435×2.5 = 3.5875 m。蜥受击盒 0.59×0.37×1.57 m，吻端扫掠半径 0.4 m，根节点粗筛约 4.8463 m。停点中心水平距 4.4489 m，吻端包络至受击盒之间余 0.2378 m。约 14.59 m ÷ 8.0 m/s ≈ 1.824 s，60 Hz 下实测 110 帧（1.8333 s）。 东岸与上游两只就位时距白木警报点约 3.20 / 2.85 m，撤离至各自起点时约 9.05 / 10.06 m。 安静时长 2.0 s，强警报前置 3.0 s（60 Hz 下为 180 个累计步）。 O23 白木母鳄宽扫掠粗筛实读约 5.7965 m。

输入参数ID：PAR-FLOW-OPENING-RESCUE-ALARM-DISTANCE-M、PAR-FLOW-OPENING-RESCUE-JUVENILE-SWIM-SPEED-MPS、PAR-FLOW-OPENING-RESCUE-JUVENILE-WAYPOINTS、PAR-PRESENTATION-OPENING-ALARM-PUSH-SECONDS、PAR-ENCOUNTERS-OPENING-RESCUE-TEGU-APPROACH-SPEED-MPS、PAR-ENCOUNTERS-OPENING-TEGU-SWIM-APPROACH-SPEED-MPS、PAR-ENCOUNTERS-OPENING-TEGU-SWIM-RETREAT-SPEED-MPS、PAR-ENCOUNTERS-OPENING-RESCUE-TEGU-WAYPOINTS、PAR-ENCOUNTERS-COMBAT_RESOLVER-ATTACK_RADIUS、PAR-ENCOUNTERS-COMBAT_RESOLVER-ARC_DEGREES、PAR-ENCOUNTERS-P08-BITE-ASSIST_RANGE_M、PAR-ENCOUNTERS-P08-BITE-ASSIST_ARC_DEGREES、PAR-ENCOUNTERS-P08-BITE-MOUTH_OFFSET_M、PAR-ENCOUNTERS-P08-BITE-MOUTH_RADIUS_M、PAR-ENCOUNTERS-OPENING-RESCUE-TEGU-HURTBOX-SIZE、PAR-WORLD-P06-ATTACK-MOTION、PAR-WORLD-P11-HULL-CAIMAN、PAR-WORLD-P11-HULL-TEGU、PAR-MOTHER-OPENING-P06-BODY-Z-BOUNDS-M、PAR-PRESENTATION-OPENING-P06-VISUAL-SCALE、PAR-PRESENTATION-OPENING-RESCUE-TEGU-VISUAL-SCALE、PAR-FLOW-OPENING-RESCUE-BITE-GAP-M、PAR-MOTHER-MOTHER-TURN_INTENT_THRESHOLD、PAR-MOTHER-MOTHER-WAYPOINT_TOLERANCE、PAR-INPUT-INPUT_GATEWAY-TRIGGER_PRESS、PAR-INPUT-INPUT_GATEWAY-TRIGGER_RELEASE、PAR-INPUT-INPUT_GATEWAY-ATTACK_COOLDOWN、PAR-ENCOUNTERS-OPENING-RESCUE-TEGU-RETREAT-SPEED-MPS、PAR-ENCOUNTERS-OPENING-RESCUE-TEGU-RECOIL-SECONDS、PAR-PRESENTATION-P10-TEGU-CLIP_METADATA、PAR-ENCOUNTERS-OPENING-RESCUE-TEGU-EAST-ROUTE、PAR-ENCOUNTERS-OPENING-RESCUE-TEGU-UPSTREAM-ROUTE、PAR-FLOW-OPENING-WHITEWOOD-QUIET-BEFORE-JAGUAR-SECONDS、PAR-FLOW-OPENING-JAGUAR-WARNING-LEAD-SECONDS、PAR-ENCOUNTERS-P08-BITE-MOUTH_HALF_WIDTH_M、PAR-ENCOUNTERS-P08-BITE-MOUTH_REAR_TOLERANCE_M。输出是上述表达式的结果；不是另一个独立维护的配置值。

代码来源：scripts/core/input_gateway.gd / scripts/opening/opening_sequence.gd / scripts/opening/opening_rescue.gd / scripts/opening/opening_tegu.gd / scenes/opening/opening_sequence.tscn / tests/opening_rescue_test.gd / scripts/opening/opening_tegu_flanks.gd / resources/animal/tegu_p10_v1.tres / logs/agent_workflow/o20_whitewood_tegu_pack/summary.md / scripts/guard_loop/guard_alarm.gd / tests/opening_ambush_test.gd / logs/agent_workflow/o21_whitewood_alarm_handoff/summary.md / resources/animal/guard_mother_bite_settings.tres / logs/agent_workflow/o23_mother_bite_reach/summary.md。公式状态：PROPOSED；独立开场自动回放验证幼体在命中时起游，收招后母鳄位置固定。O21 之前，蜥实际撤离且幼体归队后直接显示幼体群警报字幕。硬件和设计者验收 UNVERIFIED。 O20 键盘回放验证三个逼近方向、正面死亡、两只分别实际退出和最后一只门禁。实窗待验。 O21 曾验证 123 帧解警至强警报间隔及 37 帧未暂停强警报。2026-12-10 在 60 Hz 完整回放再次测得 123 帧解警至强警报间隔，以及新时长下 181 帧未暂停强警报。实窗和设备 UNVERIFIED。。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。

#### F-J11-GUARD — Jaguar direct danger, abandoned pursuit and mother return

SEARCH is not offspring danger and does not count as abandoned pursuit. It does not indefinitely block deescalated return. A-volume containment and JaguarAttack instance radius reused. No attack-to-offspring/HP system invented.

计算顺序：nest=alive AND inside(A); direct=confirmed/combat/near_attack OR nest OR unresolved_weak; pursuit=ROUTINE|INVESTIGATE AND !direct AND !RETURN AND player_outward_aligned_motion AND nest_distance>return_distance; accumulate uninterrupted pursuit_seconds; return=!direct AND !paused AND nest_distance>return_distance AND (strong_phase_resolved OR deescalated_previous_direct_threat OR sustained_pursuit); arrival uses return_home_radius

取整：Float, no explicit rounding。限制：Existing geometry includes boundary; distance > return_distance; alignment >= pursuit_alignment; elapsed >= pursuit_seconds; attack proximity <= JaguarAttack.attack_radius。条件：J11 Main/JaguarIntegration; old weak-enemy pursuit_return_enabled remains false and unchanged。

例子：Chase then remote SEARCH with nest distance>8m -> existing return allowed, no fake encounter result. ROUTINE outward aligned pursuit for 1.2s -> one boundary event. Defensive chase -> zero pursuit.

输入参数ID：PAR-FLOW-GAME_LOOP-RETURN_DISTANCE、PAR-FLOW-GAME_LOOP-RETURN_HOME_RADIUS、PAR-FLOW-GAME_LOOP-PURSUIT_SECONDS、PAR-FLOW-GAME_LOOP-PURSUIT_ALIGNMENT、PAR-WORLD-GAMEPLAY_ZONES-SIZE-FEDE42E4DE、PAR-WORLD-GAMEPLAY_ZONES-POSITION-D79D66CE21、PAR-ENCOUNTERS-COMBAT_RESOLVER-ATTACK_RADIUS。输出是上述表达式的结果；不是另一个独立维护的配置值。

代码来源：scripts/level01/jaguar_integration.gd; scripts/level01/jaguar_actor.gd; scripts/core/game_loop.gd; tests/jaguar_integration_test.gd。公式状态：PROPOSED；47 controlled Main checks; manual traversal/visual/hardware UNVERIFIED。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。

### 改数值之前

先从Parameter ID查询注册表的calculation_dependencies、formula_ids、scene_overrides、use_sites和runtime_assignments。后两项含词法候选，必须核对对象身份；确认覆盖链见注册表notes和[覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)。当前所属系统改变不重建Parameter ID；重命名要保留迁移别名。

未确认：绝大多数正式设计值、未采样状态的动态最终值、真实摄像头/USB/音频体感。纯配置直接赋值的公式为N/A；未知上下限或历史为UNKNOWN，不能猜测。
#### F-G02-JUVENILE-SHOAL — 幼体个体状态、离群半径与窄道匹配

首幕一出现，四只幼体便在固定群中心附近探索。等待 Enter 或校准时也继续短游。探索到达目标后重新选择活动，个体错开停歇。

计算顺序：有效半径 = max(配置半径, 出生最远水平偏移)。自由活动时超过 0.8 × 有效半径的个体优先靠回。每步移动后个体到引导中心和实际位置均值的水平距离均须不超过有效半径。

取整：以物理帧更新，米和秒用浮点数。。限制：个体遵守水域与同伴间距。开场初始已有重叠时，允许从当前间距向外分离。警报停止自由迁移并启动个体聚拢短游，开场护送继续执行原路线。。条件：守护副本幼体群及完整开场的定点群游、护送、过河和报警阶段。。

例子：默认有效活动半径 2.5 m，靠拢门槛 2.0 m，当前地图通行探测半径约 2.353 m。窄道各成员距各自目标不超过 0.08 m 才放行引导中心。 第一幕只有一只提议向东移动时，可在净空允许的前提下让另一只向西等距移动，两只的位移和为零。 首幕现有到达容差为 0.08 m。某只到达目标时，其他有效探索成员不足两只，则继续抽取探索目标。

输入参数ID：PAR-FLOW-JUVENILE-GROUP-MEMBER-RADIUS-M、PAR-FLOW-JUVENILE-GROUP-MEMBER-ACTIVITY-SECONDS、PAR-FLOW-JUVENILE-GROUP-PASSAGE-PROBE-M、PAR-FLOW-JUVENILE-GROUP-SOFT-LEASH-RATIO、PAR-FLOW-JUVENILE-GROUP-PASSAGE-READY-M、PAR-FLOW-JUVENILE-GROUP-MEMBER-AVOID-TURNS、PAR-FLOW-JUVENILE-GROUP-PEER-BUFFER-M、PAR-FLOW-JUVENILE-GROUP-PEER-LOOKAHEAD-DIAMETERS、PAR-FLOW-JUVENILE-GROUP-OPENING-FORMATION、PAR-FLOW-JUVENILE-GROUP-PAUSE-SECONDS、PAR-FLOW-JUVENILE-GROUP-SWIM-SPEED-LIMIT-MPS。输出是上述表达式的结果；不是另一个独立维护的配置值。

代码来源：scripts/guard_loop/juvenile_group.gd scripts/guard_loop/juvenile_shoal.gd tests/guard_life_test.gd tests/guard_juvenile_peer_test.gd tests/guard_juvenile_roaming_test.gd logs/agent_workflow/g02_post_spawn/ scripts/opening/opening_juveniles.gd logs/agent_workflow/o15_opening_shoal/summary.md tests/opening_juvenile_swim_test.gd logs/agent_workflow/o16_opening_swim/summary.md logs/agent_workflow/o18_initial_shoal/summary.md。公式状态：PROPOSED；同入口两次 900 秒回放均在东侧水道和下游换位、交错停歇。两次 1200 秒回放通过窄道、净空、离群半径与游速检查。停歇同伴避让三项通过。窗口观感 UNVERIFIED。 O16 三种子各四只幼体前三秒移动约 0.16–0.96 m，群中心漂移小于 0.000004 m。 O18 无窗口覆盖未确认和姿势未就绪，20 秒内持续可见位移，群中心与原半径按定向用例复核。实窗观感 UNVERIFIED。。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。

<!-- PARAMETER_REGISTRY_GENERATED_END -->
