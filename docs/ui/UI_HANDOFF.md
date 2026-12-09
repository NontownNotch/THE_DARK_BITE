# UI_HANDOFF

- 游戏中文统一使用项目内置的思源黑体 SC Bold 2.005R，字重 700，覆盖界面、字幕、调试读数和 3D 文字。`ProjectFontTheme` 继承 Godot 的默认拉丁字形，`DarkBiteTheme` 保留原有拉丁字族。字体目录内附 SIL Open Font License 1.1。[Adobe 发布](https://github.com/adobe-fonts/source-han-sans/releases/tag/2.005R) · [验证截图](../../logs/agent_workflow/source_han_sans_bold/verification.txt)
- 母体血条适用于独立守护和完整开场，进入下游延续同一血量及动画。完整开场由第一次有效豹咬解锁血条，教学暗幕 `ForwardDim` 覆盖场景和血条。警报有效且母鳄在实时橙色警戒圈内时持续显示，解警后等待团聚时保留已显示的受伤血条。血量变化独立唤出已解锁的血条，缓动结束保留 3 秒，下一次变化重新计时。F1 调试面板在血条可见时下移。1672×941 参考外框 (40,37)、467×17，7–9 青蓝、4–6 薄荷绿、0–3 琥珀橙。[开场解锁与教学暗幕](../../logs/agent_workflow/opening_health_unlock_dim/verification.txt) · [解警与回血衔接](../../logs/agent_workflow/mother_health_reunion_hold/verification.txt)
- CRT 描边与填充转角改为像素级柔边。细亮边外有两层逐渐衰减的同色光晕，填充保留扫描纹和边缘亮带。[参考图与实窗放大对照](../../logs/agent_workflow/mother_health_crt_refinement/comparison.png)
- 填充长度、描边、亮芯、暗槽和光晕同步缓动，扣血默认 0.34 秒，回血默认 2 秒。连续变化从当前显示值衔接，归零时填充末端淡出。[时长验证](../../logs/agent_workflow/mother_health_heal_two_seconds/verification.txt)
- 血条由屏幕左侧快速滑入，接近原位时逐渐减速；从原位向左滑出时逐渐加速。完整行程默认 0.16 秒，途中触发新的显隐时从当前位置换向。扣血在完全滑入后才改变填充和配色，滑动期间的连续变化使用最新血量。[逐帧位移与扣血顺序验证](../../logs/agent_workflow/mother_health_direction_easing/verification.txt)
- UI01 四种状态条已接局部 CRT，与波形共用预览开关。三种尺寸实渲染 26/26。[命令与截图](../../logs/agent_workflow/ui01_bar_crt/verification.txt) · [状态条对齐](../../logs/agent_workflow/ui01_segmented_bar/verification.txt)
- Godot 打开 [UI_STYLE_PREVIEW](../../scenes/ui/UI_STYLE_PREVIEW.tscn) 按 F6，试重播和 CRT 开关。Inspector 路径见[组件规范](UI_COMPONENTS.md)。
- 用户视觉待签收。演示信号为模拟输入，真实设备和游戏流程 **UNVERIFIED**。[验收与截图](UI_ACCEPTANCE.md)
- [UI02](../../prompts/ui/UI02_GAMEPLAY_HUD.md) 的其余正式 HUD 组件待接入，参考[工程接口映射](UI_ARCHITECTURE.md)。

