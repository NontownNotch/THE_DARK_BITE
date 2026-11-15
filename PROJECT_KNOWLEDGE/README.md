# THE DARK BITE 项目知识库

- Document ID: PK-INDEX
- 标题：THE DARK BITE 项目知识库
- 文档版本：1.0
- 设计状态：CONFLICT
- 实现状态：IMPLEMENTED
- 权威状态：调查结论；仅明确标注的本次用户要求具有设计确认权威
- 证据来源：本次用户指令、319个Git跟踪文件、16个ignored证据、48个提交、三路只读调查、隔离验证
- 最后验证的 Git commit：296df9b2b67526bdf9a038cf0c8d9099790445b5
- 最后验证日期：2026-11-15（Asia/Hong_Kong）
- 相关模块：全项目
- 状态对象：本页调查/记录产物，不代表游戏功能已完成
- 验证状态：事实来源和运行/人工限制分别见正文与VALIDATION

这是一个让玩家向黑凯门鳄母体传递意向、守护幼体的3D游戏原型。当前可以体验教学、弱敌接近与驱离、旧版美洲豹调查/追击/脱离；完整自主回归与胜败结算还没有在默认主流程中闭合。新美洲豹领地系统已有独立的数据/导航及J02记忆/效用选点验证，尚未执行新日常行为或取代主游戏中的旧美洲豹；当前J02人工WAITING_TEST。

这份知识库重建的是“证据及其限度”，没有宣布任何历史方案为新正式设计，也没有修复游戏代码。

## 从哪里开始

日常Agent从 `docs/AI_HANDOFF.md` 及[按需工具/系统索引](parameters/README.md#日常低-token-入口)开始；下表是深入调查路线，**不要求每任务依次读取**。历史与evidence只用于冲突、追溯或证据失效；不要整库加载。

2026-11-16数值调查增量：[数值入口](parameters/README.md)、[Parameter ID索引](parameters/INDEX.md)、[覆盖与验证](parameters/COVERAGE_AND_VALIDATION.md)。各系统DESIGN已有从单一注册表生成的数值附录；本轮不改游戏参数。

| 读者 | 建议阅读 |
|---|---|
| 项目负责人 | 本页 → [当前正式设计](CURRENT_DESIGN.md) → [实际实现](CURRENT_IMPLEMENTATION.md) → [未解决问题](OPEN_QUESTIONS.md) |
| 游戏设计Agent | CURRENT_DESIGN → [设计演变](DESIGN_HISTORY.md) → [差异表](DESIGN_IMPLEMENTATION_GAPS.md) → systems下各DESIGN |
| Godot开发Agent | [交接](HANDOFF.md) → [模块清单](MODULE_CATALOG.md) → [架构](GODOT_ARCHITECTURE.md) → 目标系统IMPLEMENTATION/HANDOFF |
| 测试/审查Agent | [验证](VALIDATION.md) → [完整性](COMPLETENESS_REPORT.md) → [文档审计](DOCUMENT_AUDIT.md) → REVIEW |

## 知识库导航

- 安全与阶段记录：[阶段01](PHASE_01_SAFETY.md)、[阶段02盘点](PROJECT_STRUCTURE.md)、[进度](PROGRESS.md)。
- 历史与交叉验证：[逐份文档审查](DOCUMENT_AUDIT.md)、[设计历史](DESIGN_HISTORY.md)、[当前设计](CURRENT_DESIGN.md)、[当前实现](CURRENT_IMPLEMENTATION.md)、[差异](DESIGN_IMPLEMENTATION_GAPS.md)。
- 技术资料：[场景目录](SCENE_CATALOG.md)、[模块清单](MODULE_CATALOG.md)、[Godot架构](GODOT_ARCHITECTURE.md)、[接口](INTERFACES.md)、[全部代码用途](SOURCE_CATALOG.md)。
- 系统知识库：下列每个目录都包含 DESIGN.md（普通语言）、IMPLEMENTATION.md（源码事实）、HANDOFF.md（边界/验收/接手）。
  - [输入与校准](systems/input/DESIGN.md)
  - [母体运动与自主性](systems/mother/DESIGN.md)
  - [地图、遮蔽与导航](systems/world/DESIGN.md)
  - [感知、敌人与战斗](systems/encounters/DESIGN.md)
  - [新美洲豹领地模块](systems/territory/DESIGN.md)
  - [关卡、守护与结果](systems/flow/DESIGN.md)
  - [声音与触觉](systems/feedback/DESIGN.md)
  - [镜头、模型与界面](systems/presentation/DESIGN.md)
- 可复查证据：evidence目录保存逐文件大小/哈希、逐文档Git修订、代码符号、全部场景节点声明、Git refs/reflog/历史、GLB元数据、验证结果。
- [完整目录](DIRECTORY.md)；采集与审查生成脚本只写本目录；[验证脚本](run_validation.ps1)使用隔离副本。

生成脚本用于本次证据采集，不是最终知识库的一键重建器：重跑可能覆盖本目录生成报告、丢失之后补写的审查说明。后续会话应先读PROGRESS/HANDOFF，按需增量更新；不要盲目重跑或清理_validation。

## 如何理解状态

设计状态与实现状态分开。CONFIRMED仅用于本次用户直接重申的要求；PROPOSED为明确建议；UNKNOWN为没有批准来源；CONFLICT为证据相互冲突；DEPRECATED须有明确废弃证据，本轮不把“暂缓/关闭”擅定为废弃。

系统页的实现状态始终描述该系统当前原型代码范围，三类页面使用同一状态；未人工验收不会单独把HANDOFF降成PARTIAL。运行、视觉、硬件验收另列“验证状态”，其范围以正文为准。通用调查报告的实现状态标的是文档调查产物，不能当游戏代码完成度；CURRENT_DESIGN/CURRENT_IMPLEMENTATION/GAPS/OPEN_QUESTIONS标的是游戏整体设计与实现。每份正式文档另列“状态对象”。

NOT_STARTED/PARTIAL/IMPLEMENTED描述该标的存在程度；VERIFIED只覆盖明确列出的检查条件；BLOCKED是具体外部阻碍。旧tracker PASS不自动变成当前VERIFIED。evidence原始数据、脚本和进度便笺不是设计批准文书，调查完成度见PROGRESS。

证据层级：本次用户原文 > 可复核源码/场景/Git实现事实（只能证明实现）> 有具体出处的历史记录 > 推断/提案。没有原始PDF、聊天或设备复测支持时，清楚保留UNKNOWN/UNVERIFIED。

