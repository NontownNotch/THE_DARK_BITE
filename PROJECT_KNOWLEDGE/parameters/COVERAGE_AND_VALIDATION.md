# 数值覆盖与验证

## 2026-11-16 J10增量
941ID/37公式；12旧ID仅登记新消费、F-J10-BYPASS关系与历史，无旧值/覆盖/正式批准变化。追击距离和JaguarAttack半径按实际实例取max，严格大于，默认max(12,2.5)=12m；A/D/E/F/G体积沿原位置/尺寸，逐个中心点contains_point，忽略区域优先级与Probe尺寸。公式PROPOSED、正式UNKNOWN；计算例：D→B→G且隐藏/无直接追击、>12m可绕过，等于12m或只退到B拒绝。32定向/J09 41/Main33零失败，import/Main12退出0；旧异步导演两次帧上限未完成摘要，整套UNVERIFIED。五项人工WAITING_TEST，实际走通/视觉/硬件UNVERIFIED。新证据evidence/j10_bypass_runtime.json含生产阈值及来源哈希，旧Main/J09证据恢复原字节；工具错误与最终退出码见logs/agent_workflow/j10-summary.json。

- Document ID: PK-NUMERIC-COVERAGE；版本1.0；整理/核查2026-11-16
- 基线296df9b；设计状态UNKNOWN；实现状态IMPLEMENTED（调查产物）
- 源码与运行采样日期2026-11-15；正式设计批准与实现证据分开。

## 覆盖

复用335文件基线，对315个文本文件逐行扫描，涵盖全部60份GDScript、21份Python、9个文本场景、project.godot、3个JSON、18份.import、其余工具/配置和120份旧文档。测试、日志、版本号、资源索引和坐标不直接当平衡参数。

875个注册条目，26个重要公式，6758条完整场景数值属性。重复地形摆放归属性族，未造数千个平衡旋钮。28项二进制/导入检查涵盖8个WAV、2个GLB、18份.import。蜥蜴3个动画最后时间关键帧约1.6/1.6/1.633333秒，播放当前禁用；鳄无动画。WAV实际长度/格式由文件头读取，不拿烘焙目标代替实际长度。

未发现CSV、独立.tres、Shader源码、Curve/Gradient或文本Animation资源。模型权重、像素、压缩码流和骨骼矩阵不当平衡参数；保留路径/哈希/结构，不声称逐一解释了每个二进制数。

| evidence文件 | 内容 |
|---|---|
| source_coverage.json | 各文本文件行数、数字行数、原哈希 |
| numeric_occurrences.jsonl | 普通变量、函数字面量、公式、配置、测试/调试数字行 |
| document_numbers.jsonl | 历史文档/提示词数字声明，默认无批准权威 |
| scene_numeric_properties/families.json | 文件/节点/Resource/属性/行号及重复属性族 |
| declaration_history.json | 692条声明增删表达式 |
| scene_parameter_history.json | 225条同文件/节点/属性变更；改名连续性UNKNOWN |
| numeric_history.jsonl | 本地48可达提交中代码/场景/测试/文档等46049条数字diff |
| runtime_samples.json | 417条属性采样；281个脚本参数ID匹配到实例上下文，另有引擎/碰撞值 |
| binary_and_import_numeric_summary.json | WAV头、GLB时间accessor、导入选项 |

## 运行检查

使用上轮隔离副本；scripts/scenes/assets/project.godot与基线核对，只有副本已存在的start_live=false、UDP临时端口0为隔离差异。二者不录为生产最终值。新增numeric_probe.gd只在被忽略的副本读取属性，不驱动移动/攻击，不启动Python或设备。

准确命令（工作目录为项目根）：

~~~powershell
$g = 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe'
$p = 'C:/KAIXIN/the-dark-bite/PROJECT_KNOWLEDGE/_validation/project'
$v = 'C:/KAIXIN/the-dark-bite/PROJECT_KNOWLEDGE/parameters/_validation'
$env:NUMERIC_REPORT_PATH = 'C:/KAIXIN/the-dark-bite/PROJECT_KNOWLEDGE/parameters/evidence/runtime_samples.json'
& $g --headless --path $p --log-file "$v/import.log" --editor --import
& $g --headless --path $p --log-file "$v/probe.log" --script res://numeric_probe.gd
~~~

APPDATA/LOCALAPPDATA/TEMP/TMP也设为本轮_validation下独立目录。import退出0、probe退出0，417 property samples、phase=0；两次均有Failed to read the root certificate store，未称全绿。自动运行约6秒，未重跑完整玩法或旧J01的56项；上轮结果不计本轮。

