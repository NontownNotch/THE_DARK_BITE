# AI_HANDOFF
## 给设计者
「守护副本」按 F6、M，看母鳄和五只幼体上方的血量。按 1、3 可分别预演两处扣血，再按 M 收起。C 近看第一只侧倒，R 重开恢复。待确认两处血量在镜头中的可读性及倒下观感。[守护试玩](guard_loop/PLAYTEST.md)
WASD 引导母鳄。F1 看状态，F2 启用姿势后用 V 切换预览，F3 看区域，F4 俯视。USB 手柄按 F2、松开 L2/R2 等校准，双扣观察咬击和回弹。画面、岸线和实体手感待试。
九幕开场仍可单独试玩。第八幕绕后咬中后可向下游通过，豹离场后完成团聚。[开场试玩](opening/PLAYTEST.md)
## 给 Agent
2026-11-26 G02 近镜改用 C，`PlaytestMenu` 释放 F8。导入、双入口各 12 帧、G02 112/112。编辑器停止键实按 UNVERIFIED。日志 `logs/agent_workflow/g02_camera_key/`，双血量与群游历史见 `g02_group_health/`、`g02_mother_bias/`、`g02_post_spawn/`、`g02_peer_clearance/`。
2026-11-26 G02 死亡展示。`GuardLife.failed` 驱动被命中对象，母体复用 P04 片段，幼体从当前骨姿侧倒。导入、双入口各 12 帧、生命及死亡 79/79、存活动作 35/35。窗口、设备和真实敌人 UNVERIFIED。日志 `logs/agent_workflow/g02_death/`，动画历史见 `g02_juvenile_expression/`、`g02_swim_visual/`。
下一任务 G03，从同一副本接警报和团聚，对幼体群只需一次治疗。见[九轮计划](guard_loop/PLAN.md)及[试玩单](guard_loop/PLAYTEST.md)。G04/G05 重验真实敌人。
G01 历史入口 `logs/agent_workflow/g01/`、`g01_tools/`、`g01_triggers/`。旧甩水 7 项、航线 16 项、反馈 2 项同基线失败。USB 手感 UNVERIFIED。
开场独立待办 O10。O09 用 F6 运行 `scenes/opening/opening_sequence.tscn`，Shift+8 复现。绕后 67/67、键盘 20/20、团聚 15/15。窗口、设备、正式声音 UNVERIFIED。日志 `logs/agent_workflow/o09_downstream_withdrawal/`。
O01–O08 验收见开场试玩单。P00–P15 见[状态](TDB_ANIMAL_SYSTEM_PLAN/STATUS.md)与[Windows 验收](TDB_ANIMAL_SYSTEM_PLAN/WINDOWS_ACCEPTANCE.md)。旧 Main 证据见 `logs/agent_workflow/o02_controls/`、`head_shake/`。
