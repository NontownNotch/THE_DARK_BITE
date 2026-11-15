# 敌人、感知与短距离战斗

- Document ID: PK-M08-11-DESIGN
- 标题：敌人、感知与短距离战斗
- 文档版本：1.1
- 设计状态：UNKNOWN
- 实现状态：IMPLEMENTED
- 权威状态：当前用户明确原则/源码事实/历史提案分列；不以实现代批准
- 证据来源：enemy/tegu_approach/jaguar/perception/noise/combat源码；Level01/Jaguar提案
- 最后验证的 Git commit：296df9b2b67526bdf9a038cf0c8d9099790445b5
- 最后验证日期：2026-11-16（文档一致性；数值采样2026-11-15）
- 相关模块：M08-11
- 状态对象：本系统当前原型的功能代码范围；三类文档一致，不以未验收代替代码缺口
- 验证状态：静态核对与隔离启动；整局敌人/潜行/专项回归UNVERIFIED

这些系统让威胁对“看见母体”和“听见水声”作出不同反应，而非永远知道玩家的位置。玩家可以接近、威慑、利用遮挡脱离；守护目标不等于必须杀光敌人。具体遭遇规则是当前实现，历史批准记录不足。

## 弱敌泰加蜥

泰加蜥从岸边活动并尝试接近幼体。它发现母体会躲避、重新考虑入口；一次绕开不表示已经放弃。持续有效靠近、阻断或近距离威慑可使它放弃；它实际走到退出点并在幼体危险范围外停留约3秒，才算非杀伤解除。也可以有效攻击杀死它。

扑向幼体前有准备窗口，玩家可以干预；最后扑咬当前只是警报事件，没有幼体血量或失败后果。这是未完成边界，不能把“看见警报”描述为已实现完整幼体安全系统。

## 旧美洲豹

主游戏运行的是旧版：听声调查，看到母体并确认后追击，失线后搜索，最后返岸并解除遭遇。躲进遮挡可以打断追击，但敌人会检查最后已知位置。母体受接触攻击只触发反馈，没有生命扣减。攻击美洲豹只争取逃脱窗口，当前没有两次伏击杀死规则。

## 攻击怎样发生

Space或双扳机请求攻击后有前摇，真正生效时按当前距离、正前方范围和实体遮挡判断。攻击不会隔墙命中，也不会因为同一次动作连续帧重复伤害。挥空仍会制造可听水声。

~~~mermaid
flowchart LR
  N["水声线索"] --> I["调查发生位置"]
  V["真实视线证据"] --> C["确认母体"]
  C --> P["追击"]
  P --> L["失线：记住最后位置"]
  L --> S["有限搜索"]
  S --> R["旧版返岸/解除"]
~~~

新领地方案要求严格区分“没确认母体的调查”和“确认后丢失的搜索”，当前旧版不完全符合，见territory系统。水花脱逃、新伏击与新绕过结算都尚未实现。

<!-- PARAMETER_REGISTRY_GENERATED_BEGIN -->
## 数值档案（单一注册表生成）

整理日期：2026-11-16；源码基线296df9b；采集/隔离启动采样日期2026-11-15。

敌人感知、路线选择和战斗共同影响压力。当前攻击强度是语义强弱，不是血量伤害：弱敌一次有效命中走死亡，旧Jaguar受击只争取逃脱窗口。历史巡逻试作参数单列，当前无实现。

本节仅由[PARAMETERS.json](../../parameters/PARAMETERS.json)生成，禁止在这里另改一份数值。完整27项以上字段（类型、最小/最大、步长、场景节点、行号、依赖、历史、来源、备注）均按Parameter ID查注册表。正式设计值UNKNOWN表示没有独立批准证据；实现值不能自行升级为正式值。

实现状态VERIFIED仅覆盖明确的属性读取或资源头检查；运行时列仅是隔离键盘INTRO/独立J01数据采样，不代表完整动态流程、视觉或硬件。OVERRIDDEN表示某些实例有覆盖，须按上下文读，不能全局替换。

### 怎样读表

类别：A玩法，C战斗，E敌人与AI，G移动物理，H场景碰撞动画，I界面/视觉与感官表现，J技术配置，K调试。位置、索引、协议号与文件统计不是通用平衡旋钮。范围如来自export_range只约束Inspector编辑提示，代码另有clamp时才是运行限制。

### 类别 C

