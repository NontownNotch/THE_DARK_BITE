# 主循环、导演与守护整合

## J11 当前接线（覆盖下方历史缺口）
GameLoop动态添加JaguarIntegration，不改main.tscn。Actor.guard_context()只读返回active/direct/position/state/search_end；semantic_event按确认边沿及状态变化转发jaguar_confirmed/chase/lost_target/search/splash/recovering/patrol。Integration消费这些语义接口，不修改Encounter状态或导航。nest_danger仅活豹中心进入A；真实确认、直接战斗或豹攻击范围内接触阻止新回归请求。搜索不等于幼体危险，也不计已放弃后的追杀。

无直接危险、弱敌已解除、未暂停且距离>return_distance时，强敌THREAT_FADING或此前直接威胁下降或持续外向追逐请求Mother.begin_return。追逐复用pursuit_alignment/pursuit_seconds，仅ROUTINE/INVESTIGATE且真实前进向豹、远离幼体；RETURN不计数。Director.report_jaguar_search_ended仅存诊断；report_mother_return_started只在THREAT_FADING进入RETURN，真实到达后report_mother_returned进入COMPLETE，均去重。之前的安全回归不制造强敌结果。R清计数/诊断/结果/注意/母体返回，不重复接线。

反馈边沿经FeedbackManager别名复用原profile；下降每fade_interval输出threat_fade，权重按dt/max(warning_interval,fade_interval)趋零；最终输出受优先级抑制时重试。47项定向与J10 32/J09 41/Main33/Feedback51均0失败；人工六项WAITING_TEST，完整路线/声音体感/硬件UNVERIFIED。Inspector无新增数值参数，34旧ID只增消费与历史，2公式PROPOSED。

## J10 当前接线（2026-11-16；覆盖下方旧Jaguar/cleared描述）
GameLoop将Actor.jaguar_killed接Director.report_jaguar_killed，将Actor.strong_encounter_bypassed接report_strong_encounter_bypassed；每帧在Jaguar感知/行为及母体Combat后评估Bypass。Director.strong_outcome首次锁定为strong_encounter_killed或strong_encounter_bypassed，SEARCH_ENCOUNTER进THREAT_FADING，之前合法击杀仅缓存，进入强敌阶段再消费；INTRO/LEARN和重复结果拒绝。旧report_strong_encounter_cleared仅在已有结果时接受，搜索超时不算完成。目标文字与F1区分存活绕过/死亡。R清结果；早期snapshot仍非世界存档，J11守护/返回/反馈未扩展。

J10 32项、J09 41及Main33回归零失败，import/Main12退出0。旧异步导演整套测试在600/6000渲染帧上限均未完成摘要，UNVERIFIED；新结果分支有J10定向覆盖。完整通行/守护/视觉/硬件UNVERIFIED，五项人工WAITING_TEST，详情Jaguar13当前交接及logs/agent_workflow/j10-summary.json。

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

Director生产路径：INTRO→LEARN→GUARD→WARNING→APPROACH→FIRST_RESOLVED→SEARCH_ENCOUNTER→THREAT_FADING→RETURN→COMPLETE（最后两阶段需实际请求/到达）；FAILED仍未实施。教学记录W/S/A/D/攻击bitmask、累计距离≥1.5、离巢≥3.2；FIRST_RESOLVED默认2.5s后请求强敌遭遇。

ObjectiveUI只订阅objective_changed，不推进阶段。Director.semantic_event送Feedback，search_encounter_requested送旧Jaguar，cleared回报推动THREAT_FADING。

幼体中心由两个静态Placeholder位置平均；没有幼体脚本/生命。Enemy准备扑幼体只发语义事件。GameLoop返回门控默认false；启用仍需确认解除及持续实际向逃敌追逐。

Director.snapshot/restore只保存早期阶段/教学统计；不保存敌人/位置/世界，也未接FileAccess。R reset_loop重置现有角色/流程；弱敌节点释放后从运行时PackedScene模板重建，保留原配置并重连一次。没有业务落盘、世界检查点、OutcomeManager或场景切换。

现有主流程的退场/重试都在同场景中完成。旧guardianship、ThreatManager、Outcome/Checkpoint类名属于建议，不能据文档图创建或调用不存在对象。

