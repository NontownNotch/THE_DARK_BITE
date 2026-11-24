# 美洲豹领地：当前生产行为与边界

## P 系列设计｜换了动物动作，保留领地行为（P09、P14）

美洲豹从 F 区的观察、嗅探等活动开始，按当前可达路线在领地内自主移动。看到或听到母鳄时会中断日常行为，直接目标丢失后转为搜索，搜索结束可恢复巡逻。走路、慢跑和转身跟实际移动连起来。路线允许时，豹也能浮游巡逻或继续追逐，水中用划水姿势前探咬击。

主关卡已接入新豹。可到 F 区观察它是否从原观察点走到嗅探点，上下坡时支撑脚是否稳，随后是否能继续巡逻；再在允许的水道观察追逐、失视和恢复日常。指定路线有自动证据，完整巡逻、游戏观感和实体设备仍待人工确认。

[豹巡逻与主关卡接入](../../../docs/TDB_ANIMAL_SYSTEM_PLAN/STATUS.md) · [遭遇、伏击和绕过](../encounters/DESIGN.md)

- Document ID: PK-M17-DESIGN
- 标题：美洲豹领地：当前生产行为与边界
- 文档版本：1.3
- 设计状态：UNKNOWN
- 实现状态：IMPLEMENTED（领地数据、选点与活动执行；不代表后续遭遇能力完成）
- 权威状态：当前用户明确原则/源码事实/历史提案分列；不以实现代批准
- 证据来源：J01 Map、J02 Memory/Director、J03 Routine、生产JaguarActor及J04–J07接线；当前导航等价/性能证据与tracker
- 最后核对的 Git commit：2c563d30d15916aed95ba79c4ebd8de76e4e6dc5 + 未提交的生产接入/导航阻塞修复；200fad/296df9b保留为早期调查基线
- 最后验证日期：2026-11-16（本轮导航与实际Main定向检查；历史默认采样保持原记录）
- 相关模块：M06、M17、M20–24
- 状态对象：本系统当前原型的功能代码范围；三类文档一致，不以未验收代替代码缺口
- 验证状态：J01–J06用户tracker已PASS；本轮导航32项、Utility119项、Routine52项、Main33项通过；J07/关卡接入人工WAITING_TEST，实际流畅度与完整遍历UNVERIFIED

当前主关卡已由JaguarActor使用该系统：美洲豹根据领地目标自主移动、休息、观察、嗅闻和水边检查，再被声音调查或真实视觉确认打断。旧Jaguar已退出生产入口，只保留历史回归。

“领地记忆”记住区域访问时间、访问次数、陈旧度、近期惩罚与事件兴趣；“效用选择”给可达区域打分后决定下一处，Routine执行实际路径、到达和动作计时。J01–J07现已接入Main；候选数值仍是PROPOSED，生产接入或性能修复不代替正式平衡批准。

## 当前确实做了什么

完成了A–G七区资料及17个活动锚点。锚点是“这里适合某种活动”的地点记录，不是固定巡逻顺序。A没有日常旅行锚点，A/G低兴趣；F是核心岸域，E/B是通道，C水边，D观察点。

独立测试球可以沿现有可达路线走，并报告不可达原因。地图允许LAND/SHALLOW_WATER/SWIM三种通行标签；这些是配置许可，不代表美洲豹已拥有上岸、浅水和游泳动画，也不证明真实水深。

例如在测试场景选C，测试球会连续走向C；放一个实体障碍堵住C后，应报告失败并保持原位置，不会偷偷瞬移到目标。

J02另有独立的选点面板：访问后陈旧度重置、近期惩罚升高，未访问越久陈旧度越高，显式事件兴趣逐渐衰减。候选先排除当前区域、刚离开的区域、没有日常锚点及实际不可达区域，再按适宜度、陈旧度、兴趣、观察价值、实际路径成本和两类惩罚评分。从高分候选中按分数加权抽选；当前有效目标有最短保持与分差滞回，失效目标不能借保持期留存。

评分按时间或行为结束重算，未每帧抽签；没有合适目标时返回HOLD_OBSERVE与空路径，保留原地。J02只产生意向，J03在生产Actor中执行真实到达、动作计时和完成重选；暂停期间记忆继续老化。V键模拟到达只属于独立Utility实验台，不能混同主关卡操作或实际移动证据。

路径许可使用空间索引缩小候选，再做原区域、距离、水道关闭和巢穴排除判断。一次同步evaluate内共享本次检查，不跨帧沿用；下一次调用重新读取配置/区域变换和碰撞。Jaguar的A*只改变图展开顺序，路径成本权重和公式不变，母体保留Dijkstra顺序。实际移动仍逐步扫掠，不能因缓存绕过新障碍。性能证据为headless逻辑计时，不替代F5实际画面验收。

~~~mermaid
flowchart LR
  D["已完成：七区/锚点数据"] --> P["已完成：路径许可与可视化"]
  P --> U["已完成：记忆/效用目标选择"]
  U --> R["已完成：实际移动/活动/到达重选"]
  R --> M["已接Main：感知/调查/追击/搜索衔接"]
  M -->|搜索失败| U
  M --> X["后续已接入：水花干扰、伏击、绕过和守护返航"]
~~~

## 仍待人工确认

J01–J06 已由用户在任务表标为通过。J08 水花、J09 两次伏击、J10 绕过结算和 J11 守护返航衔接在后续批次接入主关卡。搜索失败后，豹可以恢复日常活动，强敌结果仍由合法绕过或击杀决定。完整巡逻观感、关卡遍历和实际画面流畅度仍待人工确认。正式平衡数值仍待批准。

<!-- PARAMETER_REGISTRY_GENERATED_BEGIN -->
## 数值档案（单一注册表生成）

整理日期：2026-11-16；历史调查基线296df9b（采样2026-11-15）。后续增量的实际commit、源码哈希、采样日期与验证范围以注册表及COVERAGE_AND_VALIDATION为准，不把调查基线当作所有条目的当前版本。

J01地图、J02记忆/Utility与J03活动执行层已通过JaguarActor接入真实Main，并与J04–J07衔接。目标选择仍使用适宜度、观察价值、巢穴规避、访问记忆和真实路径成本，不使用固定巡逻表。许可空间索引及一次同步重选内的导航批次仅减少重复检查，不改巢穴/碰撞/水道许可，也不跨帧缓存。候选数值的PROPOSED状态不因接入或性能修复升级为正式批准；后续未实现能力及人工验收另列。

本节仅由[PARAMETERS.json](../../parameters/PARAMETERS.json)生成，禁止在这里另改一份数值。完整27项以上字段（类型、最小/最大、步长、场景节点、行号、依赖、历史、来源、备注）均按Parameter ID查注册表。正式设计值UNKNOWN表示没有独立批准证据；实现值不能自行升级为正式值。

实现状态VERIFIED仅覆盖条目明确记录的验证范围。运行时列汇集不同日期、对象和范围的证据，既有历史隔离INTRO/J01数据，也有后续Jaguar实验台及真实Main组合的隔离检查；必须结合每条runtime_effective_value的context、node、source与scope读取，不能混成单一当前值，也不代表整局动态流程、视觉或硬件通过。OVERRIDDEN表示某些实例有覆盖，须按上下文读，不能全局替换。

### 怎样读表

类别：A玩法，C战斗，E敌人与AI，G移动物理，H场景碰撞动画，I界面/视觉与感官表现，J技术配置，K调试。位置、索引、协议号与文件统计不是通用平衡旋钮。范围如来自export_range只约束Inspector编辑提示，代码另有clamp时才是运行限制。

### 类别 E

