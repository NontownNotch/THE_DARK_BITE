# Jaguar AI 回归测试提示词

请读取 `13_HANDOFF_TEMPLATE.md`、`10_ACCEPTANCE_TESTS.md`、`11_REGRESSION_TESTS.md`。本轮只测试，不开发功能、不重构。

根据当前已完成任务选择最小回归组合，报告每项 PASS / FAIL / UNVERIFIED。特别检查：
- 固定巡逻循环与目标选择
- 领地可达性
- 声音是否泄露玩家实时坐标
- Investigate 与 Search 是否分离
- Splash 是否同时处理视觉干扰和声音调查
- 两次潜行伏击是否正确
- 不击杀绕过是否可推进
- Guardianship 是否误判
- 重试状态是否复位

最后给出用户需要亲自在 Godot 中完成的 3–8 个步骤，不自动修复，不自动 commit。
