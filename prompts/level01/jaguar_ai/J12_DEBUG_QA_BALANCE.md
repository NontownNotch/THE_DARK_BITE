# J12 — 调试可视化、平衡、回归与完整验收

**前置任务：** J00–J11 全部 PASS。前置任务未通过人工验收时，不执行本任务。

## 本轮只读取
- `AGENTS.md`（如存在）
- `docs/level01/jaguar_ai/13_HANDOFF_TEMPLATE.md` 对应的当前交接内容
- `docs/level01/jaguar_ai/12_TASK_TRACKER.md`
- 当前提示词
- 以下规格：`09_DEBUG_SPEC.md`、`10_ACCEPTANCE_TESTS.md`、`11_REGRESSION_TESTS.md`、`08_BALANCE_PARAMETERS.md`
- 只打开实际相关的 Godot 场景/脚本；不要全仓库扫描，不要重新读取整个 PDF。

## 变更边界
- 只修改当前任务直接涉及的 Jaguar 专属脚本、Resource、测试场景和必要接口。
- 不修改已验收灰盒构图、地形尺寸、相机、母体移动、MediaPipe、DualSense 底层、弱敌 AI。
- 除非本任务明确要求，不修改主场景；确需挂接节点时只改指定子树，并报告每个变更。
- 不顺带实现后续任务，不下载新插件，不引入行为树/GOAP 等大型框架。
- 优先复用现有 Navigation、Perception、Noise、Combat、InputGateway 和反馈接口；若接口不存在，先在 handoff 说明最小新增方案。

## 目标与具体实施步骤
完成 Jaguar AI 的最终调试与平衡，不增加新玩法。

F1 显示：high_level_state、sub_state、intent、current_zone、selected_goal、goal_score、staleness、last_seen、last_heard、last_known、search_target/timer、disoriented/recovery timer、stealth_hit_count、encounter_outcome。

F3 显示：领地区域边界、用途、陈旧度、候选目标评分、导航路径、不可达原因、视觉视锥、遮挡射线、NoiseEvent 声源/范围、LastKnownPosition、SearchTarget、Splash 扇形、伏击有效角度。

平衡：
- 先检查项目单位，再调距离。
- 一次只调整一组参数，记录旧值/新值。
- 确保无干预巡逻不重复短循环。
- 确保调查和搜索能终止。
- 确保玩家有机会逃脱，但不能原地水花无限免疫。
- 确保两次伏击有挑战但不要求像素级操作。
- 确保不杀 Jaguar 可完成遭遇。
- 运行 11_REGRESSION_TESTS 中所有适用项目。
- 至少完成一次绕过通关、一次两次伏击击杀、一次水花逃脱、一次失败重试。
- 不做美术重制，不顺带新增物种。

## 验收条件
1. 完成 10_ACCEPTANCE_TESTS 全部人工项目并记录 PASS/FAIL。
2. 自动检查准确报告 PASS/FAIL/UNVERIFIED。
3. 三次无干预运行路线不完全相同且行为有目的。
4. 无固定短循环、无瞬移、无实时坐标作弊。
5. 两种遭遇完成方式都能通关。
6. 失败重试后 AI 状态完整复位。
7. handoff 和 tracker 记录最终状态、遗留问题和扩展建议。

## 完成后必须交付
1. 实际修改 Godot 项目文件，不只输出伪代码。
2. 列出新增/修改文件、接口、Inspector 参数。
3. 能执行的自动检查要给出准确命令和结果；不能执行写 `UNVERIFIED`。
4. 上述人工测试统一标为 `WAITING_TEST`，不能代替用户写 PASS。
5. 更新 `docs/level01/jaguar_ai/12_TASK_TRACKER.md` 和 handoff。
6. 给用户 3–6 步最短 Godot F5 验收流程。
7. 不自动 Git commit，不提前实现后续任务。

**下一任务：** 完成 Jaguar AI 第一版冻结，后续进入扩展 backlog。只有用户人工验收 PASS 后才进入下一项。
