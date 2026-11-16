# 数值设计知识库

J11当前：941ID/39公式，34个旧ID只增守护/注意消费与历史，六项生产属性实读，旧默认/场景覆盖/正式批准不变；F-J11-GUARD/ATTENTION为PROPOSED。47项整合与J10 32/J09 41/Main33/Feedback51均0失败，最终import/Main12退出0；validate68静态/设计告警、0错误。六项人工WAITING_TEST，完整路线/画面/声音体感/硬件UNVERIFIED；证据evidence/j11_integration_runtime.json，准确命令及清单logs/agent_workflow/j11-summary.json。

2026-11-16 J10当前增量：941ID/37公式；12旧ID仅增绕过消费/历史与F-J10-BYPASS关系，无默认/覆盖/正式批准变化。复用max(JaguarEncounter.chase_distance,JaguarAttack.attack_radius)，严格大于；区域复用GameplayZones A/D/E/F/G原位置/Box尺寸、母体中心点检测，不使用Probe膨胀或优先级。配置区域ID为Bypass导出字符串数组，无新数字。32项及J09 41/Main33零失败，import/Main12退出0；旧异步导演整套受帧上限截断UNVERIFIED。五项人工WAITING_TEST，完整路线/视觉/硬件UNVERIFIED；证据evidence/j10_bypass_runtime.json、logs/agent_workflow/j10-summary.json。validate零错误/26静态或批准告警；新公式PROPOSED，不代表平衡批准。

- Document ID: PK-PARAMETERS-INDEX
- 版本：1.0
- 整理日期：2026-11-16；源码/运行采样日期：2026-11-15
- 基线：main@296df9b2b67526bdf9a038cf0c8d9099790445b5
- 设计状态：UNKNOWN；只有注册表中注明直接确认来源的条目可为CONFIRMED
- 实现状态：IMPLEMENTED（本数值调查文档）；游戏各条目另列

这里回答“数字是什么、来自哪里、实际用了哪个、改动会影响谁”。没有修改游戏参数，没有把数值搬到新的运行配置。原项目仍从原脚本/场景/资源读取数值，本目录JSON只供文档与生成视图使用。

## 阅读顺序

1. 日常先用下列查询定位ID和模块，不把895行INDEX或整份注册表装入上下文。
2. 只读目标来源及覆盖链；需要语义时查目标系统DESIGN/IMPLEMENTATION/HANDOFF对应段落。
3. 覆盖歧义才查[覆盖关系](HISTORY_AND_OVERRIDES.md)；证据边界查[COVERAGE_AND_VALIDATION](COVERAGE_AND_VALIDATION.md)，历史追溯才打开history/evidence。

## 日常低 Token 入口

唯一数值索引仍是PARAMETERS.json，查询实时投影，**不另存第二套默认/覆盖/设计值**。FORMULAS.json维护关联公式。下表仅路由，不批准数值：

| 系统 | 模块/详细资料（按需） |
|---|---|
| input | InputGateway/Pose/Adapter；systems/input |
| mother | Mother/Burst/自主返回；systems/mother |
| world | 地形/导航/碰撞；systems/world |
| encounters | 感知/敌人/战斗；systems/encounters |
| territory | J01数据导航、J02记忆Utility（Main未接入）；systems/territory |
| flow | GameLoop/LevelDirector；systems/flow |
| feedback | FeedbackManager/水纹/触觉；systems/feedback |
| presentation | Camera/UI/Visual；systems/presentation |

所有命令从仓库根目录运行，Windows PowerShell 5.1+，无第三方依赖。当前Python不可用，沿用既有PowerShell生成器生态；仅进程级ExecutionPolicy，不改变全局策略。以下先定义便捷调用：

