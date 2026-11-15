# 第六阶段：设计、实现与历史差异

- Document ID: PK-P06
- 标题：第六阶段：设计、实现与历史差异
- 文档版本：1.0
- 设计状态：CONFLICT
- 实现状态：PARTIAL
- 权威状态：调查结论；仅明确标注的本次用户要求具有设计确认权威
- 证据来源：CURRENT_DESIGN A、CURRENT_IMPLEMENTATION B、DESIGN_HISTORY C及指定原文件
- 最后验证的 Git commit：296df9b2b67526bdf9a038cf0c8d9099790445b5
- 最后验证日期：2026-11-15（Asia/Hong_Kong）
- 相关模块：全项目
- 状态对象：游戏整体设计/实现，非本页是否已写完
- 验证状态：按VALIDATION列出的受限检查；完整闭环/硬件UNVERIFIED

本表不自动解决冲突。“没有正式设计”表示未找到批准证据，不表示代码必须删除。

| ID | A 当前确认设计/提案 | B 实际实现 | C 历史解释/证据 | 类型/处理 |
|---|---|---|---|---|
| D01 | CONFIRMED完整守护→返回循环 | game_loop.gd:9默认pursuit_return_enabled=false；即使开启仍需严格继续追逐条件 | 4925fa5、tracker:312–326临时暂停 | 目标存在/默认实现不符；保留冲突，未改开关 |
| D02 | 母体守护幼体；具体损伤/失败数值未确认 | 幼体静态网格；enemy.gd:352–363只发扑咬事件 | G01/I01仍TODO | 目标部分实现；不标完整生命系统 |
| D03 | 旧Level01提案完整胜败、返回结算、检查点 | Director生产只到THREAT_FADING；RETURN/COMPLETE/FAILED只有枚举；snapshot局部内存 | 跳G01–I01/I02仅遭遇平衡的二手记录 | 设计提案未落地；演示结束≠通关 |
| D04 | 旧BRIEF一敌/固定镜头/手柄俯仰 | 双敌/跟随镜头/头Pitch进退 | 多次后继commit | 文档年代冲突；核心原则不因此废弃 |
| D05 | CONTROL_SPEC:33称所有短动作禁用；后文允许L1+R1 | 网关启用L1+R1；Shift/Q/甩动关闭 | 6e02663→60079a6恢复特定入口 | 同文矛盾；按入口分别记 |
| D06 | Jaguar提案Q水花 | Q只注册旧intent_quick_turn且不消费；无splash_escape链路 | J08 TODO；GDD:171、合同:6 | 操作映射冲突；不可说Q现在水花或急转 |
| D07 | ARCHITECTURE预期buttons_ok等五能力字段 | Adapter无这些字段，用状态/文字方法 | 文档推荐接口未完整落地 | 未定义/不一致接口；开发勿调用不存在字段 |
| D08 | 新Jaguar调查不等于搜索 | 旧Jaguar调查后进Search | 新J04–J07未实施 | 新旧实现分轨；不擅自归并状态 |
| D09 | 新强敌killed/bypassed、两次伏击 | 旧Jaguar受击只给逃脱窗；返岸cleared | J09/J10 TODO | 设计存在但新实现无 |
| D10 | HARDWARE_MATRIX仍称高级输出候选扩展 | 已有stdlib HID/PCM桥，无GDExtension | c7ced0f→54541b5/HAPTIC_LAB | 旧硬件接入表过时；实体效果仍UNVERIFIED |
| D11 | 推荐职责单向依赖 | PoseReceiver读mother.returning供中立上下文；J01读Waypoints私有图 | ARCHITECTURE明确记上下文例外；J01映射记复用 | 反向只读耦合与私有接口需稳定约定 |
| D12 | Godot不读摄像头原始帧 | Python采集，Godot通过HTTP解码已标注JPEG预览 | v2/v3集成预览记录 | 原始采集仍分离；预览边界语义待确认 |
| D13 | 手动场景变换必须保留 | 主scene蜥蜴scale=.002；tegu_encounter_test:83期望.000955 | e3081a2后可能人工调参，来源无法归因 | 静态发现测试漂移；运行UNVERIFIED，不改场景或测试 |
| D14 | 推荐小模块/约200行 | 母体/弱敌/相机/网关等超过目标 | 增量累积 | 维护风险，不是本任务重构授权 |
| D15 | 新J11依赖“现有Guardianship” | 没有独立ThreatManager/Guardianship/Outcome完整系统 | G01–I01 TODO | 尚不存在的接口依赖，接入前须明确范围 |
| D16 | 键盘完整核心演示 | WASD/Space遭遇可演示，默认无返航闭环；键盘急转/水花关闭 | 基础原型与最新输入并存 | 普通移动/攻击兜底有，完整产品闭环仍PARTIAL |
| D17 | 模型内含动画可能可复用 | AnimalVisual禁用AnimationPlayer；鳄无动画，蜥蜴3片段 | 展示模型增量 | 不把资源内有片段说成已接动画 |
| D18 | 若干系统已写大量规格 | 没批准来源；部分只是建议类名/事件 | Level01来源新增假设、Jaguar推荐模块 | 代码存在但正式设计来源UNKNOWN的项也要保留 |

## 重复职责与遗留依赖

没有发现第二个被主游戏同时使用的InputGateway或FeedbackManager。experiments/dualsense_test内同名局部类属于独立spike。GameLoop交互state与LevelDirector关卡phase是不同层级，不能合并成单一状态；它们的结束/重置协调仍需要明确。

旧weak_threat_resolved仍发出，但Main已改用确认退出/移除事件结算；旧pitch_flick计算仍在Adapter，网关不转发；旧snapshot保留但无世界恢复。J01复用旧JaguarMotion和Waypoints，因此“新AI尚未挂Main”不等于完全零依赖。没有证据允许本轮删除任何遗留机制。

