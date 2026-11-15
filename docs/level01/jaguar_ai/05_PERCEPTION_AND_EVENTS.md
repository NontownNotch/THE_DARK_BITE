# 05 — 感知与环境事件规格

## 视觉
输入：母体位置、敌人朝向、视野距离、视野角、遮挡射线、区域修正。
输出：可见候选、连续可见时间、置信度。
必须排除美洲豹自身碰撞体和不相关碰撞层。
遮挡由真实碰撞几何决定，不能只按区域 ID 判断。
视觉确认前可以怀疑/调查，但不能进入完整追击。

## 听觉
NoiseEvent 字段：
- `event_id`
- `type`
- `position`
- `loudness`
- `timestamp`
- `confidence`
- `source_id`（可选）
- `environment_tag`（可选）

声音强度受距离、遮挡、水域/岸线环境和区域传播系数影响。
敌人听见声音只获得声源位置及不确定性，不获得玩家当前坐标。

## 事件类别
- `SLOW_MOVEMENT_WATER`
- `FAST_SWIM`
- `SPLASH_ESCAPE`
- `ATTACK_MISS`
- `IMPACT`
- `ENVIRONMENT_DISTURBANCE`
- `OFFSPRING_WARNING`（如当前流程需要，低优先级）

## 水花的双通道
A. 视觉干扰：
- 仅对处于有效距离、方向和无遮挡范围内的敌人起效。
- 不全局致盲。
- 不造成伤害。
- 短时间内阻止视觉更新母体位置。

B. 听觉线索：
- 产生高强度水声。
- 敌人可以调查水花发生位置。
- 不得把水花发生位置伪装成母体恢复后的实时位置。

## 记忆与置信度
- `last_seen_position`：最后真实视觉确认位置。
- `last_heard_position`：最后听到的声源位置。
- `last_known_confidence`：随时间衰减。
- 不同来源线索不可混淆。
- 新的高置信度视觉可以覆盖旧记忆；声音只能更新声源线索。

## 调试
显示当前视觉射线、可见/遮挡原因、NoiseEvent 位置、传播半径、事件类型、置信度、最后视觉位置和最后听觉位置。
