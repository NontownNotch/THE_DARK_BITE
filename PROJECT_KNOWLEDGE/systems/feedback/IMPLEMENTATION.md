# 反馈、HID与PCM技术实现

`JaguarCalls` 复用 SpatialHearing 的定位与私有音频总线，在守护帧末消费活豹列表。每轮无放回抽取三段 PCM，播完按随机间隔重新调度。正在发声的豹退场时停止该声；无活豹、暂停或重开时清理对应播放。

`GuardJaguar.attack_preparation_actor()` 用地图橙色巢区圈和既有豹的准备状态，选出应播放准备声的豹。`JaguarCalls` 以 10287004 后半段抢占普通叫声，同一次准备只播放一次。转入扑咬时记下已出招，声音自然收尾。若准备提前取消或豹离圈则停止。准备声另补 4.9 dB，以匹配三段普通叫声的综合响度中位数。

开场和守护在警报仲裁与团聚更新后核对 `GuardSortie.is_still()` 和活豹列表。开场从真实位移和转向更新停稳状态，并传入在场脚本豹；守护继续传入现有场上豹列表。符合条件时，随机等待后用 SpatialHearing 在选中的在场豹位置播放一段断枝或水中脚步。声音实际启动的同一帧，FeedbackManager 经 DualSenseAdapter 发送匹配的 `twig` 触觉变体和该声源的左右系数。PCM 桥按 Godot 延迟估计减去手柄队列帧延后起点，从录音首样播一次。等待与两种输出在条件解除时清除。

团聚成功后，守护通过 `FeedbackManager.update_juvenile_haptic` 发送 `gentle` 和幼体群实时方位，继续使用既有触觉声部。门禁沿用团聚距离与喘息环游或迟到靠拢状态。离开后再次接近须有新的团聚确认。

团聚短声沿用相同门禁和 SpatialHearing。运行 WAV 以单声道 PCM 导入并按峰值归一化。首声从三段中抽取，之后在播放器完成信号后计算停顿。每轮无放回抽取，播放中更新到幼体实时群中心。离开、团聚结束或进入新警报时清播放、剩余停顿和抽选状态。

守护根节点在 FeedbackManager 下创建 SpatialHearing。巡逻豹感知用 `present(id, world_position, clip, gain)` 记录发声位置。幼体警报用 `follow_loop(id, world_position, clip, gain)` 按等级选择 WAV，并逐帧刷新幼体群中心。同级更新保持播放位置，实例独立的 WAV 从头到尾循环。失焦或暂停清理声部，恢复后仍处于警报则重新播放。音轨经私有低通和声像总线按 MotherPlaceholder 的水平前轴定位。巡逻豹无音轨时短时预览。`sample_changed(source, sample)` 提供空间参数，清理时发空字典。

GuardAlarm.species 为 TEGU 或 JAGUAR 时，每个物理帧把 SpatialHearing.locate 对幼体群实时中心的结果与警报等级交给 FeedbackManager。管理器经 DualSenseAdapter 刷新 `juvenile_heartbeat`。桥按等级缓存对应双声道 PCM16 原录音，并从首样顺序播放，到末尾回绕。同级刷新保持读头位置。心跳左右分别平滑后叠加到待提交块的触觉通道并限幅。警报结束时清该层，已排队的 PCM 自然播完。失焦、暂停、重开或控制租约过期也清除心跳。某一等级的源不可用时，其他声部仍可输出。

第 8 幕仅在 `JaguarMotherReceiver.accepted_hit` 上发送 `mother_struck`，由 `FeedbackManager` 选原 `attack_weak` 配置，音频和震动请求维持原焦点、优先级及 `DualSenseAdapter` 路径。命中快照的 `world_position` 决定受击方向。独立开场允许原受击层叠在当前动作上，动作提示跟随受击层时钟。无窗口验证覆盖真实命中和去重，窗口与实体设备 UNVERIFIED。

## 用户人工验收更新（2026-11-17）

当前版本的**硬件汇总项 USER_CONFIRMED**：来源为用户明确回复“我已确认这两项”，对应此前视觉/硬件操作清单。Agent未连接/操作设备、未重新播放或复测；用户未提供逐项设备、左右路由、扳机或HD/PCM测量记录，因此不将汇总确认展开为各项能力的独立实测结论。原UNVERIFIED和历史传输日志保留其原证据范围；当前用户汇总确认见动物系统STATUS/BASELINE，视觉确认见presentation/IMPLEMENTATION顶部。无游戏接口、参数或硬件协议变更。

J11：FeedbackManager.JAGUAR_PROFILES将确认/追击/失锁/搜索/水花/恢复/巡逻语义事件映射到原PROFILES；event_reported与history保留原语义名。JaguarIntegration消费Actor边沿并调用emit_event；threat_fade保持原音调混合与适配器出口，新增时间衰减仅复用warning_interval/fade_interval。失焦/优先级仍有效，最终零权重被抑制时重试，不直接访问硬件。47项整合、51项旧反馈检查通过；实际声音辨识与设备效果UNVERIFIED。

- Document ID: PK-M13-14-M18-IMPLEMENTATION
- 标题：反馈、HID与PCM技术实现
- 文档版本：1.0
- 设计状态：UNKNOWN
- 实现状态：IMPLEMENTED
- 权威状态：当前用户明确原则/源码事实/历史提案分列；不以实现代批准
- 证据来源：feedback四脚本；input Adapter/triggers/pcm；bridge输出族；assets/haptics元数据
- 最后验证的 Git commit：296df9b2b67526bdf9a038cf0c8d9099790445b5
- 最后验证日期：2026-11-15（Asia/Hong_Kong）
- 相关模块：M13-14-M18
- 状态对象：本系统当前原型的功能代码范围；三类文档一致，不以未验收代替代码缺口
- 验证状态：源码/本地素材SHA核对；Python/实体硬件UNVERIFIED