| ID／名称／用途 | 默认 → 当前实现 | 运行时有效值 | 单位／范围 | 增大／减小 | 设计／实现状态 |
|---|---|---|---|---|---|
| <a id="par-encounters-combat_resolver-active_seconds"></a>**PAR-ENCOUNTERS-COMBAT_RESOLVER-ACTIVE_SECONDS**<br>攻击生效阶段时长<br>配置攻击生效阶段时长；适用对象与分支见来源、使用条件和关联公式。 | 0.18 → 0.18 | Main/CombatResolver=0.18 | s<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-encounters-combat_resolver-arc_degrees"></a>**PAR-ENCOUNTERS-COMBAT_RESOLVER-ARC_DEGREES**<br>攻击正面扇形总角度<br>配置攻击正面扇形总角度；适用对象与分支见来源、使用条件和关联公式。 | 90.0 → 90.0 | Main/CombatResolver=90.0 | degree<br>1.0…179.0 | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-encounters-combat_resolver-attack_cooldown"></a>**PAR-ENCOUNTERS-COMBAT_RESOLVER-ATTACK_COOLDOWN**<br>攻击冷却<br>配置攻击冷却；适用对象与分支见来源、使用条件和关联公式。 | 0.8 → 0.8 | Main/CombatResolver=0.8 | UNKNOWN<br>UNKNOWN | ↑相应动作/更新更迟或更少；与其他阶段总时长同时约束。<br>↓更早/更频繁；不保证能绕过其他冷却或释放门槛。 | UNKNOWN / VERIFIED |
| <a id="par-encounters-combat_resolver-attack_radius"></a>**PAR-ENCOUNTERS-COMBAT_RESOLVER-ATTACK_RADIUS**<br>攻击有效距离<br>配置攻击有效距离；适用对象与分支见来源、使用条件和关联公式。 | 2.8 → 2.8 | Main/CombatResolver=2.8 | m（按当前世界坐标约定）<br>UNKNOWN | ↑扩大对应查询/到达/影响范围；不同用途对难度可能相反，按公式判断。<br>↓缩小对应范围；可能改变识别、退出证明或可达性。 | UNKNOWN / VERIFIED |
| <a id="par-encounters-combat_resolver-recovery_seconds"></a>**PAR-ENCOUNTERS-COMBAT_RESOLVER-RECOVERY_SECONDS**<br>攻击恢复阶段时长<br>配置攻击恢复阶段时长；适用对象与分支见来源、使用条件和关联公式。 | 0.45 → 0.45 | Main/CombatResolver=0.45 | s<br>UNKNOWN | ↑相应动作/更新更迟或更少；与其他阶段总时长同时约束。<br>↓更早/更频繁；不保证能绕过其他冷却或释放门槛。 | UNKNOWN / VERIFIED |
| <a id="par-encounters-combat_resolver-strong_strength"></a>**PAR-ENCOUNTERS-COMBAT_RESOLVER-STRONG_STRENGTH**<br>强攻击语义强度<br>配置强攻击语义强度；适用对象与分支见来源、使用条件和关联公式。 | 1.0 → 1.0 | Main/CombatResolver=1.0 | 无量纲（含比例/权重/门槛，非全部0–1）<br>0.0…1.0 | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-encounters-combat_resolver-weak_strength"></a>**PAR-ENCOUNTERS-COMBAT_RESOLVER-WEAK_STRENGTH**<br>弱攻击语义强度<br>配置弱攻击语义强度；适用对象与分支见来源、使用条件和关联公式。 | 0.5 → 0.5 | Main/CombatResolver=0.5 | 无量纲（含比例/权重/门槛，非全部0–1）<br>0.0…1.0 | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-encounters-combat_resolver-windup_seconds"></a>**PAR-ENCOUNTERS-COMBAT_RESOLVER-WINDUP_SECONDS**<br>攻击前摇<br>配置攻击前摇；适用对象与分支见来源、使用条件和关联公式。 | 0.15 → 0.15 | Main/CombatResolver=0.15 | s<br>UNKNOWN | ↑相应动作/更新更迟或更少；与其他阶段总时长同时约束。<br>↓更早/更频繁；不保证能绕过其他冷却或释放门槛。 | UNKNOWN / VERIFIED |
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
| <a id="par-encounters-enemy-nest_danger_radius"></a>**PAR-ENCOUNTERS-ENEMY-NEST_DANGER_RADIUS**<br>幼体危险圈半径<br>配置幼体危险圈半径；适用对象与分支见来源、使用条件和关联公式。 | 16.0 → 16.0 | Main/EnemyPlaceholder=16.0 | m（按当前世界坐标约定）<br>UNKNOWN | ↑扩大对应查询/到达/影响范围；不同用途对难度可能相反，按公式判断。<br>↓缩小对应范围；可能改变识别、退出证明或可达性。 | UNKNOWN / VERIFIED |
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
| <a id="par-encounters-jaguar_motion-nest_exclusion_radius"></a>**PAR-ENCOUNTERS-JAGUAR_MOTION-NEST_EXCLUSION_RADIUS**<br>禁入幼体区半径<br>配置禁入幼体区半径；适用对象与分支见来源、使用条件和关联公式。 | 18.0 → 18.0 | Main/Jaguar/JaguarMotion=18.0 | m（按当前世界坐标约定）<br>UNKNOWN | ↑扩大对应查询/到达/影响范围；不同用途对难度可能相反，按公式判断。<br>↓缩小对应范围；可能改变识别、退出证明或可达性。 | UNKNOWN / VERIFIED |
| <a id="par-encounters-jaguar_motion-search_offset"></a>**PAR-ENCOUNTERS-JAGUAR_MOTION-SEARCH_OFFSET**<br>搜索点偏移距离<br>配置搜索点偏移距离；适用对象与分支见来源、使用条件和关联公式。 | 2.0 → 2.0 | Main/Jaguar/JaguarMotion=2.0 | UNKNOWN<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-encounters-jaguar_motion-territory_radius"></a>**PAR-ENCOUNTERS-JAGUAR_MOTION-TERRITORY_RADIUS**<br>旧美洲豹活动半径<br>配置旧美洲豹活动半径；适用对象与分支见来源、使用条件和关联公式。 | 80.0 → 80.0 | Main/Jaguar/JaguarMotion=80.0 | m（按当前世界坐标约定）<br>UNKNOWN | ↑扩大对应查询/到达/影响范围；不同用途对难度可能相反，按公式判断。<br>↓缩小对应范围；可能改变识别、退出证明或可达性。 | UNKNOWN / VERIFIED |
| <a id="par-encounters-jaguar_motion-waypoint_tolerance"></a>**PAR-ENCOUNTERS-JAGUAR_MOTION-WAYPOINT_TOLERANCE**<br>抵达路点容差<br>配置抵达路点容差；适用对象与分支见来源、使用条件和关联公式。 | 0.015 → 0.015 | Main/Jaguar/JaguarMotion=0.015 | m（按当前世界坐标约定）<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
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
| <a id="par-encounters-tegu_approach-min_samples"></a>**PAR-ENCOUNTERS-TEGU_APPROACH-MIN_SAMPLES**<br>每段风险最少采样数<br>采样数ceil后至少1，避免短路段无风险成本 | 1 → 1 | UNVERIFIED | 次/段<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / IMPLEMENTED |
| <a id="par-historical-jaguar_motion-patrol_pause_seconds"></a>**PAR-HISTORICAL-JAGUAR_MOTION-PATROL_PAUSE_SECONDS**<br>历史六点巡逻试作：PATROL_PAUSE_SECONDS<br>763ecdea树的旧J01试作，未进入当前主线；不等于当前J01领地模块 | N/A（当前无定义） → N/A（当前文件无此参数） | UNVERIFIED（历史报告不当本轮运行） | s<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / NOT_IMPLEMENTED |
| <a id="par-historical-jaguar_motion-patrol_retry_seconds"></a>**PAR-HISTORICAL-JAGUAR_MOTION-PATROL_RETRY_SECONDS**<br>历史六点巡逻试作：PATROL_RETRY_SECONDS<br>763ecdea树的旧J01试作，未进入当前主线；不等于当前J01领地模块 | N/A（当前无定义） → N/A（当前文件无此参数） | UNVERIFIED（历史报告不当本轮运行） | s<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / NOT_IMPLEMENTED |
| <a id="par-historical-jaguar_motion-patrol_speed"></a>**PAR-HISTORICAL-JAGUAR_MOTION-PATROL_SPEED**<br>历史六点巡逻试作：PATROL_SPEED<br>763ecdea树的旧J01试作，未进入当前主线；不等于当前J01领地模块 | N/A（当前无定义） → N/A（当前文件无此参数） | UNVERIFIED（历史报告不当本轮运行） | m/s<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / NOT_IMPLEMENTED |

