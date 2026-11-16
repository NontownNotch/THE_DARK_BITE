# 新领地模块技术实现

- Document ID: PK-M17-IMPLEMENTATION
- 标题：新领地模块技术实现
- 文档版本：1.2
- 设计状态：UNKNOWN
- 实现状态：IMPLEMENTED（领地模块已接Main；后续遭遇能力另列）
- 权威状态：当前用户明确原则/源码事实/历史提案分列；不以实现代批准
- 证据来源：jaguar_territory_zone/map/debug/test.gd；jaguar_territory.tscn；jaguar_territory_test.tscn
- 最后验证的 Git commit：200fad29c7051a0fc38d646c7cb297789571fa7b + 未提交J02（旧J01证据基线296df9b）
- 最后验证日期：2026-11-16（J02定向验证；旧J01记录另列）
- 相关模块：M17
- 状态对象：本系统当前原型的功能代码范围；三类文档一致，不以未验收代替代码缺口
- 验证状态：J01人工tracker已PASS；J02隔离119项0失败与17项默认属性读取；未接Main，J02现用户tracker已PASS；J03人工WAITING_TEST

四个专属脚本：Zone继承Resource；Map适配现有数据/导航；Debug只画区域/锚点/线；Test是独立夹具。两场景：level01/jaguar_territory.tscn含7个内嵌Resource和2节点；tests/jaguar_territory_test.tscn含5个节点，运行时再加载Main为冻结World。

Map.setup(routes,areas,nest)注入既有Waypoints、GameplayZones、幼体中心；提供get_zone/ground/allowed/request_path/path_to_zone/validate。结果ok/reason/points；A返回no_routine_anchor是预期数据边界，不算夹具失败。

Map读取routes._points/_links/_surface及Terrain宽度metadata生成许可走廊；shallow_water_routes为g/g_join，swim_routes列出b/c/e/f/ef等已配置中心线。半宽减去jaguar_radius；未配置水面拒绝。LAND按原surface高度/碰撞检查，不虚构游泳模拟。

17锚点B2/C3/D3/E2/F6/G1（含TRAVEL，同一点可承担不同语义）。A/G低兴趣；许可A/G为SHALLOW_WATER、C为SWIM、其余三种。核心F→E→D→C、D→B、B→G有连通查询。

Fixture在add_child前将Main.InputGateway.start_live=false、pose.port=0，冻结world.process_mode，隐藏原角色/UI；JaguarMotion只移动测试球。1–6选F/E/D/C/B/G，0切C障碍，F4切叠层。--verify-territory自动验证区域/锚点/许可/封路/连续步进/F4。

当前Main没有任何TerritoryMap实例；旧Jaguar仍是生产敌人。J02新增记忆/选择器，已有J03隔离日常执行器，尚无新Splash/伏击；模块整体仍PARTIAL。

## J02 增量（2026-11-16，基线200fad2 + 未提交改动）

