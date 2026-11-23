# 主循环、导演与守护整合

## O05 逐幕试玩

独立开场的 InputGateway 仅在调试运行处理 Shift+1–9。OpeningSequence 清理旧镜头、暂停、动作、反馈和动物状态后，使用新轮票据从所选幕第一步开始。`opening_beat_preview.gd` 用白木、豹岸和湾内已有锚点建立试玩布置。幕 1–5 继续使用原有结果生产者。幕 6–9 提供站位与提示，结果等待对应后续任务。R 恢复正常开场。

## O05 另一岸反扑

`opening_counter.gd` 在蜥撤离、幼体归队、母鳄收招后等待快转。第 3 幕读取生产 MotherBurst 和实际母体姿态，完整半转且面向豹岸后进入第 4 幕，跟随视角连续。豹沿岸经过浅滩路点。母鳄有前进意向时由生产 Motor 朝豹接近，正向步长以双方较短的可达距离为上限。豹入水期间还预留最终入水点的距离。母鳄攻击保留原地扫掠，不前冲。

快转首轮提示复用场景树暂停与暗层。InputGateway 仅读取新的键盘 E 或双肩键边沿，下一正常物理帧交给生产 MotherBurst。转动过程中只给中立意向，快转撞停后回到调整站位提示。

第 4 幕常规遭遇无字幕。豹确认母鳄且双方到位时，导演开始先手窗口。窗口内只认母鳄实际开始的攻击，显示一次免伤字幕并等待攻击 Resolver 和动作时钟结束，随后清字幕并反击。超时路径直接反击。开场豹从首次视觉确认到本轮重置持续拒绝母鳄命中。前进、重试及调试排演状态在操作栏。

`opening_jaguar.gd` 使用新湾岸边锚点及 P09 模型。入水检查球体下缘与水面，触水后用 `swim`，停下用 `float_idle`，攻击用 `swim_bite`，让闭颌帧对齐现有 Resolver 的接触时点。攻击轨迹保留水平扫掠并锁定在浮水高度。JaguarPerception 的持续确认边沿送交 O03 事件表。碰撞、距离、扇形和遮挡仍可使咬击失败。CombatResolver 的每次攻击 ID 只由 JaguarMotherReceiver 接收一次。咬空后游回入水点，由新的接近意向和实际前进触发下一次攻击。

命中触发已有母鳄受击姿态与 FeedbackManager。浅水侧退由 MainMotherMotor 的生产包络扫掠提交世界位移。确认实际侧退、落点水深及豹动作恢复后才进入第 6 幕，重新接收玩家移动。Main 的豹 Actor、领地、关卡结果及两张旧地形场景仍沿用原接线。

## O04 白木救援

第一步为 `calibration_ready`。浅滩待机时维持正常跟随，四只幼体按场景站位面向母体。InputGateway 确认摄像头就绪时启动独立五秒计时器，中断、重校准或重开会清掉计时。就绪后从实时跟随视角推镜。四只幼体全段留在浅滩开场站位，推镜和交回时母鳄也保持开场位置。

`opening_sequence.gd` 从推镜时长减去蜥沿原路线的预计行进时间，再留一个物理帧，安排同一 Tween 的蜥出场回调。重开时原 Tween 和待执行回调一同取消。推镜期间顶部目标提示为空。跨入水点时，`opening_rescue.gd` 采样水底和水面以上的岸体，首次确认入水才提交 O03 危险事件。蜥抵达并面对幼体后，在同一物理帧切回跟随并暂停场景树。

两次教学共用场景树暂停、InputGateway 轮询及暗层。独立开场的界面层采用始终处理模式，摄像头预览的同级画布和 HTTP 请求继承调试界面的过程模式。切回后显示「低头以前进」，正向输入恢复场景并收起字幕。母鳄实际到位后显示「按下 L2 + R2 以攻击」。新的一次空格或双扳机意向被交给下一次正常物理帧并请求生产咬合。直到 Resolver 和动作时钟结束，仅传递攻击反馈所需的扳机松开状态。重开或离场清理渐变、遮罩、信号和暂停。

