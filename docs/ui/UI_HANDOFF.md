# UI_HANDOFF

- 母体血条适用于独立守护及完整开场的下游。守护读取 `GuardAlarm.species`，并用实时幼体群圆心和 `TeguPack.danger_radius()` 判定母鳄是否在橙色警戒圈内。警报有效且母鳄在圈内时持续显示；血量变化独立唤出血条，动画播完保留 3 秒，下一次变化重新计时。两个条件都结束时隐藏。F1 调试面板在血条可见时下移。1672×941 参考外框 (40,37)、467×17，保持等比缩放；7–9 青蓝、4–6 薄荷绿、0–3 琥珀橙。F6 守护，M 后按 3 预演掉血。[显隐与停留验证](../../logs/agent_workflow/mother_health_change_hold/verification.txt)
- CRT 描边与填充转角改为像素级柔边。细亮边外有两层逐渐衰减的同色光晕，填充保留扫描纹和边缘亮带。[参考图与实窗放大对照](../../logs/agent_workflow/mother_health_crt_refinement/comparison.png)
- 填充长度、描边、亮芯、暗槽和光晕同步缓动，扣血默认 0.34 秒，回血默认 2 秒。连续变化从当前显示值衔接，归零时填充末端淡出。[时长验证](../../logs/agent_workflow/mother_health_heal_two_seconds/verification.txt)
- 血条由屏幕左侧快速滑入，接近原位时逐渐减速；从原位向左滑出时逐渐加速。完整行程默认 0.16 秒，途中触发新的显隐时从当前位置换向。扣血在完全滑入后才改变填充和配色，滑动期间的连续变化使用最新血量。[逐帧位移与扣血顺序验证](../../logs/agent_workflow/mother_health_direction_easing/verification.txt)
- UI01 四种状态条已接局部 CRT，与波形共用预览开关。三种尺寸实渲染 26/26。[命令与截图](../../logs/agent_workflow/ui01_bar_crt/verification.txt) · [状态条对齐](../../logs/agent_workflow/ui01_segmented_bar/verification.txt)
- Godot 打开 [UI_STYLE_PREVIEW](../../scenes/ui/UI_STYLE_PREVIEW.tscn) 按 F6，试重播和 CRT 开关。Inspector 路径见[组件规范](UI_COMPONENTS.md)。
- 用户视觉待签收。演示信号为模拟输入，真实设备和游戏流程 **UNVERIFIED**。[验收与截图](UI_ACCEPTANCE.md)
- [UI02](../../prompts/ui/UI02_GAMEPLAY_HUD.md) 的其余正式 HUD 组件待接入，参考[工程接口映射](UI_ARCHITECTURE.md)。

