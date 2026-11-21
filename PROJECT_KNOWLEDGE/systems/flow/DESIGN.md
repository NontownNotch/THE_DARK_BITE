# 关卡目标、守护与结果

## 独立开场教学

掉队幼体呼救，玩家靠近并咬退泰加蜥。美洲豹从另一岸逼近，母鳄转身迎敌却被逼回浅水。玩家甩水扰乱豹的视线，护送幼体入湾，再借岸边遮挡绕后击退豹。威胁解除后，母鳄自主游回幼体身边。团聚后开放通往新主关的下游水道。[九幕排演与试玩入口](../../../docs/opening/DESIGN.md)

O01 先开放新湾试走。可从白木转向豹岸，沿浅滩进芦苇湾，再游到下游；也可沿泥岸外侧绕行后原路返湾。正式遭遇按九幕逐步接入。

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

### 类别 J

| ID／名称／用途 | 默认 → 当前实现 | 运行时有效值 | 单位／范围 | 增大／减小 | 设计／实现状态 |
|---|---|---|---|---|---|
| <a id="par-flow-level_director-all_actions"></a>**PAR-FLOW-LEVEL_DIRECTOR-ALL_ACTIONS**<br>教学五动作完成位标<br>配置教学五动作完成位标；适用对象与分支见来源、使用条件和关联公式。 | (1 << 5) - 1 → (1 << 5) - 1 | Main/LevelDirector=31 | bitmask（位标）<br>N/A…N/A | ↑N/A（编码/选择值，不能按大或小调平衡）<br>↓N/A（编码/选择值，不能按大或小调平衡） | UNKNOWN / VERIFIED |

### 本系统公式与计算案例

下列例子是说明运算步骤，不是新批准的设计值。每个公式的参数依赖由FORMULAS.json中的Parameter ID关联；同一参数修改后必须复核所有引用它的公式。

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
<!-- PARAMETER_REGISTRY_GENERATED_END -->
