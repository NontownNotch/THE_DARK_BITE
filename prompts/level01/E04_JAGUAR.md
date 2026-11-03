# E04 — 强敌侦查、搜索、追击与脱离

**前置任务**：E01,S04,F03。如果依赖未通过验收，不执行本任务。

**本轮只读（按需）**：`AGENTS.md`（如存在）、`docs/level01/24_HANDOFF.md`、`docs/level01/25_PROJECT_MAPPING.md`，以及：`docs/level01/06_ENEMY_DESIGN.md`, `docs/level01/05_PERCEPTION.md`, `docs/level01/07_ATTACK_AND_STEALTH.md`。随后只读实际涉及的 Godot 场景/脚本，**不要全仓库扫描**。

**变更边界**：只改强敌行为/路径与少量关卡事件，禁止加入无限刷怪。当前只开发关卡玩法，保持原 MediaPipe/DualSense 驱动、既有键盘回退路径与原场景视觉。

## 直接交给 Agent 的开发要求

你是本项目 Coding Agent。先基于现有项目审计和路径映射复用已完成的功能，**不要重建用户已经完成的灰盒**。请实际修改 Godot 项目，而不是仅给伪代码。按以下顺序实现：

1. Jaguar 从 F 行为点出发；受到弱敌攻击/高速水声或阶段介绍信号后转 NOTICE/INVESTIGATE。
2. 用共享感知组件实现调查→确认母体→追击→失去视线→搜索最后已知点→检查 2–3 点→返回 F。
3. 设置活动边界、搜索时间/终止条件、攻击冷却、母体逃生窗口；不允许实时追踪不可见玩家。
4. LevelDirector 只接收 strong_encounter_cleared，玩家完全没被发现但经过此阶段也应能结束，不需击杀。

## 开发完成后，你要怎样在 Godot 验收

1. 让美洲豹调查一次水声，观察它先去声源而非直接找玩家。
2. 美洲豹看见玩家后追逐，玩家在 G 断线→它搜索最后出现点→有限时间后放弃。
3. 不被 Jaguar 发现而绕行，也能推进到下一关卡阶段。

## 本任务完成条件与交付格式

- Godot 项目能打开，相关场景能 F5 启动。能运行 CLI 时执行 headless import 和相关最小场景/脚本检查，准确报告命令与结果；无法执行写 `UNVERIFIED`。
- 对每个上述手动验收项标 `WAITING_FOR_USER_TEST`，**不能在未亲自操作用户硬件时写 PASS**。
- 检查并运行 `docs/level01/13_REGRESSION.md` 中本阶段适用的最小回归项；不改变原有灰盒构图。
- 汇报变更文件、风险点、最短的 3–6 步手测；更新 `docs/level01/24_HANDOFF.md` 和 `14_TASK_TRACKER.md`。没有通过人工验收前，任务状态应是 `IN_PROGRESS/WAITING_TEST`，不擅自写 PASS。
- 不自动 commit/push、不静默下载依赖、不顺带实现后续 ID；回复简洁，不粘贴所有代码或长日志。

**下一步**：本任务所有验收通过后由用户提交 Git，再按 `14_TASK_TRACKER.md` 进入下一条已满足依赖的任务。
