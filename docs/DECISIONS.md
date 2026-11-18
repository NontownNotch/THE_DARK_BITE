# DECISIONS — 只记重要架构决定

2026-11-18 P11 碰撞：以当前三种蒙皮模型的中立姿态拟合头、躯干和尾部。完整形状与地形碰撞，动物互碰只把对方的小型躯干核心作为实体阻挡，允许外轮廓有限重叠。只在 P11 独立场景装配。

2026-11-18 P11：攻击沿用原动作钟与 CombatResolver。独立实验场在双方完成同 tick 采样后结算，再让 Coordinator 驱动短时贴嘴与松软骨姿。Motor 以现有复合体积检查展示偏移，角色根、碰撞层与伤害规则保持原接口。生产适配归 P14。

2026-11-16 J10：JaguarBypass只审计已有D/E/F→A/G语义体积与真实脱离证据，不新增/移动灰盒或控制行为。GameLoop在感知/战斗结算后评估，Actor各发jaguar_killed/strong_encounter_bypassed，Director记录互斥结果并推进既有THREAT_FADING；提前击杀缓存到强敌阶段消费。复用chase_distance及JaguarAttack.attack_radius的较大值作为近距离否决，无新平衡数值；搜索可自然继续恢复领地，不将搜索超时当完成，不实现J11守护/反馈。

2026-11-05 环境触觉集成：按用户要求以区域haptic_environment性质(OpenWater/RootWater)判定水流/根系叠加，不读取水道宽度或更改导航；RootChannelZone标RootWater，其余默认OpenWater，沿用现有区域优先级。GameLoop传实际位移速度/区域语义，经FeedbackManager→DualSenseAdapter控制。Python缓存PCM交叠循环、独立权重叠加；350ms环境控制租约到期淡出，心跳不续租。主体验PCM桥keep-triggers仅监测USB、不写扳机off，扳机仍由既有桥持有；实验台隔离行为保留。优先事件打断环境，无设备/失败保留键盘及基础反馈，不改main.tscn。

2026-11-05 H01续：WinMM四声道查询BADFORMAT不视为硬件不支持；PCM后端改为标准库ctypes调用系统WASAPI，先核对真实共享混音格式，再显式查询四声道48k PCM硬件格式；仅接受精确四声道格式，不向立体声端点降混。共享格式不匹配时只对选定控制器尝试独占四声道，不修改系统默认/格式设置。保持原Adapter/FeedbackManager与IPC接口，启动/停止/释放均在Python同一COM线程，无新外部依赖。

2026-11-05 H01：独立HapticLab仍经FeedbackManager→DualSenseAdapter输出；新增标准库Python/winmm USB四声道PCM后端（1/2静音、3/4左右执行器），不安装第三方扩展/驱动。只接受唯一USB 054c:0ce6及唯一匹配的四声道控制器音频端点，拒绝默认扬声器和格式转换回退；物理容器关联及手感仍须实机验证。48kHz素材显式校验；其他采样率经离线带限重采样转48kHz，绝不送入原生扩展3kHz接口。波形/滤波/混合在Python，租约失效、失焦、退出及写入故障清空音频并复用现有USB扳机off。主场景及游戏事件映射不变。

2026-11-05：攻击阻力墙改为feedback模式首区满强度（8/8已为协议上限），InputGateway只补充规范化attack_released布尔值，GameLoop→FeedbackManager→DualSenseAdapter传递；触发后资源先发off、40ms后轻振动，Python振动到期保持off，双扳机松开后才重建墙，避免持续按压中恢复硬墙。警报仅抑制振动，不能阻止触发卸力；无新增依赖/场景修改。

2026-11-05：本机Godot 4.7.2反射确认无自适应扳机输出API；FeedbackManager经DualSenseAdapter持有的独立资源，启动标准库Python USB HID输出桥（Windows自带SetupAPI/hid/kernel32，无新增库/驱动）。仅唯一Sony 054c:0ce6、USB 48字节游戏手柄接口；拒绝蓝牙/多设备歧义。就绪发weapon段落阻力，CombatResolver接受攻击后发短时低频vibration，命中反馈保持原语义；心跳过期/EOF/失焦/校准/模式切换清除。硬件能力始终UNVERIFIED，键盘/普通rumble回退保留。

2026-11-05：甩动由独立短窗检测器结合相邻重力俯仰变化与陀螺速度确认，不长期积分；DualSenseAdapter→InputGateway只发一次dash_pressed/quick_turn_pressed。Mother用独立短动作状态执行有限距离扫掠突进/分段碰撞检查转身，RETURN/校准/失焦/失联优先取消；突进攻击缓存在该动作内，GameLoop仍经现有CombatResolver请求攻击。短动作模块只封装新增动作，不迁移普通导航/硬件API；键盘Shift/Q完整回退，不改主场景。

