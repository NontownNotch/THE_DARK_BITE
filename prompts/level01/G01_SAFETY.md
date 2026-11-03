# G01 — 幼体安全与 ThreatManager 聚合

**前置任务**：F03,E04。如果依赖未通过验收，不执行本任务。

**本轮只读（按需）**：`AGENTS.md`（如存在）、`docs/level01/24_HANDOFF.md`、`docs/level01/25_PROJECT_MAPPING.md`，以及：`docs/level01/08_GUARDIANSHIP.md`, `docs/level01/06_ENEMY_DESIGN.md`, `docs/level01/10_TECH_ARCHITECTURE.md`。随后只读实际涉及的 Godot 场景/脚本，**不要全仓库扫描**。

**变更边界**：只引入幼体安全/危险聚合，敌人只能发语义事件；不直接写 RETURN。当前只开发关卡玩法，保持原 MediaPipe/DualSense 驱动、既有键盘回退路径与原场景视觉。

## 直接交给 Agent 的开发要求

你是本项目 Coding Agent。先基于现有项目审计和路径映射复用已完成的功能，**不要重建用户已经完成的灰盒**。请实际修改 Godot 项目，而不是仅给伪代码。按以下顺序实现：

1. 定义幼体当前安全、只在真实近身攻击/直接危险事件触发一次扣除，强制冷却避免每帧损失。
2. 区分 immediate_nest_danger、mother_under_immediate_chase 与 threat_pressure；压力由当前敌状态聚合并平滑，不在每帧无限累积。
3. 通过模拟敌人状态测试：弱敌退出后压力下降，强敌搜查母体时巢穴不一定立即危险。
4. 暴露 Inspector 参数并在 F1 显示安全值和威胁原因，不做复杂 HUD 皮肤。

## 开发完成后，你要怎样在 Godot 验收

1. 弱敌仅靠近幼体外围时能警报，但不会瞬间扣 3 格。
2. 直接攻击幼体只扣一次且有冷却。
3. 弱敌离开后 pressure 下降；Jaguar 搜查母体不等于幼体被打。

## 本任务完成条件与交付格式

- Godot 项目能打开，相关场景能 F5 启动。能运行 CLI 时执行 headless import 和相关最小场景/脚本检查，准确报告命令与结果；无法执行写 `UNVERIFIED`。
- 对每个上述手动验收项标 `WAITING_FOR_USER_TEST`，**不能在未亲自操作用户硬件时写 PASS**。
- 检查并运行 `docs/level01/13_REGRESSION.md` 中本阶段适用的最小回归项；不改变原有灰盒构图。
- 汇报变更文件、风险点、最短的 3–6 步手测；更新 `docs/level01/24_HANDOFF.md` 和 `14_TASK_TRACKER.md`。没有通过人工验收前，任务状态应是 `IN_PROGRESS/WAITING_TEST`，不擅自写 PASS。
- 不自动 commit/push、不静默下载依赖、不顺带实现后续 ID；回复简洁，不粘贴所有代码或长日志。

**下一步**：本任务所有验收通过后由用户提交 Git，再按 `14_TASK_TRACKER.md` 进入下一条已满足依赖的任务。
