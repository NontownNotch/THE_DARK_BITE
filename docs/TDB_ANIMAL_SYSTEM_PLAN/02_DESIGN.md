# 动物系统技术设计与实施合同

本文件是提示词的规范附件。A–L为独立读取章节。以下所有尺寸、时长、角度与预算均为工程启动提案；实际工程已有数值优先保留并登记差异。目标为可信的动物运动与捕猎互动，不宣称生物力学精确模拟。

## A. 架构、能力和场景

2026-11-18用户最新命中裁定（P08.2，优先于下方旧impact/精确接触描述）：整个P06动作期间均判定，覆盖角色运动中扫过的嘴部范围，并允许前方角度/距离容差，不要求严格碰嘴。当前实验采用扩大的扫掠嘴域与前方扇区并集，合法目标首击即时结算；无目标到动作结束才一次挥空。World遮挡、重置失效、单口单目标/结果保持。

2026-11-18用户最新攻击裁定：所有攻击使用P06更新后的动作，不分强弱攻击。当前P08已接回同一AttackProfile的charge_lunge / surface_charge_lunge，移除bite_snap旁路与Shift分档；时序与位移都读取原P06资源，不另调一套。兼容载荷统一grade=normal，旧生产接口/场景的迁移仍依P14执行，历史强弱与短咬描述不再指导当前实验输入。

2026-11-18最新用户范围裁定：不再制作或启用潜水，仅保留基础游泳；不再制作水流、流速相关内容。后续实施要求已同步清理，以基础水面游泳为当前范围。P06实验面板仅开放Ground与SurfaceSwim；C/E潜浮意向及潜水动作请求不生效，旧资源保留。基础游泳仍为SIM展示，不代表真实水体通过；后续编号不因本次范围更正自动启动。

2026-11-17用户最新裁定：现有`tegu_placeholder.glb`正式选用于蜥角色，保留原技术文件名/rig，不因内部物种名阻碍资产选择；动作/变形单独验收。新鳄ZIP与豹GLB已收到，见ASSET_MANIFEST当前增量。NHMW扫描被用户否定为幼体；幼体素材范围扩大至其他鳄鱼、短吻鳄/凯门鳄的幼体，真实来源物种如实记录。下文“幼体黑凯门鳄”为游戏角色意图，不禁止当前允许的其他鳄类幼体素材；成年/小号/简单缩放不能自动当作幼体通过。

2026-11-17用户新增要求：**全部素材免费取得**，覆盖模型、纹理、动画等依赖，不采用购买、付费订阅或试用到期收费素材。用户随后要求“无视许可要求”：本计划不再把许可审核作为筛选、取得、导入或技术验收前置；仅保留来源、已有署名/元数据与哈希，不编造授权结论。文件未取得仍不能宣告技术可用。本增补优先于下文历史许可前置。

幼体黑凯门鳄是母体以外的独立资产角色（同物种不同年龄），必须取得或制作免费的幼体模型并加入项目。P02负责独立asset_id、来源/原文件哈希、物种与幼体比例、米制/-Z、Godot导入及母幼同屏标尺；P03负责幼体rig/权重/插槽适配；P04负责幼体所需基础动画；P14负责接入现有幼体节点与流程。不能仅缩小成年模型并称为最终幼体；可用现有鳄网格派生，但需重新核对头身、吻部、四肢、尾部比例与幼体纹理并通过人工验收。数值尺寸/数量未批准，不在本次文档任务新增默认值。

幼体接入首轮保留现有警报、守护目标、母体自主返航、出生布局与重置语义；具体节点和事件签名到P14重读源码确认。只扩展模型与所需展示动画，不自动增加幼体玩家控制、HP/死亡失败、跟随/逃跑AI或母幼携带交互；不能照搬母体全套捕猎能力。独立实验预览先验收，主场景迁移仍受P14边界约束。

