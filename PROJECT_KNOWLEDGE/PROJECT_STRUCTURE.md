# 第二阶段：完整项目结构与盘点

- Document ID: PK-P02
- 标题：第二阶段：完整项目结构与盘点
- 文档版本：1.0
- 设计状态：UNKNOWN
- 实现状态：IMPLEMENTED
- 权威状态：调查结论；仅明确标注的本次用户要求具有设计确认权威
- 证据来源：rg --files --hidden --no-ignore、git ls-files、file_inventory.json、源码与资源解析
- 最后验证的 Git commit：296df9b2b67526bdf9a038cf0c8d9099790445b5
- 最后验证日期：2026-11-15（Asia/Hong_Kong）
- 相关模块：全项目
- 状态对象：本页调查/记录产物，不代表游戏功能已完成
- 验证状态：事实来源和运行/人工限制分别见正文与VALIDATION

## 盘点边界与数量

调查基线：319个Git跟踪文件；另外16个ignored模型/日志/诊断脚本，共335个非缓存文件。原目录中未跟踪但未忽略的文件在调查前为0。新增知识库不计入原项目数量。

包括120份Markdown、60份GDScript、21份Python、1份PowerShell、9份tscn、60份脚本UID、18份导入描述、8份WAV、3份OGG、1份MP3、2份GLB、4份PNG、2份task模型、3份JSON、2份依赖文本、10份日志及配置/占位文件。代码/工具合计82份，行数按换行分割，末尾空行可能比编辑器多1行。

明确排除.git对象正文、.godot、.venv、__pycache__、builds、node_modules等自动产物；仅读取.venv/pyvenv.cfg定位解释器问题。Git对象通过只读Git命令查询。logs虽被忽略，但作为历史运行证据保留；模型仅检查存在、大小、哈希，不执行或重新下载。

完整逐文件清单：[FILE_INVENTORY](evidence/FILE_INVENTORY.md)，结构化版本：[file_inventory.json](evidence/file_inventory.json)。没有仅依文件名推断模块已完成。

## 目录如何分工

| 路径 | 经内容核对的用途 |
|---|---|
| project.godot | 主入口/渲染配置；没有Autoload和序列化InputMap |
| scenes/main.tscn | 主游戏组合；人为编辑的灯光、模型变换、材质保留 |
| scenes/level01 | 地形、遮挡装饰、七区、独立领地数据 |
| scenes/tests | 感知与J01领地夹具；不是正式关卡切换目标 |
| scenes/HapticLab.tscn | 独立触觉实验入口，运行时创建UI |
| scripts/core | 输入规范化与游戏组合/旧交互状态 |
| scripts/behavior | 母体、动作、弱敌、旧强敌及展示层 |
| scripts/level01 | 导演、战斗、感知、噪声、区域、航点、相机、领地数据及调试 |
| scripts/input | Godot硬件适配/UDP/自有桥接会话 |
| scripts/feedback | 语义反馈与触觉参数Resource |
| scripts/ui | 目标、调试/预览、实验台界面 |
| bridge | Python采集/纯计算/Windows HID与WASAPI输出；requirements与历史锁表 |
| assets/models/animals | 鳄与蜥蜴GLB/纹理；没有美洲豹正式模型 |
| assets/haptics | 来源录音、衍生WAV、烘焙记录和旧水类对照 |
| assets/audio、assets/textures、config | 当前仅占位；不能据目录名说有独立配置或音效系统 |
| experiments | Task02 DualSense单场景诊断；不在主流程中 |
| tests | 22个GDScript测试、7个Python测试/设备smoke文件 |
| tools | Windows冒烟、离线解码、离线触觉烘焙（后两者会写产物） |
| docs、prompts | 起步MVP、Level01、Jaguar三代文档/执行提示；逐份审查见DOCUMENT_AUDIT |
| logs（ignored） | 旧v1姿态日志与两个临时诊断脚本；不是现行v3工具 |

## 未发现的类别

无addons目录/启用插件/GDExtension/submodule配置、CSV/XLSX数据表、独立.tres、.gdshader/.shader、export_presets.cfg、存档文件格式、正式场景切换实现。这里指本仓库可访问源内容，不声称其他电脑/编辑器账户没有插件或发布包。

资源主要为tscn内嵌SubResource、脚本preload/new和GLB/音频。60个UID用于Godot稳定脚本标识；18份.import为源导入描述，其缓存目标在.godot不计入源资产。无额外Agent规则/本地技能/聊天导出；只发现根AGENTS.md。

## 模型与素材

GLB头/JSON块只读解析：鳄3个节点、1网格、无skin/动画；蜥蜴110节点、3网格、1skin、3动画（ATAC/idle/WALK.002）。实际AnimalVisual禁用AnimationPlayer，不能将内嵌片段当已接入动作。两者generator为Sketchfab导出器，版权字段空；没有发现对应许可原文，来源授权UNKNOWN。

SOURCES.json中4个录音的本地SHA256全部匹配；许可证只是本地清单声明：kurt两条CC-BY-3.0，rubberduck和Joao_Janz各CC0。未在线复核，未新增下载。衍生5种WAV是触觉代理，不是动物/根系实测振动；旧三种水WAV另存对照。详见feedback系统。

## Git分支

6个本地分支，5个旧分支均为main祖先。origin/main仅为本地缓存，未fetch。另5条Codex refs指向4棵不同tree，不是聊天；其中f084ccd树与HEAD相同，763ecdea另有未进入主线的六点巡逻代码及测试，详见DESIGN_HISTORY。335文件/120文档/82代码为当前文件快照，不包含已从tree提取的历史变体；历史独有测试另存evidence。48个可达提交的文件级变化见git_history.txt；本次不做Git改写。

