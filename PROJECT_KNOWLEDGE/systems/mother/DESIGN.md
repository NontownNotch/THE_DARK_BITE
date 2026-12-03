# 母体运动与自主性

## 给设计者 · 守护副本 G01

用 W/S 表达进退，A/D 表达转向。按住 W 朝岸游，有可走的水路时母鳄会自己转向，沿岸游过去。贴岸受阻时，保持进退意向会让母鳄小步转向，或沿能通行的方向持续让位，恢复后继续游。松开进退停止水平让位。浅滩上也保持游姿。贴岸按 E 可以原地转完半圈，碰到其他动物仍会受阻。Space 咬击，Q 在水中甩水。

## 给 Agent · 守护副本 G01

副本使用 Main 的实体运动、咬击和水体组件，沿用 P06 躯干宽度倍率与前后边界。母体移除探测落脚点、登岸推进和涉水状态。干岸和迎坡碰撞进入原绕障候选筛选，普通位移、受击位移和咬击前冲共用水域许可。守护吻部继续探测同行实体，咬击沿用吻端扫掠与遮挡复核。实际岸线手感 UNVERIFIED。

## P 系列设计｜玩家给方向，母鳄走自己的路

- **进退与绕障（P05、P14）**。W/S 表达向前或向后，A/D 表达转向，进退时也能转。母鳄会用吻部提前探墙、用躯干判断能否通过。贴墙时可以沿边走或后退腾出空间，通道太窄就停。动画按实际转动幅度表现轻弯或重弯。
- **游动与出招（P06、P07、P14）**。目前以水面游泳为主。轻转时身体微弯，持续转向时弯得更明显；一次咬击先张嘴蓄势，再突进闭口，水里会跃出水面再落回。普通走动、返航和攻击各有自己的节奏。
- **回到幼体身边（P14）**。威胁降低、母鳄离幼体太远时，她会接过方向，沿可走的路线回到两只幼体所在的巢区。验收时看母鳄是否实际游过 B 区主渠或支渠并抵达照料范围。完整手玩仍待复核。
- **独立浅湾（O02）**。新湾使用生产母鳄的运动和实体扫掠。水面空旷时一次快转掉头半圈，岸边会在接触前停下。按住快转不会在冷却后继续转。屏幕上的母鳄跟随实际执行的位姿。
- **回程洞局部引导（O02）**。沿东侧窄道保持前进，母鳄会主动沿弯道减速转进洞口，摆正后恢复直游。松开前进结束引导，主动转向可以接管。碰撞检查继续决定实际能走的路径。
- **连续绕后引导（O07）**。回镜到路口后按住 W，母鳄会沿东侧绕路和回程洞游回主水道。松手可停，继续前进可从当前位置续游，左右转向优先。
- **芦苇湾自主返航（O08）**。持续追逐撤游的豹时，母鳄提前掉头返湾。会合后仍会对新的持续追逐作出同样反应。松手等待时，尚未会合的母鳄在豹离场后沿水道游回。校准暂停后回中可续游。[开场试玩](../../../docs/opening/PLAYTEST.md#o08-自主团聚)

[母鳄主关卡接入与返航记录](../../../docs/TDB_ANIMAL_SYSTEM_PLAN/STATUS.md) · [守护流程](../flow/DESIGN.md)

母鳄的躯干盒围住身体核心，两侧为躯干留少量余量，四肢可以伸出，尾侧在躯干后缘收住。前胸外缘留在躯干盒之外，为狭窄水道的实际返航留出转身空间。

主关卡母鳄会在吻部接近墙时提前调整路线。已经贴住时可后退或沿墙离开，遇到狭窄返航转点时优先保证身体实到幼体目标。

2026-11-18 P05实验消费增量：用户要求完全使用主游戏移动策略，新实验LocalAvoidance直接继承本系统Mother及MotherBurst，复用实际策略方法/原默认值，不再维护近似绕行算法。生产源码、参数值、Main场景及自主返回流程均未改；只在实验Motor适配整身碰撞、重力/坡度及虚拟→实际位姿提交。新增继承消费证据不改变下方设计批准/冲突状态；实验旧a/b和避障种子不再控制当前运动。新Resource main_movement_overrides默认空，来源仍为本系统导出参数，27个轨迹/几何/短动作检查通过，实体设备/视觉待验。

- Document ID: PK-M05-DESIGN
- 标题：母体运动与自主性
- 文档版本：1.1
- 设计状态：CONFLICT
- 实现状态：PARTIAL
- 权威状态：当前用户明确原则/源码事实/历史提案分列；不以实现代批准
- 证据来源：当前用户AGENTS；mother.gd；mother_burst.gd；game_loop.gd:9及_update_pursuit；历史tracker:312–326
- 最后验证的 Git commit：296df9b2b67526bdf9a038cf0c8d9099790445b5
- 最后验证日期：2026-11-16（文档一致性；数值采样2026-11-15）
- 相关模块：M05
- 状态对象：本系统当前原型的功能代码范围；三类文档一致，不以未验收代替代码缺口
- 验证状态：隔离启动；动作手感/完整返航与通行UNVERIFIED

母体是一位会照料幼体、根据身体和通道判断如何行动的动物。已确认的体验目标是玩家提出意向，母体自行选择局部路线，并在威胁降低且离幼体过远时返回。

## 现在的动作感受

用 W/S 或身体动作表达进退。A/D 或肩部转向逐步改变母鳄朝向。岔口按住一个方向时，母鳄会在那一侧找能游过的水路。选好后松开方向、继续前进，她会接着转过这段弯。通路受阻时她会重新找路。松开进退后，她会停下。

例如玩家要求穿过狭窄根缝：母体会尝试避开，仍过不去就停住。这里的自主性是碰撞安全与局部路线判断，不代表它已理解整个森林生态或拥有全地图智能。

## 返回目标与当前差异

J11通过语义整合请求现有返航：弱敌已解除且无直接危险、母幼距离超过照料门槛，强敌结果已成立或此前直接威胁已下降时，母体可接管总体方向；豹放弃直接目标后持续向外追杀也可触发守护边界。远处搜索/巡逻不持续拉母体离巢。沿用Mother.begin_return与原局部路线、碰撞、校准暂停及RETURN优先级，不修改母体脚本或运动参数。旧弱敌追逐开关仍关闭。

~~~mermaid
flowchart TD
  I["玩家提出方向/进退"] --> S{"身体能安全通过？"}
  S -->|能| M["按实际朝向行动"]
  S -->|局部受阻| A["绕行尝试或停止"]
  R["返回能力被明确请求"] --> H["沿可达路径回到幼体合理半径"]
  U["J11安全/照料语义请求"] --> H
~~~

## 边界与未确定

L1+R1 可请求原地急转。返航和冷却优先，同行动物能挡住急转。靠岸时也能原地转完，接着游动仍沿水路。独立移动冲刺入口目前关闭。咬击中的前冲属于攻击动作。母鳄可以沿已规划的路线返航，任意岔口的自动选路仍未开放。

J11复用已有门槛，公式保持PROPOSED，未批准新的平衡数值。视觉动作、完整返航和狭窄处手感需人在Godot中验证；本轮没有更改任何运动参数。

<!-- PARAMETER_REGISTRY_GENERATED_BEGIN -->
## 数值档案（单一注册表生成）

整理日期：2026-11-16；历史调查基线296df9b（采样2026-11-15）。后续增量的实际commit、源码哈希、采样日期与验证范围以注册表及COVERAGE_AND_VALIDATION为准，不把调查基线当作所有条目的当前版本。

母体运动同时受速度、向前倍率、转弯折扣、碰撞与状态约束。基础速度不是最终速度；返回开关关闭不等于返回速度失效或实现被删除。

本节仅由[PARAMETERS.json](../../parameters/PARAMETERS.json)生成，禁止在这里另改一份数值。完整27项以上字段（类型、最小/最大、步长、场景节点、行号、依赖、历史、来源、备注）均按Parameter ID查注册表。正式设计值UNKNOWN表示没有独立批准证据；实现值不能自行升级为正式值。

实现状态VERIFIED仅覆盖条目明确记录的验证范围。运行时列汇集不同日期、对象和范围的证据，既有历史隔离INTRO/J01数据，也有后续Jaguar实验台及真实Main组合的隔离检查；必须结合每条runtime_effective_value的context、node、source与scope读取，不能混成单一当前值，也不代表整局动态流程、视觉或硬件通过。OVERRIDDEN表示某些实例有覆盖，须按上下文读，不能全局替换。

### 怎样读表

类别：A玩法，C战斗，E敌人与AI，G移动物理，H场景碰撞动画，I界面/视觉与感官表现，J技术配置，K调试。位置、索引、协议号与文件统计不是通用平衡旋钮。范围如来自export_range只约束Inspector编辑提示，代码另有clamp时才是运行限制。

### 类别 G

| ID／名称／用途 | 默认 → 当前实现 | 运行时有效值 | 单位／范围 | 增大／减小 | 设计／实现状态 |
|---|---|---|---|---|---|
| <a id="par-mother-mother-anticipation_seconds"></a>**PAR-MOTHER-MOTHER-ANTICIPATION_SECONDS**<br>运动前瞻时间<br>配置运动前瞻时间；适用对象与分支见来源、使用条件和关联公式。 | 0.9 → 0.9 | Main/MotherPlaceholder=0.9 | s<br>0.1…2.0 | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-mother-mother-avoidance_angle"></a>**PAR-MOTHER-MOTHER-AVOIDANCE_ANGLE**<br>局部绕障角度<br>配置局部绕障角度；适用对象与分支见来源、使用条件和关联公式。 | 0.8 → 0.8 | Main/MotherPlaceholder=0.8 | rad<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-mother-mother-avoidance_min_speed"></a>**PAR-MOTHER-MOTHER-AVOIDANCE_MIN_SPEED**<br>避障最低速度比例<br>配置避障最低速度比例；适用对象与分支见来源、使用条件和关联公式。 | 0.4 → 0.4 | Main/MotherPlaceholder=0.4 | UNKNOWN<br>0.1…1.0 | ↑相应速度/变化率/幅度更高；须区分控制输入、角色速度和反馈幅度。<br>↓相应变化更慢/更弱；实际结果还受限幅、状态、碰撞约束。 | UNKNOWN / VERIFIED |
| <a id="par-mother-mother-avoidance_turn_limit"></a>**PAR-MOTHER-MOTHER-AVOIDANCE_TURN_LIMIT**<br>绕障转向限制<br>配置绕障转向限制；适用对象与分支见来源、使用条件和关联公式。 | 0.8 → 0.8 | Main/MotherPlaceholder=0.8 | rad<br>0.1…1.5 | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-mother-mother-burst_cooldown"></a>**PAR-MOTHER-MOTHER-BURST_COOLDOWN**<br>短动作冷却<br>配置短动作冷却；适用对象与分支见来源、使用条件和关联公式。 | 1.0 → 1.0 | Main/MotherPlaceholder=1.0; O02 独立浅湾键盘定向=1; G04 守护副本键盘快转=1.0 | UNKNOWN<br>UNKNOWN | ↑相应动作/更新更迟或更少；与其他阶段总时长同时约束。<br>↓更早/更频繁；不保证能绕过其他冷却或释放门槛。 | UNKNOWN / VERIFIED |
| <a id="par-mother-mother-burst_turn_step"></a>**PAR-MOTHER-MOTHER-BURST_TURN_STEP**<br>急转碰撞检查角步长<br>配置急转角子步上限，用于逐段检查同行姿态。 | 0.05 → 0.05 | Main/MotherPlaceholder=0.05; O02 独立浅湾键盘定向=0.05; G04 守护副本键盘快转=0.05; 守护副本贴墙与同行夹具=0.05 | rad<br>0.01…0.05 | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-mother-mother-collision_margin"></a>**PAR-MOTHER-MOTHER-COLLISION_MARGIN**<br>碰撞查询安全边距<br>配置碰撞查询安全边距；适用对象与分支见来源、使用条件和关联公式。 | 0.01 → 0.01 | Main/MotherPlaceholder=0.01 | m（按当前世界坐标约定）<br>0.001…0.1 | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-mother-mother-corner_release_distance"></a>**PAR-MOTHER-MOTHER-CORNER_RELEASE_DISTANCE**<br>卡角让位最大距离<br>配置卡角让位最大距离；适用对象与分支见来源、使用条件和关联公式。 | 0.25 → 0.25 | Main/MotherPlaceholder=0.25 | m（按当前世界坐标约定）<br>0.05…0.5 | ↑扩大对应查询/到达/影响范围；不同用途对难度可能相反，按公式判断。<br>↓缩小对应范围；可能改变识别、退出证明或可达性。 | UNKNOWN / VERIFIED |
| <a id="par-mother-mother-corner_release_speed"></a>**PAR-MOTHER-MOTHER-CORNER_RELEASE_SPEED**<br>卡角让位速度<br>配置卡角让位速度；适用对象与分支见来源、使用条件和关联公式。 | 0.8 → 0.8 | Main/MotherPlaceholder=0.8 | m/s<br>0.1…1.5 | ↑相应速度/变化率/幅度更高；须区分控制输入、角色速度和反馈幅度。<br>↓相应变化更慢/更弱；实际结果还受限幅、状态、碰撞约束。 | UNKNOWN / VERIFIED |
| <a id="par-mother-mother-dash_distance"></a>**PAR-MOTHER-MOTHER-DASH_DISTANCE**<br>突进距离<br>配置突进距离；适用对象与分支见来源、使用条件和关联公式。 | 5.0 → 5.0 | Main/MotherPlaceholder=5.0 | m（按当前世界坐标约定）<br>UNKNOWN | ↑扩大对应查询/到达/影响范围；不同用途对难度可能相反，按公式判断。<br>↓缩小对应范围；可能改变识别、退出证明或可达性。 | UNKNOWN / VERIFIED |
| <a id="par-mother-mother-dash_seconds"></a>**PAR-MOTHER-MOTHER-DASH_SECONDS**<br>突进持续时间<br>配置突进持续时间；适用对象与分支见来源、使用条件和关联公式。 | 0.35 → 0.35 | Main/MotherPlaceholder=0.35 | s<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-mother-mother-forward_speed_multiplier"></a>**PAR-MOTHER-MOTHER-FORWARD_SPEED_MULTIPLIER**<br>向前移动倍率<br>配置向前移动倍率；适用对象与分支见来源、使用条件和关联公式。 | 1.5 → 1.5 | Main/MotherPlaceholder=1.5; O02 独立浅湾键盘定向=1.5 | 无量纲（含比例/权重/门槛，非全部0–1）<br>UNKNOWN | ↑相应速度/变化率/幅度更高；须区分控制输入、角色速度和反馈幅度。<br>↓相应变化更慢/更弱；实际结果还受限幅、状态、碰撞约束。 | UNKNOWN / VERIFIED |
| <a id="par-mother-mother-look_ahead"></a>**PAR-MOTHER-MOTHER-LOOK_AHEAD**<br>避障最短前探距离<br>配置避障最短前探距离；适用对象与分支见来源、使用条件和关联公式。 | 1.5 → 1.5 | Main/MotherPlaceholder=1.5 | m（按当前世界坐标约定）<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-mother-mother-move_speed"></a>**PAR-MOTHER-MOTHER-MOVE_SPEED**<br>母体基础移动速度<br>配置母体基础移动速度；适用对象与分支见来源、使用条件和关联公式。 | 3.0 → 3.0 | Main/MotherPlaceholder=3.0; O02 独立浅湾键盘定向=3 | m/s<br>UNKNOWN | ↑相应速度/变化率/幅度更高；须区分控制输入、角色速度和反馈幅度。<br>↓相应变化更慢/更弱；实际结果还受限幅、状态、碰撞约束。 | UNKNOWN / OVERRIDDEN |
| <a id="par-mother-mother-moving_turn_scale"></a>**PAR-MOTHER-MOTHER-MOVING_TURN_SCALE**<br>移动中转向倍率<br>配置移动中转向倍率；适用对象与分支见来源、使用条件和关联公式。 | 1.0 → 1.0 | Main/MotherPlaceholder=1.0 | UNKNOWN<br>0.1…1.0 | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-mother-mother-path_stall_seconds"></a>**PAR-MOTHER-MOTHER-PATH_STALL_SECONDS**<br>路径停滞重规划等待<br>配置路径停滞重规划等待；适用对象与分支见来源、使用条件和关联公式。 | 5.0 → 5.0 | Main/MotherPlaceholder=5.0 | s<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-mother-mother-quick_turn_seconds"></a>**PAR-MOTHER-MOTHER-QUICK_TURN_SECONDS**<br>急转持续时间<br>配置急转持续时间；适用对象与分支见来源、使用条件和关联公式。 | 0.45 → 0.45 | Main/MotherPlaceholder=0.45; O02 独立浅湾键盘定向=0.45; G04 守护副本键盘快转=0.45; 守护副本贴墙快转=0.45 | s<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-mother-mother-return_speed"></a>**PAR-MOTHER-MOTHER-RETURN_SPEED**<br>自主返回速度<br>配置自主返回速度；适用对象与分支见来源、使用条件和关联公式。 | 3.6 → 3.6 | Main/MotherPlaceholder=3.6 | rad/s<br>UNKNOWN | ↑相应速度/变化率/幅度更高；须区分控制输入、角色速度和反馈幅度。<br>↓相应变化更慢/更弱；实际结果还受限幅、状态、碰撞约束。 | UNKNOWN / VERIFIED |
| <a id="par-mother-mother-stationary_turn_scale"></a>**PAR-MOTHER-MOTHER-STATIONARY_TURN_SCALE**<br>原地转向倍率<br>配置原地转向倍率；适用对象与分支见来源、使用条件和关联公式。 | 0.8 → 0.8 | Main/MotherPlaceholder=0.8 | UNKNOWN<br>0.1…1.0 | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-mother-mother-steering_brake"></a>**PAR-MOTHER-MOTHER-STEERING_BRAKE**<br>转向卸力角加速度<br>配置转向卸力角加速度；适用对象与分支见来源、使用条件和关联公式。 | 1.8 → 1.8 | Main/MotherPlaceholder=1.8 | rad/s²<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-mother-mother-steering_response"></a>**PAR-MOTHER-MOTHER-STEERING_RESPONSE**<br>起转角加速度<br>配置起转角加速度；适用对象与分支见来源、使用条件和关联公式。 | 1.2 → 1.2 | Main/MotherPlaceholder=1.2 | rad/s²<br>UNKNOWN | ↑相应速度/变化率/幅度更高；须区分控制输入、角色速度和反馈幅度。<br>↓相应变化更慢/更弱；实际结果还受限幅、状态、碰撞约束。 | UNKNOWN / VERIFIED |
| <a id="par-mother-mother-turn_intent_threshold"></a>**PAR-MOTHER-MOTHER-TURN_INTENT_THRESHOLD**<br>新转向意向门槛<br>绝对转向输入须超过此门槛。新方向接管普通绕行，保持同方向时只接纳该侧安全候选。 | 0.1 → 0.1 | Main/MotherPlaceholder=0.1 | UNKNOWN<br>0.01…0.5 | ↑抬高对应比较门槛；进入/退出和大于/小于判定不能混同。<br>↓降低比较门槛，可能更易触发或更难退出；详见源码条件。 | UNKNOWN / VERIFIED |
| <a id="par-mother-mother-turn_slowdown"></a>**PAR-MOTHER-MOTHER-TURN_SLOWDOWN**<br>转弯减速比例<br>配置转弯减速比例；适用对象与分支见来源、使用条件和关联公式。 | 0.2 → 0.2 | Main/MotherPlaceholder=0.2 | UNKNOWN<br>0.0…0.5 | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-mother-mother-turn_speed"></a>**PAR-MOTHER-MOTHER-TURN_SPEED**<br>最大转向角速度<br>配置最大转向角速度；适用对象与分支见来源、使用条件和关联公式。 | 1.0 → 1.0 | Main/MotherPlaceholder=1.0; O02 独立浅湾键盘定向=1 | rad/s<br>UNKNOWN | ↑相应速度/变化率/幅度更高；须区分控制输入、角色速度和反馈幅度。<br>↓相应变化更慢/更弱；实际结果还受限幅、状态、碰撞约束。 | UNKNOWN / VERIFIED |
| <a id="par-mother-mother-waypoint_tolerance"></a>**PAR-MOTHER-MOTHER-WAYPOINT_TOLERANCE**<br>抵达路点容差<br>配置抵达路点容差；适用对象与分支见来源、使用条件和关联公式。 | 0.3 → 0.3 | Main/MotherPlaceholder=0.3; O04 独立开场白木救援=0.3 | m（按当前世界坐标约定）<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |

### 类别 H

| ID／名称／用途 | 默认 → 当前实现 | 运行时有效值 | 单位／范围 | 增大／减小 | 设计／实现状态 |
|---|---|---|---|---|---|
| <a id="par-mother-main-p06-body-width-scale"></a>**PAR-MOTHER-MAIN-P06-BODY-WIDTH-SCALE**<br>Main P06 母鳄躯干碰撞宽度倍率<br>只收窄 Main P06 身体盒的横向尺寸。Motor 与 Waypoints 共用同一个实例盒。 | 0.65 → 0.65 | Main P06 躯干宽 1.04 m，1.10 m 夹缝通过；旧 Motor 原尺寸。G01 守护副本实测躯干宽 1.04 m。 | ratio<br>0.1…1.0 | ↑身体左右阻挡范围加宽<br>↓身体左右阻挡范围收窄 | PROPOSED / VERIFIED |
| <a id="par-mother-main-p06-body-z-bounds-m"></a>**PAR-MOTHER-MAIN-P06-BODY-Z-BOUNDS-M**<br>Main P06 母鳄躯干盒前后边界<br>使用前后局部 Z 边界生成母鳄躯干核心长度及中心偏移。 | Vector2(-1.75, -0.15) → Vector2(-1.75, -0.15) | Main 与 G01 守护副本躯干长均为 1.60 m，中心局部 Z=-0.95 m。返航、线框和岸线取样使用同一偏移。 | m<br>UNKNOWN | ↑所改边界朝尾侧移动<br>↓所改边界朝吻侧移动 | PROPOSED / VERIFIED |
| <a id="par-mother-opening-p06-body-width-scale"></a>**PAR-MOTHER-OPENING-P06-BODY-WIDTH-SCALE**<br>开场 P06 躯干盒横向倍率<br>由基础盒横宽得到开场母鳄的躯干宽度。 | 0.65 → 0.65 | 实际读出躯干横宽 1.04 m＝1.60×0.65。 | ratio<br>UNKNOWN | ↑UNKNOWN<br>↓UNKNOWN | PROPOSED / VERIFIED |
| <a id="par-mother-opening-p06-body-z-bounds-m"></a>**PAR-MOTHER-OPENING-P06-BODY-Z-BOUNDS-M**<br>开场 P06 躯干前后边界<br>限定开场母鳄躯干盒的纵向尺寸与偏移。 | Vector2(-1.75, -0.15) → Vector2(-1.75, -0.15) | 实际读出体长 1.60 m，盒中心局部 Z 为 -0.95 m。 | m<br>UNKNOWN | ↑UNKNOWN<br>↓UNKNOWN | PROPOSED / VERIFIED |
| <a id="par-mother-opening-p06-mesh-bounds"></a>**PAR-MOTHER-OPENING-P06-MESH-BOUNDS**<br>开场母鳄基础躯干与构图盒<br>给 Motor 提供基础盒并给随行镜头提供取景参考。 | Vector3(1.6, 0.55, 2.8) → Vector3(1.6, 0.55, 2.8) | 基础盒静态核对，最终躯干 1.04×0.55×1.60 m 实际读出。 | m<br>UNKNOWN | ↑UNKNOWN<br>↓UNKNOWN | PROPOSED / VERIFIED |

### 类别 J

| ID／名称／用途 | 默认 → 当前实现 | 运行时有效值 | 单位／范围 | 增大／减小 | 设计／实现状态 |
|---|---|---|---|---|---|
| <a id="par-mother-mother-obstacle_mask"></a>**PAR-MOTHER-MOTHER-OBSTACLE_MASK**<br>实体障碍查询位标<br>用于普通转向、平移和突进的地形查询。原地急转由同行碰撞层决定是否继续。 | 1 → 1 | Main/MotherPlaceholder=1 | bitmask（位标）<br>N/A…N/A | ↑N/A（编码/选择值，不能按大或小调平衡）<br>↓N/A（编码/选择值，不能按大或小调平衡） | UNKNOWN / VERIFIED |

### 本系统公式与计算案例

下列例子是说明运算步骤，不是新批准的设计值。每个公式的参数依赖由FORMULAS.json中的Parameter ID关联；同一参数修改后必须复核所有引用它的公式。

#### F-MOVE-TRAVEL — 实际朝向移动与转弯收速

基础速度还会乘向前倍率和转弯折扣，所以基础速度不是玩家最终前进速度。

计算顺序：f=clamp(forward,-1,1); r=clamp(abs(yaw_rate)/max(turn_speed,0.001),0,1); scale=1-turn_slowdown*r; if f>0: scale*=forward_speed_multiplier; requested_speed=f*move_speed*scale; 实际位移还受扫掠/障碍限制

取整：浮点计算；未显式取整。限制：以表达式中的clamp/min/max及使用条件为准。条件：当前源码分支；动态场景结果不据此冒充实测。

例子：默认满前进、直行理论4.5m/s；最大转向比率下请求3.6m/s；满后退直行请求-3m/s。碰撞后实际速度可更低。

输入参数ID：PAR-MOTHER-MOTHER-MOVE_SPEED、PAR-MOTHER-MOTHER-FORWARD_SPEED_MULTIPLIER、PAR-MOTHER-MOTHER-TURN_SLOWDOWN、PAR-MOTHER-MOTHER-TURN_SPEED。输出是上述表达式的结果；不是另一个独立维护的配置值。

代码来源：scripts/behavior/mother.gd:advance/_steer。公式状态：UNKNOWN；UNVERIFIED（除另列启动采样值外）。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。

#### F-MOVE-STEER — 角速度的建立与刹停

角速度逐步接近目标，反向先刹到零。新方向接管普通移动时清除旧绕行，松开后用短前瞻接着转向已接纳的路线。

计算顺序：rate_limit=turn_speed*lerp(stationary_turn_scale,moving_turn_scale,abs(forward)); target=-turn*rate_limit; reversing=yaw_rate*target<0; response=brake if reversing or abs(target)<abs(yaw_rate) else response; yaw_rate=move_toward(yaw_rate,0 if reversing else target,response*dt); turn_side=-sign(turn) if abs(turn)>turn_intent_threshold else 0; directed bypass requires angle_difference(body_yaw,candidate)*turn_side>0; recovery_turn_step=min(turn_speed*dt, pi-turn_used); recovery_shift=min(corner_release_speed*dt, max(look_ahead, corner_release_distance)-shift_used)

取整：浮点计算；未显式取整。限制：以表达式中的clamp/min/max及使用条件为准。条件：当前源码分支；动态场景结果不据此冒充实测。

例子：满移动时转速上限1rad/s；从静止按1.2rad/s²建立到上限理论约0.83s；刹1rad/s按1.8rad/s²约0.56s。

输入参数ID：PAR-MOTHER-MOTHER-TURN_SPEED、PAR-MOTHER-MOTHER-STATIONARY_TURN_SCALE、PAR-MOTHER-MOTHER-MOVING_TURN_SCALE、PAR-MOTHER-MOTHER-STEERING_RESPONSE、PAR-MOTHER-MOTHER-STEERING_BRAKE、PAR-MOTHER-MOTHER-TURN_INTENT_THRESHOLD、PAR-MOTHER-MOTHER-LOOK_AHEAD、PAR-MOTHER-MOTHER-CORNER_RELEASE_DISTANCE、PAR-MOTHER-MOTHER-CORNER_RELEASE_SPEED。输出是上述表达式的结果；不是另一个独立维护的配置值。

代码来源：scripts/behavior/mother.gd:advance/_steer/_navigate/_find_bypass / scripts/animal/main_mother_avoidance.gd:_release_advisory_contact / tests/guard_tegu_test.gd:verify_native_shore / tests/opening_controls_test.gd:_test_shore_contact_recovery。公式状态：UNKNOWN；先前守护左右镜像 7/7。O30 守护副本两处定向卡点恢复游动。重复搜索耗时下降。O31 对原开场和合场三个余留卡点复测均恢复游动，松开后水平停止。完整实窗与设备 UNVERIFIED。。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。

#### F-MOVE-RETURN — 返航速度与安全门控

返航会先对准路径并避免超越目标；当前自动触发关闭，不把返航速度当常规行进速度。

计算顺序：alignment=max(0,heading·direction); speed=min(return_speed*alignment,distance/dt); 若有routes且偏航差>0.2rad: speed=0; 追逐触发另需enabled/解除/离巢距离/向敌且离巢/持续时间全成立

取整：浮点计算；未显式取整。限制：以表达式中的clamp/min/max及使用条件为准。条件：当前源码分支；动态场景结果不据此冒充实测。

例子：即使距离超过8m，默认开关false也不会触发返航。显式调用返航且朝向完全一致时，上限3.6m/s，不足一个步长时以距离/dt限速。

输入参数ID：PAR-MOTHER-MOTHER-RETURN_SPEED、PAR-FLOW-GAME_LOOP-PURSUIT_RETURN_ENABLED、PAR-FLOW-GAME_LOOP-RETURN_DISTANCE、PAR-FLOW-GAME_LOOP-RETURN_HOME_RADIUS、PAR-FLOW-GAME_LOOP-PURSUIT_SECONDS、PAR-FLOW-GAME_LOOP-PURSUIT_ALIGNMENT。输出是上述表达式的结果；不是另一个独立维护的配置值。

代码来源：scripts/behavior/mother.gd:advance；scripts/core/game_loop.gd:_update_pursuit。公式状态：UNKNOWN；UNVERIFIED（除另列启动采样值外）。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。

#### F-MOVE-BURST — 有限突进和180度急转

突进分段扫掠地形。原地急转逐角步核对同行碰撞，竖向浮动仍扫掠，转身期间不应用横向恢复。

计算顺序：dt=clamp(delta,0,0.1); dash_step=min(remaining,dash_distance/max(0.01,dash_seconds)*dt); turn_angle=min(remaining,PI/max(0.01,quick_turn_seconds)*dt); 每段角度<=max(0.001,burst_turn_step)

取整：浮点计算；未显式取整。限制：以表达式中的clamp/min/max及使用条件为准。条件：母体未返航且动作可接收输入。独立开场和守护副本的 E 键沿用现有意向与冷却。地形拦截适用于常规转动和位移，原地急转接受同行层的角步限制。

例子：保留突进理论约14.29m/s、持续0.35s，当前入口禁用。守护副本用既有 0.45 s 在 60 Hz 下实转 27 帧。测试墙旁完成约 180°，水平位移 0 m。切换到同行层的同一夹具可以挡住急转。

输入参数ID：PAR-MOTHER-MOTHER-DASH_DISTANCE、PAR-MOTHER-MOTHER-DASH_SECONDS、PAR-MOTHER-MOTHER-QUICK_TURN_SECONDS、PAR-MOTHER-MOTHER-BURST_TURN_STEP、PAR-MOTHER-MOTHER-BURST_COOLDOWN。输出是上述表达式的结果；不是另一个独立维护的配置值。

代码来源：scripts/behavior/mother_burst.gd:advance / scripts/animal/local_avoidance.gd:_quick_turn_clear / scripts/animal/main_mother_motor.gd:_move_swim_vertical。公式状态：UNKNOWN；守护快转 11/11，独立开场 46/46，G07 28/28。实窗、真实岸线手感及设备 UNVERIFIED。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。

#### F-P14-MOTHER-HEAD-AVOIDANCE — 主关卡母鳄吻部避障扫掠

沿用拟合头盒及展示倍率构成只供避障的前部探测，原身体碰撞盒仍提供关卡碰撞与路点判定。

计算顺序：probe_size = fitted_head_box.size * display_scale; probe_center_xz = fitted_head_box.center_xz * display_scale; turn_steps = max(1,ceil(abs(delta_yaw)*head_reach/rotation_sweep_step_m)); Guard head_mask = peer_core.collision_layer; Main/O02 head_mask = body.collision_mask at bind_head

取整：旋转子段向上取整；距离用米、角度用弧度。。限制：使用拟合代理盒。整网格弯身与咬击接触分别由现有动画和咬击扫掠处理。守护躯干仍检查地形和水域。。条件：Main、守护副本或 O02 的母鳄 P06 平面移动。返航回退规则用于 Main。。

例子：展示 2.5 倍时，拟合头盒前端约伸到根前方 3.59 m，现躯干盒前端 1.75 m。

输入参数ID：PAR-WORLD-P11-HULL-CAIMAN、PAR-PRESENTATION-MAIN-MOTHER-P06-VISUAL-SCALE、PAR-PRESENTATION-OPENING-P06-VISUAL-SCALE、PAR-WORLD-ANIMAL_LAB-PROFILE-ROTATION_SWEEP_STEP_M、PAR-MOTHER-MOTHER-PATH_STALL_SECONDS、PAR-MOTHER-MOTHER-OBSTACLE_MASK、PAR-WORLD-ANIMAL_LAB-CONFIG-ACTOR_LAYER、PAR-WORLD-P11-PEER-CORE-HORIZONTAL-RATIO。输出是上述表达式的结果；不是另一个独立维护的配置值。

代码来源：scripts/animal/main_mother_avoidance.gd scripts/animal/main_bite_reactions.gd scripts/guard_loop/guard_jaguar.gd resources/animal/p11_collision_fit.tres tests/main_mother_p06_test.gd tests/opening_controls_test.gd。公式状态：PROPOSED；Main 定向扫掠与 B 返航为历史验证。守护实测见 logs/agent_workflow/guard_mother_head_collision/。全图视觉和硬件 UNVERIFIED。。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。

#### F-P14-MOTHER-BODY-WIDTH — P06 母鳄躯干碰撞宽度

P06 从场景母体盒尺寸派生身体盒。Main 的物理推进和路点查询共享该实例盒。

计算顺序：body_box_width = authored_size.x * width_scale

取整：浮点米制，不取整。。限制：应用于 Main、守护副本与 O02 的 P06 母鳄。。条件：P06 Motor 装配时。。

例子：Main、守护副本和 O02 的基础横宽 1.6 m × 0.65 得到 1.04 m。相对 Main 上一版 1.20 m，每侧收 0.08 m。

输入参数ID：PAR-PRESENTATION-MAIN-SIZE-2D12A37312、PAR-MOTHER-MAIN-P06-BODY-WIDTH-SCALE、PAR-MOTHER-OPENING-P06-MESH-BOUNDS、PAR-MOTHER-OPENING-P06-BODY-WIDTH-SCALE。输出是上述表达式的结果；不是另一个独立维护的配置值。

代码来源：scripts/core/game_loop.gd scripts/guard_loop/guard_loop.gd scripts/animal/main_mother_motor.gd scripts/level01/waypoint_routes.gd tests/main_mother_p06_test.gd scenes/opening/opening_controls.tscn tests/opening_controls_test.gd。公式状态：PROPOSED；Main 1.10 m 夹缝和 B 返航通过，O02 读出 1.04 m 并验证碰撞掉头。G01 守护副本实际盒宽 1.04 m。人工画面与硬件 UNVERIFIED。。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。

#### F-P14-MOTHER-BODY-DEPTH — 母鳄躯干盒前后边界与扫掠位置

原根坐标仍服务意向与返航目标，躯干盒在路点旋转和物理扫掠中使用同一局部偏移。

计算顺序：depth=abs(rear_z-front_z); center_z=(front_z+rear_z)/2; box_origin=root_world_position+yaw_basis*Vector3(0,0,center_z)

取整：浮点米制，不取整。。限制：两边界相等时沿用原深度和零偏移。适用于 Main、守护副本与 O02 的 P06。。条件：P06 Motor 绑定和扫掠时。。

例子：Main、守护副本与 O02 均取前 -1.75 m、后 -0.15 m，长度 1.60 m，中心 -0.95 m。

输入参数ID：PAR-MOTHER-MAIN-P06-BODY-Z-BOUNDS-M、PAR-MOTHER-OPENING-P06-BODY-Z-BOUNDS-M、PAR-WORLD-ANIMAL_LAB-PROFILE-ROTATION_SWEEP_STEP_M。输出是上述表达式的结果；不是另一个独立维护的配置值。

代码来源：scripts/animal/main_mother_motor.gd scripts/guard_loop/guard_loop.gd scripts/behavior/mother.gd scripts/animal/local_avoidance.gd scripts/level01/waypoint_routes.gd tests/opening_controls_test.gd。公式状态：PROPOSED；主关卡实图返航与后退夹具通过。O02 读出长度和中心，实体快转与咬合碰撞通过。G01 实测副本盒长和中心。人工画面及硬件 UNVERIFIED。。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。

### 改数值之前

先从Parameter ID查询注册表的calculation_dependencies、formula_ids、scene_overrides、use_sites和runtime_assignments。后两项含词法候选，必须核对对象身份；确认覆盖链见注册表notes和[覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)。当前所属系统改变不重建Parameter ID；重命名要保留迁移别名。

未确认：绝大多数正式设计值、未采样状态的动态最终值、真实摄像头/USB/音频体感。纯配置直接赋值的公式为N/A；未知上下限或历史为UNKNOWN，不能猜测。
<!-- PARAMETER_REGISTRY_GENERATED_END -->