| ID／名称／用途 | 默认 → 当前实现 | 运行时有效值 | 单位／范围 | 增大／减小 | 设计／实现状态 |
|---|---|---|---|---|---|
| <a id="par-territory-jaguar_routine-acceleration"></a>**PAR-TERRITORY-JAGUAR_ROUTINE-ACCELERATION**<br>移动加速度<br>J03隔离Routine执行参数；不改变Main旧Jaguar。 | 4.0 → 4.0 | J03_ISOLATED_REAL_TERRAIN_NOT_MAIN=4.0; MAIN_COMPOSED_J01_J07_REAL_TERRAIN_KEYBOARD_NO_HARDWARE=4.0 | unit/s^2<br>N/A…N/A | ↑时长增加停留；速度/加速度/转速增加对应变化率；减速距离增大则提前减速；摆头周期增大则变慢；种子无单调效果<br>↓与增加效果相反，仍受执行端floor/clamp与扫掠碰撞约束 | PROPOSED / VERIFIED |
| <a id="par-territory-jaguar_routine-blocked_seconds"></a>**PAR-TERRITORY-JAGUAR_ROUTINE-BLOCKED_SECONDS**<br>无进展超时<br>J03隔离Routine执行参数；不改变Main旧Jaguar。 | 3.0 → 3.0 | J03_ISOLATED_REAL_TERRAIN_NOT_MAIN=3.0; MAIN_COMPOSED_J01_J07_REAL_TERRAIN_KEYBOARD_NO_HARDWARE=3.0 | s<br>N/A…N/A | ↑时长增加停留；速度/加速度/转速增加对应变化率；减速距离增大则提前减速；摆头周期增大则变慢；种子无单调效果<br>↓与增加效果相反，仍受执行端floor/clamp与扫掠碰撞约束 | PROPOSED / VERIFIED |
| <a id="par-territory-jaguar_routine-glance_angle"></a>**PAR-TERRITORY-JAGUAR_ROUTINE-GLANCE_ANGLE**<br>观察偏角<br>J03隔离Routine执行参数；不改变Main旧Jaguar。 | 0.45 → 0.45 | J03_ISOLATED_REAL_TERRAIN_NOT_MAIN=0.45; MAIN_COMPOSED_J01_J07_REAL_TERRAIN_KEYBOARD_NO_HARDWARE=0.45 | rad<br>N/A…N/A | ↑时长增加停留；速度/加速度/转速增加对应变化率；减速距离增大则提前减速；摆头周期增大则变慢；种子无单调效果<br>↓与增加效果相反，仍受执行端floor/clamp与扫掠碰撞约束 | PROPOSED / VERIFIED |
| <a id="par-territory-jaguar_routine-glance_interval"></a>**PAR-TERRITORY-JAGUAR_ROUTINE-GLANCE_INTERVAL**<br>观察摆头节拍<br>J03隔离Routine执行参数；不改变Main旧Jaguar。 | 2.0 → 2.0 | J03_ISOLATED_REAL_TERRAIN_NOT_MAIN=2.0; MAIN_COMPOSED_J01_J07_REAL_TERRAIN_KEYBOARD_NO_HARDWARE=2.0 | s<br>N/A…N/A | ↑时长增加停留；速度/加速度/转速增加对应变化率；减速距离增大则提前减速；摆头周期增大则变慢；种子无单调效果<br>↓与增加效果相反，仍受执行端floor/clamp与扫掠碰撞约束 | PROPOSED / VERIFIED |
| <a id="par-territory-jaguar_routine-minimum_speed_ratio"></a>**PAR-TERRITORY-JAGUAR_ROUTINE-MINIMUM_SPEED_RATIO**<br>最低目标速度比例<br>J03隔离Routine执行参数；不改变Main旧Jaguar。 | 0.25 → 0.25 | J03_ISOLATED_REAL_TERRAIN_NOT_MAIN=0.25; MAIN_COMPOSED_J01_J07_REAL_TERRAIN_KEYBOARD_NO_HARDWARE=0.25 | N/A<br>N/A…N/A | ↑时长增加停留；速度/加速度/转速增加对应变化率；减速距离增大则提前减速；摆头周期增大则变慢；种子无单调效果<br>↓与增加效果相反，仍受执行端floor/clamp与扫掠碰撞约束 | PROPOSED / VERIFIED |
| <a id="par-territory-jaguar_routine-observe_seconds"></a>**PAR-TERRITORY-JAGUAR_ROUTINE-OBSERVE_SECONDS**<br>观察时长区间<br>J03隔离Routine执行参数；不改变Main旧Jaguar。 | [3.0,6.0] → [3.0,6.0] | J03_ISOLATED_REAL_TERRAIN_NOT_MAIN=3.0 6.0; MAIN_COMPOSED_J01_J07_REAL_TERRAIN_KEYBOARD_NO_HARDWARE=(3.0, 6.0); O07_REFUGE_WAIT=3.0 s（使用原区间下限） | s<br>N/A…N/A | ↑时长增加停留；速度/加速度/转速增加对应变化率；减速距离增大则提前减速；摆头周期增大则变慢；种子无单调效果<br>↓与增加效果相反，仍受执行端floor/clamp与扫掠碰撞约束 | PROPOSED / VERIFIED |
| <a id="par-territory-jaguar_routine-random_seed"></a>**PAR-TERRITORY-JAGUAR_ROUTINE-RANDOM_SEED**<br>动作抽样种子<br>J03隔离Routine执行参数；不改变Main旧Jaguar。 | 0 → 0 | J03_ISOLATED_REAL_TERRAIN_NOT_MAIN=0; MAIN_COMPOSED_J01_J07_REAL_TERRAIN_KEYBOARD_NO_HARDWARE=0 | N/A<br>N/A…N/A | ↑时长增加停留；速度/加速度/转速增加对应变化率；减速距离增大则提前减速；摆头周期增大则变慢；种子无单调效果<br>↓与增加效果相反，仍受执行端floor/clamp与扫掠碰撞约束 | PROPOSED / VERIFIED |
| <a id="par-territory-jaguar_routine-rest_seconds"></a>**PAR-TERRITORY-JAGUAR_ROUTINE-REST_SECONDS**<br>休息时长区间<br>J03隔离Routine执行参数；不改变Main旧Jaguar。 | [6.0,12.0] → [6.0,12.0] | J03_ISOLATED_REAL_TERRAIN_NOT_MAIN=6.0 12.0; MAIN_COMPOSED_J01_J07_REAL_TERRAIN_KEYBOARD_NO_HARDWARE=(6.0, 12.0) | s<br>N/A…N/A | ↑时长增加停留；速度/加速度/转速增加对应变化率；减速距离增大则提前减速；摆头周期增大则变慢；种子无单调效果<br>↓与增加效果相反，仍受执行端floor/clamp与扫掠碰撞约束 | PROPOSED / VERIFIED |
| <a id="par-territory-jaguar_routine-scent_seconds"></a>**PAR-TERRITORY-JAGUAR_ROUTINE-SCENT_SECONDS**<br>嗅闻时长区间<br>J03隔离Routine执行参数；不改变Main旧Jaguar。 | [2.0,4.0] → [2.0,4.0] | J03_ISOLATED_REAL_TERRAIN_NOT_MAIN=2.0 4.0; MAIN_COMPOSED_J01_J07_REAL_TERRAIN_KEYBOARD_NO_HARDWARE=(2.0, 4.0) | s<br>N/A…N/A | ↑时长增加停留；速度/加速度/转速增加对应变化率；减速距离增大则提前减速；摆头周期增大则变慢；种子无单调效果<br>↓与增加效果相反，仍受执行端floor/clamp与扫掠碰撞约束 | PROPOSED / VERIFIED |
| <a id="par-territory-jaguar_routine-slowdown_distance"></a>**PAR-TERRITORY-JAGUAR_ROUTINE-SLOWDOWN_DISTANCE**<br>到达减速距离<br>J03隔离Routine执行参数；不改变Main旧Jaguar。 | 2.0 → 2.0 | J03_ISOLATED_REAL_TERRAIN_NOT_MAIN=2.0; MAIN_COMPOSED_J01_J07_REAL_TERRAIN_KEYBOARD_NO_HARDWARE=2.0 | unit<br>N/A…N/A | ↑时长增加停留；速度/加速度/转速增加对应变化率；减速距离增大则提前减速；摆头周期增大则变慢；种子无单调效果<br>↓与增加效果相反，仍受执行端floor/clamp与扫掠碰撞约束 | PROPOSED / VERIFIED |
| <a id="par-territory-jaguar_routine-stalk_speed"></a>**PAR-TERRITORY-JAGUAR_ROUTINE-STALK_SPEED**<br>有线索潜伏速度<br>J03隔离Routine执行参数；不改变Main旧Jaguar。 | 1.2 → 1.2 | J03_ISOLATED_REAL_TERRAIN_NOT_MAIN=1.2; MAIN_COMPOSED_J01_J07_REAL_TERRAIN_KEYBOARD_NO_HARDWARE=1.2 | unit/s<br>N/A…N/A | ↑时长增加停留；速度/加速度/转速增加对应变化率；减速距离增大则提前减速；摆头周期增大则变慢；种子无单调效果<br>↓与增加效果相反，仍受执行端floor/clamp与扫掠碰撞约束 | PROPOSED / VERIFIED |
| <a id="par-territory-jaguar_routine-travel_speed"></a>**PAR-TERRITORY-JAGUAR_ROUTINE-TRAVEL_SPEED**<br>日常移动速度<br>J03隔离Routine执行参数；不改变Main旧Jaguar。 | 3.0 → 3.0 | J03_ISOLATED_REAL_TERRAIN_NOT_MAIN=3.0; MAIN_COMPOSED_J01_J07_REAL_TERRAIN_KEYBOARD_NO_HARDWARE=3.0 | unit/s<br>N/A…N/A | ↑时长增加停留；速度/加速度/转速增加对应变化率；减速距离增大则提前减速；摆头周期增大则变慢；种子无单调效果<br>↓与增加效果相反，仍受执行端floor/clamp与扫掠碰撞约束 | PROPOSED / VERIFIED |
| <a id="par-territory-jaguar_routine-turn_speed"></a>**PAR-TERRITORY-JAGUAR_ROUTINE-TURN_SPEED**<br>朝向转速<br>J03隔离Routine执行参数；不改变Main旧Jaguar。 | 2.0 → 2.0 | J03_ISOLATED_REAL_TERRAIN_NOT_MAIN=2.0; MAIN_COMPOSED_J01_J07_REAL_TERRAIN_KEYBOARD_NO_HARDWARE=2.0 | rad/s<br>N/A…N/A | ↑时长增加停留；速度/加速度/转速增加对应变化率；减速距离增大则提前减速；摆头周期增大则变慢；种子无单调效果<br>↓与增加效果相反，仍受执行端floor/clamp与扫掠碰撞约束 | PROPOSED / VERIFIED |
| <a id="par-territory-jaguar_routine-water_seconds"></a>**PAR-TERRITORY-JAGUAR_ROUTINE-WATER_SECONDS**<br>水面检查时长区间<br>J03隔离Routine执行参数；不改变Main旧Jaguar。 | [4.0,7.0] → [4.0,7.0] | J03_ISOLATED_REAL_TERRAIN_NOT_MAIN=4.0 7.0; MAIN_COMPOSED_J01_J07_REAL_TERRAIN_KEYBOARD_NO_HARDWARE=(4.0, 7.0) | s<br>N/A…N/A | ↑时长增加停留；速度/加速度/转速增加对应变化率；减速距离增大则提前减速；摆头周期增大则变慢；种子无单调效果<br>↓与增加效果相反，仍受执行端floor/clamp与扫掠碰撞约束 | PROPOSED / VERIFIED |
| <a id="par-territory-jaguar_territory_director-habitat_weight"></a>**PAR-TERRITORY-JAGUAR_TERRITORY_DIRECTOR-HABITAT_WEIGHT**<br>适宜度效用权重<br>适宜度效用权重；仅J02专属选择器/记忆，不改变旧Jaguar。 | 0.3 → 0.3 | J02_DECISION_FIXTURE_NOT_MAIN=0.3 | 无量纲<br>0…1 | ↑越大越偏好适宜区域<br>↓在其他输入固定时，反向改变上述倾向；random_seed大小无单调效果。 | PROPOSED / VERIFIED |
| <a id="par-territory-jaguar_territory_director-hysteresis_margin"></a>**PAR-TERRITORY-JAGUAR_TERRITORY_DIRECTOR-HYSTERESIS_MARGIN**<br>更换有效目标所需分差<br>更换有效目标所需分差；仅J02专属选择器/记忆，不改变旧Jaguar。 | 0.08 → 0.08 | J02_DECISION_FIXTURE_NOT_MAIN=0.08 | 效用分<br>0…1 | ↑越大越倾向保持当前有效目标<br>↓在其他输入固定时，反向改变上述倾向；random_seed大小无单调效果。 | PROPOSED / VERIFIED |
| <a id="par-territory-jaguar_territory_director-interest_weight"></a>**PAR-TERRITORY-JAGUAR_TERRITORY_DIRECTOR-INTEREST_WEIGHT**<br>事件兴趣效用权重<br>事件兴趣效用权重；仅J02专属选择器/记忆，不改变旧Jaguar。 | 0.2 → 0.2 | J02_DECISION_FIXTURE_NOT_MAIN=0.2 | 无量纲<br>0…1 | ↑越大越受显式区域兴趣影响<br>↓在其他输入固定时，反向改变上述倾向；random_seed大小无单调效果。 | PROPOSED / VERIFIED |
| <a id="par-territory-jaguar_territory_director-minimum_goal_seconds"></a>**PAR-TERRITORY-JAGUAR_TERRITORY_DIRECTOR-MINIMUM_GOAL_SECONDS**<br>有效目标最短保持时间<br>有效目标最短保持时间；仅J02专属选择器/记忆，不改变旧Jaguar。 | 3 → 3 | J02_DECISION_FIXTURE_NOT_MAIN=3.0 | s<br>0…30 | ↑越大保持有效目标更久；不可达不受保持限制<br>↓在其他输入固定时，反向改变上述倾向；random_seed大小无单调效果。 | PROPOSED / VERIFIED |
| <a id="par-territory-jaguar_territory_director-minimum_score"></a>**PAR-TERRITORY-JAGUAR_TERRITORY_DIRECTOR-MINIMUM_SCORE**<br>合适候选最低分门槛<br>合适候选最低分门槛；仅J02专属选择器/记忆，不改变旧Jaguar。 | 0 → 0 | J02_DECISION_FIXTURE_NOT_MAIN=0.0 | 效用分<br>0…1 | ↑候选分须严格大于门槛；越大候选越少，更可能原地观察<br>↓在其他输入固定时，反向改变上述倾向；random_seed大小无单调效果。 | PROPOSED / VERIFIED |
| <a id="par-territory-jaguar_territory_director-nest_avoidance_weight"></a>**PAR-TERRITORY-JAGUAR_TERRITORY_DIRECTOR-NEST_AVOIDANCE_WEIGHT**<br>巢穴规避扣分权重<br>巢穴规避扣分权重；仅J02专属选择器/记忆，不改变旧Jaguar。 | 1 → 1 | J02_DECISION_FIXTURE_NOT_MAIN=1.0 | 无量纲<br>0…1 | ↑越大越不偏好巢穴规避值高的区域<br>↓在其他输入固定时，反向改变上述倾向；random_seed大小无单调效果。 | PROPOSED / VERIFIED |
| <a id="par-territory-jaguar_territory_director-observation_weight"></a>**PAR-TERRITORY-JAGUAR_TERRITORY_DIRECTOR-OBSERVATION_WEIGHT**<br>观察价值效用权重<br>观察价值效用权重；仅J02专属选择器/记忆，不改变旧Jaguar。 | 0.15 → 0.15 | J02_DECISION_FIXTURE_NOT_MAIN=0.15 | 无量纲<br>0…1 | ↑越大越偏好观察价值高的区域<br>↓在其他输入固定时，反向改变上述倾向；random_seed大小无单调效果。 | PROPOSED / VERIFIED |
| <a id="par-territory-jaguar_territory_director-path_cost_distance"></a>**PAR-TERRITORY-JAGUAR_TERRITORY_DIRECTOR-PATH_COST_DISTANCE**<br>路径成本归一化距离<br>路径成本归一化距离；仅J02专属选择器/记忆，不改变旧Jaguar。 | 100 → 100 | J02_DECISION_FIXTURE_NOT_MAIN=100.0 | Godot世界单位<br>0.001…500 | ↑越大同一路径的归一化成本越小；长度为路径各3D段之和<br>↓在其他输入固定时，反向改变上述倾向；random_seed大小无单调效果。 | PROPOSED / VERIFIED |
| <a id="par-territory-jaguar_territory_director-path_cost_weight"></a>**PAR-TERRITORY-JAGUAR_TERRITORY_DIRECTOR-PATH_COST_WEIGHT**<br>实际路径成本扣分权重<br>实际路径成本扣分权重；仅J02专属选择器/记忆，不改变旧Jaguar。 | 0.1 → 0.1 | J02_DECISION_FIXTURE_NOT_MAIN=0.1 | 无量纲<br>0…1 | ↑越大越不偏好路径长的区域<br>↓在其他输入固定时，反向改变上述倾向；random_seed大小无单调效果。 | PROPOSED / VERIFIED |
| <a id="par-territory-jaguar_territory_director-recent_visit_weight"></a>**PAR-TERRITORY-JAGUAR_TERRITORY_DIRECTOR-RECENT_VISIT_WEIGHT**<br>近期访问扣分权重<br>近期访问扣分权重；仅J02专属选择器/记忆，不改变旧Jaguar。 | 0.25 → 0.25 | J02_DECISION_FIXTURE_NOT_MAIN=0.25 | 无量纲<br>0…1 | ↑越大越降低近期区域优先级<br>↓在其他输入固定时，反向改变上述倾向；random_seed大小无单调效果。 | PROPOSED / VERIFIED |
| <a id="par-territory-jaguar_territory_director-reevaluation_seconds"></a>**PAR-TERRITORY-JAGUAR_TERRITORY_DIRECTOR-REEVALUATION_SECONDS**<br>目标重算周期<br>目标重算周期；仅J02专属选择器/记忆，不改变旧Jaguar。 | 1.5 → 1.5 | J02_DECISION_FIXTURE_NOT_MAIN=1.5 | s<br>1…2 | ↑越大重算越少；完成行为可立即重算<br>↓在其他输入固定时，反向改变上述倾向；random_seed大小无单调效果。 | PROPOSED / VERIFIED |
| <a id="par-territory-jaguar_territory_director-staleness_weight"></a>**PAR-TERRITORY-JAGUAR_TERRITORY_DIRECTOR-STALENESS_WEIGHT**<br>陈旧度效用权重<br>陈旧度效用权重；仅J02专属选择器/记忆，不改变旧Jaguar。 | 0.25 → 0.25 | J02_DECISION_FIXTURE_NOT_MAIN=0.25 | 无量纲<br>0…1 | ↑越大越偏好久未访问区域<br>↓在其他输入固定时，反向改变上述倾向；random_seed大小无单调效果。 | PROPOSED / VERIFIED |
| <a id="par-territory-jaguar_territory_director-top_candidate_count"></a>**PAR-TERRITORY-JAGUAR_TERRITORY_DIRECTOR-TOP_CANDIDATE_COUNT**<br>加权抽选的高分候选数量<br>加权抽选的高分候选数量；仅J02专属选择器/记忆，不改变旧Jaguar。 | 3 → 3 | J02_DECISION_FIXTURE_NOT_MAIN=3 | 个<br>2…3 | ↑从2增至3增加第三名候选机会，不是全区域随机<br>↓在其他输入固定时，反向改变上述倾向；random_seed大小无单调效果。 | PROPOSED / VERIFIED |
| <a id="par-territory-jaguar_territory_map-connector_half_width"></a>**PAR-TERRITORY-JAGUAR_TERRITORY_MAP-CONNECTOR_HALF_WIDTH**<br>未标宽连接走廊半宽<br>配置未标宽连接走廊半宽；适用对象与分支见来源、使用条件和关联公式。 | 1.0 → 1.0 | J01:JaguarTerritory=1.0 | UNKNOWN<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-territory-jaguar_territory_map-nest_exclusion_radius"></a>**PAR-TERRITORY-JAGUAR_TERRITORY_MAP-NEST_EXCLUSION_RADIUS**<br>禁入幼体区半径<br>配置禁入幼体区半径；适用对象与分支见来源、使用条件和关联公式。 | 18.0 → 18.0 | J01:JaguarTerritory=18.0 | m（按当前世界坐标约定）<br>UNKNOWN | ↑扩大对应查询/到达/影响范围；不同用途对难度可能相反，按公式判断。<br>↓缩小对应范围；可能改变识别、退出证明或可达性。 | UNKNOWN / VERIFIED |
| <a id="par-territory-jaguar_territory_memory-interest_decay_seconds"></a>**PAR-TERRITORY-JAGUAR_TERRITORY_MEMORY-INTEREST_DECAY_SECONDS**<br>兴趣从1线性衰减到0的时间<br>兴趣从1线性衰减到0的时间；仅J02专属选择器/记忆，不改变旧Jaguar。 | 12 → 12 | J02_DECISION_FIXTURE_NOT_MAIN=12.0 | s<br>0.001…120 | ↑时长越大，线索兴趣衰减越慢<br>↓在其他输入固定时，反向改变上述倾向；random_seed大小无单调效果。 | PROPOSED / VERIFIED |
| <a id="par-territory-jaguar_territory_memory-recent_visit_seconds"></a>**PAR-TERRITORY-JAGUAR_TERRITORY_MEMORY-RECENT_VISIT_SECONDS**<br>近期访问惩罚消退时间<br>近期访问惩罚消退时间；仅J02专属选择器/记忆，不改变旧Jaguar。 | 20 → 20 | J02_DECISION_FIXTURE_NOT_MAIN=20.0 | s<br>0.001…120 | ↑时长越大，近期访问惩罚保留越久<br>↓在其他输入固定时，反向改变上述倾向；random_seed大小无单调效果。 | PROPOSED / VERIFIED |
| <a id="par-territory-jaguar_territory_memory-staleness_seconds"></a>**PAR-TERRITORY-JAGUAR_TERRITORY_MEMORY-STALENESS_SECONDS**<br>访问陈旧度达到1的时间<br>访问陈旧度达到1的时间；仅J02专属选择器/记忆，不改变旧Jaguar。 | 60 → 60 | J02_DECISION_FIXTURE_NOT_MAIN=60.0 | s<br>0.001…300 | ↑时长越大，陈旧度增长越慢<br>↓在其他输入固定时，反向改变上述倾向；random_seed大小无单调效果。 | PROPOSED / VERIFIED |
| <a id="par-territory-jaguar_territory_zone-habitat_suitability"></a>**PAR-TERRITORY-JAGUAR_TERRITORY_ZONE-HABITAT_SUITABILITY**<br>领地适宜度数据权重<br>配置领地适宜度数据权重；适用对象与分支见来源、使用条件和关联公式。 | 0.5 → 0.5 | J01:JaguarTerritory/@zones/0=0.0; J01:JaguarTerritory/@zones/1=0.25; J01:JaguarTerritory/@zones/2=0.7; J01:JaguarTerritory/@zones/3=0.65; J01:JaguarTerritory/@zones/4=0.8; J01:JaguarTerritory/@zones/5=1.0; J01:JaguarTerritory/@zones/6=0.05 | 无量纲（含比例/权重/门槛，非全部0–1）<br>0.0…1.0 | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / PARTIAL |
| <a id="par-territory-jaguar_territory_zone-has_travel_anchor"></a>**PAR-TERRITORY-JAGUAR_TERRITORY_ZONE-HAS_TRAVEL_ANCHOR**<br>是否配置日常旅行锚点<br>配置是否配置日常旅行锚点；适用对象与分支见来源、使用条件和关联公式。 | true → true | J01:JaguarTerritory/@zones/0=False; J01:JaguarTerritory/@zones/1=True; J01:JaguarTerritory/@zones/2=True; J01:JaguarTerritory/@zones/3=True; J01:JaguarTerritory/@zones/4=True; J01:JaguarTerritory/@zones/5=True; J01:JaguarTerritory/@zones/6=True | N/A（开关）<br>N/A…N/A | ↑true启用该分支；是否有生产调用见条件。<br>↓false关闭该分支，不等同删除实现。 | UNKNOWN / OVERRIDDEN |
| <a id="par-territory-jaguar_territory_zone-nest_avoidance"></a>**PAR-TERRITORY-JAGUAR_TERRITORY_ZONE-NEST_AVOIDANCE**<br>领地巢穴规避数据权重<br>配置领地巢穴规避数据权重；适用对象与分支见来源、使用条件和关联公式。 | 0.0 → 0.0 | J01:JaguarTerritory/@zones/0=1.0; J01:JaguarTerritory/@zones/1=0.0; J01:JaguarTerritory/@zones/2=0.0; J01:JaguarTerritory/@zones/3=0.0; J01:JaguarTerritory/@zones/4=0.0; J01:JaguarTerritory/@zones/5=0.0; J01:JaguarTerritory/@zones/6=0.9 | 无量纲（含比例/权重/门槛，非全部0–1）<br>0.0…1.0 | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / PARTIAL |
| <a id="par-territory-jaguar_territory_zone-observation_value"></a>**PAR-TERRITORY-JAGUAR_TERRITORY_ZONE-OBSERVATION_VALUE**<br>领地观察价值数据权重<br>配置领地观察价值数据权重；适用对象与分支见来源、使用条件和关联公式。 | 0.5 → 0.5 | J01:JaguarTerritory/@zones/0=0.0; J01:JaguarTerritory/@zones/1=0.25; J01:JaguarTerritory/@zones/2=0.9; J01:JaguarTerritory/@zones/3=0.85; J01:JaguarTerritory/@zones/4=0.6; J01:JaguarTerritory/@zones/5=0.95; J01:JaguarTerritory/@zones/6=0.2 | 无量纲（含比例/权重/门槛，非全部0–1）<br>0.0…1.0 | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / PARTIAL |
| <a id="par-territory-jaguar_territory_zone-travel_anchor"></a>**PAR-TERRITORY-JAGUAR_TERRITORY_ZONE-TRAVEL_ANCHOR**<br>日常旅行锚点局部坐标<br>配置日常旅行锚点局部坐标；适用对象与分支见来源、使用条件和关联公式。 | Vector3.ZERO → Vector3.ZERO | J01:JaguarTerritory/@zones/0=Vector3(0, 0, 0); J01:JaguarTerritory/@zones/1=Vector3(-25.075, 0, -17); J01:JaguarTerritory/@zones/2=Vector3(24, 0, -26); J01:JaguarTerritory/@zones/3=Vector3(-2, 0, -32); J01:JaguarTerritory/@zones/4=Vector3(-10, 0, -47); J01:JaguarTerritory/@zones/5=Vector3(28, 0, -48); J01:JaguarTerritory/@zones/6=Vector3(-27, 0, 0) | 混合/世界坐标；分量见源属性语义<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / OVERRIDDEN |
| <a id="par-territory-jaguar_territory-habitat_suitability-216e380867"></a>**PAR-TERRITORY-JAGUAR_TERRITORY-HABITAT_SUITABILITY-216E380867**<br>领地适宜度数据权重<br>配置领地适宜度数据权重；适用对象与分支见来源、使用条件和关联公式。 | 0.5 → 0.65 | UNVERIFIED | 无量纲（含比例/权重/门槛，非全部0–1）<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / OVERRIDDEN |
| <a id="par-territory-jaguar_territory-habitat_suitability-792cdff916"></a>**PAR-TERRITORY-JAGUAR_TERRITORY-HABITAT_SUITABILITY-792CDFF916**<br>领地适宜度数据权重<br>配置领地适宜度数据权重；适用对象与分支见来源、使用条件和关联公式。 | 0.5 → 1.0 | UNVERIFIED | 无量纲（含比例/权重/门槛，非全部0–1）<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / OVERRIDDEN |
| <a id="par-territory-jaguar_territory-habitat_suitability-ae19827fef"></a>**PAR-TERRITORY-JAGUAR_TERRITORY-HABITAT_SUITABILITY-AE19827FEF**<br>领地适宜度数据权重<br>配置领地适宜度数据权重；适用对象与分支见来源、使用条件和关联公式。 | 0.5 → 0.7 | UNVERIFIED | 无量纲（含比例/权重/门槛，非全部0–1）<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / OVERRIDDEN |
| <a id="par-territory-jaguar_territory-habitat_suitability-b05442836f"></a>**PAR-TERRITORY-JAGUAR_TERRITORY-HABITAT_SUITABILITY-B05442836F**<br>领地适宜度数据权重<br>配置领地适宜度数据权重；适用对象与分支见来源、使用条件和关联公式。 | 0.5 → 0.25 | UNVERIFIED | 无量纲（含比例/权重/门槛，非全部0–1）<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / OVERRIDDEN |
| <a id="par-territory-jaguar_territory-habitat_suitability-bf0714b1eb"></a>**PAR-TERRITORY-JAGUAR_TERRITORY-HABITAT_SUITABILITY-BF0714B1EB**<br>领地适宜度数据权重<br>配置领地适宜度数据权重；适用对象与分支见来源、使用条件和关联公式。 | 0.5 → 0.8 | UNVERIFIED | 无量纲（含比例/权重/门槛，非全部0–1）<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / OVERRIDDEN |
| <a id="par-territory-jaguar_territory-habitat_suitability-d79e59b5c2"></a>**PAR-TERRITORY-JAGUAR_TERRITORY-HABITAT_SUITABILITY-D79E59B5C2**<br>领地适宜度数据权重<br>配置领地适宜度数据权重；适用对象与分支见来源、使用条件和关联公式。 | 0.5 → 0.0 | UNVERIFIED | 无量纲（含比例/权重/门槛，非全部0–1）<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / OVERRIDDEN |
| <a id="par-territory-jaguar_territory-habitat_suitability-f331a5d109"></a>**PAR-TERRITORY-JAGUAR_TERRITORY-HABITAT_SUITABILITY-F331A5D109**<br>领地适宜度数据权重<br>配置领地适宜度数据权重；适用对象与分支见来源、使用条件和关联公式。 | 0.5 → 0.05 | UNVERIFIED | 无量纲（含比例/权重/门槛，非全部0–1）<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / OVERRIDDEN |
| <a id="par-territory-jaguar_territory-has_travel_anchor-fd41bcb3dc"></a>**PAR-TERRITORY-JAGUAR_TERRITORY-HAS_TRAVEL_ANCHOR-FD41BCB3DC**<br>是否配置日常旅行锚点<br>配置是否配置日常旅行锚点；适用对象与分支见来源、使用条件和关联公式。 | true → false | UNVERIFIED | N/A（开关）<br>N/A…N/A | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / OVERRIDDEN |
| <a id="par-territory-jaguar_territory-nest_avoidance-2d7c162296"></a>**PAR-TERRITORY-JAGUAR_TERRITORY-NEST_AVOIDANCE-2D7C162296**<br>领地巢穴规避数据权重<br>配置领地巢穴规避数据权重；适用对象与分支见来源、使用条件和关联公式。 | 0.0 → 0.9 | UNVERIFIED | 无量纲（含比例/权重/门槛，非全部0–1）<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / OVERRIDDEN |
| <a id="par-territory-jaguar_territory-nest_avoidance-3ae02d3b8c"></a>**PAR-TERRITORY-JAGUAR_TERRITORY-NEST_AVOIDANCE-3AE02D3B8C**<br>领地巢穴规避数据权重<br>配置领地巢穴规避数据权重；适用对象与分支见来源、使用条件和关联公式。 | 0.0 → 1.0 | UNVERIFIED | 无量纲（含比例/权重/门槛，非全部0–1）<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / OVERRIDDEN |
| <a id="par-territory-jaguar_territory-observation_anchors-85eb4710fc"></a>**PAR-TERRITORY-JAGUAR_TERRITORY-OBSERVATION_ANCHORS-85EB4710FC**<br>场景属性：observation_anchors<br>配置SubResource/Zone_D的observation_anchors；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → PackedVector3Array(-2, 0, -32) | UNVERIFIED | 混合/世界坐标；分量见源属性语义<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-territory-jaguar_territory-observation_anchors-869a0b7be0"></a>**PAR-TERRITORY-JAGUAR_TERRITORY-OBSERVATION_ANCHORS-869A0B7BE0**<br>场景属性：observation_anchors<br>配置SubResource/Zone_C的observation_anchors；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → PackedVector3Array(24, 0, -26) | UNVERIFIED | 混合/世界坐标；分量见源属性语义<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-territory-jaguar_territory-observation_anchors-e7bf1ec9b0"></a>**PAR-TERRITORY-JAGUAR_TERRITORY-OBSERVATION_ANCHORS-E7BF1EC9B0**<br>场景属性：observation_anchors<br>配置SubResource/Zone_F的observation_anchors；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → PackedVector3Array(27, 0, -44) | Main P09 uses the first F observation anchor for the native body's opening X/Z; real terrain determines Y. | 混合/世界坐标；分量见源属性语义<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-territory-jaguar_territory-observation_value-1ce9250123"></a>**PAR-TERRITORY-JAGUAR_TERRITORY-OBSERVATION_VALUE-1CE9250123**<br>领地观察价值数据权重<br>配置领地观察价值数据权重；适用对象与分支见来源、使用条件和关联公式。 | 0.5 → 0.6 | UNVERIFIED | 无量纲（含比例/权重/门槛，非全部0–1）<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / OVERRIDDEN |
| <a id="par-territory-jaguar_territory-observation_value-4c47e533d8"></a>**PAR-TERRITORY-JAGUAR_TERRITORY-OBSERVATION_VALUE-4C47E533D8**<br>领地观察价值数据权重<br>配置领地观察价值数据权重；适用对象与分支见来源、使用条件和关联公式。 | 0.5 → 0.2 | UNVERIFIED | 无量纲（含比例/权重/门槛，非全部0–1）<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / OVERRIDDEN |
| <a id="par-territory-jaguar_territory-observation_value-61fc162166"></a>**PAR-TERRITORY-JAGUAR_TERRITORY-OBSERVATION_VALUE-61FC162166**<br>领地观察价值数据权重<br>配置领地观察价值数据权重；适用对象与分支见来源、使用条件和关联公式。 | 0.5 → 0.0 | UNVERIFIED | 无量纲（含比例/权重/门槛，非全部0–1）<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / OVERRIDDEN |
| <a id="par-territory-jaguar_territory-observation_value-69b4092303"></a>**PAR-TERRITORY-JAGUAR_TERRITORY-OBSERVATION_VALUE-69B4092303**<br>领地观察价值数据权重<br>配置领地观察价值数据权重；适用对象与分支见来源、使用条件和关联公式。 | 0.5 → 0.25 | UNVERIFIED | 无量纲（含比例/权重/门槛，非全部0–1）<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / OVERRIDDEN |
| <a id="par-territory-jaguar_territory-observation_value-802e963bfb"></a>**PAR-TERRITORY-JAGUAR_TERRITORY-OBSERVATION_VALUE-802E963BFB**<br>领地观察价值数据权重<br>配置领地观察价值数据权重；适用对象与分支见来源、使用条件和关联公式。 | 0.5 → 0.9 | UNVERIFIED | 无量纲（含比例/权重/门槛，非全部0–1）<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / OVERRIDDEN |
| <a id="par-territory-jaguar_territory-observation_value-89e42ddf80"></a>**PAR-TERRITORY-JAGUAR_TERRITORY-OBSERVATION_VALUE-89E42DDF80**<br>领地观察价值数据权重<br>配置领地观察价值数据权重；适用对象与分支见来源、使用条件和关联公式。 | 0.5 → 0.85 | UNVERIFIED | 无量纲（含比例/权重/门槛，非全部0–1）<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / OVERRIDDEN |
| <a id="par-territory-jaguar_territory-observation_value-d3cd07b94f"></a>**PAR-TERRITORY-JAGUAR_TERRITORY-OBSERVATION_VALUE-D3CD07B94F**<br>领地观察价值数据权重<br>配置领地观察价值数据权重；适用对象与分支见来源、使用条件和关联公式。 | 0.5 → 0.95 | UNVERIFIED | 无量纲（含比例/权重/门槛，非全部0–1）<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / OVERRIDDEN |
| <a id="par-territory-jaguar_territory-rest_anchors-1e4559a694"></a>**PAR-TERRITORY-JAGUAR_TERRITORY-REST_ANCHORS-1E4559A694**<br>场景属性：rest_anchors<br>配置SubResource/Zone_F的rest_anchors；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → PackedVector3Array(28, 0, -48) | UNVERIFIED | 混合/世界坐标；分量见源属性语义<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-territory-jaguar_territory-scent_anchors-afbf4835af"></a>**PAR-TERRITORY-JAGUAR_TERRITORY-SCENT_ANCHORS-AFBF4835AF**<br>场景属性：scent_anchors<br>配置SubResource/Zone_E的scent_anchors；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → PackedVector3Array(-10, 0, -47) | UNVERIFIED | 混合/世界坐标；分量见源属性语义<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-territory-jaguar_territory-scent_anchors-d95c605a5d"></a>**PAR-TERRITORY-JAGUAR_TERRITORY-SCENT_ANCHORS-D95C605A5D**<br>场景属性：scent_anchors<br>配置SubResource/Zone_F的scent_anchors；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → PackedVector3Array(27, 0, -45) | Main P09 reaches the first F scent anchor via Territory before resuming autonomous patrol. | 混合/世界坐标；分量见源属性语义<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-territory-jaguar_territory-search_anchors-4a712c53b7"></a>**PAR-TERRITORY-JAGUAR_TERRITORY-SEARCH_ANCHORS-4A712C53B7**<br>场景属性：search_anchors<br>配置SubResource/Zone_B的search_anchors；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → PackedVector3Array(-25.075, 0, -17) | UNVERIFIED | 混合/世界坐标；分量见源属性语义<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-territory-jaguar_territory-search_anchors-8deddc02bb"></a>**PAR-TERRITORY-JAGUAR_TERRITORY-SEARCH_ANCHORS-8DEDDC02BB**<br>场景属性：search_anchors<br>配置SubResource/Zone_F的search_anchors；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → PackedVector3Array(24, 0, -44) | UNVERIFIED | 混合/世界坐标；分量见源属性语义<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-territory-jaguar_territory-search_anchors-f5f0a42f30"></a>**PAR-TERRITORY-JAGUAR_TERRITORY-SEARCH_ANCHORS-F5F0A42F30**<br>场景属性：search_anchors<br>配置SubResource/Zone_D的search_anchors；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → PackedVector3Array(1, 0, -32) | UNVERIFIED | 混合/世界坐标；分量见源属性语义<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-territory-jaguar_territory-travel_anchor-1f6b8721ba"></a>**PAR-TERRITORY-JAGUAR_TERRITORY-TRAVEL_ANCHOR-1F6B8721BA**<br>日常旅行锚点局部坐标<br>配置日常旅行锚点局部坐标；适用对象与分支见来源、使用条件和关联公式。 | Vector3.ZERO → Vector3(24, 0, -26) | UNVERIFIED | 混合/世界坐标；分量见源属性语义<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / OVERRIDDEN |
| <a id="par-territory-jaguar_territory-travel_anchor-353968dc5f"></a>**PAR-TERRITORY-JAGUAR_TERRITORY-TRAVEL_ANCHOR-353968DC5F**<br>日常旅行锚点局部坐标<br>配置日常旅行锚点局部坐标；适用对象与分支见来源、使用条件和关联公式。 | Vector3.ZERO → Vector3(-2, 0, -32) | UNVERIFIED | 混合/世界坐标；分量见源属性语义<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / OVERRIDDEN |
| <a id="par-territory-jaguar_territory-travel_anchor-464de7261a"></a>**PAR-TERRITORY-JAGUAR_TERRITORY-TRAVEL_ANCHOR-464DE7261A**<br>日常旅行锚点局部坐标<br>配置日常旅行锚点局部坐标；适用对象与分支见来源、使用条件和关联公式。 | Vector3.ZERO → Vector3(28, 0, -48) | UNVERIFIED | 混合/世界坐标；分量见源属性语义<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / OVERRIDDEN |
| <a id="par-territory-jaguar_territory-travel_anchor-569f446240"></a>**PAR-TERRITORY-JAGUAR_TERRITORY-TRAVEL_ANCHOR-569F446240**<br>日常旅行锚点局部坐标<br>配置日常旅行锚点局部坐标；适用对象与分支见来源、使用条件和关联公式。 | Vector3.ZERO → Vector3(-10, 0, -47) | UNVERIFIED | 混合/世界坐标；分量见源属性语义<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / OVERRIDDEN |
| <a id="par-territory-jaguar_territory-travel_anchor-aa5ee9754a"></a>**PAR-TERRITORY-JAGUAR_TERRITORY-TRAVEL_ANCHOR-AA5EE9754A**<br>日常旅行锚点局部坐标<br>配置日常旅行锚点局部坐标；适用对象与分支见来源、使用条件和关联公式。 | Vector3.ZERO → Vector3(-27, 0, 0) | UNVERIFIED | 混合/世界坐标；分量见源属性语义<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / OVERRIDDEN |
| <a id="par-territory-jaguar_territory-travel_anchor-de7294360e"></a>**PAR-TERRITORY-JAGUAR_TERRITORY-TRAVEL_ANCHOR-DE7294360E**<br>日常旅行锚点局部坐标<br>配置日常旅行锚点局部坐标；适用对象与分支见来源、使用条件和关联公式。 | Vector3.ZERO → Vector3(-25.075, 0, -17) | UNVERIFIED | 混合/世界坐标；分量见源属性语义<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / OVERRIDDEN |
| <a id="par-territory-jaguar_territory-water_check_anchors-b2a1662a58"></a>**PAR-TERRITORY-JAGUAR_TERRITORY-WATER_CHECK_ANCHORS-B2A1662A58**<br>场景属性：water_check_anchors<br>配置SubResource/Zone_C的water_check_anchors；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → PackedVector3Array(25, 0, -21) | UNVERIFIED | 混合/世界坐标；分量见源属性语义<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-territory-jaguar_territory-water_check_anchors-cfcd034e0b"></a>**PAR-TERRITORY-JAGUAR_TERRITORY-WATER_CHECK_ANCHORS-CFCD034E0B**<br>场景属性：water_check_anchors<br>配置SubResource/Zone_F的water_check_anchors；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → PackedVector3Array(26, 0, -44) | UNVERIFIED | 混合/世界坐标；分量见源属性语义<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |

### 类别 H

| ID／名称／用途 | 默认 → 当前实现 | 运行时有效值 | 单位／范围 | 增大／减小 | 设计／实现状态 |
|---|---|---|---|---|---|
| <a id="par-territory-jaguar_territory_map-land_surface_height"></a>**PAR-TERRITORY-JAGUAR_TERRITORY_MAP-LAND_SURFACE_HEIGHT**<br>陆地许可判定表面高度门槛<br>配置陆地许可判定表面高度门槛；适用对象与分支见来源、使用条件和关联公式。 | 0.05 → 0.05 | J01:JaguarTerritory=0.05 | m<br>UNKNOWN | ↑N/A（编码/选择值，不能按大或小调平衡）<br>↓N/A（编码/选择值，不能按大或小调平衡） | UNKNOWN / VERIFIED |
| <a id="par-territory-jaguar_territory_test-size-a3a09953da"></a>**PAR-TERRITORY-JAGUAR_TERRITORY_TEST-SIZE-A3A09953DA**<br>场景属性：size<br>配置Overview的size；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → 108.0 | UNVERIFIED | m（当前世界坐标约定）<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |

### 类别 J

| ID／名称／用途 | 默认 → 当前实现 | 运行时有效值 | 单位／范围 | 增大／减小 | 设计／实现状态 |
|---|---|---|---|---|---|
| <a id="par-territory-jaguar_territory_map-land"></a>**PAR-TERRITORY-JAGUAR_TERRITORY_MAP-LAND**<br>技术常量：LAND<br>源码中固定的技术/复合常量；完整表达式和实际使用位置保留，未推断负责人意图。 | 1 → 1 | J01:JaguarTerritory=1 | bitmask（位标）<br>N/A…N/A | ↑N/A（编码/选择值，不能按大或小调平衡）<br>↓N/A（编码/选择值，不能按大或小调平衡） | UNKNOWN / VERIFIED |
| <a id="par-territory-jaguar_territory_map-shallow_water"></a>**PAR-TERRITORY-JAGUAR_TERRITORY_MAP-SHALLOW_WATER**<br>技术常量：SHALLOW_WATER<br>源码中固定的技术/复合常量；完整表达式和实际使用位置保留，未推断负责人意图。 | 2 → 2 | J01:JaguarTerritory=2 | bitmask（位标）<br>N/A…N/A | ↑N/A（编码/选择值，不能按大或小调平衡）<br>↓N/A（编码/选择值，不能按大或小调平衡） | UNKNOWN / VERIFIED |
| <a id="par-territory-jaguar_territory_map-swim"></a>**PAR-TERRITORY-JAGUAR_TERRITORY_MAP-SWIM**<br>技术常量：SWIM<br>源码中固定的技术/复合常量；完整表达式和实际使用位置保留，未推断负责人意图。 | 4 → 4 | J01:JaguarTerritory=4 | bitmask（位标）<br>N/A…N/A | ↑N/A（编码/选择值，不能按大或小调平衡）<br>↓N/A（编码/选择值，不能按大或小调平衡） | UNKNOWN / VERIFIED |
| <a id="par-territory-jaguar_territory_zone-allowed_movement_modes"></a>**PAR-TERRITORY-JAGUAR_TERRITORY_ZONE-ALLOWED_MOVEMENT_MODES**<br>区域通行许可位标<br>配置区域通行许可位标；适用对象与分支见来源、使用条件和关联公式。 | 7 → 7 | J01:JaguarTerritory/@zones/0=2; J01:JaguarTerritory/@zones/1=7; J01:JaguarTerritory/@zones/2=4; J01:JaguarTerritory/@zones/3=7; J01:JaguarTerritory/@zones/4=7; J01:JaguarTerritory/@zones/5=7; J01:JaguarTerritory/@zones/6=2 | bitmask（位标）<br>N/A…N/A | ↑N/A（编码/选择值，不能按大或小调平衡）<br>↓N/A（编码/选择值，不能按大或小调平衡） | UNKNOWN / OVERRIDDEN |
| <a id="par-territory-jaguar_territory-allowed_movement_modes-24490842c8"></a>**PAR-TERRITORY-JAGUAR_TERRITORY-ALLOWED_MOVEMENT_MODES-24490842C8**<br>区域通行许可位标<br>配置区域通行许可位标；适用对象与分支见来源、使用条件和关联公式。 | 7 → 4 | UNVERIFIED | bitmask（位标）<br>N/A…N/A | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / OVERRIDDEN |
| <a id="par-territory-jaguar_territory-allowed_movement_modes-b0685cfdc7"></a>**PAR-TERRITORY-JAGUAR_TERRITORY-ALLOWED_MOVEMENT_MODES-B0685CFDC7**<br>区域通行许可位标<br>配置区域通行许可位标；适用对象与分支见来源、使用条件和关联公式。 | 7 → 2 | UNVERIFIED | bitmask（位标）<br>N/A…N/A | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / OVERRIDDEN |
| <a id="par-territory-jaguar_territory-allowed_movement_modes-dda56be2ac"></a>**PAR-TERRITORY-JAGUAR_TERRITORY-ALLOWED_MOVEMENT_MODES-DDA56BE2AC**<br>区域通行许可位标<br>配置区域通行许可位标；适用对象与分支见来源、使用条件和关联公式。 | 7 → 2 | UNVERIFIED | bitmask（位标）<br>N/A…N/A | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / OVERRIDDEN |

