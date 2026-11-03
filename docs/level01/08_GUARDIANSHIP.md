# Guardianship — 幼体安全、压力、过度追杀、选择性注意、自主回归

## 1. 三项主要指标（与 UI 显示分开）
| 指标 | 作用 | 初始规则 | 谁更新 |
|---|---|---|---|
| `offspring_safety` | 胜负与照料风险 | 初始 3 格，每次实际威胁触及幼体扣 1；不应仅因为敌人靠近就自动扣 | OffspringManager |
| `threat_pressure` | 当前直接与间接危险 | 0–100；强敌正在追逐、弱敌靠近和搜索都加权影响；每秒平滑变化 | ThreatManager |
| `excessive_pursuit` | 玩家不必要使用力量的后果 | 0–100；在 `threat_resolved` 后仍持续追击/攻击已逃离目标时累积 | GuardianshipManager |

## 2. “直接威胁”绝不能只用一个浮点数替代
- 使用 `immediate_nest_danger` 布尔量表示“正在接近/攻击幼体的敌人”；敌人在远处搜索母体并不等于立即威胁幼体。
- `can_autonomous_return = not immediate_nest_danger and threat_pressure < threshold and not mother_under_immediate_chase`。
- `threat_pressure` 的聚合采用明确的权重和去重，不能每个敌人每帧累加导致无穷变大；建议由当前状态重新计算目标值，然后平滑靠近。

## 3. 过度追杀判定（必须公平）
- 只有敌人已经明确逃离幼体危险区且**不是刚被迫脱离的直接威胁**时，玩家继续追向该敌人并保持距离缩短/攻击才增加分数。
- 推荐：持续朝已逃离敌人移动超过 3 秒后开始每秒加 4–8 点；攻击已逃离敌人额外 +15–25；玩家停止追击时缓慢下降（初始建议每秒 -2）。
- 不能因为正常返回途径经过敌人而误判追杀；需综合玩家意向、目标状态和相对距离变化。
- 达到第一次阈值（如 40）时增加一次有征兆的强敌搜索压力，例如美洲豹加快调查/更靠近 D；第二次阈值（如 70）更持续搜索。**当前关卡最多两次升级**，不瞬间刷在玩家镜头正前方，不无限生成敌人。
- 即使过度追杀，仍保留非杀伤结束与重新返回机会；通过结算呈现后果，不用道德评分字眼说教。

## 4. 威胁降低后的感官关注变化
- `ThreatManager` 产生 `threat_trend: rising/stable/falling` 和 `threat_intensity: 0..1`。
- `FeedbackManager` 监听 `offspring_alarm`, `threat_focus_changed`, `attack_impact`, `pursuit_warning`, `return_started`, `nest_reached` 等语义事件。
- 敌相关声音/触觉提示随 `threat_intensity` 淡出，幼体叫声/细小活动声重新变明显；初版先通过**音量/屏幕颜色/调试提示**表现，DualSense 高级实现保留接口不在当前任务写 HID。
- 这是**信息强调的变化**，不是母体物理感官器官失效；玩家应仍能看见实际直接危险。

## 5. 母体自主返回（重点）
### 触发条件（初值，可导出）
- `immediate_nest_danger == false`
- `mother_under_immediate_chase == false`
- `threat_pressure <= 25` **连续至少 3s**
- `distance(mother, offspring_center) >= 20m`
- `phase` 至少完成首次弱敌解决，并处于安全退场阶段
### 状态机
`GUARD/APPROACH/ESCAPE → RETURN_PENDING → RETURNING → ARRIVED → GUARD/COMPLETE`。
- `RETURN_PENDING` 1–2 秒：先轻微减速、转头/改变关注、压低敌方声提示；避免突然夺走控制。
- `RETURNING`：忽略新的**总体方向追击意向**，母体使用实际可达路点/导航去 A；躲避障碍，允许必要的临时局部避让。
- 如果途中出现真实新威胁：切 `RETURN_INTERRUPTED` 或保护反应，适当处理再恢复返回，不得因阈值抖动不停切换。
- `ARRIVED`：进入巢穴半径且无直接威胁，保持 4s；结束后发 `nest_reached` 和关卡完成候选事件。
### 防抖与可理解性
- 返回触发与取消使用不同阈值（例如 25 触发，45 或新的立即威胁才中断）。
- Debug UI 解释 `RETURN_REASON=protect_offspring`, `return_path_ok`, `ignored_direction`，正式体验以动作/感官表现，避免玩家误以为摇杆失灵。
- **禁止**在 RETURN 中设置 `global_position = nest.position` 作为普通寻路方案；路径不可达时需优先用备用路点、报告测试失败。

## 6. 边界条件
- 幼体正在被攻击：母体不应因“距离太远”强制忽视威胁。
- 强敌正在紧追母体：不要强制在开阔水道慢速转身被打；先脱离，再返回。
- 玩家在巢穴附近：可以守护而不必触发自动长途 RETURN，成功结算仍应发生。
- 敌人已逃离但未从场景删除：其存在本身不阻断 COMPLETE。
- 检查点恢复要重置 pursuit 阈值已触发次数及 RETURN 状态，避免加载后立刻反复升级。

## 7. 长期扩展
未来支持多个幼体分散位置、巢穴危险随潮位迁移、攻击频率影响跨关卡生态压力、母体的身体需求和体力限制。当前先保留 `GuardianshipState` 数据对象和信号接口。
