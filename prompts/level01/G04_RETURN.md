# G04 — 母体自主回归、拒绝追击和可达性

**前置任务**：G01,S04,G03。如果依赖未通过验收，不执行本任务。

**本轮只读（按需）**：`AGENTS.md`（如存在）、`docs/level01/24_HANDOFF.md`、`docs/level01/25_PROJECT_MAPPING.md`，以及：`docs/level01/08_GUARDIANSHIP.md`, `docs/level01/03_SPACE_BLUEPRINT.md`, `docs/level01/09_DIRECTOR_AND_OUTCOMES.md`。随后只读实际涉及的 Godot 场景/脚本，**不要全仓库扫描**。

**变更边界**：只改母体决策/RETURN 状态、触发事件，不改硬件 InputGateway。当前只开发关卡玩法，保持原 MediaPipe/DualSense 驱动、既有键盘回退路径与原场景视觉。

## 直接交给 Agent 的开发要求

你是本项目 Coding Agent。先基于现有项目审计和路径映射复用已完成的功能，**不要重建用户已经完成的灰盒**。请实际修改 Godot 项目，而不是仅给伪代码。按以下顺序实现：

1. 实现 RETURN_PENDING→RETURNING→ARRIVED；条件是没有幼体直接威胁、没有母体紧追、压力连续低于阈值、距离超过门槛。
2. 先减速、转身、关注幼体，再沿经 S04 验证的安全路径回家；RETURNING 期间忽略新的整体追击方向意向。
3. 支持新直接危险触发中断/处理/继续 RETURN，使用滞回阈值避免状态抖动；若已在巢中可直接完成。
4. F1 明确显示 return_reason、route_reachable、ignored_direction；无法到达时走备用可达路径并提示，不用 teleport。

## 开发完成后，你要怎样在 Godot 验收

1. 威胁低且远离幼体继续按追击方向，母体渐进转身并返回。
2. 美洲豹近距离追逐时不强制转身暴露给强敌。
3. 连续玩三次，没有 RETURN 反复进出/穿墙/卡在终点。

## 本任务完成条件与交付格式

- Godot 项目能打开，相关场景能 F5 启动。能运行 CLI 时执行 headless import 和相关最小场景/脚本检查，准确报告命令与结果；无法执行写 `UNVERIFIED`。
- 对每个上述手动验收项标 `WAITING_FOR_USER_TEST`，**不能在未亲自操作用户硬件时写 PASS**。
- 检查并运行 `docs/level01/13_REGRESSION.md` 中本阶段适用的最小回归项；不改变原有灰盒构图。
- 汇报变更文件、风险点、最短的 3–6 步手测；更新 `docs/level01/24_HANDOFF.md` 和 `14_TASK_TRACKER.md`。没有通过人工验收前，任务状态应是 `IN_PROGRESS/WAITING_TEST`，不擅自写 PASS。
- 不自动 commit/push、不静默下载依赖、不顺带实现后续 ID；回复简洁，不粘贴所有代码或长日志。

**下一步**：本任务所有验收通过后由用户提交 Git，再按 `14_TASK_TRACKER.md` 进入下一条已满足依赖的任务。