### 类别 K

| ID／名称／用途 | 默认 → 当前实现 | 运行时有效值 | 单位／范围 | 增大／减小 | 设计／实现状态 |
|---|---|---|---|---|---|
| <a id="par-territory-jaguar_territory_debug-debug_visible"></a>**PAR-TERRITORY-JAGUAR_TERRITORY_DEBUG-DEBUG_VISIBLE**<br>调试可视化开关<br>配置调试可视化开关；适用对象与分支见来源、使用条件和关联公式。 | true → true | J01:JaguarTerritory/TerritoryDebug=True | N/A（开关）<br>N/A…N/A | ↑true启用该分支；是否有生产调用见条件。<br>↓false关闭该分支，不等同删除实现。 | UNKNOWN / VERIFIED |
| <a id="par-territory-jaguar_territory_debug-label_height"></a>**PAR-TERRITORY-JAGUAR_TERRITORY_DEBUG-LABEL_HEIGHT**<br>领地调试文字高度<br>配置领地调试文字高度；适用对象与分支见来源、使用条件和关联公式。 | 3.0 → 3.0 | J01:JaguarTerritory/TerritoryDebug=3.0 | m（按当前世界坐标约定）<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-territory-jaguar_territory_director-random_seed"></a>**PAR-TERRITORY-JAGUAR_TERRITORY_DIRECTOR-RANDOM_SEED**<br>选择器随机种子<br>选择器随机种子；仅J02专属选择器/记忆，不改变旧Jaguar。 | 0 → 0 | J02_DECISION_FIXTURE_NOT_MAIN=0 | N/A<br>UNKNOWN | ↑0为每次setup随机化，非0可复现实验；大小不代表难度<br>↓在其他输入固定时，反向改变上述倾向；random_seed大小无单调效果。 | PROPOSED / VERIFIED |
| <a id="par-territory-jaguar_territory_test-current-7217def707"></a>**PAR-TERRITORY-JAGUAR_TERRITORY_TEST-CURRENT-7217DEF707**<br>场景属性：current<br>配置Overview的current；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → true | UNVERIFIED | N/A（开关）<br>N/A…N/A | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-territory-jaguar_territory_test-offset_left-dac344fbad"></a>**PAR-TERRITORY-JAGUAR_TERRITORY_TEST-OFFSET_LEFT-DAC344FBAD**<br>场景属性：offset_left<br>配置UI/Status的offset_left；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → 16.0 | UNVERIFIED | UNKNOWN<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-territory-jaguar_territory_test-offset_top-5405e2e53d"></a>**PAR-TERRITORY-JAGUAR_TERRITORY_TEST-OFFSET_TOP-5405E2E53D**<br>场景属性：offset_top<br>配置UI/Status的offset_top；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → 16.0 | UNVERIFIED | UNKNOWN<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-territory-jaguar_territory_test-position-04631adcf3"></a>**PAR-TERRITORY-JAGUAR_TERRITORY_TEST-POSITION-04631ADCF3**<br>场景属性：position<br>配置Overview的position；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → Vector3(0, 85, -22) | UNVERIFIED | 混合/世界坐标；分量见源属性语义<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-territory-jaguar_territory_test-probe_speed"></a>**PAR-TERRITORY-JAGUAR_TERRITORY_TEST-PROBE_SPEED**<br>领地测试球速度<br>配置领地测试球速度；适用对象与分支见来源、使用条件和关联公式。 | 3.0 → 3.0 | UNVERIFIED | m/s<br>UNKNOWN | ↑相应速度/变化率/幅度更高；须区分控制输入、角色速度和反馈幅度。<br>↓相应变化更慢/更弱；实际结果还受限幅、状态、碰撞约束。 | UNKNOWN / IMPLEMENTED |
| <a id="par-territory-jaguar_territory_test-projection-cde68a6f03"></a>**PAR-TERRITORY-JAGUAR_TERRITORY_TEST-PROJECTION-CDE68A6F03**<br>场景属性：projection<br>配置Overview的projection；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → 1 | UNVERIFIED | UNKNOWN<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-territory-jaguar_territory_test-rotation_degrees-1e3df4d989"></a>**PAR-TERRITORY-JAGUAR_TERRITORY_TEST-ROTATION_DEGREES-1E3DF4D989**<br>场景属性：rotation_degrees<br>配置Overview的rotation_degrees；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → Vector3(-90, 0, 0) | UNVERIFIED | degree<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-territory-jaguar_territory_test-theme_override_colors_font_shadow_color-fa1c7502b9"></a>**PAR-TERRITORY-JAGUAR_TERRITORY_TEST-THEME_OVERRIDE_COLORS_FONT_SHADOW_COLOR-FA1C7502B9**<br>场景属性：theme_override_colors/font_shadow_color<br>配置UI/Status的theme_override_colors/font_shadow_color；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → Color(0, 0, 0, 1) | UNVERIFIED | RGBA分量<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-territory-jaguar_territory_test-theme_override_constants_shadow_offset_x-3fb4e24a66"></a>**PAR-TERRITORY-JAGUAR_TERRITORY_TEST-THEME_OVERRIDE_CONSTANTS_SHADOW_OFFSET_X-3FB4E24A66**<br>场景属性：theme_override_constants/shadow_offset_x<br>配置UI/Status的theme_override_constants/shadow_offset_x；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → 2 | UNVERIFIED | UNKNOWN<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-territory-jaguar_territory_test-theme_override_constants_shadow_offset_y-2394abd12b"></a>**PAR-TERRITORY-JAGUAR_TERRITORY_TEST-THEME_OVERRIDE_CONSTANTS_SHADOW_OFFSET_Y-2394ABD12B**<br>场景属性：theme_override_constants/shadow_offset_y<br>配置UI/Status的theme_override_constants/shadow_offset_y；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → 2 | UNVERIFIED | UNKNOWN<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-territory-jaguar_territory_test-theme_override_font_sizes_font_size-d6c05f6ba6"></a>**PAR-TERRITORY-JAGUAR_TERRITORY_TEST-THEME_OVERRIDE_FONT_SIZES_FONT_SIZE-D6C05F6BA6**<br>场景属性：theme_override_font_sizes/font_size<br>配置UI/Status的theme_override_font_sizes/font_size；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → 17 | UNVERIFIED | UNKNOWN<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-territory-jaguar_utility_test-utility_panel_left"></a>**PAR-TERRITORY-JAGUAR_UTILITY_TEST-UTILITY_PANEL_LEFT**<br>调试面板左偏移<br>J02隔离调试界面布局；不是AI平衡参数 | UNKNOWN（引擎默认未采样；场景有显式值） → 16 | UNVERIFIED（未采样该布局属性） | px<br>UNKNOWN | ↑改变相应调试界面布局/层序<br>↓反向改变布局/层序，不改变AI | PROPOSED / IMPLEMENTED |
| <a id="par-territory-jaguar_utility_test-utility_panel_top"></a>**PAR-TERRITORY-JAGUAR_UTILITY_TEST-UTILITY_PANEL_TOP**<br>调试面板上偏移<br>J02隔离调试界面布局；不是AI平衡参数 | UNKNOWN（引擎默认未采样；场景有显式值） → 16 | UNVERIFIED（未采样该布局属性） | px<br>UNKNOWN | ↑改变相应调试界面布局/层序<br>↓反向改变布局/层序，不改变AI | PROPOSED / IMPLEMENTED |
| <a id="par-territory-jaguar_utility_test-utility_ui_layer"></a>**PAR-TERRITORY-JAGUAR_UTILITY_TEST-UTILITY_UI_LAYER**<br>绘制层顺序<br>J02隔离调试界面布局；不是AI平衡参数 | UNKNOWN（引擎默认未采样；场景有显式值） → 20 | UNVERIFIED（未采样该布局属性） | 绘制顺序<br>UNKNOWN | ↑改变相应调试界面布局/层序<br>↓反向改变布局/层序，不改变AI | PROPOSED / IMPLEMENTED |

