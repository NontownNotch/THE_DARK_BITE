# ARCHITECTURE — MVP 与长期扩展接口

## 目录建议（按任务逐步生成，不要预先创建空脚本）

```text
scenes/main.tscn                 场景合成、相机、环境；人类可改视觉
scenes/mother.tscn               母体独立场景
scenes/offspring.tscn            幼体组
scenes/enemy.tscn                敌方独立场景
scripts/core/game_loop.gd        守护→威胁→脱离→返回状态
scripts/core/input_gateway.gd    键盘 / Pose / 手柄统一意向
scripts/behavior/mother.gd       自主移动、路线选择与回归
scripts/behavior/enemy.gd        接近、逃离；只实现一个实例
scripts/input/pose_receiver.gd   UDP 数据+超时检查
scripts/input/dualsense_adapter.gd 读取/输出硬件，支持无设备降级
scripts/feedback/feedback_manager.gd 震动/扳机/声音事件调度
scripts/ui/debug_overlay.gd      显示状态、来源、阈值与故障
bridge/pose_bridge.py            摄像头+MediaPipe，向本机发简短数据包
config/interaction.json          调试参数/阶段阈值（如确需）
```

## 依赖方向（只能单向）

`键盘 / pose_receiver / dualsense_adapter → input_gateway → game_loop/mother`；
`game_loop + enemy + mother → feedback_manager → dualsense_adapter`；
`debug_overlay` 只观察，不修改核心状态。

**严禁** `mother.gd` 直接调用 MediaPipe/HID/Windows 系统 API。核心 loop 在不连接任何硬件时也必须能够运行。

