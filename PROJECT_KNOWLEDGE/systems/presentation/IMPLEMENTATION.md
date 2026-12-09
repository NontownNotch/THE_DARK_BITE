# 镜头、模型与UI技术实现

## G02 守护副本

### 给设计者

五只幼体分别摆尾划水，头颈边游边轻摆，停住后还会转头打量。遇惊先短促缩身，随后保持沉低、收肢和卷尾。按 C 近看第一只，F7 切换受惊预演。最后被咬中的幼体会侧倒垂头。母鳄倒下时也会播完整个动作，两种倒下都保持末姿直到重开。

### 给 Agent

F1 界面开启且 M 菜单展开时，`PlaytestMenu` 显示两块 `Label3D`。母鳄标签挂在母体下，幼体群标签跟随实际位置的均值，文本从 `GuardLife.juvenile_group_health_text()` 读取共享生命。

`GuardLoop` 每物理帧给五只 `juvenile_water_visual.gd` 传递水面、水底和既有冻结状态。P04 基础姿势上叠加实际位移、偏航和独立头颈侧看，两节颈骨带动头骨位置。恐惧边沿推进独立脉冲，持续量控制缩颈、肘膝弯曲、尾卷和下沉。水线取骨盆到头的标定点，底面夹紧用模型最低点。F7 调用 `set_alarm_frozen`，C 进入近镜，再按回到先前镜头。失败事件携带致命接触对象。母体的死亡时钟由副本推进，复用 P06 Driver 与 P04 死亡片段，暂停 Motor 和水面校正。幼体 `play_death()` 捕获当前展示骨姿，停止游动与警戒动画，侧翻与下沉受水底约束。末姿保持到重载。窗口观感和真实敌人警报 UNVERIFIED。

O06 开场豹沿用 P09 的浮姿、划水与水咬片段。放大后的模型沿实际水面校正，校正量复用 `JaguarEncounterDisplay`，根据身体下缘浸水深度计算。陆地展示锚点、物理根和咬合判定保持原样。

P14.2c 开启 `use_mother_p13_pose` 可试用脚底支撑、胸盆贴地和尾部避障。依赖实图 P07 支撑权重，复用 `mother_p13_pose_settings` 原资源。Main 在攻击结算后采样显示骨，松开水面支撑或触发水花时退出相应修正，复位清锚点。

母鳄 P06 陆地转向以连续混合层叠加原转身片，水面用实际角速度一次混入左右弯身。方向切换使用带符号的渐变权重，取样相位跟随真实转速及水面移动。Motor 保持位姿所有权，AnimationTree 的攻击层保留优先级。轻转/重转的骨骼幅度、换向、释放和初始水线在 Main 通过定向验证。

Main 母鳄展示倍率由 Inspector 的 `mother_p06_visual_scale` 提供。混合旋转与显示尺度分开计算，足支撑可达范围与浮姿轴深跟随显示比例。骨架浮姿、Motor 和 Q 喷溅读取可见水面的世界高度，旧碰撞盒不随展示放大。静浮和双向转弯样本的头、背、尾均有部分蒙皮顶点露出。

P14.2b。Main 的 `use_mother_p06` 启用共享骨架、AnimationTree、P06 步态和同钟攻击。水面动作由原水域资格选择。Q 水花由原 SplashEscape 驱动同一骨架的胸、颈和尾。自动校验动画绑定和动作推进，实景水线和比例待人工。

主关卡幼体的展示比例由 `juvenile_visual.tscn` 根节点 Transform 提供。现为 2.25 倍等比缩放，脚底对齐由原锚点计算。51 项自动检查通过，画面比例和遮挡待验。

P14.1。Main 的 `use_juvenile_visuals` 控制 `juvenile_visual.tscn`。两只幼体复用 `juvenile_p04_v1.tres`，各自绑定骨骼和动画播放器。各展示节点的局部原点对齐旧网格底，原网格渲染层在关闭时恢复。动画只读 `OffspringWarning.visible`，R 重播 idle。演出实例无碰撞和信号接线，返航继续使用旧节点中点。Main 定点 45/45，画面与硬件待验。

激水花表现由 `SplashEscape` 的受理、释放及回姿相位驱动，回姿时长读取既有粒子寿命。主关卡动原模型子节点并原位复位，P13 用 SkeletonModifier3D 修改胸、颈、尾，在咬合姿态优先时让出骨骼。粒子和声音特效位于水线，噪声位置与干扰查询沿用原角色位置。Inspector 的 `SplashEscape.pose_settings` 是幅度入口，两处共用同一资源。

