# 母体运动技术实现

- Document ID: PK-M05-IMPLEMENTATION
- 标题：母体运动技术实现
- 文档版本：1.0
- 设计状态：CONFLICT
- 实现状态：PARTIAL
- 权威状态：当前用户明确原则/源码事实/历史提案分列；不以实现代批准
- 证据来源：scripts/behavior/mother.gd:58/134；mother_burst.gd:27；scripts/core/game_loop.gd:9及_update_pursuit
- 最后验证的 Git commit：296df9b2b67526bdf9a038cf0c8d9099790445b5
- 最后验证日期：2026-11-15（Asia/Hong_Kong）
- 相关模块：M05
- 状态对象：本系统当前原型的功能代码范围；三类文档一致，不以未验收代替代码缺口
- 验证状态：隔离启动；动作手感/完整返航与通行UNVERIFIED

Mother继承MeshInstance3D。碰撞代理使用BoxMesh AABB与Physics shape query；不是CharacterBody3D/move_and_slide。前瞻、侧绕、接触切线与有限角落让位均在现有小范围避障里；实际移动调用advance(intent,delta)。

Mother._ready创建内部Waypoints，依赖Main/TerrainRoot、GameplayZones及幼体中心。移动状态MANUAL/BRANCH/AVOID/BLOCKED/RETURN。set_branch_context有接口但没有生产调用者负责判断岔口。clear_motion清角速度/短动作/攻击缓存；motion_paused在校准时连RETURN也停止位移而保留路径/位置。

begin_return通过WaypointRoutes请求路径；返回到合理半径，不强行回出生坐标。路径受阻仅一次重规划，仍失败就停止并报告原因。

MotherBurst为RefCounted：突进默认5m/0.35s，急转0.45s/180°，冷却1s；使用Mother提供的扫掠，急转按≤0.05rad检查中间姿态。突进期间一次攻击缓存经take_chained_attack归还GameLoop，仍走CombatResolver前摇/范围/冷却；当前dash输入入口关闭。

GameLoop.pursuit_return_enabled=false。开启时仍要求：弱敌确认已解除、Jaguar不是CHASE、弱敌撤离结果、离幼体>8、前进且实际位移朝敌并远离巢穴，持续≥1.2s才begin_return。此条件比“安全且离远”更严格；不是默认已验证产品闭环。

