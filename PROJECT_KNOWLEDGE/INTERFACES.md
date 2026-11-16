# 模块接口、信号与数据关系

## 2026-11-17生产接口增量（优先于下方旧Jaguar接线）

GameLoop现接JaguarActor.jaguar_killed→Director.report_jaguar_killed()、strong_encounter_bypassed→report_strong_encounter_bypassed()；accepted_hit(data)经Actor.mother_struck进入原反馈。Actor.receive_attack(data: Dictionary) -> bool转StealthHealth，沿用旧attack_id/attacker_id/world_position/hit_position/strength/grade；R保留单调防重放。当前无spawn_generation，新协议需单向桥。

Actor.guard_context() -> Dictionary返回active/direct/position/state/search_end；semantic_event(event: String)由Integration消费，后者advance(delta: float, intent: Dictionary, previous_position: Vector3) -> void请求原Mother.begin_return。Director.report_jaguar_search_ended(reason: String)仅诊断；report_mother_return_started()/report_mother_returned() -> bool分别进入RETURN/实际到达COMPLETE。Noise当前共享钟且排队声音在Actor本帧observe/Health/Encounter之后处理。反馈仍经FeedbackManager→DualSenseAdapter；没有新增硬件接口。

当前逐项签名/所有者/完整connect/帧顺序与迁移风险见[BASELINE](../docs/TDB_ANIMAL_SYSTEM_PLAN/BASELINE.md)；flow/encounters IMPLEMENTATION记录J09–J11增量。下方原strong_encounter_cleared直连与“J11仅提案”等描述为2026-11-15历史，不作为现行接线。

- Document ID: PK-INTERFACES
- 标题：模块接口、信号与数据关系
- 文档版本：1.0
- 设计状态：UNKNOWN（本文为实现事实，不批准玩法）
- 实现状态：IMPLEMENTED（调查文档）
- 权威状态：当前源码和资源的可复核描述
- 证据来源：当前脚本/场景、evidence/script_symbols.json、scene_structure.json、只读调查报告
- 最后验证的 Git commit：296df9b2b67526bdf9a038cf0c8d9099790445b5
- 最后验证日期：2026-11-15（Asia/Hong_Kong）
- 相关模块：全项目技术结构
- 状态对象：本页调查/记录产物，不代表游戏功能已完成
- 验证状态：事实来源和运行/人工限制分别见正文与VALIDATION

## 规范意向

InputGateway.read_intent()返回Dictionary。核心消费者使用side（-1/0/1）、turn（-1..1）、forward（-1..1）、attack_pressed、source；正常路径还含dash_pressed=false、quick_turn_pressed。live可加attack_released、attack_strength；校准门控加motion_paused=true。失焦返回字段较少，读取可选字段必须get默认值。

键盘每轴优先于相机，live移动不消费Adapter历史俯仰forward。攻击按双扳机上升沿，较小值在触发帧决定weak/strong；不能把随后继续按深描述为同次攻击自动升档。急转只有L1+R1入口当前开放。

## 数据合同

| 数据 | 字段及语义 | 所有者 |
|---|---|---|
| UDP v3 | v/seq/session/revision、side/x/forward、valid/quality/calibrated/paused、capture_id/capture_age_ms/sent_unix_ms；另有诊断 | Python生产，PoseReceiver验证 |
| 兼容v1/v2 | v1离散side；v2连续x；无forward时为0 | PoseReceiver |
| NoiseEvent | world_position,radius,intensity,kind,emitter_id,timestamp | NoiseEmitter；敌人只听事件位置 |
| 攻击有效命中 | attack_id,attacker_id,world_position,hit_position,strength,grade | CombatResolver；目标receive_attack去重 |
| 区域上下文 | zone_id,haptic_environment,cover_multiplier,noise_multiplier,occluder_mask | GameplayZones.get_exposure_at |
| 导航结果 | ok,reason,points；失败必须给空路径/原因 | WaypointRoutes、TerritoryMap |
| 弱敌移除缓存 | id/reason/position/abandoned/exit_confirmed/attempt_count/abandon_reason/last_hit | GameLoop；节点释放后不可解引用 |
| Director snapshot | phase/objective/教学路程/动作bitmask/接近标志 | Director；仅早期阶段恢复，不是世界存档 |
| TerritoryZone | zone_id/zone_role/适宜度/观察值/巢穴规避/模式位标/NodePath/各类锚点 | Resource；没有记忆或评分决策 |
| HapticTexture/Composer | kind/frequency/gain/roughness/wav_path与混合/声道/包络 | Resource描述命令，不直接开设备 |

