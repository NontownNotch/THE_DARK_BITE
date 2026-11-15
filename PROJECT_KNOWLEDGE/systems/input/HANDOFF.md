# 输入模块交接

- Document ID: PK-M01-03-HANDOFF
- 标题：输入模块交接
- 文档版本：1.0
- 设计状态：UNKNOWN
- 实现状态：IMPLEMENTED
- 权威状态：当前用户明确原则/源码事实/历史提案分列；不以实现代批准
- 证据来源：输入源码、tests/input_gateway_test.gd、pose_receiver_test.gd、recalibration_test.gd、tests/pose_bridge_test.py
- 最后验证的 Git commit：296df9b2b67526bdf9a038cf0c8d9099790445b5
- 最后验证日期：2026-11-15（Asia/Hong_Kong）
- 相关模块：M01-03
- 状态对象：本系统当前原型的功能代码范围；三类文档一致，不以未验收代替代码缺口
- 验证状态：静态核对/隔离键盘启动；现行Python/身体识别/USB均UNVERIFIED

负责范围：规范意向、校准门控、输入新鲜度、自有进程；不负责母体导航、关卡胜败或最终硬件完成声明。输入是设备/键盘采样，输出是意向与重置/校准/观察信号。依赖Python解释器/模型、Adapter、Mother.returning只读上下文；下游GameLoop/CameraRig。

交接状态：源码已接Main；本轮只在禁用live的副本启动验证。Python3.11 PATH/venv不可用，现行身体识别、真实UDP跨进程、USB行为均UNVERIFIED。旧v1 logs不能验证v3。

下一开发任务未授权，本次不要修环境/改映射。若后续只修输入，应限定网关/对应桥，保留母体、场景与反馈接口；协议变动同步合约，不顺带开放J08/Q。

验收应分别检查：

1. F5后F2纯键盘，Enter两次跳教学，WASD/Space及方向键可演示。
2. 有可用Python/摄像头时再验T校准、头肩独立丢失、F2退出、Alt-Tab不保留旧速度；T不改变敌人/阶段，R确实整关重置。
3. USB实机双扳机一次触发/双释放，L1+R1按住不连发、单放不重武装、断线/失焦取消。
4. 不把适配器ready、模拟UDP或headless当成实机通过。

静态测试范围丰富但本轮未执行上述专项；准确已执行命令见../../VALIDATION.md。

