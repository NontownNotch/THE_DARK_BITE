# Jaguar AI 最小 Bug 修复提示词

请读取 `AGENTS.md`（如存在）、`docs/level01/jaguar_ai/13_HANDOFF_TEMPLATE.md`、我填写的 Bug 报告和报错涉及的脚本。不要重读全部 GDD 或扫描全仓库。

1. 先分类：Territory/Utility/Navigation/Routine/Perception/Investigate/Chase/Search/Splash/Stealth/Director/Guardianship。
2. 复现并指出最可能根因与一项可验证假设。
3. 尽量只改 1–2 个相关文件，不改无关系统。
4. 保留灰盒、母体控制、MediaPipe、DualSense、弱敌 AI 和已验收 Jaguar 模块契约。
5. 运行相关最小自动检查和回归项；不能实测的写 UNVERIFIED。
6. 提供 2–4 步 Godot 人工回归测试。
7. 更新 handoff 和 tracker，等待用户验收，不自动 commit。
8. 同一问题两轮未解决，停止扩大修改，先做最小复现。
