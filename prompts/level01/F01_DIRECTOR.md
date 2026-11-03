# F01 — LevelDirector、阶段和目标 UI 骨架

**前置任务**：S01。如果依赖未通过验收，不执行本任务。

**本轮只读（按需）**：`AGENTS.md`（如存在）、`docs/level01/24_HANDOFF.md`、`docs/level01/25_PROJECT_MAPPING.md`，以及：`docs/level01/04_LEVEL_FLOW.md`, `docs/level01/09_DIRECTOR_AND_OUTCOMES.md`, `docs/level01/10_TECH_ARCHITECTURE.md`。随后只读实际涉及的 Godot 场景/脚本，**不要全仓库扫描**。

**变更边界**：新增 LevelDirector/ObjectiveUI，不能在母体/敌人脚本塞一份平行 phase。当前只开发关卡玩法，保持原 MediaPipe/DualSense 驱动、既有键盘回退路径与原场景视觉。

## 直接交给 Agent 的开发要求

你是本项目 Coding Agent。先基于现有项目审计和路径映射复用已完成的功能，**不要重建用户已经完成的灰盒**。请实际修改 Godot 项目，而不是仅给伪代码。按以下顺序实现：

1. 建立唯一 phase enum/状态机和 phase_changed/objective_changed 事件；开场、学习、守护、报警的最小状态可运行。
2. 目标 UI 只订阅 Director 状态，不用它自己推进游戏。
3. 给出调试阶段切换入口，但开发快捷操作仅在 debug 构建可见，调用合法的事件/状态初始化函数。
4. 关卡目标/phase 必须可保存/重置；不需要提前生成完整敌人。

## 开发完成后，你要怎样在 Godot 验收

1. 打开 F5 可见开场和当前任务，开始后进入 LEARN/GUARD。
2. F1 显示 phase，目标变更不刷屏。
3. 恢复场景后 phase 清零且不会连两次相同信号。

## 本任务完成条件与交付格式

- Godot 项目能打开，相关场景能 F5 启动。能运行 CLI 时执行 headless import 和相关最小场景/脚本检查，准确报告命令与结果；无法执行写 `UNVERIFIED`。
- 对每个上述手动验收项标 `WAITING_FOR_USER_TEST`，**不能在未亲自操作用户硬件时写 PASS**。
- 检查并运行 `docs/level01/13_REGRESSION.md` 中本阶段适用的最小回归项；不改变原有灰盒构图。
- 汇报变更文件、风险点、最短的 3–6 步手测；更新 `docs/level01/24_HANDOFF.md` 和 `14_TASK_TRACKER.md`。没有通过人工验收前，任务状态应是 `IN_PROGRESS/WAITING_TEST`，不擅自写 PASS。
- 不自动 commit/push、不静默下载依赖、不顺带实现后续 ID；回复简洁，不粘贴所有代码或长日志。

**下一步**：本任务所有验收通过后由用户提交 Git，再按 `14_TASK_TRACKER.md` 进入下一条已满足依赖的任务。
