# S03 — 隐蔽区域、开放区风险与遮挡

**前置任务**：S02。如果依赖未通过验收，不执行本任务。

**本轮只读（按需）**：`AGENTS.md`（如存在）、`docs/level01/24_HANDOFF.md`、`docs/level01/25_PROJECT_MAPPING.md`，以及：`docs/level01/03_SPACE_BLUEPRINT.md`, `docs/level01/05_PERCEPTION.md`, `docs/level01/21_GAMEPLAY_DEBUG_SPEC.md`。随后只读实际涉及的 Godot 场景/脚本，**不要全仓库扫描**。

**变更边界**：只新增 CoverZone/ExposureZone 和可调参数、必要遮挡碰撞层。当前只开发关卡玩法，保持原 MediaPipe/DualSense 驱动、既有键盘回退路径与原场景视觉。

## 直接交给 Agent 的开发要求

你是本项目 Coding Agent。先基于现有项目审计和路径映射复用已完成的功能，**不要重建用户已经完成的灰盒**。请实际修改 Godot 项目，而不是仅给伪代码。按以下顺序实现：

1. 为 B/G/D 的实际遮挡和 C 的暴露设置环境数据（cover_multiplier、noise_multiplier），不要简单用区域入场实现绝对隐身。
2. 确保根系/沉木实际属于视线遮挡层，测试多方向遮挡；对 C 强调开阔和高速水声风险。
3. 提供只读查询 `get_exposure_at(position)` 或等价接口给后续 Perception 使用；不要提前实现 EnemyAI。
4. F3 在调试模式可看区域/遮挡层；已完成视觉材质和镜头不能被无故改动。

## 开发完成后，你要怎样在 Godot 验收

1. F3 能区分隐蔽与开放区域；离开区域后数值恢复。
2. 根系实际能遮挡射线；没有遮挡的区域不会变绝对隐身。
3. 用户手工编辑的场景 Transform 没丢。

## 本任务完成条件与交付格式

- Godot 项目能打开，相关场景能 F5 启动。能运行 CLI 时执行 headless import 和相关最小场景/脚本检查，准确报告命令与结果；无法执行写 `UNVERIFIED`。
- 对每个上述手动验收项标 `WAITING_FOR_USER_TEST`，**不能在未亲自操作用户硬件时写 PASS**。
- 检查并运行 `docs/level01/13_REGRESSION.md` 中本阶段适用的最小回归项；不改变原有灰盒构图。
- 汇报变更文件、风险点、最短的 3–6 步手测；更新 `docs/level01/24_HANDOFF.md` 和 `14_TASK_TRACKER.md`。没有通过人工验收前，任务状态应是 `IN_PROGRESS/WAITING_TEST`，不擅自写 PASS。
- 不自动 commit/push、不静默下载依赖、不顺带实现后续 ID；回复简洁，不粘贴所有代码或长日志。

**下一步**：本任务所有验收通过后由用户提交 Git，再按 `14_TASK_TRACKER.md` 进入下一条已满足依赖的任务。
