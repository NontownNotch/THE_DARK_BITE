# 反馈与硬件交接

- Document ID: PK-M13-14-M18-HANDOFF
- 标题：反馈与硬件交接
- 文档版本：1.0
- 设计状态：UNKNOWN
- 实现状态：IMPLEMENTED
- 权威状态：当前用户明确原则/源码事实/历史提案分列；不以实现代批准
- 证据来源：源码/测试、HAPTIC_LAB、HARDWARE_MATRIX、当前环境限制
- 最后验证的 Git commit：296df9b2b67526bdf9a038cf0c8d9099790445b5
- 最后验证日期：2026-11-15（Asia/Hong_Kong）
- 相关模块：M13-14-M18
- 状态对象：本系统当前原型的功能代码范围；三类文档一致，不以未验收代替代码缺口
- 验证状态：源码/本地素材SHA核对；Python/实体硬件UNVERIFIED

职责：语义反馈调度与受限输出；输入游戏事件/实际速度/区域，输出rumble/程序音/HID/PCM命令。不要在Mother/Enemy新增HID/音频设备调用，不把反馈事件变成游戏状态真相源。

实现代码存在，Python和实体设备当前未测。HARDWARE_MATRIX候选扩展说明早于现有stdlib桥；HAPTIC_LAB记过四声道传输但不替代本次或主观体感。能力仍需分别记普通rumble、自适应扳机、HD/PCM物理效果。

未来硬件验收应在明确设备会输出的独立任务中做：单只标准USB DualSense、确认音频端点、HapticLab左右/Stop/EOF/断线；再游戏测试墙→卸力→短振动、双释放重武装、警报优先、T/F2/Alt-Tab/R/退出清理。记录实体感受与时延，不能只报IPC成功。

haptic_usb_smoke.py即使不带--play也会开真实USB/音频并off，不能作为无人值守纯软件测试。本轮未运行。bake与convert会写文件，也不用于例行冒烟。测试覆盖说明见SOURCE_CATALOG，只有隔离Main/J01命令实际运行。

不在本轮修驱动/依赖/素材。来源授权/物理兼容性和HID-音频同实体关联仍有明确未验证项。

