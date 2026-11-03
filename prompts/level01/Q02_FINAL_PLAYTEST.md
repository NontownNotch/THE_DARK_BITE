# Q02 — 人工通关、冻结和后续扩展交接

**前置任务**：I02,Q01。如果依赖未通过验收，不执行本任务。

**本轮只读（按需）**：`AGENTS.md`（如存在）、`docs/level01/24_HANDOFF.md`、`docs/level01/25_PROJECT_MAPPING.md`，以及：`docs/level01/12_ACCEPTANCE_TESTS.md`, `docs/level01/18_PLAYTEST.md`, `docs/level01/17_EXPANSION_BACKLOG.md`。随后只读实际涉及的 Godot 场景/脚本，**不要全仓库扫描**。

**变更边界**：只修 P0/P1 最小问题、调整测试记录，不引入全新机制。当前只开发关卡玩法，保持原 MediaPipe/DualSense 驱动、既有键盘回退路径与原场景视觉。

## 直接交给 Agent 的开发要求

你是本项目 Coding Agent。先基于现有项目审计和路径映射复用已完成的功能，**不要重建用户已经完成的灰盒**。请实际修改 Godot 项目，而不是仅给伪代码。按以下顺序实现：

1. 完成至少两种成功路线、一种失败重试、一种过度追杀后果，每种手动填写测试记录。
2. 做无讲解体验者测试，记录是否理解主动返回，是否把敌人追踪误解为“作弊”。
3. 修复 P0/P1 后冻结关卡玩法模块，更新 24_HANDOFF、14_TASK_TRACKER、19_DECISION_LOG。
4. 形成 Level01 验收摘要：PASS/FAIL/UNVERIFIED、剩余问题、正式 MediaPipe/DualSense 对接需新增的语义事件，不提前实现硬件。

## 开发完成后，你要怎样在 Godot 验收

1. 用户可从头玩到 COMPLETE，并从 FAILED 重新开始。
2. 有至少一次不击杀弱敌也通关的录像/记录。
3. 关卡可继续扩展多敌人、潮位和高级触觉，不需要重写主流程。

## 本任务完成条件与交付格式

- Godot 项目能打开，相关场景能 F5 启动。能运行 CLI 时执行 headless import 和相关最小场景/脚本检查，准确报告命令与结果；无法执行写 `UNVERIFIED`。
- 对每个上述手动验收项标 `WAITING_FOR_USER_TEST`，**不能在未亲自操作用户硬件时写 PASS**。
- 检查并运行 `docs/level01/13_REGRESSION.md` 中本阶段适用的最小回归项；不改变原有灰盒构图。
- 汇报变更文件、风险点、最短的 3–6 步手测；更新 `docs/level01/24_HANDOFF.md` 和 `14_TASK_TRACKER.md`。没有通过人工验收前，任务状态应是 `IN_PROGRESS/WAITING_TEST`，不擅自写 PASS。
- 不自动 commit/push、不静默下载依赖、不顺带实现后续 ID；回复简洁，不粘贴所有代码或长日志。

**下一步**：本任务所有验收通过后由用户提交 Git，再按 `14_TASK_TRACKER.md` 进入下一条已满足依赖的任务。
