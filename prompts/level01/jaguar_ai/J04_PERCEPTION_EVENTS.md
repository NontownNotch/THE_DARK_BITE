# J04 — 视觉、听觉、NoiseEvent 与空间记忆

**前置任务：** J00 PASS；J01 PASS；J02/J03 可先后实现。前置任务未通过人工验收时，不执行本任务。

## 本轮只读取
- `AGENTS.md`（如存在）
- `docs/level01/jaguar_ai/13_HANDOFF_TEMPLATE.md` 对应的当前交接内容
- `docs/level01/jaguar_ai/12_TASK_TRACKER.md`
- 当前提示词
- 以下规格：`03_AI_ARCHITECTURE.md`、`05_PERCEPTION_AND_EVENTS.md`、`08_BALANCE_PARAMETERS.md`
- 只打开实际相关的 Godot 场景/脚本；不要全仓库扫描，不要重新读取整个 PDF。

## 变更边界
- 只修改当前任务直接涉及的 Jaguar 专属脚本、Resource、测试场景和必要接口。
- 不修改已验收灰盒构图、地形尺寸、相机、母体移动、MediaPipe、DualSense 底层、弱敌 AI。
- 除非本任务明确要求，不修改主场景；确需挂接节点时只改指定子树，并报告每个变更。
- 不顺带实现后续任务，不下载新插件，不引入行为树/GOAP 等大型框架。
- 优先复用现有 Navigation、Perception、Noise、Combat、InputGateway 和反馈接口；若接口不存在，先在 handoff 说明最小新增方案。

## 目标与具体实施步骤
先审计并复用通用感知/NoiseEmitter；若不存在，建立最小共用事件接口，不复制多个互不兼容的感知系统。

视觉：
- 距离、120° 初始视角、真实射线遮挡、连续约 0.7 秒确认。
- 排除自身碰撞和无关层。
- 视觉只在真实可见时更新 last_seen_position。

听觉：
- NoiseEvent 字段 event_id/type/position/loudness/timestamp/confidence/source_id。
- 区分慢速移动水声、快速游动、水花、攻击落空和环境扰动。
- 声音按距离、遮挡和区域环境衰减。
- 声音只提供声源位置与置信度，不给玩家实时位置。

记忆：
- last_seen_position、last_heard_position、last_known_confidence 分开保存并随时间衰减。
- 水花视觉干扰和水声事件是两种独立结果：前者影响近距离有效命中对象的视觉锁定，后者引导调查水花发生位置。
- 不要实现 Splash 的完整能力，本任务只实现感知事件接口和测试。

## 验收条件
1. 根系/沉木真实阻断视觉射线。
2. 同距离目标在遮挡后不可见，离开遮挡后可重新确认。
3. 快速游动产生比慢速移动更明显的噪声。
4. 声音事件位置与玩家当前坐标可以不同。
5. 事件置信度随时间衰减。
6. 无摄像头/手柄也可用测试事件模拟。

## 完成后必须交付
1. 实际修改 Godot 项目文件，不只输出伪代码。
2. 列出新增/修改文件、接口、Inspector 参数。
3. 能执行的自动检查要给出准确命令和结果；不能执行写 `UNVERIFIED`。
4. 上述人工测试统一标为 `WAITING_TEST`，不能代替用户写 PASS。
5. 更新 `docs/level01/jaguar_ai/12_TASK_TRACKER.md` 和 handoff。
6. 给用户 3–6 步最短 Godot F5 验收流程。
7. 不自动 Git commit，不提前实现后续任务。

**下一任务：** J05 — Investigate 调查系统。只有用户人工验收 PASS 后才进入下一项。
