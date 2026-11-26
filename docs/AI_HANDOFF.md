# AI_HANDOFF
## 给设计者
「守护副本」按 F6、F4、M。按 Y 来一只豹，按 N 来一组蜥。跟看下游或西侧的豹绕过水下地形，幼体亮橙边后豹继续靠近，到身边先停至少六秒再扑。母鳄躲到遮挡后，豹立即追到她最后露面的位置。听到水声后会去声音附近边游边查。它搜完并可以恢复巡逻时，才会重新转向附近的幼体。打开 B，在橙圈内从侧后按 Space。首击后同一只豹立即游过 36 米线再巡逻，第二次咬中会倒下。R 重开，在橙圈外首次咬中，跟看它到西侧水口活着离开。[守护试玩](guard_loop/PLAYTEST.md)
F4 俯视，按住 W 朝岸游，有水路时母鳄会自己沿一侧转开，浅滩上保持游姿。A/D 转向、S 倒游，吻部遇到其他动物仍会挡住。M 点「幼体传到身边」，幼体来到追母鳄的豹附近也会亮橙边。B 看豹的 30 米感知圈、36 米刷新内界和小金色出场圈。E 掉头，Q 甩水，J/K/U 预演，R 重开。F1 看豹，F2 输入，V 姿势，F3 区域。USB 手柄按 F2 后松双扳机校准。
九幕开场仍可单独试玩。第八幕绕后咬中后可向下游通过，豹离场后完成团聚。[开场试玩](opening/PLAYTEST.md)
## 给 Agent
G05 `scenes/guard_loop/main_guard.tscn` 警戒圈撤离 19/19，导入和双入口各 12 帧退出 0，完整套件超时，实窗与设备 UNVERIFIED。证据 `logs/agent_workflow/g05_jaguar_retreat_by_ring/`。移动调查 13/13、母体优先 9/9 见 `g05_mobile_investigation/`，甩水遗留见 `g05_splash_search_stall/`。
下一任务 G06 正式选择和补位。G05 刷新严格大于 36 m、感知 30 m 已确认。守护豹第二次合格偷袭击杀已确认，强警报 19 m 暂留试玩值。详见[实现](../PROJECT_KNOWLEDGE/systems/flow/IMPLEMENTATION.md)与[九轮计划](guard_loop/PLAN.md)。
幼体传送由试玩菜单排队，在物理帧检查整队净空并更新群游与警报中心。追母鳄的近处活豹现在也走同一强警报仲裁，传送触发 10/10，实窗 UNVERIFIED。证据 `logs/agent_workflow/g05_strong_alarm_fix/`、`juvenile_debug_teleport/`。G02 近镜 C，F8 实按 UNVERIFIED。群游、血量、死亡见[试玩单](guard_loop/PLAYTEST.md)。
G01 西侧浅滩回口按水面障碍检查，守护四条双向直游与斜入路线通过，干岸受阻；Main 22/22，4.7.2 导入与双入口 12 帧退出 0，实窗 UNVERIFIED。见 `logs/agent_workflow/g01_west_shallows/`。撤除登岸及开场 46/46 见 `mother_swim_only/`，吻部同行碰撞见 `guard_mother_head_collision/`。
开场独立待办 O10。O09 用 F6 运行 `scenes/opening/opening_sequence.tscn`，Shift+8 复现。绕后 67/67、键盘 20/20、团聚 15/15。窗口、设备、正式声音 UNVERIFIED。日志 `logs/agent_workflow/o09_downstream_withdrawal/`。
O01–O08 验收见开场试玩单。P00–P15 见[状态](TDB_ANIMAL_SYSTEM_PLAN/STATUS.md)与[Windows 验收](TDB_ANIMAL_SYSTEM_PLAN/WINDOWS_ACCEPTANCE.md)。旧 Main 证据见 `logs/agent_workflow/o02_controls/`、`head_shake/`。
