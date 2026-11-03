# I01 — 主流程贯通、检查点、胜败与重试

**前置任务**：F03,E04,G04。如果依赖未通过验收，不执行本任务。

**本轮只读（按需）**：`AGENTS.md`（如存在）、`docs/level01/24_HANDOFF.md`、`docs/level01/25_PROJECT_MAPPING.md`，以及：`docs/level01/04_LEVEL_FLOW.md`, `docs/level01/09_DIRECTOR_AND_OUTCOMES.md`, `docs/level01/12_ACCEPTANCE_TESTS.md`。随后只读实际涉及的 Godot 场景/脚本，**不要全仓库扫描**。

**变更边界**：只改 Director/Checkpoint/UI 与必要事件连接，不新增敌人种类。当前只开发关卡玩法，保持原 MediaPipe/DualSense 驱动、既有键盘回退路径与原场景视觉。

## 直接交给 Agent 的开发要求

你是本项目 Coding Agent。先基于现有项目审计和路径映射复用已完成的功能，**不要重建用户已经完成的灰盒**。请实际修改 Godot 项目，而不是仅给伪代码。按以下顺序实现：

1. 把 START→警报→弱敌驱离→搜索与脱离→压力下降→RETURN/主动回巢→COMPLETE 串成完整可玩流程；所有门槛来自事件状态而非必杀某敌。
2. 实现幼体安全 0/母体失去行动能力的 FAILED；结算有“重开”和“检查点恢复”，在 pause 状态 UI 仍能点击。
3. CP0 初始/CP1 强敌前重置敌人位置/状态/当前目标/压力/输入锁/音效，避免重复连接 signal。
4. 输出结局指标：幼体剩余安全、是否过度追逐、是否非杀伤驱离、是否自主回巢；不要使用击杀数做唯一评分。

## 开发完成后，你要怎样在 Godot 验收

1. 从开场经左路不杀弱敌，避过强敌，返回结算。
2. 从右路攻击弱敌，躲强敌，返回结算；有不同的过程指标。
3. 故意失败后重试并再次完成，不出现双份敌人/重复伤害。

## 本任务完成条件与交付格式

- Godot 项目能打开，相关场景能 F5 启动。能运行 CLI 时执行 headless import 和相关最小场景/脚本检查，准确报告命令与结果；无法执行写 `UNVERIFIED`。
- 对每个上述手动验收项标 `WAITING_FOR_USER_TEST`，**不能在未亲自操作用户硬件时写 PASS**。
- 检查并运行 `docs/level01/13_REGRESSION.md` 中本阶段适用的最小回归项；不改变原有灰盒构图。
- 汇报变更文件、风险点、最短的 3–6 步手测；更新 `docs/level01/24_HANDOFF.md` 和 `14_TASK_TRACKER.md`。没有通过人工验收前，任务状态应是 `IN_PROGRESS/WAITING_TEST`，不擅自写 PASS。
- 不自动 commit/push、不静默下载依赖、不顺带实现后续 ID；回复简洁，不粘贴所有代码或长日志。

**下一步**：本任务所有验收通过后由用户提交 Git，再按 `14_TASK_TRACKER.md` 进入下一条已满足依赖的任务。
