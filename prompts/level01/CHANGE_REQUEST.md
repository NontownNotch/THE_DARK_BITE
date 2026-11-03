# SMALL_CHANGE — 后期对单项功能进行小幅改动

目标（只写一句）：[例如将 RETURN 转向速度从 100°/s 降到 75°/s]
关联任务/模块：[例如 G04 / MotherBrain]
允许修改的文件：[明确列 1–2 个文件；未知则先查 MAPPING]
不要改动：[主场景镜头、材质、InputGateway、EnemyAI]
我预期观察到的变化：[在 F5 里什么现象改变]
我会如何验收：[3 步]

请读 `AGENTS.md`、`docs/level01/24_HANDOFF.md` 和相关代码；不读全部 GDD。保持最小 diff 和所有接口不变，跑相关回归，更新 HANDOFF，不自动提交。
