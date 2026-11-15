# 运行检查、命令与验收边界

- Document ID: PK-VALIDATION
- 标题：运行检查、命令与验收边界
- 文档版本：1.0
- 设计状态：UNKNOWN
- 实现状态：IMPLEMENTED
- 权威状态：调查与验证记录；不批准新玩法
- 证据来源：工具返回/隔离副本日志、源文件哈希、测试源码、历史报告
- 最后验证的 Git commit：296df9b2b67526bdf9a038cf0c8d9099790445b5
- 最后验证日期：2026-11-15（Asia/Hong_Kong）
- 相关模块：全项目
- 状态对象：本页调查/记录产物，不代表游戏功能已完成
- 验证状态：事实来源和运行/人工限制分别见正文与VALIDATION

## 安全措施

原项目启动会默认尝试摄像头/手柄，不能直接以headless代表无设备副作用。本次只复制project.godot、scripts、scenes、assets、tests到PROJECT_KNOWLEDGE/_validation/project，不复制bridge、.venv、原.godot或日志。

仅在副本中把InputGateway.start_live从true改false、PoseReceiver.port从5055改0；其他源保持原样。无场景显式覆盖start_live=true。Adapter无选中设备，环境PCM有headless门控，且副本无Python桥/解释器；只运行已检查Main/J01，不运行自动选设备的DualSense实验。

APPDATA/LOCALAPPDATA/TEMP/TMP均设为_validation下独立目录（当前进程作用域），日志也写入_validation。本知识库.gitignore只排除本目录_validation缓存，不改原.gitignore。原游戏代码、场景和文档未改。

## 已执行的准确引擎命令

工作目录C:/KAIXIN/the-dark-bite，Godot版本4.7.2.stable.official.ed1daf0bf。以下均在隔离副本，变量只为便于复查完整路径：

~~~powershell
$g = 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe'
$p = 'C:/KAIXIN/the-dark-bite/PROJECT_KNOWLEDGE/_validation/project'
$v = 'C:/KAIXIN/the-dark-bite/PROJECT_KNOWLEDGE/_validation'
& $g --headless --path $p --log-file "$v/import.log" --editor --import
& $g --headless --path $p --log-file "$v/main.log" --quit-after 12
& $g --headless --path $p --log-file "$v/territory.log" res://scenes/tests/jaguar_territory_test.tscn --quit-after 600 -- --verify-territory
~~~

| 命令 | 引擎退出码 | 观察结果 | 限度 |
|---|---:|---|---|
| --version | 0 | 4.7.2.stable.official.ed1daf0bf | 不是项目运行 |
| 副本import | 0 | 导入完成，未见脚本解析错误 | 有系统证书存储ERROR |
| 副本Main 12帧 | 0 | 启动完成 | 不覆盖live/完整玩法/视觉；有证书ERROR |
| 副本J01自验 | 0 | JAGUAR_TERRITORY_TEST: 56 checks / 0 failures | 仅数据/许可/扫掠夹具；有证书ERROR |

每次都报告“Failed to read the root certificate store”；不是全绿日志，未修改环境证书。引擎检查耗时约6.2s+1.2s+3.8s，自动运行远低于5分钟；没有启动整局回归或硬件测试。

A区J01报告no_routine_anchor:A，是设计数据中没有日常锚点的预期边界，不算自验失败；B/G可达但仍受许可/低兴趣限制。F→E→D→C、D→B、B→G连接查询通过；无AI选目标验证。

## 检查工具自身的执行结果

新采集/审查/源码目录脚本最终退出0。Windows执行策略禁止直接调用.ps1，改用已审查本地文件的ScriptBlock执行，没有修改执行策略。初次采集还遇隐藏.gitkeep需Get-Item -Force，修正后成功。

验证脚本首次因PowerShell把Godot stderr证书ERROR提升为异常而退出1，无法据此得到引擎最终码；随后将stderr作为文本记录。一次脚本作用域问题使外层在import成功后退出1，修正后复用成功import记录，仅继续Main/J01。上述是调查工具问题，不是游戏修复；每个问题修复不超过2次。没有反复执行相同失败的玩法命令。

复现入口：已存在_validation副本时先检查结果/日志，勿直接清除重建。脚本resume仅限本轮副本，不代表后续源码变更会自动刷新副本。

## Python与硬件

- python --version：PowerShell命令未找到，批次退出1。
- ./.venv/Scripts/python.exe --version：报告“No Python at …Python311/python.exe”，启动器退出103；pyvenv.cfg记3.11.5但不证明现环境可运行。
- py -0p：报告No installed Pythons found，退出0只是launcher列举命令完成。
- 原Python文件未修改，因此本轮无语法变更检查；现行Python语法/71单测/MediaPipe/UDP端到端仍UNVERIFIED，未安装修复。
- USB、rumble、自适应扳机、PCM实体效果全部UNVERIFIED；未执行haptic_usb_smoke或实验场景。

## 静态发现与人工操作

tests/tegu_encounter_test.gd:83断言model_scale=.000955，Main:89为.002。只证明静态期望不一致，没有运行该测试；不改人类场景，不将该项称已复现运行失败。

人工：F5→F2→Enter两次，核对原WASD/Space/方向键与相机/模型；自然驱离弱敌后体验旧强敌，止于THREAT_FADING；R重试，T保留关卡。J01另开测试场景F6，F4叠层，2→3→4→1、5/6，0/4测试C封路与恢复。视觉、全路线、潜行、识别、手柄反馈都由人验证，详见系统HANDOFF。

旧文档中的PASS/历史命令仅在DOCUMENT_AUDIT/DESIGN_HISTORY当来源记录，不计入上述本轮结果。

