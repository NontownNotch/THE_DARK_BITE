# G02 — 过度追击与有限升级

**前置任务**：G01。如果依赖未通过验收，不执行本任务。

**本轮只读（按需）**：`AGENTS.md`（如存在）、`docs/level01/24_HANDOFF.md`、`docs/level01/25_PROJECT_MAPPING.md`，以及：`docs/level01/08_GUARDIANSHIP.md`, `docs/level01/11_BALANCE_PARAMETERS.md`, `docs/level01/06_ENEMY_DESIGN.md`。随后只读实际涉及的 Godot 场景/脚本，**不要全仓库扫描**。

**变更边界**：只改 Guardianship/Threat 管理和强敌现有搜索参数，不生成新生态系统。当前只开发关卡玩法，保持原 MediaPipe/DualSense 驱动、既有键盘回退路径与原场景视觉。

## 直接交给 Agent 的开发要求

你是本项目 Coding Agent。先基于现有项目审计和路径映射复用已完成的功能，**不要重建用户已经完成的灰盒**。请实际修改 Godot 项目，而不是仅给伪代码。按以下顺序实现：

1. 只有目标已真正脱离巢穴危险，玩家持续缩短与其距离/继续攻击才增加 ExcessivePursuit，正常返回路过不算。
2. 达到 40/70 阈值分别触发最多两次有预兆的风险升级：例如延长 Jaguar 搜索、增加其对 D 的巡逻，而不是无限刷怪。
3. 当玩家停止追击、威胁消退时让压力缓和，不瞬间清零；在 F1 显示触发来源和次数。
4. 测试重试或载入检查点后升级次数重置到快照，避免重新载入立即连升两级。

## 开发完成后，你要怎样在 Godot 验收

1. 泰加蜥撤离后原地等待不增加 pursuit，继续追则增加。
2. 超追杀触发有可感知事件，但不会无限刷新敌人。
3. 正常回巢路过目标不被误判追杀。

## 本任务完成条件与交付格式

- Godot 项目能打开，相关场景能 F5 启动。能运行 CLI 时执行 headless import 和相关最小场景/脚本检查，准确报告命令与结果；无法执行写 `UNVERIFIED`。
- 对每个上述手动验收项标 `WAITING_FOR_USER_TEST`，**不能在未亲自操作用户硬件时写 PASS**。
- 检查并运行 `docs/level01/13_REGRESSION.md` 中本阶段适用的最小回归项；不改变原有灰盒构图。
- 汇报变更文件、风险点、最短的 3–6 步手测；更新 `docs/level01/24_HANDOFF.md` 和 `14_TASK_TRACKER.md`。没有通过人工验收前，任务状态应是 `IN_PROGRESS/WAITING_TEST`，不擅自写 PASS。
- 不自动 commit/push、不静默下载依赖、不顺带实现后续 ID；回复简洁，不粘贴所有代码或长日志。

**下一步**：本任务所有验收通过后由用户提交 Git，再按 `14_TASK_TRACKER.md` 进入下一条已满足依赖的任务。
