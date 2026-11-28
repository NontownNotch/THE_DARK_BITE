# AI_HANDOFF
## 给设计者
「守护副本」按 F6、F4、M。N 来蜥，Y 来豹，W/A/D 追，Space 咬。看菜单两栏和豹上限，每三次多来一只，最多五只。蜥警报结束后看幼体附近的新豹，仍有豹威胁幼体就继续亮橙边。R 清零。待定为有效逃豹咬击的计法和近豹出场位置。[守护试玩](guard_loop/PLAYTEST.md)
岔口按住 W，偏右时按 A，选好后松 A 仍接着转。贴岸 E 能转半圈。西侧坡旁按 Space，等母鳄落水，再按 S 倒游。Q 甩水，J/K/U/L 预演，B 看圈，C 近看幼体，F1 看豹，F2 输入，V 姿势，F3 区域。持续追同一只撤游敌足 4 秒会返航。[早先各轮](guard_loop/PLAYTEST.md)
九幕开场仍可单独试玩。第八幕绕后咬中后可向下游通过，豹离场后完成团聚。[开场试玩](opening/PLAYTEST.md)
## 给 Agent
原地形岸边与岔口复查 9/9，F6 运行 `scenes/guard_loop/main_guard.tscn`。扑咬落点检查躯干净空，松转向接续已选绕行。实窗、用户所见点位与设备 UNVERIFIED。下一守护轮 G09。[本轮日志](../logs/agent_workflow/mother_real_shore/summary.md) · [岔口](../logs/agent_workflow/fork_steering/summary.md) · [落点](../logs/agent_workflow/mother_shore_commit/summary.md) · [快转](../logs/agent_workflow/quick_turn_terrain/summary.md) · [G08 叠加](../logs/agent_workflow/g08_stacking/summary.md) · [九轮计划](guard_loop/PLAN.md)
G07 追逐 4 s，28/28。G06 回归 113/113。G03 旧整套同基线 53/85。蜥远撤、警报和随机刷点证据保留在 `tegu_far_withdrawal/`、`g06_tegu_alarm_release/`、`manual_tegu_spawn/`。[G07](../logs/agent_workflow/g07_return_strict/summary.md) · [G06](../logs/agent_workflow/g06_reunion_reset/summary.md)
G05 警戒圈撤离 19/19，记录见 `logs/agent_workflow/g05_jaguar_retreat_by_ring/`。新豹出场严格大于 36 m、察觉幼体 30 m、第二次合格偷袭击杀已确认。强警报 19 m 暂留试玩值。移动调查 13/13、母体优先 9/9 见 `g05_mobile_investigation/`、`g05_mother_priority/`，甩水遗留见 `g05_splash_search_stall/`。
幼体传送由试玩菜单排队，在物理帧检查整队净空并更新群游与警报中心。追母鳄的近处活豹现在也走同一强警报仲裁，传送触发 10/10，实窗 UNVERIFIED。证据 `logs/agent_workflow/g05_strong_alarm_fix/`、`juvenile_debug_teleport/`。G02 近镜 C，F8 实按 UNVERIFIED。群游、血量、死亡见[试玩单](guard_loop/PLAYTEST.md)。
G01 西侧浅滩回口按水面障碍检查，守护四条双向直游与斜入路线通过，干岸受阻；Main 22/22，4.7.2 导入与双入口 12 帧退出 0，实窗 UNVERIFIED。见 `logs/agent_workflow/g01_west_shallows/`。撤除登岸及开场 46/46 见 `mother_swim_only/`，吻部同行碰撞见 `guard_mother_head_collision/`。
开场独立待办 O10。O09 用 F6 运行 `scenes/opening/opening_sequence.tscn`，Shift+8 复现。O01–O09 见开场试玩单及 `logs/agent_workflow/o09_downstream_withdrawal/`。P00–P15 见[状态](TDB_ANIMAL_SYSTEM_PLAN/STATUS.md)与[Windows 验收](TDB_ANIMAL_SYSTEM_PLAN/WINDOWS_ACCEPTANCE.md)。旧 Main 见 `o02_controls/`、`head_shake/`。