```powershell
function aw { & powershell -NoProfile -ExecutionPolicy Bypass -File tools/agent_workflow.ps1 @args }
aw -Action param_lookup -Query move_speed -Limit 2
aw -Action param_lookup -Id PAR-MOTHER-MOTHER-MOVE_SPEED
aw -Action repo_changed -Id PAR-MOTHER-MOTHER-MOVE_SPEED -Record
# 将上一步输出snapshot路径用于后续 -Snapshot；包括未提交/未跟踪来源哈希
aw -Action repo_changed -Id PAR-MOTHER-MOTHER-MOVE_SPEED -Snapshot logs/agent_workflow/snapshot-实际ID.json
aw -Action impact_check -Id PAR-MOTHER-MOTHER-MOVE_SPEED -Scope config
aw -Action param_diff -Baseline HEAD -System mother
aw -Action param_validate -Id PAR-MOTHER-MOTHER-MOVE_SPEED
aw -Action docs_sync -Id PAR-MOTHER-MOTHER-MOVE_SPEED
# 预览后应用，只生成关系闭包内系统的数值区域及ID链接索引
aw -Action docs_sync -Id PAR-MOTHER-MOTHER-MOVE_SPEED -Apply
```

六个Action共用一个脚本，默认只读（仅写ignored日志）；docs_sync必须显式-Apply。退出0表示工具执行成功，**不等于设计批准/运行通过**；错误退出2；警告、未知与完整证据在输出log路径。默认最多8条结果，-Limit控制；不需要把日志全文贴入对话。

- param_lookup返回ID、系统、文件/节点/属性、默认、覆盖、实现、正式值、依赖、验证范围/日期和Git基线；未知照录UNKNOWN。空覆盖列表只表示未登记，不宣称运行时无覆盖。
- param_diff比较注册表所有字段（含新增/删除），可用Git提交或`-Snapshot`工作区快照；不把源码改动自动推测为参数值，源码失效由repo_changed提示。
- param_validate检查ID/引用/必要字段、公式结构；只静态核对可无歧义提取的GDScript标量默认值。表达式、场景/Resource覆盖、动态赋值、单位/公式语义保留UNVERIFIED；范围仅作为文档告警，不把Inspector范围当运行clamp。不能替代Godot/行为/硬件测试。
- impact_check遍历注册依赖和公式共输入的保守闭包，分别列直接/间接、公式、系统、来源/词法候选路径；不假装有调用图或确定因果。新依赖需增量登记。按AGENTS规则自动建议FAST/STANDARD/FULL；未确认设计或跨系统升FULL。测试失败/意外影响用-TestFailed/-UnexpectedImpact升级。
- repo_changed默认比较HEAD到工作区（含暂存、未暂存、未跟踪）；-Baseline可选提交，-Snapshot比较文件SHA256。只看目标登记文件，新增未登记调用链仍UNKNOWN；不能因“无变化”省略新状态验证。快照不是测试缓存，复用证据还需同一验证范围/配置/工具版本。
- docs_sync预览影响系统；应用复用render_designs.ps1，不重跑采集/历史脚本，不改批准状态、不改注册表。生成标记区外人工文字保留，未变化视图不写入。

回归入口：`powershell -NoProfile -ExecutionPolicy Bypass -File tools/test_agent_workflow.ps1`。详细结果在logs/agent_workflow；游戏项目、存档与运行配置不参与工具回归。

## 当前交付与事实边界

当前895个注册条目（调查基线875个，J02增量20个），含脚本参数、复合反馈表叶项、场景/领地覆盖、技术/音频元数据及3个仅历史tree存在的巡逻参数；29个公式（原26个及J02记忆/效用/选择3个）。条目数不是“895个平衡旋钮”。6758条旧场景数值属性完整保存在证据中，大量地形坐标/重复形状只归场景族；不复制成无意义的平衡表。

绝大多数正式设计值为UNKNOWN：没有负责人原始数值批准记录，旧文档/旧Agent报告/当前实现都不代替批准。仅用户明确重申的Godot4.7.2平台和UDP5055合同在相应ID标CONFIRMED。未知范围、单位或历史不猜测。

运行时采样417条属性，来自关闭硬件的隔离副本、INTRO阶段及另加载的J01数据；同一ID可能有多个对象上下文。复制项目已在上轮关闭start_live、把UDP改临时端口，这两个值**不**写成生产运行时最终值。其他行为状态、实际位移、Python识别、USB/PCM体感仍UNVERIFIED。VERIFIED必须同时读其范围说明。

