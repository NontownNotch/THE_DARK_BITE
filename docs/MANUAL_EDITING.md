# MANUAL_EDITING — 不会编程也能自己修改、添加与排错

## A. 修改视觉（你最适合亲自做）
1. Godot 左侧 **FileSystem** 里双击 `scenes/main.tscn`。
2. 左侧 **Scene** 树点击对象（例如 `MotherPlaceholder` 或 `EnemyPlaceholder`）。
3. 右侧 **Inspector** 修改 `Transform > Position / Rotation / Scale`。先只改一个值，按 `Ctrl+S` 保存，再按 **F6** 运行当前场景（有需要用 F5 运行主场景）。
4. 改颜色：选择物体 → `Geometry > Material Override`（当前已设材料）→ 点进材质 → `Albedo > Color`。建议备份材质为单独 `.tres` 文件后再复用，不要无意共享同一个 Material 资源导致所有对象颜色一起改变。
5. 改镜头：选择 `MainCamera`，在 3D 视图拖动或 Inspector 调整位置/旋转。避免改节点名：脚本之后可能依赖它。

## B. 修改交互数值（不写 GDScript）
- 让 Agent 使用 `@export var movement_speed: float = ...`、`@export var return_distance: float = ...` 等导出参数。
- Godot 场景树选中挂脚本的母体或行为节点 → Inspector 可以直接调整数值（如移动速度、触发半径、转向速度）。
- 改一个参数 → F5 体验 → 记下数值与感受 → 满意后 GitHub Desktop 提交。不要同时乱改 6 个参数。
- 若参数没有暴露，不必自己改复杂代码，可对 Agent 说：**“只将 `mother.gd` 的 `return_distance` 暴露到 Inspector，不改行为算法；完成后告诉我在哪个节点调整。”**

## C. 添加新内容（等独立场景建立后）
- 给场景增加新的障碍：在场景树中选根节点，点击 `+`，添加 `MeshInstance3D`，在 Inspector 给它设 `BoxMesh`，修改 Position/Scale；为真实碰撞加 `StaticBody3D + CollisionShape3D`，没有碰撞的网格只会被穿过。
- 复制已完成的敌人：将 `scenes/enemy.tscn` 从 FileSystem 拖入主场景成为实例；**先确认 AI 没有在代码里写死只有一个 enemy 节点**。第 3 天 MVP 不建议增加第二只独立 AI。
- 添加音效：选目标节点加 `AudioStreamPlayer3D`，赋予支持的 `.ogg`/`.wav` 文件；让 Agent 将其与 `FeedbackManager` 事件连接，而不是把声音代码散落到多个脚本。
- 在 Agent 工作时**不要同时编辑同一个 `.tscn` 文件**；先保存并告知“我刚改了 main.tscn 的相机，请勿覆盖”。

## D. 出错时怎么找资料
1. 按 F5 出错 → Godot 下方切到 **Debugger > Errors** 或 **Output**。
2. 双击报错的 `file.gd:行号`，记录具体行号和错误文本（优先复制而非截图）。
3. 区分问题层：**Pose** 看 Python 终端；**DualSense** 看 `experiments/dualsense_test.tscn`；**动作/状态** 看 F1 调试条；**画面** 看场景节点与 Inspector；**导出** 看 exe 运行日志。
4. 填写 `docs/BUG_REPORT.md`，发给 Agent 连同 `prompts/BUG_FIX.md`；只发最短相关日志，避免消耗大量 Token。
5. 修好后先跑同一复现路径，再跑一遍键盘完整循环与失联测试，最后 Git 提交。

## E. 安全回滚
- 每次通过关键验收，在 GitHub Desktop 填写提交标题，例如 `feat: pose direction bridge` → Commit。要撤销最近一次失败改动，先在 GitHub Desktop 查看 **Changes** 中逐文件差异；确认该文件没有你想保留的手动修改后再 Discard Changes。
- 不要误用永久删除、强制 reset 或删除整个项目目录。遇到无法判断的 Git 改动时，让 Agent **解释 diff，不要让它自动执行删除指令**。