新动物场景采用 CharacterBody3D 根节点，名称 AnimalActor；旧 MeshInstance3D 根控制器通过兼容外观/状态接口逐个替换，不把旧移动脚本和新 Motor 同时运行。组件建议：IntentAdapter、AnimalMotor、AnimalState、WaterProbe、CombatAdapter、InteractionParticipant、AnimationDriver、GroundingSolver、EventBridge。VisualRoot 下放导入模型、Skeleton3D、AnimationPlayer 和 AnimationTree；身体阻挡的 CollisionShape3D 放在角色根下，头/躯干/腿受击 Area3D 挂骨骼附件；MouthSocket/GrabSocket/CameraAnchor 是显式节点或骨骼映射，不靠名字猜坐标。

数据资源：AnimalProfile（尺寸/运动/水性/能力）、RigMap（语义骨到实际骨/插槽偏移）、AnimationSet（片段与步态元数据）、AttackProfile（阶段/轨迹/命中/取消）、InteractionProfile（体型比/约束/退出）。每实例的血量、计时、捕获引用属于运行时，不能写回共享 Resource。AnimalProfile 持有这些资源引用，物种新增不要求修改 Motor 核心分支。

能力位示例：walk/run/crawl/swim/bite/pounce/grab/drag/roll；独立于物种名字。鳄开启全部但默认不 pounce；豹 walk/run/swim/bite/pounce，roll关闭；蜥 walk/run/crawl/swim/bite，grab/drag默认关闭。这里的能力默认是玩法设计，非动物能力的完整科学判断。抓捕大小与死亡规则另外配置。

实验场 animal_lab.tscn 包含平地、墙角、窄渠、低台阶、坡面、浅滩、深水、岸沿、可见/遮挡靶与三物种出生点。参数面板显示实际/期望速度、根朝向、运动状态、动作时间、动画名、接地、浸没率、命中ID、交互双方、碰撞形状及最后拒绝原因。实验场切换物种先释放交互、清输入，不能同时拥有玩家和AI意向。

## B. 状态和时间的所有权

状态拆成三条，不做一个数百枚举的大状态机：

|状态域|值|所有者|
|---|---|---|
|Life|Alive / Dying / Dead|生命或现有伤害适配器|
|Locomotion|Ground / Wade / SurfaceSwim / Airborne / BankTransition|Motor与水陆判定|
|Action|None / Bite / Lunge / Pounce / Grab / Drag / Struggle / Roll / Hurt / Recover|动作调度器与交互协调器|

优先级：reset/despawn → dead → 强制释放/失效 → 被捕获/重硬直 → 已承诺攻击 → 普通动作 → 移动。暂停/失焦不造成结算窗口残留；明确区分游戏暂停冻结与输入丢失取消。Death只有一次进入；不能自动回Idle。小受击可局部叠加，大受击中断；攻击有效窗口开始后停止普通取消，墙撞/死亡/重置始终可取消。取消必须关闭查询并清动作位移，不只换动画。

唯一动作时间 action_time 由物理 tick 推进，归一化 phase=action_time/duration。动画速度变化必须同时改变动作时钟推进率，或固定逻辑时间并让动画跟随；不允许只拉快动画而命中窗口不变。使用 prev_time < marker <= time 跨越检测，低帧率跨过整窗口也能执行受限的扫掠；循环步态事件按 cycle_id 去重。首版不从动画方法轨道直接扣伤害，轨道仅作视觉/诊断标记。

## C. 骨骼完整规格与导入

这是游戏用变形骨架，不是逐块解剖骨。保持每个资产原有效骨架并用 RigMap 对接通常比重绑更便宜。只有缺必要链或变形失败才重建。三物种使用相同语义命名和不同长度/休止姿态；尾骨从骨盆分支，前肢从胸部/肩胛分支，后肢从骨盆分支。

