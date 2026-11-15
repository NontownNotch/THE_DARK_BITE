# 数值设计知识库

- Document ID: PK-PARAMETERS-INDEX
- 版本：1.0
- 整理日期：2026-11-16；源码/运行采样日期：2026-11-15
- 基线：main@296df9b2b67526bdf9a038cf0c8d9099790445b5
- 设计状态：UNKNOWN；只有注册表中注明直接确认来源的条目可为CONFIRMED
- 实现状态：IMPLEMENTED（本数值调查文档）；游戏各条目另列

这里回答“数字是什么、来自哪里、实际用了哪个、改动会影响谁”。没有修改游戏参数，没有把数值搬到新的运行配置。原项目仍从原脚本/场景/资源读取数值，本目录JSON只供文档与生成视图使用。

## 阅读顺序

1. [历史与覆盖关系](HISTORY_AND_OVERRIDES.md)：先理解默认值为何不等于生效值。
2. 按系统阅读现有Design数值附录：[输入](../systems/input/DESIGN.md#数值档案单一注册表生成)、[母体](../systems/mother/DESIGN.md#数值档案单一注册表生成)、[世界](../systems/world/DESIGN.md#数值档案单一注册表生成)、[敌人/战斗](../systems/encounters/DESIGN.md#数值档案单一注册表生成)、[关卡](../systems/flow/DESIGN.md#数值档案单一注册表生成)、[反馈](../systems/feedback/DESIGN.md#数值档案单一注册表生成)、[表现](../systems/presentation/DESIGN.md#数值档案单一注册表生成)、[领地](../systems/territory/DESIGN.md#数值档案单一注册表生成)。
3. 用[ID索引](INDEX.md)定位；技术人员查[PARAMETERS.json](PARAMETERS.json)完整字段和[FORMULAS.json](FORMULAS.json)运算步骤/取整/限制/依赖。
4. [覆盖与验证报告](COVERAGE_AND_VALIDATION.md)说明扫描范围、命令、退出码与未验证条件。

## 当前交付与事实边界

875个注册条目，含脚本参数、复合反馈表叶项、场景/领地覆盖、技术/音频元数据及3个仅历史tree存在的巡逻参数；26个经调用语义核对的重要公式。条目数不是“875个平衡旋钮”。6758条场景数值属性完整保存在证据中，大量地形坐标/重复形状只归场景族；不复制成无意义的平衡表。

绝大多数正式设计值为UNKNOWN：没有负责人原始数值批准记录，旧文档/旧Agent报告/当前实现都不代替批准。仅用户明确重申的Godot4.7.2平台和UDP5055合同在相应ID标CONFIRMED。未知范围、单位或历史不猜测。

运行时采样417条属性，来自关闭硬件的隔离副本、INTRO阶段及另加载的J01数据；同一ID可能有多个对象上下文。复制项目已在上轮关闭start_live、把UDP改临时端口，这两个值**不**写成生产运行时最终值。其他行为状态、实际位移、Python识别、USB/PCM体感仍UNVERIFIED。VERIFIED必须同时读其范围说明。

## 单一维护规则

PARAMETERS.json是当前证据数值的唯一注册表；各系统DESIGN的标记区域和INDEX由render_designs.ps1生成，不能手工维护第二份表。FORMULAS.json只维护公式与ID依赖；案例是公式说明，不是另一套正式配置。原文档保留为历史证据，不能自动覆盖注册表。

每项保留：Parameter ID、中文/英文名、系统/类别/用途、正式设计/当前实现/运行时/默认值、单位/类型/范围/范围适用层/步长、公式及依赖、使用条件/影响模块、来源/文件/场景/节点/属性/行号、基线/验证日期、历史、独立设计/实现状态、备注。UNKNOWN表示未确认，N/A表示字段不适用。

设计状态使用CONFIRMED/PROPOSED/INFERRED/UNKNOWN/CONFLICT/DEPRECATED；实现状态独立使用NOT_IMPLEMENTED/IMPLEMENTED/PARTIAL/OVERRIDDEN/VERIFIED。暂时停用不自动等于DEPRECATED；源资源格式VERIFIED不等于其游戏效果已验证。

ID从语义模块、源文件和属性建立；场景/资源加稳定的路径摘要区分同名属性。后续字段重命名时保留旧ID和迁移别名，不因调值或重分类生成新ID。正式值变化必须留下负责人批准来源；修Bug不能自行批准新平衡。

## 调查工具

collect_parameters/collect_history/collect_binary_metadata为原始采集；decorate/finalize为本次语义整理工具，不是一键重建器，重跑可能覆盖人工补注。日常先读注册表和来源，只更新受影响ID，再运行render_designs生成视图。调查脚本不属于游戏依赖；不要在游戏中加载这些JSON，也不要清理既存未提交成果或_validation。