2026-11-16 J02另有17项默认属性隔离读取及119项定向检查，见evidence/j02_utility_runtime.json；不并入旧417条声称重采样。新增20 ID含3项仅静态调试布局；19项旧区域数值只新增消费/公式/历史关联，未调值。新正式值UNKNOWN、设计状态PROPOSED；只生成territory视图及全ID索引，未重跑原始采集。

## 单一维护规则

PARAMETERS.json是当前证据数值的唯一注册表；各系统DESIGN的标记区域和INDEX由render_designs.ps1生成，不能手工维护第二份表。FORMULAS.json只维护公式与ID依赖；案例是公式说明，不是另一套正式配置。原文档保留为历史证据，不能自动覆盖注册表。

每项保留：Parameter ID、中文/英文名、系统/类别/用途、正式设计/当前实现/运行时/默认值、单位/类型/范围/范围适用层/步长、公式及依赖、使用条件/影响模块、来源/文件/场景/节点/属性/行号、基线/验证日期、历史、独立设计/实现状态、备注。UNKNOWN表示未确认，N/A表示字段不适用。

设计状态使用CONFIRMED/PROPOSED/INFERRED/UNKNOWN/CONFLICT/DEPRECATED；实现状态独立使用NOT_IMPLEMENTED/IMPLEMENTED/PARTIAL/OVERRIDDEN/VERIFIED。暂时停用不自动等于DEPRECATED；源资源格式VERIFIED不等于其游戏效果已验证。

ID从语义模块、源文件和属性建立；场景/资源加稳定的路径摘要区分同名属性。后续字段重命名时保留旧ID和迁移别名，不因调值或重分类生成新ID。正式值变化必须留下负责人批准来源；修Bug不能自行批准新平衡。

## 调查工具

collect_parameters/collect_history/collect_binary_metadata为原始采集；decorate/finalize为本次语义整理工具，不是一键重建器，重跑可能覆盖人工补注。日常先读注册表和来源，只更新受影响ID，再运行render_designs生成视图。调查脚本不属于游戏依赖；不要在游戏中加载这些JSON，也不要清理既存未提交成果或_validation。

2026-11-16 J03增量：当前909ID/30公式（上文895/29为J02历史）；14新Routine参数为PROPOSED，18旧ID只增加消费关联，原值不变。真实地形52项0失败与14默认读取见evidence/j03_routine_runtime.json；静态提取器对新导出声明仍UNVERIFIED。只生成territory视图，人工自然节奏/Main/硬件未验证。

2026-11-16 J04增量：当前918 ID/31公式，9新参数PROPOSED、12旧参数仅消费关联；感知适配层/独立记忆与共享NoiseEvent兼容字段已实施，Main未接。43项定向与共享47项通过，9默认值隔离读取；人工验收WAITING_TEST，详见COVERAGE_AND_VALIDATION及j04_perception_runtime.json。

2026-11-16 J05：922 ID/32公式；4新调查参数PROPOSED/正式UNKNOWN，9旧ID仅消费/公式关系，旧实现值保持。32项真实地形定向检查0失败；独立默认采样evidence/j05_investigate_runtime.json，静态提取器UNVERIFIED已核源码及Godot默认。生成闭包encounters/territory/world视图（未变化文件不写），Main/视觉/硬件UNVERIFIED；环境错误与退出RID/ObjectDB警告保留。命令/范围见logs/agent_workflow/j05-summary.json。

2026-11-16 J06：925 ID/33公式；3新遭遇参数及5项专属JaguarAttack场景覆盖PROPOSED/正式UNKNOWN，20旧ID只增消费/公式/覆盖证据，旧默认不变。32项隔离定向检查0失败，参数默认/源码哈希见evidence/j06_encounter_runtime.json；param_diff/param_validate/impact_check/docs_sync退出0，41项静态提取/证据告警不冒充实测。生成影响闭包视图，仅内容变化写入；Main/母体生命扣减/视觉/完整关卡/硬件UNVERIFIED。准确命令/清单见logs/agent_workflow/j06-summary.json。

