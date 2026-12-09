# UI_COMPONENTS — 可复用组件规范

UI01 的八类独立 Control 场景已放入 `scenes/ui/`，由 [独立预览](../../scenes/ui/UI_STYLE_PREVIEW.tscn) 展示。后续接线仍沿用 [实际接口映射](UI_ARCHITECTURE.md)。

## 基础组件

| 组件 | 作用与状态 | Inspector / 资源主要参数 |
| --- | --- | --- |
| AnalogPanel | 直角或切角、加亮端点与细线面板 | `corner_cut`、`bracket_length`、`line_width`、`fill_opacity`、`content_padding` |
| SegmentedBar | 已有状态的分段表现；缺数据时未接入 | 段数、间距、宽高、填充与暗部颜色、过渡时长 |
| SignalWaveform | `set_samples()` 接受归一化样本，预览生成演示信号 | `sample_count`、`amplitude`、`crt_enabled`、`crt_material` |
| DirectionScale | 母体感知的相对方向 | 刻度间距、可见范围、方向参考系、模糊范围、透明度 |
| SignalMarker | 只标记已感知事件与局部扰动 | 图形、尺寸、过期时间、淡入淡出、置信度表现 |
| AlertBanner | 原创鳄颌图形，`pulse()` 播放增强与衰减 | `title`、`detail`、`glow_strength`、`decay_seconds`。警报优先级与去重由 UI05 接线 |
| InputGlyph | 现行身体操作与手柄输入 | 图标、文字、缩放、线宽、提示时长、循环动画速度 |
| DataLabel | 窄体标题、功能文字、等宽数据 | 字体角色、字号、文字间距、对齐、颜色、回退字体 |

组件可单独实例化；不为每个简单图标和装饰重复创建脚本。分段图形不自动对应新生命值；示意标签不代表新游戏数据。

## Theme 与局部 CRT

共享 [Theme](../../resources/ui/DarkBiteTheme.tres) 管字体角色、配色、字号、字距和按钮状态。预览采用系统 Bahnschrift、Segoe UI、Consolas，中文优先使用 Microsoft YaHei UI 回退。各组件保留 Inspector 的布局项，绘制组件通过 `tint`、`opacity`、`reveal_seconds` 和 `animate_reveal()` 控制视觉与展开节奏。

[局部 CRT 材质](../../resources/ui/local_crt.tres) 位于 `SignalWaveform > Crt Material > Shader Parameters`。`Scanlines` 调条纹对比，`Scanline Spacing Px` 调屏幕像素间距，默认 6 像素。噪点、荧光、信号偏移和残影可独立调整。材质采样组件自己的波形纹理，覆盖范围为 `Glass` 子节点。

[状态条 CRT 材质](../../resources/ui/status_bar_crt.tres) 位于 `SegmentedBar > Crt Material > Shader Parameters`，支持扫描线对比、间距和颗粒调整。默认 4 像素间距，适配较矮的分段。预览右上 CRT 开关同步控制波形与四种状态条。

## 组合界面

- MATERNAL LINK：根据实际幼体群动态生成原创轮廓图标；平静、不安、掉队、求救、受攻击、未知均仅在原系统有信息时显示。未知不等于死亡。
- SENSORY ANALYSIS：滚动波形、网格、噪点、方向与衰减来自现有感知事件；优先真实音频/触觉包络。
- 警报：原创鳄鱼形态，局部破碎、线框展开与信号中断；攻击动作、声音和触觉仍是主要反馈。
- 校准终端：MediaPipe 与 DualSense 独立区，展示真实能力、异常恢复与现有降级入口；菜单常规输入与身体控制分离。
- 档案（可选）：使用已有动物模型的 SubViewport 或预渲染图，真实动物学内容实施时核实；不增加无意义生理数据。

## `scenes/ui/UI_STYLE_PREVIEW.tscn` 验收要求

预览独立于正式关卡和真实硬件，包含八类组件和相关状态，演示输入必须标注为模拟数据。可以调整波形振幅、段数、噪声、透明度、动画速度及主题色，且每个组件可以独立实例化。

在 1920×1080、2560×1440 下观察字体、细线、荧光、残影和可读性；局部 CRT 开关不影响 3D 画面。模拟预览只能证明组件显示，不证明感知接入、真实设备或空间声音同步已通过。

F6 打开预览，点击「重播信号」与「CRT 开启／关闭」。Inspector 选中预览根节点调 `Animation Speed`，选中 `SignalWaveform` 调振幅和材质，选中状态条调段数，选中面板调颜色与透明度。

