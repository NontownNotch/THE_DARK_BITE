# Agent 协作与节省 Token 工作流程

## 1. 一次任务的一次回合
1. **你**：F5 运行当前稳定关卡，Git 提交，复制 `prompts/level01/TXX...md` 给 AI。
2. **Agent**：读取 `AGENTS.md`、`24_HANDOFF.md`、任务中指定的 1–3 个规格文件及相关代码；只改必要路径。
3. **Agent**：按 Godot 命令行运行导入和有限帧启动测试（如环境允许）；新增/变更逻辑尽量有最小测试脚本；输出简短 diff 摘要。
4. **你**：按任务给出的 3–6 个操作 F5 人工验收；结果只填 PASS/FAIL；失败用 BUGFIX，不进入下一个任务。
5. **你**：GitHub Desktop 查看 diff，确认用户改过的镜头/材质/位置未被覆盖，提交稳定版本。
6. **Agent**：更新 `24_HANDOFF.md`、`14_TASK_TRACKER.md` 和有必要的 `25_PROJECT_MAPPING.md`，不要自动 commit。

## 2. 一般 Agent 启动句（低 Token）
`按 prompts/level01/TXX_...md 执行。先读 docs/level01/24_HANDOFF.md，再只读任务指定文档和涉及文件。不要全仓库扫描，不要重复看原PDF。改完最小检查并给我手测步骤。`

## 3. 禁止反复消耗上下文
- 不让 Agent 每一轮读取 25 份规格、全部 PDF、所有纹理/模型文件。
- 不在回复中复制完整代码或整份 Markdown，只列出变更文件与测试结论。
- 避免无意义“优化项目”“检查所有脚本”“重构为完美架构”。
- 明确“保留用户手动灰盒摆放与颜色”；仅在确需更改具体节点时提出 diff。
- 不要同时让两个 Agent 修改同一个 `.tscn`；复杂并行可用 Git Worktree，但初期单 Agent + 人工提交最简单。
- Bug 两轮没有解决：停止试错、做最小隔离重现，不再直接修改三个以上不相关脚本。

## 4. 读文件优先级（按大小）
`24_HANDOFF.md → 当前 prompt → 相关规格 1–3 份 → 当前实现文件 → 必要错误日志`。只在概念矛盾时查 `01_SOURCE_AND_SCOPE` / 原 PDF。

## 5. AI 交付格式（建议 200–350 字）
`已完成 [任务]；修改/创建 [最多 8 个文件]；自动检查 [命令+PASS/FAIL/UNVERIFIED]；请你 F5 测 [3–6 步]；已知限制 [最多3条]；下一任务 [ID]。` 不贴长日志。

## 6. 每个人必须知道的 Godot 修改方式
- 手动：Scene 面板选节点 → Inspector 改 `@export` 的速度/距离/视角参数 → 保存 → F5。
- Agent：GDScript 与独立子场景模块；必须告诉你哪个节点上有参数。
- 视觉：你可以改变地图材质、照明、镜头，但不要在 Agent 正改 `Level01.tscn` 时并行保存同一文件。
- 出现逻辑错误：Godot Debugger 中复制脚本、行号、错误文本到 BUG_REPORT。
