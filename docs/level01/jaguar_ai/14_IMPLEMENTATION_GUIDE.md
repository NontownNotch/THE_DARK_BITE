# 14 — 初学者执行指南

1. 在 Godot 打开现有工程，F5 确认灰盒可运行。
2. Git 提交当前稳定版本。
3. 将本包 `docs/level01/jaguar_ai/` 与 `prompts/level01/jaguar_ai/` 合并复制进项目。
4. 在 VS Code/Cursor 项目根目录打开 Agent。
5. 第一次只发送 `START.md` 的 J00 提示词。
6. 核对 Agent 输出的真实场景/脚本映射，不允许它重建灰盒。
7. 从 J01 开始逐项执行。每次只发一个提示词文件。
8. Agent 完成后，在 Godot F5 按提示测试；测试通过后更新 tracker 为 PASS，再 Git commit。
9. 失败时填写 Bug Report，使用 `BUGFIX.md`，不要要求 Agent 大范围重构。
10. 下一个任务只读 handoff、当前 prompt、相关 spec 和少量实际代码。

## 自己调 Inspector 参数
优先一次只改一个 `@export` 参数，记录旧值/新值，F5 用同一条路线测试。不要同时改视野距离、确认时间、搜索时间和速度，否则无法判断原因。

## Agent 测试预算
- J00：不写代码，不跑全套测试。
- 每个实现任务：只运行 headless import、受影响场景或小型测试。
- 每个里程碑：运行相关回归项。
- J12：才进行完整人工测试。
- 自动检查无法验证实际游玩时必须写 UNVERIFIED。
