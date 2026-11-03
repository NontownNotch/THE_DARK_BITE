# LEVEL01 HANDOFF — 每个任务完成后更新，最多 15 行

- 当前任务：T00 WAITING_TEST；映射完成，人工未验收，未执行 S01。
- 当前运行入口：project.godot → res://scenes/main.tscn → Main。
- 审计基线：dc03fd0fb7b0b4bcf6169ea386532bedf2ac1424；人工稳定性未确认，开始时工作区干净。
- 灰盒原样保留：场景/脚本/入口未改；28×28平面、母体/两幼体/单敌/固定相机，无七区/实体碰撞/导航。
- 复用脚本：scripts/core/input_gateway.gd、scripts/behavior/{mother,enemy}.gd、scripts/feedback/feedback_manager.gd、scripts/ui/debug_overlay.gd。
- 当前状态机：scripts/core/game_loop.gd 的 GUARD/ALERT/APPROACH/DISENGAGE/RETURN；无Level01 phase/检查点/结算。
- 自动检查：Godot4.7.2 import、主场景12帧、核心循环、反馈24项、输入61项退出0；命令见25_PROJECT_MAPPING.md第6节。
- 待测：T00三项人工验收与R0人工部分均WAITING_FOR_USER_TEST；声音/摄像头/手柄UNVERIFIED，无人工PASS。
- 最近改动：25_PROJECT_MAPPING、24_HANDOFF、14_TASK_TRACKER；按AGENTS另同步docs/AI_HANDOFF；无Git提交。
- 任务进度记录：14_TASK_TRACKER.md
- 当前映射：25_PROJECT_MAPPING.md；母体MeshInstance3D不能触发body_entered，需区域探针适配；规格坐标超出现有平面。
- 下个任务：用户确认T00并提交后执行prompts/level01/S01_ZONES.md，仅GameplayZones七区/探针/进出事件/调试，不重建地形。
- 下轮只读：本文件、25_PROJECT_MAPPING、S01提示、03/10/22规格及必要关联文件。