## 定义边界
- `InputGateway` 每物理帧生成 `intent`: `{side: -1|0|1, turn: -1.0..1.0, forward: -1.0..1.0, attack_pressed: bool, source: str}`。`side`保留分支选择/旧输入兼容，`turn`为连续转向强度；键盘为±1。`side=0/turn=0` 是**没有新意向**，不能强制母体朝向归零。母体在`turn_speed`导航上限内按进退强度缩放玩家转速，以`steering_response/steering_brake`分别起转/卸力，反向先刹至零；转弯按实际角速度适度收速，不按身体偏移直接改位置。参数见`CONTROL_SPEC.md`。
- **给 Agent**　`quick_turn_pressed` 的硬件入口由 DualSenseAdapter 读取 L1/R1，InputGateway 识别双按的单次边沿，双释放后重武装。独立开场沿用 `opening_controls`，守护副本用 `keyboard_quick_turn` 启用同一 E 键边沿。校准、失焦、模式切换及断线清武装，断线用 `motion_interrupted` 取消动作。历史 pitch_flick 不转发，`dash_pressed` 关闭。
- `GuardLoop` 从开场首帧调度母鳄动作与遭遇，持续持有战斗、反馈、幼体和 `GuardAlarm` 的幕次报告。`OpeningFlow` 提供原九幕的意向限制、遭遇标记和镜头编排。`COMPLETE` 开河口并安排首刷，`CameraRig` 随河程混合构图。加载时准备隐藏的守护演员和界面，开场幼体沿原路线推进，局部位移由守护 Shoal 计算。母幼实际到齐后按实时队形分帧构建群游水路，同时启用守护遭遇和区域诊断，同一航线服务沿用下游水路。开场重置会复原表现、群游状态和倒数。独立守护从自己的回合开局起算。
- 开场遭遇用幕次票据登记幼体、威胁类型及解除事件。白木以原受击盒受理正面咬合，两个侧翼各自登记和解除弱警报。开场的撤离门禁等待两个实际出口。`GuardAlarm` 在物理帧汇总同一威胁的呼救，用既有来源仲裁驱动描边、叫声和 `FeedbackManager` 方向触觉。避难湾解警后，GuardLoop 按母鳄到实时群中心的距离结算一次 GuardLife 恢复，并沿用团聚叫声、方向触觉和 Shoal 环游。剧情归队、离场和刷新的门禁由原开场流程处理。
- 开场豹的母体接触门禁向同一 `GuardLife` 提交已确认命中。母体血条从开场启用，读取该生命池和警报，带队进入守护时保留同一实例与动画。开场母体归零锁住流程，按 R 重载；健康状态下重来重置生命，解析器的攻击编号继续递增。
- `mother_burst.gd`只持有限距离突进/180°快速转身与攻击缓存；Mother提供现有形状扫掠，转身额外分段查中间姿态，不改普通导航。RETURN优先清除短动作。突进期间缓存攻击档位，完成后由`take_chained_attack()`一次性取走，GameLoop仍调用既有CombatResolver，不绕过阶段/前摇/距离/冷却；校准、失焦、失联、重置清掉缓存。
- `GameLoop` 状态：`GUARD`, `ALERT`, `APPROACH`, `DISENGAGE`, `RETURN`, 可加 `ATTACK_RECOVERY` 短暂子状态。状态变更只在一个控制器里判断。
- `Mother` 开阔地 A/D 为渐进转向，W/S 沿实际朝向进退；中立停止追加转向，松开进退不自主移动、不追踪敌人。移动子状态为 `MANUAL/BRANCH/AVOID/BLOCKED/RETURN`，碰撞安全优先于所有移动，RETURN 优先于玩家意向。
- T独立校准：网关调用现有Pose/手柄校准接口，发`recalibration_requested`；GameLoop仅连接`Mother.clear_motion()`。意向可选`motion_paused=true`在校准/回中期间阻止母体advance（包括RETURN），清角速度/短动作/攻击缓存，不改位置/朝向、导航路径或关卡状态。母体普通移动无缓存线速度，每帧从进退意向生成位移；冻结不把move_speed/return_speed参数设零。完整开场与守护中的 R 由网关发出 `game_restart_requested`，GuardLoop 延后进入项目配置的启动场景。死亡末姿计时结束直接进入主菜单。原型和独立实验场景继续接收 `reset_requested`。
- 仅在外部感知确认狭窄岔口并调用 `set_branch_context(true, left_yaw, right_yaw)` 后，A/D 才选择分支；离开须清除上下文。当前灰盒无道路感知，不伪造岔口。形状扫掠只检测现有碰撞体；局部绕行失败则停下，不宣称全局寻路。
- 以下为原弱敌分支（开关仍默认关闭）；J11独立语义回归见JaguarIntegration。`GameLoop` 仅在低威胁逃敌、超出幼体距离阈值、玩家持续前进且实际运动朝敌人并继续远离幼体时累计追逐；中断即清零。超过追逐时长才 RETURN，进入幼体合理半径即停止，不强制回出生坐标。远处停留/侧行/主动回家不触发自主转向。
- `Enemy` 有 `patrol/approach/flee` 行为及距离、威胁等级；可替换成更复杂 AI，不更改 InputGateway。
- Jaguar领地许可用空间索引缩小候选后保留精确判断；TerritoryDirector.evaluate同步包裹Map.begin_path_batch/end_path_batch，转交Routes.begin_jaguar_batch/end_jaguar_batch，只共享本次查询的区域快照、许可、图点高度及图内边检查。虚拟端点按坐标区分，批次退出清空，不跨帧缓存，不允许批次内推进物理世界或修改导航配置。Jaguar以欧氏下界A*展开，母体保留原Dijkstra顺序；逐步碰撞扫掠和既有数值不改。
- Jaguar生产入口为`GameLoop → scenes/level01/jaguar_actor.tscn`，替代旧`behavior/jaguar.gd`；子场景组合J01地图、J02记忆/选点、J03 Routine、J04感知、J05调查、J06遭遇/母体接收器、J07搜索。Actor只桥接真实母体姿态、事件和重置，唯一行为更新仍是`observe → Encounter.advance`。NoiseEmitter.current_time()提供已有单调时钟；排队声音在同帧行为更新后按原快照验证，区域传播已由Emitter计入，不再次乘系数。MotherReceiver.accepted_hit→Actor.mother_struck→GameLoop→FeedbackManager；不增加HP或直接硬件调用。reset()接口清调查/遭遇/搜索旧状态，R不重复绑定信号，攻击ID保持单调。J08–J10已接入；J11以JaguarIntegration消费Actor.guard_context/semantic_event，区分巢穴入侵与母体搜索，已放弃后的外向追逐才计过度追杀；无直接危险且离幼体过远时复用Mother.begin_return，不改母体运动。合法强敌结果后回归/抵达推进RETURN/COMPLETE；搜索失败只恢复Routine，不发遭遇完成；旧Jaguar仅保留独立legacy回归。
- `FeedbackManager` 只接受语义事件（`offspring_warning`, `water_ripple`, `attack_weak`, `attack_strong`, `threat_fade`, `return_home`及J11的`jaguar_*`状态边沿），不感知 HID 命令细节。
- 环境触觉同样经GameLoop→FeedbackManager→DualSenseAdapter：传母体实际水平位移速度、当前SemanticZone.haptic_environment(OpenWater/RootWater)，按区域性质而非水道宽度/遮蔽状态判根系；区域优先级沿用get_exposure_at。GameLoop.water_haptics资源配置强度/阈值，不修改母体行为。
- 环境PCM独立350ms控制租约、150ms平滑、缓存录音交叠循环；水流与根系为加法叠加，不以根系权重替换水流。高优先反馈打断，停下淡出，失焦/暂停/校准/重置立即清空。游戏PCM桥keep-triggers不写扳机命令，仅由既有扳机桥输出；实验台隔离模式不变。基础Rumble是失败回退，不称HD。
- 扳机墙就绪/卸力同样经FeedbackManager→DualSenseAdapter；InputGateway意向可选`attack_released: bool`表示双扳机均回释放阈值，不携带原始轴值或硬件命令。输出资源触发先off、短间隔后轻振；Python保持off基线，不在按住期间恢复阻力，直到新鲜release意向重新建立墙。安全关闭取消待发振动。
- `DualSenseAdapter` 导出功能状态：`buttons_ok`, `motion_ok`, `rumble_ok`, `adaptive_trigger_ok`, `hd_haptics_ok`。这些值只由**实际功能测试**确认，不能仅凭设备连接判真。
- 镜头观察独立于母体转向：Adapter将有效gyro沿重力轴投影为`camera_look∈[-1,1]`，沿去除重力分量的手柄右轴投影为`camera_look_pitch∈[-1,1]`；Gateway发`camera_look_requested(value, enabled, pitch_value)`，CameraRig订阅并做有限左右/上下观察，两轴独立回中、不滚转画面。俯仰叠加在原自动构图上；镜头不读取硬件、不修改母体。失效清两轴、100ms未获新意向自动回中；画面角宽及跟随滞后共同受可调水平160°/垂直140°游戏视域约束，非生物学参数。

