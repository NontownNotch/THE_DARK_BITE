# 领地模块交接与J02闸门

- Document ID: PK-M17-HANDOFF
- 标题：领地模块交接与J02闸门
- 文档版本：1.1
- 设计状态：UNKNOWN
- 实现状态：PARTIAL
- 权威状态：当前用户明确原则/源码事实/历史提案分列；不以实现代批准
- 证据来源：Jaguar tracker/handoff/mapping；本轮VALIDATION
- 最后验证的 Git commit：200fad29c7051a0fc38d646c7cb297789571fa7b + 未提交J02（旧J01证据基线296df9b）
- 最后验证日期：2026-11-16（J02定向验证；旧J01记录另列）
- 相关模块：M17
- 状态对象：本系统当前原型的功能代码范围；三类文档一致，不以未验收代替代码缺口
- 验证状态：J01人工tracker已PASS；J02隔离119项0失败，未接Main；J02现用户tracker已PASS；J03人工WAITING_TEST

模块现负责数据/路径许可/调试与记忆/效用选点，不负责执行日常/战斗状态或关卡结果。旧地图接口保持；新增director.setup/advance/record_visit/evaluate/selection。当前区是调用者最后明确上报的到达区；J03须在真实到达后上报，不把选中/路径经过等同访问。禁止修改共享导航。

用户已将J00/J01标PASS并明确要求J02；J02现WAITING_TEST，J03–J12 TODO。17项默认属性与119项定向检查为受限证据，正式数值仍PROPOSED/UNKNOWN，不能自行升级人工PASS。

人工验收最小步骤：

1. 先F5→F2确认原游戏操作、材质、灯光与相机。
2. 打开scenes/tests/jaguar_utility_test.tscn，F6；Inspector选TerritoryDirector及memory查看参数，F4显示既有区域。
3. 连按V记录一串模拟到达，R重开三次，比较virtual route；确认无当前区/刚离开区反复互选。球不动是J02边界，不是假到达；J03才执行动作。
4. I给C兴趣后等待面板更新，观察兴趣衰减/陈旧度/近期扣分；R重置虚拟当前区到F，再0放C障碍，确认不可达排除且不保留失效目标，再0恢复。
5. 将minimum_score临时设为Inspector最大值，候选应全部低于门槛，显示HOLD_OBSERVE/空目标；停止后不要保存测试改值。人工判断可读性，反馈J02验收。

用户J02人工PASS后才J03；先读docs/AI_HANDOFF、Jaguar tracker/13交接和J03提示，再看本轮director/memory及J01地图接口。准确命令见Jaguar交接；本轮未改Main/旧Jaguar/灰盒/输入硬件。默认回归关闭、Q冲突等历史差异保持。

2026-11-16 J03更新：上段J02为历史，用户tracker已PASS；J03代码与52项测试完成，人工WAITING_TEST，J04未实现。运行scenes/tests/jaguar_routine_test.tscn F6，Main不变。当前接口/14参数/人工5步/准确命令见docs/level01/jaguar_ai/13_HANDOFF_TEMPLATE.md的J03段；日志logs/agent_workflow/j03-summary.json。
