# J07 — Lost Sight、Search 与恢复领地活动

**前置任务：** J06 PASS。前置任务未通过人工验收时，不执行本任务。

## 本轮只读取
- `AGENTS.md`（如存在）
- `docs/level01/jaguar_ai/13_HANDOFF_TEMPLATE.md` 对应的当前交接内容
- `docs/level01/jaguar_ai/12_TASK_TRACKER.md`
- 当前提示词
- 以下规格：`01_JAGUAR_AI_GDD.md`、`04_STATE_MACHINE_SPEC.md`、`05_PERCEPTION_AND_EVENTS.md`
- 只打开实际相关的 Godot 场景/脚本；不要全仓库扫描，不要重新读取整个 PDF。

## 变更边界
- 只修改当前任务直接涉及的 Jaguar 专属脚本、Resource、测试场景和必要接口。
- 不修改已验收灰盒构图、地形尺寸、相机、母体移动、MediaPipe、DualSense 底层、弱敌 AI。
- 除非本任务明确要求，不修改主场景；确需挂接节点时只改指定子树，并报告每个变更。
- 不顺带实现后续任务，不下载新插件，不引入行为树/GOAP 等大型框架。
- 优先复用现有 Navigation、Perception、Noise、Combat、InputGateway 和反馈接口；若接口不存在，先在 handoff 说明最小新增方案。

## 目标与具体实施步骤
实现目标丢失后的 SEARCH。必须冻结 last_known_position，禁止继续读取母体实时位置。

流程：
1. 连续约 0.6 秒失去有效视觉后触发 LOST_SIGHT。
2. 保存最后一次真实视觉确认位置与时间。
3. 进入 MOVE_TO_LAST_KNOWN，沿可达路径前往该位置。
4. 到达后选择 2–3 个可达搜索点：遮挡边缘、附近观察锚点、可能出口；不要随机选不可达位置。
5. 搜索初始总时长约 14 秒，可调范围 10–18 秒。
6. 搜索中重新视觉确认母体→CH​ASE；新声音→更新调查目标/搜索优先级，但不直接确认母体。
7. 搜索点之间有停顿、观察和方向检查，不要像巡逻一样连续绕圈。
8. 搜索时间结束且无新线索，降低警觉并回到 Territory Routine。
9. 记录 search_end_reason：TIMEOUT / NEW_TARGET / KILLED / ENCOUNTER_BYPASSED。
10. 让搜索失败后回到自主领地目标选择，不固定返回某一个 waypoint。

## 验收条件
1. 母体被看见后进入追击，躲到遮挡后，Jaguar 前往最后看见位置。
2. Jaguar 不跟随母体实时移动。
3. 搜索 2–3 个合理位置后结束。
4. 搜索时重新看见母体会重新追击。
5. 搜索结束后恢复日常巡逻，不停在原地或循环同一搜索点。

## 完成后必须交付
1. 实际修改 Godot 项目文件，不只输出伪代码。
2. 列出新增/修改文件、接口、Inspector 参数。
3. 能执行的自动检查要给出准确命令和结果；不能执行写 `UNVERIFIED`。
4. 上述人工测试统一标为 `WAITING_TEST`，不能代替用户写 PASS。
5. 更新 `docs/level01/jaguar_ai/12_TASK_TRACKER.md` 和 handoff。
6. 给用户 3–6 步最短 Godot F5 验收流程。
7. 不自动 Git commit，不提前实现后续任务。

**下一任务：** J08 — Splash Escape。只有用户人工验收 PASS 后才进入下一项。
