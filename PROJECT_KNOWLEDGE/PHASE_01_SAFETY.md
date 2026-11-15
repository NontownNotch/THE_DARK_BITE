# 第一阶段：安全基线

- Document ID: PK-P01
- 标题：工作区与版本安全检查
- 文档版本：1.0
- 设计状态：CONFIRMED（仅指本次调查约束）
- 实现状态：VERIFIED（下列只读检查）
- 权威状态：本次用户指令；其余为现场证据
- 证据来源：本次用户请求、AGENTS.md、Git、project.godot、Godot --version
- 最后验证的 Git commit：296df9b2b67526bdf9a038cf0c8d9099790445b5
- 最后验证日期：2026-11-15（Asia/Hong_Kong）
- 相关模块：全项目
- 状态对象：本页调查/记录产物，不代表游戏功能已完成
- 验证状态：事实来源和运行/人工限制分别见正文与VALIDATION

## 已验证基线

| 检查 | 结果 |
|---|---|
| 分支 | main |
| HEAD | 296df9b2b67526bdf9a038cf0c8d9099790445b5 |
| 未提交修改 | 首次调查时无 |
| 未跟踪文件 | 首次调查时无 |
| 远端跟踪 | origin/main 为 60079a6；本地领先 1 个提交；未联网 fetch |
| 本地分支 | main、feat/core_loop、feat/input_unification、feat/pose_bridge、level01/basic、level01/others |
| 可访问提交 | git rev-list --all --count = 48；仅本地可达历史，不声称服务器上没有其他历史 |
| 项目配置 | config_version=5；config/features=4.7；Compatibility 渲染；入口 scenes/main.tscn |
| 实际引擎 | C:/Godot/Godot_v4.7.2-stable_win64_console.exe --version → 4.7.2.stable.official.ed1daf0bf，退出码 0 |
| Python PATH | python --version 无法解析命令；独立检查现有虚拟环境，不能据此声称 Python 不存在 |

## 规则与安全处理

已先读 docs/AI_HANDOFF.md、根 AGENTS.md、project.godot。仓库范围规则扫描只发现根 AGENTS.md；后续盘点覆盖隐藏的项目规则文件，不进入个人目录。

Git 首次读取因目录所有者不同而报 dubious ownership（单条 Git 失败，PowerShell 批次退出码不能代替各子命令成功）。后续使用 `git -c safe.directory=C:/KAIXIN/the-dark-bite …`，仅对单条进程生效，不更改全局配置。

本次全量盘点获用户明确授权，覆盖旧 AGENTS 默认禁止全仓扫描的常规任务限制。本次要求所有写入仅限 PROJECT_KNOWLEDGE，故不会更新旧 docs/AI_HANDOFF.md；改在本目录 HANDOFF.md 交接。不会改代码、场景、依赖、旧文档或 Git 分支；不会 commit、push、reset、clean、checkout。

如运行验证，先检查启动写盘/设备副作用，在 PROJECT_KNOWLEDGE 下创建隔离副本及独立用户目录；不在原项目导入缓存或启动硬件进程。
