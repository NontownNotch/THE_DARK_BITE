# AI_HANDOFF
## 给设计者
「守护副本」可试玩平静守护。F6 进入，WASD 引导母鳄，M 或 R 重开。F1 看状态，F2 启用姿势输入后用 V 切换预览，F3 区域，F4 俯视。看母鳄与两只幼体是否回到起点，岸线和画面待试。[守护试玩](guard_loop/PLAYTEST.md)
USB 连接 DualSense 后按 F2，松开 L2/R2 等校准，再双扣观察母鳄咬击和扳机回弹。实体手感待试。
九幕开场仍可单独试玩。第八幕绕后咬中后可向下游通过，豹离场后完成团聚。[开场试玩](opening/PLAYTEST.md)
## 给 Agent
2026-11-25 G01 完成。`scenes/guard_loop/main_guard.tscn` 独立装配地图、母体动作和调试重开。导入、双入口各 12 帧、G01 44/44、Main 母体 54/54；旧甩水回归 7 项同基线失败。窗口、岸线与设备 UNVERIFIED。记录 `logs/agent_workflow/g01/commands.txt`。
G01 工具补齐。复用 DebugOverlay、ObjectiveUI，副本航线只查询。导入和双 12 帧复跑，工具 33/33、G01 44/44，旧航线同基线 16 项失败。JPEG 模拟通过，实机与观感 UNVERIFIED。记录 `logs/agent_workflow/g01_tools/commands.txt`。
G01 加入自适应扳机。模拟 19/19、协议 10/10、G01 44/44，双入口各 12 帧。旧 Main 反馈同基线 2 项失败，USB 手感 UNVERIFIED。记录 `logs/agent_workflow/g01_triggers/commands.txt`。
下一任务 G02，从同一副本接移动幼体和生命，读[九轮计划](guard_loop/PLAN.md)及[试玩单](guard_loop/PLAYTEST.md)。机制或设计内容有调整时，直接更新 `DESIGN.md` 原段落或表项，数值照常登记。
开场独立待办 O10。O09 用 F6 运行 scenes/opening/opening_sequence.tscn，Shift+8 复现；导入、12 帧、绕后 67/67、键盘 20/20、团聚 15/15。窗口、设备、正式声音 UNVERIFIED。记录 logs/agent_workflow/o09_downstream_withdrawal/。
O01–O08 操作及验收见上方开场试玩单。P00–P15 见[状态](TDB_ANIMAL_SYSTEM_PLAN/STATUS.md)与[Windows 验收](TDB_ANIMAL_SYSTEM_PLAN/WINDOWS_ACCEPTANCE.md)。Main 已知基线问题与设备限制见 logs/agent_workflow/o02_controls/、head_shake/。
