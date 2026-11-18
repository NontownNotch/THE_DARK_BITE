# 表现层与人工视觉交接

- P11 的被咬姿态由同一次攻击在闭颌后短时触发。F6 `scenes/tests/animal_bite_reaction_lab.tscn`，1/2/3 切三组配对，Space 出招，R 重摆。人工核对贴嘴、受击者下垂和松口回落，尤其是豹扑咬的晚命中。P14 可消费 Coordinator 的开始、释放身份事件；伤害仍消费 Resolver 的唯一确认。

- P10 的动画集、RigMap 和短扑时间来源见 `resources/animal/tegu_p10_v1.tres` 及 `tegu_actor_setup.gd`。F6 `scenes/tests/tegu_lab.tscn` 核三只蜥的呼吸、转弯、警戒、跑动与死亡。TAB 选 2/3，C 切片，Enter 预览。水陆实测入口为 P07 的 `animal_water_lab.tscn`。P14 接入时沿用同一 AnimationSet，并重验原场景比例、贴地及插槽。

- Document ID: PK-M15-16-HANDOFF
- 标题：表现层与人工视觉交接
- 文档版本：1.0
- 设计状态：UNKNOWN
- 实现状态：IMPLEMENTED
- 权威状态：当前用户明确原则/源码事实/历史提案分列；不以实现代批准
- 证据来源：Main/CameraRig/AnimalVisual/UI；camera_test；静态资源审计
- 最后验证的 Git commit：296df9b2b67526bdf9a038cf0c8d9099790445b5
- 最后验证日期：2026-11-15（Asia/Hong_Kong）
- 相关模块：M15-16
- 状态对象：本系统当前原型的功能代码范围；三类文档一致，不以未验收代替代码缺口
- 验证状态：无显示启动；视觉/镜头体感/真实预览UNVERIFIED

负责镜头/模型/界面；输入只读状态与规范观察，输出展示，不推进敌人/关卡/母体逻辑。依赖Mother/区域/InputGateway/Director与GLB；预览依赖Python内存HTTP。

Main与场景transform、材质、灯光归人类，未经任务明确允许不写。当前tegu模型scale=.002，与一个旧测试.000955不符；这是待确认的测试期望，不是擅自改场景理由。版权字段空也不能推断模型可自由发布。

人工步骤：F5→F2→Enter两次，箭头键及斜向观察，W移动同时观察后松开，检查等待/回中、窄渠遮挡、F4全图再返回。F1/F3/V分别确认文字、区域、身体预览；真实摄像头/USB另验。最后静止检查鳄/蜥蜴/幼体比例、水面/颜色/灯光。

本轮只验证无显示的隔离启动，视觉和运动镜头手感全部UNVERIFIED。已有camera_test包含构图/观察/中断等，但未执行全专项。不要把Godot headless无脚本报错写成视觉品质通过，也不要把GLB含片段写成已接动画。

