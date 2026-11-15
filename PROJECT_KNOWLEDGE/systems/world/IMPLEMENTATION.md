# 世界与导航技术实现

- Document ID: PK-M06-07-IMPLEMENTATION
- 标题：世界与导航技术实现
- 文档版本：1.0
- 设计状态：UNKNOWN
- 实现状态：IMPLEMENTED
- 权威状态：当前用户明确原则/源码事实/历史提案分列；不以实现代批准
- 证据来源：terrain.tscn、cover_dressing.tscn、gameplay_zones.tscn；waypoint_routes/gameplay_zones/semantic_zone/waypoint_debug/jaguar_motion
- 最后验证的 Git commit：296df9b2b67526bdf9a038cf0c8d9099790445b5
- 最后验证日期：2026-11-15（Asia/Hong_Kong）
- 相关模块：M06-07
- 状态对象：本系统当前原型的功能代码范围；三类文档一致，不以未验收代替代码缺口
- 验证状态：静态场景/引用与隔离启动；全路线/视觉UNVERIFIED

terrain有3813个节点声明，含1999个MeshInstance3D、447个StaticBody3D、1138个CollisionShape3D、12个Marker3D；cover_dressing另353个声明，含实体遮挡与装饰。数字是静态声明，不含全部运行展开。不存在NavMesh/NavigationAgent主实现。

SemanticZone是@tool Area3D，导出zone_id、priority、environment_kind、haptic_environment、cover/noise倍率；点包含测试使用BoxShape本地坐标。GameplayZones专属MotherProbe跟随非物理母体，按区域优先级判重叠，get_exposure_at还提供即时位置查询。

Waypoints在Mother内部运行时建立，基于手写点/边、地形表面、角色半径、坡度/台阶与实际扫掠；request_path返回ok/reason/points。直接通路可先通过，不能直达再图搜索；无路不随机瞬移补救。

JaguarMotion把已有路径交给旧Jaguar或J01测试球连续走，维护步长、转向、blocked/reason，不负责感知或目标评分。WaypointDebug只在开发显示时提供预览/数字快捷测试；测试起点可能瞬移，不可当正常角色导航行为。

地图语义上下文供感知、噪声、相机、反馈读取，区域不直接决定命中或关卡完成。脚本与节点名依赖Main/TerrainRoot等既有结构，后续编辑须保留。

