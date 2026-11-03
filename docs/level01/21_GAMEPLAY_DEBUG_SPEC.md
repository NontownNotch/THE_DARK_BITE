# F1 / F3 Gameplay Debug Spec（不依赖外部硬件）

## F1 最小可读面板
- `[Phase] GUARD/APPROACH/SEARCH_ENCOUNTER/RETURN...` + 当前 Objective ID。
- `[Mother] position / speed / current_route / autonomy_mode / ignored_direction / return_path_ok`。
- `[Offspring] safety / direct_danger / distance_to_mother`。
- `[Threat] pressure / excessive_pursuit / escalation_count`。
- `[Enemy0/1] state / suspicion / visible_now / heard_noise_kind / last_known_position / search_remaining`。
- `[Input] keyboard_demo/live_hardware / attack_pressed`（只读；不修改原硬件协议）。

## F3 可选空间 Debug（仅开发版本）
- Area3D 区域边界、遮挡碰撞层、视线 Ray、噪声半径、母体/敌人当前目标与导航路点。
- 若画图复杂可先用 gizmo/线框 Debug 表示，不需要漂亮 UI。

## 开发快捷方式（可配置/仅 debug）
- `F1` 开关状态 HUD；`F3` 开关区域/视线辅助；`F5` Godot 运行；`ESC` 暂停菜单。
- 在 `res://debug/` 或独立开发面板提供只在 `OS.is_debug_build()` 中生效的**关卡跳阶段测试**，例如切到 SEARCH_ENCOUNTER、强制 NoiseEvent、设置 threat_pressure，避免每次测试 G04 都重玩前 10 分钟。
- 作弊测试必须用合法 Director API 设置完整状态（敌人/幼体/阶段同步），不能只修改 phase 字符串导致状态不一致。

## 性能与日志
- UI 更新约每 0.1–0.2s 一次即可；只在状态切换时写日志，不在 `_physics_process` 每帧打印。
- Debug UI 完全不参与游戏通关条件；关闭 UI 仍应能完整游玩。
