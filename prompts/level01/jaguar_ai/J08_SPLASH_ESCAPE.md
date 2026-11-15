# J08 — Splash Escape 水花干扰与逃脱

**前置任务：** J04 PASS，J07 PASS。前置任务未通过人工验收时，不执行本任务。

## 本轮只读取
- `AGENTS.md`（如存在）
- `docs/level01/jaguar_ai/13_HANDOFF_TEMPLATE.md` 对应的当前交接内容
- `docs/level01/jaguar_ai/12_TASK_TRACKER.md`
- 当前提示词
- 以下规格：`01_JAGUAR_AI_GDD.md`、`04_STATE_MACHINE_SPEC.md`、`05_PERCEPTION_AND_EVENTS.md`、`07_INTEGRATION_CONTRACTS.md`、`08_BALANCE_PARAMETERS.md`
- 只打开实际相关的 Godot 场景/脚本；不要全仓库扫描，不要重新读取整个 PDF。

## 变更边界
- 只修改当前任务直接涉及的 Jaguar 专属脚本、Resource、测试场景和必要接口。
- 不修改已验收灰盒构图、地形尺寸、相机、母体移动、MediaPipe、DualSense 底层、弱敌 AI。
- 除非本任务明确要求，不修改主场景；确需挂接节点时只改指定子树，并报告每个变更。
- 不顺带实现后续任务，不下载新插件，不引入行为树/GOAP 等大型框架。
- 优先复用现有 Navigation、Perception、Noise、Combat、InputGateway 和反馈接口；若接口不存在，先在 handoff 说明最小新增方案。

## 目标与具体实施步骤
实现母体防御能力 Splash Escape。先审计现有 InputGateway；语义动作使用 `splash_escape`。桌面测试键默认 Q 且可配置。不要擅自改 DualSense 映射或覆盖 L2+R2 攻击。

初始参数：前摇 0.2s、距离 4m、正前方扇形 100°、视觉干扰 2.5s、后退表现 0.4s、恢复观察 1s、冷却 9s。必须在适合激起水花的水域使用。

命中判定：
- 距离有效；
- 位于母体正前方扇形；
- 无根系/沉木等实际遮挡；
- 目标为可受影响的 Jaguar；
- 冷却结束且母体所在区域允许水花。

命中效果：
1. 播放水花粒子与水声。
2. 视觉干扰只作用于有效命中的 Jaguar，不全局致盲。
3. Jaguar 进入 DISORIENTED，暂时不通过视觉更新母体位置，短暂后退/受惊。
4. 水花同时产生高强度 NoiseEvent，位置是水花发生点。
5. Jaguar 恢复后进入 RECOVERING，先检查水花位置；重新确认母体需要连续有效视线。
6. 如果母体留在附近或重新进入视线，Jaguar 可以再次追击。
7. 水花不造成伤害，不计入两次潜行命中。
8. 其他附近动物可按现有通用感知收到水声，但不能被全局强制致盲。
9. F1 显示 cooldown、hit target、disoriented timer、recovery timer、noise event。

## 验收条件
1. 正面近距离水花可命中，背后/超距/被遮挡不命中。
2. Jaguar 短暂失去视觉锁定并做出后退反应。
3. 水花位置会引起调查，但不是母体新位置。
4. 母体原地不动，恢复后仍可能被发现。
5. 母体利用窗口撤离后，Jaguar 必须按最后已知位置和搜索规则行动。
6. 冷却期间不能连续触发。
7. 水花不伤害、不增加 stealth_hit_count。

## 完成后必须交付
1. 实际修改 Godot 项目文件，不只输出伪代码。
2. 列出新增/修改文件、接口、Inspector 参数。
3. 能执行的自动检查要给出准确命令和结果；不能执行写 `UNVERIFIED`。
4. 上述人工测试统一标为 `WAITING_TEST`，不能代替用户写 PASS。
5. 更新 `docs/level01/jaguar_ai/12_TASK_TRACKER.md` 和 handoff。
6. 给用户 3–6 步最短 Godot F5 验收流程。
7. 不自动 Git commit，不提前实现后续任务。

**下一任务：** J09 — 两次潜行伏击击杀。只有用户人工验收 PASS 后才进入下一项。