P13 死亡补修。物理模拟接管前缓存原骨骼缩放，展示 Modifier 在模拟器之后恢复缩放，保留物理骨的世界位置和方向。每个物理骨消费显式水位并按球形碰撞半径估算浸没率，复用 P07 的浮游占比、弹簧与阻尼。重置清除模拟、浮力和展示覆盖。

P13 坡道补修。鳄鱼普通前进和倒退复用 P06 的意向限速与步频规则。坡道入口统一面向坡顶。IK 只修正支撑脚，按接触窗口渐入渐出，混合步态只在两个片段共同支撑时锁脚。两骨求解沿当前动作的弯曲方向，摆动腿保留采样骨姿。

P13 入口为 `animal_terrain_pose_lab.tscn`。在同 tick 咬合结算后采样地形与脚接触相位，`TerrainPose` 以 SkeletonModifier3D 处理胸盆、双骨腿及尾部。攻击命中与贴嘴使用既有骨骼采样。Look 继续由 AnimationDriver 写入 AnimationTree，姿态场在双方接触期间关闭该层。死亡由三个限速 PhysicalBone3D 接管，角色碰撞与同伴核心同时撤出。Reset 停模拟、恢复碰撞与绑定姿态，再由 Motor 重摆。Inspector 入口为 `pose_settings`，下一阶段迁移独立处理。

P09 `swim_bite` 经 Blender MCP 烘焙，由 AnimationSet 接入动作预览和真实关卡。浮游时 AnimationTree 覆盖胸、前肢、上颈、头与颌，保留颈根、后腿和尾巴的基础泳姿。实际咬合帧的胸、前爪相对角色根前探约0.56和0.36m；口部仍在水面上。独立扑击的 AttackProfile 和 P07 的基础游泳继续复用原配置，完整观感待人工验收。

P09新起停与转向由Blender MCP重烘至AnimationSet。角位移按原地或行进转片每周期的角度累加相位，前向混合以同一平滑权重计算显示步幅和骨姿。步频纳入模型展示倍率。起步完整结束时续接走路相位零，换向快于地面直进时选择行进转片。咬击v2由原Resolver把命中映射至闭颌标记，地面全身加载并前探，其他介质用水上遮罩保留颈根及四肢。无新增物理位移或伤害入口。

当前P09豹展示倍率2.537653，长3.594655m。AnimationSet集中定义半长倍率与+0.38 rad抬颈角，Blender MCP由原骨架重烘四个v3水面动作。EncounterBite遮罩保留neck_01的水面姿态。静浮口部挂点高出实测水面0.082445m，水中实际咬击回归仍在水面上。下方等长数据是历史。

P09 关卡实例的展示倍率是母鳄局部 Z 可见包络的一半，除以 v3 豹参考姿势的 Blender Y 包络。实验场倍率约 2.537653。守护独立入口在母鳄初始姿态取样，开场接续入口复用开场取样。守护各生成槽位通过 `MainJaguarMotor.bind_display_length()` 共用该参考，当前两个入口的倍率都是 2.500786。展示根在陆地补偿足底，浮游按原浮力比校正显示水线。EncounterBite 使用原 bite 轨道和 RigMap 胸颈头颌遮罩，原 Resolver 前摇与命中后时序分别映射到咬合标记前后。35 项历史关卡检查涵盖水中闭颌和单次受击。

P09游泳v2由Blender MCP使用同一原骨架烘焙四片。原泳片陆地支撑与站立足朝向改为连续推水/回收和足部俯仰。实际平面速度和转弯速度折算到共用划水相位，直游和转向取同一相位，静浮使用独立放松姿态。AnimationSet一次切换关卡、动作实验与P07入口。830项动作及77项水陆回归通过，人工视觉待验。

2026-11-18 P09续批：当前`jaguar_native_review_v3`保留301骨/4网格，参考rest冻结误差1.89e-7局部单位；三条舌根转为颌子级、150个后喉顶点将颌权重交还已有主影响。足底参考来自实际远端权重网格最低5%顶点，嘴参考来自牙齿包络。当前RigMap38语义骨/9插槽，3443定向通过；口部/肩胯变形和Godot画面仍UNVERIFIED，v2静舌/pivot限制为历史。

