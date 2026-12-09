# UI_ARCHITECTURE — 结构、边界与接口映射

UI00 于 2026-12-09 完成工作区静态审计。工程根目录为 `C:/KAIXIN/the-dark-bite`，配置入口见 [project.godot](../../project.godot)。本机 Godot 控制台程序报告 `4.7.2.stable.official`，与项目要求的 4.7.2 Standard 一致。工程特性为 `4.7`，渲染器为 GL Compatibility。表中接口来自现行源码，正式 UI 接线由后续任务执行。

## 只读显示层

现有状态/语义事件 → 最小 UI 读取适配 → 可复用 Control 组件 → 独立 HUD / 菜单场景。Theme、局部 CanvasItem Shader 和参数资源供界面复用；正式 HUD 使用独立 CanvasLayer，与 DebugOverlay 分离。

UI 不建立第二套游戏状态管理器。表示层可以缓存显示状态、动画状态、有限波形历史和警报队列，但不得把它们作为生命、安全、威胁或自主行为的权威数据。菜单命令只调用既有受支持入口，不把“UI 只读”误解为不能请求暂停、重试或校准。

先复用既有组件和事件；只有 UI 所需而缺失的显示接口允许最小扩展。接口缺失时登记未接入，不为填满面板添加 AI、生命值、感知能力或硬件驱动。

## UI00 审计记录

