# Enemy Design — 泰加蜥与美洲豹（游戏化原型）

> 原 PDF 仅指出弱敌倾向逃离、强敌可能搜寻/反击；以下巡逻、发现和攻击机制是**关卡化设计**，不是对物种真实行为的断言。

## 1. 统一接口（避免后续每种敌人重写 Director）
- 每只敌人提供：`enemy_id`, `species_id`, `faction`, `threat_to_offspring`, `active_in_level`, `last_known_target_position`。
- 接受：`set_objective(zone/position)`, `receive_noise(event)`, `receive_attack(hit_data)`, `set_alert_multiplier(multiplier)`。
- 发出语义事件：`enemy_alert_changed`, `enemy_started_threatening_nest`, `enemy_disengaged`, `enemy_fled`, `enemy_attacked_offspring`, `enemy_removed`。
- LevelDirector 只订阅事件/查询 aggregate threat，不直接判断 `EnemyBrain` 的内部状态字符串。
- 敌人移动不能瞬移；导航或路径点必须经过可达性检查。初版可复用已有移动系统，之后换 NavigationAgent3D。

## 2. 弱敌：泰加蜥（Tegu）
### 状态
`WANDER -> APPROACH_NEST -> SUSPICIOUS -> FLEE -> EXITED`；遭遇攻击可从任一适合状态转 `HIT_REACT -> FLEE`。
- `WANDER`：E 泥岸内 3–4 个巡逻点、短暂停顿、四处观察。
- `APPROACH_NEST`：在守护阶段进入幼体外围，触发警报，但不需直接瞬间伤害幼体。
- `SUSPICIOUS`：听到水花/看到母体，转头、后退、检查；维持有限时间。
- `FLEE`：远离母体并离开 NestThreatZone，目的地选择 `TeguExit` 或最近有效逃离点；不回身攻击母体。
- `EXITED`：明确发 `enemy_fled`，一段时间不再构成威胁；其存在不阻塞流程。
### 驱离方式（至少三选一成立）
1. 伏击命中 → 逃离。
2. 靠近/露面造成威慑 → 逃离（无击杀路径）。
3. 路线造成的环境扰动令其提前逃离 → 仍可推进，但使强敌更有机会调查。
### 关键验收
- 不能只有攻击命中才触发 `first_threat_resolved`；逃离也算。
- 逃跑路径不能穿墙、不在玩家视线中直接消失；可以到退出区后隐藏/回收。
- 预期攻击未命中时仍有逃离/再伏击选择，不陷入永久静止。

## 3. 强敌：美洲豹（Jaguar）
### 状态
`REST/PATROL -> NOTICE -> INVESTIGATE -> SEARCH -> CHASE -> LOSE_TARGET -> RETURN_TO_BANK`；可在多状态间合理转移。
- `PATROL`：F 岩岸巡游/俯视水域；有区域边界，不能无限追到巢穴中心（除非守护压力升级明确触发）。
- `NOTICE`：对水花、攻击声或远处异常反应；能看到转头/停顿的前兆。
- `INVESTIGATE`：走到声响位置，不知道玩家精确坐标。
- `SEARCH`：失去视线后，到最后已知位置，再检查相邻 2–3 个有效观察点；总时限、冷却与回巢威胁边界明确。
- `CHASE`：有实际看到母体才持续追逐；发生遮挡后走至最后被看到的位置，随后转 SEARCH。
- `RETURN_TO_BANK`：一段时间搜索不到目标或超出活动边界返回 F，并使 `search_cleared` 成立。
- 击中母体时短冷却，不能每物理帧扣血；母体有受击反馈和短暂无敌保护。
### 关键验收
- 美洲豹可以调查但**不一定必须进入 CHASE**，玩家足够隐蔽时可以避开。
- 看不到母体时不会瞬移/永久追踪实时位置。
- 会搜索最后线索，但在已清空周围区域时最终放弃，关卡不会因无限追逐卡死。
- 强敌不需要被击杀，驱离/绕行/失去追踪后应能推进。

## 4. 两只敌人之间的互动（MVP 有限）
- Tegu 的逃跑声/攻击水花可发出中性 `NoiseEvent`，使 Jaguar 调查**事件位置**。它们不需复杂群体通信。
- ExcessivePursuit 升高可让 Jaguar 更早巡逻 D 附近或延长一次搜索，但升级次数有限，绝不无限刷怪。

## 5. 扩展接口
- 之后新增卷尾猴、负鼠、大嘴鹭等只需实现行为 Profile 与 Perception 配置，`LevelDirector` 不按 species_id 特判每只动物。
- `EnemyDefinition` 可用自定义 Resource（`.tres`）保存速度、视距、警觉度、搜索时长和攻击规则。
