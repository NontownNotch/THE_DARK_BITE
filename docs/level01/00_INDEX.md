# Level01 文档索引与执行总则

**文档版本**：1.0（游戏机制设计草案）  
**实现基线**：现有灰盒已经搭建；实际节点、脚本和完成程度**尚未知**，先由 T00 审计。  
**实施引擎**：沿用现有项目 Godot 4.x / GDScript 的稳定版本，不在本项目中随意升级。Windows MVP，后续保留 Mac 适配。  
**这一轮的排除项**：MediaPipe 识别模型、DualSense HID/高级扳机、正式美术、完整流体物理、跨平台打包。现有相关功能保留不破坏。

## 文档结构（细到开发）
1. `01_SOURCE_AND_SCOPE`：PDF 溯源及原创扩充边界。
2. `02_LEVEL_GDD`：核心玩法、体验目标、玩家选择及胜败。
3. `03_SPACE_BLUEPRINT`：七个区域、连通图、尺寸/碰撞、隐蔽、探索奖励。
4. `04_LEVEL_FLOW`：从序章到结算的事件、分支、异常通关处理。
5. `05_PERCEPTION`：视觉/水声/遮挡/最后已知位置/警戒度系统。
6. `06_ENEMY_DESIGN`：弱敌泰加蜥与强敌美洲豹行为和搜索流程。
7. `07_ATTACK_AND_STEALTH`：攻击、潜行风险、掩体、脱离、反馈时机。
8. `08_GUARDIANSHIP`：幼体安全、威胁压力、过度追杀、母体自主回归。
9. `09_DIRECTOR_AND_OUTCOMES`：LevelDirector、门控、检查点、结算。
10. `10_TECH_ARCHITECTURE`：Godot 节点、代码契约、信号与扩展隔离。
11. `11_BALANCE_PARAMETERS`：调参初值与可观测指标。
12. `12_ACCEPTANCE_TESTS`：分功能手动验收与机器测试期望。
13. `13_REGRESSION`：每轮任务必须回归的少量关键用例。
14. `14_TASK_TRACKER`：任务拆分、依赖、完成记录（手动勾选）。
15. `15_BUG_REPORT`：报错信息模板及分层定位。
16. `16_AGENT_WORKFLOW`：省 Token、Git、人/AI 编辑边界与回合格式。
17. `17_EXPANSION_BACKLOG`：未来复杂生态、关卡和正式版架构。
18. `18_PLAYTEST`：体验者观察与复盘表。
19. `19_DECISION_LOG`：项目重大变更决策。
20. `20_TECH_REFERENCES`：Godot 可用 API 和注意点。
21. `21_GAMEPLAY_DEBUG_SPEC`：关卡 F1 调试 UI 与测试入口。
22. `22_SCENE_OWNERSHIP`：现有灰盒和 Agent 的修改边界。
23. `23_MILESTONE_GATES`：阶段闸门与降级条件。
24. `24_HANDOFF`：下一任务最小上下文。
25. `25_PROJECT_MAPPING`：T00 生成的实际场景/路径映射，初始为待填写模板。

## 让 Agent 读文件的方式
- 每次先读 `AGENTS.md`（若存在）、`24_HANDOFF.md`、**该任务指定的 1–3 个规格文件**和**本任务触及的代码**。
- **禁止默认阅读全部 25 份文档、全部场景、全部 PDF**；原始 PDF 已摘录在 `01_SOURCE_AND_SCOPE.md`，大方向有歧义时才回看原件。
- 任务说明中的路径为**推荐的新模块路径**，不是要求重建你现有已工作系统。以 T00 的 `25_PROJECT_MAPPING.md` 为准。
- 每个任务结束必须做 **Godot headless 检查 + F5 人工验收 + 回归检查**。自动检查通过不等于已经真实玩通。

26. `26_EXECUTION_GUIDE`：零基础从复制文件、发 Agent 到每项 F5 验收和 Git 提交的逐步流程。
