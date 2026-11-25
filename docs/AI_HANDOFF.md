# AI_HANDOFF
## 给设计者
「守护副本」按 F6、F4、B、M、N，先让母鳄留在原位。看三只蜥从青色带出现后陆续游进橙圈，动作应连贯。圈外时幼体照常游动，首只进圈才缩身亮橙边。B 收圈。[守护试玩](guard_loop/PLAYTEST.md)
WASD 引导母鳄，E 快速掉头。开阔处转半圈，按住只转一次，遇障停下。F1 看状态，F2 启用姿势后用 V 切换预览，F3 看区域，F4 俯视。USB 手柄按 F2、松开 L2/R2 等校准，双扣看咬击和回弹。
九幕开场仍可单独试玩。第八幕绕后咬中后可向下游通过，豹离场后完成团聚。[开场试玩](opening/PLAYTEST.md)
## 给 Agent
G04 `scenes/guard_loop/main_guard.tscn` E 快转 7/7、进圈 7/7，导入及双入口各 12 帧通过。实窗和设备 UNVERIFIED。证据 `logs/agent_workflow/g04_quick_turn/`，流畅度、警报和方位历史 `g04_tegu_entry_stutter/`、`g04_tegu_warning_entry/`、`g04_tegu_spawn_order/`。
下一任务 G05 同场联验。G03 警报 85/85、G02 生命 112/112，旧预演键保留。详见[实现](../PROJECT_KNOWLEDGE/systems/flow/IMPLEMENTATION.md)与[九轮计划](guard_loop/PLAN.md)。
G02 近镜 C，F8 编辑器实按 UNVERIFIED。群游、血量、死亡及早期日志仍见[试玩单](guard_loop/PLAYTEST.md)。
G01 历史入口 `logs/agent_workflow/g01/`、`g01_tools/`、`g01_triggers/`。旧甩水 7 项、航线 16 项、反馈 2 项同基线失败。USB 手感 UNVERIFIED。
开场独立待办 O10。O09 用 F6 运行 `scenes/opening/opening_sequence.tscn`，Shift+8 复现。绕后 67/67、键盘 20/20、团聚 15/15。窗口、设备、正式声音 UNVERIFIED。日志 `logs/agent_workflow/o09_downstream_withdrawal/`。
O01–O08 验收见开场试玩单。P00–P15 见[状态](TDB_ANIMAL_SYSTEM_PLAN/STATUS.md)与[Windows 验收](TDB_ANIMAL_SYSTEM_PLAN/WINDOWS_ACCEPTANCE.md)。旧 Main 证据见 `logs/agent_workflow/o02_controls/`、`head_shake/`。
