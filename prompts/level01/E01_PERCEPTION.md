# E01 — 视线、水声和最后已知位置

**前置任务**：S03。如果依赖未通过验收，不执行本任务。

**本轮只读（按需）**：`AGENTS.md`（如存在）、`docs/level01/24_HANDOFF.md`、`docs/level01/25_PROJECT_MAPPING.md`，以及：`docs/level01/05_PERCEPTION.md`, `docs/level01/03_SPACE_BLUEPRINT.md`, `docs/level01/21_GAMEPLAY_DEBUG_SPEC.md`。随后只读实际涉及的 Godot 场景/脚本，**不要全仓库扫描**。

**变更边界**：只新建共用 PerceptionComponent/NoiseEmitter 和独立测试场景/调试 UI；不先改敌人行为。当前只开发关卡玩法，保持原 MediaPipe/DualSense 驱动、既有键盘回退路径与原场景视觉。

## 直接交给 Agent 的开发要求

你是本项目 Coding Agent。先基于现有项目审计和路径映射复用已完成的功能，**不要重建用户已经完成的灰盒**。请实际修改 Godot 项目，而不是仅给伪代码。按以下顺序实现：

1. 实现 FOV+距离+真实遮挡 ray 的可见判断，过滤自身碰撞，使用稳定 collision mask。
2. 按游动速度/攻击事件产生有节流的 NoiseEvent：慢 3m/正常 8m/快 15m 为可调初值。
3. 实现 suspicion 滞回/衰减和 last_seen/last_heard，失去视线后不继续使用母体实时位置。
4. 独立测试一个静止观察者与可移动目标，通过 F1/F3 显示原因、遮挡和数值，不提前引入完整 AI。

## 开发完成后，你要怎样在 Godot 验收

1. 母体站在根系后方、同距离不被看见；走出遮挡逐渐被发现。
2. 高速经过开阔区比慢速更容易引起调查。
3. 离开视线后 last_known 停留原位置，不能跟着移动。

## 本任务完成条件与交付格式

- Godot 项目能打开，相关场景能 F5 启动。能运行 CLI 时执行 headless import 和相关最小场景/脚本检查，准确报告命令与结果；无法执行写 `UNVERIFIED`。
- 对每个上述手动验收项标 `WAITING_FOR_USER_TEST`，**不能在未亲自操作用户硬件时写 PASS**。
- 检查并运行 `docs/level01/13_REGRESSION.md` 中本阶段适用的最小回归项；不改变原有灰盒构图。
- 汇报变更文件、风险点、最短的 3–6 步手测；更新 `docs/level01/24_HANDOFF.md` 和 `14_TASK_TRACKER.md`。没有通过人工验收前，任务状态应是 `IN_PROGRESS/WAITING_TEST`，不擅自写 PASS。
- 不自动 commit/push、不静默下载依赖、不顺带实现后续 ID；回复简洁，不粘贴所有代码或长日志。

**下一步**：本任务所有验收通过后由用户提交 Git，再按 `14_TASK_TRACKER.md` 进入下一条已满足依赖的任务。
