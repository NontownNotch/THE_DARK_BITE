# Task 06 — 语义化触觉 + 音频反馈

读 `AGENTS.md`、`docs/AI_HANDOFF.md`、`docs/HARDWARE_MATRIX.md`、`docs/CONTROL_SPEC.md`；只读反馈和控制相关文件。

通过 `FeedbackManager` 统一管理 `offspring_warning`、`water_ripple`、`attack_weak/strong`、`threat_fade`、`return_home`；先确保事件能在调试 UI 看到并触发基础 rumble/简洁音效，音效可用程序化临时提示音或自由许可资源（标注来源）。禁止多处脚本直接调用 HID 震动。

仅在任务 02 的实机 Demo 已确认高级接口可用的情况下，才接自适应扳机阻力两档和 HD Haptics。未验证时输出明确能力状态。避免将全场持续 rumble 当成 HD Haptics。

**验收**：警报/攻击可区分，危险下降时敌方反馈减弱、幼体反馈突出；键盘模式也能通过调试 UI 看到触觉事件；手柄断线后无崩溃。更新 AI_HANDOFF 和 HARDWARE_MATRIX。