### 本系统公式与计算案例

下列例子是说明运算步骤，不是新批准的设计值。每个公式的参数依赖由FORMULAS.json中的Parameter ID关联；同一参数修改后必须复核所有引用它的公式。

#### F-TERRITORY-PERMIT — 领地通行许可与走廊半径

先排除巢圈，再看区域许可和已配置水道；许可标签不是真实水深。

计算顺序：corridor_radius=max(0,width/2-routes.jaguar_radius); nest_horizontal_distance<nest_exclusion_radius拒绝; LAND if center_y-jaguar_height>land_surface_height; 区域允许位标按OR合并；水道最近距离<=radius

取整：浮点计算；未显式取整。限制：以表达式中的clamp/min/max及使用条件为准。条件：当前源码分支；动态场景结果不据此冒充实测。

例子：若水道宽2m，球半径.4m，中心可偏离中线.6m。1|2|4=7为三种许可，不代表速度7。

输入参数ID：PAR-TERRITORY-JAGUAR_TERRITORY_MAP-CONNECTOR_HALF_WIDTH、PAR-TERRITORY-JAGUAR_TERRITORY_MAP-LAND_SURFACE_HEIGHT、PAR-TERRITORY-JAGUAR_TERRITORY_MAP-NEST_EXCLUSION_RADIUS、PAR-TERRITORY-JAGUAR_TERRITORY_MAP-LAND、PAR-TERRITORY-JAGUAR_TERRITORY_MAP-SHALLOW_WATER、PAR-TERRITORY-JAGUAR_TERRITORY_MAP-SWIM、PAR-TERRITORY-JAGUAR_TERRITORY_ZONE-ALLOWED_MOVEMENT_MODES、PAR-WORLD-WAYPOINT_ROUTES-JAGUAR_RADIUS。输出是上述表达式的结果；不是另一个独立维护的配置值。

