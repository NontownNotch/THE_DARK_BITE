# J05 — Investigate 异常调查系统

**前置任务：** J04 PASS，J02 PASS。前置任务未通过人工验收时，不执行本任务。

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
实现独立 INVESTIGATE 状态，处理尚未确认来源的线索。它与“已确认母体后丢失目标的 SEARCH”必须分开。

流程：
1. 收到 NoiseEvent 后创建 investigation target = event.position。
2. 根据 loudness/confidence/age 计算调查兴趣；旧线索降低优先级。
3. 选择可达路径前往声源位置，接近时减速。
4. 到达后执行 OBSERVE / SCENT_CHECK / WATER_CHECK，检查 2–3 个附近可达观察位置。
5. 新线索可以更新调查目标；视觉确认母体则中断调查进入 Detect/Combat。
6. 无新线索且计时结束，结束调查并回到 Territory Routine。
7. 不允许从声音直接确认母体，不允许追踪实时玩家坐标。
8. 水花事件让 Jaguar 前往水花位置调查，不直接知道母体从哪里逃走。

## 验收条件
1. 在远处触发水声，Jaguar 前往声源位置。
2. 它到达后会停下检查，而不是穿过声源点继续乱走。
3. 线索过期后调查优先级下降。
4. 无发现时恢复常规领地活动。
5. 视觉确认母体时能中断调查并进入高优先级状态。

## 完成后必须交付
1. 实际修改 Godot 项目文件，不只输出伪代码。
2. 列出新增/修改文件、接口、Inspector 参数。
3. 能执行的自动检查要给出准确命令和结果；不能执行写 `UNVERIFIED`。
4. 上述人工测试统一标为 `WAITING_TEST`，不能代替用户写 PASS。
5. 更新 `docs/level01/jaguar_ai/12_TASK_TRACKER.md` 和 handoff。
6. 给用户 3–6 步最短 Godot F5 验收流程。
7. 不自动 Git commit，不提前实现后续任务。

**下一任务：** J06 — 母体确认、潜伏、追击与攻击。只有用户人工验收 PASS 后才进入下一项。
