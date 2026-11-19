# 母体运动技术实现

P14.2c 试用。开启 `use_mother_p07_water` 复用原浮力阻尼，P06 跃咬拥有动作位移优先权，完成后回到实图浮姿。水平避障与返航沿用 Main Motor。R 清竖速和探针状态，边沿 ID 单调，并在 Main 结算后发出。

岸线试用使用真实躯干偏移查找落脚点，前后意向共用 P07 BankTransition。主动推进时同时扫掠躯干及吻端，放开意向、失去水体或碰到阻挡时取消。倒退上岸夹具实际落到干地，正向仍被吻部检查中止。完整岸线验收待办。

Main P06 Inspector `mother_p06_body_width_scale` 控制横向，`mother_p06_body_z_bounds_m` 控制前后边界。Motor、Waypoints 和青色线框共享实际盒及局部偏移。B 或调试按钮显示碰撞盒，R 保持显示。吻部利用自身拟合尺寸，显示为橙色。

P14 母鳄吻部避障。Main P06 使用由拟合头盒与展示比例派生的探测体，参与前移、转向子步和沿墙判断。接触时允许不加深的切向或退出位移。返航停滞经现有重规划后回退躯干盒，抵达后恢复吻部探测。头盒是避障代理，网格弯身与攻击贴墙画面待验。

P14 母鳄水线。P06 已启用且位于合规水域时，普通 Motor 用可见水面节点的世界高度、逻辑盒高和 P07 浸没比例计算中心高度。竖向移动沿用 P07 限速和碰撞扫掠，开场也执行。B 主渠返航经过实图定向检查；完整岸线和浮力阻尼仍待接入。

2026-11-19 P14.2a。Main 的 `use_mother_motor` 是启动开关，默认关闭。启用后 `main_mother_motor.gd` 通过实际碰撞体的查询推进原平面运动，使用旧盒尺寸、导出运动值和同一个 Waypoints。Motor 发布位姿、运动状态和返航结果给 `MotherPlaceholder`，PoseReceiver 等现有消费者继续读取它。原 GameLoop 位移采样独占移动噪声。R 增加代际并清路径，T/失焦/断线中止当前攻击和水花，保留关卡进度。实图 61/61，旧路径 53/53。

P14.2b 的 `use_mother_p06` 同时启用平面 Motor。动作期间由现有 AnimalMotor 轨迹求解接管同一物理体，路径终点和真实位移供原门面及 P08 扫掠读取。实图水域沿用 SplashEscape 判定，P07 浮力与岸线物理待 P14.2c。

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

