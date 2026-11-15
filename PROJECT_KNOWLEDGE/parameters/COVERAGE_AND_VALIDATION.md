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

没有装备/BUFF/难度/生命伤害修正和J02 Utility实现证据，不虚构公式。多数正式值UNKNOWN；无意义字段N/A。历史巡逻3项当前NOT_IMPLEMENTED，历史值只放history。

注册表覆盖规定字段；词法同名引用不是对象身份。代码、场景、资源、数据表及依赖应保持原哈希；本轮仅AGENTS规则、AI交接和知识库文档允许改。最终ID/公式/链接/边界检查见final_numeric_checks.json。人工可按ID在Inspector核对，先F2纯键盘；无需修改任何数字来验文档。
