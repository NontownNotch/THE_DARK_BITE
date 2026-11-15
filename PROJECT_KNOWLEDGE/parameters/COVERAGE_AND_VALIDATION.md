# 数值覆盖与验证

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
