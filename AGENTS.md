# THE DARK BITE — Agent 工作规则（优先读取）

## 不可改变的产品意图
- 玩家**向黑凯门鳄母体传递意向**，不是全权驾驶。母体自主决定局部路线，并在威胁减少且离幼体过远时返回。
- 完整循环：守护 → 幼体警报 → 接近威胁 → L2+R2 威慑/攻击 → 威胁解除 → 自主返回。
- 视觉：母体/安全阴影为深青蓝，威胁为橙红。详细规格只看 `docs/PROJECT_BRIEF.md`。

## 项目固定条件
- MVP: Windows 11 / Godot **4.7.2 Standard** / GDScript / Python **3.11** / MediaPipe Pose Landmarker / USB DualSense。
- 所有实际硬件兼容性需实机验证；在未验证前不能声称自适应扳机或 HD Haptics 已完成。
- 保留可完整演示的键盘路径，硬件故障不能阻断核心流程。

## 硬性架构规则
- 不把硬件 API 写进母体行为逻辑；经 `InputGateway` 把输入规范化为意向。
- 所有震动/扳机/HD Haptics 经 `FeedbackManager`，再由 `DualSenseAdapter` 输出。
- 摄像头只在 Python 进程内读取；发送本机 UDP `127.0.0.1:5055`；Godot 不处理原始图像。
- 场景小而独立；脚本小于约 200 行为目标，不为凑行数过度拆分。参数使用 `@export` 或单一配置资源，避免散落魔法数字。
- 业务逻辑不得依赖 Windows 路径或具体 HID 库。模块接口和状态在 `docs/ARCHITECTURE.md`。
- 复杂生态导航、多敌人种类、存档、联网、性能优化和正式动物建模都不属于本次 MVP。

## 修改边界与节省 Token
1. 开始前仅读取 `docs/AI_HANDOFF.md`、当前任务所指文档和相关文件，**禁止默认全仓库扫描**。
2. 如任务需要其他文件，先说明具体文件名和原因；只打开所需范围。避免反复输出整文件。
3. 一次只做一个编号任务，不提前实现下一阶段，不重构无关代码、不改依赖。
4. 尽量保持最小 diff；先修改现有小模块，不随意创建功能重叠的新模块。
5. `scenes/main.tscn` 默认由人类控制；只有任务明确允许时才修改。不要抹掉手动调整的 transform、材质、灯光。
6. 不静默下载执行未知二进制或添加 GDExtension。添加依赖/设备驱动前说明来源、许可、风险，并获得许可。
7. 对无法亲自运行的命令或实体设备测试明确写 **UNVERIFIED**；不要编造测试通过。
8. 需要架构性变更时先在 `docs/DECISIONS.md` 写最短记录；没有理由不要增加新 Markdown。

## 每个任务完成时必须
- 对关联场景运行 Godot headless import + 运行数帧（若可用）；Python 改动做语法检查；报出准确命令和退出码。
- 列出最多 5 个修改文件、完成/未完成验收、仍需人类在编辑器中验证的操作。
- 更新 `docs/AI_HANDOFF.md`（最多 12 行：已完成、未通过、下一任务、关键文件、运行方式）。
- 用不超过约 **220 中文字**给出最终答复；不得粘贴全部代码/长日志，除非用户要求。
- **不自动 Git commit、push、覆盖用户场景或清除文件**。

## 修 Bug 时
- 先定位最短复现路径 → 判明输入/逻辑/反馈/硬件层 → 修根因 → 做回归检查。
- 优先改 1–2 个相关文件；不以大重构掩盖问题。参考 `docs/BUG_REPORT.md`。

## Git Collaboration Rules

- The human user owns Git branch management.
- Do not commit, push, merge, reset, or rebase unless explicitly requested.
- Never force push.
- Never discard uncommitted user changes.
- Before editing, inspect relevant existing changes.
- Do not overwrite manually edited Godot scenes.
- One feature or bug fix per task.
- Preserve the last working project version.
- Report modified files and verification results.
- Update docs/AI_HANDOFF.md after each task.
- Keep handoff summaries under 200 words.
- Do not add generated cache or virtual environments to version control.

## Testing Budget

- Use a risk-based testing strategy.
- Default automated testing budget: 5 minutes
  per development task.
- Prefer targeted tests over full project tests.
- Run syntax and headless startup checks first.
- Do not run full gameplay regression after
  every small code change.
- Maximum 2 automatic repair attempts per issue.
- If tests exceed the budget, stop and report.
- Never enter open-ended debugging loops.
- Never repeatedly run the same failing command
  without changing the hypothesis.
- Do not rebuild or reimport the entire project
  unless required.

## Manual Validation

- Visual quality: user validates in Godot.
- Level traversal: user validates in Godot.
- Enemy behavior and stealth: user validates.
- Controller and haptics: user validates.
- Agent provides concise reproduction steps.

## Completion

- Stop when the task's acceptance criteria are met.
- Report any unverified conditions.
- Do not expand testing scope without permission.
- Preserve existing working functionality.
