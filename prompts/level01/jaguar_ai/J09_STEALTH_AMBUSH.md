# J09 — 两次有效潜行伏击击杀

**前置任务：** J06 PASS，J07 PASS，J08 PASS。前置任务未通过人工验收时，不执行本任务。

## 本轮只读取
- `AGENTS.md`（如存在）
- `docs/level01/jaguar_ai/13_HANDOFF_TEMPLATE.md` 对应的当前交接内容
- `docs/level01/jaguar_ai/12_TASK_TRACKER.md`
- 当前提示词
- 以下规格：`01_JAGUAR_AI_GDD.md`、`04_STATE_MACHINE_SPEC.md`、`06_STEALTH_AND_COMBAT_SPEC.md`、`08_BALANCE_PARAMETERS.md`
- 只打开实际相关的 Godot 场景/脚本；不要全仓库扫描，不要重新读取整个 PDF。

## 变更边界
- 只修改当前任务直接涉及的 Jaguar 专属脚本、Resource、测试场景和必要接口。
- 不修改已验收灰盒构图、地形尺寸、相机、母体移动、MediaPipe、DualSense 底层、弱敌 AI。
- 除非本任务明确要求，不修改主场景；确需挂接节点时只改指定子树，并报告每个变更。
- 不顺带实现后续任务，不下载新插件，不引入行为树/GOAP 等大型框架。
- 优先复用现有 Navigation、Perception、Noise、Combat、InputGateway 和反馈接口；若接口不存在，先在 handoff 说明最小新增方案。

## 目标与具体实施步骤
实现两次有效潜行伏击击杀。不要改动普通攻击输入协议，复用现有攻击语义事件。

规则：
- `stealth_hit_count` 初始 0，目标 2。
- 有效伏击需同时满足：Jaguar 未确认母体当前实时位置；攻击距离有效；母体位于配置的侧后方/伏击角度；无真实障碍；攻击冷却结束；Jaguar 不处于不可攻击硬直/死亡状态。
- 第一次有效伏击：count 0→1，Jaguar 受伤、短暂约 1.2 秒硬直，然后警觉升级并进入调查/搜索。
- 第二次有效伏击：count 1→2，Jaguar DEAD，发送一次 jaguar_killed。
- 第一次命中后不允许原地连续攻击完成第二次；必须重新打断视觉确认并重新接近。
- 玩家可在 Jaguar SEARCH 时绕到侧后方发动第二次伏击，不要求它必须完全回到 PATROL。
- 普通正面攻击不计入 stealth_hit_count，也不能一击杀死 Jaguar；可以按现有战斗规则打断/击退或产生噪声。
- 受击和死亡事件必须去重，重试后恢复 0/2。

## 验收条件
1. 第一次有效伏击显示 1/2，Jaguar 受伤并提高警觉。
2. 连续原地按攻击不能第二次命中。
3. 玩家切断视线、绕后后可以完成第二次伏击。
4. 第二次有效伏击后 Jaguar 停止感知/移动/攻击并死亡。
5. 正面攻击不计数，不会一击杀死。
6. 重新开始后计数和状态复位。

## 完成后必须交付
1. 实际修改 Godot 项目文件，不只输出伪代码。
2. 列出新增/修改文件、接口、Inspector 参数。
3. 能执行的自动检查要给出准确命令和结果；不能执行写 `UNVERIFIED`。
4. 上述人工测试统一标为 `WAITING_TEST`，不能代替用户写 PASS。
5. 更新 `docs/level01/jaguar_ai/12_TASK_TRACKER.md` 和 handoff。
6. 给用户 3–6 步最短 Godot F5 验收流程。
7. 不自动 Git commit，不提前实现后续任务。

**下一任务：** J10 — 潜行绕过。只有用户人工验收 PASS 后才进入下一项。