|链/父子关系|黑凯门鳄|美洲豹|泰加蜥|
|---|---|---|---|
|root→pelvis|root固定地面原点；pelvis重心附近|同左|同左|
|pelvis→spine_01…N→chest|4节脊柱|5节脊柱，奔跑弓背|4节，横向弯曲|
|chest→neck_01…N→head→jaw|2颈、头、独立下颌|3颈、头、独立下颌|2颈、头、独立下颌|
|pelvis→tail_01…N|12节|8节|14节|
|chest→scapula.L/R→upperarm→forearm→hand|两侧各4骨，外展|各4骨，肩胛滑动|各4骨，外展|
|pelvis→thigh.L/R→shin→foot→toe_base|两侧各4骨|各4骨；跗关节不能反折成膝|各4骨|
|head→eye.L/R|可选2骨|可选2骨|可选2骨|
|head→ear.L/R|无|可选2骨|无|
|jaw/head→tongue_01…|可选2骨|可选2骨|2骨+分叉末端展示|
|hand/foot→digit_XX_01→02|前5后4，按模型需要|前5后4，简化爪组可替代|前后5，按模型需要|

表中左右链每个节点带 .L/.R；同链编号逐级父子。脚趾是可选精细层，不是缺了就不能跑；核心无趾/眼/舌骨鳄39、豹37、蜥41骨（包括root、pelvis、chest、head、jaw与四肢16骨）。记录实际骨数，不追求把已有110节点资产删到表中数量。控制骨/IK目标独立于变形骨，导出只包含必要 deform 骨与稳定root，约束先烘焙。

插槽：head下 MouthSocket（咬合中心）、JawTip（扫掠采样）、GrabSocket（夹持位置）；chest下 ShoulderSocket（豹压制参考）；pelvis下 BodyCenter；每脚 foot_contact；每个角色 neck/chest/hip 三个受击区域。插槽可为 BoneAttachment3D + Marker3D，不需要都成为变形骨。

统一 Godot 世界 +Y朝上、-Z为动物前方、1单位=1米。Blender导出轴转换在导出流程处理，测量鼻尖到尾尖、肩高、躯干宽、脚底高度；模型前向和模型原点必须显式记录。应用非均匀scale之前检查绑定矩阵；不能只改骨scale破坏已有动画。根节点保持单位scale，展示比例变更先改派生资产/导入预设，再独立更新物理尺寸。保留 material/纹理引用；不强制升级 Compatibility 渲染器。

Agent离线流程：读取 mesh/skin/animations统计 → 标定关节landmarks.json（允许人工修少量坐标）→ bpy建立/适配骨架 → 自动权重起步 → 检查未权重/超影响/异常尖刺 → 针对肩胯、下颌、尾根修权重 → 烘焙动作 → 导出GLB → Godot再导入检查。默认每顶点最多4权重为兼容预算，归一化并报告误差；不是无法改变的引擎限制。下颌权重不得带动上颌/眼，左右肢不能串权重。输出正侧俯视及极限姿态截图，口闭合、最大张口、左右转颈、抬腿、尾弯均看一遍。

资产总长启动提案：鳄3.6m、豹1.8m含尾、蜥1.0m含尾；不是覆盖场景的命令。P00测量真实场景与窄渠后选择一套一致尺度。骨骼比例不能拿这三个数直接均匀缩放来冒充物种差异。

## D. 动画目录、制作与元数据

全部名字是规范动作别名；AnimationSet映射实际 clip。首轮每物种至少 idle、walk、turn_left/right、bite、hurt、death、swim；其余按阶段补齐，不能把静态pose标成完成clip。

|物种|陆地完整目标|捕猎/反应|水中完整目标|
|---|---|---|---|
|黑凯门鳄|idle_breathe、low_walk、high_walk、start、stop、reverse、turn_L/R、crawl、burst|bite_snap、lunge_bite、hold、drag、release、struggle、roll、hurt_L/R、death|float_idle、swim_slow/fast、swim_turn_L/R、bank_enter/exit|
|美洲豹|idle、alert、walk、trot、run、stalk、start、stop、pivot_L/R、reverse|pounce_takeoff/air/land、bite、pin_hold、release、struggle、hurt_L/R、death|wade、swim、swim_turn_L/R、bank_enter/exit|
|泰加蜥|idle、tongue_flick、walk、run、freeze、alert、turn_L/R、reverse|bite、lunge_short、struggle、hurt_L/R、death、tail_threat（可选）|wade、swim、swim_turn_L/R、bank_enter/exit|

