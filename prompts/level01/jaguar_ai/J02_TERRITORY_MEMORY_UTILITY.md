# J02 — Territory Memory 与 Utility Goal Selector

**前置任务：** J01 PASS。前置任务未通过人工验收时，不执行本任务。

## 本轮只读取
- `AGENTS.md`（如存在）
- `docs/level01/jaguar_ai/13_HANDOFF_TEMPLATE.md` 对应的当前交接内容
- `docs/level01/jaguar_ai/12_TASK_TRACKER.md`
- 当前提示词
- 以下规格：`01_JAGUAR_AI_GDD.md`、`02_TERRITORY_MAP_SPEC.md`、`03_AI_ARCHITECTURE.md`、`08_BALANCE_PARAMETERS.md`
- 只打开实际相关的 Godot 场景/脚本；不要全仓库扫描，不要重新读取整个 PDF。

## 变更边界
- 只修改当前任务直接涉及的 Jaguar 专属脚本、Resource、测试场景和必要接口。
- 不修改已验收灰盒构图、地形尺寸、相机、母体移动、MediaPipe、DualSense 底层、弱敌 AI。
- 除非本任务明确要求，不修改主场景；确需挂接节点时只改指定子树，并报告每个变更。
- 不顺带实现后续任务，不下载新插件，不引入行为树/GOAP 等大型框架。
- 优先复用现有 Navigation、Perception、Noise、Combat、InputGateway 和反馈接口；若接口不存在，先在 handoff 说明最小新增方案。

## 目标与具体实施步骤
建立区域记忆和动态目标选择，替代固定/纯随机 waypoint 循环。

每个区域记录 last_visited_time、staleness、recent_visit_penalty、visit_count、current_interest。陈旧度随未访问时间增加；访问后重置。事件兴趣随时间衰减。

区域评分：
score = 0.30*habitat_suitability + 0.25*staleness + 0.20*stimulus_interest + 0.15*observation_value - 0.10*path_cost - recent_visit_penalty - nest_avoidance_penalty。
所有输入归一化到 0–1；权重与扣分必须可在 Inspector/Resource 调整。

目标选择：
1. 排除不可达区、当前区域、刚离开的区域。
2. 计算可达候选区域分数。
3. 从得分靠前的 2–3 个候选中按权重选择，不完全随机。
4. 加入目标滞回，避免分数微小变化导致目标反复切换。
5. 无合适目标时留在当前位置执行观察/休息，不要随机乱走。
6. 每 1–2 秒或行为结束时重算，不要每帧重算。
7. Debug 显示候选分数、排除原因、当前目标和区域陈旧度。

## 验收条件
1. 连续运行三次，巡逻路线不完全相同。
2. 不会在两个近点之间无限来回。
3. 刚访问区域短期优先级降低；久未访问区域陈旧度提高。
4. 不可达区不会被选中。
5. 没有目标时会停留执行可读行为，不会无目的乱逛。
6. 不改动导航和场景视觉。

## 完成后必须交付
1. 实际修改 Godot 项目文件，不只输出伪代码。
2. 列出新增/修改文件、接口、Inspector 参数。
3. 能执行的自动检查要给出准确命令和结果；不能执行写 `UNVERIFIED`。
4. 上述人工测试统一标为 `WAITING_TEST`，不能代替用户写 PASS。
5. 更新 `docs/level01/jaguar_ai/12_TASK_TRACKER.md` 和 handoff。
6. 给用户 3–6 步最短 Godot F5 验收流程。
7. 不自动 Git commit，不提前实现后续任务。

**下一任务：** J03 — 日常生态行为。只有用户人工验收 PASS 后才进入下一项。