| 系统 | 现行路径与接口 | 接入边界与清理 |
| --- | --- | --- |
| 工程及试玩入口 | [main.tscn](../../scenes/main.tscn) 是 F5 配置入口，由 [game_loop.gd](../../scripts/core/game_loop.gd) 和 [level_director.gd](../../scripts/level01/level_director.gd) 驱动。F6 试玩用 [opening_sequence.tscn](../../scenes/opening/opening_sequence.tscn) 或 [main_guard.tscn](../../scenes/guard_loop/main_guard.tscn)。[opening_downstream.gd](../../scripts/opening/opening_downstream.gd) 在开场内部接续守护。 | 合场复用开场母体、镜头和 `InputGateway`。HUD 应按当前体验绑定一次，避免在内嵌守护启用时重复挂载。主菜单和返回主菜单入口未见。 |
| 现有 HUD、Theme | [opening_controls.tscn](../../scenes/opening/opening_controls.tscn) 继承 [opening_bay.tscn](../../scenes/opening/opening_bay.tscn) 的 `Overlay`，含 `Controls`、`Depth`、`Action`。完整开场同层含 `Objective`、`AlarmLetter`、`ForwardDim`。守护 `ObjectiveUI` 由 [objective_ui.gd](../../scripts/ui/objective_ui.gd) 接收 `objective_changed(id: String, text: String)`，已导出面板底距和高度。 | 复用字幕、提示时机及目标文案事件。完整开场角落读数默认隐藏，随 F1 切换，居中教学保留。守护目标面板已有 F1 可见性钩子。已查场景使用局部 Theme override，未找到共享 UI Theme、专用 CRT 或仓内候选字体。 |
| 调试、试玩 | [debug_overlay.gd](../../scripts/ui/debug_overlay.gd) 为独立 CanvasLayer，F1 切换，V 在支持条件下显示本机标注预览。[playtest_menu.gd](../../scripts/guard_loop/playtest_menu.gd) 是守护动态 CanvasLayer，M 打开，含调试生成、重开和攻击音频输出选择。 | 正式 HUD 使用独立 CanvasLayer，保留调试行为。预览层随 DebugOverlay 清理，检查 F1、V、M 和新 HUD 的重叠及输入焦点。 |
| 幼体成员、群体状态 | 基线场景有两个占位。独立守护 `GuardMap.juvenile_paths` 登记五个锚点。完整开场由 [opening_rescue.gd](../../scripts/opening/opening_rescue.gd) 的 `regrouped_juveniles() -> Array[MeshInstance3D]` 提供当前五只，合场沿用原节点。[opening_juveniles.gd](../../scripts/opening/opening_juveniles.gd) 管理幕次队形，[juvenile_group.gd](../../scripts/guard_loop/juvenile_group.gd) 提供 `is_gathered()`、`is_alarm_frozen()`。 | 用实际成员创建图形，节点身份只在本轮有效。`is_alarm_frozen()` 也用于试玩预演。独立守护警报多为群组信号，当前缺逐个可知性、独立健康或死亡状态。个体未知、群体失败和明示个体危险分别表达。 |
| 幼体危险、威胁 | [opening_events.gd](../../scripts/opening/opening_events.gd) 继承 [guard_alarm_events.gd](../../scripts/guard_loop/guard_alarm_events.gd)。`danger_changed(event: Dictionary)` 包含 `ticket: Vector3i`、`id: StringName`、`juvenile/threat: Node3D`、`position: Vector3`、`active: bool`、`pair: String`、`kind: StringName`、`mark_location: bool`。`active_dangers()` 和 `scope_changed(keep_danger: bool)` 支持快照与清理。[guard_alarm.gd](../../scripts/guard_loop/guard_alarm.gd) 提供组级 `alarm_started/alarm_ended(species: StringName)`。 | 开场用票据和 `pair` 区分多只或多威胁。沿 [opening_alarm_cues.gd](../../scripts/opening/opening_alarm_cues.gd) 和现有音频门禁确定可呈现的位置。`jaguar_sight_changed` 是豹对目标的视野确认，主要用于分镜与关卡事件。守护 `entry_resolved` 属于请求裁决。 |
| 感知和环境反馈 | [guard_sortie.gd](../../scripts/guard_loop/guard_sortie.gd) 的 `sense_result(candidate: Node3D)` 由既有静止感知发布，可为空。GuardLoop 以 `FeedbackManager.guard_sense_location_reported(world_position: Vector3)` 发布当次感知位置。[noise_emitter.gd](../../scripts/level01/noise_emitter.gd) 的 `noise_emitted(event: Dictionary)` 有实测运动、溅水和开场求救数据。 | 采样后仅缓存当次结果，候选清除或门禁失效时清空。`NoiseEmitter` 也服务敌方听觉，HUD 采用母体自身扰动或已有求救门禁。无监听敌人全体位置的需求。 |
| 声音与触觉 | [spatial_hearing.gd](../../scripts/feedback/spatial_hearing.gd) 的 `sample_changed(source: StringName, sample: Dictionary)` 提供 `pan/gain/blur/cutoff_hz/haptic_left/haptic_right` 等定位量，覆盖巡逻、折枝、幼体警报和团聚。[feedback_manager.gd](../../scripts/feedback/feedback_manager.gd) 提供 `event_reported(event: String, strength: float, played: bool)` 和 `guard_event_reported(event: StringName, quality: StringName)`。 | 复用现有空间声与触觉的共享来源。`clear_cue()` 发布空来源/样本，优先处理清空。定位量和反馈请求可驱动示意波形，实时声学或实际触觉输出包络未接入。[jaguar_calls.gd](../../scripts/feedback/jaguar_calls.gd) 另行播放立体声定位叫声，无同等公开采样信号。 |
| 动作、命中、受击 | [guard_mother_actions.gd](../../scripts/guard_loop/guard_mother_actions.gd) 提供 `is_biting() -> bool`，由 [camera_rig.gd](../../scripts/level01/camera_rig.gd) 复用。`CombatResolver` 在 [combat_resolver.gd](../../scripts/level01/combat_resolver.gd) 提供 `contact_accepted(receiver: Node3D, data: Dictionary)` 与 `attack_resolved(result: Dictionary)`。[main_mother_bite.gd](../../scripts/animal/main_mother_bite.gd) 为母体动画咬合路径。[guard_life.gd](../../scripts/guard_loop/guard_life.gd) 提供 `failed(animal: Node3D, display_name: String)`。 | UI05 实装时核对动画咬合与 fallback 的实际命中来源；动作与反馈请求皆不能代替命中。`failed` 只表示失败终点，幼体共用群体生命池。未见跨入口统一的受击显示事件。 |
| 守护与自主返回 | [guard_loop.gd](../../scripts/guard_loop/guard_loop.gd) 的 `mother.returning: bool`、`is_opening_reuniting() -> bool` 与 `guard_event_reported(&"forced_return", &"guard")`。基线另有 `GameLoop.State.RETURN` 与 Director `phase_changed(old_phase: int, new_phase: int, reason: String)`。 | 使用实际回归启停，团聚与返回是相邻状态。追逐锁、回归决策和新危险由游戏层处理。设备追踪丢失走输入状态。 |
| 开场、校准与键位 | [opening_flow.gd](../../scripts/opening/opening_flow.gd) 的 `gate_changed(ticket: Vector3i, prompt: String)`、`lifecycle(action: StringName, ticket: Vector3i, detail: StringName)`、`finished`。[opening_sequence.gd](../../scripts/opening/opening_sequence.gd) 管理 `Tutorial` 暂停、实际意向完成及字幕。[input_gateway.gd](../../scripts/core/input_gateway.gd) 提供既有操作、校准状态和 `recalibration_requested`、`motion_interrupted`。 | 教学读门禁和阶段，展现当前输入方案。`read_intent()` 与专用读法会消费边沿，UI 源由流程所有者只读转发。开场退出恢复暂停、输入处理和 Tween。键位见 [UI_FLOW](UI_FLOW.md)。 |
| MediaPipe 状态 | [pose_receiver.gd](../../scripts/input/pose_receiver.gd) 的 `pose_changed(side: int, tracking_lost: bool, quality: float)`、`bridge_status`、`has_calibrated_tracking()`。`InputGateway.opening_calibration_status()` 返回 `keyboard/camera/neutral/controller/no_usb/ready`。[pose_bridge.py](../../bridge/pose_bridge.py) 在 Python 处理图像，经 `127.0.0.1:5055` 送意向数据。 | F2 切换摄像头输入，T 请求重校准，失联使用键盘。V 的标注 JPEG 仅为既有调试预览。退出只清理自有 Bridge，外部 Bridge 由原进程负责。 |
| DualSense 状态 | [dualsense_adapter.gd](../../scripts/input/dualsense_adapter.gd) 的 `connected() -> bool`、`motion_available() -> bool`、`status`、`feedback_capabilities() -> String`。控制器样本由 `InputGateway` 读取，输出经 `FeedbackManager`。 | 显示连接、运动就绪与反馈能力各自状态。基础震动、自适应扳机、HD Haptics 本轮均 **UNVERIFIED**。UI 不另行采样控制器。模式切换、失焦、掉线与退出沿用既有中断和停止处理。 |
| 暂停、重试与结束 | 开场教学已有 `SceneTree.paused` 管理。独立守护 `GuardLife.failed` 后发 `objective_changed("guard_failed", …)`，`request_restart()` 延迟重载当前场景。合场 R 重置开场链。基线 `LevelDirector.Phase.COMPLETE` 在母体返回后触发。 | 教学暂停与未来玩家暂停要协调所有权。守护是持续回合，开场 `COMPLETE` 接续守护。正式菜单、设置页、守护成功结算及返回菜单控制未接入。 |

