# Task 01 — 项目基线（只发这一条）

你是这个 Godot 4.7.2 Standard 项目的 Coding Agent。先读 `AGENTS.md`、`docs/AI_HANDOFF.md`、`docs/ARCHITECTURE.md`，再只读 `project.godot` 和 `scenes/main.tscn`。不要扫描其他文件。

**目标**：确保已有静态灰盒能 F5 启动，并创建一个可隐藏的调试面板显示 `mode / state / pose / controller / feedback` 的初始状态。只添加必要脚本与节点；保留目前相机、材质、方块位置。可以为本任务**最小修改** `main.tscn`。

**验收**：F5 无报错，F1 显示/隐藏状态栏；项目在无摄像头、无 DualSense 时也能启动。运行 headless import 与几帧冒烟检查。若不能运行 Godot，明确 UNVERIFIED，给我手动 F5 步骤。

完成后更新 `docs/AI_HANDOFF.md`，列出 5 个以内修改文件，不自动 commit。
