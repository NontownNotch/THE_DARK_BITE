# PACKAGE_VALIDATION — 文件包核验

日期：2026-12-09（Asia/Shanghai）

## 文档与来源

- UI00–UI10 共 11 条提示词的正文，与读取到的上一轮 writing block 正文逐字一致；只移除聊天围栏，执行补充置于单独分隔线后。
- AGENTS.md 的“UI Development Rules”小节逐字保留在 UI_AGENT_RULES.md。
- 完整上一轮回复另行归档，来源 conversationId / messageId 可追溯。
- 具体执行顺序、规范表格、BUGFIX 和 CHANGE_REQUEST 明确为整理补充；没有伪造原回复缺失的顺序正文。
- 27 个 Markdown 文件均为 UTF-8；本包内部文件链接目标已核对存在。历史回复中的聊天展示/外部链接保留在来源归档，不当作内部文档链接校验。
- 任务实现与 Godot 验收均保持未开始/未执行，不以文件生成冒充 UI 实现。

## 四张参考图

四个 WebP 附件均已取得、逐一查看，保留原名、尺寸和字节。复制后逐字节相等，SHA-256 与来源一致。未重绘、重编码、压缩或以网上图片替代。来源为聊天工具当前可取得的附件版本，不推测更早格式。

具体原名、描述及哈希见 [参考索引](../../references/ui/README.md)和 [MANIFEST.json](../../MANIFEST.json)。

## 现有文件与工程边界

本工作区既有 69 个文件在整理前后哈希一致。只新增独立 TDB_ANALOG_PREDATOR_UI_PACK 目录及同名 ZIP；没有修改、删除原文件，没有覆盖 AGENTS.md，没有执行 UI 开发提示词或 Git 提交。

当前工作区未发现 project.godot；本包不包含 .gd、.tscn、.tres、Shader、project.godot 或安装脚本。目标工程真实映射仍由后续 UI00 完成。

## 压缩包与校验

最终交付包含 27 个 Markdown、4 张 WebP 和 2 个校验文件，共 33 个文件。ZIP 使用单一顶层目录；无绝对路径、上级目录跳转、符号链接或重复条目。

最终生成后已核对 ZIP CRC、所有归档条目与目录源文件字节一致、相对链接存在、SHA-256 清单覆盖所有其余文件。SHA256SUMS.txt 包含 MANIFEST.json 的哈希，不包含自身；MANIFEST.json 列出 31 个内容文件，排除自身与 SHA256SUMS.txt，避免循环校验。

## 不在本次核验范围内

没有运行 Godot、没有验证实际渲染、空间声音、MediaPipe、DualSense 或游戏性能。以上必须在目标工程中按 [UI_ACCEPTANCE.md](UI_ACCEPTANCE.md)实测。本报告的“通过”仅指文档包与 ZIP 完整性。

