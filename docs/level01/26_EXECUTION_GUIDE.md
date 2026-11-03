# 从今天开始的实际操作流程（给 Godot 初学者）

## 准备：10–20 分钟
1. 在 Godot 打开**当前已有灰盒的工程**，按 `F5` 确认当前启动正常；如果不能启动，先把错误通过 `15_BUG_REPORT.md` 让 Agent 修好。
2. 在 GitHub Desktop **提交一个稳定版本**，标题例如 `checkpoint: playable greybox baseline`。避免让 AI 在一个没有回滚点的场景上大改。
3. 把本包 `docs/level01/`、`prompts/level01/` 放进你现有工程根目录，不覆盖原有 `AGENTS.md`、`project.godot`。
4. 在 VS Code/Cursor 的**项目根目录**打开 Agent，复制 `prompts/level01/T00_AUDIT.md`。T00 只做审计，不应该产生大量代码更改。
5. 审查 `25_PROJECT_MAPPING.md`：它应该正确指向你现有母体、镜头、场景、输入脚本等文件。如果不对，让 Agent **只修映射**。

## 每一个任务怎么做（重复执行，但每次范围很小）
1. 打开 `14_TASK_TRACKER.md`，找到第一个未完成、依赖已完成的任务。例如 `S01`。
2. 在 Agent 里发：`请执行 prompts/level01/S01_ZONES.md；从 24_HANDOFF.md 了解现状，遵守 AGENTS.md。`。Agent 应自己读取文件，你不必复制整份 GDD。
3. Agent 提交代码后，先查看它回复的**修改文件**和**命令行检查**。如改动涉及 `.tscn`，在 GitHub Desktop 检查它是否覆盖你原有 Camera/材质/Transform。
4. 在 Godot 按 `F5`，依照任务中“你如何验收”的步骤操作。对某个参数测试时，优先通过 Inspector 调 `@export`，不急着让 AI 改代码。
5. 如果失败：先从 Debugger/Output 复制 10–30 行关键报错，或写明“在 B 区进入后脚本状态为何没有变化”；按 `15_BUG_REPORT.md` 填写，用 `prompts/level01/BUGFIX.md` 请求最小修复。**同一个问题两轮没解决，要求做独立最小复现，不继续乱改。**
6. 如果通过：在 `12_ACCEPTANCE_TESTS.md` 中记录 PASS（或任务内给的测试 ID），更新 `14_TASK_TRACKER.md` 状态为 PASS。然后在 GitHub Desktop 提交：`feat(level01): S01 zone triggers`。
7. 准备下一任务时，Agent 只读取 `24_HANDOFF.md + prompt + 任务指定规格 + 必要代码`。不要重新上传 PDF 或让它重新介绍全项目。

## 具体如何自己调参数
- 在 Godot Scene 面板点选母体、敌人、触发区等节点。
- 在右侧 Inspector 找 Agent 用 `@export` 暴露的参数（例如 `Vision Distance`, `Hearing Radius`, `Return Distance`）。
- 一次只改一个参数→`Ctrl+S`→`F5`→用相同路线测试。记录新旧数值；满意则提交 Git。
- 找不到参数时，给 Agent 说：`请只把 [变量] 暴露到 [节点] Inspector，不修改行为逻辑。告诉我具体在哪个节点调。`

## 阶段闸门怎样使用
- 空间阶段 S01–S04：完成 `M1` 才开始敌人和流程复杂化。
- 第一遭遇 F01/F02/E01/E02/E03/F03：完成 `M2` 才添加美洲豹追击。
- E04：完成 `M3` 才加入复杂守护压力与自主返回。
- G01–G04：完成 `M4` 才做最终关卡结算和节奏打磨。
- I01/I02/Q01/Q02：至少键盘两条路线成功、一次失败和一次过度追杀后果，完成 `M5`。

## 每个大阶段你应该观察到什么
- M1：已有灰盒变成可选择路线、可以藏身和真实碰撞的空间。
- M2：幼体警报后可用不同方式驱离第一只敌人，不用“必须杀死”推进。
- M3：美洲豹能调查、搜索、丢失玩家；玩家知道为什么被发现。
- M4：幼体照料优先级和自主返回可以改变玩家的行动结果。
- M5：从标题、行动、遭遇到关卡胜败与重试形成完整游玩过程。
