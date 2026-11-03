# 场景 ownership — 防止 Agent 覆盖已完成的灰盒

## 默认所有权
| 内容 | 谁改 | AI 可改条件 |
|---|---|---|
| 已有主场景/已完成灰盒的构图、地形、材质、镜头 | **人类优先** | 任务明确涉及，先展示具体节点名与拟改原因；只做小范围 diff |
| 已有节点的名称/UID/资源引用 | 人/AI 共同审查 | 不随意改名/删除，先更新 MAPPING 并检查引用 |
| 新增子场景（Zone、Enemy、HUD）与脚本 | Agent 优先 | 符合接口规范，能从主场景复用 |
| Inspector `@export` 参数 | 人类可直接调 | Agent 负责说明位置与数值影响 |
| `InputGateway`、MediaPipe、DualSense 适配层 | **保留现状** | 当前关卡任务不允许重写；需要调整必须独立申请 |
| `FeedbackManager` | Agent 可新增语义事件 | 不私自重写 Windows HID/扳机驱动 |

## 人工编辑惯例
1. 在 Godot 改节点后先 Ctrl+S 并 Git 提交，再把当前任务交给 Agent。
2. 如果 Agent 需要改主场景，它必须在回复中列出具体路径，例如 `Level01/GameplayZones/RootChannelZone`，并说明哪些现有节点不会动。
3. Agent 完成后用 GitHub Desktop 看 scene `.tscn` diff；若出现“全场景重排/重命名/大量 transform 变化”而任务只要求添加信号，应拒绝修改并要求最小 diff。
4. 同一工作目录中，人类与 Agent **不能同时保存同一个 `.tscn` 文件**；Agent 工作期间可调另一独立子场景。

## 现有灰盒迁移策略
- 不新建第二套完全相同地图；把现有几何体整理到区域/碰撞组或引用它们。
- 优先增加 Area3D/脚本/独立实例，不因为文档有固定 A–G 名称就强行重排原有场景。
- 旧有功能若已正常运作，审计中标为 REUSE，并在任务中显式跳过。