等待及推进 `tegu_approached` 时调用 InputGateway 的仅前进模式。正向意向制导朝向和速度，局部转向、避障和碰撞仍由生产 Motor 承担。停距叠加母鳄前缘、蜥展示包络与受击盒在接近方向的近边投影及预留空隙。减速范围内按剩余距离平方根限制前进意向。到停距并对准后送达 `tegu_approached`，暂停等待新的攻击意向。开场使用扫掠设置副本，吻端按展示倍率拟合。Resolver 的开场根节点粗筛覆盖该吻端及蜥盒。

`opening_tegu.gd` 重开时以新出生代绑定当前蜥的咬合区域。到位后才开放受击。结算读取生产 Resolver 的攻击 ID，并与蜥受理的同一次 ID 核对，错过可重试。真实命中后，幼体以配置游速游向会合点，与蜥的撤离并行。命中动作恢复后，OpeningSequence 只向生产控制循环提交暂停移动的意向，画面、界面和撤离照常处理。蜥实际到岸上出口且脱离原警报点的警戒范围时解除白木警报。幼体实际抵达的结果在撤离步骤之后提交，两项都满足后，跟随视角显示幼体群警报占位字幕。R 重置动物与接触注册，T 保留遭遇状态。命中仍检查扫掠和遮挡。检查与未验项见[试玩单](../../../docs/opening/PLAYTEST.md)。

## O03 独立开场

`opening_sequence.tscn` 继承新湾控制入口。`opening_flow.gd` 持有节拍，遭遇生产者提交行动结果。母体通过 `MainMotherBite.bind_actor` 使用新湾水面，`SplashEscape.setup` 使用新湾水深回调，跟随镜头显式配置母体与相机路径。InputGateway 提供键盘开始、R、T 和动作意向。反馈仍从 OpeningControls 经 FeedbackManager 发给 DualSenseAdapter。

结果生产者以对应的 `ticket()`（轮、幕、步骤）及唯一来源事件 ID 调用 `report(scope, kind, event_id, succeeded)`。流程校验票据、去重及期待结果，丢弃乱序。失败更新提示，切幕和镜头归还要求输入回中。救援幕内的步骤可衔接当前动作。R 清理镜头、动作、噪声与反馈，开始新轮。T 中断母鳄操作并校准。当前排演完成到第 5 幕。

| 幕 | 进入与提示 | 发送者 → 流程的实际结果（按序） | 重试与清理 |
|---|---|---|---|
| 1 掉队 | 豹岸浅滩跟随视角等校准 | 输入就绪 `calibration_ready` → 推近白木 → 蜥入水 `juvenile_danger_started` | 蜥游到位并面向幼体时交回跟随 |
| 2 救回 | 两次渐暗暂停分别等待前进和攻击 | 接近观察 `tegu_approached` → 本次蜥受理命中 `tegu_hit` 后开始并行归队和撤离 → 先提交 `tegu_withdrawn` 再提交 `juveniles_regrouped` | 收招后锁住母鳄位置和朝向。撤离与归队俱全才显示幼体群警报 |
| 3 第二个危险 | 跟随镜头暂停渐暗，只等 E 或 L1+R1 | 实际完成快转 `turn_completed_facing_jaguar` | 撞停可重试，转完沿用跟随视角 |
| 4 迎敌 | 豹沿岸入水，母鳄同时可前进 | 实际接近且双方均在攻击范围 `jaguar_approached` | 停距取双方可达范围的交集。允许前后、原地攻击、快转 |
| 5 正面受挫 | 看豹前兆，受击后等恢复 | 豹反扑实际命中 `jaguar_counter_hit` → 母体实际在浅水恢复 `mother_recovered_in_shallows` | 扑空重新接近；恢复后清掉旧动作 |
| 6 甩水 | 浅水里对豹甩水 | 豹接收器确认视觉干扰 `jaguar_sight_disrupted` | 干地、打偏、冷却可重试；水花释放本身未过关 |
| 7 护送 | 带队进湾，等队尾 | 护送观察据逐只抵达确认 `all_juveniles_in_refuge` | 仍缺一只则继续等待或回头；超窗由本幕玩法恢复干扰机会 |
| 8 绕后 | 走遮挡路线并观察朝向 | 感知与战斗确认合法命中 `jaguar_ambush_hit` → 活豹抵达退场路终点 `jaguar_exited_alive` | 暴露后退回遮挡重试；实际离场才解除威胁 |
| 9 团聚 | 松手等母鳄 | 返航观察确认幼体到齐、威胁解除且已团聚 `mother_reunited` | 已在照料范围可确认；完成只发一次 |