UDP仅127.0.0.1:5055，包≤1024B，每帧最多读64包。v1约330ms接收后失效；v2/v3采集年龄+本机UTC传输+本地等待总预算300ms，重复capture_id不续期。未来UTC超过容差拒绝，不比较两个进程的单调时钟零点。

Python→Godot预览另走HTTP127.0.0.1:5056/preview.jpg，低分辨率已标注JPEG、内存缓存、不写视频。父stdin发calibrate、neutral_context（100ms心跳；350ms内显式非RETURN才允许自动中立修正）、quit等。外部桥未获上下文时冻结自动修正，不阻止普通新鲜移动。

## 运行时信号连接

| 发出者 → 接收者 | 结果 |
|---|---|
| Gateway.reset_requested → GameLoop.reset_loop | 重置关卡/角色/反馈并按现有接口校准 |
| Gateway.recalibration_requested/motion_interrupted → Mother.clear_motion、Feedback.stop | 取消运动/短动作/缓存及反馈；T不重置关卡 |
| Gateway.camera_look_requested → CameraRig._receive_look | 规范观察输入，镜头不读原始gyro |
| Director.objective_changed → ObjectiveUI | 更新提示；UI不推进阶段 |
| Director.semantic_event → Feedback.emit_event | 教学/警报等语义反馈 |
| Director.search_encounter_requested → Jaguar.begin_encounter | 先armed，不强制瞬间追击 |
| NoiseEmitter.noise_emitted → Enemy/Jaguar.receive_noise | 分别判断是否听到 |
| Combat.attack_resolved → GameLoop._on_attack_resolved | 命中/挥空噪声、反馈、交互状态 |
| Jaguar.mother_struck → GameLoop._on_mother_struck | 接触反馈，无生命扣减 |
| Jaguar.strong_encounter_cleared → Director.report_strong_encounter_cleared | 旧返岸解除推进THREAT_FADING |
| Enemy.enemy_started_threatening_nest → GameLoop._on_nest_threat | 幼体警报 |
| Enemy.enemy_attack_preparing → Feedback警报 | 扑咬准备提示 |
| Enemy evade/reposition/repelled/exited → GameLoop事件记录 | 区分避让、放弃和退出，不全都结算 |
| Enemy.enemy_exited_threat_zone → GameLoop._on_weak_resolved | 确认非杀伤退出 |
| Enemy.enemy_removed → GameLoop._on_enemy_removed | 缓存、移除/释放；死亡另一路完成 |
| SemanticZone.shape.changed → 调试体积更新 | 可视化，不是感知证据 |

旧weak_threat_resolved信号仍声明/发出，但主组合没有用其直接结算。所有9个tscn无静态connection，不能只搜场景文件而遗漏脚本connect。

## 反馈输出与安全合同

FeedbackManager→Adapter→DualSenseTriggers/PCM→Python JSON管道。触觉桥命令有stop/play/environment/heartbeat/quit；环境控制独立350ms租约，父进程总租约700ms；常规heartbeat不能延长旧环境权重。主体验PCM用keep-triggers，不写扳机off，扳机桥独立持有；实验台默认隔离扳机。

Windows HID只支持唯一可写Sony054c:0ce6 USB接口、48字节输出。WASAPI选择唯一匹配名称端点，要求精确4ch48k格式；前两扬声器通道为零，后两为左右触觉。未做HID/音频Windows容器ID关联验证，ready不证明同一实体/实际体感。

ARCHITECTURE旧建议五个*_ok字段并不存在；后续代码只能调用真实Adapter接口。新Guardianship/J11事件只是提案，不混入本表实际已接信号。

