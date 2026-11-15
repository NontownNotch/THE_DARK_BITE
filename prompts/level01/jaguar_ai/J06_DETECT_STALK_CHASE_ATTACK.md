# J06 — 发现母体、潜伏、追击与攻击

**前置任务：** J04 PASS，J05 PASS。前置任务未通过人工验收时，不执行本任务。

## 本轮只读取
- `AGENTS.md`（如存在）
- `docs/level01/jaguar_ai/13_HANDOFF_TEMPLATE.md` 对应的当前交接内容
- `docs/level01/jaguar_ai/12_TASK_TRACKER.md`
- 当前提示词
- 以下规格：`01_JAGUAR_AI_GDD.md`、`04_STATE_MACHINE_SPEC.md`、`05_PERCEPTION_AND_EVENTS.md`、`06_STEALTH_AND_COMBAT_SPEC.md`、`08_BALANCE_PARAMETERS.md`
- 只打开实际相关的 Godot 场景/脚本；不要全仓库扫描，不要重新读取整个 PDF。

## 变更边界
- 只修改当前任务直接涉及的 Jaguar 专属脚本、Resource、测试场景和必要接口。
- 不修改已验收灰盒构图、地形尺寸、相机、母体移动、MediaPipe、DualSense 底层、弱敌 AI。
- 除非本任务明确要求，不修改主场景；确需挂接节点时只改指定子树，并报告每个变更。
- 不顺带实现后续任务，不下载新插件，不引入行为树/GOAP 等大型框架。
- 优先复用现有 Navigation、Perception、Noise、Combat、InputGateway 和反馈接口；若接口不存在，先在 handoff 说明最小新增方案。

## 目标与具体实施步骤
实现 Jaguar 对母体的高优先级遭遇。美洲豹日常对幼体巢穴保持低兴趣，但确认母体后会主动追击与攻击。

1. DETECT_CONFIRM：满足视野、距离和无遮挡条件，连续约 0.7 秒才确认。
2. STALK_MOTHER：已确认母体但尚不适合扑击时，沿可达路线接近。
3. CHASE：只追当前真实可见母体；每次失去视线按 J07 进入搜索，不得读取母体实时 transform。
4. ATTACK_WINDUP：进入 2.5m 左右范围后，显示约 0.7 秒前摇。
5. ATTACK：使用唯一 attack_id，只结算一次命中。
6. ATTACK_RECOVERY：约 2 秒冷却，避免连续伤害。
7. 母体受击需有合理的短暂无敌/恢复窗口，避免碰撞每帧扣血。
8. 攻击方向和路径需考虑根系、岸线、可达性；不能穿墙扑击。
9. 普通攻击不应直接杀死 Jaguar；两次潜行伏击由 J09 单独实现。
10. Jaguar 不主动把幼体作为常规攻击目标。

## 验收条件
1. 母体进入视线后 Jaguar 先确认，再追击。
2. 视线被根系阻断时停止实时追击。
3. 攻击前摇清晰，玩家有反应时间。
4. 一次攻击只结算一次。
5. 受击保护有效，连续碰撞不会每帧扣血。
6. 不会穿越不可达地形或无故深入巢穴。

## 完成后必须交付
1. 实际修改 Godot 项目文件，不只输出伪代码。
2. 列出新增/修改文件、接口、Inspector 参数。
3. 能执行的自动检查要给出准确命令和结果；不能执行写 `UNVERIFIED`。
4. 上述人工测试统一标为 `WAITING_TEST`，不能代替用户写 PASS。
5. 更新 `docs/level01/jaguar_ai/12_TASK_TRACKER.md` 和 handoff。
6. 给用户 3–6 步最短 Godot F5 验收流程。
7. 不自动 Git commit，不提前实现后续任务。

**下一任务：** J07 — 丢失目标、搜索与恢复巡逻。只有用户人工验收 PASS 后才进入下一项。