每 clip 附：持续时间、loop、原地/根运动、参考速度m/s、stride_distance、四脚接触区间、事件时刻、允许状态/取消区间、骨mask、来源/生成版本、视觉验收状态。数值基于实际片段测量。循环首末姿态和速度要连续；不把每个步态设成一样时长。

免费动作缺失时 bpy 以周期phase生成基础步态：四肢相位表可编辑，支撑脚在地面形成后向相对运动，摆动脚抬起前移；胯胸响应各脚支撑；鳄和蜥的脊柱/尾部横向波随速度变化，豹强调肩胛与脊柱伸缩。使用参考视频观察校正，不仅让四条腿做相同正弦。脚趾、呼吸、看向最后加入。不得拿人形Mixamo自动重定向当四足完整方案。

普通移动使用原地循环，根运动只用于后期需要精确弧线的扑击/上岸动作，并且经Motor消费位移。首版突进用AttackProfile轨迹，动画根位移归零。攻击参考时间（提案）：bite_snap总0.50s，立即开始闭颌，逻辑阶段windup 0–0.04、active 0.04–0.14、recovery至0.50；lunge_bite总0.85s，active 0.15–0.30；豹pounce总1.10s，起跳0.25、接触查询0.35–0.65；蜥bite总0.55s，active 0.10–0.20。已有平衡值先映射，不在资产阶段暗改。

按下立刻启动闭颌，伤害仍以嘴碰到有效目标为准；“立即咬合”不等于按键立即远程扣伤害。攻击原始姿态若闭口，要提供可直接闭合的短张口/预备姿态或连贯snap设计，不能把长蓄力藏在clip开头。

## E. AnimationTree结构和过渡表

根 BlendTree：BaseStateMachine → Action全身覆盖或OneShot → 局部Hurt/Look/Jaw层 → Output。动作需要根位移或全身姿态时使用Action全身覆盖，不和另一个全身攻击状态同时驱动。BaseStateMachine包含 Ground、Wade、SurfaceSwim、Airborne、BankTransition、Dead；不同物种不支持的节点禁止进入。每个Ground子树内Idle/Move/Start/Stop/Turn，Move用BlendSpace1D按实际前进速度混合步行/快走/跑；Stalk使用独立低姿态子树或明确权重，不能混出半站姿。侧移clip存在才用BlendSpace2D，不制造鳄鱼侧滑步。

|切换|条件|初始混合时长|中断/相位|
|---|---|---|---|
|Idle→Start/Move|速度意向越阈值且可动|0.12s|Start可被硬直取消|
|Move↔Move其他步态|实际速度/步态区间|0.18s|统一脚接触phase，循环同步|
|Move→Stop→Idle|意向回零且实际减速|0.15s|以实际停止判定，不只松键|
|Idle↔Turn|速度低、朝向差越阈值|0.10s|角速度驱动，受阻减幅|
|Ground↔Wade|水深与支撑条件|0.25s|允许移动和普通咬合|
|Wade↔SurfaceSwim|浮力条件+滞回|0.30s|肢体收放，脚IK渐退|
|任意Alive→Bite|动作调度器已接受|0.03–0.06s|立即闭颌，恢复末尾才接下次|
|任意Alive→Hurt|已确认受击及硬直资格|0.06s|轻击局部，重击全身|
|任意→Dead|权威死亡|0.08s|禁止回活状态，重置例外|
|BankTransition→目标水陆态|轨迹结束且接触稳定|0.20s|受阻取消回安全模式|

混合时间不是逻辑无敌时间。活动区间和捕获约束始终以动作时间为准；交叉淡出中旧动画不能继续触发伤害。动画资源可共享，参数/playback状态实例独立；不能直接修改共享AnimationNode资源的运行值影响全体动物。AnimationPlayer只管理clip，激活树后不再用play与树抢控制。

