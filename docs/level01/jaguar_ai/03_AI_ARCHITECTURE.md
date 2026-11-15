# 03 — AI 架构与模块边界

## 推荐模块

- `JaguarBrain`：高层状态协调与中断优先级。
- `JaguarTerritoryDirector`：区域记忆、Utility 评分和目标选择。
- `JaguarPerception`：视觉、听觉、遮挡和目标确认。
- `JaguarEventMemory`：声音/环境线索及置信度衰减。
- `JaguarSearchController`：最后已知位置、搜索点与搜索终止。
- `JaguarCombatController`：追击、攻击前摇、攻击冷却和伤害结算。
- `JaguarSplashReaction`：水花命中、失明/惊扰、恢复感知。
- `JaguarStealthCombat`：两次潜行命中与死亡状态。
- `JaguarMovement`：导航、移动、转向和动作速度。
- `JaguarDebug`：只读调试信息与可视化。

如果现有项目已经有通用 Perception、NoiseEmitter、EnemyBrain 或 CombatResolver，优先复用并通过适配器接入，不要建立重复系统。

## 高层优先级

从高到低：
1. DEAD / disabled
2. DISORIENTED（短暂控制状态）
3. 已确认母体的 CHASE / ATTACK
4. SEARCH（丢失已确认目标）
5. INVESTIGATE（未确认线索）
6. ROUTINE（日常领地活动）

高优先级事件可中断低优先级活动；低优先级事件不能打断正在执行的有效攻击结算或死亡状态。

## 分层而非巨型状态机

Routine 内部有 TRAVEL / REST / OBSERVE / SCENT_CHECK / WATER_CHECK。
Combat 内部有 DETECT_CONFIRM / STALK_MOTHER / CHASE / ATTACK_WINDUP / ATTACK / RECOVERY。
Search 内部有 MOVE_TO_LAST_KNOWN / CHECK_SEARCH_POINT / SEARCH_RECOVERY。
避免把每个动作、动画和计时器都做成顶层状态。

## 更新频率

- 视觉射线：按合理频率更新，不需要所有逻辑每帧重复。
- Utility 目标评分：约每 1–2 秒或完成行为后重新计算。
- 区域陈旧度：按时间更新。
- 移动与导航：按 Godot 物理帧要求更新。
- 搜索计时与感知置信度：使用 delta 累积，避免依赖固定帧率。

## 事件接口

建议使用语义事件：
- `noise_event_received(event)`
- `mother_suspected(position, confidence)`
- `mother_confirmed(position)`
- `mother_lost(last_known_position)`
- `splash_hit(origin, duration)`
- `investigation_started(event_id)`
- `investigation_finished(reason)`
- `search_started(last_known_position)`
- `search_finished(reason)`
- `jaguar_stealth_hit(hit_index)`
- `jaguar_killed`
- `strong_encounter_bypassed`
- `strong_encounter_killed`

不要让 LevelDirector 直接读取 Jaguar 内部变量；通过事件和明确接口连接。
