# REGRESSION_RUN — 每个里程碑统一复测

请读取 `docs/level01/24_HANDOFF.md`、`12_ACCEPTANCE_TESTS.md`、`13_REGRESSION.md`；**不做功能开发或架构重构**。根据当前已完成模块，选择最小自动化测试组合并运行，给出 PASS/FAIL/UNVERIFIED 的准确列表；只把 P0 失败转成清晰 Bug Report，等待我决定是否修复。

请输出我需要亲自在 Godot F5 操作的 3–8 个场景步骤，优先覆盖“路径连通 / 弱敌逃离 / 强敌最后已知点 / 保护返回 / 结算重试”，不用让硬件/摄像头在线。不要自动 commit。