### O03 开场事件表

| 事件 | 发送者 | 发送时机 | 接收者 | 空缺替代 |
|---|---|---|---|---|
| 幼体危险开始 `danger_changed(active=true)` | O04 真实幼体危险观察，经 `OpeningSequence.report_juvenile_danger` | 蜥确认入水时捕获票据并生成稳定事件 ID | OpeningFlow、屏幕字母、位置水纹、可选短鸣和 FeedbackManager | 静音保留字母及水纹。观察者缺失时留在第一幕 |
| 幼体危险解除 `danger_changed(active=false)` | 同一危险观察者 | 同一威胁实际离开/解除，角色释放前送达 | 字母、水纹、短鸣与 FeedbackManager 清理相应线索；其他威胁仍可保留提示 | 缺解除事件时等待真实结果。离幕或重开清理残留 |
| 豹发现 `jaguar_discovered` | O05 豹的 `JaguarPerception.mother_confirmed` → `events.report_jaguar_sight` | 对该对象本轮首次持续视觉确认 | `jaguar_sight_changed` → 开场事件观察者 | 反扑等待实际视觉确认 |
| 豹失视 `jaguar_lost_sight` | `JaguarPerception.mother_lost` → 同一接口 | 上一次已确认，现因遮挡或干扰失去确认；携带最后所见位置 | 同一信号 → 后续失视 / 遮挡判定 | 继续等真实失视 |
| 豹重新确认 `jaguar_reconfirmed` | `JaguarPerception.mother_confirmed` → 同一接口 | 对同一对象曾失视，再次持续确认 | 同一信号 → 后续追踪 / 暴露判定 | 等待实际重新确认 |
| AI 声学线索 `OFFSPRING_WARNING` | 真实危险观察者显式提供玩法可听半径，由 OpeningSequence 转交 NoiseEmitter | 危险开始被受理且提供正的可听半径时单独发出 | `noise_emitted` → 未来豹听觉，按 `opening_ticket` 检查现轮现幕 | 当前可听半径缺省为 0。无 AI 线索时视觉感知仍可工作 |

危险事件携带 `ticket`、`id`、`juvenile`、`threat`、世界坐标 `position`、`active` 和文本字段 `label`。首次警报结算再分发反馈，避免切幕打断首次反馈；掉队至救回只携带已受理的危险状态。其他幕边界清理定位和短鸣，R 也清理重复 ID、触觉、噪声快照和感知状态。旧轮和旧幕事件直接拒绝，生产者保留观察时票据。视觉确认的有效状态可跨幕延续，每条投递仍须属于当前轮幕。

给 `OpeningSequence.juvenile_call` 指定正式 AudioStream 即可换音轨，留空则断开短鸣订阅。开场触觉只走 FeedbackManager → DualSenseAdapter。AI 声学线索有自己的 NoiseEmitter 事件，关联同一危险 ID，其通知所在的轮幕用于筛选。真实幼体危险来自 O04，豹视觉来自 O05。带替身的事件单测与真实场景回放分别运行。

## J11 当前接线（覆盖下方历史缺口）
GameLoop动态添加JaguarIntegration，不改main.tscn。Actor.guard_context()只读返回active/direct/position/state/search_end；semantic_event按确认边沿及状态变化转发jaguar_confirmed/chase/lost_target/search/splash/recovering/patrol。Integration消费这些语义接口，不修改Encounter状态或导航。nest_danger仅活豹中心进入A；真实确认、直接战斗或豹攻击范围内接触阻止新回归请求。搜索不等于幼体危险，也不计已放弃后的追杀。

无直接危险、弱敌已解除、未暂停且距离>return_distance时，强敌THREAT_FADING或此前直接威胁下降或持续外向追逐请求Mother.begin_return。追逐复用pursuit_alignment/pursuit_seconds，仅ROUTINE/INVESTIGATE且真实前进向豹、远离幼体；RETURN不计数。Director.report_jaguar_search_ended仅存诊断；report_mother_return_started只在THREAT_FADING进入RETURN，真实到达后report_mother_returned进入COMPLETE，均去重。之前的安全回归不制造强敌结果。R清计数/诊断/结果/注意/母体返回，不重复接线。

