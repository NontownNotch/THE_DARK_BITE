# J03 — 日常生态行为与自然移动节奏

**前置任务：** J02 PASS。前置任务未通过人工验收时，不执行本任务。

## 本轮只读取
- `AGENTS.md`（如存在）
- `docs/level01/jaguar_ai/13_HANDOFF_TEMPLATE.md` 对应的当前交接内容
- `docs/level01/jaguar_ai/12_TASK_TRACKER.md`
- 当前提示词
- 以下规格：`01_JAGUAR_AI_GDD.md`、`03_AI_ARCHITECTURE.md`、`08_BALANCE_PARAMETERS.md`
- 只打开实际相关的 Godot 场景/脚本；不要全仓库扫描，不要重新读取整个 PDF。

## 变更边界
- 只修改当前任务直接涉及的 Jaguar 专属脚本、Resource、测试场景和必要接口。
- 不修改已验收灰盒构图、地形尺寸、相机、母体移动、MediaPipe、DualSense 底层、弱敌 AI。
- 除非本任务明确要求，不修改主场景；确需挂接节点时只改指定子树，并报告每个变更。
- 不顺带实现后续任务，不下载新插件，不引入行为树/GOAP 等大型框架。
- 优先复用现有 Navigation、Perception、Noise、Combat、InputGateway 和反馈接口；若接口不存在，先在 handoff 说明最小新增方案。

## 目标与具体实施步骤
在已选定的领地区域中实现行为，不增加新的固定巡逻路线。

实现：
- TRAVEL：沿导航路径移动，按路径转向和距离控制速度。
- REST：在休息锚点停留，偶尔抬头/观察；不要持续原地播放循环动画。
- OBSERVE：在开阔岸边/观察点停留，缓慢转头或检查水面。
- SCENT_CHECK：前往标记锚点，执行嗅闻/检查动作占位。
- WATER_CHECK：在水边观察水面、检查扰动。
- STALK：只有存在具体线索/目标时使用，不作为随机日常移动。

初始动作时长：OBSERVE 3–6 秒、SCENT_CHECK 2–4 秒、WATER_CHECK 4–7 秒、REST 6–12 秒。时间区间导出为参数。抵达区域后先执行区域匹配动作，再重新评估目标。没有动画时使用朝向、停顿、速度变化等简单表现，不要求本任务制作复杂动画。

## 验收条件
1. Jaguar 不再持续走动，也不长时间无原因站死。
2. 到达 F、C、D 等区域后执行对应观察/休息/水域检查。
3. 移动路径连续，不瞬移、不穿障碍。
4. 行为完成后重新选择目标，不进入固定循环。
5. 没有模型动画也能通过位置、朝向、速度和计时验证。

## 完成后必须交付
1. 实际修改 Godot 项目文件，不只输出伪代码。
2. 列出新增/修改文件、接口、Inspector 参数。
3. 能执行的自动检查要给出准确命令和结果；不能执行写 `UNVERIFIED`。
4. 上述人工测试统一标为 `WAITING_TEST`，不能代替用户写 PASS。
5. 更新 `docs/level01/jaguar_ai/12_TASK_TRACKER.md` 和 handoff。
6. 给用户 3–6 步最短 Godot F5 验收流程。
7. 不自动 Git commit，不提前实现后续任务。

**下一任务：** J04 — 感知与事件。只有用户人工验收 PASS 后才进入下一项。
