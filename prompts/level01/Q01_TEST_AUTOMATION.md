# Q01 — 自动冒烟、场景和状态测试

**前置任务**：T00（贯穿全程，建议每个里程碑后运行）。如果依赖未通过验收，不执行本任务。

**本轮只读（按需）**：`AGENTS.md`（如存在）、`docs/level01/24_HANDOFF.md`、`docs/level01/25_PROJECT_MAPPING.md`，以及：`docs/level01/12_ACCEPTANCE_TESTS.md`, `docs/level01/13_REGRESSION.md`, `docs/level01/20_TECH_REFERENCES.md`。随后只读实际涉及的 Godot 场景/脚本，**不要全仓库扫描**。

**变更边界**：优先新增 tests/ 下的最小场景/脚本，不改已有玩法需求。当前只开发关卡玩法，保持原 MediaPipe/DualSense 驱动、既有键盘回退路径与原场景视觉。

## 直接交给 Agent 的开发要求

你是本项目 Coding Agent。先基于现有项目审计和路径映射复用已完成的功能，**不要重建用户已经完成的灰盒**。请实际修改 Godot 项目，而不是仅给伪代码。按以下顺序实现：

1. 建立 headless import + 数帧启动脚本，在机器环境不能运行时清楚说明 UNVERIFIED。
2. 用可控事件驱动/模拟输入验证至少：弱敌逃离推进、强敌失去视线后不跟踪实时坐标、RETURN 不在直接危险时触发、检查点重置状态。
3. 自动测试不依赖摄像头和手柄，使用键盘/模拟敌事件；输出简短 PASS/FAIL 和具体测试 ID。
4. 重复运行不会泄漏资源或修改用户场景；把测试命令写入 docs/level01/24_HANDOFF。

## 开发完成后，你要怎样在 Godot 验收

1. 能看到每个 AUTO_PASS 对应哪项逻辑，而非一个笼统 success。
2. 不连接硬件也能运行测试。
3. F5 实际手动游玩仍正常；不把自动 PASS 当人工 PASS。

## 本任务完成条件与交付格式

- Godot 项目能打开，相关场景能 F5 启动。能运行 CLI 时执行 headless import 和相关最小场景/脚本检查，准确报告命令与结果；无法执行写 `UNVERIFIED`。
- 对每个上述手动验收项标 `WAITING_FOR_USER_TEST`，**不能在未亲自操作用户硬件时写 PASS**。
- 检查并运行 `docs/level01/13_REGRESSION.md` 中本阶段适用的最小回归项；不改变原有灰盒构图。
- 汇报变更文件、风险点、最短的 3–6 步手测；更新 `docs/level01/24_HANDOFF.md` 和 `14_TASK_TRACKER.md`。没有通过人工验收前，任务状态应是 `IN_PROGRESS/WAITING_TEST`，不擅自写 PASS。
- 不自动 commit/push、不静默下载依赖、不顺带实现后续 ID；回复简洁，不粘贴所有代码或长日志。

**下一步**：本任务所有验收通过后由用户提交 Git，再按 `14_TASK_TRACKER.md` 进入下一条已满足依赖的任务。
