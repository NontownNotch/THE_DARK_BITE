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
1. 常规入口仅 `docs/AI_HANDOFF.md` + 本文件的任务分级。知识库按需：参数先运行 `tools/agent_workflow.ps1 -Action param_lookup`；模块定位只查 `PROJECT_KNOWLEDGE/MODULE_CATALOG.md` 目标行或数值入口的系统表。**不默认读整个PROJECT_KNOWLEDGE、项目总纲或全仓库扫描**。
2. 如任务需要其他文件，先说明具体文件名和原因；只打开所需范围。避免反复输出整文件。
3. 一次只做一个编号任务，不提前实现下一阶段，不重构无关代码、不改依赖。
4. 尽量保持最小 diff；先修改现有小模块，不随意创建功能重叠的新模块。
5. `scenes/main.tscn` 默认由人类控制；只有任务明确允许时才修改。不要抹掉手动调整的 transform、材质、灯光。
6. 不静默下载执行未知二进制或添加 GDExtension。添加依赖/设备驱动前说明来源、许可、风险，并获得许可。
7. 对无法亲自运行的命令或实体设备测试明确写 **UNVERIFIED**；不要编造测试通过。
8. 需要架构性变更时先在 `docs/DECISIONS.md` 写最短记录；没有理由不要增加新 Markdown。

## 每个任务完成时必须
- 游戏代码/场景/运行配置变化：对关联场景运行 Godot headless import + 数帧（若可用）；Python改动做语法检查。纯文档/Agent工具任务只做对应解析、定向工具检查，无须启动游戏。准确命令和退出码写本地日志/交接，最终答复仅摘要。
- 列出最多 5 个修改文件、完成/未完成验收、仍需人类在编辑器中验证的操作。
- 更新 `docs/AI_HANDOFF.md`（最多 12 行：已完成、未通过、下一任务、关键文件、运行方式）。
- 用不超过约 **220 中文字**给出最终答复；不得粘贴全部代码/长日志，除非用户要求。
- `PROJECT_KNOWLEDGE/systems/*/DESIGN.md` 仅在玩法机制或文档记载的设计内容确实调整时更新。已有内容直接修改原段落或表项，新增设计放进对应章节。变更历史与日常接线、局部修复、调参和验收记录进交接、试玩单、本地日志或参数历史。
- 其他系统文档按实际影响更新。接口变更写相关实现文档，数值与公式沿用注册表登记流程。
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

## 数值参数同步

- 数值证据入口：`PROJECT_KNOWLEDGE/parameters/README.md`。唯一文档注册表为 `PARAMETERS.json`，公式/依赖为 `FORMULAS.json`；它们不是游戏配置，不允许据此集中化或重构运行参数。
- 修改涉及平衡、战斗、AI、移动、场景碰撞或相关输入/反馈阈值前，识别已有 **Parameter ID**；新参数分配稳定ID，重命名保留迁移别名，不因调值另建重复ID。
- 先按ID执行repo_changed、param_lookup、impact_check，按已登记路径检查定义、覆盖、运行赋值、状态修正和关联公式/测试；不要求每次全项目审查。索引缺失/来源变化/新调用链时只扩展相关范围。词法同名候选不等于相同对象，不得批量全局替换。
- 更新注册表的当前实现值、默认/覆盖关系、来源位置、验证范围和历史。运行时未测写 **UNVERIFIED**；静态推导不伪装实测，Inspector范围不伪装运行时强制限制。
- 设计确实变更时，按负责人批准来源更新正式设计值；未经确认保留UNKNOWN或PROPOSED/CONFLICT。**修Bug不能自行将修复数值批准为新正式设计**，设计状态和实现状态分别维护。
- 检查受影响关联公式的运算顺序、单位、取整、上下限、依赖和设计/实现差异；记录commit/日期、前后值、原因和批准/未确认状态，不抹掉旧值。来源哈希与验证范围均未变时复用已有证据，不重新考古；哈希相同不代表新增状态或硬件已测。
- 相关计算案例更新到 `FORMULAS.json`，交接记录影响。机制或设计内容调整且确需同步 `DESIGN.md` 的数值视图时，从注册表定向运行 `render_designs.ps1`，只生成受影响系统的标记区域。原始采集/整理脚本会覆盖补注，未经核对不要重跑。
- 仅修改文档不授权修改游戏行为；数值集中化、配置迁移、场景改造和代码重构仍须作为后续独立任务。

## 按任务分级与增量工作流

| 等级 | 范围 | 必要读取与验证 |
|---|---|---|
| FAST | 已定位单参数/简单配置，设计已确认，无关联影响或未决项 | 目标ID、来源及覆盖；定向静态/启动检查 |
| STANDARD | 局部公式、状态、玩法或模块；纯Agent工具维护 | 目标模块接口、关联参数/公式、定向回归 |
| FULL | 核心设计、新系统、跨模块重构或高风险 | 受影响系统的设计/接口与必要证据；按风险扩大回归，仍不默认全仓扫描 |

- 数值任务用 `impact_check -Scope config/local/core` 自动建议等级；设计未确认、冲突、测试失败、跨系统或意外影响自动升级FULL。工具仅保守分析已登记关系，不替代判断；新调用链/高风险需人工升级。工具任务按自身范围分级，不因索引中其他UNKNOWN条目强制全库考古。
- `repo_changed -Record`保存工作区哈希基线（含未提交/未跟踪来源），后续用 `-Snapshot`增量复查；Git基线也可用 `-Baseline <commit>`。快照仅是失效检测，不是验证通过或批准证据。
- 流程：定位→变更检测→定级→必要来源核对→最小修改→param_diff/param_validate→定向测试→按需 docs_sync→交接。仅在机制或设计内容调整且确需更新数值视图时应用 docs_sync。无参数变更跳过参数步骤。
- 工具错误不得当作“无变化”；UNVERIFIED/缺失关系/静态提取不支持均需查目标来源。运行中赋值、状态与场景实例仍须对应测试。
- 参数工具用法/简短系统索引见 `PROJECT_KNOWLEDGE/parameters/README.md`；历史只在追溯、冲突或证据失效时读取。禁止默认重跑collect/decorate/finalize。
- 常规最终答复≤约220中文字：修改、原→新（适用时）、最多5个主要文件（超出写总数和日志入口）、验证、文档同步、未决项。完整diff/证据/测试命令放 `logs/agent_workflow/`（已忽略），不复制长日志。