`jaguar_p09_v1.tres`的native_clips为制作/运行唯一动作规格；39个别名仅引用28个原生规格（D表27+完整pounce）。walk/trot当前v2、run v3、stalk v2，其余v1；早期输出保留但不被选择。`author_jaguar_actions.py`对扑击从唯一AttackProfile读阶段，导出分段代理skin；`jaguar_action_poses.py`按原弯曲平面求解脚、控制脊柱/肩胛，所有幅度在Resource。明确不支持的3个潜水别名仅供旧图占位，不能请求/不列为缺失动画。

共享Loader支持显式source_path并实例化native规格；Graph/LocalPose按RigMap解析骨名，旧鳄路径与接口保持。`native_gait_support.gd`仅从真实速度推进烘焙脚相位，不写骨/根、不冒充P12地形IK。`jaguar_animation_lab.tscn`和P07 `animal_water_lab`的豹均消费新资源；P05基础Motor实验仍为形体代理，P06/P08为母体入口，不替换其资源，生产Jaguar/Main归P14。

最终788动作/扑击/AI与3443骨架检查通过；鳄40+29、感知43/搜索27/潜行41、水陆77通过，两个实验12帧exit0。首次死亡定格检查取样过早的失败保留，正常物理tick推进后通过。候选脚接触窗为解析支撑约定，仍需人工足底/滑步复核；静态截图不是完整循环视觉验收。日志`logs/agent_workflow/p09_continue`，四参数ID/公式均PROPOSED，正式UNKNOWN。

2026-11-18 P09.1 PARTIAL：`scenes/tests/jaguar_rig_preview.tscn` → `tools/animal_assets/jaguar_rig_preview.gd`，手动采样`jaguar/p09/jaguar_native_review_v2.glb`的唯一诊断时间轴。预览以report的pose/time_s为唯一映射，保留原骨姿补偿；不调用reset_bone_poses。`review_jaguar_native.py`仅通过Blender MCP制作独立场景，保留原文件和其他Blender场景，active_scene导出、单场景制作源归档、拒覆盖输出。v1误导出多Scene失败归档，v2为1scene/1skin/301joint/4mesh。

`jaguar_native_review_v2.rig.tres`含38语义骨及9被动插槽参考；原链为3 Spine+Chest、3 Neck、11 Tail，不为凑5脊柱强行重绑。口部由JawEnd/Nose骨标记估算，脚参考是骨pivot，贴合/足底仍UNVERIFIED；没有hurtbox尺寸或活动碰撞。3439检查验证导入骨姿、层级、诊断采样及已保存RigMap；14,958顶点的四网格源权重最多4影响，重导入有限值通过。45°颌极限皮肤及静止舌需修核；人工Godot/硬件未验。

未接入路径：P09后续需制作27动作、共享Motor/AnimationDriver/Tree/AttackProfile及语义反馈全部同步、真实AI请求/受阻到达与扑击验收；当前原asset_preview保留原复合片段，不伪造新动作别名，P06/P07/P08仍使用既有资源。生产Main/JaguarActor替换为P14，既有Encounter/Perception/Territory/Search/StealthHealth和事件接口没有改动。原始来源元数据及SHA256在report保留；未下载依赖/素材或新增正式数值批准。

2026-11-18用户确认P08完成（覆盖P08/.1–.4）。后续攻击及其他动作动画更新，须在同一任务同步当前边界内全部已接入消费者：资源/AnimationSet/Tree映射、预览和实际执行入口，以及有关动作时钟、Motor轨迹、命中窗口、取消/重置、过渡和语义反馈；不得只更新预览或保留硬编码旧片段/旧时序。攻击沿用P06更新动作与统一档位，其他动作同样及时同步。每次以最新已选用资源和配套元数据做定向验证并交接；未接入或人控场景路径明确归属待同步任务，不能擅自覆盖Main/提前迁移。执行合同见docs/TDB_ANIMAL_SYSTEM_PLAN/01_AGENT_CONTRACT.md第14条。此次仅记录任务级确认/后续规则，无新增画面/设备实测，旧记录保留。

2026-11-18 P07.2：真实水陆实验场的母体使用P06 AnimationTree和AdaptiveGait。AnimationContext优先读取WaterProbe最终状态，Bank片段以物理上岸时钟采样。浸没率、物理水面和支撑权重进入动画及足IK。游泳不采陆地脚支撑，复用原根位移由Motor提供。P06 SIM入口仍可独立使用。豹/蜥代理与母体骨架自动验证通过，画面UNVERIFIED。