2026-11-05：手柄游戏中立以累计稳定重力样本确认，原生陀螺校准标志只诊断，不再阻断重力俯仰输入（无角速度积分）。放宽轻抖容差，短暂坏帧只跳过，长失效或明显姿态变化重收；仍要求2秒有效样本与最少帧数，不把原生陀螺/实体硬件标记为已验证。

2026-11-05：T独立重校准由InputGateway校准两路现有适配器并发出recalibration_requested；GameLoop只连接母体clear_motion，不调用关卡reset。意向增加可选motion_paused，校准/回中期间暂阻母体全部位移与转向（包括RETURN），保留位置、朝向与返回路径，其他关卡逻辑照常推进；失败通道提示降级，采集等待最多8秒，之后仍须松开回中或F2退出。

2026-11-05：游戏内 V 预览使用 Python 内存中的已标注缩小 JPEG，经 127.0.0.1:5056 HTTP 按需读取；不落盘、不经 UDP、不把摄像头采集或识别移入 Godot。预览故障不影响意向 UDP。长丢失保留中立校准，新鲜且质量≥0.55的肩部自动恢复；R仍可主动重校准。

| 日期 | 决定 | 原因 | 未来替代/影响 |
|---|---|---|---|
| 2026-11-02 | Windows 11 单平台 MVP | DualSense 高级触觉在 PC USB 更可行 | 保留平台适配器，后续 macOS 迁移游戏逻辑 |
| 2026-11-02 | Godot 4.7.2 Standard + GDScript | 稳定版本，零基础与 Agent 易编辑 | 暂不引入 C# |
| 2026-11-02 | MediaPipe 独立 Python + UDP | 将机器视觉与游戏解耦，便于排错 | 可换识别器但不改游戏核心 |
| 2026-11-02 | 键盘完整回退路径 | 三天内保证核心交互可演示 | 展示时以真实设备优先 |
| 2026-11-02 | 先固定航点，后复杂导航 | 降低灰盒 AI 风险，保护母体自主机制 | 后续可替换 NavigationAgent3D |
| 2026-11-03 | F2经PoseReceiver启动/管理本地Python桥接 | 摄像头仍仅在Python内读取；进程与平台路径封装在输入适配层 | 非阻塞管道显示启动故障，只停止自身启动的PID；已有UDP桥接复用，缺依赖不自动安装 |
| 2026-11-04 | 原位移植肩宽归一化与连续转向，UDP v2兼容v1 | x作为转向强度而非绝对位置；只在Python本地预览，保留既有目录/依赖 | 丢肩立即零新转向，750ms后需R重校准；源年龄+同机UTC传输年龄+本地等待≤300ms；失焦零游戏意向但预览继续，回游戏用新输入 |

| 2026-11-04 | F01由运行时LevelDirector唯一持有关卡phase/目标，原game_loop.State仅管理旧演示循环 | 不改人类主场景；ObjectiveUI只订阅，Dictionary快照限已实施阶段，不提前实现I01检查点 |

后续每次只新增真正影响接口/依赖/平台的决定；不要记录每个细微改动。

2026-11-17 P01：新增独立 AnimalLab/CharacterBody3D 接口骨架，以 LabConfig.enabled 为本地开关；生产 Main 不加载新接口。AnimalMotor 独占实验角色根位姿，Lab 独占 tick，组件不自行推进。Motor/攻击/水体/动画仅占位并明确拒绝未实施能力；LegacyFacade 默认关闭、只读旧状态及单向意向调用，不接生产。配置 Resource 只读，实例计时/ID/交互引用另存；沿用现有用户分支，不自动切分支。

2026-11-16：Agent工作流复用PARAMETERS/FORMULAS作为唯一文档数值源；增加只读定向查询、差异、验证、保守依赖闭包、哈希失效检测和显式生成视图入口。沿用PowerShell 5.1（当前无可用Python），无新增依赖；FAST/STANDARD/FULL按风险升级，历史按需读取；不改运行配置/玩法或批准任何未知数值。

2026-11-15：手柄水平旋转由DualSenseAdapter投影gyro到重力轴，InputGateway以camera_look_requested归一化观察意向交给CameraRig；仅镜头做有限偏转、静置衰减和实际前进回中。母体前方160°为可调游戏镜头视域（非动物学结论），扣除镜头画面角宽后限制包括跟随滞后的总偏角；主场景、母体行为和敌人感知不变。J/L提供无硬件演示，实体轴向/手感UNVERIFIED。

