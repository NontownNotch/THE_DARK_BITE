# J01 — 领地数据、活动区与导航锚点

**前置任务：** J00 PASS。前置任务未通过人工验收时，不执行本任务。

## 本轮只读取
- `AGENTS.md`（如存在）
- `docs/level01/jaguar_ai/13_HANDOFF_TEMPLATE.md` 对应的当前交接内容
- `docs/level01/jaguar_ai/12_TASK_TRACKER.md`
- 当前提示词
- 以下规格：`01_JAGUAR_AI_GDD.md`、`02_TERRITORY_MAP_SPEC.md`、`03_AI_ARCHITECTURE.md`
- 只打开实际相关的 Godot 场景/脚本；不要全仓库扫描，不要重新读取整个 PDF。

## 变更边界
- 只修改当前任务直接涉及的 Jaguar 专属脚本、Resource、测试场景和必要接口。
- 不修改已验收灰盒构图、地形尺寸、相机、母体移动、MediaPipe、DualSense 底层、弱敌 AI。
- 除非本任务明确要求，不修改主场景；确需挂接节点时只改指定子树，并报告每个变更。
- 不顺带实现后续任务，不下载新插件，不引入行为树/GOAP 等大型框架。
- 优先复用现有 Navigation、Perception、Noise、Combat、InputGateway 和反馈接口；若接口不存在，先在 handoff 说明最小新增方案。

## 目标与具体实施步骤
为当前灰盒建立 Jaguar 可使用的语义领地数据。只做地图数据和可达性，不实现动态巡逻决策。

1. 根据 J00 映射配置 A–G 区域用途：F 岩岸核心活动区；E 泥岸移动走廊；C 开阔水道/水边观察区；D 沉木观察/遮挡检查区；B 暗渠次要通行区；A 巢穴、G 庇护区低兴趣。
2. 如果实际灰盒位置与名称不符，按实际位置映射并在 handoff 明确，不要强行套用。
3. 为区域配置 zone_id、role、habitat_suitability、observation_value、nest_avoidance、allowed_movement_modes。
4. 建立休息、观察、嗅闻/标记、水域检查和搜索锚点；锚点是行为位置，不是固定巡逻顺序。
5. 检查导航连通性。Jaguar 可在陆地、岸线和配置允许的浅水/游泳通道移动；不要一律禁止水域，也不能穿过不可达深水、根系或狭缝。
6. 不可达区域应返回明确失败，不瞬移、不把障碍碰撞关闭来凑路径。
7. 提供 Debug 可视化开关显示区域边界、ID、用途、锚点和可达连接。

## 验收条件
1. 每个活动区有稳定 ID 和正确用途。
2. F/E/C/D 至少形成可达活动网络；B 只在实际可达时启用。
3. A/G 被标记为低兴趣，而不是从世界中删除。
4. 所有锚点位于可达地面/水域。
5. Jaguar 不穿墙、不瞬移、不被强制送入不通区域。
6. 原灰盒、母体路径、相机和灯光不变。

## 完成后必须交付
1. 实际修改 Godot 项目文件，不只输出伪代码。
2. 列出新增/修改文件、接口、Inspector 参数。
3. 能执行的自动检查要给出准确命令和结果；不能执行写 `UNVERIFIED`。
4. 上述人工测试统一标为 `WAITING_TEST`，不能代替用户写 PASS。
5. 更新 `docs/level01/jaguar_ai/12_TASK_TRACKER.md` 和 handoff。
6. 给用户 3–6 步最短 Godot F5 验收流程。
7. 不自动 Git commit，不提前实现后续任务。

**下一任务：** J02 — Territory Memory 与 Utility Goal Selector。只有用户人工验收 PASS 后才进入下一项。
