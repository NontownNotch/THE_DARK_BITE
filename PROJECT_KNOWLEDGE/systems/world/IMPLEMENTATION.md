# 世界与导航技术实现

## P01接口与实验入口（2026-11-17）

入口 `scenes/tests/animal_lab.tscn`，配置 `resources/animal/lab_config.tres`，`scripts/animal/` 下 Resource 导出为唯一默认源，tres 只覆盖豹/蜥形体及物种能力。AnimalProfile 包含 RigMap/AnimationSet/AttackProfile/InteractionProfile；空骨映射、动作阶段与交互规则表示不可用。Dimensions、LandMotion、WaterMotion、Turn、Animation、Combat、Interaction、Debug 分组；body_radius_m/body_length_m只从body_size_m派生。能力列表为将来配置，不表示已实现。

`LabInputGateway.read_intent()` 输出归一化 AnimalIntent；`IntentAdapter.set_control_owner/submit/consume/clear` 保证 Player/AI 互斥。`AnimalActor.advance(delta,tick)` 断言单调 tick，依次消费意向、能力拒绝、动作钟、Motor、Water/Animation/Grounding、Combat、Interaction、Event。端口 `sample/request/clear` 当前只返回未实施，不查询命中、不写 AnimationTree、不发反馈。Motor.advance/reset_pose 是唯一根位姿入口；P01 不产生位移，期望速度与 motor_pending 明示诊断。没有新增物理回调或旧 Mother.advance 双推进。

State 独立持有 Life/Locomotion/Action、动作时间、未设定HP、交互引用及单调 attack/interaction ID。identity 为 actor_id+spawn_generation+attack_id+interaction_id；reset 先取消/清输入，再增加 generation 并回出生点，不清单调ID。重生获得新 actor_id。暂停冻结动作钟，失焦取消动作/输入；切物种先释放旧交互。`LegacyFacade` 是未接线草案，默认关闭，只读旧状态/单向 begin_return；不转译未知 receive_attack 签名，不驱动旧 advance。

碰撞仅实验层6世界（mask7）、7角色（mask6|7）、8靶（mask0）；生产1/2/3/5不改。VisualRoot形体与逻辑盒独立，无展示scale改变碰撞。Skeleton3D/AnimationPlayer/AnimationTree、显式 MouthSocket/GrabSocket/CameraAnchor 为空接口，RigMap未授权其位置用于结算。水面为可见几何，不宣称已有深度采样。

自动验收：import退出0（用户目录编辑器设置拒写告警）、63项合同0失败、独立场景12帧退出0；系统证书ERROR保留。参数24新ID/3公式，原941ID/39公式不改；新值PROPOSED/UNKNOWN，静态校验0错误/51告警，未采完整默认运行值。详见 `logs/agent_workflow/p01/summary.json`。主场景及所有旧运行源码未改；“feature off不影响生产”依据隔离依赖和零旧源码diff，未执行完整生产玩法回归。

人工步骤：编辑器打开AnimalLab并F6，检查三种成对代理与全部地形；按W再点击Next，面板旧角色期望应归零，新角色须重新按键；Player/AI互切，Reset/Respawn仅影响选中角色；Pause/Collision检查时间冻结与逻辑盒；在配置关闭enabled后F6无模拟。画面、坡/墙角/窄渠通行、最终骨骼/动画、设备/1080p性能均UNVERIFIED；P01未实现运动，不能用这些代理进行完整通行验收。下一编号需用户另行指定。

## P00真实窄渠补测（2026-11-17）

本次只读审计，未改变地形/路径/碰撞或数值批准。原登记B/B_branch带宽3.8不是实体净空；真实Main内存实例沿原中心线132/52处、每处在y=.075/.35/.625向法线两侧各射12m（mask1），552截面中400两侧命中，其余保留未界定。最小有限采样宽B=3.58166（中心-15.95,.35,-2.21875，底部y=.075）、B_branch=3.77765（中心-22.52949,.35,-4.757751，y=.075）；完整碰撞体路径/命中坐标见BASELINE与`logs/agent_workflow/p00_2/channels-measured.json`。这是采样结果，不宣称全水道连续绝对最小值。

184处原母体朝向/180°姿态均clear；45°静态放置B_branch有4处不clear（index9/12/13/14），保留为新Motor/体型迁移风险。分别选两路线身体中心高度最窄且原朝向clear的代表点，原Mother.advance执行前进2s/停步45°/停步180°/自主返回共8项，逐步0重叠；原begin_return分别15.70/12.27模拟秒到真实幼体半径，reason=reachable: mother。未逐段人工遍历，视觉尾部穿岸/完整路线仍UNVERIFIED。

Godot4.7.2真实物理补测退出0，证书存储ERROR保留；隔离start_live=false、临时UDP、停Main自动物理推进，仅定向手动调用原Mother一次/tick。母体逻辑盒1.6×.55×2.8与可见鳄长7.189仍不同，不改既有行为。本次生产Main占用碰撞层1/2/3/5；层4及6–32仅在本快照未见占用，不是全库预留保证。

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