2026-11-18 P06范围收口：animation_lab移除Dive/Wade/Airborne/Bank面板及C/E潜浮绑定，实例能力副本移除dive；animation_context忽略旧dive/surface意向，并把直接Dive SIM请求退回当前Ground/SurfaceSwim。Driver.request拒绝dive_enter/dive_loop/surface（含force），防动作端口绕过。历史Tree/素材与Bank兼容接口保留，不新增水流/流速。数值/资源默认值不变；37项局部/禁潜检查及40项动作回归通过，import和12帧退出0。证书/编辑器设置写入告警保留；新面板画面/实体硬件UNVERIFIED。下方为原交付历史。

2026-11-18最终用户确认：P06及P06.1/P06.2全部已交付内容COMPLETE / USER_CONFIRMED，下方新画面待验说明为确认前历史。沿用128项检查/import/12帧结果，本次只登记验收，不新增GPU/硬件实测或真实水体/抓捕功能声明；不更改代码、参数或继续下一编号。累计记录见docs/TDB_ANIMAL_SYSTEM_PLAN/TASK_HISTORY.md的p06-complete。

## P06.2 局部控制与SIM过渡（2026-11-18）

`animation_context.gd`保存实例crouch/look/jaw、hurt_direction和Dive/Bank阶段；Driver.prepare消费规范化意向，sample独占Tree参数写入。`local_pose_graph.gd`建图时生成实例AnimationLibrary控制pose，用父骨全局rest逆矩阵转换轴向，不写共享节点/资源。look_delta在实验中解释为归一化姿态请求，jaw_open钳制0..1；硬件/生产网关不改。

Ground/Low Idle/Move分别静止采样crawl0与连续gait_phase。Hurt/HurtRight用hurt_L/R并过滤胸颈及对应scapula；Look仅写neck_01（头继承），Jaw仅写jaw，当前母体无tongue骨。动作及其淡出、局部伤、死亡时关闭闲置Look/Jaw；有效state.interaction_peer抑制两层，仅接口fixture，不创建抓捕玩法。

Dive Enter/Loop/Surface及Bank Enter/Exit按物理采样阶段钟推进，时长复用AnimationSet；只在边沿start/travel。simulate_bank(to_water)选目标，cancel_bank恢复原SIM态，重伤/释放也取消Bank。surface_fraction供AdaptiveGait平滑展示摆放，不写根或真实Locomotion权威，不算P07水岸验证。

Loader深复制兼容集；缺必需别名/元数据/文件插入实例rest动画，保留missing列表/报警，Driver拒绝missing动作。缺mask/path或兼容基础元数据时不可用；新嵌套playback/局部路径加入启动校验。豹/蜥资产归P09/P10，当前不声称其完整映射完成。

34新增+40动作+29蓄力/嘴尖+25姿态通过，最终import/12帧0；新画面待人工，旧P06.1已用户确认。准确命令/失败/范围见`logs/agent_workflow/p06_remaining/summary.json`。

## P03.4 实际Tripo内腔提取、拟合和绑定（2026-11-17）

社区Blender MCP execute/look实际连接；先备份原未保存场景，新增独立Scene制作。两份用户GLB各约50万三角/无skin；BVH截面/内向可见面与组织色保留真实口内组织，再扩展相邻牙齿、去零散岛。提取母174820/幼123239三角，保留原逐角UV与PBR图，不使用整个生成头覆盖扫描身体。原始尺寸未知，按各自v4真实切口米制截面拟合弧形上腭和口底。

tripo_fit.json是离线唯一配置；tripo_cavity_extract.py与tripo_cavity_fit.py不新增依赖。0.35–0.65源高度分数smoothstep形成head/jaw混合，45°检查姿态逆解混合矩阵回闭口bind，原体表顶点/UV与骨长/scale保留。母体复制皮肤材质roughness0→.65、specular .25、白色tint降低反光，原v4不改。新blend保留5控制骨约束；GLB限活动Scene/所选body+oral+rig，闭口39deform骨、无clip；RigMap沿用同rest的39骨/8插槽/4区域。

当前*_tripo_v2输出；首次导出未限定active_scene混入Cube及其他Scene，语义失败，核hash后归档logs/p03_tripo_fit/failed-multiscene，修正后只1Scene。原候选/v4hash不变；脚本已有输出拒覆盖，后续需另立版本。实际GLB权重及authoring0/25/45°混合LBS、眼区/上颚、双前爪矩阵检查通过；Godot映射/12帧exit0。导入/Blender批次只保留日志完成标记，进程退出码未捕获；MCP无OS退出码，不能写成0。详细命令/捕获范围见logs/agent_workflow/p03_tripo_fit/summary.json。

