# 关卡目标、守护与结果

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

开始介绍→学习移动与威慑→守护→幼体报警→接近弱敌→弱敌确实撤离或死亡→旧美洲豹遭遇→美洲豹返岸，威胁淡出。最后提示本阶段演示结束，R重试。它是遭遇演示，不是已有完整胜利结算。

教学会观察前后左右与攻击意向，并要求实际走一段路；Enter可跳过。弱敌“逃了一下”不会马上让任务完成，必须有确认退出或死亡。美洲豹解除由旧返岸行为报告。

## 目标体验与缺口

完整目标还包括幼体安全、过度追逐边界、母体自主返回和结果呈现。当前没有幼体血量/失败系统，默认返回触发关闭，没有正式完成/失败画面或世界检查点。旧文档对这些有提案，不能说都已实施。

~~~mermaid
flowchart LR
  A["介绍/学习"] --> B["守护/报警"]
  B --> C["弱敌接近与解除"]
  C --> D["旧强敌遭遇与脱离"]
  D --> E["现实现：威胁淡出/演示结束"]
  E -.-> F["目标：自主返回"]
  F -.-> G["待定：完整结果与重试设计"]
~~~

例如玩家让泰加蜥撤离后又引来美洲豹，可以绕路断线，看到威胁淡出。但现在不会因为幼体安全而自动出现“通关”，也不会自动走完整返回段。

## 未确定事项

临时停返航何时结束、G01–I01跳过是否仍有效、完整胜败条件/检查点范围，以及新Jaguar绕过事件怎样接入，均需负责人确认。R只重置当前原型，不能当存档加载。

<!-- PARAMETER_REGISTRY_GENERATED_BEGIN -->
## 数值档案（单一注册表生成）

整理日期：2026-11-16；源码基线296df9b；采集/隔离启动采样日期2026-11-15。

等待、门槛和开关描述当前遭遇流程，不代表完整守护已经接通。默认自动返航关闭，幼体无血量/完整胜败；旧设计文档中的生命或升级建议没有被当作当前数值。

本节仅由[PARAMETERS.json](../../parameters/PARAMETERS.json)生成，禁止在这里另改一份数值。完整27项以上字段（类型、最小/最大、步长、场景节点、行号、依赖、历史、来源、备注）均按Parameter ID查注册表。正式设计值UNKNOWN表示没有独立批准证据；实现值不能自行升级为正式值。

实现状态VERIFIED仅覆盖明确的属性读取或资源头检查；运行时列仅是隔离键盘INTRO/独立J01数据采样，不代表完整动态流程、视觉或硬件。OVERRIDDEN表示某些实例有覆盖，须按上下文读，不能全局替换。

### 怎样读表

类别：A玩法，C战斗，E敌人与AI，G移动物理，H场景碰撞动画，I界面/视觉与感官表现，J技术配置，K调试。位置、索引、协议号与文件统计不是通用平衡旋钮。范围如来自export_range只约束Inspector编辑提示，代码另有clamp时才是运行限制。

### 类别 A

| ID／名称／用途 | 默认 → 当前实现 | 运行时有效值 | 单位／范围 | 增大／减小 | 设计／实现状态 |
|---|---|---|---|---|---|
| <a id="par-flow-game_loop-guard_seconds"></a>**PAR-FLOW-GAME_LOOP-GUARD_SECONDS**<br>弱敌开始接近前等待<br>配置弱敌开始接近前等待；适用对象与分支见来源、使用条件和关联公式。 | 2.0 → 2.0 | Main=2.0 | s<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-flow-game_loop-pursuit_alignment"></a>**PAR-FLOW-GAME_LOOP-PURSUIT_ALIGNMENT**<br>追敌方向点积门槛<br>配置追敌方向点积门槛；适用对象与分支见来源、使用条件和关联公式。 | 0.75 → 0.75 | Main=0.75 | 无量纲（含比例/权重/门槛，非全部0–1）<br>0.0…1.0 | ↑抬高对应比较门槛；进入/退出和大于/小于判定不能混同。<br>↓降低比较门槛，可能更易触发或更难退出；详见源码条件。 | UNKNOWN / VERIFIED |
| <a id="par-flow-game_loop-pursuit_return_enabled"></a>**PAR-FLOW-GAME_LOOP-PURSUIT_RETURN_ENABLED**<br>追逐触发返航开关<br>配置追逐触发返航开关；适用对象与分支见来源、使用条件和关联公式。 | false → false | Main=False | N/A（开关）<br>N/A…N/A | ↑true启用该分支；是否有生产调用见条件。<br>↓false关闭该分支，不等同删除实现。 | UNKNOWN / VERIFIED |
| <a id="par-flow-game_loop-pursuit_seconds"></a>**PAR-FLOW-GAME_LOOP-PURSUIT_SECONDS**<br>持续过追逐判定时间<br>配置持续过追逐判定时间；适用对象与分支见来源、使用条件和关联公式。 | 1.2 → 1.2 | Main=1.2 | s<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-flow-game_loop-return_distance"></a>**PAR-FLOW-GAME_LOOP-RETURN_DISTANCE**<br>追逐返航距离门槛<br>配置追逐返航距离门槛；适用对象与分支见来源、使用条件和关联公式。 | 8.0 → 8.0 | Main=8.0 | m（按当前世界坐标约定）<br>UNKNOWN | ↑扩大对应查询/到达/影响范围；不同用途对难度可能相反，按公式判断。<br>↓缩小对应范围；可能改变识别、退出证明或可达性。 | UNKNOWN / VERIFIED |
| <a id="par-flow-game_loop-return_home_radius"></a>**PAR-FLOW-GAME_LOOP-RETURN_HOME_RADIUS**<br>返航结束幼体半径<br>配置返航结束幼体半径；适用对象与分支见来源、使用条件和关联公式。 | 3.2 → 3.2 | Main=3.2 | m（按当前世界坐标约定）<br>UNKNOWN | ↑扩大对应查询/到达/影响范围；不同用途对难度可能相反，按公式判断。<br>↓缩小对应范围；可能改变识别、退出证明或可达性。 | UNKNOWN / VERIFIED |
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

### 改数值之前

先从Parameter ID查询注册表的calculation_dependencies、formula_ids、scene_overrides、use_sites和runtime_assignments。后两项含词法候选，必须核对对象身份；确认覆盖链见注册表notes和[覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)。当前所属系统改变不重建Parameter ID；重命名要保留迁移别名。

未确认：绝大多数正式设计值、未采样状态的动态最终值、真实摄像头/USB/音频体感。纯配置直接赋值的公式为N/A；未知上下限或历史为UNKNOWN，不能猜测。
<!-- PARAMETER_REGISTRY_GENERATED_END -->
