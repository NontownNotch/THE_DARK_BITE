# 07 — 与现有项目系统的整合契约

## Mother / InputGateway
- 不直接修改 MediaPipe 追踪、姿态校准、DualSense 驱动。
- Splash Escape 通过语义输入 `splash_escape` 接入。
- 桌面测试默认键可配置为 Q；最终 DualSense 映射由项目输入规范决定，不能擅自覆盖现有 L2+R2 攻击。
- 母体移动继续由现有输入与运动系统负责。

## Perception / Noise
- 复用现有通用感知与噪声组件。
- 若不存在，再新增最小 Jaguar 专用适配层。
- 不允许每个敌人复制一套互不兼容的声音格式。

## Weak Enemy / Tegu
- Jaguar AI 不修改泰加蜥行为。
- 弱敌事件只能通过通用语义事件交互。
- 不要让 Jaguar 被弱敌的 `weak_threat_resolved` 直接误判为自身遭遇结束。

## LevelDirector
只消费：
- `jaguar_killed`
- `strong_encounter_bypassed`
- `jaguar_search_ended`（仅用于状态/节奏，不等同于关卡完成）
- `mother_return_started`（如需要取消追击目标）

LevelDirector 不直接改 Jaguar 状态变量。

## Guardianship
- Jaguar 搜索母体不等于幼体受到直接攻击。
- 只有进入巢穴危险区或实际威胁幼体，才提高 nest danger。
- 玩家在母体遭受攻击时进行防御，不应自动算作 excessive pursuit。
- Jaguar 已放弃目标/离开直接威胁后，继续追杀才纳入过度追杀评估。
- 当威胁下降、母幼距离过远且没有直接危险时，母体自主回归应能接管总体方向。

## Feedback
- Jaguar 确认母体、追击、搜索和失去目标都发送语义反馈事件。
- 威胁减少时敌人声音/触觉强调逐渐淡出，幼体信号重新突出。
- 无 DualSense 时仍可通过键盘与调试界面测试。