FeedbackManager 为 Node。emit_event 按 PROFILES 调度语义、震动和运行时 16 kHz 单声部程序音。return_home 只发语义和震动，豹事件可复用该配置的音高。report_guard_event 为 forced_return 发语义和触觉请求。WaterFeedback为Resource，实际水平速度和haptic_environment决定OpenWater水流与RootWater额外根系；不是以水道宽度/遮蔽代替材质。

HapticTexture/Composer是Resource描述层，只生成纹理/混合/包络/左右输出命令。DualSenseAdapter持有DualSenseTriggers和PCM会话；主体验环境PCM使用--keep-triggers，实验台默认隔离扳机。

TriggerBridge以stdlib ctypes调用Windows SetupAPI/hid/kernel32，仅接受唯一可写Sony054c:0ce6 USB gamepad、48字节输出。set_ready/attack/stop/close/advance控制墙、先off、延迟脉冲与重武装；心跳200ms，Python总租约700ms、EOF独立off。

PCM桥经WASAPI选唯一名称匹配音频端点，要求精确4ch48k PCM16/float32。声道 3/4 对应左右触觉，声道 2 仅在选择 DualSense 扬声器的咬击中承载音效。HapticEnvironment缓存录音、独立350ms控制租约、150ms平滑、120ms交叠循环；高优先打断，停止淡出，系统关闭立即清理。父heartbeat不能续旧环境命令。

完整开场、团聚后的河道和守护副本共用 GuardLoop 的游动采样。每个物理帧在母鳄移动完成后，以实际水平位移除以物理帧时长得到移速，按母体连续游动满速归一化，经 `WaterFeedback` 发送 `environment/movement`。桥流式读取 `assets/haptics/raw/NOX_Footsteps_Water_Run_Loop_42spm_Soft_Long_CalmStream_120s-haptics-stereo.wav` 的 48 kHz 双声道 PCM16，播完 120 秒接回开头。平滑后的移速权重与现有环境增益只作用于振幅。限幅后的游动触觉 PCM 按 `MOVEMENT_OUTPUT_SCALE` 减半，声道 1/2 保持静音。停步淡出，咬击优先，继续移动时接续录音位置。公式 `F-FEEDBACK-GUARD-MOVEMENT`。

共用的 `MovementAudio` 接收相同的实际移速权重。`assets/audio/Output 1-2.wav` 在游戏默认音频设备循环，音量为平滑后的权重乘既有 `audio_gain`，可与咬击音效并播。`movement_frame` 是补偿 Godot 混音和音频输出延迟后的录音帧号。桥结合 WASAPI 队列对齐下一批震动样本，连续播放时仅在偏差超过一个传输块才校正。起游和咬击结束后的第一次移速指令立即发出。停步淡出后保存音效位置，继续游动时接续。失焦、校准或重置立即停止。教学暂停时立即停止游动音，并经 WaterFeedback 释放移动震动层。公式 `F-FEEDBACK-SWIM-AUDIO`、`F-FEEDBACK-SWIM-SYNC`。[Godot 音频同步方法](https://docs.godotengine.org/en/stable/tutorials/audio/sync_with_audio.html#using-the-sound-hardware-clock-to-sync)

母体咬击获准蓄力，或守护、开场和 Main 收到 `SplashEscape.splashed` 后，FeedbackManager 经 DualSenseAdapter 发 `attack` 一次性指令。两者复用同一音效及音频输出选择，扳机回弹仍由咬击入口处理。PCM 桥直接读取 `assets/haptics/raw/Footsteps_Water_Jump_Big_02-haptics-stereo.wav`，保留 PCM16/48 kHz 左右样本并映射到触觉声道 3/4。首尾保留原样，末块补静音。正常播完后恢复环境触觉和普通震动，下次触发从头播放，失焦或重置停止。端点不可用时沿用既有反馈。

同一次 `attack_triggered` 请求也从头播放 `assets/audio/Footsteps_Water_Jump_Big_02.wav`。默认走游戏音频输出，与警报和命中提示各用自己的播放器。守护 M 菜单切换后，下一次咬击可随 `attack` 指令传 `speaker_gain`，沿用 `audio_gain`。桥将单声源转成 PCM16 放入声道 2，与原始触觉样本同帧送出。桥按播放范围写入并清理扬声器路由。端点不可用或扬声器初始化失败时，游戏回退到默认音频。失焦、T 手动校准或重置会停止攻击音效。[USB 扬声器路由实现参考](https://kernel.googlesource.com/pub/scm/linux/kernel/git/torvalds/linux.git/+/c17fdf62aeecbbaf2c2fd5c494e2089c02b0e75b/drivers/hid/hid-playstation.c#1373)

F2 启用手柄后的陀螺仪自动校准与攻击反馈独立。守护副本仍按意向门控扳机就绪，T 手动校准期间暂停动作并清除两种输出。

无新增GDExtension/驱动。HID/音频端点没有Windows容器ID关联，实体效果仍UNVERIFIED，API ready不等于物理输出通过。

assets/haptics有5个当前衍生WAV、3个旧水类对照、4个来源录音及SOURCES/BAKE。4份本地SHA匹配，许可证仅本地声明；tools解码/烘焙和haptic_bridge --convert会写产物，本轮不执行。模型/音频不会因知识库重建而改写。

