# UI01 — ANALOG PREDATOR 视觉组件库

读取 AGENTS.md、docs/ui/UI_DIRECTION.md、UI_COMPONENTS.md 和 UI_HANDOFF.md，参考 references/ui/ 中的图片。

本轮只制作可复用 UI 美术组件及独立预览场景，不接入正式游戏逻辑。

## 实现内容

1. 建立统一的 DarkBiteTheme.tres，包含字体、颜色、字号、按钮、文字间距与默认状态。
2. 制作以下可复用组件：
   - AnalogPanel：直角或切角细线框架。
   - SegmentedBar：分段状态条。
   - SignalWaveform：模拟仪器波形。
   - DirectionScale：方向刻度。
   - SignalMarker：环境感知标记。
   - AlertBanner：橙色高亮警报。
   - InputGlyph：手柄按键与身体动作提示。
   - DataLabel：技术感标题与数据标签。
3. 制作局部 CRT Shader，包括可调整的扫描线、噪点、荧光边缘、轻微信号偏移及残影效果。
4. 制作信号出现、消失、逐段展开、警报增强和衰减等动效。
5. 建立 UI_STYLE_PREVIEW.tscn，集中展示所有组件及不同状态。

## 视觉质量要求

不能只制作普通蓝色矩形和绿色进度条。

参考图片中的细线密度、窄体字体、紧凑排版、图形层次和荧光仪器质感，形成具有统一艺术风格的界面。

CRT 效果只影响指定 UI 组件，不对整张 3D 游戏画面添加持续扫描线。

避免强烈闪烁、过度模糊和过亮的发光。

每个组件需要支持 Inspector 修改，并且可以独立实例化。

## 验收

我应当能够直接打开预览场景，通过 Inspector 调整组件颜色、波形振幅、状态条分段、噪声、透明度和动画速度。

检查 1920×1080 与 2560×1440 分辨率下的显示质量。

不要修改正式关卡、输入和游戏逻辑。更新 UI_HANDOFF，给出预览方式，不自动提交 Git。

---

## 文件包执行补充（非原文）

- 前置依赖：UI00 已完成；组件预览质量由用户验收后再进入大规模界面实现。
- 修改范围：独立 UI 组件、Theme、局部 Shader 与预览场景。实际文件路径由 UI00 核实；示例资源名不代表工程中已存在。
- 先读取项目适用的 AGENTS.md、[UI 专项规则](../../docs/ui/UI_AGENT_RULES.md)、[低 Token 规则](../../docs/ui/UI_LOW_TOKEN.md)和简短 [UI_HANDOFF](../../docs/ui/UI_HANDOFF.md)，再按本任务原文定向读取相关资料；文档短名均指 docs/ui/ 下同名文件。
- 沿用现有 Godot 版本与已采用的输入方案，不为本任务升级引擎、安装大型插件或覆盖手工场景调整。无接口时保留未接入状态并记录，不补造核心机制。
- 按[执行顺序](../../docs/ui/UI_EXECUTION_ORDER.md)和[验收表](../../docs/ui/UI_ACCEPTANCE.md)进行本轮最小检查。常规自动检查总预算 3–5 分钟，同类错误最多两轮；新增改动或明确失败才追加对应检查。
- 本轮结束只更新当前任务状态与交接，不自动执行下一任务，不自动提交 Git。视觉、硬件与完整游戏流程需要真实实测，未测项明确标为待人工验收。

原文来源：messageId 3b83c11f-b1da-434a-ac4c-95c839461eb6，writing block 82002。完整上下文见[来源归档](../../docs/ui/sources/PROMPTS_ORIGINAL.md)。