3离线ID/1公式均PROPOSED/正式UNKNOWN，技术VERIFIED不代表美术批准；定向validate7静态/批准告警0错误。口缘色差/牙齿形状/扫描残留仍需用户视觉验收；性能/GPU/硬件/Python3.11未测。缺receipt，实际Tripo版本/费用UNKNOWN；没有本轮生成付费。旧工具包和下方记录为准备阶段历史，不再代表当前模型未取得。

## P03.3 Tripo资料包与回接工具（2026-11-17）

v4口腔真实感被用户否定，仍保留其骨架/皮肤技术证据。tools/animal_assets/tripo_kit包含START_HERE、母幼独立AI参考、英文备用提示词、源提示原文、receipt模板、v4哈希manifest和两份Blender脚本。未调用Tripo/付费API，无新插件或依赖；Tripo Studio免费H2.5费用/下载约束来自当日官方文档，实际账号/UI未验证。

prepare_workspace.py核对v4.blend hash后另存45°拟合副本，隐藏旧程序口腔，候选只导入未绑定集合。finalize_parts.py要求人工明确命名TRIPO_HEAD_*/TRIPO_JAW_*；对每部件应用(当前骨pose×rest逆)的逆变换，将张口工作坐标回到bind空间，再赋head/jaw单骨权重并闭口，保留原体表/39变形骨。旧口腔与整颗候选头不导出，另存新GLB/blend/RigMap/报告/preview配置；拒绝覆盖已有交付，拒绝未命名、未应用修改器或预先绑骨的候选。

rig_preview新增可选--rig-config路径参数，未提供时仍读原landmarks，默认展示和游戏参数不变。incoming及工具包用.gdignore隔离原始数据；实际试用通过前不修改landmarks或Main。合成夹具验证源hash不变、逆姿态还原误差<1e-5m、导出39骨/3网格；缺件拒绝输出；Godot导入/参数分支映射/默认12帧通过。真实Tripo资产、拟合视觉及性能仍UNVERIFIED。完整命令/退出码logs/agent_workflow/p03_tripo/summary.json。

## P03.2前爪修复与口腔建模历史（2026-11-17）

旧按z单轴分区实际将幼体2663个前爪顶点刷成head/jaw；有权重仍会钉住爪尖。rig_weights改为头部前向/高度/横向区域+明确手部末端盒，并分别修正母幼头/躯干中心及前肢骨坐标。逐顶点导出检查手骨权重1，32401L/35960R幼体顶点的抬肢位置匹配真实手骨矩阵（误差<3.8e-8m）；母体前爪<1.23e-7m，非仅归一化通过。

mouth_geometry用已安装Blender BMesh bisect/split处理派生扫描皮肤，边界相同位置的重复顶点按邻接面中心符号选择上/下颌。切缝轮廓生成原创建模内壁、牙龈、束缚舌和牙齿（母53/幼45网格），分别head/jaw刚性绑定，不新增骨或动作；25°张口上颚口腔位移误差0，下颚内壁确实运动，前端三角跨头颌检查0。凸截面与内壁是简化实现，原扫描口缘粗糙/薄片仍需视觉确认。

制作入口rig_caiman调用rig_weights/mouth_geometry并把全部工具hash纳入指纹，配置默认*_rig_v4；v1与原文件不改，本轮v2按hash归档logs。39变形/5控制骨与RigMap接口保持，8插槽/4区域由Godot真实rest生成；无活动刚体/Area/伤害/AI/硬件接线。F6预览新增45°张口及V近景；rig_review检查导出皮肤与真实抬肢，rig_mouth_review出18张口部近景，另48张全身三视图。

最终Godot导入/映射/12帧与工具重跑均0；10个几何ID/2公式记录运算、单位、历史、来源，设计PROPOSED/正式UNKNOWN；技术VERIFIED只覆盖明确隔离检查，validate0错误22告警。v2空母体末端盒与近轴静止顶点断言误判的失败记录保留，未改为通过；修正依据扫描截面和逐点手骨矩阵。当前P03技术完成/WAITING_USER_VISUAL，Python3.11、性能/硬件/Godot实际画面UNVERIFIED，证据logs/agent_workflow/p03_2/summary.json；未执行P04。

## P03.1初步rig历史（2026-11-17，以下为修复前）

母幼v3静态源独立生成39变形骨/5制作控制骨，逐资产landmarks.json与原/派生hash锁定，没有再套真实体长。tools/animal_assets/rig_caiman.py保持原档，blend放rig_sources/.gdignore下；选中导出副本先烘焙静置约束，GLB无控制骨和动作。每顶点最多4权重，初步区域修正排除异侧肢体并分头颌/尾部；这是初始绑定，不是精细权重已完成。

