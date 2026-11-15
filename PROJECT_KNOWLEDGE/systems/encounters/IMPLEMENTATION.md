# 敌人、感知与战斗技术实现

- Document ID: PK-M08-11-IMPLEMENTATION
- 标题：敌人、感知与战斗技术实现
- 文档版本：1.0
- 设计状态：UNKNOWN
- 实现状态：IMPLEMENTED
- 权威状态：当前用户明确原则/源码事实/历史提案分列；不以实现代批准
- 证据来源：scripts/behavior/enemy.gd:254/352；tegu_approach.gd:65；jaguar.gd:126；level01 perception/noise/combat
- 最后验证的 Git commit：296df9b2b67526bdf9a038cf0c8d9099790445b5
- 最后验证日期：2026-11-15（Asia/Hong_Kong）
- 相关模块：M08-11
- 状态对象：本系统当前原型的功能代码范围；三类文档一致，不以未验收代替代码缺口
- 验证状态：静态核对与隔离启动；整局敌人/潜行/专项回归UNVERIFIED

PerceptionComponent只产生证据：距离/FOV/身体多采样射线、怀疑、确认、听觉和有限记忆。NoiseEmitter根据母体实际速度与Combat接受后的攻击结果发NoiseEvent，不能从按键直接当实际移动，也不能让敌人读取隐藏母体位置。

Enemy是泰加蜥行为所有者，依赖Perception、Waypoints、区域、TeguApproach。后者是RefCounted入口评分/失败记忆：B/G同属west瓶颈、C是east，不拥有敌人全状态。有效压力/尝试上限可放弃，退出证明需abandoned+到达退出点+危险区外持续3s。准备扑咬约2s，ATTACK_NEST只发一次语义事件，无生命扣减。

一次有效母体命中泰加蜥，短HIT_REACT后死亡并移除；GameLoop缓存结果，queue_free后不再解引用。R使用运行时PackedScene模板重建，旧回调不能推进新实例。

旧Jaguar为GameLoop动态普通节点，Perception+JaguarMotion支持REST/NOTICE/INVESTIGATE/CHASE/LOSE_TARGET/SEARCH/RETURN_TO_BANK。遭遇请求先armed，D/F接近或线索才实际启动；禁巢半径18、活动半径80，接触攻击默认前摇0.7s、冷却2.5s、逃脱窗1.8s。receive_attack不致死。

CombatResolver控制READY/WINDUP/ACTIVE/RECOVERY，在生效帧计算当前距离/正面弧/遮挡，以attack_id与attacker_id去重，再调用目标receive_attack。attack_resolved被GameLoop用于反馈和NoiseEmitter。警报/死亡/退出均走语义信号，不把进入FLEE当完成。

真实signal和schema见../../INTERFACES.md；没有ThreatManager、幼体生命或新两次伏击类。

