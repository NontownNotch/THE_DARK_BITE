# T00 — 现有灰盒与代码审计

**前置任务**：无。如果依赖未通过验收，不执行本任务。

**本轮只读（按需）**：`AGENTS.md`（如存在）、`docs/level01/24_HANDOFF.md`、`docs/level01/25_PROJECT_MAPPING.md`，以及：`docs/level01/00_INDEX.md`, `docs/level01/10_TECH_ARCHITECTURE.md`, `docs/level01/22_SCENE_OWNERSHIP.md`, `docs/level01/25_PROJECT_MAPPING.md`。随后只读实际涉及的 Godot 场景/脚本，**不要全仓库扫描**。

**变更边界**：只允许更新 25_PROJECT_MAPPING、24_HANDOFF、14_TASK_TRACKER；不修改现有 scene/script。当前只开发关卡玩法，保持原 MediaPipe/DualSense 驱动、既有键盘回退路径与原场景视觉。

## 直接交给 Agent 的开发要求

你是本项目 Coding Agent。先基于现有项目审计和路径映射复用已完成的功能，**不要重建用户已经完成的灰盒**。本任务仅审计并填写真实路径映射，不得修改或重建 Godot 场景/脚本。按以下顺序执行：

1. 找到 F5 主场景、玩家/幼体/敌人/地形/相机节点，记录真实 NodePath 和文件路径，不建立平行第二套场景。
2. 确认现有 InputGateway、母体控制、反馈脚本是否存在；对照任务矩阵逐项标记 REUSE/MODIFY/NEW。
3. 读取最小必要脚本判断当前键盘移动、碰撞、AI、关卡事件哪些已可用。不要遍历纹理/模型或重读 PDF。
4. 生成 25_PROJECT_MAPPING.md 的真实映射、接入风险与下一任务最小建议；不得直接开始 S01。

## 开发完成后，你要怎样在 Godot 验收

1. 打开项目 F5，当前灰盒与运行入口没变化。
2. 打开 PROJECT_MAPPING，确认玩家/相机/地形/输入文件准确对应现有工程。
3. 确认 Agent 没有删除、重命名或重建你的灰盒场景。

## 本任务完成条件与交付格式

- 确认现有 Godot 项目可按原状打开，现有主场景 F5 不回退。能运行 CLI 时执行 headless import 和相关最小场景/脚本检查，准确报告命令与结果；无法执行写 `UNVERIFIED`。
- 对每个上述手动验收项标 `WAITING_FOR_USER_TEST`，**不能在未亲自操作用户硬件时写 PASS**。
- 检查并运行 `docs/level01/13_REGRESSION.md` 中本阶段适用的最小回归项；不改变原有灰盒构图。
- 汇报变更文件、风险点、最短的 3–6 步手测；更新 `docs/level01/24_HANDOFF.md` 和 `14_TASK_TRACKER.md`。没有通过人工验收前，任务状态应是 `IN_PROGRESS/WAITING_TEST`，不擅自写 PASS。
- 不自动 commit/push、不静默下载依赖、不顺带实现后续 ID；回复简洁，不粘贴所有代码或长日志。

**下一步**：本任务所有验收通过后由用户提交 Git，再按 `14_TASK_TRACKER.md` 进入下一条已满足依赖的任务。