代码来源：scripts/level01/jaguar_territory_map.gd:setup/allowed。公式状态：UNKNOWN；UNVERIFIED（除另列启动采样值外）。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。

#### F-TERRITORY-MEMORY — 访问记忆与兴趣线性衰减

只接受显式到达/区域事件，不读母体位置；初始未访问区staleness=1，当前区记一次访问。

计算顺序：dt有限且>=0才累计clock；age=max(0,clock-last_visited_time); visited: staleness=clamp(age/max(.001,staleness_seconds),0,1); recent=clamp(1-age/max(.001,recent_visit_seconds),0,1); interest=clamp(interest-dt/max(.001,interest_decay_seconds),0,1); visit: timestamp=clock,staleness=0,recent=1,count+=1; current改变时previous=current; add_interest=clamp(interest+positive_strength,0,1)

取整：浮点，无整数取整；visit_count按到达事件+1。限制：分母至少.001s；三项归一化到[0,1]；Inspector上限不等于运行时上限。条件：J02隔离或后续调用者显式record_visit；没有角色移动/感知挂接。

例子：访问后10s，60s陈旧度窗得到1/6，20s近期窗得到.5；兴趣1在12s衰减窗经过6s得到.5。这是测试默认算例，非批准平衡。

输入参数ID：PAR-TERRITORY-JAGUAR_TERRITORY_MEMORY-STALENESS_SECONDS、PAR-TERRITORY-JAGUAR_TERRITORY_MEMORY-RECENT_VISIT_SECONDS、PAR-TERRITORY-JAGUAR_TERRITORY_MEMORY-INTEREST_DECAY_SECONDS。输出是上述表达式的结果；不是另一个独立维护的配置值。

