# AI_HANDOFF
## 给设计者
「守护副本」按 F6、F4、B、M。没有活豹时按 Y 立即来一只；豹倒下或活着离图后，等 45–60 秒可见自动补位。按 N 来蜥，幼体亮橙边后按 Space 咬倒一只，最后一只报警蜥确认撤远时看橙边消失。J、L 可预演警报解除。警报解除、出击击退或击杀确认时，三种刷蜥倒数重置。待定为侧游判定与离巢距离。[守护试玩](guard_loop/PLAYTEST.md)
F4 俯视，按住 W 朝岸游，有水路时母鳄会自己沿一侧转开，浅滩上保持游姿。A/D 转向、S 倒游，吻部遇到其他动物仍会挡住。M 点「幼体传到身边」，幼体来到追母鳄的豹附近也会亮橙边。B 看豹的 30 米感知圈、36 米刷新内界和小金色出场圈。E 掉头，Q 甩水，J/K/U 预演，R 重开。F1 看豹，F2 输入，V 姿势，F3 区域。USB 手柄按 F2 后松双扳机校准。
九幕开场仍可单独试玩。第八幕绕后咬中后可向下游通过，豹离场后完成团聚。[开场试玩](opening/PLAYTEST.md)
## 给 Agent
G06 `scenes/guard_loop/main_guard.tscn` 豹死亡/活撤自动补位均 45–60 s，Y 立即尝试填空位。定向 97/97，豹刷点 13/13 与撤离 17/17，导入及双入口 12 帧退出 0。见 `logs/agent_workflow/g06_jaguar_replacement_random/`。蜥撤远解除及长回放遗留见 `g06_tegu_alarm_release/`。实窗及设备 UNVERIFIED。G07 待独立开轮。[实现](../PROJECT_KNOWLEDGE/systems/flow/IMPLEMENTATION.md) · [九轮计划](guard_loop/PLAN.md)
G05 警戒圈撤离 19/19，记录见 `logs/agent_workflow/g05_jaguar_retreat_by_ring/`。新豹出场严格大于 36 m、察觉幼体 30 m、第二次合格偷袭击杀已确认。强警报 19 m 暂留试玩值。移动调查 13/13、母体优先 9/9 见 `g05_mobile_investigation/`、`g05_mother_priority/`，甩水遗留见 `g05_splash_search_stall/`。
幼体传送由试玩菜单排队，在物理帧检查整队净空并更新群游与警报中心。追母鳄的近处活豹现在也走同一强警报仲裁，传送触发 10/10，实窗 UNVERIFIED。证据 `logs/agent_workflow/g05_strong_alarm_fix/`、`juvenile_debug_teleport/`。G02 近镜 C，F8 实按 UNVERIFIED。群游、血量、死亡见[试玩单](guard_loop/PLAYTEST.md)。
G01 西侧浅滩回口按水面障碍检查，守护四条双向直游与斜入路线通过，干岸受阻；Main 22/22，4.7.2 导入与双入口 12 帧退出 0，实窗 UNVERIFIED。见 `logs/agent_workflow/g01_west_shallows/`。撤除登岸及开场 46/46 见 `mother_swim_only/`，吻部同行碰撞见 `guard_mother_head_collision/`。
开场独立待办 O10。O09 用 F6 运行 `scenes/opening/opening_sequence.tscn`，Shift+8 复现。绕后 67/67、键盘 20/20、团聚 15/15。窗口、设备、正式声音 UNVERIFIED。日志 `logs/agent_workflow/o09_downstream_withdrawal/`。
O01–O08 验收见开场试玩单。P00–P15 见[状态](TDB_ANIMAL_SYSTEM_PLAN/STATUS.md)与[Windows 验收](TDB_ANIMAL_SYSTEM_PLAN/WINDOWS_ACCEPTANCE.md)。旧 Main 证据见 `logs/agent_workflow/o02_controls/`、`head_shake/`。
