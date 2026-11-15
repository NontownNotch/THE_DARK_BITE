# J00 — 现有项目审计与 Jaguar 接入映射

**前置任务：** 无。前置任务未通过人工验收时，不执行本任务。

## 本轮只读取
- `AGENTS.md`（如存在）
- `docs/level01/jaguar_ai/13_HANDOFF_TEMPLATE.md` 对应的当前交接内容
- `docs/level01/jaguar_ai/12_TASK_TRACKER.md`
- 当前提示词
- 以下规格：`00_SOURCE_AND_DESIGN_BOUNDARIES.md`、`01_JAGUAR_AI_GDD.md`、`02_TERRITORY_MAP_SPEC.md`、`03_AI_ARCHITECTURE.md`
- 只打开实际相关的 Godot 场景/脚本；不要全仓库扫描，不要重新读取整个 PDF。

## 变更边界
- 只修改当前任务直接涉及的 Jaguar 专属脚本、Resource、测试场景和必要接口。
- 不修改已验收灰盒构图、地形尺寸、相机、母体移动、MediaPipe、DualSense 底层、弱敌 AI。
- 除非本任务明确要求，不修改主场景；确需挂接节点时只改指定子树，并报告每个变更。
- 不顺带实现后续任务，不下载新插件，不引入行为树/GOAP 等大型框架。
- 优先复用现有 Navigation、Perception、Noise、Combat、InputGateway 和反馈接口；若接口不存在，先在 handoff 说明最小新增方案。

## 目标与具体实施步骤
本任务只审计，不实现 AI。用户尚未开始美洲豹 AI，因此不得假设已有 JaguarBrain、JaguarPerception、TerritoryDirector、SearchController 或 Jaguar 场景。

检查：
- 当前 F5 主场景与现有灰盒场景路径。
- A–G 区域在真实地图中的位置、边界、名称与通道连接。
- 现有 NavigationRegion3D / NavigationAgent3D / waypoint / 水域标记。
- 母体角色、碰撞层、InputGateway、MediaPipe、DualSense 接口（只记录，不修改）。
- 已有通用感知、NoiseEvent、音效、反馈、攻击、敌人基类。
- LevelDirector、Guardianship、Weak Enemy/Tegu 的接口。
- 现有模型与动画占位（只记录可用性，不下载资源）。

为每个模块标记 REUSE / MODIFY / NEW / UNKNOWN，并填写 `docs/level01/jaguar_ai/16_PROJECT_MAPPING_TEMPLATE.md`，列出真实路径、NodePath、信号和风险。若当前没有 Jaguar 场景，明确说明需要在哪个场景创建，不要自行创建。J00 只填写映射和 handoff，不得创建任何 AI 场景或脚本。

## 验收条件
1. F5 原项目与灰盒完全不变。
2. 映射中的路径能在 FileSystem 中找到。
3. A–G 区域映射符合当前实际地图；不符则标为 NEED_USER_CONFIRMATION。
4. 没有新增或修改任何玩法脚本/场景。
5. 明确下一任务 J01 所需的最小改动。

## 完成后必须交付
1. 实际修改 Godot 项目文件，不只输出伪代码。
2. 列出新增/修改文件、接口、Inspector 参数。
3. 能执行的自动检查要给出准确命令和结果；不能执行写 `UNVERIFIED`。
4. 上述人工测试统一标为 `WAITING_TEST`，不能代替用户写 PASS。
5. 更新 `docs/level01/jaguar_ai/12_TASK_TRACKER.md` 和 handoff。
6. 给用户 3–6 步最短 Godot F5 验收流程。
7. 不自动 Git commit，不提前实现后续任务。

**下一任务：** J01 — Territory Map。只有用户人工验收 PASS 后才进入下一项。