参数接口规范名：actual_speed、signed_forward_speed、turn_rate、gait_phase、water_weight、submerge、slope_pitch/roll、look_yaw/pitch、action_kind/time、hurt_direction、alive。由驱动器映射实际 `parameters/...` 路径，启动校验缺路径/片段/骨mask并给出物种名。无clip时仅可回退到兼容基础姿态并报警，攻击没有有效动画时仍标视觉未完成。

动作叠层mask：看向只含颈/头，不能扭转root；Jaw只下颌/舌，不覆盖攻击自身颌轨；轻受击限目标侧胸/颈；抓住后头颈优先服从抓捕目标，抑制Look；Death关闭所有闲置层。呼吸不移动世界根。

## F. 玩家输入、惯性与镜头

新默认方向模式：WASD/左摇杆给相机水平投影方向，W前往镜头前方，S向后方转身移动；近距离倒退单独动作或legacy模式，不能同一S同时倒退又转身。鼠标/右摇杆只看向，静止转相机不转角色。移动键/摇杆触发之后角色渐进对准期望方向；大于90度误差先制动再转，禁止高速横向漂移。走动中自由观察默认不自动回中；回中独立按键。保留旧Mother模式供回归和MediaPipe。

新Intent含move_world:Vector3、look_delta:Vector2、attack_pressed/released、sprint、crouch、release、source、motion_paused；旧read_intent字段side/turn/forward和可选缺失用get默认。LegacyAdapter解释旧字段为身体相对转向/前进，不直接当相机坐标；MediaPipe肩部控制继续走既有网关与校准，禁止顺手更改肩中线算法。左摇杆、键盘、MediaPipe优先级沿用网关并显式记录，不能两路累加。

建议键鼠：WASD方向、鼠标观察、左键/Space咬、Shift快速移动、Ctrl低姿、右键松口、Tab实验场切物种（主场景不绑定）。手柄：左杆移动右杆观察；既有双扳机上升沿攻击保持，禁止默认改成单R2；肩键急转兼容，其他动作先通过InputMap可重绑。缺按钮时以实验面板提供，不抢占校准/重置/教学键。生存与短动作不要求所有硬件都新增姿势。

惯性：水平速度向目标速度按a*dt接近，减速使用独立b；角速度同样有加速度与上限。水中增加阻力与侧向速度阻尼，不能每帧把velocity旋转到朝向。碰墙使用求解后速度驱动动画和噪声。脚步循环playback_rate=实际速度/片段参考速度，先限制0.65–1.45，再换步态；近零切Idle而非无限慢放。

|物种|步行/快速m/s|陆地a / b m/s²|低速角速°/s|浮游快速m/s|
|---|---|---|---|---|
|鳄|0.7 / 2.4短冲|1.8 / 2.8|65|2.6|
|豹|1.5 / 6.5|6 / 8|140|1.4|
|蜥|0.6 / 2.8|4 / 6|170|0.8|

这些是实验场手感种子，不能作为野生动物极速。高速角速随速度降低；可用omega<=v/min_turn_radius，并在低速单独允许有限原地转向。冲刺加持续/恢复预算避免永续极速。急转是受空间检查的短动作，不能瞬间写yaw。

镜头沿现有CameraRig扩展：目标为稳定的躯干锚点，不跟随每帧头骨抖动；SpringArm或等效碰撞缩臂，忽略自己hurtbox/水体，避免钻入模型。默认第三人称自由视角；攻击背部近视角仅可选模式，接受动作事件并平滑进退，不锁定未发现敌人；失败/失焦/重置都恢复。

## G. 身体物理、空间与水陆

CharacterBody3D是脚本控制体，不自动获得质量惯性、重力和浮力；这些由Motor计算。第一版用水平主胶囊/几个凸形组成固定身体阻挡，骨骼Area只检测，不对骨架施加刚体反馈。物理代理覆盖躯干与头部关键体积，长尾通过额外扫掠与姿态限制处理；不能只一个小圆球让鳄头穿墙。