## Pose UDP v3（兼容 v1/v2）合约
- 动态肩部中立的只读上下文例外：PoseReceiver按配置NodePath读取母体returning，经自有stdin发neutral_context(allowed,sent_unix_ms)心跳；不改行为/关卡状态。Python租约<350ms且明确非RETURN才允许修正，未知/失效冻结；外部桥接缺上下文也冻结。UDP仅额外附neutral_state/shoulder_neutral诊断，原运动合约不变。
- Python 每 50–100ms 向本地 `127.0.0.1:5055` 发送单行 UTF-8 JSON。**不能广播、不能发送摄像头原始画面**。
- 示例：`{"v":1,"seq":17,"side":-1,"quality":0.90,"valid":true}`。
- 当前桥接发v3：Face矩阵Pitch控制forward，Pose 11/12双肩中点相对中立横向位移/固定校准肩宽控制x；Roll不控制转向，不读髋部。头/肩通道独立校准，丢脸清forward、丢肩清x；valid/calibrated为至少一通道可用，失效通道必须为0；整帧过期/相机失联两轴归零。v3必填forward，旧包forward=0；网关不使用手柄俯仰进退并屏蔽突进与手柄甩动，仅L1+R1可发quick_turn_pressed。其余v2字段：`x∈[-1,1]`、`session`、`revision`、`calibrated`、`paused`、`capture_id`、`capture_age_ms`和`sent_unix_ms`；完整规则见CONTROL_SPEC，接收器不二次肩宽归一化。
- 可选 head_yaw_deg 由已校准且有效的面部通道发送，PoseReceiver 按 capture_id（单调采集纳秒）识别双向横摆。旧包仍可驱动原两轴。
- 仅最新帧进入推理；接收器同时检查采集年龄、同机UTC发送到接收的年龄、接收后本地等待，总预算300ms。Python/Godot单调时钟零点不比较；UTC回跳/未来包保守失效，重复capture_id不刷新有效期，预览不参与就绪判断。
- Python 采集、识别并在内存生成缩小预览。127.0.0.1:5056 HTTP 提供 `/preview.jpg`（画面与肩部、面部识别标记）和 `/camera.jpg`（纯画面）。Godot 在校准和游玩时请求 `/preview.jpg`，有新鲜帧时绘制，V 开关显示。游玩中 PoseReceiver 的整体追踪状态从正常转为丢失时打开预览，恢复时关闭自动预览。独立 CLI 的 OpenCV 窗口显示调试读数。Godot 只通过本机 HTTP 接收 JPEG，预览帧保存在内存。失焦时网关输出零意向并持续识别，回到游戏后使用新鲜输入且扳机须先释放。F2 关闭及正常退出只清理自有进程。
- 侧向：左=-1、中立=0、右=+1（实际镜像以现场校准为准）。
- v1兼容路径若350ms未收到有效新包，标记`tracking_lost`；v2采用上述更严格300ms总年龄预算。不追加新方向、保持已确认路线，允许键盘接管；不能保留旧非零转向速度。忽略乱序消息；协议变更同步`docs/CONTROL_SPEC.md`。

## 测试与编辑策略
- Windows 是唯一 3 天交付平台。macOS 后续只需替换 DualSenseAdapter/测试硬件；行为核心不变。
- 不在开阔场景套用固定航点路线；本次只更新行为状态，不增加道路、障碍或 NavMesh。真实障碍/岔路验证待有相应内容后进行。
- 参数暴露到 Godot Inspector（`@export`），让非程序员能调整速度、半径、阈值、声音、颜色。
- 推荐 `signal` 触发语义事件；不引入全局事件总线、ECS、DI 框架或数据库。

## J08当前接口（2026-11-16）
GameLoop动态组合SplashEscape；InputGateway.read_intent的splash_escape合并桌面Q与摄像头快速反向摇头的一次性边沿，Q映射可配置。顺序NoiseEmitter.sample推进共享时钟→SplashEscape.advance→Jaguar.observe→Encounter.advance→排队hearing。SplashEscape只请求意向，不修改母体移动；实际水域/冷却/前摇后经Actor.receive_splash调用既有J04定向射线。Encounter独占JaguarDisruption.advance，挂起常规行为并保持攻击冷却，后退复用Map/Motion许可与实际扫掠，恢复后走真实连续确认或已听快照调查/J07冻结点搜索。NoiseEmitter.emit_splash沿共享兼容总线发事件；本地粒子/水声无硬件直连、无伤害/伏击计数。Main场景不变；详情Jaguar 13当前交接与encounters IMPLEMENTATION。
