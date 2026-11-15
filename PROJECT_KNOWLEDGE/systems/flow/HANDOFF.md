# 主流程与守护交接

- Document ID: PK-M04-12-X01-X02-HANDOFF
- 标题：主流程与守护交接
- 文档版本：1.0
- 设计状态：CONFLICT
- 实现状态：PARTIAL
- 权威状态：当前用户明确原则/源码事实/历史提案分列；不以实现代批准
- 证据来源：GameLoop/Director；director/core_loop/tegu_encounter测试；Level01 tracker
- 最后验证的 Git commit：296df9b2b67526bdf9a038cf0c8d9099790445b5
- 最后验证日期：2026-11-15（Asia/Hong_Kong）
- 相关模块：M04-12-X01-X02
- 状态对象：本系统当前原型的功能代码范围；三类文档一致，不以未验收代替代码缺口
- 验证状态：副本Main12帧启动；完整守护/胜败/通关UNVERIFIED

负责phase/目标、交互循环、遭遇结果消费、角色重置；不直接读硬件，也不代替敌人确认是否真的退出。输入教学意向/实际移动/语义事件，输出phase/目标/遭遇请求/反馈事件；依赖母体、敌人、战斗与UI。

当前完整守护/结算NOT_STARTED或PARTIAL；本次没有新增Guardianship/Outcome，也没有推进G01/G04/I01。先由负责人决定当前验收是演示结束还是恢复完整闭环，不能只改枚举或目标文字就称完成。

人工验收：F5→F2，Enter开始，按教学或再Enter跳过；自然驱离弱敌（不按U），确认退出才进下一阶段；靠近D/F触发旧强敌，断线返岸后停THREAT_FADING；R恢复原敌人、模型/阶段/反馈。T仅校准，不应重置这些进度。F1记录交互state与Director phase，避免把一个RETURN当另一个RETURN。

正式恢复守护时，应验“母体不服从不必要追杀”的可解释性、幼体风险/返回条件与完整结束边界；这些本轮UNVERIFIED。snapshot不够做世界检查点，扩展前需明确范围和最小接口。