VERIFIED只指限定的属性读取/资源头。理论4.5m/s、冷却例子属于静态计算，不是实际运动测量。其他状态、视觉、通行、潜行、Python/摄像头、USB/扳机/PCM实体效果UNVERIFIED。Python文件未改，语法变更检查N/A；解释器失效沿用上轮证据，未安装/修复或重跑Python。

## 限制与验收

调查基线没有装备/BUFF/难度/生命伤害修正和J02 Utility实现证据；下述J02是之后按用户要求新增的实现，不回写为历史事实。多数正式值UNKNOWN；无意义字段N/A。历史巡逻3项当前NOT_IMPLEMENTED，历史值只放history。

注册表覆盖规定字段；词法同名引用不是对象身份。代码、场景、资源、数据表及依赖应保持原哈希；本轮仅AGENTS规则、AI交接和知识库文档允许改。最终ID/公式/链接/边界检查见final_numeric_checks.json。人工可按ID在Inspector核对，先F2纯键盘；无需修改任何数字来验文档。

## J02 开发增量 · 2026-11-16

上文为数值调查任务的历史写入边界；当前用户已授权J02开发。新增记忆/选择器/隔离测试，旧玩法与数值保持。20个新ID、19个旧字段消费关联和3条公式均增量写入，保留原条目/覆盖/历史。17项默认值由独立fixture读取，3项新调试布局运行值UNVERIFIED；不宣称完整巡逻、Main、平衡、视觉或硬件完成。

项目根准确命令及退出码：

- `& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --editor --import` →0。
- `& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . res://scenes/tests/jaguar_utility_test.tscn --quit-after 12` →0。
- `& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --script tests/jaguar_utility_test.gd --quit-after 600` →0，119项/0失败；17项属性输出见evidence/j02_utility_runtime.json。
- `& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . res://scenes/main.tscn --quit-after 12` →0。

输出仍有证书库、用户日志及editor_settings权限错误，import另提示忽略既存_validation嵌套工程；无脚本错误，不称全绿。Python未改，无语法检查；不跑全套回归。三种种子序列来自可控地图double，真实地形只验证候选可达/C碰撞排除；模拟到达未移动角色。

文档生成命令：`& ([scriptblock]::Create([IO.File]::ReadAllText((Resolve-Path PROJECT_KNOWLEDGE/parameters/render_designs.ps1)))) -Systems territory` →0；仅1个系统Design和全895项索引生成，其余7系统Design SHA256不变。直接执行.ps1被本机执行策略拒绝，改为加载已读取的本地脚本文本，未更改系统执行策略；未运行原始采集/整理脚本。

PowerShell JSON一致性检查→0：895个唯一Parameter ID、29公式，无悬空依赖；3条新公式的参数反向关联完整；与HEAD基线比较，旧875条current_implementation_value全部保持原值（包括19项新增消费的区域字段）。原值/旧历史/默认与Resource覆盖链保留，新实现以200fad2基线加未提交J02标记。数值注册表从未被游戏加载。

2026-11-16 J03：新增14ID/1公式，909ID/30公式；18旧ID仅增消费/历史，旧值不变。隔离读取14默认，真实地形52项0失败；静态param_validate无错误但29告警，14导出声明提取不支持，已按源码及运行采样核对；工具runtime的UNVERIFIED保留，不代替人工验收。完整命令/退出码见logs/agent_workflow/j03-summary.json。

2026-11-16 J04：918 ID/31公式。新增9个Jaguar专属默认/继承覆盖ID（18/120/0.7等均PROPOSED，正式UNKNOWN），12个旧ID只加消费/公式关联、旧值保持。evidence/j04_perception_runtime.json为隔离默认读取；43项感知测试+共享47项通过，视觉/硬件/Main感知接入UNVERIFIED。param_validate零错误，静态提取器不支持新导出/_init覆盖声明，已核对源码并用Godot读默认；不以工具UNVERIFIED冒充运行通过。只生成闭包encounters/world视图和INDEX；未重跑采集。完整命令/日志见logs/agent_workflow/j04-summary.json。

2026-11-16 J05：922 ID/32公式；4新调查参数PROPOSED/正式UNKNOWN，9旧ID仅消费/公式关系，旧实现值保持。32项真实地形定向检查0失败；独立默认采样evidence/j05_investigate_runtime.json，静态提取器UNVERIFIED已核源码及Godot默认。生成闭包encounters/territory/world视图（未变化文件不写），Main/视觉/硬件UNVERIFIED；环境错误与退出RID/ObjectDB警告保留。命令/范围见logs/agent_workflow/j05-summary.json。

