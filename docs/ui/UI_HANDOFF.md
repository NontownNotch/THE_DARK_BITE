# UI_HANDOFF

- UI01 四种状态条已接局部 CRT，与波形共用预览开关。三种尺寸实渲染 26/26。[命令与截图](../../logs/agent_workflow/ui01_bar_crt/verification.txt) · [状态条对齐](../../logs/agent_workflow/ui01_segmented_bar/verification.txt)
- Godot 打开 [UI_STYLE_PREVIEW](../../scenes/ui/UI_STYLE_PREVIEW.tscn) 按 F6，试重播和 CRT 开关。Inspector 路径见[组件规范](UI_COMPONENTS.md)。
- 用户视觉待签收。演示信号为模拟输入，真实设备和游戏流程 **UNVERIFIED**。[验收与截图](UI_ACCEPTANCE.md)
- 用户验收后进入 [UI02](../../prompts/ui/UI02_GAMEPLAY_HUD.md)，参考[工程接口映射](UI_ARCHITECTURE.md)。