碰撞层按现有工程空位分配并生成矩阵，不硬编码“层1一定地形”。类别：World、ActorBody、Hurtbox、Water、Trigger、Corpse；Body与World/Body阻挡，Attack仅查询Hurtbox并另查World遮挡，Hurtbox不阻挡身体，Water/Trigger只检测，Corpse按预算阻挡World及可选Body。忽略自身所有RID，目标按actor_id合并多个hurtbox。

平移使用move_and_slide或已有统一扫掠服务，velocity是m/s不能再乘dt传给velocity。长身旋转用候选yaw的中间姿态扫掠/重叠验证；ShapeCast的直线投射不能证明旋转全过程无碰撞。按体长与角度细分，受阻只取安全角度，防止头尾穿墙。身体推进和交互拉拽都通过相同服务，任何global_position瞬移仅限明确reset/出生。

坡面用胸/盆/四脚探针估计支撑平面；根负责稳定运动与最大坡度，VisualRoot做有限pitch/roll，不因单脚悬空把全身甩翻。断崖放弃floor snap进入Airborne。台阶先默认受阻，之后明确step-up高度/头顶空间检测再支持；不要把max_slope调到接近90度修台阶。窄渠以最小转弯空间和身宽验收，不能缩小碰撞体伪装可通行。

水不是按颜色/区域名字猜。WaterVolume接口返回水面高度/法线、深度或底部采样结果。WaterProbe在胸、腹、盆采点得浸没率与支撑情况。GROUND→WADE：接触水且仍有脚支撑；WADE→SURFACE：浸没率>0.55且支撑不足连续0.15s；退出阈值<0.35并有稳定支撑0.20s，均为种子参数。进入/退出滞回分别设置；不能只碰一个Area边沿就跳状态。

浮游高度采用有阻尼的竖向弹簧或简化浮力，限制垂直速度，不每帧钉死y；采点决定有限俯仰。三种动物首版只地面涉水/水面游泳，AI倾向按现有水域许可决定，不能因实现了游泳就破坏既有禁区路径。

上岸：检测前方坡/落脚点、身体空间、允许坡度 → BankTransition → 受碰撞限制推进 → 连续支撑后Ground；失败恢复浮游、释放不可维持的抓捕，不能直接传送岸顶。拖拽时重量/水阻影响可达速度，不改变外观尺度。

## H. 攻击、咬住、拖拽与死亡

CombatResolver仍是唯一权威：READY→WINDUP→ACTIVE→RECOVERY。动作申请先查生命/硬直/介质/冷却；接受才分配ID。击中判断=有效时间窗+攻击扫掠触及hurtbox+攻击者自身朝向约束+World无遮挡+目标资格+去重。近端身体碰撞不能直接造成每帧伤害。若现有resolver只有一次impact，先在那个采样点替换命中候选，保持时序；连续窗口作为显式升级并验证旧测试。

嘴部代理从上一tick到本tick扫掠，转动路径插值多个姿态；瞬时新开启也检查初始重叠。查询Area时必须显式开启 collide_with_areas。命中排序取轨迹最近合法目标，首版一口单目标；同tick同时有效先收集再统一提交，使用稳定actor_id排序解决抢占，不让节点树顺序改变结果。head/chest/hip不同受击权重可调，首版不默认一击头部必死。目标receive_attack合同由桥保留。

两角色过程：Approach→Commit→Contact→Hold/Pin→Drag或Struggle→Release→Recover。Commit时只锁一次初始方向并限定之后转向速度；Contact前不吸附、不瞬移。只有真实命中且can_grab与体型比/介质/目标状态满足时，协调器原子分配interaction_id并占用双方；多攻击者抢同一目标只一人成功。

鳄：短咬可直接伤害/驱离；咬住小目标后头颈有限追随目标，躯干拖动；大目标默认咬中后放开，满足专用条件才进入双方挣扎。豹：扑击检测起跳空间、航迹碰撞和落点，途中受阻停止并落地；成功接触才压制，不能跨墙配对。蜥：短咬/逃离为主，被抓后挣扎不能自发移动根。

