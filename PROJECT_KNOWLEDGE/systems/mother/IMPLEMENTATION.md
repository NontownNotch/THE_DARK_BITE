# 母体运动技术实现

## 给设计者

按住 W 朝岸游，有通路时母鳄会沿一侧转开。贴岸按 E 也能原地转完半圈。浅底接触身体时仍保持游姿。遇到其他动物仍有碰撞，Space 仍可咬击。

在岔口按住 A 或 D 可以改变绕行方向。母鳄会在你指的那侧找有空位的水路。选好后松开方向并继续前进，她会接着完成这一侧的转向。岸边扑咬后，她会落回能继续游动的位置。

## 给 Agent

普通移动在显著转向的新边沿或反转时清除旧绕行。持续同方向输入时保留同侧候选。松开转向后，`_navigate` 用已接纳的绕行朝向与短前瞻接续转弯，直到对齐或同侧候选失效。返航沿原自主调用。物理母鳄的水平或上升碰撞结果由 `_has_swim_landing` 按拟合躯干试扫至浮姿高度，须能浸水且无妨碍游动的斜面或墙体重叠。

P14.2c 试用。开启 `use_mother_p07_water` 复用原浮力阻尼，P06 跃咬拥有动作位移优先权，完成后回到实图浮姿。水平避障与返航沿用 Main Motor。合场从团聚后下游出口开放起启用同一套物理浮游和坡面脱困，进入守护流程时复用已安装的探针。开场重置后恢复开场探针端口和移动策略。Main 中 R 清竖速和探针状态，边沿 ID 单调，并在 Main 结算后发出。

共享 `MainMotherMotor` 删除母体登岸状态和落脚搜索。Main 和守护装配调用 `restrict_to_water`，普通移动和受击候选走原局部绕障。两入口用 `AnimalWaterVolume.has_swim_column` 从水面向下检查水面是否被实体占据，守护还查地图边界。浮沉、动作和动作滑动通过同一个 `motion_constraint` 复核碰撞后的实际落点。出水纠偏回滚到该段起点，浮沉再取竖向试扫，动作在记录咬击路径前停止该段。水面上方遮挡由实体躯干扫掠处理，西侧浅滩回口可通过。`LocalAvoidance.swim_only` 检查迎坡及斜面重叠，浅底仍可挡竖移。开场复用既有洞道水深查询。

Main P06 Inspector `mother_p06_body_width_scale` 控制横向，`mother_p06_body_z_bounds_m` 控制前后边界。Motor、Waypoints 和青色线框共享实际盒及局部偏移。B 或调试按钮显示碰撞盒，R 保持显示。吻部利用自身拟合尺寸，显示为橙色。

P14 母鳄吻部避障。Main P06 使用由拟合头盒与展示比例派生的探测体，参与前移、转向子步和沿墙判断。守护副本通过 `MainMotherAvoidance.bind_head_to_peers` 将其掩码设为现有 P11 同行层，并排除自己的 PeerCore。豹和蜥的实体核心按各自生命周期启停。躯干仍做地形扫掠，P08 吻端扫掠和 CombatResolver 的遮挡校验独立执行。普通推进停住后，Mother 检查可游方向，并持续使用已通过扫掠的让位方向，直到该方向受阻、恢复前进或用完距离。吻部地形导向可在有限让位中放宽，躯干和水域仍受检查。浮游躯干已有浅坡重叠时，MainMotherMotor 用逐帧受限的实体分离释放接触，要求分离目标浸水且躯干有净空。原返航重规划保留。网格弯身与实窗画面待验。

P14 母鳄水线。P06 已启用且位于合规水域时，普通 Motor 用可见水面节点的世界高度、逻辑盒高和 P07 浸没比例计算中心高度。物理母体的 `AnimalWaterProbe.swim_only` 只采表面与浸没，选 SurfaceSwim 或 Airborne。竖向移动沿用 P07 限速与碰撞扫掠，水中的浅底支撑不触发涉水、陆行动作或脚底 IK。B 主渠返航经过实图定向检查。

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

MotherBurst 为 RefCounted。突进默认 5 m/0.35 s，急转 0.45 s/180°，冷却 1 s。急转经 `_quick_turn_clear` 按≤0.05 rad 核对同行躯干与已绑定同行层的吻部。Motor 的竖向试扫只在急转中应用所得竖向位移。普通转动、平移和突进继续使用原地形扫掠。突进期间一次攻击缓存经 `take_chained_attack` 归还 GameLoop，仍走 CombatResolver；当前 dash 输入入口关闭。

GameLoop.pursuit_return_enabled=false。开启时仍要求：弱敌确认已解除、Jaguar不是CHASE、弱敌撤离结果、离幼体>8、前进且实际位移朝敌并远离巢穴，持续≥1.2s才begin_return。此条件比“安全且离远”更严格；不是默认已验证产品闭环。

