# 新领地模块技术实现

- Document ID: PK-M17-IMPLEMENTATION
- 标题：新领地模块技术实现
- 文档版本：1.0
- 设计状态：UNKNOWN
- 实现状态：PARTIAL
- 权威状态：当前用户明确原则/源码事实/历史提案分列；不以实现代批准
- 证据来源：jaguar_territory_zone/map/debug/test.gd；jaguar_territory.tscn；jaguar_territory_test.tscn
- 最后验证的 Git commit：296df9b2b67526bdf9a038cf0c8d9099790445b5
- 最后验证日期：2026-11-15（Asia/Hong_Kong）
- 相关模块：M17
- 状态对象：本系统当前原型的功能代码范围；三类文档一致，不以未验收代替代码缺口
- 验证状态：副本J01自验56项0失败；未接Main；人工WAITING_TEST

四个专属脚本：Zone继承Resource；Map适配现有数据/导航；Debug只画区域/锚点/线；Test是独立夹具。两场景：level01/jaguar_territory.tscn含7个内嵌Resource和2节点；tests/jaguar_territory_test.tscn含5个节点，运行时再加载Main为冻结World。

Map.setup(routes,areas,nest)注入既有Waypoints、GameplayZones、幼体中心；提供get_zone/ground/allowed/request_path/path_to_zone/validate。结果ok/reason/points；A返回no_routine_anchor是预期数据边界，不算夹具失败。

Map读取routes._points/_links/_surface及Terrain宽度metadata生成许可走廊；shallow_water_routes为g/g_join，swim_routes列出b/c/e/f/ef等已配置中心线。半宽减去jaguar_radius；未配置水面拒绝。LAND按原surface高度/碰撞检查，不虚构游泳模拟。

17锚点B2/C3/D3/E2/F6/G1（含TRAVEL，同一点可承担不同语义）。A/G低兴趣；许可A/G为SHALLOW_WATER、C为SWIM、其余三种。核心F→E→D→C、D→B、B→G有连通查询。

Fixture在add_child前将Main.InputGateway.start_live=false、pose.port=0，冻结world.process_mode，隐藏原角色/UI；JaguarMotion只移动测试球。1–6选F/E/D/C/B/G，0切C障碍，F4切叠层。--verify-territory自动验证区域/锚点/许可/封路/连续步进/F4。

当前Main没有任何TerritoryMap实例；旧Jaguar仍是生产敌人。没有TerritoryMemory、UtilitySelector、生态Brain或新Splash/伏击实现。J01隔离副本56项0失败，属于受限VERIFIED，模块整体仍PARTIAL。

