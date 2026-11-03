# S01 — 为已有灰盒添加 A–G 语义区域

**前置任务**：T00。如果依赖未通过验收，不执行本任务。

**本轮只读（按需）**：`AGENTS.md`（如存在）、`docs/level01/24_HANDOFF.md`、`docs/level01/25_PROJECT_MAPPING.md`，以及：`docs/level01/03_SPACE_BLUEPRINT.md`, `docs/level01/10_TECH_ARCHITECTURE.md`, `docs/level01/22_SCENE_OWNERSHIP.md`。随后只读实际涉及的 Godot 场景/脚本，**不要全仓库扫描**。

**变更边界**：只新增必要区域节点/独立脚本，改主场景时只改 GameplayZones 相关子树。当前只开发关卡玩法，保持原 MediaPipe/DualSense 驱动、既有键盘回退路径与原场景视觉。

## 直接交给 Agent 的开发要求

你是本项目 Coding Agent。先基于现有项目审计和路径映射复用已完成的功能，**不要重建用户已经完成的灰盒**。请实际修改 Godot 项目，而不是仅给伪代码。按以下顺序实现：

1. 按照 T00 的真实场景映射，为 A 巢穴、B 暗渠、C 开阔水道、D 沉木、E 泥岸、F 岩岸、G 庇护添加 Area3D 与 CollisionShape3D；不要移动现有地图。
2. 建立稳定的 zone_id/语义进入与退出事件，避免每帧重复触发；为区域可视化提供可选 debug 表示。
3. 将区域尺寸/触发物体 mask 暴露 Inspector；测试母体与非母体进入时事件不会混淆。
4. 如果现有区域已经存在则复用，不要求重复建一套节点。

## 开发完成后，你要怎样在 Godot 验收

1. 母体依次进入 A/B/C/D/G，F1 中的 current_zone 正确变化。
2. 停在两个 Area3D 重叠边界不出现事件无限刷屏。
3. 现有场景构图、相机、灯光和母体初始位置没改变。

## 本任务完成条件与交付格式

- Godot 项目能打开，相关场景能 F5 启动。能运行 CLI 时执行 headless import 和相关最小场景/脚本检查，准确报告命令与结果；无法执行写 `UNVERIFIED`。
- 对每个上述手动验收项标 `WAITING_FOR_USER_TEST`，**不能在未亲自操作用户硬件时写 PASS**。
- 检查并运行 `docs/level01/13_REGRESSION.md` 中本阶段适用的最小回归项；不改变原有灰盒构图。
- 汇报变更文件、风险点、最短的 3–6 步手测；更新 `docs/level01/24_HANDOFF.md` 和 `14_TASK_TRACKER.md`。没有通过人工验收前，任务状态应是 `IN_PROGRESS/WAITING_TEST`，不擅自写 PASS。
- 不自动 commit/push、不静默下载依赖、不顺带实现后续 ID；回复简洁，不粘贴所有代码或长日志。

**下一步**：本任务所有验收通过后由用户提交 Git，再按 `14_TASK_TRACKER.md` 进入下一条已满足依赖的任务。