代码来源：scripts/level01/jaguar_territory_memory.gd:reset/advance/visit/add_interest。公式状态：PROPOSED；119项定向测试覆盖，含该算例；Main/完整行为UNVERIFIED。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。

#### F-TERRITORY-UTILITY — 归一化区域效用与实际路径成本

先排除当前区/刚离开区/无日常锚点/不可达，使用实际返回路径长度，不使用直线距离替代路径成本。

计算顺序：L=sum(distance(path[i-1],path[i])); P=clamp(L/max(.001,path_cost_distance),0,1); H/O/N=clamp(Resource字段,0,1); S/I/R来自归一化memory; 各权重clamp(w,0,1); score=wH*H+wS*S+wI*I+wO*O-wP*P-wR*R-wN*N

取整：float，无取整；逐段累计长度。限制：输入与权重[0,1]，总分可负；分数必须严格大于clamp(minimum_score,0,1)才可抽选。条件：区域资源来自绑定的Map；禁止使用母体隐藏实时坐标。

例子：H=.5,S=1,I=.5,O=.5,L=50,归一化距离100,R=0,N=.2；默认权重得到.15+.25+.10+.075-.05-.20=.325。已用独立算例断言。

输入参数ID：PAR-TERRITORY-JAGUAR_TERRITORY_DIRECTOR-HABITAT_WEIGHT、PAR-TERRITORY-JAGUAR_TERRITORY_DIRECTOR-STALENESS_WEIGHT、PAR-TERRITORY-JAGUAR_TERRITORY_DIRECTOR-INTEREST_WEIGHT、PAR-TERRITORY-JAGUAR_TERRITORY_DIRECTOR-OBSERVATION_WEIGHT、PAR-TERRITORY-JAGUAR_TERRITORY_DIRECTOR-PATH_COST_WEIGHT、PAR-TERRITORY-JAGUAR_TERRITORY_DIRECTOR-RECENT_VISIT_WEIGHT、PAR-TERRITORY-JAGUAR_TERRITORY_DIRECTOR-NEST_AVOIDANCE_WEIGHT、PAR-TERRITORY-JAGUAR_TERRITORY_DIRECTOR-PATH_COST_DISTANCE、PAR-TERRITORY-JAGUAR_TERRITORY-HABITAT_SUITABILITY-D79E59B5C2、PAR-TERRITORY-JAGUAR_TERRITORY-OBSERVATION_VALUE-61FC162166、PAR-TERRITORY-JAGUAR_TERRITORY-NEST_AVOIDANCE-3AE02D3B8C、PAR-TERRITORY-JAGUAR_TERRITORY-HABITAT_SUITABILITY-B05442836F、PAR-TERRITORY-JAGUAR_TERRITORY-OBSERVATION_VALUE-69B4092303、PAR-TERRITORY-JAGUAR_TERRITORY-HABITAT_SUITABILITY-AE19827FEF、PAR-TERRITORY-JAGUAR_TERRITORY-OBSERVATION_VALUE-802E963BFB、PAR-TERRITORY-JAGUAR_TERRITORY-HABITAT_SUITABILITY-216E380867、PAR-TERRITORY-JAGUAR_TERRITORY-OBSERVATION_VALUE-89E42DDF80、PAR-TERRITORY-JAGUAR_TERRITORY-HABITAT_SUITABILITY-BF0714B1EB、PAR-TERRITORY-JAGUAR_TERRITORY-OBSERVATION_VALUE-1CE9250123、PAR-TERRITORY-JAGUAR_TERRITORY-HABITAT_SUITABILITY-792CDFF916、PAR-TERRITORY-JAGUAR_TERRITORY-OBSERVATION_VALUE-D3CD07B94F、PAR-TERRITORY-JAGUAR_TERRITORY-HABITAT_SUITABILITY-F331A5D109、PAR-TERRITORY-JAGUAR_TERRITORY-OBSERVATION_VALUE-4C47E533D8、PAR-TERRITORY-JAGUAR_TERRITORY-NEST_AVOIDANCE-2D7C162296、PAR-TERRITORY-JAGUAR_TERRITORY_ZONE-HABITAT_SUITABILITY、PAR-TERRITORY-JAGUAR_TERRITORY_ZONE-OBSERVATION_VALUE、PAR-TERRITORY-JAGUAR_TERRITORY_ZONE-NEST_AVOIDANCE、PAR-TERRITORY-JAGUAR_TERRITORY_MEMORY-STALENESS_SECONDS、PAR-TERRITORY-JAGUAR_TERRITORY_MEMORY-RECENT_VISIT_SECONDS、PAR-TERRITORY-JAGUAR_TERRITORY_MEMORY-INTEREST_DECAY_SECONDS、PAR-TERRITORY-JAGUAR_TERRITORY_DIRECTOR-MINIMUM_SCORE。输出是上述表达式的结果；不是另一个独立维护的配置值。

