# 领地模块交接与J01闸门

- Document ID: PK-M17-HANDOFF
- 标题：领地模块交接与J01闸门
- 文档版本：1.0
- 设计状态：UNKNOWN
- 实现状态：PARTIAL
- 权威状态：当前用户明确原则/源码事实/历史提案分列；不以实现代批准
- 证据来源：Jaguar tracker/handoff/mapping；本轮VALIDATION
- 最后验证的 Git commit：296df9b2b67526bdf9a038cf0c8d9099790445b5
- 最后验证日期：2026-11-15（Asia/Hong_Kong）
- 相关模块：M17
- 状态对象：本系统当前原型的功能代码范围；三类文档一致，不以未验收代替代码缺口
- 验证状态：副本J01自验56项0失败；未接Main；人工WAITING_TEST

模块只负责数据/路径许可/调试，不负责选目标、敌人状态、关卡结果或输入新动作。输入routes/areas/nest与目标区，输出Resource/许可结果/报告；复用Waypoints/JaguarMotion，禁止顺带改原导航。

当前J00看板PASS（历史文档称用户标记）；J01 WAITING_TEST；J02–J12 TODO。此考古没有改变这些状态，也没有因独立测试通过而升级人工闸门。

人工验收最小步骤：

1. 先F5→F2确认原游戏操作、材质、灯光与相机。
2. 编辑器打开scenes/tests/jaguar_territory_test.tscn，F6；F4显示区域与17锚点。
3. 2→3→4→1，等待球每次到达；5/6看B/G；确认连续移动、A无日常锚点、G仍低兴趣。
4. 0放C障碍，再4应明确失败不瞬移；再0移除，再4恢复路径。
5. 人工判断岸水位置/锚点适宜度/视觉；这些不是自动56项能替代的结果。

只有负责人明确确认J01人工验收后，未来才能按授权执行J02。本次未获J02开发指令。接手先读旧13_HANDOFF_TEMPLATE/16_PROJECT_MAPPING的J01增量，文件名TEMPLATE不意味着内容空白；不要只读前面的J00旧截面。

