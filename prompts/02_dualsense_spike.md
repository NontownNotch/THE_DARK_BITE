# Task 02 — USB DualSense 独立硬件测试

读取 `AGENTS.md`、`docs/AI_HANDOFF.md`、`docs/HARDWARE_MATRIX.md`、`docs/CONTROL_SPEC.md`；只打开现有的输入相关文件。**不要修改主场景游戏逻辑**。

创建 `experiments/dualsense_test.tscn`（或等价独立场景），屏幕显示设备名称/ID、L2/R2 数值、陀螺仪、加速度计、实际产生的 rumble 状态，并提供按钮/快捷键测试震动。先用 Godot 原生 API：若支持，启用手柄运动传感器，记录校准是否有效。

再提出自适应扳机和 HD Haptics 的**候选方案、依赖和已知风险**。未经我同意不安装第三方未知二进制。若我同意，优先在独立 Demo 验证，不集成主场景；最多用 45–60 分钟排查。

**验收**：我能看见实时数值，触摸/倾斜/按扳机确认；只有我实测确认的功能才写 PASS。更新 HARDWARE_MATRIX 和 AI_HANDOFF；未验证明确写 UNVERIFIED。给我逐个动作的检查表。
