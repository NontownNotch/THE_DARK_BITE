# 主循环、导演与未接通守护技术

- Document ID: PK-M04-12-X01-X02-IMPLEMENTATION
- 标题：主循环、导演与未接通守护技术
- 文档版本：1.0
- 设计状态：CONFLICT
- 实现状态：PARTIAL
- 权威状态：当前用户明确原则/源码事实/历史提案分列；不以实现代批准
- 证据来源：game_loop.gd；level_director.gd；objective_ui.gd；enemy生命周期
- 最后验证的 Git commit：296df9b2b67526bdf9a038cf0c8d9099790445b5
- 最后验证日期：2026-11-15（Asia/Hong_Kong）
- 相关模块：M04-12-X01-X02
- 状态对象：本系统当前原型的功能代码范围；三类文档一致，不以未验收代替代码缺口
- 验证状态：副本Main12帧启动；完整守护/胜败/通关UNVERIFIED

GameLoop组合角色/反馈/导演/噪声/战斗，管理交互state GUARD/ALERT/APPROACH/DISENGAGE/RETURN与弱敌结果缓存。LevelDirector独占关卡phase/目标，二者不是同一状态机。

Director生产路径：INTRO→LEARN→GUARD→WARNING→APPROACH→FIRST_RESOLVED→SEARCH_ENCOUNTER→THREAT_FADING。RETURN/COMPLETE/FAILED仅枚举，无对应生产迁移和OBJECTIVES。教学记录W/S/A/D/攻击bitmask、累计距离≥1.5、离巢≥3.2；FIRST_RESOLVED默认2.5s后请求强敌遭遇。

ObjectiveUI只订阅objective_changed，不推进阶段。Director.semantic_event送Feedback，search_encounter_requested送旧Jaguar，cleared回报推动THREAT_FADING。

幼体中心由两个静态Placeholder位置平均；没有幼体脚本/生命。Enemy准备扑幼体只发语义事件。GameLoop返回门控默认false；启用仍需确认解除及持续实际向逃敌追逐。

Director.snapshot/restore只保存早期阶段/教学统计；不保存敌人/位置/世界，也未接FileAccess。R reset_loop重置现有角色/流程；弱敌节点释放后从运行时PackedScene模板重建，保留原配置并重连一次。没有业务落盘、世界检查点、OutcomeManager或场景切换。

现有主流程的退场/重试都在同场景中完成。旧guardianship、ThreatManager、Outcome/Checkpoint类名属于建议，不能据文档图创建或调用不存在对象。

