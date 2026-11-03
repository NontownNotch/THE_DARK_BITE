# S04 — 返航与敌人可达路径

**前置任务**：S02。如果依赖未通过验收，不执行本任务。

**本轮只读（按需）**：`AGENTS.md`（如存在）、`docs/level01/24_HANDOFF.md`、`docs/level01/25_PROJECT_MAPPING.md`，以及：`docs/level01/03_SPACE_BLUEPRINT.md`, `docs/level01/08_GUARDIANSHIP.md`, `docs/level01/10_TECH_ARCHITECTURE.md`。随后只读实际涉及的 Godot 场景/脚本，**不要全仓库扫描**。

**变更边界**：只添加 waypoint/导航适配接口和调试路径，不重写母体完整 AI。当前只开发关卡玩法，保持原 MediaPipe/DualSense 驱动、既有键盘回退路径与原场景视觉。

## 直接交给 Agent 的开发要求

你是本项目 Coding Agent。先基于现有项目审计和路径映射复用已完成的功能，**不要重建用户已经完成的灰盒**。请实际修改 Godot 项目，而不是仅给伪代码。按以下顺序实现：

1. 根据现有障碍建立从 D/E/F/G 回 A 的至少两组备用路径/导航目标，并为 Jaguar 从 F→D→F 设计可达巡逻/搜索点。
2. 若现有 NavigationRegion3D/Agent 可用则复用；否则用路径点分段移动，禁止直接直线穿过根系。
3. 提供 `request_path(from,to,role)` / `path_reachable` 等小接口，无法到达时返回可解释失败，不瞬移。
4. 在 F3 debug 可见目标路点和可达性；地图尺度以当前项目为准。

## 开发完成后，你要怎样在 Godot 验收

1. 从 D、E、G 分别模拟返回 A 的路径，路线绕过碰撞。
2. Jaguar F→D 及 D→F 的建议路线可达。
3. 拔除某一段连接后能收到 path_unreachable，不能卡成无限循环。

## 本任务完成条件与交付格式

- Godot 项目能打开，相关场景能 F5 启动。能运行 CLI 时执行 headless import 和相关最小场景/脚本检查，准确报告命令与结果；无法执行写 `UNVERIFIED`。
- 对每个上述手动验收项标 `WAITING_FOR_USER_TEST`，**不能在未亲自操作用户硬件时写 PASS**。
- 检查并运行 `docs/level01/13_REGRESSION.md` 中本阶段适用的最小回归项；不改变原有灰盒构图。
- 汇报变更文件、风险点、最短的 3–6 步手测；更新 `docs/level01/24_HANDOFF.md` 和 `14_TASK_TRACKER.md`。没有通过人工验收前，任务状态应是 `IN_PROGRESS/WAITING_TEST`，不擅自写 PASS。
- 不自动 commit/push、不静默下载依赖、不顺带实现后续 ID；回复简洁，不粘贴所有代码或长日志。

**下一步**：本任务所有验收通过后由用户提交 Git，再按 `14_TASK_TRACKER.md` 进入下一条已满足依赖的任务。