2026-11-15：观察增加上下轴（不滚转画面），Adapter追加camera_look_pitch，Gateway信号追加pitch_value；CameraRig在原自动构图之上叠加有限俯仰，两轴独立判断主动观察/回中。垂直140°游戏视域扣除镜头角宽，默认上下18°，与水平视域联合约束；I/K提供上下键盘演示。保留头肩移动、L1+R1转身与反馈接口，实体手柄轴向/观感UNVERIFIED。

| 2026-11-05 | 动物替换仅在原角色下添加VisualRoot与GLB实例，共用animal_visual展示参数；旧MeshInstance3D设layers=0但保留mesh | 原碰撞扫掠与镜头依赖旧网格尺寸，不迁移CharacterBody3D、不生成网格碰撞；比例/高度/朝向仅作用视觉，自带动画禁播；R打包视觉配置并从源GLB重建模型，不打包运行时蒙皮/材质 |

| 2026-11-04 | 任务C由敌人发出避让/重定位/放弃/确认退出/移除事件；game_loop消费确认退出或死亡，缓存结果并释放节点，R从运行时打包的原敌人恢复 | 真退出前不推进阶段；释放后的输入/战斗/F1不再解引用节点，保留人类场景配置；守护边界按用户要求不新增且继续关闭 |

| 2026-11-04 | 任务B将泰加蜥接近路线评分放在独立纯GDScript规划器，仍由enemy持有状态并复用S04路径过滤；新增准备/攻击幼体语义信号 | 不继续堆叠已较长的敌人脚本，不修改共享导航或人类场景；仅基于感知记忆规避母体，攻击事件不接入尚未实施的生命/失败系统 |

| 2026-11-04 | E04运行时单只Jaguar，复用E01感知及S04球形水陆路径；Director仅消费strong_encounter_cleared到THREAT_FADING | 保留人类场景及设备接口；攻击为有前兆/冷却/逃生窗口的语义接触反馈，不引入I01生命/失败系统；后续G/I任务另行接入 |

| 2026-11-15 | 仅头肩取景：Face矩阵Pitch控制进退；按用户后续要求恢复原Pose 11/12肩中点横移/校准肩宽转向，Roll仅诊断；UDP v3增加forward，旧包零进退 | 不读髋部；头/肩各自校准和失踪归零，至少一通道可用即可发有效包；网关屏蔽手柄移动/所有短动作；母体/导演/攻击反馈不改。官方face模型经用户许可下载，依赖版本不变 |
| 2026-11-15 | 肩部动态中立仅在现有ShoulderFilter近中立稳定窗口慢修正，参考肩宽固定；PoseReceiver只读母体returning并经自有stdin发送有时效neutral_context | 不改母体/状态机；RETURN或状态租约未知/过期即冻结，外部CLI无状态默认不自动修正；不以持续偏转作为新中立 |

| 2026-11-16 | J03增加JaguarRoutine执行层，复用J01地图/J02选点与既有Motion扫掠；独立场景注入，不改Main | 选区后锁定至动作完成，仅记忆持续老化，完成后重评估；动作可读占位，不提前接J04感知/战斗 |

| 2026-11-16 | J04复用Perception射线的Jaguar适配层与共用NoiseEvent字典规范，Emitter仅追加兼容字段；独立事件记忆 | 不改弱敌感知规则/Main；声音按事件时刻快照传播，显式now同一时钟；水花只提供命中接口，不实现能力/调查状态 |

| 2026-11-16 | J05独立Investigate协调器连接J04事件与J03执行层；复用显式线索移动、减速和扫掠，不改共享模块/Main | 仅保存已听见快照；检查事件点及最多3个可达邻点；视觉确认暂停并发DETECT请求，J06负责后续战斗；超时重新规划Routine而不恢复旧路径 |
| 2026-11-16 | J06独立JaguarEncounter接管J05 DETECT，复用CombatResolver及Map/Motion；母体接收器仅提供去重、保护窗口和受击事件 | Main/母体移动不改；无生命系统时不虚构扣血；失视清路径并发lost_sight_requested快照供J07，原地等待；固定方向原地攻击，无穿墙扑击或J09死亡逻辑 |
| 2026-11-16 | J07由Encounter独占推进独立Search，复用Routine._travel可选速度与已有导航/锚点；不改Main | Search仅收冻结位置/时间，不引用母体；失视容错期间立即停追；搜索复用travel_speed满足有限时间内多点检查，停顿/减速保留；结束重选Utility，生命周期仅预留结束原因 |
| 2026-11-16 | 按用户要求将已完成J01–J07组合为生产Jaguar子场景，经GameLoop现有动态入口接入，不改main.tscn | 新Actor只负责组合、时钟/噪声桥接、真实母体接收器姿态及重置；Encounter仍唯一更新拥有者。复用J06攻击覆盖与现有FeedbackManager事件；不实现J08–J11，不将搜索失败等同遭遇完成，不虚构HP/击杀 |