- `scripts/level01/jaguar_territory_memory.gd` 为Resource；reset/advance/visit/add_interest/state维护独立时钟及区域记忆。state返回副本；不认识的区域/非法兴趣事件被拒绝。未访问区初始最大陈旧度，访问重置陈旧度并记录前驱；时间/兴趣计算见注册表公式。
- `scripts/level01/jaguar_territory_director.gd` 为Node；setup(map,initial_zone)复制memory配置并重置实例状态；advance(delta,from,behavior_finished)节流重算；record_visit(id)供真实到达调用；evaluate(from)提供显式重算；selection()返回zone_id/action/position/points/reason。
- 候选计算复用Map.path_to_zone；每次重算查询当前位置到候选的真实路径、累加3D段长并归一化。candidates保留输入、七项加权贡献、总分及排除原因；无路径/空路径不参与抽选，不复制导航。
- 当前/前驱/无锚点先硬排除；其后不可达/门槛排除先于目标保持。按总分排序（同分按ID），在高分池内按正分比例抽选。有效目标的保持时间/分差滞回减少抖动；无合适目标返回HOLD_OBSERVE，position=本次from且points为空。setup的seed=0随机化，非0可复现。
- `scenes/tests/jaguar_utility_test.tscn`、`scripts/level01/jaguar_utility_test.gd` 组合未改的J01夹具，冻结其测试球；V模拟到达、R重开、I向C注入区域兴趣、0切C障碍、F4看区域。只移动调试目标文字，不移动角色；没有接NoiseEvent、母体或Director。
- `tests/jaguar_utility_test.gd` 使用可控地图double检验公式/时序/序列，另实例化真实J01地形查路径与实体阻挡。119项/0失败；三种固定种子各生成不同逻辑序列，同种子复现；不称为三次真实巡逻。
- 数值证据：`PROJECT_KNOWLEDGE/parameters/evidence/j02_utility_runtime.json`；17项默认属性仅采样独立fixture。注册表新增20 ID（含3项静态调试布局），关联19项旧区域值消费，新增记忆/效用/选择三公式；旧值、覆盖及历史不覆盖。全量阈值、约束与算例由DESIGN生成区提供。

## J03 增量（2026-11-16历史独立交付；当前生产接入见末节）
JaguarRoutine注入actor/map/director/motion；begin_zone随机遍历区域可达活动锚点，锁定路径与活动，advance只推进记忆至动作完成后evaluate；没有活动锚点则在travel_anchor观察。真实到达才record_visit。速度依据剩余3D路径长、转角与加速度，复用Motion逐步碰撞检查；有限转速可读朝向。失败/无进展转限时观察重试，不瞬移补位。request_stalk只接受显式可达位置，无感知查询。
四动作时长Vector2导出，执行端排序/floor；REST偶尔摆头，其他动作缓慢转向。独立fixture有橙红测试球、鼻端标记与一次性低头包络（嗅闻/水面检查），属无模型动画占位。1–4仅调试指定活动区，默认自主Utility选择。Main仍旧Jaguar。
52项0失败，含真实F/E/D/C移动/计时、静态与动态碰撞、无目标重试、实际自主多轮；14默认读取到evidence/j03_routine_runtime.json。视觉/自然节奏/硬件人工WAITING_TEST。接口/参数/命令/人工5步见Jaguar 13交接当前J03段。

## 当前生产接入与状态切换阻塞修复（2026-11-16）
JaguarActor已在Main组合本模块与J04–J07；上述Main旧Actor/未接入叙述属于历史。Map.setup为现有水道建立保守包围盒网格，cell_size=max(connector_half_width,jaguar_radius)，非正回退全扫描；精确许可条件不变。每次查询仅快照当前语义碰撞盒的逆变换/半尺寸/许可标签，查询内复用相同点判断。
Director.evaluate同步包裹Map.begin_path_batch/end_path_batch，底层Routes.begin_jaguar_batch/end_jaguar_batch共享本次图点高度、图内边检查及Map许可缓存；调用返回清空。批次内不得推进物理世界/修改配置；虚拟端点按坐标区分，不复用不同目标的附件结果。Jaguar改用欧氏下界A*，母体保持Dijkstra；无数值调整，图成本公式不变，动态实际移动仍逐步扫掠。
新增导航32项验证2667点与旧原生Area/线性水道判断一致、同批/独立路径一致、关闭水道下一调用立即生效、变换区域及A*/Dijkstra成本；本轮Utility119/Routine52/Main33/Search27/Combat25均0失败。实测严重切换峰值约915→43ms，随机活动序列不同，不称GPU帧率或普遍60fps通过；人工流畅度/完整遍历仍UNVERIFIED。源哈希/证据见parameters/evidence/jaguar_navigation_runtime.json，准确命令和失败/限制见logs/agent_workflow/jaguar-hitch-summary.json。
