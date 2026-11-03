# F02 — 教学、幼体警报和路线选择

**前置任务**：F01,S03。如果依赖未通过验收，不执行本任务。

**本轮只读（按需）**：`AGENTS.md`（如存在）、`docs/level01/24_HANDOFF.md`、`docs/level01/25_PROJECT_MAPPING.md`，以及：`docs/level01/02_LEVEL_GDD.md`, `docs/level01/04_LEVEL_FLOW.md`, `docs/level01/03_SPACE_BLUEPRINT.md`。随后只读实际涉及的 Godot 场景/脚本，**不要全仓库扫描**。

**变更边界**：只改教程/幼体警报/目标 UI/关卡阶段；不写敌人搜索 AI。当前只开发关卡玩法，保持原 MediaPipe/DualSense 驱动、既有键盘回退路径与原场景视觉。

## 直接交给 Agent 的开发要求

你是本项目 Coding Agent。先基于现有项目审计和路径映射复用已完成的功能，**不要重建用户已经完成的灰盒**。请实际修改 Godot 项目，而不是仅给伪代码。按以下顺序实现：

1. 让母体从巢穴出发完成 W/S/A/D/攻击提示（在没有完整攻击前可用占位事件），教学允许跳过。
2. 建立弱敌接近 NestOuterZone 时触发一次 offspring_warning 和 WARNING 目标提示；如 E02 弱敌 AI 尚未实现，先通过开发测试事件模拟，E02 完成时再接真实敌人信号，不要提前重做弱敌。
3. 玩家从 B 或 C 接近 D/E 时更新目标，但不把某条路线当硬性门槛。
4. 幼体警报/目标可被 FeedbackManager 消费为语义事件，当前只需已有声音/画面占位。

## 开发完成后，你要怎样在 Godot 验收

1. 开局教学可以完成或跳过；不会永久困在 LEARN。
2. 幼体警报只触发一次合理事件，UI 指出威胁。
3. 分别走 B/C 都能得到一致阶段推进而不强制唯一路线。

## 本任务完成条件与交付格式

- Godot 项目能打开，相关场景能 F5 启动。能运行 CLI 时执行 headless import 和相关最小场景/脚本检查，准确报告命令与结果；无法执行写 `UNVERIFIED`。
- 对每个上述手动验收项标 `WAITING_FOR_USER_TEST`，**不能在未亲自操作用户硬件时写 PASS**。
- 检查并运行 `docs/level01/13_REGRESSION.md` 中本阶段适用的最小回归项；不改变原有灰盒构图。
- 汇报变更文件、风险点、最短的 3–6 步手测；更新 `docs/level01/24_HANDOFF.md` 和 `14_TASK_TRACKER.md`。没有通过人工验收前，任务状态应是 `IN_PROGRESS/WAITING_TEST`，不擅自写 PASS。
- 不自动 commit/push、不静默下载依赖、不顺带实现后续 ID；回复简洁，不粘贴所有代码或长日志。

**下一步**：本任务所有验收通过后由用户提交 Git，再按 `14_TASK_TRACKER.md` 进入下一条已满足依赖的任务。
