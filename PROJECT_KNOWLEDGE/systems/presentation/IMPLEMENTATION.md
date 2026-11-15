# 镜头、模型与UI技术实现

- Document ID: PK-M15-16-IMPLEMENTATION
- 标题：镜头、模型与UI技术实现
- 文档版本：1.0
- 设计状态：UNKNOWN
- 实现状态：IMPLEMENTED
- 权威状态：当前用户明确原则/源码事实/历史提案分列；不以实现代批准
- 证据来源：camera_rig.gd:86/99/264；animal_visual.gd:33/47；ui三脚本；GLB JSON
- 最后验证的 Git commit：296df9b2b67526bdf9a038cf0c8d9099790445b5
- 最后验证日期：2026-11-15（Asia/Hong_Kong）
- 相关模块：M15-16
- 状态对象：本系统当前原型的功能代码范围；三类文档一致，不以未验收代替代码缺口
- 验证状态：无显示启动；视觉/镜头体感/真实预览UNVERIFIED

CameraRig普通Node3D读取Mother、区域与camera_look_requested；_ready将MainCamera重挂至SpringArm3D。跟随、惯性、区域构图、碰撞缩臂与视域包络在现有脚本。相机不读敌人位置、不改变感知证据。

Adapter输出规范yaw/pitch观察；pitch须约30°/s、0.18s、12°同向确认，15°/s停止；键盘箭头无此确认。CameraRig两轴独立等待1.8s再回中，100ms无新输入走失效处理；画面俯仰另有显示平滑/限速，游戏视域不是生物学实测。

AnimalVisual为@tool Node3D，导出model_scene/scale/height/yaw/tint，展示独立于Mother/Enemy碰撞。鳄GLB3节点无skin/动画；蜥蜴110节点/1skin/3动画，但脚本禁用AnimationPlayer。没有生产AnimationTree/动作状态绑定。

ObjectiveUI运行时Control只订阅Director.objective_changed。DebugOverlay生成F1文本与独立PosePreview CanvasLayer，HTTPRequest拉取127.0.0.1:5056/preview.jpg，用Image解码衍生JPEG成纹理。预览与调试面板独立隐藏，不参与输入就绪判定。

HapticLab的运行时UI在独立场景，详见feedback；无正式Outcome画面。F3/F4/开发快捷可改变调试状态，测试时须说明使用情况。