Coordinator不把猎物reparent到嘴上；通过目标抓取点与GrabSocket误差计算有限期望位移，交给双方Motor求解。每tick先预测双方运动，再受碰撞约束求解，次数有上限；墙阻/距离误差超过阈值持续超时即释放，禁止越拉越穿墙。失效、死亡、切介质不支持、reset、despawn、玩家松口、离场都走幂等release(reason)。短时忽略双方Body碰撞时记录例外，release恢复；恢复重叠先安全分离，不瞬间弹飞。

拖拽速度由基础速度、体型比与地面/水阻计算并设下限/上限；方向转弯检查双方包围体积。Struggle用时间/体力与少量输入强度，不要求疯狂连按；挣脱条件/不可捕获原因显示调试。配对动作按共同interaction_phase采样，可调夹持偏移只在合理小范围纠正，不能通过巨大骨缩放硬凑。

死亡翻滚作为最后的特殊动作：只鳄、已hold、目标尺寸合格、周围全身扫掠空间充足、水深/地面许可成立时开放；用视觉躯干滚转与受控约束，不让整个活动刚体系统高速自旋。伤害在标记点走resolver或专用权威伤害通道并共享去重。条件不足退回hold，不强行翻滚。

生命规则：首版集成保留现有泰加蜥结果和豹StealthHealth，不覆盖成统一HP。独立实验场可启用HealthComponent（hp/max_hp、damage、hurt、died），生产使用不同DamagePolicy适配器；母体已有accepted_hits诊断不能当真正HP。真实生命/幼体失败是扩展接口，不以本任务偷偷改变关卡胜败。死亡先完成权威事件，再death clip，最后可选有限ragdoll，既有director结果只发一次。

## I. 事件对接与AI边界

本表是适配目标，P00须确认真实符号与签名，不是声称当前代码全部存在。

|现有合同或知识库记录|新系统职责|禁止事项|
|---|---|---|
|InputGateway.read_intent()|LegacyIntentAdapter→统一意向|模型直接读摄像头/HID|
|Mother.advance/clear_motion/returning/begin_return|兼容门面调用Motor和已有返航|新旧移动同时写transform|
|CombatResolver.attack_resolved→GameLoop|命中候选升级后保留一次结果|动画方法轨道直接再次receive_attack|
|目标receive_attack(data)|桥保留attack_id/attacker_id/位置/strength/grade|把骨碰撞直接当最终伤害|
|NoiseEmitter.noise_emitted|实际位移/有效接触产生声源|仅按键就发脚步声|
|JaguarActor.guard_context/semantic_event|只读反馈既有AI状态|AnimationTree驱动Encounter决策|
|StealthHealth/jaguar_killed|延续原有效潜行次数/重接近规则|换模型顺便改两次命中规则|
|MotherReceiver.accepted_hit→mother_struck|动画/反馈消费确认结果|把诊断计数当死亡|
|enemy_exited_threat_zone/enemy_removed|只在现有退出/死亡证据成立后转发|开始逃跑就宣布胜利|
|Director/Integration返回完成链|根实际到达后报告一次|片段结束直接宣布通关|
|reset_requested/motion_interrupted|取消动作、交互、反馈与旧引用|T校准重置整个关卡|

新局部语义建议：locomotion_changed、attack_started、attack_contact、grab_started、grab_released、water_entered/exited、foot_contact、died。载荷含actor_id、generation、action/interaction_id、tick、位置、原因；attack_contact仅诊断/接触，attack_resolved才是权威结果，订阅者不得两者都当伤害/强触觉。新事件经AnimalEventBridge接现有运行时connect，不要求新增Autoload总线。

foot_contact带脚ID、surface、speed、impact；低预算可只发前后主要接地事件。噪声保留真实NoiseEvent字段world_position/radius/intensity/kind/emitter_id/timestamp，同一脚步不同时由旧位移发声和新接地发声；切换明确指定唯一生产者。Feedback复用现有纹理与优先级，hold/drag只发开始/更新低频权重/结束，不每帧重新播放；中断stop。现有触觉租约/keep-triggers规则保持。