## 事件映射记录格式

每条已接入事件记录：实际发布者路径、信号/方法名、现有参数类型、个体/事件身份（若原系统提供）、事件发生与过期时机、母体是否感知、方向/置信度/强度的真实来源、UI/声音/触觉消费方式、退出时断订阅位置。这里只规定记录内容，不要求核心系统新增统一总线或全部新字段。

没有声学包络时，事件参数可驱动明确标注的示意波形；不得将其表述为实测动物声学数据。多个幼体/方向事件允许并存，不能全部合为同一目标。

## 方向与感知边界

守护 `SpatialHearing.listener` 绑定母体，水平面上以母体 `-Z` 为前、`+X` 为右，`pan` 表示左右，背向参与 `blur`。镜头可独立旋转，声像正中也可能来自身后。UI04 仅在同一事件提供合法位置快照时可用母体 `to_local()` 区分前后，只有声像时保留模糊左右。远处用 `blur` 降低方向明确度，正式 HUD 不显示调试距离与角度。

高速移动噪声读取既有速度/自身扰动；是否降低外部可感知性由既有感知系统决定。UI 不自行隐藏真实新危险，也不自行改变检测规则。

## 生命周期与性能

订阅、取消订阅、UI 实例创建、暂停处理、重试和返回菜单均需有明确所有者。动画切换要取消或收束旧状态，防止过期警报和波形残留。设备断开、场景切换不得遗留输入锁、信号订阅或持续震动。

限制采样数量、刷新率和历史缓冲；不每帧大量新建节点，不每物理帧重复入队同一警报。使用已有事件身份时优先复用，缺失时在 UI 显示层作有限合并，不侵入游戏判定。

## 可编辑资源

规划沿现行目录分工。可编辑 Control 与独立预览放 `scenes/ui/`，样式放 `resources/ui/`，显示脚本放现有 `scripts/ui/`。`DarkBiteTheme.tres`、`UI_STYLE_PREVIEW.tscn` 和八个组件由 UI01 建立。布局、主题、动画与局部 Shader 参数由 Inspector 或独立资源编辑。

