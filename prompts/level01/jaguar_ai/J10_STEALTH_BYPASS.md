# J10 — 不击杀美洲豹的潜行绕过路线

**前置任务：** J07 PASS，J09 PASS。前置任务未通过人工验收时，不执行本任务。

## 本轮只读取
- `AGENTS.md`（如存在）
- `docs/level01/jaguar_ai/13_HANDOFF_TEMPLATE.md` 对应的当前交接内容
- `docs/level01/jaguar_ai/12_TASK_TRACKER.md`
- 当前提示词
- 以下规格：`01_JAGUAR_AI_GDD.md`、`06_STEALTH_AND_COMBAT_SPEC.md`、`07_INTEGRATION_CONTRACTS.md`、`10_ACCEPTANCE_TESTS.md`
- 只打开实际相关的 Godot 场景/脚本；不要全仓库扫描，不要重新读取整个 PDF。

## 变更边界
- 只修改当前任务直接涉及的 Jaguar 专属脚本、Resource、测试场景和必要接口。
- 不修改已验收灰盒构图、地形尺寸、相机、母体移动、MediaPipe、DualSense 底层、弱敌 AI。
- 除非本任务明确要求，不修改主场景；确需挂接节点时只改指定子树，并报告每个变更。
- 不顺带实现后续任务，不下载新插件，不引入行为树/GOAP 等大型框架。
- 优先复用现有 Navigation、Perception、Noise、Combat、InputGateway 和反馈接口；若接口不存在，先在 handoff 说明最小新增方案。

## 目标与具体实施步骤
实现不击杀 Jaguar 也能完成强敌遭遇的流程。先审计当前地图是否已有通路/目标触发区；如没有，只添加最小的语义触发器，不重建灰盒。

绕过成功条件建议：
1. 母体通过配置的绕行/安全触发区域，或到达下一流程目标。
2. 离开 Jaguar 活动范围时，Jaguar 不处于已确认母体的持续 CHASE/ATTACK 状态。
3. Jaguar 可以仍然存活并继续巡逻/搜索。
4. 发送 `strong_encounter_bypassed` 一次。
5. 与 `jaguar_killed` 分开记录；LevelDirector 只需两者任一满足遭遇推进条件。
6. 绕过不要求 Jaguar 死亡，也不要求玩家把它引离地图。
7. 如果 Jaguar 仍在近距离追击，不可错误判定已绕过。
8. 不要把躲过一次攻击就自动算作绕过；必须真正离开遭遇区域/抵达流程目标。

## 验收条件
1. 玩家不攻击、不杀 Jaguar，利用现有路径绕过后可以推进。
2. Jaguar 仍存活并恢复领地行为。
3. 玩家仍处于 Jaguar 追击范围时不会提前触发。
4. 击杀路线仍可正常推进。
5. 两种结果在 Debug/LevelDirector 中有明确不同标记。

## 完成后必须交付
1. 实际修改 Godot 项目文件，不只输出伪代码。
2. 列出新增/修改文件、接口、Inspector 参数。
3. 能执行的自动检查要给出准确命令和结果；不能执行写 `UNVERIFIED`。
4. 上述人工测试统一标为 `WAITING_TEST`，不能代替用户写 PASS。
5. 更新 `docs/level01/jaguar_ai/12_TASK_TRACKER.md` 和 handoff。
6. 给用户 3–6 步最短 Godot F5 验收流程。
7. 不自动 Git commit，不提前实现后续任务。

**下一任务：** J11 — 关卡导演、守护机制与反馈整合。只有用户人工验收 PASS 后才进入下一项。