AnimalRigMap新增socket_bones、hurtbox_bones/offsets/sizes_m，旧bones/socket_offsets接口不变，空默认不改变旧调用。偏移为骨局部米制；两份新.rig.tres通过Godot真实rest反算8插槽/4受击区域（头区暂复用颈包络）。只存被动数据，不创建活动刚体或命中查询，不接AnimalProfile/生产流程。独立caiman_rig_preview.tscn负责人工姿态检视，参数在对应.tres Inspector可见，来源/再生成从landmarks单向生成，不手调两处。

导出权重实读、39骨映射/单位骨scale/8插槽/头颈胸盆4区域重建、12帧启动和重复构建hash复用均通过；48张CPU图已生成。首轮解除父级丢标定变换导致全头颌权重，判无效并仅将本轮hash匹配产物归档；修正为应用world矩阵到网格后绑定。张口方向修正前图保留；最终张口仍FAIL（封口表面块状牵拉/无可信口腔），P03整体PARTIAL。其余极限姿态/脚向/比例/年龄由用户Godot验收；设备/性能/Python3.11 UNVERIFIED。下一批仍P03.2修拓扑/权重，未开始P04。六个几何ID为PROPOSED/PARTIAL，参数工具0错误/12告警；完整证据logs/agent_workflow/p03/summary.json。

## P02.3技术交付/人工待验增量（2026-11-17）

幼体原GLB151628944 bytes、4791776三角/无skin骨clip、4K图已接收；原文件哈希不变。scan_cleanup在派生副本分离1785934底板三角，保留3005842三角/UV/材质，不做减面；脚缘和扫描残留人工待验。prepared目录四个v3.tscn单位根场景：静态母/幼使用v3 GLB，豹/蜥直接引用原GLB并施加calibration矩阵，保留原skin/clip/材质。全体源/工具/配置/输出哈希记录provenance，重跑相同输入只复用、改过的输出拒绝覆盖。

源数据包络算法改为可见网格：旧豹2m立方体统计含Blender隐藏Icosphere，已作废，不再用于尺寸。第一次native GLB重导出改变豹静置姿态，视觉QA判失败；最终原GLB包装路线已CPU三视图复核。首两批本轮生成副本先核哈希后归档logs/superseded，不移动用户原文件。bake_actions支持已有原片段单独重采样；蜥idle30fps单clip、采样矩阵最大误差约1.81e-5通过，不是缺失动作制作。

F6 animal_asset_preview：TAB母/豹/蜥/幼，M母幼同屏，1/2/3三视图，A循环原clip、R停；双方向1m杆，母幼Z错开避免侧面遮挡。Godot四模型骨/clip/纹理/单位根/配对最终0通过；配对12帧0。首次检查早于导入结束的UID警告、材质类型推断解析失败等原日志保留，不把exit0当语义通过。证书/editor_settings/Blender缓存环境错误仍有。

P02当前TECHNICAL_COMPLETE/WAITING_VISUAL：自动结果不代表用户画面、肩高/鼻尾解剖标记、脚缘、极限姿态、硬件或性能通过；Python3.11未安装。新标定只是地图实验显示提案，未改生产/Main/逻辑盒/注册表/P01 RigMap。完整证据与文件见logs/agent_workflow/p02_3/summary.json；不自动P03。

## P02.2文件接收/导入增量（2026-11-17，覆盖旧资产缺失/选用状态）

用户新鳄原ZIP为嵌套OBJ/MTL/PNG，`tools/animal_assets/import_obj_archive.py`只读原档/校验提取、防越界/拒覆盖，派生`assets/models/animals/black_caiman/derived/black_caiman_nhmw.glb`。200000三角/无skin骨clip/1个有效材质与2048贴图；源单位轴向未标定，P03需建rig。原用户豹`assets/models/animals/jaguar/jaguar.glb`25878三角/1skin/301 joints/1个14.666667s复合命名片段；Godot301骨/1clip，实际动作语义待P09核验。蜥由用户正式选用，原路径/哈希/95骨3clip保留，内部tuatara不再阻碍选用；不代表完整动作或变形通过，生产仍禁播。

独立预览TAB含旧鳄/蜥/新鳄/豹；CPU AABB配置只帮助相机自动取景，不改变模型/碰撞或批准真实尺寸。Godot import/四模型骨片段实例检查/12帧均0；Blender最终转换/审计0，原始文件哈希保持。初次懒加载图像误判及第一次错误路径假设均保留，第二次请求像素后通过；证书/editor_settings/Blender扩展缓存环境错误仍有。Python3.11/视觉/前向/权重/性能UNVERIFIED，未迁移生产或运行参数。