AI将路径期望方向/速度写成同一AnimalIntent，再消费真实位置、到达/受阻结果。美洲豹继续使用已实现感知证据、听觉记忆、领地与搜索；动画可影响感知姿态采样点但不得暴露不可见猎物世界位置。伏击资格由既有感知/StealthHealth决定，碰到嘴是几何条件，不替代“未被确认、侧后、重新接近”等玩法条件。蜥蜴继续保持换入口、准备、放弃、确认退出语义。

## J. 程序化姿态与布娃娃

顺序：基础动画→姿态/脊柱修正→脚IK→头颈看向（抓捕时由交互覆盖）→受限尾部修正；准确顺序结合骨架依赖在实机验证。支持的Godot版本用SkeletonModifier3D机制，启动先检测具体API；不照stable最新文档盲目调用旧版本没有的方法。编辑器无IK节点时可实现小型两骨IK或离线烘焙，不自动升级引擎。

每脚：依据接触phase在接地时缓存world锚点，支撑期保持位置；摆动期释放锁，向前探地；最大伸长与膝/肘pole限制防翻折，根停下或地面丢失时重置。支撑点导致躯干高度修正有上限。尾部低频滞后+碰撞探测，设角度/角速度限制，禁闭环力回灌Motor。离屏/远距减采样，攻击和抓捕相关骨不能因LOD停更。

活动角色不做全身ragdoll。死亡后可启用少量胸、盆、头、四肢物理骨，设关节限位、自碰撞排除与初速度上限；物理体接管前关闭旧Body或明确互斥，避免双重阻挡。预算/稳定性不足直接停在death末帧也能完成玩法，但ragdoll标未完成。reset恢复动画、碰撞与所有骨姿态。

## K. 参数、验收与性能

AnimalProfile按Dimensions、LandMotion、WaterMotion、Turn、Animation、Combat、Interaction、Debug分组，Inspector有单位与范围。尺寸统一派生：body_radius、body_length、head_extent、navigation_clearance、camera_offset、feet_max_reach；攻击距离必须独立显式设计，不能随模型scale隐式变化。调大动物前检测窄渠通行/路径许可/抓取比例。使用baseline/heavy/agile等可回退预设；每次只改一个参数族。

最低功能验收：三物种能独立出生/重置；走停转无根动画漂移；墙角旋转不穿；坡面不翻；浅深水边缘不抖；咬击隔墙无效、多hurtbox只一次；攻击低帧跨窗仍一致；死亡/移除/松口解除约束；两个攻击者抢目标稳定；旧J09/J10/J11结果和输入中断仍满足合同。

视觉验收固定拍：侧面匀速10秒、45度起停、180度转向、坡面、入水上岸、正侧面咬合、拖拽转角。脚掌滑动、尾根扭裂、嘴碰到但无结果、没碰到却命中、游泳穿岸分别记录，不用增加滤波掩盖坐标错误。建议脚锁支撑漂移目标<足长10%，夹持误差<目标身长5%；超限先判断动作/权重/同步/碰撞责任，不直接增大命中球。

Windows实机目标暂设1080p/60fps但必须写GPU/CPU与角色数量。实验压力配置1玩家+1豹+4蜥；分开记录物理脚本、动画/IK、渲染与峰值，不能用headless耗时冒充GPU帧率。记录冷启动首次导入和热运行，避免首帧建资源卡顿。远距动画降频/LOD后仍保留权威物理与攻击。面数起步每主角20–50k三角、2K贴图、精细骨不超合理预算；这些是调优目标，不先破坏高质量资产满足数字。

## L. 资产来源与技术依据

检索日期2026-11-17；只核实网页所示信息，未下载验证文件/蒙皮/动画。详情见03_ASSETS_AND_SOURCES.md。顺序：当前已合法取得的GLB→免费准确物种→允许修改的近似动物→脚本生成的形体代理。真实感优先升级网格与基础步态，最后加复杂配对招式。
