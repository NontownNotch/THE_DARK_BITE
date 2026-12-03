# 输入的技术实现

开场调试快捷键 **Shift+0** 经 `InputGateway.guard_preview_requested` 请求守护试玩。开场延后处理信号，结束教学暂停，将母幼放到合场入口并走原守护激活路径。**Shift+1–9** 仍由跳幕信号处理。进入守护后，输入网关结束开场快捷键监听。

2026-11-23 O04。开场用 InputGateway 的 `opening_calibration_status()` 等所选输入就绪。摄像头依据 PoseReceiver 接受的当前已校准姿态及回中，USB 依据 Adapter 当前中立采样。键盘模式由 Enter 确认，live 等待期间 Enter 不推进。模拟姿态与键盘检查通过，实体设备 UNVERIFIED。

2026-11-24 O04。白木接近阶段使用 `read_intent(allow_camera_look, forward_only)` 的仅前进模式，键盘只读 W，摄像头只读俯仰的正向部分。该模式跳过扳机、肩键与快转边沿，丢弃摇头和镜头观察，回中仅检查前进通道。离开接近教学时重置输入边沿，等待玩家松开后执行下一次操作。

2026-11-24 O04。母鳄到咬合位时，`read_opening_attack_intent()` 只读一次新的空格边沿或双扳机组合，复用现有触发、松开门槛和冷却。推进中已经按住的攻击输入须先松开。攻击播放期间该接口仅采集反馈所需的松开状态。收招后刷新输入，防止持续按住的移动或动作立即进入下一步。

2026-11-19 摇头水花。Python 在脸部通道有效时随 UDP v3 发送可选 `head_yaw_deg`。PoseReceiver 按 `capture_id` 的采集时序识别双向横摆并保存一次性边沿，InputGateway 只在聚焦并可用的 live 模式将它合入 `splash_escape`。缺少面部偏航、超时、会话或校准代际变化都会清空候选。F2、T、R 和失焦/回焦也丢弃候选。水域和动作许可仍由 Main 的 SplashEscape 路径判定。摄像头实测 UNVERIFIED。

2026-11-16 改键修复：原F8会触发编辑器停止运行，现用H（定向检查项目现有绑定未占用）；按钮与文档同步。改键17项/Input126均0失败，import/Main12退出0；旧16项/47感知为前序结果。本次真实编辑器操作UNVERIFIED；命令logs/agent_workflow/noise-key-h-commands.log。

2026-11-16 移动噪声调试键：InputGateway._unhandled_key_input在debug build、游戏聚焦、H首次按下时发movement_noise_toggle_requested；echo/松键不触发。GameLoop连接至_toggle_movement_noise，与运行时MovementNoiseToggle按钮复用逻辑。NoiseEmitter.movement_muted默认false，只门控sample的移动声音分支，时钟/攻击/emit_splash不变；reset恢复false并更新按钮文字。此布尔值是临时调试状态，无新平衡数值/阈值/参数默认变更；不改主场景或母体运动。16项定向、Input126/Perception47均0失败，import/Main12退出0；视觉/实体硬件UNVERIFIED；精确命令logs/agent_workflow/noise-toggle-commands.log。

- Document ID: PK-M01-03-IMPLEMENTATION
- 标题：输入的技术实现
- 文档版本：1.0
- 设计状态：UNKNOWN
- 实现状态：IMPLEMENTED
- 权威状态：当前用户明确原则/源码事实/历史提案分列；不以实现代批准
- 证据来源：scripts/core/input_gateway.gd:9/24/42/57/87/174；scripts/input；bridge pose相关源码
- 最后验证的 Git commit：296df9b2b67526bdf9a038cf0c8d9099790445b5
- 最后验证日期：2026-11-15（Asia/Hong_Kong）
- 相关模块：M01-03
- 状态对象：本系统当前原型的功能代码范围；三类文档一致，不以未验收代替代码缺口
- 验证状态：静态核对/隔离键盘启动；现行Python/身体识别/USB均UNVERIFIED

- InputGateway是Main普通子节点，_ready按KEY_BINDINGS动态注册InputMap并创建PoseReceiver、DualSenseAdapter；project.godot没有input或autoload段。
- read_intent输出side/turn/forward/attack_pressed/source等Dictionary；键盘逐轴覆盖Pose。dash始终false，quick_turn只由数字L1+R1边沿发出。失焦字典字段较少，消费方以get默认值读可选字段。
- PoseReceiver绑定127.0.0.1:5055，兼容UDP v1/v2/v3。每帧最多64个≤1024B包；v2/v3总新鲜度300ms，v1接收后330ms。会话、seq、capture_id、revision共同防旧数据。
- pose_bridge.py在独立Python进程使用OpenCV与MediaPipe，容量1槽只保留最新帧；head_pose.py做纯数学/滤波，tracking_geometry.py做当前帧边缘门控，face_recovery.py用最近脸框重检当前帧，不复用旧角度。
- 父管道calibrate/neutral_context/quit；PoseReceiver只读Mother.returning，每100ms传上下文，租约350ms。自动肩中立在未知/RETURN/外部CLI无上下文时冻结。
- 双扳机0.20/0.10门槛与0.85强档、0.8s冷却在网关；Adapter只提供原始标准采样。重武装在T/R/F2/失焦/断线被清。
- Adapter保留历史重力俯仰forward、pitch_flick实现；当前网关不消费这些移动/甩动输出。
- 镜头输出camera_look_requested(value,enabled,pitch_value)，接CameraRig；不把gyro直接写Mother。
- Preview由Python内存HTTP5056提供JPEG，DebugOverlay取衍生图；不经UDP传图、不落视频文件。

真实函数/行号目录在../../evidence/script_symbols.json；共享schema见../../INTERFACES.md。requirements.txt声明mediapipe/opencv，lock是历史导出；没有在本次安装验证。默认start_live=true意味着未经隔离的Main headless也可能尝试启动摄像头。

没有实现ARCHITECTURE旧建议的buttons_ok/motion_ok等字段，不得在新代码依赖它们。


## J08输入增量（2026-11-16）
InputGateway导出splash_key（默认Q）；仅在InputMap无splash_escape动作时添加默认physical_keycode，已有用户绑定优先。read_intent返回同名bool边沿意向，live模式也保留键盘入口；失焦/校准返回无该意向，校准中按住水花键继续等待释放。GameLoop通过SplashEscape消费，不改母体运动。旧intent_quick_turn虽也登记Q，但键盘quick_turn_pressed原本恒false；手柄L1+R1急转及L2+R2攻击不改，无新增手柄水花映射。Input126项与J08语义/失焦检查通过；硬件UNVERIFIED，完整接口/Inspector见Jaguar 13当前交接。