用户否定NHMW为幼体，允许其他鳄类幼体；3个免费候选见ASSET_MANIFEST顶部，均未取得，不生成假幼体。P02整体仍PARTIAL，未执行P03/P09/P10/P14。精确文件/命令/退出码见logs/agent_workflow/p02_2/summary.json，历史结论保留在下方。

## P02.1 资产审计与独立离线工具增量（2026-11-17）

P02整体PARTIAL/BLOCKED。`tools/animal_assets/pipeline.py`+pipeline.json在Blender5.3读取原GLB并审计/暂存原rig导出，拒绝覆盖已有派生文件；支持单clip筛选，尚无rig生成/动作重烘/批准米制归一化。清单与署名见`docs/TDB_ANIMAL_SYSTEM_PLAN/ASSET_MANIFEST.md/.json`、ATTRIBUTION.md；原文件哈希未变。鳄2116三角/0skin/0骨/0clip；蜥6786三角/1skin/95骨/3clip，权重统计0未权重/0超过4影响；不证明颌/左右肢变形或蜥物种正确。

独立`scenes/tests/animal_asset_preview.tscn`提供一米白杆、TAB切鳄蜥、1/2/3正侧俯；根scale=1，子展示使用既有.4/.002和180°作为未批准校准预览，不修改Main或逻辑碰撞。Godot4.7.2 import/真实原GLB骨片段检查/12帧均退出0；Blender完整暂存保留3clip，单idle导出最终1clip。初次解析及clip过滤失败保留本地日志。视觉/标定/截图/极限姿态、Python3.11及暂存GLB的Godot导入UNVERIFIED。

候选网页403，豹文件仍缺，蜥内部tuatara不能批准为泰加蜥，鳄需要P03绑定；未取得新资产。P01实验RigMap/AnimationSet未填未知映射，生产仍禁播。详见STATUS及logs/agent_workflow/p02/summary.json；不把工具/代理降级标成最终资产完成，不自动执行P03。
## 用户人工验收更新（2026-11-17）

当前占位版本的**视觉汇总项 USER_CONFIRMED**：用户明确回复“我已确认这两项”，对应此前视觉/硬件清单。Agent未进行画面复测；完整敌人/潜行路线、性能及未来新模型/动画未单独确认。下方审计时视觉UNVERIFIED为历史证据边界，当前汇总状态以此段为准。硬件确认详见feedback/IMPLEMENTATION顶部；统一记录见动物系统STATUS/BASELINE。

## P00当前资产审计（2026-11-17，覆盖下方历史缺口）

用户确认现有模型全部为占位资产，不能视为最终动物资产。两份GLB字节元数据均含CC-BY-4.0、作者/来源（鳄ograndiosolil，蜥Froggreen）；外站授权链未在线核验。鳄无skin/骨/clip；蜥1skin、95骨、3clip，AnimalVisual仍禁播；豹仅程序球体/鼻子。无生产AnimalProfile/RigMap/AnimationTree。

Blender已安装并实测：`C:/Program Files/Blender Foundation/Blender 5.3/blender.exe`，5.3.0、hash02f0899d78e3。CPU求值保留导入逆绑定补偿，按Main现有scale/yaw/offset转换：鳄静态XYZ包络约1.36172×.87771×7.18931；蜥导入默认姿态约.91650×.59777×2.49403。蜥ATAC/WALK.002/idle分别采40/41/40个时间点，包络约1.02885×.84371×2.81436、1.14611×.61069×2.50874、.86158×.64331×2.50253；是帧采样并集，不是连续时间严格最大值或视觉验收。旧raw mesh AABB忽略蒙皮，异常巨大值作废，不据此改scale。

证据：`docs/TDB_ANIMAL_SYSTEM_PLAN/BASELINE.md`、`logs/agent_workflow/p00_2/assets-measured.json`及最终命令日志；Blender最终退出0，鳄包络与Godot静态测量吻合。无游戏/资产/参数或批准变更。P00仅审计完成；视觉/完整玩法/硬件UNVERIFIED。后续P02（前置P00/P01）负责新资产筛选、每物种最多3候选、许可/骨/动作/尺度清单与署名；P03/P04负责鳄骨架/动画。本轮未执行这些后续任务。