### 类别 H

| ID／名称／用途 | 默认 → 当前实现 | 运行时有效值 | 单位／范围 | 增大／减小 | 设计／实现状态 |
|---|---|---|---|---|---|
| <a id="par-encounters-perception_test-size-425afa61a1"></a>**PAR-ENCOUNTERS-PERCEPTION_TEST-SIZE-425AFA61A1**<br>场景属性：size<br>配置SubResource/ObserverShape的size；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → Vector3(1, 0.65, 1.2) | UNVERIFIED | m（当前世界坐标约定）<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-encounters-perception_test-size-5f9c3d9d7e"></a>**PAR-ENCOUNTERS-PERCEPTION_TEST-SIZE-5F9C3D9D7E**<br>场景属性：size<br>配置SubResource/MotherMesh的size；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → Vector3(1.6, 0.55, 2.8) | UNVERIFIED | m（当前世界坐标约定）<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-encounters-perception_test-size-8b7ea321b6"></a>**PAR-ENCOUNTERS-PERCEPTION_TEST-SIZE-8B7EA321B6**<br>场景属性：size<br>配置SubResource/WaterMesh的size；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → Vector3(95, 0.1, 75) | UNVERIFIED | m（当前世界坐标约定）<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-encounters-perception_test-size-97b2131c3a"></a>**PAR-ENCOUNTERS-PERCEPTION_TEST-SIZE-97B2131C3A**<br>场景属性：size<br>配置Camera的size；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → 32.0 | UNVERIFIED | m（当前世界坐标约定）<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-encounters-perception_test-size-d2af613a33"></a>**PAR-ENCOUNTERS-PERCEPTION_TEST-SIZE-D2AF613A33**<br>场景属性：size<br>配置SubResource/ObserverMesh的size；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → Vector3(1, 0.65, 1.2) | UNVERIFIED | m（当前世界坐标约定）<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |

### 类别 J

| ID／名称／用途 | 默认 → 当前实现 | 运行时有效值 | 单位／范围 | 增大／减小 | 设计／实现状态 |
|---|---|---|---|---|---|
| <a id="par-encounters-combat_resolver-obstacle_mask"></a>**PAR-ENCOUNTERS-COMBAT_RESOLVER-OBSTACLE_MASK**<br>实体障碍查询位标<br>配置实体障碍查询位标；适用对象与分支见来源、使用条件和关联公式。 | 5 → 5 | Main/CombatResolver=5 | bitmask（位标）<br>N/A…N/A | ↑N/A（编码/选择值，不能按大或小调平衡）<br>↓N/A（编码/选择值，不能按大或小调平衡） | UNKNOWN / VERIFIED |
| <a id="par-encounters-enemy-obstacle_mask"></a>**PAR-ENCOUNTERS-ENEMY-OBSTACLE_MASK**<br>实体障碍查询位标<br>配置实体障碍查询位标；适用对象与分支见来源、使用条件和关联公式。 | 1 → 1 | Main/EnemyPlaceholder=1 | bitmask（位标）<br>N/A…N/A | ↑N/A（编码/选择值，不能按大或小调平衡）<br>↓N/A（编码/选择值，不能按大或小调平衡） | UNKNOWN / VERIFIED |
| <a id="par-encounters-noise_emitter-swim_interval"></a>**PAR-ENCOUNTERS-NOISE_EMITTER-SWIM_INTERVAL**<br>移动水声发送间隔<br>配置移动水声发送间隔；适用对象与分支见来源、使用条件和关联公式。 | 0.4 → 0.4 | Main/NoiseEmitter=0.4 | bitmask（位标）<br>N/A…N/A | ↑N/A（编码/选择值，不能按大或小调平衡）<br>↓N/A（编码/选择值，不能按大或小调平衡） | UNKNOWN / VERIFIED |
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

### 改数值之前

先从Parameter ID查询注册表的calculation_dependencies、formula_ids、scene_overrides、use_sites和runtime_assignments。后两项含词法候选，必须核对对象身份；确认覆盖链见注册表notes和[覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)。当前所属系统改变不重建Parameter ID；重命名要保留迁移别名。

未确认：绝大多数正式设计值、未采样状态的动态最终值、真实摄像头/USB/音频体感。纯配置直接赋值的公式为N/A；未知上下限或历史为UNKNOWN，不能猜测。
<!-- PARAMETER_REGISTRY_GENERATED_END -->