2026-11-16 J06：925ID/33公式；3新候选ID，20旧ID原值保持并关联F-J06-ENCOUNTER，5项JaguarAttack专属场景覆盖与原Main默认分列。32项隔离检查0失败；默认读取/源码SHA256及范围见evidence/j06_encounter_runtime.json，未验证Main接入/HP扣减/视觉/全关卡/硬件。参数工具零错误、41告警保留（含静态提取不支持/动态覆盖范围）；新状态由定向测试核对，不以源码哈希相同代替测试。广义查询路径错误已改为20个目标ID；增量核对23条变化、新公式正反关系及旧值未变。初始实验台许可范围问题和闪避取消断言已修正；权限/证书/退出资源告警仍在。准确命令、退出码与完整文件清单见logs/agent_workflow/j06-summary.json。

2026-11-16 J07：928 ID/34公式；3新搜索参数PROPOSED/正式UNKNOWN，28旧ID只增消费/公式/历史关联，旧默认值保持。27项真实地形检查及J06回归32项、Routine回归52项均0失败，默认/源码哈希见evidence/j07_search_runtime.json。首次同步数组嵌套使param_diff退出2，修正后五项工具及docs_sync应用退出0，63个静态/未批准警告保留；只生成关联闭包，Main/视觉/完整遍历/硬件UNVERIFIED。准确命令/文件/失败记录见logs/agent_workflow/j07-summary.json。

2026-11-16 已完成Jaguar接入Main：用户授权生产组合J01–J07，928ID/34公式不增项；93旧ID登记生产消费，46个Main导出值隔离读取，J06的5个专属攻击覆盖复用到jaguar_actor.tscn；旧默认/当前基础值/正式设计状态均保持，PROPOSED不冒充批准。F-J06保留历史并更新生产适用范围，不改公式运算。真实Main33项、Search27、母体Combat25、旧Actor44项均0失败；import/Main120帧退出0。参数五工具及docs_sync应用退出0，173静态/设计告警保留；当前源哈希/范围见evidence/jaguar_main_runtime.json。J07仍WAITING_TEST，人工视觉/完整遍历/硬件UNVERIFIED；命令/清单见logs/agent_workflow/jaguar-main-summary.json。

2026-11-16 Jaguar状态切换阻塞修复：928ID/34公式不增项，16既有ID只更新消费/来源/验证说明，所有旧默认、实现值、上下限与正式批准状态保持。689段水道全扫改等价空间索引，一次同步重选共享许可/图边检查后清空，Jaguar A*保留图成本，母体仍Dijkstra。导航32项含2667点旧许可对照、批次/独立路径一致与失效检查；Main33/Search27/Utility119/Routine52/Combat25合计288项0失败，import/Main12帧退出0。定向逻辑峰值约915→43ms，不承诺60fps；手动画面/遍历/硬件UNVERIFIED。证据parameters/evidence/jaguar_navigation_runtime.json，准确命令/源哈希/范围logs/agent_workflow/jaguar-hitch-summary.json。参数五工具退出0，validate25警告/0错误；docs_sync预览保守闭包后仅定向生成territory/world/encounters，input未重生成；旧证据恢复任务前内容。

2026-11-16 J08增量：当前937 ID/35公式；9个新导出参数PROPOSED/正式UNKNOWN，12个旧ID仅增消费/历史关系，旧默认/覆盖/批准状态保持。9项生产组合属性实读、35定向检查及254相关回归均0失败；import/Main12帧退出0；参数工具退出0，validate47静态/设计告警。实际水域依赖语义区+Routes碰撞顶面，非精确水深；七项人工WAITING_TEST，视觉/水声/硬件UNVERIFIED。当前证据evidence/j08_splash_runtime.json；旧Main/Search证据恢复任务前字节。只生成影响encounters/input/territory/world视图，不重跑采集。准确命令/文件/限制logs/agent_workflow/j08-summary.json。

2026-11-16 J09：941ID/36公式，4新StealthHealth导出项PROPOSED/正式UNKNOWN；13旧ID仅新增消费及Search.check_seconds受伤运行覆盖（默认1×.5=.5，R恢复1），原默认/场景覆盖/批准不改。41项定向与J08 35/Main33/Search27/Combat25回归0失败，import/Main12退出0；六项人工WAITING_TEST，视觉/完整遍历/硬件UNVERIFIED。参数工具0错误/32静态或设计告警；证据evidence/j09_stealth_runtime.json含4默认及来源SHA256，旧Main/Search证据保持任务前字节。只生成影响系统，未变化文件不写；准确命令与首次fixture失败见logs/agent_workflow/j09-summary.json。
