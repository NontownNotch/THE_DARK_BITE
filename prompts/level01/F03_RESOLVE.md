# F03 — 弱敌遭遇推进不靠击杀

**前置任务**：E02,E03。如果依赖未通过验收，不执行本任务。

**本轮只读（按需）**：`AGENTS.md`（如存在）、`docs/level01/24_HANDOFF.md`、`docs/level01/25_PROJECT_MAPPING.md`，以及：`docs/level01/04_LEVEL_FLOW.md`, `docs/level01/09_DIRECTOR_AND_OUTCOMES.md`, `docs/level01/06_ENEMY_DESIGN.md`。随后只读实际涉及的 Godot 场景/脚本，**不要全仓库扫描**。

**变更边界**：只改 LevelDirector 与弱敌事件挂接，不重写 EnemyAI。当前只开发关卡玩法，保持原 MediaPipe/DualSense 驱动、既有键盘回退路径与原场景视觉。

## 直接交给 Agent 的开发要求

你是本项目 Coding Agent。先基于现有项目审计和路径映射复用已完成的功能，**不要重建用户已经完成的灰盒**。请实际修改 Godot 项目，而不是仅给伪代码。按以下顺序实现：

1. 把 weak_threat_resolved 定义为退出幼体危险区且不再靠近持续 N 秒，而非只有 killed/attacked。
2. 处理三条事件顺序：敌人被威慑提前逃离、攻击后逃离、敌人没被玩家看到就逃离；都不会永久卡 WARNING/APPROACH。
3. 加入 FIRST_RESOLVED 的提示/短过渡，后续强敌阶段使用状态接口，暂不实现完整 Jaguar AI。
4. 加入可重置/重复触发的自动测试场景或 phase transition 断言。

## 开发完成后，你要怎样在 Godot 验收

1. 沿 B 未攻击驱离弱敌，仍能进入 FIRST_RESOLVED。
2. 沿 C 攻击后弱敌逃离，仍能推进。
3. 重复重开两次，阶段不会直接跳过或停滞。

## 本任务完成条件与交付格式

- Godot 项目能打开，相关场景能 F5 启动。能运行 CLI 时执行 headless import 和相关最小场景/脚本检查，准确报告命令与结果；无法执行写 `UNVERIFIED`。
- 对每个上述手动验收项标 `WAITING_FOR_USER_TEST`，**不能在未亲自操作用户硬件时写 PASS**。
- 检查并运行 `docs/level01/13_REGRESSION.md` 中本阶段适用的最小回归项；不改变原有灰盒构图。
- 汇报变更文件、风险点、最短的 3–6 步手测；更新 `docs/level01/24_HANDOFF.md` 和 `14_TASK_TRACKER.md`。没有通过人工验收前，任务状态应是 `IN_PROGRESS/WAITING_TEST`，不擅自写 PASS。
- 不自动 commit/push、不静默下载依赖、不顺带实现后续 ID；回复简洁，不粘贴所有代码或长日志。

**下一步**：本任务所有验收通过后由用户提交 Git，再按 `14_TASK_TRACKER.md` 进入下一条已满足依赖的任务。
