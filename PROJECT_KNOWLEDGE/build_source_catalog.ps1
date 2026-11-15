$ErrorActionPreference='Stop'
$root='C:/KAIXIN/the-dark-bite/PROJECT_KNOWLEDGE'
$sources=Get-Content (Join-Path $root 'evidence/script_symbols.json') -Raw -Encoding UTF8 | ConvertFrom-Json
$roles=@{
'bridge/dualsense_usb.py'='Windows ctypes唯一USB HID接口枚举/48B扳机写出；拒多设备/非标准接口'
'bridge/face_recovery.py'='最近脸框引导当前帧局部重检；不延续旧角度'
'bridge/haptic_audio.py'='精确4ch48k WASAPI端点和队列；不回退默认扬声器'
'bridge/haptic_bridge.py'='PCM自有工作进程、IPC/700ms租约/keep-triggers边界'
'bridge/haptic_environment.py'='环境双录音缓存、加法混合、350ms控制租约与平滑'
'bridge/haptic_materials.py'='原创随机材质/滤波与插值；非实测材质振动'
'bridge/haptic_pcm.py'='WAV验证/重采样写文件/Voice/有限双声部混合/四声道映射'
'bridge/haptic_wasapi.py'='Windows COM/WASAPI结构与接口；无第三方驱动'
'bridge/head_pose.py'='头矩阵Pitch、独立肩校准/归一化/动态中立；无硬件调用'
'bridge/pose_bridge.py'='CLI、摄像头/MediaPipe、容量1最新帧、UDP v3、内存HTTP预览、父管道'
'bridge/tracking_geometry.py'='当前帧面部可见比例与单肩边缘几何门控'
'bridge/trigger_bridge.py'='扳机effect白名单/JSON会话、pulse期限、租约/EOF清off'
'experiments/dualsense_test.gd'='历史硬件spike、自动选设备/原生诊断/人工Y-N记录；非生产入口'
'logs/pose_camera_preview.py'='ignored旧v1临时预览猴补；依赖已不存在camera_samples，--logged会覆写旧log'
'logs/pose_camera_probe.gd'='ignored旧60秒UDP方向/超时观测器，不启动摄像头'
'scripts/behavior/animal_visual.gd'='@tool GLB展示变换/着色、禁AnimationPlayer；不改碰撞'
'scripts/behavior/enemy.gd'='泰加蜥行为/压力/准备扑幼体/退出证明/死亡事件所有者'
'scripts/behavior/jaguar.gd'='Main生产旧强敌七状态、受击逃脱窗、返岸解除；非领地脑'
'scripts/behavior/mother.gd'='MeshInstance母体意向运动/形状扫掠/局部避障/可调用返回'
'scripts/behavior/mother_burst.gd'='RefCounted有限突进/急转/一次攻击缓存，使用母体扫掠'
'scripts/behavior/tegu_approach.gd'='弱敌入口评分、B/G西路与C东路失败学习；不拥有行为状态'
'scripts/core/game_loop.gd'='Main组合根、交互state、角色生命周期、战斗/噪声/导演/反馈协调'
'scripts/core/input_gateway.gd'='动态InputMap、输入规范化/校准/重武装/默认live与键盘逐轴覆盖'
'scripts/feedback/feedback_manager.gd'='语义优先级、程序音/rumble、扳机和PCM请求调度'
'scripts/feedback/haptic_composer.gd'='两纹理混合/包络/左右通道参数Resource，生成命令'
'scripts/feedback/haptic_texture.gd'='触觉纹理描述Resource；全局化wav_path，不开设备'
'scripts/feedback/water_feedback.gd'='实际速度与区域性质转水流/根系PCM环境权重'
'scripts/input/dualsense_adapter.gd'='原生手柄采样/gyro观察/历史俯仰甩动/输出边界适配'
'scripts/input/dualsense_pcm.gd'='PCM Python会话connect/play/environment/stop/close/心跳'
'scripts/input/dualsense_triggers.gd'='Python扳机会话、墙→off→延迟pulse及双释放锁存'
'scripts/input/pitch_flick.gd'='角速/位移/线加速度短窗甩动检测Resource；当前网关不转发'
'scripts/input/pose_receiver.gd'='本机UDP版本/时效验证、桥接生命周期与只读returning上下文'
'scripts/level01/camera_rig.gd'='跟随/区域构图/遮挡缩臂/规范双轴观察，运行时重挂相机'
'scripts/level01/combat_resolver.gd'='前摇/生效/恢复、当前姿态距离/正面弧/遮挡/去重'
'scripts/level01/gameplay_zones.gd'='母体专用Area探针、重叠优先级、即时区域上下文'
'scripts/level01/jaguar_motion.gd'='旧Jaguar及夹具的路径连续扫掠/转向/阻挡原因；不选择目标'
'scripts/level01/jaguar_territory_debug.gd'='J01区域/锚点/连接报告叠层，F4'
'scripts/level01/jaguar_territory_map.gd'='J01配置许可与现有路点图适配；不含Memory/Utility'
'scripts/level01/jaguar_territory_test.gd'='J01冻结Main夹具/连续测试球/56项自验入口'
'scripts/level01/jaguar_territory_zone.gd'='J01七区字段/模式/各类锚点Resource'
'scripts/level01/level_director.gd'='关卡phase/目标/教学/遭遇事件，早期局部snapshot'
'scripts/level01/noise_emitter.gd'='实际速度/已接受攻击生成有节流的NoiseEvent'
'scripts/level01/perception_component.gd'='只记录视听证据/怀疑/确认/有限记忆；不移动敌人'
'scripts/level01/perception_test.gd'='独立E01夹具推进/射线与噪声显示，不含敌人脑'
'scripts/level01/semantic_zone.gd'='@tool Area环境上下文/Box点包含/调试体积；不等于隐身'
'scripts/level01/waypoint_debug.gd'='F3航点预览/封路/开发测试起点，可瞬移测试；非正常导航'
'scripts/level01/waypoint_routes.gd'='实际表面+角色半径+碰撞约束下手写点图request_path'
'scripts/ui/debug_overlay.gd'='F1只读状态与独立V预览；HTTP取衍生JPEG并解码纹理'
'scripts/ui/haptic_lab.gd'='独立PCM试验UI/Adapter/Feedback；不自动Connect或启动游戏'
'scripts/ui/objective_ui.gd'='订阅objective_changed显示目标；不推进phase'
'tests/camera_test.gd'='镜头跟随/区域/视野/遮挡/双轴观察/回中/输入中断'
'tests/combat_test.gd'='前摇/正面距离/遮挡/去重/冷却/致命弱敌'
'tests/core_loop_test.gd'='转向/局部安全/分岔接口/默认返回关闭及显式开启/重复循环'
'tests/cover_test.gd'='真实遮挡/非绝对隐身/区域倍率/F3'
'tests/director_test.gd'='教学/警报/路线/结算幂等/早期JSON局部快照'
'tests/enemy_heading_test.gd'='敌人先转后走/有限角速度/静止观察证据'
'tests/environment_feedback_test.gd'='实际速度与区域驱动环境、优先级与停止；不证明实体'
'tests/feedback_test.gd'='语义优先级/扳机请求/安全停止；非USB体感'
'tests/flick_burst_test.gd'='历史甩动与短动作、不同帧率、扫掠、缓存与中断'
'tests/haptic_audio_test.py'='3个方法：fake COM格式/映射/停止释放'
'tests/haptic_environment_test.py'='6个方法：缓存/独立租约/平滑/循环/静音/keep-triggers'
'tests/haptic_lab_test.gd'='独立实验台UI和命令通路，不证明实体输出'
'tests/haptic_pcm_test.py'='10个方法：材质/插值/映射/限幅/交叠/转换/EOF/模拟拔线'
'tests/haptic_samples_test.py'='11个方法：本地来源SHA/许可元数据/WAV数值/水保真/非水保留；需NumPy'
'tests/haptic_usb_smoke.py'='真实USB/音频检查，即使无--play也会开设备/off；本轮禁跑'
'tests/input_gateway_test.gd'='网关意向/模式/重武装/相机观察；含模拟或进程分支，运行前隔离'
'tests/jaguar_test.gd'='旧Jaguar路径/视听/失线搜索/返岸/接触前摇冷却逃脱窗'
'tests/perception_test.gd'='射线/FOV/记忆/怀疑迟滞/噪声与快照'
'tests/pose_bridge_test.py'='31个方法：头肩独立/中立/失效/边缘/重检/预览/EOF；可选UDP-Godot'
'tests/pose_receiver_test.gd'='UDP版本/时效/会话/校准/JPEG相关；当前运行UNVERIFIED'
'tests/recalibration_test.gd'='T独立校准/运动门控/保留关卡；运行前审查设备分支'
'tests/s00c_boundary_test.gd'='地形视觉/碰撞对应、接缝、边界、根木'
'tests/tegu_approach_test.gd'='B/C/G入口/失败记忆/准备窗口/一次扑幼体语义'
'tests/tegu_encounter_test.gd'='退出证明/移除/R重建/旧回调；L83模型缩放断言静态漂移'
'tests/tegu_test.gd'='岸巡逻/接近/风险/躲避/放弃/死亡/出口确认'
'tests/terrain_test.gd'='95×75地形/边界/实际母体避障/切线与死路'
'tests/trigger_bridge_test.py'='10个方法：fake协议/墙/off先于pulse/到期/租约/EOF/仅扳机字段'
'tests/waypoints_test.gd'='D/E/F/G返航/封路/旧Jaguar F-D/一次重规划'
'tests/zones_test.gd'='七区/探针身份/重叠优先级/mask/复位'
'tools/bake_haptic_samples.py'='离线NumPy DSP/来源校验/调用Godot解码，写5WAV/BAKE；--replace会覆盖'
'tools/decode_haptic_source.gd'='Ogg/MP3离线mix_audio解码新WAV；拒已存在目标'
'tools/smoke_windows.ps1'='原项目headless import+3帧启动，会写缓存且无设备隔离保证'
}
$text=@'
# 全部代码文件用途目录