代码来源：scripts/level01/jaguar_territory_director.gd:_candidate；jaguar_territory_map.gd:path_to_zone。公式状态：PROPOSED；119项定向测试含.325算例/真实地形不可达；整体平衡与Main UNVERIFIED。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。

#### F-TERRITORY-SELECTION — 高分加权抽选、目标保持与重算门控

不会每帧抽签；目标有效时优先保持，目标失效立即在本次评估排除；无候选返回原地观察意向。

计算顺序：每clamp(reevaluation_seconds,1,2)s或behavior_finished评估；排除current/previous/anchorless/unreachable/score<=clamp(minimum_score,0,1)；score降序、ID稳定打破同分；若当前目标仍合格且age<max(0,minimum_goal_seconds)或best<=current+clamp(hysteresis_margin,0,1)，保持；否则top clampi(K,2,3)中p_i=score_i/sum(score)；无候选HOLD_OBSERVE，空路径；seed0随机化，非0复现；record_visit清除旧目标以便完成行为后重新选择

取整：候选数为整数且clampi到2..3；时间/概率为float；超大delta只做一次评估，不补发多次随机目标。限制：只有严格正分候选参加roulette；无随机均匀兜底；不可达不能被hold保留。条件：当前区域由显式到达事件持有；J03需在真实到达后上报；当前fixture只模拟到达，不瞬移角色。

例子：前三分数.6/.3/.1时抽选概率60%/30%/10%；同分微变小于.08时保持有效目标，3s最短保持到期后才允许按分差更换；三组种子逻辑序列不同、同种子可复现。

输入参数ID：PAR-TERRITORY-JAGUAR_TERRITORY_DIRECTOR-TOP_CANDIDATE_COUNT、PAR-TERRITORY-JAGUAR_TERRITORY_DIRECTOR-REEVALUATION_SECONDS、PAR-TERRITORY-JAGUAR_TERRITORY_DIRECTOR-HYSTERESIS_MARGIN、PAR-TERRITORY-JAGUAR_TERRITORY_DIRECTOR-MINIMUM_GOAL_SECONDS、PAR-TERRITORY-JAGUAR_TERRITORY_DIRECTOR-MINIMUM_SCORE、PAR-TERRITORY-JAGUAR_TERRITORY_DIRECTOR-RANDOM_SEED。输出是上述表达式的结果；不是另一个独立维护的配置值。

代码来源：scripts/level01/jaguar_territory_director.gd:setup/advance/record_visit/evaluate/selection。公式状态：PROPOSED；119项含周期/即时评估/保持到期/硬排除/三组种子/无目标；完整巡逻与视觉UNVERIFIED。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。

#### F-TERRITORY-ROUTINE — J03日常执行、移动减速和动作完成门控

选区后随机遍历该区可达功能锚点；沿现有扫掠路径移动，完成活动后重选；只有显式有效线索可STALK。

计算顺序：d为当前位置到路径末端的剩余3D折线长；r=clamp(d/max(.01,slowdown_distance),clamp(minimum_speed_ratio,.01,1),1)；转弯再乘clamp((cos(yaw_difference)+1)/2,min_ratio,1)；v=move_toward(v,max(.01,travel_or_stalk_speed)*r,max(.01,acceleration)*dt)；移动<=v*dt且逐步球体扫掠；yaw按max(.01,turn_speed)*dt旋向路径；无进展>=max(.1,blocked_seconds)或扫掠失败进入限时观察；动作T=uniform(max(.1,min(bounds)),max(.1,max(bounds)))；remaining=max(0,remaining-dt)，归零evaluate；活动期间memory.advance但不evaluate

取整：float；无秒数取整；每次advance最多一次完成/选择，不补发超大delta的多次活动。限制：时长最小0.1s；速度/加速度/转速/减速距离floor；速度比例clamp；负数/非有限delta忽略；扫描周期floor .01；REST每三节拍短抬头，其余停留；朝向偏角为sin(phase*PI)*glance_angle。条件：隔离真实地形夹具；不读母体位置；STALK只通过request_stalk(有效可达clue_position)，未接感知。

例子：剩余1u、减速距离2u、朝向一致、速度3u/s时目标1.5u/s；静止dt=1/60、加速度4时速度先升至0.0667u/s；REST区间6..12s，动作进行3s不会提前选择区域

输入参数ID：PAR-TERRITORY-JAGUAR_ROUTINE-ACCELERATION、PAR-TERRITORY-JAGUAR_ROUTINE-BLOCKED_SECONDS、PAR-TERRITORY-JAGUAR_ROUTINE-GLANCE_ANGLE、PAR-TERRITORY-JAGUAR_ROUTINE-GLANCE_INTERVAL、PAR-TERRITORY-JAGUAR_ROUTINE-MINIMUM_SPEED_RATIO、PAR-TERRITORY-JAGUAR_ROUTINE-OBSERVE_SECONDS、PAR-TERRITORY-JAGUAR_ROUTINE-RANDOM_SEED、PAR-TERRITORY-JAGUAR_ROUTINE-REST_SECONDS、PAR-TERRITORY-JAGUAR_ROUTINE-SCENT_SECONDS、PAR-TERRITORY-JAGUAR_ROUTINE-SLOWDOWN_DISTANCE、PAR-TERRITORY-JAGUAR_ROUTINE-STALK_SPEED、PAR-TERRITORY-JAGUAR_ROUTINE-TRAVEL_SPEED、PAR-TERRITORY-JAGUAR_ROUTINE-TURN_SPEED、PAR-TERRITORY-JAGUAR_ROUTINE-WATER_SECONDS。输出是上述表达式的结果；不是另一个独立维护的配置值。

代码来源：scripts/level01/jaguar_routine.gd。公式状态：PROPOSED；隔离默认读取；52项真实地形/动作/受阻/无目标检查；自然观感/Main/硬件UNVERIFIED。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。

### 改数值之前

先从Parameter ID查询注册表的calculation_dependencies、formula_ids、scene_overrides、use_sites和runtime_assignments。后两项含词法候选，必须核对对象身份；确认覆盖链见注册表notes和[覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)。当前所属系统改变不重建Parameter ID；重命名要保留迁移别名。

未确认：绝大多数正式设计值、未采样状态的动态最终值、真实摄像头/USB/音频体感。纯配置直接赋值的公式为N/A；未知上下限或历史为UNKNOWN，不能猜测。
<!-- PARAMETER_REGISTRY_GENERATED_END -->