| 2026-11-16 | 修复Jaguar状态切换卡顿：领地许可用等价空间索引；Utility单次同步重选共享许可/静态图边检查 | 不跨帧缓存，不改导航许可/碰撞/数值；批次退出清空，实际移动扫掠保留；母体路径仍用原独立查询 |
| 2026-11-16 | J08 SplashEscape由GameLoop动态组合，经InputGateway语义动作触发；JaguarDisruption由Encounter独占推进 | 复用J04定向遮挡命中与NoiseEmitter总线；水域用语义区加Routes实际表面采样；视觉干扰立即清确认，恢复连续观察后走既有确认/调查/冻结搜索；不改母体运动、Main场景、手柄映射或J09 |
| 2026-11-16 | J09最小接收方案：JaguarActor转发既有CombatResolver语义命中给专属StealthHealth，Actor推进受伤门控，Encounter仍独占正常行为 | 复用真实距离/弧/遮挡/冷却及单调ID；首击冻结接触线索并加快搜索检查，退出近战距离且无真实视线后才能重新伏击；死亡仅发jaguar_killed，不提前实现J10/J11结算；角度/警觉倍数PROPOSED |
| 2026-11-16 | J11新增最小JaguarIntegration，消费Actor守护快照/语义状态边沿，复用FeedbackManager配置与Mother.begin_return | 无完整Guardianship现成模块；巢穴危险按现有A体积，不把搜索当幼体危险。防御不累计追杀，放弃后持续外向追逐才计数；强敌结果已记录且无直接危险、离幼体过远即请求原返回，不改旧弱敌返回开关/母体运动/Main场景。 |

| 2026-11-18 | P05实验Motor独占根位姿，头/躯干/尾固定凸盒、XZ保守旋转包络逐段验空；相机方向与LegacyAdapter互斥 | 生产控制器/硬件网关不替换；实际位移只输出采样接口，P06/P14负责后续消费；台阶不支持，水陆与脚探针属后续任务。 |
| 2026-11-18 | P05.2沿Mother候选绕行/选侧保持/角落释放预算适配只读LocalAvoidance，由Motor执行位移；代理AnimationDriver和EventBridge消费实际运动 | 不增加第二根位姿写者；AnimationPlayer仅代理四肢手动采样，P06骨动画树不提前；NoiseEvent复用共享规范，地面事件不冒充游泳或真实音频/触觉。 |
| 2026-11-18 | 用户要求完全按主游戏策略，取代P05.2简化规划器：LocalAvoidance直接继承生产Mother，调用其advance/_navigate/MotherBurst；隐藏虚拟位姿只用于策略计算，Motor唯一提交实际角色运动 | 仅覆盖整身物理查询/地形支持桥，不重写绕行/转向/短动作规则；生产源码不动。旧实验线性/角惯性参数保留但不再控制Legacy；正式数值不因修复获批，新增Resource覆盖表默认空，直接继承主游戏默认。 |
| 2026-11-18 | P06.1独立母体双实例实验：AnimationDriver独占手动AnimationTree，动作钟在Motor前推进，片段按同钟seek；marker只输出身份化诊断，不调用伤害 | 复用P04原地clip/元数据与P05 Motor；不改生产Main/P05入口。无完整豹蜥AnimationSet，P06整体保留PARTIAL；水态只面板模拟，P07/P08/P14不提前。 |
| 2026-11-18 | 按用户P06视觉反馈保留移速、动态匹配步幅/步频；GroundingSolver在同tick Tree之后校正四肢支撑，不写真实根；P06派生AnimationSet仅覆盖五个修订片段 | 原P04资源/资产保持；审批拒绝共享资源写入后采用隔离派生方案。透视相机仅P06；此为平地支撑纠正，不提前宣称完整坡面IK/P07真实水体/P08伤害或P14接入。 |
| 2026-11-18 | 用户最新要求仅步行降速：P06 Ground普通前后步行意向上限0.7m/s，Shift/急转/其他状态绕过此限速；低速支撑首选1.25Hz，按可达步幅自适应。前后肢连接平面校平，游泳按当tick头尾轴和模拟水线平滑摆放 | 原Motor参数/其他状态运动速度不改；SIM水面无碰撞/浮力，不提前P07。左右转向v10使用六骨连续曲率，仅P06覆盖；原P04及旧派生资产保留，精确种子仍PROPOSED。 |
| 2026-11-18 | 按用户澄清仅颈头对准嘴尖水线、躯干背尾高度不变；P06新增按次蓄力突咬/水中跃起动作，由AttackProfile唯一提供阶段与轨迹，Actor调度Motor唯一写真实根 | 原P04/短咬窗口/生产攻击不改；新别名仅P06、动画原地同钟采样，无伤害/抓捕结算。运动受全身碰撞约束，墙阻关闭动作/窗口，空中取消由Motor落地；水中攻击暂冻结常规水面高度补偿，避免抵消真实跃起。 |

