# Perception System — 敌人感知、记忆与潜行公正性

## 1. 目标：信息优势可以由玩家主动改变
敌人不能纯粹用距离来感知玩家，也不能知道玩家的实时世界坐标。至少支持：视线（方向角、距离、遮挡）、声音/水面扰动事件、失去目标后的最后已知位置、警觉度衰减。

## 2. 数据结构与关键契约
- `PerceptionComponent` 输入：`observer_position/forward`, `target_position`, `occluder_mask`, `noise_event`, `cover_context`。
- 输出：`visible_now: bool`, `last_seen_position: Vector3`, `last_heard_position: Vector3`, `suspicion: float 0..100`, `time_since_seen`, `target_confirmed`。
- `NoiseEvent` 建议语义：`{position, radius, intensity, kind, emitter_id, timestamp}`。不要求游戏内真实声学模拟，也不使用音频播放器的音量直接判断是否被发现。
- 候选语义事件：`slow_swim`, `fast_swim`, `turn_splash`, `attack_impact`, `offspring_warning`, `environment_noise`。由 `NoiseEmitter` 报告给已接入的敌人；无必要不要创建庞大全局 EventBus。
- 保持 `last_known_position` 不等同 `player.position`，丢失目标后只追踪上次有证据的位置。

## 3. 视线：每个物理帧或按预算采样
- 初值：弱敌 12m、强敌 18m，视野约 100–120°，可按物种配置。
- 先检测目标在有效距离和视野角内，再进行射线遮挡检测。射线从敌人眼部到母体**可见身体采样点**（例如头和身体中心），过滤自身碰撞体。
- 检测碰撞层必须与 `StaticBody3D` 根系和浮木一致；射线命中掩体=遮挡，但必须防止射线误命中敌人自己。
- 阴影/深水/浮叶改变**累积发现速度**，但不是强制彻底隐形；绝不能出现玩家站在敌人面前但“隐蔽区数值=0”而永远不被发现。
- 发现应有 0.3–1.0s 的积累，而不是单帧瞬时锁定；极近距离可快速确认。

## 4. 声响与水花
- 初值：慢游声音半径 3m、正常 8m、加速 15m、攻击 12m；均为易调参数。
- `NoiseEvent` 必须有连续触发节流：如快游每 0.4s 最多一条，不要每帧创建事件/打印日志。
- 根系/深水可以乘以衰减系数；C 开阔水道无衰减，使路线选择真实有代价。
- 声音引发 `SUSPICIOUS/INVESTIGATE`，不能直接变成 `CONFIRMED_TARGET`；只有看见或极近接触才能确认目标。

## 5. 敌人状态与滞回
- `CALM` 0–20、`SUSPICIOUS` 20–50、`INVESTIGATE` 50–80、`DETECTED` 80–100（示意）。采用持续时间、不同进入/退出阈值，避免 50 附近无限抖动。
- 敌人丢失视线后保留最后已知位置 N 秒，再搜索相邻预定义检查点；每一轮搜索有预算/时限。
- 失去全部线索后 `SEARCH -> RETURN_TO_PATROL`；不能永久围着玩家藏身区域转圈。

## 6. Debug/公平性
- F1 调试显示：每个敌人 name/state/suspicion/visible_now/noise_heard/last_known_position/搜索剩余时间；F3 可以只在开发模式展示视野和声音半径。
- 玩家必须能推断被发现原因：敌人朝向变化、停顿、警觉声音、搜寻动作，而不是突然瞬移攻击。
- 如果敌人“穿墙看见”：检查 ray collision mask、自身 exclude、采样点与掩体碰撞体；不要直接调低视距掩盖根因。
- 如果敌人“耳聋”：先验证 NoiseEvent 是否发生，再验证听觉半径、层/发出者 ID 和该敌人是否接受事件。

## 7. 后续升级
敌种可使用不同传感权重、潮位/天气减弱视野、植物晃动产生假阳性、跨个体传播警报。初版**不**实现复杂概率推理、路径预测与机器学习。
