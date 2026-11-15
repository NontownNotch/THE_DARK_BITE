# J11 — LevelDirector、Guardianship、Feedback 与 Mother Return 整合

**前置任务：** J08、J09、J10 PASS。前置任务未通过人工验收时，不执行本任务。

## 本轮只读取
- `AGENTS.md`（如存在）
- `docs/level01/jaguar_ai/13_HANDOFF_TEMPLATE.md` 对应的当前交接内容
- `docs/level01/jaguar_ai/12_TASK_TRACKER.md`
- 当前提示词
- 以下规格：`01_JAGUAR_AI_GDD.md`、`07_INTEGRATION_CONTRACTS.md`、现有 LevelDirector / Guardianship / Feedback 规格
- 只打开实际相关的 Godot 场景/脚本；不要全仓库扫描，不要重新读取整个 PDF。

## 变更边界
- 只修改当前任务直接涉及的 Jaguar 专属脚本、Resource、测试场景和必要接口。
- 不修改已验收灰盒构图、地形尺寸、相机、母体移动、MediaPipe、DualSense 底层、弱敌 AI。
- 除非本任务明确要求，不修改主场景；确需挂接节点时只改指定子树，并报告每个变更。
- 不顺带实现后续任务，不下载新插件，不引入行为树/GOAP 等大型框架。
- 优先复用现有 Navigation、Perception、Noise、Combat、InputGateway 和反馈接口；若接口不存在，先在 handoff 说明最小新增方案。

## 目标与具体实施步骤
只通过语义事件整合现有系统，不重写它们。

LevelDirector：
- 接收 `jaguar_killed` 与 `strong_encounter_bypassed` 两种不同结果。
- 两者都可以满足强敌遭遇完成条件。
- `search_finished` 本身不等于关卡完成。
- 所有事件去重，重试时重置。

Guardianship：
- Jaguar 搜索母体不等于幼体直接危险。
- 只有进入幼体危险区或实际攻击幼体才增加 nest danger。
- 母体在被 Jaguar 攻击时的防御性反击不自动算 excessive pursuit。
- Jaguar 已放弃目标、离开直接威胁后，玩家继续追杀才计入过度追杀判断。
- 不得因 Jaguar 仍在远处巡逻而永久阻止母体返回。

Feedback：
- Jaguar 确认、追击、搜索、丢失目标、水花干扰、恢复巡逻输出语义反馈。
- 威胁下降后敌人声音/触觉强调渐弱，幼体信号重新突出。
- 不直接写 DualSense HID/震动驱动。

Mother Return：
- 威胁减少、无直接危险、母幼距离超过照料范围时，允许现有自主回归逻辑接管总体方向。
- Jaguar 不在直接追击状态时，不能持续把母体吸引离开幼体。
- 保留玩家输入与母体自主性之间的现有规则。

## 验收条件
1. Jaguar 搜索母体时不会错误触发幼体直接危险。
2. 正当防御不会自动增加过度追杀计数。
3. 目标放弃后继续追杀可触发原有守护边界。
4. Jaguar killed 与 bypass 两条路线都能推进关卡。
5. 威胁下降后声音/触觉注意逐渐转向幼体。
6. Mother Return 条件成立时能接管方向，且重试状态正确。

## 完成后必须交付
1. 实际修改 Godot 项目文件，不只输出伪代码。
2. 列出新增/修改文件、接口、Inspector 参数。
3. 能执行的自动检查要给出准确命令和结果；不能执行写 `UNVERIFIED`。
4. 上述人工测试统一标为 `WAITING_TEST`，不能代替用户写 PASS。
5. 更新 `docs/level01/jaguar_ai/12_TASK_TRACKER.md` 和 handoff。
6. 给用户 3–6 步最短 Godot F5 验收流程。
7. 不自动 Git commit，不提前实现后续任务。

**下一任务：** J12 — 调试、平衡与完整验收。只有用户人工验收 PASS 后才进入下一项。