2026-11-16 J07：928 ID/34公式；3新搜索参数PROPOSED/正式UNKNOWN，28旧ID只增消费/公式/历史关联，旧默认值保持。27项真实地形检查及J06回归32项、Routine回归52项均0失败，默认/源码哈希见evidence/j07_search_runtime.json。首次同步数组嵌套使param_diff退出2，修正后五项工具及docs_sync应用退出0，63个静态/未批准警告保留；只生成关联闭包，Main/视觉/完整遍历/硬件UNVERIFIED。准确命令/文件/失败记录见logs/agent_workflow/j07-summary.json。

2026-11-16 已完成Jaguar接入Main：用户授权生产组合J01–J07，928ID/34公式不增项；93旧ID登记生产消费，46个Main导出值隔离读取，J06的5个专属攻击覆盖复用到jaguar_actor.tscn；旧默认/当前基础值/正式设计状态均保持，PROPOSED不冒充批准。F-J06保留历史并更新生产适用范围，不改公式运算。真实Main33项、Search27、母体Combat25、旧Actor44项均0失败；import/Main120帧退出0。参数五工具及docs_sync应用退出0，173静态/设计告警保留；当前源哈希/范围见evidence/jaguar_main_runtime.json。J07仍WAITING_TEST，人工视觉/完整遍历/硬件UNVERIFIED；命令/清单见logs/agent_workflow/jaguar-main-summary.json。

2026-11-16 Jaguar状态切换阻塞修复：928ID/34公式不增项，16既有ID只更新消费/来源/验证说明，所有旧默认、实现值、上下限与正式批准状态保持。689段水道全扫改等价空间索引，一次同步重选共享许可/图边检查后清空，Jaguar A*保留图成本，母体仍Dijkstra。导航32项含2667点旧许可对照、批次/独立路径一致与失效检查；Main33/Search27/Utility119/Routine52/Combat25合计288项0失败，import/Main12帧退出0。定向逻辑峰值约915→43ms，不承诺60fps；手动画面/遍历/硬件UNVERIFIED。证据parameters/evidence/jaguar_navigation_runtime.json，准确命令/源哈希/范围logs/agent_workflow/jaguar-hitch-summary.json。参数五工具退出0，validate25警告/0错误；docs_sync预览保守闭包后仅定向生成territory/world/encounters，input未重生成；旧证据恢复任务前内容。

2026-11-16 J08增量：当前937 ID/35公式；9个新导出参数PROPOSED/正式UNKNOWN，12个旧ID仅增消费/历史关系，旧默认/覆盖/批准状态保持。9项生产组合属性实读、35定向检查及254相关回归均0失败；import/Main12帧退出0；参数工具退出0，validate47静态/设计告警。实际水域依赖语义区+Routes碰撞顶面，非精确水深；七项人工WAITING_TEST，视觉/水声/硬件UNVERIFIED。当前证据evidence/j08_splash_runtime.json；旧Main/Search证据恢复任务前字节。只生成影响encounters/input/territory/world视图，不重跑采集。准确命令/文件/限制logs/agent_workflow/j08-summary.json。

2026-11-16 J09：941ID/36公式，4新StealthHealth导出项PROPOSED/正式UNKNOWN；13旧ID仅新增消费及Search.check_seconds受伤运行覆盖（默认1×.5=.5，R恢复1），原默认/场景覆盖/批准不改。41项定向与J08 35/Main33/Search27/Combat25回归0失败，import/Main12退出0；六项人工WAITING_TEST，视觉/完整遍历/硬件UNVERIFIED。参数工具0错误/32静态或设计告警；证据evidence/j09_stealth_runtime.json含4默认及来源SHA256，旧Main/Search证据保持任务前字节。只生成影响系统，未变化文件不写；准确命令与首次fixture失败见logs/agent_workflow/j09-summary.json。
