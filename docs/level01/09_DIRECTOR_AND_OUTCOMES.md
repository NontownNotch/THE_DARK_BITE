# LevelDirector / Outcome / Checkpoint 详细规则

## 单一真相源
`LevelDirector` 是关卡阶段与目标的唯一所有者；`EnemyBrain` 管个体行为；`ThreatManager` 只计算危险聚合；`MotherBrain` 管自主行动；`UI` 只接收事件。**不要**在 UI、Enemy 和 Mother 中各自偷偷改 phase。

## 主状态
`INTRO, LEARN, GUARD, WARNING, APPROACH, FIRST_RESOLVED, SEARCH_ENCOUNTER, THREAT_FADING, RETURN, COMPLETE, FAILED`。
允许 `FIRST_RESOLVED → SEARCH_ENCOUNTER` 的可观察过渡，但在强敌没有发现玩家时仍要让“潜行通过”可完成。

## 事件名称（推荐，不强制原有命名）
- `phase_changed(old_phase, new_phase, reason)`
- `objective_changed(objective_id, text)`
- `offspring_danger_changed(bool)`
- `weak_threat_resolved(enemy_id, method)`
- `strong_encounter_cleared(method)`
- `mother_return_started(reason)`
- `level_completed(result)` / `level_failed(reason)`
- `checkpoint_requested(id)` / `checkpoint_restored(id)`

## Phase Transition 表（防卡关）
| From | 条件 | To | 防护 |
|---|---|---|---|
| LEARN | 完成移动/进出区；可跳过 | GUARD | 超过教学时间仍可手动跳过 |
| GUARD | 弱敌迫近幼体外围 | WARNING | 如果弱敌提前逃走，应补发威胁已结束，不锁死 |
| WARNING | 玩家靠近 D/E 或敌人离开危险区 | APPROACH/FIRST_RESOLVED | 路线可选，不能必须进入唯一检测 Area |
| APPROACH | 弱敌已离危险区 >= 3s | FIRST_RESOLVED | 非攻击驱离也成立 |
| FIRST_RESOLVED | 搜索者已被引入/提示、短过渡完成 | SEARCH_ENCOUNTER | 有保底告警事件；不是必须被 Jaguar 看见 |
| SEARCH_ENCOUNTER | Jaguar 不再造成直接威胁且搜索完成/可安全绕过 | THREAT_FADING | 搜索有超时和逃离边界 |
| THREAT_FADING | 玩家主动回巢或安全自动回归 | RETURN/COMPLETE | 母体已经在巢穴可直接完成 |
| RETURN | 巢穴连续安全 4s | COMPLETE | 敌人仍在远处不会阻塞 |
| any playable | 母体死亡 / 幼体安全归零 | FAILED | 只执行一次失败事件，取消后续 AI 攻击 |

## 结局与分支
- `SAFE_RESTRAINT`：所有幼体存活、超追杀压力低，无须击杀敌人。
- `SAFE_WITH_COST`：幼体存活，但过度追杀触发升级或遭受伤害；仍是通关。
- `FAILED_OFFSPRING`、`FAILED_MOTHER`：失败。
这些结局不依赖精细触觉是否在线，也不依赖“杀死所有敌人”。

## 检查点
- 最简方案：`CP0` INTRO；`CP1` 首次弱敌解决、进入强敌遭遇前。保存**阶段枚举 + 母体起点 + 幼体安全 + 当前压力 + 敌人预设状态 + 已触发升级次数**；不要依赖全场景任意节点的深度序列化。
- 恢复时使用同一固定初始化函数重置敌人、音乐、AudioBus、调试 UI、InputGateway 的临时按键状态；防止重复信号连接。
- `retry` 应可无限重复，没有动画或死亡状态遗留；F5 连续重复玩 3 次无内存/事件泄漏。

## Game Over/结算交互
- 暂停战斗和 AI；UI/输入要在暂停时仍能操作（Godot process_mode）。
- 显示守护是否成功、幼体安全、是否过度追逐、玩家是否选择了撤离；提供「重新开始」「从检查点重试」「返回主菜单」（如当前项目无菜单，可先省略最后一项）。