反馈边沿经FeedbackManager别名复用原profile；下降每fade_interval输出threat_fade，权重按dt/max(warning_interval,fade_interval)趋零；最终输出受优先级抑制时重试。47项定向与J10 32/J09 41/Main33/Feedback51均0失败；人工六项WAITING_TEST，完整路线/声音体感/硬件UNVERIFIED。Inspector无新增数值参数，34旧ID只增消费与历史，2公式PROPOSED。

## J10 当前接线（2026-11-16；覆盖下方旧Jaguar/cleared描述）
GameLoop将Actor.jaguar_killed接Director.report_jaguar_killed，将Actor.strong_encounter_bypassed接report_strong_encounter_bypassed；每帧在Jaguar感知/行为及母体Combat后评估Bypass。Director.strong_outcome首次锁定为strong_encounter_killed或strong_encounter_bypassed，SEARCH_ENCOUNTER进THREAT_FADING，之前合法击杀仅缓存，进入强敌阶段再消费；INTRO/LEARN和重复结果拒绝。旧report_strong_encounter_cleared仅在已有结果时接受，搜索超时不算完成。目标文字与F1区分存活绕过/死亡。R清结果；早期snapshot仍非世界存档，J11守护/返回/反馈未扩展。

J10 32项、J09 41及Main33回归零失败，import/Main12退出0。旧异步导演整套测试在600/6000渲染帧上限均未完成摘要，UNVERIFIED；新结果分支有J10定向覆盖。完整通行/守护/视觉/硬件UNVERIFIED，五项人工WAITING_TEST，详情Jaguar13当前交接及logs/agent_workflow/j10-summary.json。

- Document ID: PK-M04-12-X01-X02-IMPLEMENTATION
- 标题：主循环、导演与未接通守护技术
- 文档版本：1.0
- 设计状态：CONFLICT
- 实现状态：PARTIAL
- 权威状态：当前用户明确原则/源码事实/历史提案分列；不以实现代批准
- 证据来源：game_loop.gd；level_director.gd；objective_ui.gd；enemy生命周期
- 最后验证的 Git commit：296df9b2b67526bdf9a038cf0c8d9099790445b5
- 最后验证日期：2026-11-15（Asia/Hong_Kong）
- 相关模块：M04-12-X01-X02
- 状态对象：本系统当前原型的功能代码范围；三类文档一致，不以未验收代替代码缺口
- 验证状态：副本Main12帧启动；完整守护/胜败/通关UNVERIFIED

GameLoop组合角色/反馈/导演/噪声/战斗，管理交互state GUARD/ALERT/APPROACH/DISENGAGE/RETURN与弱敌结果缓存。LevelDirector独占关卡phase/目标，二者不是同一状态机。

Director生产路径：INTRO→LEARN→GUARD→WARNING→APPROACH→FIRST_RESOLVED→SEARCH_ENCOUNTER→THREAT_FADING→RETURN→COMPLETE（最后两阶段需实际请求/到达）；FAILED仍未实施。教学记录W/S/A/D/攻击bitmask、累计距离≥1.5、离巢≥3.2；FIRST_RESOLVED默认2.5s后请求强敌遭遇。

ObjectiveUI只订阅objective_changed，不推进阶段。Director.semantic_event送Feedback，search_encounter_requested送旧Jaguar，cleared回报推动THREAT_FADING。

幼体中心由两个静态Placeholder位置平均；没有幼体脚本/生命。Enemy准备扑幼体只发语义事件。GameLoop返回门控默认false；启用仍需确认解除及持续实际向逃敌追逐。

Director.snapshot/restore只保存早期阶段/教学统计；不保存敌人/位置/世界，也未接FileAccess。R reset_loop重置现有角色/流程；弱敌节点释放后从运行时PackedScene模板重建，保留原配置并重连一次。没有业务落盘、世界检查点、OutcomeManager或场景切换。

现有主流程的退场/重试都在同场景中完成。旧guardianship、ThreatManager、Outcome/Checkpoint类名属于建议，不能据文档图创建或调用不存在对象。

