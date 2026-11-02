# Task 08 — 冻结、验收、Windows 导出

读取 `AGENTS.md`、`docs/AI_HANDOFF.md`、`docs/TEST_PLAN.md`、`docs/HARDWARE_MATRIX.md`、`docs/SETUP_WINDOWS.md`；只读导出涉及文件和已有失败日志。

禁止增加功能、插件或重构。先按 P0/P1/P2 逐项列状态，修正阻断体验的 P0 错误。创建 Windows Desktop Export Preset（需 Editor 中安装对应模板），把导出位置设在 `builds/windows/`；说明如何启动 Godot exe + 独立 Python Pose Bridge，不要假装导出的 exe 已内置 MediaPipe。若有 GDExtension，确认 DLL 被打包；不成功就标记高风险功能不可用。

**验收**：我能双击导出的 exe，至少通过键盘玩完整循环；真实摄像头和手柄由我在导出程序中再测；全部未验证项有明确列表。创建简短 `docs/RELEASE_NOTES.md`（状态、启动方法、已知问题），更新 AI_HANDOFF。