- Document ID: PK-SOURCES
- 标题：全部代码文件用途目录
- 文档版本：1.0
- 设计状态：UNKNOWN
- 实现状态：IMPLEMENTED
- 权威状态：静态源码用途审查，不是设计批准或测试通过证明
- 证据来源：82份源码、调查报告、evidence/script_symbols.json
- 最后验证的 Git commit：296df9b2b67526bdf9a038cf0c8d9099790445b5
- 最后验证日期：2026-11-15（Asia/Hong_Kong）
- 相关模块：全项目代码与测试工具

每份脚本职责由正文调查核对；符号/导出字段/行号/资源引用另存script_symbols.json。行数含末尾空行，可能比编辑器多1。依赖边界见MODULE_CATALOG和各系统IMPLEMENTATION。测试下列仅描述覆盖意图，不代表本轮执行。

| 文件 | 行数 | 经正文核对的用途/覆盖范围 |
|---|---:|---|
'@
foreach($s in $sources){
    if(!$roles.ContainsKey($s.path)){throw "Missing source purpose: $($s.path)"}
    $text += "`n| $($s.path) | $($s.lines) | $($roles[$s.path]) |"
}
$text += "`n`nPython unittest方法静态计数71（31+10+10+11+3+6）；另haptic_usb_smoke为设备smoke。GDScript22个tests文件，J01的56项自验在独立夹具脚本中，不能混为22个之外的正式关卡。多数tests只改UDP端口，未关闭默认live；未经检查不直接运行全套。`n"
[IO.File]::WriteAllText((Join-Path $root 'SOURCE_CATALOG.md'),$text,[Text.UTF8Encoding]::new($false))
Write-Output "SOURCE_PURPOSES=$($sources.Count)"