| 2026-11-18 | P07独立WaterSettings/WaterVolume/WaterProbe与派生WaterMotor：显式注册水面，未知底部保留未知；Motor独占碰撞约束浮游与上下岸 | 不接Main或改变AI许可；P05/P06默认入口不启用；三物种先验分段代理，骨动画资产仍依各自阶段验收。 |
# P08 实验咬击（2026-11-18）

- P08.4继续收紧前/侧/后判定：除缩短距离、角度和球域，新增统一嘴后中心点限幅，扇区辅助和球形扫掠都按本次采样嘴位检查；否则从根起算的扇区仍会覆盖嘴后较长区域。不删除已经实际经过的轨迹、不缩短全动作时间；具体参数仍PROPOSED。

- P08.2用户要求扩大整个动作的命中时间与运动嘴域，并允许角度容差：实验启用全动作窗口，首个合法命中立即结算，未命中到动作结束才发一次miss；仍每口一个目标/结果/主要反馈。嘴域扫掠半径扩大并叠加前方扇区辅助判定，使用目标受击Area的位置和World遮挡验证；Motor只读导出实际执行路径用于低帧水面跃起覆盖，保持唯一根写者。具体新增数值为提案，生产默认不迁移。

- P08.1用户更正：所有当前实验攻击复用P06更新后的AttackProfile（陆地charge_lunge、水面surface_charge_lunge），取消短咬旁路和强弱输入。P08时序从现有Profile读取；统一强度复用Resolver现有strong_strength数值来源，以normal兼容载荷传递，不新增第二个强度参数。原生产迁移边界保持。

- CombatResolver新增默认空的contact_candidates，只在独立实验适配器启用；权威结算、旧字段、原impact/冷却/强弱保留。嘴部使用同物理钟的根局部逻辑代理，不读取上一渲染帧骨姿；旋转分段与平移cast、Area初始重叠产出候选，统一排序后单目标提交。旧整数ID由实验桥跨实例单调映射，generation在桥内失效检查。生产迁移仍归P14；连续窗口和抓捕未启用。

# P09 实验适配边界（2026-11-18）
- 关卡实验为领地路径请求绑定浮游高度投影，巡逻、追逐和搜索共用原规划器。感知代理仍保留实测位姿，生产领地实例使用原路径输入。
- 关卡实验按母鳄可见头尾长度缩放豹VisualRoot内的模型，Motor实体保留已有碰撞规格。Encounter既有攻击时钟驱动豹上半身咬击层，伤害仍由同一个Resolver结算。
- 原豹rig在新派生版本烘焙参考rest、修正舌链与后喉权重；共享AnimationDriver经显式RigMap适配，不改生产Jaguar。动作元数据Resource是制作/运行唯一数值源。
- 实验扑击由AttackProfile同钟轨迹驱动，显式trajectory_owns_height仅让该轨迹拥有高度，Motor仍是唯一根写者；起跳/航迹/落点预检查与运行中碰撞分别拒绝/取消。旧Profile缺省路径不变。
- 实验JaguarMotionAdapter消费既有AI执行层请求；AI使用独立代理姿态，真实角色只由共享Motor推进。Routine只增加可选真实移动反馈端口，默认空保持原行为。主场景迁移仍P14。

# P10 实验适配边界（2026-11-18）
- 保留蜥原始 GLB、蒙皮和骨架。独立角色使用原片段与由原骨姿派生的 Godot 动作，共用 AnimationTree。旧弱敌 AI 实验代理仍负责路线和结果，Motor 独占实体根。原关卡仅保留旧入口，生产迁移归 P14。
- P10.2 水面短扑复用同一攻击曲线及单次结算，明确选择水面位移和水面骨姿。浮游路线只在对齐且一个身体长度内前视，末端按原精度实际到达；岸陆继续制作已退出当前范围。
