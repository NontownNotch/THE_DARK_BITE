# 反馈、HID与PCM技术实现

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

FeedbackManager为Node，emit_event按PROFILES处理offspring_warning、attack_weak/strong、water_ripple、threat_fade、return_home，生成运行时16kHz单声部程序音并调rumble/语义输出。WaterFeedback为Resource，实际水平速度和haptic_environment决定OpenWater水流与RootWater额外根系；不是以水道宽度/遮蔽代替材质。

HapticTexture/Composer是Resource描述层，只生成纹理/混合/包络/左右输出命令。DualSenseAdapter持有DualSenseTriggers和PCM会话；主体验环境PCM使用--keep-triggers，实验台默认隔离扳机。

TriggerBridge以stdlib ctypes调用Windows SetupAPI/hid/kernel32，仅接受唯一可写Sony054c:0ce6 USB gamepad、48字节输出。set_ready/attack/stop/close/advance控制墙、先off、延迟脉冲与重武装；心跳200ms，Python总租约700ms、EOF独立off。

PCM桥经WASAPI选唯一名称匹配音频端点，要求精确4ch48k PCM16/float32，前2声道恒零、3/4左右；失败不向默认立体声播放。HapticEnvironment缓存录音、独立350ms控制租约、150ms平滑、120ms交叠循环；高优先打断，停止淡出，系统关闭立即清理。父heartbeat不能续旧环境命令。

无新增GDExtension/驱动。HID/音频端点没有Windows容器ID关联，实体效果仍UNVERIFIED，API ready不等于物理输出通过。

assets/haptics有5个当前衍生WAV、3个旧水类对照、4个来源录音及SOURCES/BAKE。4份本地SHA匹配，许可证仅本地声明；tools解码/烘焙和haptic_bridge --convert会写产物，本轮不执行。模型/音频不会因知识库重建而改写。

