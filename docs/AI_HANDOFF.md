# AI_HANDOFF
## 给设计者
「守护副本」按 F6、M、F4，J 弱、K 强、U 同时来袭、L 撤走。看五只遇险时就地聚拢，喘息期间分散到母鳄两侧，面朝她绕游。F1 收起状态板可隔岸看橙边，1、3 预演受伤，R 重开。待定豹是否继续优先、靠多近算团聚。[守护试玩](guard_loop/PLAYTEST.md)
WASD 引导母鳄。F1 看状态，F2 启用姿势后用 V 切换预览，F3 看区域，F4 俯视。USB 手柄按 F2、松开 L2/R2 等校准，双扣观察咬击和回弹。画面、岸线和实体手感待试。
九幕开场仍可单独试玩。第八幕绕后咬中后可向下游通过，豹离场后完成团聚。[开场试玩](opening/PLAYTEST.md)
## 给 Agent
G03 同入口 `scenes/guard_loop/main_guard.tscn`，按初始方位分配母体两侧的环游位置。G03 85/85，导入及双入口各 12 帧退出 0。窗口观感、岸边、真实敌人和设备 UNVERIFIED。本轮 `logs/agent_workflow/g03_respite_sides/`，原环游与聚拢见试玩单。
下一任务 G04 接真实蜥，G05 重验真实豹。进圈、撤离及生成门禁见[实现说明](../PROJECT_KNOWLEDGE/systems/flow/IMPLEMENTATION.md)与[九轮计划](guard_loop/PLAN.md)。
G02 近镜 C，F8 编辑器实按 UNVERIFIED。群游、血量、死亡及早期日志仍见[试玩单](guard_loop/PLAYTEST.md)。
G01 历史入口 `logs/agent_workflow/g01/`、`g01_tools/`、`g01_triggers/`。旧甩水 7 项、航线 16 项、反馈 2 项同基线失败。USB 手感 UNVERIFIED。
开场独立待办 O10。O09 用 F6 运行 `scenes/opening/opening_sequence.tscn`，Shift+8 复现。绕后 67/67、键盘 20/20、团聚 15/15。窗口、设备、正式声音 UNVERIFIED。日志 `logs/agent_workflow/o09_downstream_withdrawal/`。
O01–O08 验收见开场试玩单。P00–P15 见[状态](TDB_ANIMAL_SYSTEM_PLAN/STATUS.md)与[Windows 验收](TDB_ANIMAL_SYSTEM_PLAN/WINDOWS_ACCEPTANCE.md)。旧 Main 证据见 `logs/agent_workflow/o02_controls/`、`head_shake/`。