- Document ID: PK-M15-16-IMPLEMENTATION
- 标题：镜头、模型与UI技术实现
- 文档版本：1.0
- 设计状态：UNKNOWN
- 实现状态：IMPLEMENTED
- 权威状态：当前用户明确原则/源码事实/历史提案分列；不以实现代批准
- 证据来源：camera_rig.gd:86/99/264；animal_visual.gd:33/47；ui三脚本；GLB JSON
- 最后验证的 Git commit：296df9b2b67526bdf9a038cf0c8d9099790445b5
- 最后验证日期：2026-11-15（Asia/Hong_Kong）
- 相关模块：M15-16
- 状态对象：本系统当前原型的功能代码范围；三类文档一致，不以未验收代替代码缺口
- 验证状态：无显示启动；视觉/镜头体感/真实预览UNVERIFIED

CameraRig普通Node3D读取Mother、区域与camera_look_requested；_ready将MainCamera重挂至SpringArm3D。跟随、惯性、区域构图、碰撞缩臂与视域包络在现有脚本。相机不读敌人位置、不改变感知证据。

`CameraRig.close_framing_zones` 定义使用贴近构图和身体裁切的区域。`main_guard.tscn` 使用空列表。`level_view()` 将配置交给开场接续入口，`blend_level_view()` 随守护区域启用该配置，回到开场时恢复开场配置。守护 B、G 区平时进入默认分支，自主返回时进入常规返回分支。

`opening_controls.tscn` 和完整开场均从 `CameraRig` 继承常规跟随臂长、基础俯角和母体取景下沿。开场沿用本地岸体碰撞层。`opening_escort.gd` 在护送期间增加目标臂长，交接后恢复常规跟随。

开场和独立守护将 `GuardMotherActions.is_biting()` 与头部包络参考点绑定给 `CameraRig.bind_attack_view()`。镜头沿用现有弹簧臂、球扫和视域限制，跟随母鳄局部头后位置。咬击视场角随近景权重与原镜头视场角插值，观察角按当前投影限幅。有效咬击逐帧刷新停留计时，动作结束后开始倒计时。遮挡、切换镜头或重置会清空停留。开场咬击镜头渐入时，接触取景的侧偏同步收回。

Adapter输出规范yaw/pitch观察；pitch须约30°/s、0.18s、12°同向确认，15°/s停止；键盘箭头无此确认。CameraRig两轴独立等待1.8s再回中，100ms无新输入走失效处理；画面俯仰另有显示平滑/限速，游戏视域不是生物学实测。

AnimalVisual为@tool Node3D，导出model_scene/scale/height/yaw/tint，展示独立于Mother/Enemy碰撞。鳄GLB3节点无skin/动画；蜥蜴110节点/1skin/3动画，但脚本禁用AnimationPlayer。没有生产AnimationTree/动作状态绑定。

`DebugOverlay` 的 `visibility_changed` 同步驱动开场读数、`ObjectiveUI` 和守护试玩菜单。接续守护绑定开场的开关。完整开场字幕与 Main 的 `intro`、`learn` 提示均在底部居中，字号 30 像素，距底边 80 像素，长行向上换行。Main 的非教学目标可用 F1 在底部查看。独立 `PosePreview` 图层在 F1 开启且 V 预览启用时用 `HTTPRequest` 拉取 `127.0.0.1:5056/preview.jpg`，再将衍生 JPEG 解码为纹理。F1 隐藏时取消请求并清除画面，保留 V 的开关状态。

`subtitle_button_icons.gd` 在开场字幕中把 DualSense 组合键排成行内图标。完整开场的快转用 L1、R1，攻击用 L2、R2，Main 操作教学的威慑用 L2、R2。四张 SVG 取自 AL2009man 的 Gamepad Prompt Asset Pack 1.2.0 `Shared` 目录，原样放入 `assets/textures/ui/dualsense/` 并附 MIT 许可。每组仅在两个图标都已导入时显示，缺图时整组回退到按键文字。[原始发布](https://github.com/AL2009man/Gamepad-Prompt-Asset-Pack/releases/tag/1.2.0) · [随附许可](../../../assets/textures/ui/dualsense/LICENSE.txt)

HapticLab的运行时UI在独立场景，详见feedback；无正式Outcome画面。F3/F4/开发快捷可改变调试状态，测试时须说明使用情况。

Main 泰加蜥与幼体采用相近的展示体长。Main 的 `tegu_p10_visual_scale` 在 P10 骨架和步态初始化前应用，量尺以实际蒙皮后的可见尺寸为准。
