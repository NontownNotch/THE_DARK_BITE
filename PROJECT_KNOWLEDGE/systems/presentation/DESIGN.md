# 镜头、动物展示与界面

## 给设计者 · 守护副本

镜头跟随母鳄，方向键可以看四周。守护副本的 B、G 区沿用常规跟随构图，遇障碍仍会缩臂。按 M 看场上有哪些动物和目前的情境。母鳄和幼体群上方会同时显示血量，幼体群共用一条，随着五只幼体移动。重开回到母鳄的起点视角。

咬击时，开场和守护的跟随镜头平滑移到母鳄头后上方，沿她的朝向低角度看出去。机位留出靠前的背部，较宽的视野带入两侧环境。收招后镜头在近处停留片刻，再拉回。树根或洞顶阻挡近头取景时，镜头回到常规跟随。
五只幼体头部露出水面，腹部、四肢和尾巴浸在水里。前游时尾波从尾根传到尾尖，四肢交替拨水，头和颈也会轻摆。停下会转头打量，转向时吻部和身体一同弯转。受惊先急缩，随后保持身子沉低、四肢收拢、尾巴弯曲。按 C 近看第一只，再按 C 回到原镜头。F7 切换受惊。致命一击后镜头切到受击个体，死亡动作从正常速度渐慢。母鳄倒下留在原处，被咬的幼体侧倒、垂头、停止划水，其他幼体仍活着。带 CRT 横向扫描线和细颗粒的全屏橙色随死亡动作加深，停在末姿时保持半透明。特写全程无字幕，末姿停留数秒后自动回主菜单，当前停留 3 秒。按 R 可中断特写并从纯黑重播片头。

遇险时，即使隔着石岸也能看到画面内幼体各自的橙色外轮廓。描边带 CRT 扫描线和细颗粒，亮线外有一圈较暗的余光。画面外的幼体在对应的左右边缘亮起小范围橙色光晕，同侧共用一处。光晕像母体血条一样带 CRT 扫描线和细颗粒，完整淡入和淡出各用 1 秒。幼体回到画面时恢复轮廓，对应光晕淡出。危险解除时光晕也会淡出。试玩菜单用文字区分弱警报、强警报和轻柔团聚。

## 给 Agent · 守护副本

沿用 Main 的相机、灯光与骨架展示倍率。调试菜单在调试构建中挂载。已验证跟随相机接线、菜单键和副本骨架驱动的倍率。窗口观感 UNVERIFIED。
G02 的 `juvenile_water_visual.tscn` 复用 P04 骨骼和两段基础动画。实际平移与偏航驱动水中骨姿，头颈在直游、静浮和转向时各有叠加。恐惧区分起始惊缩和持续防御，模型读取 GuardMap 水面与水底。独立守护与完整开场由 `GuardLoop` 在致命接触时启动 `GuardDeathView`。特写按实际模型尺寸取景，侧面受挡时尝试另一侧和高机位。局部时钟推进母体原 P04 死亡片段或幼体的侧倒。F7 通过既有冻结入口复现恐惧，C 切换幼体观察镜头。参见[守护试玩](../../../docs/guard_loop/PLAYTEST.md)。

G03 的轮廓逐只跟随实际骨骼模型，隔离各自深度。警报选中的幼体离开相机视锥后停止轮廓遮罩渲染，按相机右轴判定光晕方向。正后方等无左右偏移的位置两侧均亮。危险解除或本局失败时关闭轮廓，光晕在独立画布层上淡出。F7 的单独动作预演保留。

## O09 开场逐镜排演

白木推镜稍近，警报描边标出求救的幼体。Enter 略过推镜会切回母鳄身后，方向键可以观察，蜥仍照原节奏接近。避难湾略过回望时仍到路口后交还跟随。浅水反扑与两次咬合保留跟随的转向，镜头侧移让双方轮廓错开，近岸缩回。蜥用原受击片段演满撤退前的停顿，豹被水花扫中后压低头再回望。逐镜替换时机与候选短动作见[灰盒排演](../../../docs/opening/DESIGN.md#o09-灰盒排演与素材替换)。

## O07 避难湾回望

母鳄和幼体到达避难湾后，镜头缓慢拉开并回望。豹正在回程洞外向前游，洞口也在画面里。母鳄在回望期间自行游到绕后路口，她停稳后镜头才拉回。Enter 可以略过剩余演出，仍等到路口到位时才切回。每轮只播放一次。[避难湾试玩](../../../docs/opening/PLAYTEST.md#o07-绕后与活体退场)

镜头回到母鳄身后时，画面暂停并渐暗，显示「左右移动身体以向左右旋转」。教学解除后，画面恢复亮度并短暂显示「从隐蔽道路接近并攻击敌对生物」。若伏击提前命中，字幕开始淡出。

豹真正咬到母鳄时，她按来袭方向缩身，提示「母鳄被咬中」。母鳄同时出招也会缩身，咬合仍按原节奏完成。

美洲豹抵达上游出口并离场时，短暂显示「沿水道继续前进进入地图」。接续守护时清除开场字幕。

## P 系列设计｜让动物的姿势讲清状态

- **模型和比例（P00、P02、P03、P04）**。体型优先适配关卡通道和同屏比例。母鳄与幼体各有模型、骨骼和口腔，幼体保留自己的吻部、四肢和头身比例。母鳄有慢走、转身、划水、攻击和受击等片段；幼体用独立的待机和警觉动作。P04 动画预览已获用户确认，主关卡同屏比例和遮挡仍待复核。
- **物种动作（P06、P09、P10、P14）**。母鳄轻转时小幅弯身，转得快时弯幅加大；静浮保留背尾摆放，主要抬吻端对齐水线。美洲豹在走、快走、跑和低身潜行之间切换，水中抬头划水。泰加蜥水面转弯时两侧划幅不同，先抬头警戒再短扑。主关卡可对比泰加蜥与幼体近似的头尾长度。
- **地形和死亡（P13、P14）**。着地的脚尽量稳在支撑处，抬起来的脚保留原来的步态。胸与骨盆随坡轻微倾斜，入水或离地时渐退足部调整。启用组合表现时，豹和蜥在死亡动作末尾过渡到有限的自然下垂，水中可随浮力晃动。激水花时观察蓄势、压水和回姿三个阶段。
- **镜头下怎样复核（P15）**。固定侧面观察直行、起停和转身，比较脚滑、尾根变形和水线；近拍闭颌、贴嘴、松口。已有坡面、水面及死亡重置实录可对照，逐镜头观感仍待验。
- **独立浅湾跟随（O02）**。开场常规跟随与守护副本共用取景，从母鳄身后看湾面，随移动和急转渐追朝向，岸边缩短镜头距离。F4 可切换俯视定位。浅湾操作与完整开场隐藏场景内的地点文字和回程洞菱形，教学文字显示在屏幕界面。
- **浅水甩水与护送（O06）**。豹偏头避开水花，随后回看甩水点。水面追赶时抬头划水，爪子留在水线下。五只幼体先后出发，在前方松散领路，进湾时逐只放慢并停稳。跟随镜头在护送时拉宽，交接照料后恢复平时的距离。
- **白木救援（O04）**。首镜沿用普通跟随。母鳄和四只幼体同在豹岸浅滩。蜥在推镜途中出场，水中接近时与掉队幼体同框，幼体描边提示警报，F1 界面开启时也显示右上角字母。切回母鳄后渐暗暂停，显示「低头以前进」。母鳄停在蜥前时以同样方式暂停，显示「按下 L2 + R2 以攻击」。对应输入收起字幕并淡出暗层。命中时幼体起游，母鳄收招后留在原地。镜头继续跟随母鳄，蜥退开且幼体归队后，用居中的「（身后的幼体群发出警报）」占位。母鳄、幼体和蜥使用 Main 的模型与材质。
- **教学暂停时的界面（O04）**。母鳄、幼体和游玩镜头保持静止，画面底部居中显示 30 像素教学字幕。快转和攻击字幕使用 L1 + R1、L2 + R2 的行内按键图标。F1 在暂停期间也能开关键盘提示和其他界面。
- **独立浅湾调试（O02）**。F1 开关实时参数、操作说明、水深、动作和反馈状态。摄像头模式下，V 独立切换标注预览，切换到纯 USB 后清除画面。B 开关母鳄的躯干与吻部碰撞线框。

[动物资产及动作任务](../../../docs/TDB_ANIMAL_SYSTEM_PLAN/TASK_HISTORY.md) · [录像与人工检查步骤](../../../docs/TDB_ANIMAL_SYSTEM_PLAN/WINDOWS_ACCEPTANCE.md)

母鳄在陆地和水面都按实际转弯调整动作。轻转只带小幅姿态变化，转得快时弯身更明显。松开方向后逐渐回到站立、走路或直游姿势，左右换向连续过渡。

主关卡骨架母鳄沿可见水面静浮。水线穿过头部上半区，背和部分尾部露出，转向时保留浮姿，跃咬后返回水面。放大后的母幼比例和贴岸画面需在编辑器对照。

主关卡水面沿用 P07 水陆测试场景的半透明青蓝材质。A 区巢边直接显示这层水面，关闭重复的浅水覆盖层，并下移水面下方的 `Ground` 显示网格，让浸没的物体有可见空间。

2026-11-19 P14.1。主关卡的两只幼体使用 P04 各自播放的 idle 和 alert。既有巢区警报出现时进入警觉，解除后回到待机。母体仍守护原出生布局的中心。关卡可切回方盒外观以对照比例、脚底和遮挡。

2026-11-19 激水花。母鳄先蓄势，随后在实际喷溅帧压向水面，尾部顺着水花回摆，最后恢复原姿态。正式关卡可见旧母鳄模型的压身动作，P13 能看胸、颈和尾的骨骼动作。

2026-11-19 P13 水中死亡演示。动物浮游后播放死亡动作，随后胸、骨盆和头成为受水面浮力与阻尼作用的物理骨。死亡前后的动物模型保持同一尺度。实验场用 N 切换坡道和水面，Y 触发死亡，R 重演。

2026-11-19 P13 独立姿态场。支撑脚按动作接触相位锁定世界位置，胸和骨盆随坡面有限倾斜。入水与离地时渐退脚部修正。头部看向在咬合和短时被咬时让位，尾部用地形探测限制摆动。死亡动作结束后可切换到胸、骨盆和头三处限位物理骨。各层在姿态场可单独切换，画面由 Godot 人工验收。

2026-11-19 P11：命中确认时确定受击骨点，模型从当帧起逐帧朝攻击者当前嘴部位置移动。偏移受原距离上限及整身净空约束，松口渐回。闭颌时的松软骨姿仍按原动作钟。最后一帧才命中时，模型偏移一物理帧后复位。

2026-11-18 P11：被咬角色在原攻击闭颌时暂时松软，颈、躯干、四肢和尾部依次摆动。贴合采用同 tick 采样的嘴部和目标骨位，展示偏移受距离和整身碰撞查询约束。角色碰撞根留在原位，动作结束时恢复正常动画。画面贴合和网格变形由 Godot 人工验收。

泰加蜥水面短扑沿用直游的颈头和划水姿势，由同一攻击时钟叠加闭颌。实验靶命中后的反馈与旧 AI 警戒事件分别由各自的权威结果触发。P10 后续制作范围集中在水面活动。

泰加蜥浮游时随水陆过渡逐渐露出更多身体。直游、静浮和左右转共用泳相，颈部转向弯内，头部抵消部分划水起伏，外侧腿加大划水。松开方向后逐渐回正，上岸时逐渐恢复陆地展示高度。P10 地图和 P07 水陆实验共用这组姿势。

泰加蜥实验沿用原模型与蒙皮。静止用呼吸循环，步行保留交替脚相，跑动加快步频并强化横向脊柱和尾摆。警戒时抬头，受击与死亡各有姿势，逃离随实体速度转为跑步。P07 实际水陆状态驱动涉水、静浮、划水和上岸，爬行、舌动作与挣扎也可单独预览。运行时每只蜥有独立动画树和动作钟，实验的不同展示尺度共用同一套实体尺寸。足底、颌舌和形变仍待 Godot 人工核对。

P09豹原地转时通过交替弧形迈步调整朝向。前进时遇到急转使用专用左右转步。走、快走和跑的过渡使用同一个渐变权重来确定姿态与脚步频率。地面和浮游咬击均有蓄力、前探闭颌和收势。浮游时先收胸和前爪，再扫水前探，颈根保持抬头，后腿与尾巴延续泳姿。已检查时间和关键姿态，观感仍待人工。

P09关卡豹展示长度为母鳄可见头尾长度的一半。豹模型同比缩放，陆地脚底和浮游水线基准保持。游泳、转向与静浮抬高头部，水中咬击保留抬颈和划水。比例、接触与动作观感待人工验收。

P09豹游泳使用连续划水，左右前肢交替，后肢错开相位。后推划水走深弧，回收走浅弧，左右转使用不等的划幅。停在水面时用独立静浮，直游与转向按实测速度推进相位。四肢形态与水面贴合仍待Godot人工验收。

独立开场的豹在身体触水后切换 P09 划水，到位时漂浮。反击保持在浮水高度，以水中前探动作闭颌，咬空后游回。闭颌和接触对齐已通过回放，陆地到水中的姿态衔接待窗口试玩。

P09豹岸上步态依实际前后速度显示。步行、快走与跑步在各自的参考速度取对应混合位置，步频随实际位移和步幅变化。轻微侧滑时保持正向或停步，实际后退才切倒走。涉水、浮游由实体状态切换。

P09续批为豹补齐27个目标动作及一个完整扑击片段，均为原301骨上的离线制作候选，不是静态姿态改名。潜行压低身体，奔跑使用独立前后脚相位、脊柱伸缩和肩胛滑动；走/快走/跑经两轮有限修正，当前足目标残差最大约0.77mm（制作骨架单位）。实际Godot视觉、足滑和完整地形适配仍待人工验收，不把数值检查当动画质量批准。

`jaguar_animation_lab.tscn`使用真实共享Motor/AnimationDriver/AnimationTree，预览与执行读取同一AnimationSet，原P07水陆场的豹同步使用新模型/动作。完整扑击由独立AttackProfile同钟驱动，SPACE自动执行，不分强弱；起跳/航迹/落点受空间检查，飞行中撞墙取消，未接触不吸附。死亡由Life状态进入并保持终姿。原素材、v2诊断、旧候选及Main保留。

P09.1为美洲豹增加独立原rig检查入口：保留原301骨和材质，按已有地图展示标定，用参考、张口、转颈、抬肢、弯尾11种姿态检查形变。它是诊断预览，不是完整动画库；当前张口极限的皮肤形变、舌颌配合和足底接触参考仍需修核。完整潜行/奔跑/扑击与AI接入仍属P09后续批次，生产替换仍属P14。逻辑碰撞不随展示标定改变。

P08.2命中覆盖整个P06攻击动作并有角度容差，P06动画/运动资源和统一档位不变；命中反馈可能在动作早期、咬合或恢复时出现，首次合法命中只反馈一次，挥空在动作结束时确认。当前是根局部宽容嘴域与前方扇区，不是逐骨碰嘴，画面与手感仍待人工。

P08.1按用户裁定统一复用P06更新攻击：陆地charge_lunge，水面surface_charge_lunge。P08不再另放短咬，不读Shift选择强弱；同一AttackProfile控制动作阶段与Motor位移，clock/motion/Resolver的攻击ID同步。55项定向自动通过；画面/口腔贴合仍待人工，不代表主关卡迁移。

P07.2独立水陆实验中，母体骨动画按实际接地、涉水、浮游和上岸状态切换。游泳收起足部支撑，上岸后逐步恢复，水线取自场景中的实体水体。豹与蜥暂用分段代理，正式动作为后续角色任务。水陆与母体动画联动已自动验证，画面待人工确认。

- Document ID: PK-M15-16-DESIGN
- 标题：镜头、动物展示与界面
- 文档版本：1.1
- 设计状态：UNKNOWN
- 实现状态：IMPLEMENTED
- 权威状态：当前用户明确原则/源码事实/历史提案分列；不以实现代批准
- 证据来源：camera_rig/animal_visual/ObjectiveUI/DebugOverlay；主场景与GLB元数据
- 最后验证的 Git commit：296df9b2b67526bdf9a038cf0c8d9099790445b5
- 最后验证日期：2026-11-16（文档一致性；数值采样2026-11-15）
- 相关模块：M15-16
- 状态对象：本系统当前原型的功能代码范围；三类文档一致，不以未验收代替代码缺口
- 验证状态：无显示启动；视觉/镜头体感/真实预览UNVERIFIED

这些系统帮助玩家看清母体、通道与危险，但不替玩家决定敌人是否可见。深青蓝与橙红语汇是已确认方向；镜头具体参数与展示比例为当前实现，视觉品质由负责人在Godot验证。

## 当前表现

游玩画面使用轻微桶形镜头畸变。场景、幼体描边、字幕和血条随同一曲线弯曲，鼠标命中位置随可见界面对齐。最终画面统一叠加细微的动态单色胶片颗粒，覆盖工作室片头、主菜单及游玩界面。颗粒在中间色调最明显，随画面淡入纯黑而消失。

2026-11-18后续要求同步：动物系统计划总览、动画清单、状态/输入/水体接口与P07验收正文均已收口到基础水面游泳；不再要求新增潜浮动作、对应按键或水流速度接口。旧交付与资产历史仅供追溯，本次不改表现代码或运行参数。

2026-11-18用户收口：P06只保留基础水面游泳，不再制作或启用潜水，也不制作水流/流速内容。实验面板只提供陆地/水面游泳；旧潜浮素材保留但输入、SIM请求和动作请求均拒绝进入潜水。已有陆地姿态、动作钟、攻击及独立实例保持，水面仅SIM展示。下文历史潜浮验收不再代表当前启用范围。

2026-11-18最终验收增量：用户明确“将P06标记为通过”，P06（含P06.1/P06.2）全部已交付范围COMPLETE / USER_CONFIRMED，最新局部层/低姿态/潜浮上下岸动画也纳入确认。以下WAITING_NEW_VISUAL/UNVERIFIED视觉描述保留为当时历史，以本条为当前验收状态；不扩展为真实水体、抓捕玩法、GPU或硬件独立实测，不改变数值批准。128项原自动证据保留，本次仅文档登记，停止于P06。

### P06.2 低姿态、局部控制与SIM过渡（2026-11-18）

用户确认此前交付的P06.1整体通过，包含慢走/四肢支撑、游泳弯身和水线、只抬头、突进及降低水跃高度。本次新增画面另记WAITING_NEW_VISUAL。

Ctrl进入独立Ground/Low子树：静止保持crawl起始姿态，移动按实际速度推进同一脚接触相位，松开回正常步态。方向键看向只旋转颈及其头部后代，O控制闲置下颌；J/Shift+J使用左右受击片段及对应侧肩/胸颈mask。攻击及其淡出、局部伤和死亡优先；有效交互对象存在时关闭闲置Look/Jaw，未实现抓捕玩法。

SIM潜水播放进入→循环，上浮先播放surface再进入浮游；上下岸分别播放bank_enter/exit，按原片段时长完成后进入目标SIM态。展示水线权重随阶段连续变化，取消回原安全SIM态，不代表真实水深/浮力或岸坡运动。已验收的移动和攻击参数保持。

缺映射/元数据/文件时警告并用兼容rest姿态保持展示；缺片动作禁止请求且视觉INCOMPLETE。缺mask/参数路径仍阻止驱动器启用。豹/蜥真实RigMap和完整动作按原计划P09/P10制作，不伪造别名。

唯一Inspector入口仍为`p06_animation_settings.tres`，新增看向/下颌角限，精确种子PROPOSED；公式及生成数值视图见下方。34新增+94回归通过。F6核Ctrl、J/Shift+J、方向键/O→Space、C/E和双向Bank；新视觉/GPU/真实水体/硬件UNVERIFIED。日志`logs/agent_workflow/p06_remaining/summary.json`。

### P06.1 双母体动作同步实验（2026-11-18，整体P06 PARTIAL）

最新降跃高：P06水中攻击现在约.25m（原.45m），下降路径同步.25→.14m，前冲、张闭口/蓄力与恢复时长、普通水面嘴尖/躯干摆放不改。只调Motor轨迹Resource，无需重烘原地动画。29项攻击回归及import/12帧通过，实测根峰值.2500877m；下方.45m与.610m嘴尖峰值均是原版本记录，本版嘴尖峰值约.410m。F6人工核整体跃起观感，视觉仍UNVERIFIED，具体数值仍PROPOSED；证据见`logs/agent_workflow/p06_jump_lower/summary.json`。

#### 最新：只抬颈头对嘴尖水线、按次蓄力突咬（2026-11-18）

用户澄清躯干/背/尾的游泳高度已符合要求，现保留原摆放与水位.35m，只在Tree和既有body摆放之后旋转颈头，把校准的上嘴尖皮肤参考点对到水面。参考点来自原母体源网格最前方head皮肤顶点，按原head骨静止变换绑定；不修改共享RigMap或模型。测试中嘴尖Y约.31444→.35000005m，30个呼吸样本最大误差8.34e-8m，模型位姿及pelvis/chest/spine/tail参考点均不变；这仍是参考点/骨架证据，实际网格观感待人工确认。

Space现在选择P06新`charge_lunge`或`surface_charge_lunge`：按一次自动蓄力张嘴约.3秒，随后明显突进、咬合、恢复，完整约1.1秒；地面前冲1m，水中前冲1.3m并真实跃高约.45m再落回。蓄力时身体后缩/下沉、颈头蓄势、张口增至.7rad；咬合后保持闭口，不重复张嘴。普通水中嘴尖对齐在动作期间暂停，捕获原局部body摆放，防止水线补偿抵消跃起；落回后渐进恢复。原短咬及旧.15/.33/.78秒窗保留兼容，新Space动作使用Profile派生的新窗，生产攻击不变。

阶段与运动唯一来源`p06_attack_profile.tres`，新片段中不维护第二份时间默认。两个BlenderMCP原地片段v11新增在P06派生clips映射；AnimationSet合并后由同一profile派生时长、张闭口时刻和marker，动作钟驱动clip采样与Motor轨迹。非动画方法轨结算，未接伤害/抓捕/触觉；水仍SIM，原P04、既有P06转向v10/直游v7/步行与其他速度不改。

最新自动：29新动作/嘴尖/源资源只读检查，27运动、63合同、40原动作、25姿态回归通过；390新骨点对照max.224mm，骨root保持原地。实测地面1.0000005m、水中1.3003519m、根跃高.4502266m，嘴尖峰值高于水面约.610m；墙阻停止并清后续位移/窗口，空中受伤取消仍下落，重置身份失效。新增3稳定ID（嘴尖坐标/头角限/AttackProfile）与2公式，种子PROPOSED/正式UNKNOWN。GPU/完整网格运动/真实水岸/硬件仍UNVERIFIED；本编号停止，不自动P08/P14。

#### 上一轮：慢步行、平躯干与水平游泳（颈头/默认攻击以后续澄清为准）

用户最新要求仅降低步行速度，覆盖此前“全速保留”的步行部分。P06实验的Ground普通前进和倒退现限0.7m/s，步行首选1.25Hz，再按真实可达步幅提高必要频率，当前实测约1.905Hz；Shift短冲、急转、游泳及其他模式运动速度不变。限速在实验Lab提交规范化意向之前完成，保留生产Motor算法和参数；不迁移主游戏。新速度是满足用户慢走目标的PROPOSED种子，不作为正式平衡批准。

原按四脚原始高度拟合的姿态会使前部压低、后部抬高。现在以前后肢连接平面校平躯干，前后爪原始高度差交给腿IK处理，四个支撑目标保持同一地面高度；不缩碰撞体、不改变骨长。25项姿态检查中慢走前后肢连接平均高差小于1e-6m、脚目标误差约1.067e-6m，均为骨架证据，仍需检查网格脚底和腿形。

游泳不再直接切回未校平的neutral模型姿态。每tick读取Tree之后的头/尾轴，平滑到水平显示基底，并补偿呼吸和转弯产生的头部高度；模拟水面y=.35m，参考轴低于水面.025m。水面为跟随当前观察角色的局部半透明展示片，无碰撞/浮力/真实水体采样，不能标P07通过。Blender独立CPU蒙皮在idle/左转/右转phase=.25的三个采样均显示：水面位于头部高度范围上半区，且背和尾的网格范围跨过水面，有局部上部露出。它不是所有帧、全周期或GodotGPU验证。

SurfaceSwim静态/移动速度权重与左右转向权重均使用已有.30秒混合参数渐进，转向由一侧切另一侧需走过中间权重，周期时间连续不重启；模型平移/姿态及水面透明度也渐进。物理移动仍保留原有起停速度，水中平滑的是展示。原turn片段偏向胸颈的小弯曲已改为六骨分布方向曲率，离线制作对每骨更新父子链再处理下一骨，左右弯身测试约12.7°/14.6°。只更新P06派生turn_L/R至v10，其余三片P06 v7与原P04不变。

最新自动：25姿态、35相关反馈、40动作检查通过，390个新转向骨点采样误差最大.586mm。第一轮四项失败（浮点选错步频、呼吸影响水线、左右弯身不足）及第二轮两项弯身失败保留；v8/v9保留作失败阶段，当前v10经检查通过。新增5稳定参数ID/1公式并保留旧值历史；入水深度初始.01→.025依据上述CPU网格证据，正式UNKNOWN/提案PROPOSED。当前组合视觉、完整地形/高速品质/GPU/设备仍UNVERIFIED；本任务停止，整体P06仍PARTIAL。

#### 上一轮反馈历史（步行速度与姿态以最新段落为准）

P06现在使用透视镜头，保留低侧前方自动取景与根平移跟随；滚轮改变真实距离，右键环绕/中键平移/F侧视/TAB重取景保持。原P04正交预览不改。相机FOV复用实验LabConfig的原60°，不是更换项目渲染器。

用户明确保留移速并要求步幅/步频动态匹配。P06 GroundingSolver根据四肢实测骨长、横向/高度偏移与可达余量计算最大步幅，低速先增加步幅，达到可达范围后提升步频；每帧满足步幅×步频=实际速度，转向用脚的切向速度参与踏步。当前小骨架在4.5m/s需约10.696Hz/0.4207m步幅，面板公开显示；这不是已证明自然的动物步频。P05/生产Motor默认速度、短冲和碰撞尺寸不变，P06不再以旧代理0.65–1.45倍率钳制地面相位；起步片段覆盖不了当前速度时直接接Move，避免高速位移仍慢放1.6秒起步。

展示姿态由四只手脚静止平面确定，尾部不作为接地基准；Tree后由GroundingSolver对支撑脚保持世界锚点、对摆动脚生成前摆/抬脚，并解两段IK。只改实例展示/腿骨，不改真实根、骨长或碰撞体；同tick仍只有Motor推进真实根。接地射线只用于当前平地实验支撑，未实现完整坡面/多台阶/水体探针或生产接入。41点单次咬合检查及四脚/移动支持检查均通过，但脚底网格与骨点不是同一证据，仍需人工确认网格接地和高速观感。

P06使用独立`mother_p06_v1.tres`，以`base_set`继承P04并仅保存五片修订覆盖；`resolved()`生成临时合并数据供双实例共享只读。审批曾拒绝共享P04资源改写，随后采用此隔离方案；P04原资源与旧资产不变、已有视觉确认保持原范围。Blender MCP原创导出bite_snap及swim_slow/fast、swim_turn_L/R五片v7：去除咬合恢复段再张嘴，淡出保持最后动作时间而非回0；游泳加强胸/脊柱/颈部运动，左右转向加大摆尾，Tree实际消费速度/转向混合。命中时间0.15/.33/.78秒不改，动画不扣血；水仍SIM。v6因骨点采样误差1.795mm未达1mm，保留失败资产；v7用60fps降至0.586mm。

本轮35项定向检查和原40动作检查通过；80帧前进保留实际4.5m/s，115组连续支撑比较最大滑移5.3312e-7m、最大目标误差1.0715e-6m。五个新片975骨点采样最大0.586mm；咬合41点不再二次张嘴。初次测试类型解析错误、首次IK/采样失败与修正均保留日志。原35/40通过不覆盖GPU、短冲/倒退/转向的接地质量、全部变形网格接触或生物真实性；组合视觉/硬件UNVERIFIED。新六个支撑参数只在AnimationSettings，片段覆盖只在P06派生Resource；7新ID/1新公式，正式UNKNOWN、种子PROPOSED，设计目标按用户确认而精确数值未获正式批准。

观察视角补调：默认以约16.7°低侧前方观察当前母体，依据静止骨架范围及既有身体厚度留边，采用正交镜头并跟随角色根平移，避免跟随呼吸/头骨抖动。右键环绕，中键或Shift+右键平移，滚轮缩放，F恢复侧视并回中；TAB切实例时重取景。相机原世界位置种子(11,9,13)改为观察方向种子(4,1.5,3)，稳定Parameter ID保留，实际距离/跨度由取景计算；精确值仍PROPOSED/正式UNKNOWN。复用P04相机脚本及原控制参数，未改变P04预览行为。9项取景/控制检查通过，覆盖静止骨点而非所有网格变形，组合视觉仍UNVERIFIED。

独立 `animal_animation_lab.tscn` 将P04真实母体骨架/30片动作与P05 Motor组合。两个母体共享只读素材和参数，分别持有动画图、播放状态与动作钟。按实际位移速度选择正向/倒退步态并平滑混合，零速转停步后idle；idle呼吸有独立展示时间，停步仍呼吸。逻辑碰撞不跟随展示缩放，模型仍为P04米制原尺寸，尺寸匹配与接地待人工核对。

咬合、重伤和死亡由同一物理时钟采样，动画不结算伤害。咬合沿用现有0.15–0.33秒窗口；跨窗口只输出带actor_id、spawn_generation、attack_id、action_sequence的诊断，低帧率跨整个窗口保留一次扫掠请求。取消关闭窗口并清动作位移；死亡抑制动作和局部层、保持末姿态，仅重置恢复。Motor仍是唯一真实根位姿写者，生产Main、P05入口和硬件协议不变。

F6该实验场：W/S进退、A/D转向、Shift原短冲；Space咬合，H重伤打断，J局部胸颈受伤，K权威死亡模拟，R重置，X强制取消，P冻结，TAB切实例。水态按钮明确为SIM，只检验动画状态切换，不能作为P07水体功能验收。混合时长等设置只在`p06_animation_settings.tres`引用的`AnimalAnimationSettings`默认中，正式值UNKNOWN/提案PROPOSED。

P06未完成部分：豹/蜥完整AnimationSet未接入；低姿态独立子树、左右局部受伤细分、Look/Jaw实际驱动与抓捕时抑制尚未完成（Look/Jaw过滤层已建且权重固定0；当前rig无独立舌骨）。母体平地支撑相位已由自适应支撑层统一，完整地形与人工脚底品质仍未验收；游泳快慢/左右转向动画混合本轮已接，潜浮与双向上岸完整过渡仍需P06后续补批，实际探针/岸沿物理属于P07。启动已校验当前素材/路径/mask，缺片只报警停用该驱动，兼容姿态回退仍需补齐。新连续画面、模型尺度、GPU与硬件均UNVERIFIED，不沿用P04单片视觉批准为P06组合批准。

本轮40项定向自动检查通过，63项P01合同和27项P05运动回归通过；旧失败及修正保留在`logs/agent_workflow/p06/`。只交付P06.1，整体P06保持PARTIAL，P06.2保留上述剩余合同，不自动执行P07/P08/P14。

### P04完整动作展示库（2026-11-17，COMPLETE / USER_CONFIRMED）

母体完整表30个动作已制作：在呼吸、低位步行、启停、转步、短咬、漂浮与两档游泳以外，补齐高位行走、倒退、爬行、爆发、突进咬、夹持、拖拽、松口、挣扎、翻滚、左右受伤、死亡、水中转向、下潜/潜游/浮出及上下岸展示。幼体保留独立idle与alert，不照搬成年能力。这些是原地展示动画，仍不授予角色对应的运动、抓捕或伤害能力。

步态以四脚错相支撑和抬脚回摆制作，高低位分别调整骨盆展示高度；倒退/拖动使用反向行程，爆发带渐强渐弱。捕猎反应和潜浮动作由AnimationSet中的有单位曲线控制颌、胸颈、骨盆与肢体。翻滚用同半球四元数关键帧保持360°连续路径；死亡为非循环片段，末姿态保持，不能自行切回idle。所有动画只提供视觉marker，不产生警报、伤害或双角色约束。

用户先确认了此前12片及自由相机视觉，随后明确“视觉验收通过，将这些记为完成”，现新增20片也记USER_CONFIRMED，P04完整32片验收完成。确认由用户提供，不冒充Agent新增实测。旧片尾链偏差的根因是优化开关误放在单动画配置：改为AnimationPlayer节点导入选项后，原GLB不变，12片对照误差降至微米级。新32片的160组×39骨头采样均小于1mm，最大0.530402mm；该证据不等于所有帧、脚底接触、C1速度、GPU或实际交互通过。历史失败保留任务记录。

F6动画预览可用右键环绕、中键或Shift+右键平移、滚轮缩放、F回默认侧面；TAB母幼、左右切clip保留视角、SPACE暂停、R重播。先前相机输入检查通过，用户视觉已确认；切角色自动取景。新片从high_walk开始；这些视觉项目已由用户确认通过，今后改动相关片段时可复查脚底/腹部高度、方向、咬合/松口、翻滚、死亡保持及潜浮/岸沿姿态。

母幼AnimalAnimationSet仍是唯一制作参数源，旧片v4保留，新20片逐clip指定v5，可单独重烘新版本。bite保留旧Combat的0.78秒，lunge的0.85秒仅为设计提案视觉时长，均不改生产战斗。P04现为制作/采样技术通过且完整视觉USER_CONFIRMED，任务COMPLETE；生产Main未迁移，P05/P06/P14未执行。正式数值UNKNOWN/设计PROPOSED，不能用视觉批准替代平衡值批准。

### P03.4 当前Tripo口腔表现（2026-11-17）

母体与幼体已分别接入用户提供的真实Tripo内口腔。张口可见带原纹理的立体内壁、牙龈、口底和牙齿；沿各自原切口轮廓拟合，嘴角组织混合跟随上下颚，上颚与眼部稳定。原体表和已修复前爪保留；母体派生皮肤减弱异常白色反光。独立预览默认新版本，生产Main未迁移。

当前是美术候选，整体仍PARTIAL/WAITING_USER_VISUAL。口缘与牙龈色差、牙齿形状、幼体原扫描残留需Godot人工确认，不宣称解剖准确或美术通过。F6骨架预览，TAB母幼、SPACE姿态、V近景。原v4和下方准备阶段历史保留；新增离线制作参数不影响玩法尺寸、碰撞或伤害。

### P03.3当前视觉决定与资料交接（2026-11-17）

用户认为v4嘴部建模不够真实，故口部美术验收不通过；之前权重与骨架技术通过不代表外观已批准。现提供Tripo免费生成资料包：母幼独立参考图/提示词，用户下载候选后，只提取需要的内口腔并分别适配原骨架，保留修好的前爪和原体表。参考图为AI概念，实际候选/解剖与形状仍需验收，不把生成器输出当成成品。

导入时先对齐45°张口工作姿态，再把上下部件转回各自骨的绑定空间，避免绑定后重复张口；生产Main和既有尺寸不动。本批只完成可复现资料/工具准备，真实Tripo资产未取得，P03仍PARTIAL，不启动P04。

### P03.2前爪与口腔增量历史（2026-11-17，技术范围保留）

母幼张口现在有分别制作的上下颚内壁、牙龈、牙齿和舌面；口缝由扫描皮肤切开，不再用拉伸封口表面表达张口。保留原有外观纹理，新增口腔不引入付费素材。预览提供闭口/25°/45°及口部近景，便于核查牙齿穿插、眼与上颌稳定和原扫描口缘。

幼体前爪尖端必须随对应肢体运动。头颌区域用三维边界确定，不能只因顶点靠前就误收前爪；每只手的末端区域分别检查，重用母体语义骨名不代表复用成年偏移。P03.2的实际权重/抬肢/映射技术验收已通过，原FAIL保留在下面历史。口腔为简化内壁，扫描口缘仍有粗糙/薄片，最终审美及母幼年龄尺寸由用户在Godot确认，不提前批准数值或P04动画。

### P03.1母幼绑定历史（2026-11-17，修复前）

母体和幼体各自标定骨长、脚部与头颌插槽，复用语义名称但不复制成年偏移或缩放骨骼。独立预览可切换闭口、张口、左右抬前肢、转颈、尾弯并对照一米标尺；这些是验收姿态，不增加捕猎动作或幼体AI。原生产表现保持原入口，新的骨架只在实验场验收。

P03.1目前只有初步绑定可用：权重格式和Godot映射通过，口部扫描仍牵拉成块状，张口验收FAIL；必须制作可分离口缝/口腔并重新检查下颌，不能以骨数或零未权重代替变形质量。肩胯、尾根和幼体脚缘仍需细化/人工验收，年龄/尺寸也未获P02最终视觉批准。几何提案的正式值UNKNOWN，数值视图由下方注册表生成。

### 2026-11-17最新资产决定（选用与实现分别记录）

用户正式选用现有蜥网格`tegu_placeholder.glb`，保留原文件名/引用、95骨rig与源哈希，不因内部tuatara命名阻断角色资产选择；P10仍核验动作/权重，不把用户选用当完整动画/物种鉴定通过。新NHMW静态鳄与带301关节的豹已收到并加入独立预览，生产替换仍留P14。

用户明确NHMW扫描不是所需幼体，幼体来源可扩大到其他鳄类幼体。角色ID不代表源物种，真实物种/年龄证据单列，需母幼同屏/三视图人工确认；仍不可简单缩放成年模型当最终幼体。此前“只接受黑凯门鳄幼体”和蜥选用待定描述以本段为准；其他产品循环/免费/忽略许可审核要求保持。
### 后续交付：免费幼体黑凯门鳄（2026-11-17用户新增要求，尚未实现）

全部素材免费取得；用户随后要求忽略许可审核，因此不再设许可前置，保留来源与已有元数据。幼体需要独立模型资产与派生展示场景，保留黑凯门鳄幼体的比例和纹理辨识，不能只缩小成年模型当最终交付。母幼可共享骨架制作流程，但各自校验权重、插槽与展示动画；先在独立实验场用一米标尺和三视图验收，再于P14接入现有幼体节点。

母体守护、幼体警报和威胁解除后自主返回的产品循环保持；此增补不新增幼体玩家控制、跟随AI或死亡失败。幼体最低展示需求为idle及对应现有警报的警觉表现，动作方案待资产核验；尺寸/数量未批准，不生成运行默认值。任务落点与免费候选见docs/TDB_ANIMAL_SYSTEM_PLAN/02_DESIGN.md A、ASSET_MANIFEST.md；当前幼体最终文件MISSING、视觉UNVERIFIED，设计要求不代表实现完成。

镜头跟随母体，窄区调整构图，障碍会使镜头缩臂。方向键可左右上下观察，手柄运动也可独立观察；观察不转母体，画面不滚转。停止观察后等待再缓慢回中，不是锁定某个敌人。

开场默认显示画面底部居中的教学字幕。首条校准字幕和游玩中的字幕默认淡入 0.25 秒、停留 4 秒、淡出 0.25 秒。若校准提前完成，首条字幕立即开始淡出。右下角仅在收到新鲜画面时显示摄像头预览和画面上的肩部与面部识别标记，校准结束时沿用字幕时长淡出。摄像头模式下，V 独立控制预览。游玩中识别由正常转为丢失时自动打开预览，恢复时收起自动预览。同一次丢失期间可按 V 提前关闭。开始和暂停教学的指引持续到各自的等待条件解除。F1 同步开关左上角按键提示、左下角读数、原有参数面板、目标与警报读数和守护试玩菜单等界面。M 展开试玩菜单和血量。F3 显示区域与路径等开发辅助，F4 切换全图相机。J/K/L 与 U 是开发快捷键。

动物目前是占位展示模型。鳄与蜥蜴的外观比例、位置不决定实际运动碰撞；蜥蜴资源虽然带动画，现行展示关闭动画播放，不应期待完整爬行/游泳动作。幼体是静态网格。

例如镜头被树干挡住，会尝试调整臂长；敌人是否看见母体仍由真实视线感知判断，不取决于玩家镜头是否看见敌人。

## 边界与未确定

Godot显示Python处理后的JPEG预览，不读取摄像头原始帧；预览是否需要更明确的产品边界说明仍待确认。镜头抖动、遮挡、模型比例、颜色和文字可读性未做本轮视觉验收。没有正式胜败UI、正式动物动画或新美洲豹模型。

<!-- PARAMETER_REGISTRY_GENERATED_BEGIN -->
## 数值档案（单一注册表生成）

整理日期：2026-11-16；历史调查基线296df9b（采样2026-11-15）。后续增量的实际commit、源码哈希、采样日期与验证范围以注册表及COVERAGE_AND_VALIDATION为准，不把调查基线当作所有条目的当前版本。

镜头距离/响应、模型缩放、UI尺寸和导入编码各有用途。展示模型的缩放不改变Placeholder碰撞；相机可用观察角还受实际投影和基础俯角裁剪。

本节仅由[PARAMETERS.json](../../parameters/PARAMETERS.json)生成，禁止在这里另改一份数值。完整27项以上字段（类型、最小/最大、步长、场景节点、行号、依赖、历史、来源、备注）均按Parameter ID查注册表。正式设计值UNKNOWN表示没有独立批准证据；实现值不能自行升级为正式值。

实现状态VERIFIED仅覆盖条目明确记录的验证范围。运行时列汇集不同日期、对象和范围的证据，既有历史隔离INTRO/J01数据，也有后续Jaguar实验台及真实Main组合的隔离检查；必须结合每条runtime_effective_value的context、node、source与scope读取，不能混成单一当前值，也不代表整局动态流程、视觉或硬件通过。OVERRIDDEN表示某些实例有覆盖，须按上下文读，不能全局替换。

### 怎样读表

类别：A玩法，C战斗，E敌人与AI，G移动物理，H场景碰撞动画，I界面/视觉与感官表现，J技术配置，K调试。位置、索引、协议号与文件统计不是通用平衡旋钮。范围如来自export_range只约束Inspector编辑提示，代码另有clamp时才是运行限制。

### 类别 H

| ID／名称／用途 | 默认 → 当前实现 | 运行时有效值 | 单位／范围 | 增大／减小 | 设计／实现状态 |
|---|---|---|---|---|---|
| <a id="par-asset-animation_armature_atac_last_key-d04cc58410"></a>**PAR-ASSET-ANIMATION_ARMATURE_ATAC_LAST_KEY-D04CC58410**<br>Armature&#124;ATAC：最后时间关键帧<br>从GLB输入accessor实际读取的时间上界；AnimationPlayer当前禁用，不代表已接动作时长 | N/A（源资源记录；不是脚本默认） → 1.60000002384186 | N/A（源资源配置/关键帧元数据；非游戏运行测量） | s<br>UNKNOWN | ↑专用数值须结合使用分支/公式分析，不推断统一效果。<br>↓同上；修改前核对依赖。 | UNKNOWN / VERIFIED |
| <a id="par-asset-animation_armature_idle_last_key-10226b1f2b"></a>**PAR-ASSET-ANIMATION_ARMATURE_IDLE_LAST_KEY-10226B1F2B**<br>Armature&#124;idle：最后时间关键帧<br>从GLB输入accessor实际读取的时间上界；AnimationPlayer当前禁用，不代表已接动作时长 | N/A（源资源记录；不是脚本默认） → 1.60000002384186 | N/A（源资源配置/关键帧元数据；非游戏运行测量） | s<br>UNKNOWN | ↑专用数值须结合使用分支/公式分析，不推断统一效果。<br>↓同上；修改前核对依赖。 | UNKNOWN / VERIFIED |
| <a id="par-asset-animation_armature_walk_002_last_key-e47b6fea49"></a>**PAR-ASSET-ANIMATION_ARMATURE_WALK_002_LAST_KEY-E47B6FEA49**<br>Armature&#124;WALK.002：最后时间关键帧<br>从GLB输入accessor实际读取的时间上界；AnimationPlayer当前禁用，不代表已接动作时长 | N/A（源资源记录；不是脚本默认） → 1.63333332538605 | N/A（源资源配置/关键帧元数据；非游戏运行测量） | s<br>UNKNOWN | ↑专用数值须结合使用分支/公式分析，不推断统一效果。<br>↓同上；修改前核对依赖。 | UNKNOWN / VERIFIED |
| <a id="par-presentation-enemy-collision_radius"></a>**PAR-PRESENTATION-ENEMY-COLLISION_RADIUS**<br>弱敌实际碰撞圆柱半径<br>由Placeholder网格AABB的水平对角线一半产生，不取蜥蜴视觉模型大小 | N/A（由网格形状运行时计算） → 0.781024992465973 | 0.781024992465973 | m<br>UNKNOWN | ↑扩大对应查询/到达/影响范围；不同用途对难度可能相反，按公式判断。<br>↓缩小对应范围；可能改变识别、退出证明或可达性。 | UNKNOWN / VERIFIED |
| <a id="par-presentation-main-mother-p06-visual-scale"></a>**PAR-PRESENTATION-MAIN-MOTHER-P06-VISUAL-SCALE**<br>主关卡骨架母鳄展示倍率<br>均匀缩放 Main 的 P06 母鳄模型，并保持原水面姿态。展示倍率与逻辑碰撞盒独立。 | 2.5 → 2.5 | Main P06 模型三轴 2.5，吻端对齐实图 -0.135 m 可见水线。G01 守护副本的动画驱动读值同为 2.5。GPU 画面 UNVERIFIED。 | ratio<br>UNKNOWN | ↑可见母鳄放大<br>↓可见母鳄缩小 | PROPOSED / VERIFIED |
| <a id="par-presentation-main-size-2d12a37312"></a>**PAR-PRESENTATION-MAIN-SIZE-2D12A37312**<br>场景属性：size<br>配置SubResource/Mesh_mother的size；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → Vector3(1.6, 0.55, 2.8) | Main P06 从本资源派生 (1.04, 0.55, 1.60) m，中心前移 0.95 m；旧 Motor 保留原盒。 | m（当前世界坐标约定）<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-presentation-main-size-527f81e549"></a>**PAR-PRESENTATION-MAIN-SIZE-527F81E549**<br>场景属性：size<br>配置SubResource/Mesh_ground的size；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → Vector3(28, 0.2, 28) | UNVERIFIED | m（当前世界坐标约定）<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-presentation-main-size-85172d6707"></a>**PAR-PRESENTATION-MAIN-SIZE-85172D6707**<br>场景属性：size<br>配置SubResource/Mesh_threat的size；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → Vector3(1, 0.65, 1.2) | UNVERIFIED | m（当前世界坐标约定）<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-presentation-main-size-9e1210b1fa"></a>**PAR-PRESENTATION-MAIN-SIZE-9E1210B1FA**<br>场景属性：size<br>配置SubResource/Mesh_hatchling的size；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → Vector3(0.5, 0.35, 0.9) | UNVERIFIED | m（当前世界坐标约定）<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-presentation-main-tegu-p10-visual-scale"></a>**PAR-PRESENTATION-MAIN-TEGU-P10-VISUAL-SCALE**<br>主关卡 P10 泰加蜥展示倍率<br>主关卡中泰加蜥的可见全长与幼体相近。 | 1.3 → 1.3 | OpenGL 蒙皮后蜥体长 1.573 m，幼体 1.575 m。 | 倍率<br>UNKNOWN | ↑等比放大蜥模型<br>↓等比缩小蜥模型 | PROPOSED：用户要求幼体同等量级，精确倍率待人工确认 / VERIFIED |
| <a id="par-presentation-mother-collision_size"></a>**PAR-PRESENTATION-MOTHER-COLLISION_SIZE**<br>母体碰撞盒尺寸<br>复制Placeholder Mesh AABB，不随VisualRoot模型缩放改变 | N/A（由网格形状运行时计算） → Vector3(1.6, 0.55, 2.8) | Vector3(1.6, 0.55, 2.8) | m（宽高长）<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-presentation-opening-p06-visual-scale"></a>**PAR-PRESENTATION-OPENING-P06-VISUAL-SCALE**<br>开场 P06 母鳄展示倍率<br>沿用 P06 骨架展示尺度及配套吻部探测标定。 | 2.5 → 2.5 | P06 装配与交互定向通过。倍率静态核对，画面 UNVERIFIED。 | ratio<br>UNKNOWN | ↑UNKNOWN<br>↓UNKNOWN | PROPOSED / VERIFIED |
| <a id="par-presentation-p06-animation-action_blend_s"></a>**PAR-PRESENTATION-P06-ANIMATION-ACTION_BLEND_S**<br>P06实验动画 action_blend_s<br>P06.1母体AnimationTree混合/实验显示；不改变战斗、运动或生命规则。 | 0.04 → 0.04 | Behavior uses Resource defaults:40 targeted checks PASS; independent scalar capture UNVERIFIED. | s<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-presentation-p06-animation-bank_blend_s"></a>**PAR-PRESENTATION-P06-ANIMATION-BANK_BLEND_S**<br>P06实验动画 bank_blend_s<br>P06.1母体AnimationTree混合/实验显示；不改变战斗、运动或生命规则。 | 0.20 → 0.20 | Behavior uses Resource defaults:40 targeted checks PASS; independent scalar capture UNVERIFIED. | s<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-presentation-p06-animation-death_blend_s"></a>**PAR-PRESENTATION-P06-ANIMATION-DEATH_BLEND_S**<br>P06实验动画 death_blend_s<br>P06.1母体AnimationTree混合/实验显示；不改变战斗、运动或生命规则。 | 0.08 → 0.08 | Behavior uses Resource defaults:40 targeted checks PASS; independent scalar capture UNVERIFIED. | s<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-presentation-p06-animation-dive_blend_s"></a>**PAR-PRESENTATION-P06-ANIMATION-DIVE_BLEND_S**<br>P06实验动画 dive_blend_s<br>P06.1母体AnimationTree混合/实验显示；不改变战斗、运动或生命规则。 | 0.25 → 0.25 | Behavior uses Resource defaults:40 targeted checks PASS; independent scalar capture UNVERIFIED. | s<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-presentation-p06-animation-foot_probe_distance_m"></a>**PAR-PRESENTATION-P06-ANIMATION-FOOT_PROBE_DISTANCE_M**<br>P06反馈修订 foot_probe_distance_m<br>保留原Motor移速；步幅/步频自适应、支撑脚锁定与P06独立片段修订，非生产平衡或完整坡地IK。 | 0.75 → 0.75 | 35 feedback checks PASS; real forward4.5m/s; stride0.08/0.24/0.4207166m at0.2/0.6/1.2+m/s; cadence2.5..10.696Hz through4.5m/s; support max slip5.3312e-7m; raw975 bone samples max5.8567e-4m. | m<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-presentation-p06-animation-foot_sole_clearance_m"></a>**PAR-PRESENTATION-P06-ANIMATION-FOOT_SOLE_CLEARANCE_M**<br>P06反馈修订 foot_sole_clearance_m<br>保留原Motor移速；步幅/步频自适应、支撑脚锁定与P06独立片段修订，非生产平衡或完整坡地IK。 | 0.025 → 0.025 | 35 feedback checks PASS; real forward4.5m/s; stride0.08/0.24/0.4207166m at0.2/0.6/1.2+m/s; cadence2.5..10.696Hz through4.5m/s; support max slip5.3312e-7m; raw975 bone samples max5.8567e-4m. | m<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-presentation-p06-animation-gait_blend_s"></a>**PAR-PRESENTATION-P06-ANIMATION-GAIT_BLEND_S**<br>P06实验动画 gait_blend_s<br>P06.1母体AnimationTree混合/实验显示；不改变战斗、运动或生命规则。 | 0.18 → 0.18 | Behavior uses Resource defaults:40 targeted checks PASS; independent scalar capture UNVERIFIED. | s<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-presentation-p06-animation-gait_foot_lift_m"></a>**PAR-PRESENTATION-P06-ANIMATION-GAIT_FOOT_LIFT_M**<br>P06反馈修订 gait_foot_lift_m<br>保留原Motor移速；步幅/步频自适应、支撑脚锁定与P06独立片段修订，非生产平衡或完整坡地IK。 | 0.04 → 0.04 | 35 feedback checks PASS; real forward4.5m/s; stride0.08/0.24/0.4207166m at0.2/0.6/1.2+m/s; cadence2.5..10.696Hz through4.5m/s; support max slip5.3312e-7m; raw975 bone samples max5.8567e-4m. | m<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-presentation-p06-animation-gait_preferred_cadence_hz"></a>**PAR-PRESENTATION-P06-ANIMATION-GAIT_PREFERRED_CADENCE_HZ**<br>P06反馈修订 gait_preferred_cadence_hz<br>保留原Motor移速；步幅/步频自适应、支撑脚锁定与P06独立片段修订，非生产平衡或完整坡地IK。 | 2.5 → 2.5 | 35 feedback checks PASS; real forward4.5m/s; stride0.08/0.24/0.4207166m at0.2/0.6/1.2+m/s; cadence2.5..10.696Hz through4.5m/s; support max slip5.3312e-7m; raw975 bone samples max5.8567e-4m. | Hz<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-presentation-p06-animation-gait_reach_ratio"></a>**PAR-PRESENTATION-P06-ANIMATION-GAIT_REACH_RATIO**<br>P06反馈修订 gait_reach_ratio<br>保留原Motor移速；步幅/步频自适应、支撑脚锁定与P06独立片段修订，非生产平衡或完整坡地IK。 | 0.94 → 0.94 | 35 feedback checks PASS; real forward4.5m/s; stride0.08/0.24/0.4207166m at0.2/0.6/1.2+m/s; cadence2.5..10.696Hz through4.5m/s; support max slip5.3312e-7m; raw975 bone samples max5.8567e-4m. | dimensionless<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-presentation-p06-animation-gait_support_fraction"></a>**PAR-PRESENTATION-P06-ANIMATION-GAIT_SUPPORT_FRACTION**<br>P06反馈修订 gait_support_fraction<br>保留原Motor移速；步幅/步频自适应、支撑脚锁定与P06独立片段修订，非生产平衡或完整坡地IK。 | 0.55 → 0.55 | 35 feedback checks PASS; real forward4.5m/s; stride0.08/0.24/0.4207166m at0.2/0.6/1.2+m/s; cadence2.5..10.696Hz through4.5m/s; support max slip5.3312e-7m; raw975 bone samples max5.8567e-4m. | dimensionless<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-presentation-p06-animation-hurt_blend_s"></a>**PAR-PRESENTATION-P06-ANIMATION-HURT_BLEND_S**<br>P06实验动画 hurt_blend_s<br>P06.1母体AnimationTree混合/实验显示；不改变战斗、运动或生命规则。 | 0.06 → 0.06 | Behavior uses Resource defaults:40 targeted checks PASS; independent scalar capture UNVERIFIED. | s<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-presentation-p06-animation-idle_jaw_open_rad"></a>**PAR-PRESENTATION-P06-ANIMATION-IDLE_JAW_OPEN_RAD**<br>P06局部叠层 idle_jaw_open_rad<br>P06实验局部看向/下颌幅度上限；只影响颈头/下颌骨，不改变根位姿、移动或攻击数据。 | 0.35 → 0.35 | 34 remaining tests PASS:actual neck/jaw poses change; captured peer/attack/death suppress local controls; UI and GPU visual UNVERIFIED. | rad<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-presentation-p06-animation-look_pitch_limit_rad"></a>**PAR-PRESENTATION-P06-ANIMATION-LOOK_PITCH_LIMIT_RAD**<br>P06局部叠层 look_pitch_limit_rad<br>P06实验局部看向/下颌幅度上限；只影响颈头/下颌骨，不改变根位姿、移动或攻击数据。 | 0.25 → 0.25 | 34 remaining tests PASS:actual neck/jaw poses change; captured peer/attack/death suppress local controls; UI and GPU visual UNVERIFIED. | rad<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-presentation-p06-animation-look_yaw_limit_rad"></a>**PAR-PRESENTATION-P06-ANIMATION-LOOK_YAW_LIMIT_RAD**<br>P06局部叠层 look_yaw_limit_rad<br>P06实验局部看向/下颌幅度上限；只影响颈头/下颌骨，不改变根位姿、移动或攻击数据。 | 0.45 → 0.45 | 34 remaining tests PASS:actual neck/jaw poses change; captured peer/attack/death suppress local controls; UI and GPU visual UNVERIFIED. | rad<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-presentation-p06-animation-preview_camera_position_m"></a>**PAR-PRESENTATION-P06-ANIMATION-PREVIEW_CAMERA_POSITION_M**<br>P06实验动画 preview_camera_position_m<br>P06初始低侧前方取景方向种子；实际正交跨度由当前母体静止骨架包络+既有身体厚度生成；不再是世界固定相机位置。 | Vector3(4, 1.5, 3) → Vector3(4, 1.5, 3) | 9 camera checks PASS: low oblique, all rest bones in frustum, follow, zoom/orbit/pan, TAB framing/F reset. GPU/visual UNVERIFIED. | m<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-presentation-p06-animation-preview_sun_degrees"></a>**PAR-PRESENTATION-P06-ANIMATION-PREVIEW_SUN_DEGREES**<br>P06实验动画 preview_sun_degrees<br>P06.1母体AnimationTree混合/实验显示；不改变战斗、运动或生命规则。 | Vector3(-55, -25, 0) → Vector3(-55, -25, 0) | Behavior uses Resource defaults:40 targeted checks PASS; independent scalar capture UNVERIFIED. | degrees<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-presentation-p06-animation-start_blend_s"></a>**PAR-PRESENTATION-P06-ANIMATION-START_BLEND_S**<br>P06实验动画 start_blend_s<br>P06.1母体AnimationTree混合/实验显示；不改变战斗、运动或生命规则。 | 0.12 → 0.12 | Behavior uses Resource defaults:40 targeted checks PASS; independent scalar capture UNVERIFIED. | s<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-presentation-p06-animation-stop_blend_s"></a>**PAR-PRESENTATION-P06-ANIMATION-STOP_BLEND_S**<br>P06实验动画 stop_blend_s<br>P06.1母体AnimationTree混合/实验显示；不改变战斗、运动或生命规则。 | 0.15 → 0.15 | Behavior uses Resource defaults:40 targeted checks PASS; independent scalar capture UNVERIFIED. | s<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-presentation-p06-animation-swim_axis_depth_m"></a>**PAR-PRESENTATION-P06-ANIMATION-SWIM_AXIS_DEPTH_M**<br>P06步行/水面修订 swim_axis_depth_m<br>仅P06：步行降速与低步频；水平水面姿态与头上半区/背/尾局部露出；不改其他状态运动速度。 | 0.025 → 0.025 | 25 posture checks PASS:walk/reverse0.700006m/s,cadence1.904954Hz;Shift5/.35m/s andswim4.5 preserved;surface head/tail referenceY .325 atwater.35; blended transitions. | m<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-presentation-p06-animation-swim_blend_s"></a>**PAR-PRESENTATION-P06-ANIMATION-SWIM_BLEND_S**<br>P06实验动画 swim_blend_s<br>P06.1母体AnimationTree混合/实验显示；不改变战斗、运动或生命规则。 | 0.30 → 0.30 | Behavior uses Resource defaults:40 targeted checks PASS; independent scalar capture UNVERIFIED. | s<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-presentation-p06-animation-swim_head_max_pitch_rad"></a>**PAR-PRESENTATION-P06-ANIMATION-SWIM_HEAD_MAX_PITCH_RAD**<br>P06嘴尖/蓄力突咬 swim_head_max_pitch_rad<br>仅旋转颈头使实测嘴尖达到既有水线，躯干背尾原摆放不变；攻击期间关闭此校正。 | 0.35 → 0.35 | Head-only test:raw tipY.3144367=>.35000005,30breathing samples maxerror8.34465e-8m;body/back/tail/modeltransform unchanged. | rad<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-presentation-p06-animation-swim_snout_tip_model_m"></a>**PAR-PRESENTATION-P06-ANIMATION-SWIM_SNOUT_TIP_MODEL_M**<br>P06嘴尖/蓄力突咬 swim_snout_tip_model_m<br>仅旋转颈头使实测嘴尖达到既有水线，躯干背尾原摆放不变；攻击期间关闭此校正。 | Vector3(-0.07709823, 0.39817619, -1.4000001) → Vector3(-0.07709823, 0.39817619, -1.4000001) | Head-only test:raw tipY.3144367=>.35000005,30breathing samples maxerror8.34465e-8m;body/back/tail/modeltransform unchanged. | m,modelrest space<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-presentation-p06-animation-swim_surface_color"></a>**PAR-PRESENTATION-P06-ANIMATION-SWIM_SURFACE_COLOR**<br>P06步行/水面修订 swim_surface_color<br>仅P06：步行降速与低步频；水平水面姿态与头上半区/背/尾局部露出；不改其他状态运动速度。 | Color(0.02, 0.25, 0.32, 0.45) → Color(0.02, 0.25, 0.32, 0.45) | 25 posture checks PASS:walk/reverse0.700006m/s,cadence1.904954Hz;Shift5/.35m/s andswim4.5 preserved;surface head/tail referenceY .325 atwater.35; blended transitions. | RGBA display color<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-presentation-p06-animation-swim_water_level_m"></a>**PAR-PRESENTATION-P06-ANIMATION-SWIM_WATER_LEVEL_M**<br>P06步行/水面修订 swim_water_level_m<br>仅P06：步行降速与低步频；水平水面姿态与头上半区/背/尾局部露出；不改其他状态运动速度。 | 0.35 → 0.35 | 25 posture checks PASS:walk/reverse0.700006m/s,cadence1.904954Hz;Shift5/.35m/s andswim4.5 preserved;surface head/tail referenceY .325 atwater.35; blended transitions. | m<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-presentation-p06-animation-turn_blend_s"></a>**PAR-PRESENTATION-P06-ANIMATION-TURN_BLEND_S**<br>P06实验动画 turn_blend_s<br>P06.1母体AnimationTree混合/实验显示；不改变战斗、运动或生命规则。 | 0.10 → 0.10 | Behavior uses Resource defaults:40 targeted checks PASS; independent scalar capture UNVERIFIED. | s<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-presentation-p06-animation-turn_idle_threshold_radps"></a>**PAR-PRESENTATION-P06-ANIMATION-TURN_IDLE_THRESHOLD_RADPS**<br>P06实验动画 turn_idle_threshold_radps<br>P06.1母体AnimationTree混合/实验显示；不改变战斗、运动或生命规则。 | 0.05 → 0.05 | Behavior uses Resource defaults:40 targeted checks PASS; independent scalar capture UNVERIFIED. | rad/s<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-presentation-p06-animation-wade_blend_s"></a>**PAR-PRESENTATION-P06-ANIMATION-WADE_BLEND_S**<br>P06实验动画 wade_blend_s<br>P06.1母体AnimationTree混合/实验显示；不改变战斗、运动或生命规则。 | 0.25 → 0.25 | Behavior uses Resource defaults:40 targeted checks PASS; independent scalar capture UNVERIFIED. | s<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-presentation-p06-animation-walk_cadence_hz"></a>**PAR-PRESENTATION-P06-ANIMATION-WALK_CADENCE_HZ**<br>P06步行/水面修订 walk_cadence_hz<br>仅P06：步行降速与低步频；水平水面姿态与头上半区/背/尾局部露出；不改其他状态运动速度。 | 1.25 → 1.25 | 25 posture checks PASS:walk/reverse0.700006m/s,cadence1.904954Hz;Shift5/.35m/s andswim4.5 preserved;surface head/tail referenceY .325 atwater.35; blended transitions. P13 slope W/S measured 0.684 and 0.706–0.707 m/s; the capped gait uses the P06 cadence formula. | Hz<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-presentation-p06-animation-walk_speed_mps"></a>**PAR-PRESENTATION-P06-ANIMATION-WALK_SPEED_MPS**<br>P06步行/水面修订 walk_speed_mps<br>仅P06：步行降速与低步频；水平水面姿态与头上半区/背/尾局部露出；不改其他状态运动速度。 | 0.7 → 0.7 | 25 posture checks PASS:walk/reverse0.700006m/s,cadence1.904954Hz;Shift5/.35m/s andswim4.5 preserved;surface head/tail referenceY .325 atwater.35; blended transitions. P13 slope W/S measured 0.684 and 0.706–0.707 m/s; the capped gait uses the P06 cadence formula. | m/s<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |
| <a id="par-presentation-p06-mother-animation-overrides"></a>**PAR-PRESENTATION-P06-MOTHER-ANIMATION-OVERRIDES**<br>P06反馈修订 metadata_overrides<br>保留原Motor移速；步幅/步频自适应、支撑脚锁定与P06独立片段修订，非生产平衡或完整坡地IK。 | N/A; P06 Resource overrides only, inherited P04 defaults unchanged → {"clips":{"bite_snap":{"output_version":"v7","visual_status":"UNVERIFIED_P06_USER_FEEDBACK_REVISION","technical_status":"VERIFIED_P06_975_BONE_SAMPLES_MAX_0.586MM_SINGLE_CLOSE","qu…（完整值见注册表） | TurnL/R v10/60fps now have6-bone directional curvature;390 heads max.586mm;sampled bendL12.7deg/R14.6deg. Old bite/swim straight v7 unchanged. | mixed: fps/rad/m/s/booleans; inherited clip timing unchanged<br>UNKNOWN | ↑按单位改变请求/几何/布局；无通用单调平衡结论<br>↓同上；不可据展示推导实际碰撞或正式设计 | PROPOSED / IMPLEMENTED |

### 类别 I

| ID／名称／用途 | 默认 → 当前实现 | 运行时有效值 | 单位／范围 | 增大／减小 | 设计／实现状态 |
|---|---|---|---|---|---|
| <a id="par-presentation-animal_visual-height_offset"></a>**PAR-PRESENTATION-ANIMAL_VISUAL-HEIGHT_OFFSET**<br>动物展示高度偏移<br>配置动物展示高度偏移；适用对象与分支见来源、使用条件和关联公式。 | 0.0 → 0.0 | Main/MotherPlaceholder/VisualRoot=-0.7; Main/EnemyPlaceholder/VisualRoot=-0.325 | m（按当前世界坐标约定）<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / OVERRIDDEN |
| <a id="par-presentation-animal_visual-horizontal_offset"></a>**PAR-PRESENTATION-ANIMAL_VISUAL-HORIZONTAL_OFFSET**<br>动物展示水平偏移<br>配置动物展示水平偏移；适用对象与分支见来源、使用条件和关联公式。 | Vector2.ZERO → Vector2.ZERO | Main/MotherPlaceholder/VisualRoot=Vector2(0, 0); Main/EnemyPlaceholder/VisualRoot=Vector2(0.0069, -0.1173) | 混合/世界坐标；分量见源属性语义<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / OVERRIDDEN |
| <a id="par-presentation-animal_visual-model_scale"></a>**PAR-PRESENTATION-ANIMAL_VISUAL-MODEL_SCALE**<br>动物展示模型缩放<br>配置动物展示模型缩放；适用对象与分支见来源、使用条件和关联公式。 | 1.0 → 1.0 | Main/MotherPlaceholder/VisualRoot=0.4; Main/EnemyPlaceholder/VisualRoot=0.002 | UNKNOWN<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / OVERRIDDEN |
| <a id="par-presentation-animal_visual-model_tint"></a>**PAR-PRESENTATION-ANIMAL_VISUAL-MODEL_TINT**<br>动物展示着色<br>配置动物展示着色；适用对象与分支见来源、使用条件和关联公式。 | Color.WHITE → Color.WHITE | Main/MotherPlaceholder/VisualRoot=Color(0.5, 0.85, 1, 1); Main/EnemyPlaceholder/VisualRoot=Color(1, 0.42, 0.18, 1) | RGBA分量<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / OVERRIDDEN |
| <a id="par-presentation-animal_visual-yaw_degrees"></a>**PAR-PRESENTATION-ANIMAL_VISUAL-YAW_DEGREES**<br>动物展示偏航角<br>配置动物展示偏航角；适用对象与分支见来源、使用条件和关联公式。 | 0.0 → 0.0 | Main/MotherPlaceholder/VisualRoot=180.0; Main/EnemyPlaceholder/VisualRoot=180.0 | degree<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / OVERRIDDEN |
| <a id="par-presentation-camera_rig-anticipation_seconds"></a>**PAR-PRESENTATION-CAMERA_RIG-ANTICIPATION_SECONDS**<br>运动前瞻时间<br>配置运动前瞻时间；适用对象与分支见来源、使用条件和关联公式。 | 0.6 → 0.6 | Main/CameraRig=0.6 | s<br>0.0…1.5 | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-presentation-camera_rig-attack_view_fov_degrees"></a>**PAR-PRESENTATION-CAMERA_RIG-ATTACK_VIEW_FOV_DEGREES**<br>咬击镜头目标视场角<br>跟随镜头进入咬击近景时扩宽画面。 | 82.0 → 82.0 | 三入口常规 75°，咬击满权重时 82°，拉回恢复 75°。实窗观感 UNVERIFIED。 | degree<br>50.0…100.0 | ↑咬击时纳入更宽的画面<br>↓收窄至常规视场角为止 | PROPOSED / VERIFIED |
| <a id="par-presentation-camera_rig-attack_view_hold_seconds"></a>**PAR-PRESENTATION-CAMERA_RIG-ATTACK_VIEW_HOLD_SECONDS**<br>咬击镜头回镜前停留<br>咬击结束到开始拉回的停留时长。 | 0.4 → 0.4 | 三入口逐帧看到收招后先停留约 0.4 s，再拉回。遮挡或切到俯视会结束停留。实窗观感 UNVERIFIED。 | s<br>0.0…2.0 | ↑更晚开始拉回<br>↓更早开始拉回 | PROPOSED / VERIFIED |
| <a id="par-presentation-camera_rig-attack_view_offset_m"></a>**PAR-PRESENTATION-CAMERA_RIG-ATTACK_VIEW_OFFSET_M**<br>咬击视角头后偏移<br>从头部拟合包络的顶部后缘上抬并后移镜头。 | Vector3(0.0, 0.65, 1.1) → Vector3(0.0, 0.65, 1.1) | 三入口满权重时镜头位于母鳄原点上方约 0.695 m、前方约 1.20 m。实窗观感 UNVERIFIED。 | m（母鳄局部 x/y/z）<br>UNKNOWN | ↑正 y 抬高，正 z 向后，正 x 向右<br>↓对应方向反向移动 | PROPOSED / VERIFIED |
| <a id="par-presentation-camera_rig-attack_view_pitch_degrees"></a>**PAR-PRESENTATION-CAMERA_RIG-ATTACK_VIEW_PITCH_DEGREES**<br>咬击视角俯角<br>在攻击近头镜头中朝母鳄前方轻微向下看。 | 8.0 → 8.0 | 三入口满权重实际读数约 8.01°–8.02°向下。 实窗观感 UNVERIFIED。 | degree<br>0.0…25.0 | ↑朝水面更低<br>↓更接近水平 | PROPOSED / VERIFIED |
| <a id="par-presentation-camera_rig-attack_view_return_seconds"></a>**PAR-PRESENTATION-CAMERA_RIG-ATTACK_VIEW_RETURN_SECONDS**<br>退出咬击视角时间<br>从开始拉回到恢复平常取景的过渡时长。 | 1.0 → 1.0 | 三入口从完整头后机位用 60 帧恢复常规臂长，采样频率为 60 Hz。实窗观感 UNVERIFIED。 | s<br>0.05…2.0 | ↑回归更慢<br>↓回归更快 | CONFIRMED：1.0 / VERIFIED |
| <a id="par-presentation-camera_rig-attack_view_transition_seconds"></a>**PAR-PRESENTATION-CAMERA_RIG-ATTACK_VIEW_TRANSITION_SECONDS**<br>进入咬击视角时间<br>咬击开始后进入近头取景的过渡时长。 | 1.0 → 1.0 | 三入口在生产咬击结束前到达头后机位，咬合期间吻尖拟合点入画。实窗观感 UNVERIFIED。 | s<br>0.05…2.0 | ↑进入更慢<br>↓进入更快 | CONFIRMED：1.0 / VERIFIED |
| <a id="par-presentation-camera_rig-body_screen_bottom"></a>**PAR-PRESENTATION-CAMERA_RIG-BODY_SCREEN_BOTTOM**<br>母体屏幕底部比例<br>配置母体屏幕底部比例；适用对象与分支见来源、使用条件和关联公式。 | 0.96 → 0.96 | 开场操作 / 完整开场 / 独立守护=0.96; Main/CameraRig=0.96 | UNKNOWN<br>0.6…1.0 | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-presentation-camera_rig-collision_margin"></a>**PAR-PRESENTATION-CAMERA_RIG-COLLISION_MARGIN**<br>碰撞查询安全边距<br>配置碰撞查询安全边距；适用对象与分支见来源、使用条件和关联公式。 | 0.12 → 0.12 | Main/CameraRig=0.12 | m（按当前世界坐标约定）<br>0.01…0.5 | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-presentation-camera_rig-collision_radius"></a>**PAR-PRESENTATION-CAMERA_RIG-COLLISION_RADIUS**<br>镜头扫掠球半径<br>配置镜头扫掠球半径；适用对象与分支见来源、使用条件和关联公式。 | 0.35 → 0.35 | Main/CameraRig=0.35 | m（按当前世界坐标约定）<br>0.1…1.0 | ↑扩大对应查询/到达/影响范围；不同用途对难度可能相反，按公式判断。<br>↓缩小对应范围；可能改变识别、退出证明或可达性。 | UNKNOWN / VERIFIED |
| <a id="par-presentation-camera_rig-default_profile"></a>**PAR-PRESENTATION-CAMERA_RIG-DEFAULT_PROFILE**<br>默认镜头距离/俯角/前探<br>配置默认镜头距离/俯角/前探；适用对象与分支见来源、使用条件和关联公式。 | Vector3(4.2, 0.0, 1.2) → Vector3(4.2, 0.0, 1.2) | 开场护送=Vector3(7.2, 0.0, 1.2); 开场操作 / 完整开场 / 独立守护=Vector3(4.2, 0.0, 1.2); Main/CameraRig=Vector3(4.2, 0, 1.2); 历史 O02 浅湾=Vector3(8.0, 0.0, 1.4); 历史 O06 护送=Vector3(11.0, 0.0, 1.4); 守护独立及接续预览=Vector3(4.2, 0.0, 1.2); 守护独立及接续预览=Vector3(4.2, 0.0, 1.2) | 混合/世界坐标；分量见源属性语义<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-presentation-camera_rig-extend_response"></a>**PAR-PRESENTATION-CAMERA_RIG-EXTEND_RESPONSE**<br>镜头伸臂响应系数<br>配置镜头伸臂响应系数；适用对象与分支见来源、使用条件和关联公式。 | 1.1 → 1.1 | Main/CameraRig=1.1 | UNKNOWN<br>0.1…10.0 | ↑相应速度/变化率/幅度更高；须区分控制输入、角色速度和反馈幅度。<br>↓相应变化更慢/更弱；实际结果还受限幅、状态、碰撞约束。 | UNKNOWN / VERIFIED |
| <a id="par-presentation-camera_rig-focus_height"></a>**PAR-PRESENTATION-CAMERA_RIG-FOCUS_HEIGHT**<br>镜头焦点高度<br>配置镜头焦点高度；适用对象与分支见来源、使用条件和关联公式。 | 0.1 → 0.1 | Main/CameraRig=0.1 | m（按当前世界坐标约定）<br>0.05…3.0 | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-presentation-camera_rig-follow_response"></a>**PAR-PRESENTATION-CAMERA_RIG-FOLLOW_RESPONSE**<br>跟随响应系数<br>配置跟随响应系数；适用对象与分支见来源、使用条件和关联公式。 | 2.0 → 2.0 | Main/CameraRig=2.0 | UNKNOWN<br>0.1…20.0 | ↑相应速度/变化率/幅度更高；须区分控制输入、角色速度和反馈幅度。<br>↓相应变化更慢/更弱；实际结果还受限幅、状态、碰撞约束。 | UNKNOWN / VERIFIED |
| <a id="par-presentation-camera_rig-forward_center_speed_degrees"></a>**PAR-PRESENTATION-CAMERA_RIG-FORWARD_CENTER_SPEED_DEGREES**<br>前进中水平回中速度<br>配置前进中水平回中速度；适用对象与分支见来源、使用条件和关联公式。 | 6.0 → 6.0 | Main/CameraRig=6.0 | degree/s<br>0.1…30.0 | ↑相应速度/变化率/幅度更高；须区分控制输入、角色速度和反馈幅度。<br>↓相应变化更慢/更弱；实际结果还受限幅、状态、碰撞约束。 | UNKNOWN / VERIFIED |
| <a id="par-presentation-camera_rig-forward_center_threshold"></a>**PAR-PRESENTATION-CAMERA_RIG-FORWARD_CENTER_THRESHOLD**<br>判定前进回中的速度门槛<br>配置判定前进回中的速度门槛；适用对象与分支见来源、使用条件和关联公式。 | 0.1 → 0.1 | Main/CameraRig=0.1 | UNKNOWN<br>0.01…1.0 | ↑抬高对应比较门槛；进入/退出和大于/小于判定不能混同。<br>↓降低比较门槛，可能更易触发或更难退出；详见源码条件。 | UNKNOWN / VERIFIED |
| <a id="par-presentation-camera_rig-framing_response"></a>**PAR-PRESENTATION-CAMERA_RIG-FRAMING_RESPONSE**<br>构图响应系数<br>配置构图响应系数；适用对象与分支见来源、使用条件和关联公式。 | 2.0 → 2.0 | Main/CameraRig=2.0 | UNKNOWN<br>0.1…10.0 | ↑相应速度/变化率/幅度更高；须区分控制输入、角色速度和反馈幅度。<br>↓相应变化更慢/更弱；实际结果还受限幅、状态、碰撞约束。 | UNKNOWN / VERIFIED |
| <a id="par-presentation-camera_rig-junction_profile"></a>**PAR-PRESENTATION-CAMERA_RIG-JUNCTION_PROFILE**<br>沉木区镜头距离/俯角/前探<br>配置沉木区镜头距离/俯角/前探；适用对象与分支见来源、使用条件和关联公式。 | Vector3(4.0, 2.0, 1.0) → Vector3(4.0, 2.0, 1.0) | Main/CameraRig=Vector3(4, 2, 1) | 混合/世界坐标；分量见源属性语义<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-presentation-camera_rig-lag_distance_ratio"></a>**PAR-PRESENTATION-CAMERA_RIG-LAG_DISTANCE_RATIO**<br>镜头跟随滞后比例上限<br>配置镜头跟随滞后比例上限；适用对象与分支见来源、使用条件和关联公式。 | 0.28 → 0.28 | Main/CameraRig=0.28 | m（按当前世界坐标约定）<br>0.05…0.5 | ↑扩大对应查询/到达/影响范围；不同用途对难度可能相反，按公式判断。<br>↓缩小对应范围；可能改变识别、退出证明或可达性。 | UNKNOWN / VERIFIED |
| <a id="par-presentation-camera_rig-lead_distance_ratio"></a>**PAR-PRESENTATION-CAMERA_RIG-LEAD_DISTANCE_RATIO**<br>镜头前探距离比例上限<br>配置镜头前探距离比例上限；适用对象与分支见来源、使用条件和关联公式。 | 0.18 → 0.18 | Main/CameraRig=0.18 | m（按当前世界坐标约定）<br>0.0…0.5 | ↑扩大对应查询/到达/影响范围；不同用途对难度可能相反，按公式判断。<br>↓缩小对应范围；可能改变识别、退出证明或可达性。 | UNKNOWN / VERIFIED |
| <a id="par-presentation-camera_rig-look_center_speed_degrees"></a>**PAR-PRESENTATION-CAMERA_RIG-LOOK_CENTER_SPEED_DEGREES**<br>静止水平回中速度<br>配置静止水平回中速度；适用对象与分支见来源、使用条件和关联公式。 | 20.0 → 20.0 | Main/CameraRig=20.0 | degree/s<br>1.0…60.0 | ↑相应速度/变化率/幅度更高；须区分控制输入、角色速度和反馈幅度。<br>↓相应变化更慢/更弱；实际结果还受限幅、状态、碰撞约束。 | UNKNOWN / VERIFIED |
| <a id="par-presentation-camera_rig-look_idle_seconds"></a>**PAR-PRESENTATION-CAMERA_RIG-LOOK_IDLE_SECONDS**<br>停止观察后回中等待<br>配置停止观察后回中等待；适用对象与分支见来源、使用条件和关联公式。 | 1.8 → 1.8 | Main/CameraRig=1.8 | s<br>0.0…5.0 | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-presentation-camera_rig-look_max_degrees"></a>**PAR-PRESENTATION-CAMERA_RIG-LOOK_MAX_DEGREES**<br>手动水平观察最大偏角<br>配置手动水平观察最大偏角；适用对象与分支见来源、使用条件和关联公式。 | 24.0 → 24.0 | Main/CameraRig=24.0 | degree<br>0.0…40.0 | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-presentation-camera_rig-look_pitch_center_speed_degrees"></a>**PAR-PRESENTATION-CAMERA_RIG-LOOK_PITCH_CENTER_SPEED_DEGREES**<br>垂直回中速度<br>配置垂直回中速度；适用对象与分支见来源、使用条件和关联公式。 | 3.0 → 3.0 | Main/CameraRig=3.0 | degree/s<br>0.1…20.0 | ↑相应速度/变化率/幅度更高；须区分控制输入、角色速度和反馈幅度。<br>↓相应变化更慢/更弱；实际结果还受限幅、状态、碰撞约束。 | UNKNOWN / VERIFIED |
| <a id="par-presentation-camera_rig-look_pitch_display_speed"></a>**PAR-PRESENTATION-CAMERA_RIG-LOOK_PITCH_DISPLAY_SPEED**<br>垂直显示角速度上限<br>配置垂直显示角速度上限；适用对象与分支见来源、使用条件和关联公式。 | 12.0 → 12.0 | Main/CameraRig=12.0 | degree/s<br>1.0…60.0 | ↑相应速度/变化率/幅度更高；须区分控制输入、角色速度和反馈幅度。<br>↓相应变化更慢/更弱；实际结果还受限幅、状态、碰撞约束。 | UNKNOWN / VERIFIED |
| <a id="par-presentation-camera_rig-look_pitch_max_degrees"></a>**PAR-PRESENTATION-CAMERA_RIG-LOOK_PITCH_MAX_DEGREES**<br>手动垂直观察最大偏角<br>配置手动垂直观察最大偏角；适用对象与分支见来源、使用条件和关联公式。 | 18.0 → 18.0 | Main/CameraRig=18.0 | degree<br>0.0…35.0 | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-presentation-camera_rig-look_pitch_response"></a>**PAR-PRESENTATION-CAMERA_RIG-LOOK_PITCH_RESPONSE**<br>垂直显示响应系数<br>配置垂直显示响应系数；适用对象与分支见来源、使用条件和关联公式。 | 4.0 → 4.0 | Main/CameraRig=4.0 | UNKNOWN<br>0.1…12.0 | ↑相应速度/变化率/幅度更高；须区分控制输入、角色速度和反馈幅度。<br>↓相应变化更慢/更弱；实际结果还受限幅、状态、碰撞约束。 | UNKNOWN / VERIFIED |
| <a id="par-presentation-camera_rig-look_pitch_speed_degrees"></a>**PAR-PRESENTATION-CAMERA_RIG-LOOK_PITCH_SPEED_DEGREES**<br>手动垂直观察速度<br>配置手动垂直观察速度；适用对象与分支见来源、使用条件和关联公式。 | 12.0 → 12.0 | Main/CameraRig=12.0 | degree/s<br>1.0…120.0 | ↑相应速度/变化率/幅度更高；须区分控制输入、角色速度和反馈幅度。<br>↓相应变化更慢/更弱；实际结果还受限幅、状态、碰撞约束。 | UNKNOWN / VERIFIED |
| <a id="par-presentation-camera_rig-look_speed_degrees"></a>**PAR-PRESENTATION-CAMERA_RIG-LOOK_SPEED_DEGREES**<br>手动水平观察速度<br>配置手动水平观察速度；适用对象与分支见来源、使用条件和关联公式。 | 70.0 → 70.0 | Main/CameraRig=70.0 | degree/s<br>1.0…120.0 | ↑相应速度/变化率/幅度更高；须区分控制输入、角色速度和反馈幅度。<br>↓相应变化更慢/更弱；实际结果还受限幅、状态、碰撞约束。 | UNKNOWN / VERIFIED |
| <a id="par-presentation-camera_rig-max_pitch_frame_seconds"></a>**PAR-PRESENTATION-CAMERA_RIG-MAX_PITCH_FRAME_SECONDS**<br>单显示帧俯仰计算时间上限<br>配置单显示帧俯仰计算时间上限；适用对象与分支见来源、使用条件和关联公式。 | 0.05 → 0.05 | Main/CameraRig=0.05 | s<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-presentation-camera_rig-mother_vertical_view_degrees"></a>**PAR-PRESENTATION-CAMERA_RIG-MOTHER_VERTICAL_VIEW_DEGREES**<br>游戏垂直视域总角度<br>配置游戏垂直视域总角度；适用对象与分支见来源、使用条件和关联公式。 | 140.0 → 140.0 | Main/CameraRig=140.0 | degree<br>90.0…170.0 | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-presentation-camera_rig-mother_view_degrees"></a>**PAR-PRESENTATION-CAMERA_RIG-MOTHER_VIEW_DEGREES**<br>游戏水平视域总角度<br>配置游戏水平视域总角度；适用对象与分支见来源、使用条件和关联公式。 | 160.0 → 160.0 | Main/CameraRig=160.0 | degree<br>100.0…179.0 | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-presentation-camera_rig-narrow_body_crop"></a>**PAR-PRESENTATION-CAMERA_RIG-NARROW_BODY_CROP**<br>窄区后半身裁切比例<br>配置窄区后半身裁切比例；适用对象与分支见来源、使用条件和关联公式。 | 0.5 → 0.5 | Main/CameraRig=0.5 | UNKNOWN<br>0.0…0.8 | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-presentation-camera_rig-nest_profile"></a>**PAR-PRESENTATION-CAMERA_RIG-NEST_PROFILE**<br>巢区镜头距离/俯角/前探<br>配置巢区镜头距离/俯角/前探；适用对象与分支见来源、使用条件和关联公式。 | Vector3(4.0, 0.0, 1.0) → Vector3(4.0, 0.0, 1.0) | Main/CameraRig=Vector3(4, 0, 1) | 混合/世界坐标；分量见源属性语义<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-presentation-camera_rig-obstruction_reserve"></a>**PAR-PRESENTATION-CAMERA_RIG-OBSTRUCTION_RESERVE**<br>镜头障碍预留缩臂长度<br>配置镜头障碍预留缩臂长度；适用对象与分支见来源、使用条件和关联公式。 | 0.7 → 0.7 | Main/CameraRig=0.7 | UNKNOWN<br>0.0…2.0 | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-presentation-camera_rig-pitch_degrees"></a>**PAR-PRESENTATION-CAMERA_RIG-PITCH_DEGREES**<br>镜头基础俯角<br>配置镜头基础俯角；适用对象与分支见来源、使用条件和关联公式。 | 20.0 → 20.0 | 开场操作 / 完整开场 / 独立守护=20; Main/CameraRig=20.0 | degree<br>10.0…80.0 | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-presentation-camera_rig-profile_response"></a>**PAR-PRESENTATION-CAMERA_RIG-PROFILE_RESPONSE**<br>区域镜头配置响应系数<br>配置区域镜头配置响应系数；适用对象与分支见来源、使用条件和关联公式。 | 1.4 → 1.4 | Main/CameraRig=1.4 | UNKNOWN<br>0.1…20.0 | ↑相应速度/变化率/幅度更高；须区分控制输入、角色速度和反馈幅度。<br>↓相应变化更慢/更弱；实际结果还受限幅、状态、碰撞约束。 | UNKNOWN / VERIFIED |
| <a id="par-presentation-camera_rig-release_delay"></a>**PAR-PRESENTATION-CAMERA_RIG-RELEASE_DELAY**<br>离开遮挡后伸臂等待<br>配置离开遮挡后伸臂等待；适用对象与分支见来源、使用条件和关联公式。 | 0.3 → 0.3 | Main/CameraRig=0.3 | s<br>0.0…2.0 | ↑相应动作/更新更迟或更少；与其他阶段总时长同时约束。<br>↓更早/更频繁；不保证能绕过其他冷却或释放门槛。 | UNKNOWN / VERIFIED |
| <a id="par-presentation-camera_rig-retract_response"></a>**PAR-PRESENTATION-CAMERA_RIG-RETRACT_RESPONSE**<br>镜头缩臂响应系数<br>配置镜头缩臂响应系数；适用对象与分支见来源、使用条件和关联公式。 | 4.0 → 4.0 | Main/CameraRig=4.0 | UNKNOWN<br>0.1…30.0 | ↑相应速度/变化率/幅度更高；须区分控制输入、角色速度和反馈幅度。<br>↓相应变化更慢/更弱；实际结果还受限幅、状态、碰撞约束。 | UNKNOWN / VERIFIED |
| <a id="par-presentation-camera_rig-return_profile"></a>**PAR-PRESENTATION-CAMERA_RIG-RETURN_PROFILE**<br>返回镜头距离/俯角/前探<br>配置返回镜头距离/俯角/前探；适用对象与分支见来源、使用条件和关联公式。 | Vector3(4.2, 0.0, 1.2) → Vector3(4.2, 0.0, 1.2) | Main/CameraRig=Vector3(4.2, 0, 1.2) | 混合/世界坐标；分量见源属性语义<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-presentation-camera_rig-root_profile"></a>**PAR-PRESENTATION-CAMERA_RIG-ROOT_PROFILE**<br>暗渠镜头距离/俯角/前探<br>配置暗渠镜头距离/俯角/前探；适用对象与分支见来源、使用条件和关联公式。 | Vector3(1.1, 0.0, 0.2) → Vector3(1.1, 0.0, 0.2) | Main/CameraRig=Vector3(1.1, 0, 0.2) | 混合/世界坐标；分量见源属性语义<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-presentation-camera_rig-rotation_response"></a>**PAR-PRESENTATION-CAMERA_RIG-ROTATION_RESPONSE**<br>朝向跟随响应系数<br>配置朝向跟随响应系数；适用对象与分支见来源、使用条件和关联公式。 | 1.2 → 1.2 | Main/CameraRig=1.2 | UNKNOWN<br>0.1…20.0 | ↑相应速度/变化率/幅度更高；须区分控制输入、角色速度和反馈幅度。<br>↓相应变化更慢/更弱；实际结果还受限幅、状态、碰撞约束。 | UNKNOWN / VERIFIED |
| <a id="par-presentation-camera_rig-search_profile"></a>**PAR-PRESENTATION-CAMERA_RIG-SEARCH_PROFILE**<br>强敌岸域镜头距离/俯角/前探<br>配置强敌岸域镜头距离/俯角/前探；适用对象与分支见来源、使用条件和关联公式。 | Vector3(4.3, 0.0, 1.2) → Vector3(4.3, 0.0, 1.2) | Main/CameraRig=Vector3(4.3, 0, 1.2) | 混合/世界坐标；分量见源属性语义<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-presentation-camera_rig-teleport_distance"></a>**PAR-PRESENTATION-CAMERA_RIG-TELEPORT_DISTANCE**<br>镜头判定重置的位移门槛<br>配置镜头判定重置的位移门槛；适用对象与分支见来源、使用条件和关联公式。 | 8.0 → 8.0 | Main/CameraRig=8.0 | 端口号<br>1.0…50.0 | ↑N/A（编码/选择值，不能按大或小调平衡）<br>↓N/A（编码/选择值，不能按大或小调平衡） | UNKNOWN / VERIFIED |
| <a id="par-presentation-camera_rig-water_profile"></a>**PAR-PRESENTATION-CAMERA_RIG-WATER_PROFILE**<br>开阔水道镜头距离/俯角/前探<br>配置开阔水道镜头距离/俯角/前探；适用对象与分支见来源、使用条件和关联公式。 | Vector3(4.5, 0.0, 1.4) → Vector3(4.5, 0.0, 1.4) | Main/CameraRig=Vector3(4.5, 0, 1.4) | 混合/世界坐标；分量见源属性语义<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-presentation-debug_overlay-panel_offset"></a>**PAR-PRESENTATION-DEBUG_OVERLAY-PANEL_OFFSET**<br>调试界面边距<br>配置调试界面边距；适用对象与分支见来源、使用条件和关联公式。 | Vector2(16, 16) → Vector2(16, 16) | Main/DebugOverlay=Vector2(16, 16) | 混合/世界坐标；分量见源属性语义<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-presentation-engine-camera_fov"></a>**PAR-PRESENTATION-ENGINE-CAMERA_FOV**<br>主镜头启动视场角属性<br>场景未显式覆盖此属性，隔离启动读取到75；投影视口还影响实际横纵角宽 | UNKNOWN（项目未显式配置；当前实现列为启动读取结果，非默认值的独立证明） → 75.0 | 75.0 | degree（轴由keep_aspect决定）<br>UNKNOWN | ↑扩大对应查询/到达/影响范围；不同用途对难度可能相反，按公式判断。<br>↓缩小对应范围；可能改变识别、退出证明或可达性。 | UNKNOWN / VERIFIED |
| <a id="par-presentation-guard-death-slow-motion-rate"></a>**PAR-PRESENTATION-GUARD-DEATH-SLOW-MOTION-RATE**<br>守护死亡特写结束速度<br>死亡动作随播放进度从原速渐降至特写结束速度。 | 0.35 → 0.35 | 独立和合场守护使用 0.35 倍作为曲线末端。 | ratio<br>0.1…1.0 | ↑结束速度更接近原速。<br>↓渐慢更明显，特写播完需要更久。 | PROPOSED / VERIFIED |
| <a id="par-presentation-guard-death-tint-color"></a>**PAR-PRESENTATION-GUARD-DEATH-TINT-COLOR**<br>守护死亡特写橙色叠层<br>让橙色全屏叠层随死亡回放加深，并在末姿保持半透明。 | RGBA (0.90, 0.30, 0.05, 0.22) → RGBA (0.90, 0.30, 0.05, 0.22) | 叠层由全透明渐至 22% 不透明，随末姿保持至重开。 | RGBA<br>N/A…N/A | ↑提高 A 通道会加深末姿上的橙色。<br>↓降低 A 通道会让底下的画面更清楚。 | PROPOSED / VERIFIED |
| <a id="par-presentation-main-albedo_color-bf591114f4"></a>**PAR-PRESENTATION-MAIN-ALBEDO_COLOR-BF591114F4**<br>场景属性：albedo_color<br>配置SubResource/Mat_mother的albedo_color；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → Color(0.06, 0.25, 0.4, 1) | UNVERIFIED | RGBA分量<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-presentation-main-albedo_color-d4c6a6c7c6"></a>**PAR-PRESENTATION-MAIN-ALBEDO_COLOR-D4C6A6C7C6**<br>场景属性：albedo_color<br>配置SubResource/Mat_ground的albedo_color；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → Color(0.035, 0.12, 0.18, 1) | UNVERIFIED | RGBA分量<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-presentation-main-albedo_color-e55f5c006e"></a>**PAR-PRESENTATION-MAIN-ALBEDO_COLOR-E55F5C006E**<br>场景属性：albedo_color<br>配置SubResource/Mat_threat的albedo_color；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → Color(0.92, 0.28, 0.055, 1) | UNVERIFIED | RGBA分量<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-presentation-main-billboard-50de154802"></a>**PAR-PRESENTATION-MAIN-BILLBOARD-50DE154802**<br>场景属性：billboard<br>配置OffspringWarning的billboard；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → 1 | UNVERIFIED | UNKNOWN<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-presentation-main-current-5e4202a2e4"></a>**PAR-PRESENTATION-MAIN-CURRENT-5E4202A2E4**<br>场景属性：current<br>配置MainCamera的current；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → true | UNVERIFIED | N/A（开关）<br>N/A…N/A | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-presentation-main-font_size-be316362b9"></a>**PAR-PRESENTATION-MAIN-FONT_SIZE-BE316362B9**<br>场景属性：font_size<br>配置OffspringWarning的font_size；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → 48 | UNVERIFIED | UNKNOWN<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-presentation-main-height_offset-3d16895511"></a>**PAR-PRESENTATION-MAIN-HEIGHT_OFFSET-3D16895511**<br>动物展示高度偏移<br>配置动物展示高度偏移；适用对象与分支见来源、使用条件和关联公式。 | 0.0 → -0.7 | UNVERIFIED | m（按当前世界坐标约定）<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / OVERRIDDEN |
| <a id="par-presentation-main-height_offset-945213ff1f"></a>**PAR-PRESENTATION-MAIN-HEIGHT_OFFSET-945213FF1F**<br>动物展示高度偏移<br>配置动物展示高度偏移；适用对象与分支见来源、使用条件和关联公式。 | 0.0 → -0.325 | UNVERIFIED | m（按当前世界坐标约定）<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / OVERRIDDEN |
| <a id="par-presentation-main-horizontal_offset-5ef424b766"></a>**PAR-PRESENTATION-MAIN-HORIZONTAL_OFFSET-5EF424B766**<br>动物展示水平偏移<br>配置动物展示水平偏移；适用对象与分支见来源、使用条件和关联公式。 | Vector2.ZERO → Vector2(0.0069, -0.1173) | UNVERIFIED | 混合/世界坐标；分量见源属性语义<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / OVERRIDDEN |
| <a id="par-presentation-main-light_energy-4b0b6ab885"></a>**PAR-PRESENTATION-MAIN-LIGHT_ENERGY-4B0B6AB885**<br>场景属性：light_energy<br>配置Sun的light_energy；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → 1.6 | UNVERIFIED | UNKNOWN<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-presentation-main-margin-d7b9dc5ba3"></a>**PAR-PRESENTATION-MAIN-MARGIN-D7B9DC5BA3**<br>场景属性：margin<br>配置CameraRig/SpringArm3D的margin；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → 0.12 | UNVERIFIED | UNKNOWN<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-presentation-main-model_scale-78eea70e5a"></a>**PAR-PRESENTATION-MAIN-MODEL_SCALE-78EEA70E5A**<br>动物展示模型缩放<br>配置动物展示模型缩放；适用对象与分支见来源、使用条件和关联公式。 | 1.0 → 0.4 | UNVERIFIED | UNKNOWN<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / OVERRIDDEN |
| <a id="par-presentation-main-model_scale-e534d7d139"></a>**PAR-PRESENTATION-MAIN-MODEL_SCALE-E534D7D139**<br>动物展示模型缩放<br>配置动物展示模型缩放；适用对象与分支见来源、使用条件和关联公式。 | 1.0 → 0.002 | UNVERIFIED | UNKNOWN<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / OVERRIDDEN |
| <a id="par-presentation-main-model_tint-0895af1079"></a>**PAR-PRESENTATION-MAIN-MODEL_TINT-0895AF1079**<br>动物展示着色<br>配置动物展示着色；适用对象与分支见来源、使用条件和关联公式。 | Color.WHITE → Color(0.5, 0.85, 1, 1) | UNVERIFIED | RGBA分量<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / OVERRIDDEN |
| <a id="par-presentation-main-model_tint-a66c4b0b51"></a>**PAR-PRESENTATION-MAIN-MODEL_TINT-A66C4B0B51**<br>动物展示着色<br>配置动物展示着色；适用对象与分支见来源、使用条件和关联公式。 | Color.WHITE → Color(1, 0.42, 0.18, 1) | UNVERIFIED | RGBA分量<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / OVERRIDDEN |
| <a id="par-presentation-main-modulate-1a48cac927"></a>**PAR-PRESENTATION-MAIN-MODULATE-1A48CAC927**<br>场景属性：modulate<br>配置OffspringWarning的modulate；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → Color(1, 0.4, 0.1, 1) | UNVERIFIED | RGBA分量<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-presentation-main-roughness-9cf6f2a950"></a>**PAR-PRESENTATION-MAIN-ROUGHNESS-9CF6F2A950**<br>材质粗糙程度<br>配置材质粗糙程度；适用对象与分支见来源、使用条件和关联公式。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → 0.75 | UNVERIFIED | 无量纲（含比例/权重/门槛，非全部0–1）<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-presentation-main-roughness-e2b2581158"></a>**PAR-PRESENTATION-MAIN-ROUGHNESS-E2B2581158**<br>材质粗糙程度<br>配置材质粗糙程度；适用对象与分支见来源、使用条件和关联公式。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → 0.6 | UNVERIFIED | 无量纲（含比例/权重/门槛，非全部0–1）<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-presentation-main-roughness-e96bad7c2c"></a>**PAR-PRESENTATION-MAIN-ROUGHNESS-E96BAD7C2C**<br>材质粗糙程度<br>配置材质粗糙程度；适用对象与分支见来源、使用条件和关联公式。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → 0.6 | UNVERIFIED | 无量纲（含比例/权重/门槛，非全部0–1）<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-presentation-main-spring_length-65e8120f16"></a>**PAR-PRESENTATION-MAIN-SPRING_LENGTH-65E8120F16**<br>场景属性：spring_length<br>配置CameraRig/SpringArm3D的spring_length；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → 10.0 | UNVERIFIED | UNKNOWN<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-presentation-main-transform-0045747551"></a>**PAR-PRESENTATION-MAIN-TRANSFORM-0045747551**<br>场景属性：transform<br>配置OffspringWarning的transform；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 1.5, 5) | UNVERIFIED | 混合/世界坐标；分量见源属性语义<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-presentation-main-transform-1e65e56a36"></a>**PAR-PRESENTATION-MAIN-TRANSFORM-1E65E56A36**<br>场景属性：transform<br>配置CameraRig/SpringArm3D的transform；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → Transform3D(1, 0, 0, 0, 0.64278764, 0.76604444, 0, -0.76604444, 0.64278764, 0, 0, 0) | UNVERIFIED | 混合/世界坐标；分量见源属性语义<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-presentation-main-transform-3ea305f63b"></a>**PAR-PRESENTATION-MAIN-TRANSFORM-3EA305F63B**<br>场景属性：transform<br>配置MainCamera的transform；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → Transform3D(1, 0, 0, 0, 0.8525245, 0.52268726, 0, -0.52268726, 0.8525245, 0, 25.657455, 19.761581) | UNVERIFIED | 混合/世界坐标；分量见源属性语义<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-presentation-main-transform-56d815b05f"></a>**PAR-PRESENTATION-MAIN-TRANSFORM-56D815B05F**<br>场景属性：transform<br>配置Ground的transform；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, -0.24, 0) | UNVERIFIED | 混合/世界坐标；分量见源属性语义<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-presentation-main-transform-6e16afe188"></a>**PAR-PRESENTATION-MAIN-TRANSFORM-6E16AFE188**<br>场景属性：transform<br>配置Offspring1Placeholder的transform；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, -1, 0.22, 4.8) | UNVERIFIED | 混合/世界坐标；分量见源属性语义<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-presentation-main-transform-8c4e803ea4"></a>**PAR-PRESENTATION-MAIN-TRANSFORM-8C4E803EA4**<br>场景属性：transform<br>配置EnemyPlaceholder的transform；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 4.5, 0.42, -3) | UNVERIFIED | 混合/世界坐标；分量见源属性语义<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-presentation-main-transform-ac079de7ae"></a>**PAR-PRESENTATION-MAIN-TRANSFORM-AC079DE7AE**<br>场景属性：transform<br>配置Sun的transform；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → Transform3D(0.90044713, 0.31202516, -0.3030434, 0, 0.6967067, 0.7173561, 0.43496552, -0.64594126, 0.6273476, 0, 0, 0) | UNVERIFIED | 混合/世界坐标；分量见源属性语义<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-presentation-main-transform-bc6c1d87e2"></a>**PAR-PRESENTATION-MAIN-TRANSFORM-BC6C1D87E2**<br>场景属性：transform<br>配置MotherPlaceholder的transform；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0.35, 2.3) | UNVERIFIED | 混合/世界坐标；分量见源属性语义<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-presentation-main-transform-d952d2b8b3"></a>**PAR-PRESENTATION-MAIN-TRANSFORM-D952D2B8B3**<br>场景属性：transform<br>配置MotherPlaceholder/VisualRoot的transform；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → Transform3D(-0.4, 0, -3.4969112e-08, 0, 0.4, 0, 3.4969112e-08, 0, -0.4, 0, -0.7, 0) | UNVERIFIED | 混合/世界坐标；分量见源属性语义<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-presentation-main-transform-e5c3ae4a3b"></a>**PAR-PRESENTATION-MAIN-TRANSFORM-E5C3AE4A3B**<br>场景属性：transform<br>配置Offspring2Placeholder的transform；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0.22, 5.2) | UNVERIFIED | 混合/世界坐标；分量见源属性语义<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-presentation-main-transform-fa96dac791"></a>**PAR-PRESENTATION-MAIN-TRANSFORM-FA96DAC791**<br>场景属性：transform<br>配置EnemyPlaceholder/VisualRoot的transform；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → Transform3D(-0.002, 0, -1.7484555e-10, 0, 0.002, 0, 1.7484555e-10, 0, -0.002, 0.0069, -0.325, -0.1173) | UNVERIFIED | 混合/世界坐标；分量见源属性语义<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-presentation-main-yaw_degrees-34101e1722"></a>**PAR-PRESENTATION-MAIN-YAW_DEGREES-34101E1722**<br>动物展示偏航角<br>配置动物展示偏航角；适用对象与分支见来源、使用条件和关联公式。 | 0.0 → 180.0 | UNVERIFIED | degree<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / OVERRIDDEN |
| <a id="par-presentation-main-yaw_degrees-6c7fbf566f"></a>**PAR-PRESENTATION-MAIN-YAW_DEGREES-6C7FBF566F**<br>动物展示偏航角<br>配置动物展示偏航角；适用对象与分支见来源、使用条件和关联公式。 | 0.0 → 180.0 | UNVERIFIED | degree<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / OVERRIDDEN |
| <a id="par-presentation-objective_ui-panel_bottom_margin"></a>**PAR-PRESENTATION-OBJECTIVE_UI-PANEL_BOTTOM_MARGIN**<br>目标面板下边距<br>配置目标面板下边距；适用对象与分支见来源、使用条件和关联公式。 | 104.0 → 104.0 | Main/ObjectiveUI=104.0 | UNKNOWN<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-presentation-objective_ui-panel_height"></a>**PAR-PRESENTATION-OBJECTIVE_UI-PANEL_HEIGHT**<br>目标面板高度<br>配置目标面板高度；适用对象与分支见来源、使用条件和关联公式。 | 80.0 → 80.0 | Main/ObjectiveUI=80.0 | m（按当前世界坐标约定）<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-presentation-opening-alarm-push-seconds"></a>**PAR-PRESENTATION-OPENING-ALARM-PUSH-SECONDS**<br>白木警报推镜时长<br>从实时跟随镜头推近幼体和蜥，蜥到位时即时交回跟随。 | 5.6 → 5.6 | 5.6 s。镜头先行，蜥的出场延迟由原路线和游速推导。完成推镜后仍在蜥就位同帧交回跟随。 | s<br>UNKNOWN | ↑推镜更慢<br>↓推镜更快 | PROPOSED / IMPLEMENTED |
| <a id="par-presentation-opening-escort-camera-extra-arm-m"></a>**PAR-PRESENTATION-OPENING-ESCORT-CAMERA-EXTRA-ARM-M**<br>开场护送镜头加宽的目标臂长<br>五只幼体领路时，增加已有跟随镜头的目标臂长。 | 3.0 → 3.0 | 目标臂长 4.2 + 3.0 = 7.2 m；实际收缩和窗口构图 UNVERIFIED。 | m<br>UNKNOWN | ↑UNKNOWN<br>↓UNKNOWN | PROPOSED / IMPLEMENTED |
| <a id="par-presentation-opening-forward-dim-fade-seconds"></a>**PAR-PRESENTATION-OPENING-FORWARD-DIM-FADE-SECONDS**<br>开场教学暗层渐变时长<br>前进和咬合教学暂停都使用同样的暗层渐入和渐出时长。 | 0.4 → 0.4 | 使用正弦缓动。切回或到位后先留一帧，再用 0.4 s 渐暗。对应操作立即恢复，暗层在 0.4 s 内退去。 | s<br>UNKNOWN | ↑渐变更慢<br>↓渐变更快 | PROPOSED / IMPLEMENTED |
| <a id="par-presentation-opening-forward-dim-opacity"></a>**PAR-PRESENTATION-OPENING-FORWARD-DIM-OPACITY**<br>开场教学暗层不透明度<br>前进和咬合教学暂停时将整幅画面压暗，保留教学字幕的原亮度。 | 0.55 → 0.55 | 切回母鳄暂停及母鳄到达咬合位暂停共用此峰值。恢复时从当前透明度淡出，重开或离场清理。 | normalized opacity<br>0.0…1.0 | ↑底图变暗<br>↓保留更多底图亮度 | PROPOSED / IMPLEMENTED |
| <a id="par-presentation-opening-junction-lookback-blend-seconds"></a>**PAR-PRESENTATION-OPENING-JUNCTION-LOOKBACK-BLEND-SECONDS**<br>避难湾回望的单侧过渡时长<br>控制从跟随转向回望及回到跟随各自的过渡时长。 | 1.25 → 1.25 | 两侧各 1.25 s。回镜等实际到位，正常回放中的稳定取景会延长。窗口观感 UNVERIFIED。 | s<br>UNKNOWN | ↑UNKNOWN<br>↓UNKNOWN | PROPOSED / VERIFIED |
| <a id="par-presentation-opening-junction-lookback-camera-offset"></a>**PAR-PRESENTATION-OPENING-JUNCTION-LOOKBACK-CAMERA-OFFSET**<br>避难湾回望取景偏移<br>从豹眼与回程洞口的中点向西抬高并退开布置取景位置。 | [-3.5,4.6,8] → [-3.5,4.6,8] | 提前到湾内回望后，回放仍确认豹和回程洞口进入取景，豹与镜头间无遮挡。 | m<br>UNKNOWN | ↑UNKNOWN<br>↓UNKNOWN | PROPOSED / VERIFIED |
| <a id="par-presentation-opening-rescue-alarm-caption-pixel-size"></a>**PAR-PRESENTATION-OPENING-RESCUE-ALARM-CAPTION-PIXEL-SIZE**<br>白木警报字幕字像素尺寸<br>历史头顶字幕尺寸。当前可用 F1 查看屏幕字母 A。 | 0.009 → N/A，已停用 | 历史头顶字幕尺寸。当前可用 F1 查看屏幕字母 A。 | m/pixel<br>UNKNOWN | ↑世界空间字幕加大<br>↓世界空间字幕缩小 | DEPRECATED / NOT_IMPLEMENTED |
| <a id="par-presentation-opening-rescue-body-screen-bottom"></a>**PAR-PRESENTATION-OPENING-RESCUE-BODY-SCREEN-BOTTOM**<br>白木救援母体取景下沿<br>历史开场常规跟随取景下沿。开场现继承 CameraRig 的共用值。 | 0.76 → N/A，已停用 | 原覆盖不再运行，开场现读取共享下沿 0.96。 | normalized screen y<br>UNKNOWN | ↑母体排在更靠画面下边<br>↓角色与动作更靠画面中央 | DEPRECATED / NOT_IMPLEMENTED |
| <a id="par-presentation-opening-rescue-tegu-visual-scale"></a>**PAR-PRESENTATION-OPENING-RESCUE-TEGU-VISUAL-SCALE**<br>白木蜥骨架展示倍率<br>沿用 Main 的当前展示量级。只缩放开场展示骨架。 | 1.3 → 1.3 | 独立开场键盘场景回归覆盖行为；节奏和观感由设计者验收（UNVERIFIED）。 | ratio<br>UNKNOWN | ↑画面中的蜥更大<br>↓画面中的蜥更小 | PROPOSED / IMPLEMENTED |

### 类别 J

| ID／名称／用途 | 默认 → 当前实现 | 运行时有效值 | 单位／范围 | 增大／减小 | 设计／实现状态 |
|---|---|---|---|---|---|
| <a id="par-asset-params_-03baefe4d8"></a>**PAR-ASSET-PARAMS_-03BAEFE4D8**<br>资源导入：<br>源资源导入选项；不把压缩模式、索引和开关作为伤害/难度参数 | N/A（源资源记录；不是脚本默认） → UNKNOWN | N/A（源资源配置/关键帧元数据；非游戏运行测量） | N/A/专用编码<br>UNKNOWN | ↑专用数值须结合使用分支/公式分析，不推断统一效果。<br>↓同上；修改前核对依赖。 | UNKNOWN / VERIFIED |
| <a id="par-asset-params_-182da62cd0"></a>**PAR-ASSET-PARAMS_-182DA62CD0**<br>资源导入：<br>源资源导入选项；不把压缩模式、索引和开关作为伤害/难度参数 | N/A（源资源记录；不是脚本默认） → UNKNOWN | N/A（源资源配置/关键帧元数据；非游戏运行测量） | N/A/专用编码<br>UNKNOWN | ↑专用数值须结合使用分支/公式分析，不推断统一效果。<br>↓同上；修改前核对依赖。 | UNKNOWN / VERIFIED |
| <a id="par-asset-params_-1866d0af05"></a>**PAR-ASSET-PARAMS_-1866D0AF05**<br>资源导入：<br>源资源导入选项；不把压缩模式、索引和开关作为伤害/难度参数 | N/A（源资源记录；不是脚本默认） → UNKNOWN | N/A（源资源配置/关键帧元数据；非游戏运行测量） | N/A/专用编码<br>UNKNOWN | ↑专用数值须结合使用分支/公式分析，不推断统一效果。<br>↓同上；修改前核对依赖。 | UNKNOWN / VERIFIED |
| <a id="par-asset-params_-233a0d3d1e"></a>**PAR-ASSET-PARAMS_-233A0D3D1E**<br>资源导入：<br>源资源导入选项；不把压缩模式、索引和开关作为伤害/难度参数 | N/A（源资源记录；不是脚本默认） → UNKNOWN | N/A（源资源配置/关键帧元数据；非游戏运行测量） | N/A/专用编码<br>UNKNOWN | ↑专用数值须结合使用分支/公式分析，不推断统一效果。<br>↓同上；修改前核对依赖。 | UNKNOWN / VERIFIED |
| <a id="par-asset-params_-244b55a581"></a>**PAR-ASSET-PARAMS_-244B55A581**<br>资源导入：<br>源资源导入选项；不把压缩模式、索引和开关作为伤害/难度参数 | N/A（源资源记录；不是脚本默认） → UNKNOWN | N/A（源资源配置/关键帧元数据；非游戏运行测量） | N/A/专用编码<br>UNKNOWN | ↑专用数值须结合使用分支/公式分析，不推断统一效果。<br>↓同上；修改前核对依赖。 | UNKNOWN / VERIFIED |
| <a id="par-asset-params_-2880761aef"></a>**PAR-ASSET-PARAMS_-2880761AEF**<br>资源导入：<br>源资源导入选项；不把压缩模式、索引和开关作为伤害/难度参数 | N/A（源资源记录；不是脚本默认） → UNKNOWN | N/A（源资源配置/关键帧元数据；非游戏运行测量） | N/A/专用编码<br>UNKNOWN | ↑专用数值须结合使用分支/公式分析，不推断统一效果。<br>↓同上；修改前核对依赖。 | UNKNOWN / VERIFIED |
| <a id="par-asset-params_-3f6c14c36c"></a>**PAR-ASSET-PARAMS_-3F6C14C36C**<br>资源导入：<br>源资源导入选项；不把压缩模式、索引和开关作为伤害/难度参数 | N/A（源资源记录；不是脚本默认） → UNKNOWN | N/A（源资源配置/关键帧元数据；非游戏运行测量） | N/A/专用编码<br>UNKNOWN | ↑专用数值须结合使用分支/公式分析，不推断统一效果。<br>↓同上；修改前核对依赖。 | UNKNOWN / VERIFIED |
| <a id="par-asset-params_-558ed9079d"></a>**PAR-ASSET-PARAMS_-558ED9079D**<br>资源导入：<br>源资源导入选项；不把压缩模式、索引和开关作为伤害/难度参数 | N/A（源资源记录；不是脚本默认） → UNKNOWN | N/A（源资源配置/关键帧元数据；非游戏运行测量） | N/A/专用编码<br>UNKNOWN | ↑专用数值须结合使用分支/公式分析，不推断统一效果。<br>↓同上；修改前核对依赖。 | UNKNOWN / VERIFIED |
| <a id="par-asset-params_-6b6300410a"></a>**PAR-ASSET-PARAMS_-6B6300410A**<br>资源导入：<br>源资源导入选项；不把压缩模式、索引和开关作为伤害/难度参数 | N/A（源资源记录；不是脚本默认） → UNKNOWN | N/A（源资源配置/关键帧元数据；非游戏运行测量） | N/A/专用编码<br>UNKNOWN | ↑专用数值须结合使用分支/公式分析，不推断统一效果。<br>↓同上；修改前核对依赖。 | UNKNOWN / VERIFIED |
| <a id="par-asset-params_-76a1321cef"></a>**PAR-ASSET-PARAMS_-76A1321CEF**<br>资源导入：<br>源资源导入选项；不把压缩模式、索引和开关作为伤害/难度参数 | N/A（源资源记录；不是脚本默认） → UNKNOWN | N/A（源资源配置/关键帧元数据；非游戏运行测量） | N/A/专用编码<br>UNKNOWN | ↑专用数值须结合使用分支/公式分析，不推断统一效果。<br>↓同上；修改前核对依赖。 | UNKNOWN / VERIFIED |
| <a id="par-asset-params_-794d34c08d"></a>**PAR-ASSET-PARAMS_-794D34C08D**<br>资源导入：<br>源资源导入选项；不把压缩模式、索引和开关作为伤害/难度参数 | N/A（源资源记录；不是脚本默认） → UNKNOWN | N/A（源资源配置/关键帧元数据；非游戏运行测量） | N/A/专用编码<br>UNKNOWN | ↑专用数值须结合使用分支/公式分析，不推断统一效果。<br>↓同上；修改前核对依赖。 | UNKNOWN / VERIFIED |
| <a id="par-asset-params_-81daeea760"></a>**PAR-ASSET-PARAMS_-81DAEEA760**<br>资源导入：<br>源资源导入选项；不把压缩模式、索引和开关作为伤害/难度参数 | N/A（源资源记录；不是脚本默认） → UNKNOWN | N/A（源资源配置/关键帧元数据；非游戏运行测量） | N/A/专用编码<br>UNKNOWN | ↑专用数值须结合使用分支/公式分析，不推断统一效果。<br>↓同上；修改前核对依赖。 | UNKNOWN / VERIFIED |
| <a id="par-asset-params_-834c26d9bd"></a>**PAR-ASSET-PARAMS_-834C26D9BD**<br>资源导入：<br>源资源导入选项；不把压缩模式、索引和开关作为伤害/难度参数 | N/A（源资源记录；不是脚本默认） → UNKNOWN | N/A（源资源配置/关键帧元数据；非游戏运行测量） | N/A/专用编码<br>UNKNOWN | ↑专用数值须结合使用分支/公式分析，不推断统一效果。<br>↓同上；修改前核对依赖。 | UNKNOWN / VERIFIED |
| <a id="par-asset-params_-8a161fa35e"></a>**PAR-ASSET-PARAMS_-8A161FA35E**<br>资源导入：<br>源资源导入选项；不把压缩模式、索引和开关作为伤害/难度参数 | N/A（源资源记录；不是脚本默认） → UNKNOWN | N/A（源资源配置/关键帧元数据；非游戏运行测量） | N/A/专用编码<br>UNKNOWN | ↑专用数值须结合使用分支/公式分析，不推断统一效果。<br>↓同上；修改前核对依赖。 | UNKNOWN / VERIFIED |
| <a id="par-asset-params_-bb0e702d97"></a>**PAR-ASSET-PARAMS_-BB0E702D97**<br>资源导入：<br>源资源导入选项；不把压缩模式、索引和开关作为伤害/难度参数 | N/A（源资源记录；不是脚本默认） → UNKNOWN | N/A（源资源配置/关键帧元数据；非游戏运行测量） | N/A/专用编码<br>UNKNOWN | ↑专用数值须结合使用分支/公式分析，不推断统一效果。<br>↓同上；修改前核对依赖。 | UNKNOWN / VERIFIED |
| <a id="par-asset-params_-cfb8ff64fa"></a>**PAR-ASSET-PARAMS_-CFB8FF64FA**<br>资源导入：<br>源资源导入选项；不把压缩模式、索引和开关作为伤害/难度参数 | N/A（源资源记录；不是脚本默认） → UNKNOWN | N/A（源资源配置/关键帧元数据；非游戏运行测量） | N/A/专用编码<br>UNKNOWN | ↑专用数值须结合使用分支/公式分析，不推断统一效果。<br>↓同上；修改前核对依赖。 | UNKNOWN / VERIFIED |
| <a id="par-asset-params_-e1fe7b9651"></a>**PAR-ASSET-PARAMS_-E1FE7B9651**<br>资源导入：<br>源资源导入选项；不把压缩模式、索引和开关作为伤害/难度参数 | N/A（源资源记录；不是脚本默认） → UNKNOWN | N/A（源资源配置/关键帧元数据；非游戏运行测量） | N/A/专用编码<br>UNKNOWN | ↑专用数值须结合使用分支/公式分析，不推断统一效果。<br>↓同上；修改前核对依赖。 | UNKNOWN / VERIFIED |
| <a id="par-asset-params_-f55fddb8d8"></a>**PAR-ASSET-PARAMS_-F55FDDB8D8**<br>资源导入：<br>源资源导入选项；不把压缩模式、索引和开关作为伤害/难度参数 | N/A（源资源记录；不是脚本默认） → UNKNOWN | N/A（源资源配置/关键帧元数据；非游戏运行测量） | N/A/专用编码<br>UNKNOWN | ↑专用数值须结合使用分支/公式分析，不推断统一效果。<br>↓同上；修改前核对依赖。 | UNKNOWN / VERIFIED |
| <a id="par-asset-remap_-24e8c251db"></a>**PAR-ASSET-REMAP_-24E8C251DB**<br>资源导入：<br>源资源导入选项；不把压缩模式、索引和开关作为伤害/难度参数 | N/A（源资源记录；不是脚本默认） → UNKNOWN | N/A（源资源配置/关键帧元数据；非游戏运行测量） | N/A/专用编码<br>UNKNOWN | ↑专用数值须结合使用分支/公式分析，不推断统一效果。<br>↓同上；修改前核对依赖。 | UNKNOWN / VERIFIED |
| <a id="par-asset-remap_-a52482b855"></a>**PAR-ASSET-REMAP_-A52482B855**<br>资源导入：<br>源资源导入选项；不把压缩模式、索引和开关作为伤害/难度参数 | N/A（源资源记录；不是脚本默认） → UNKNOWN | N/A（源资源配置/关键帧元数据；非游戏运行测量） | N/A/专用编码<br>UNKNOWN | ↑专用数值须结合使用分支/公式分析，不推断统一效果。<br>↓同上；修改前核对依赖。 | UNKNOWN / VERIFIED |
| <a id="par-presentation-camera_rig-canopy_layer"></a>**PAR-PRESENTATION-CAMERA_RIG-CANOPY_LAYER**<br>相机树冠代理层位标<br>配置相机树冠代理层位标；适用对象与分支见来源、使用条件和关联公式。 | 16 → 16 | Main/CameraRig=16 | bitmask（位标）<br>N/A…N/A | ↑N/A（编码/选择值，不能按大或小调平衡）<br>↓N/A（编码/选择值，不能按大或小调平衡） | UNKNOWN / VERIFIED |
| <a id="par-presentation-camera_rig-collision_mask"></a>**PAR-PRESENTATION-CAMERA_RIG-COLLISION_MASK**<br>相机障碍查询位标<br>配置相机障碍查询位标；适用对象与分支见来源、使用条件和关联公式。 | 21 → 21 | Main/CameraRig=21 | bitmask（位标）<br>N/A…N/A | ↑N/A（编码/选择值，不能按大或小调平衡）<br>↓N/A（编码/选择值，不能按大或小调平衡） | UNKNOWN / VERIFIED |
| <a id="par-presentation-engine-physics_ticks"></a>**PAR-PRESENTATION-ENGINE-PHYSICS_TICKS**<br>引擎物理更新频率<br>project.godot未显式覆盖，隔离实际引擎读取到60Hz | UNKNOWN（项目未显式配置；当前实现列为启动读取结果，非默认值的独立证明） → 60 | 60 | Hz<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-presentation-main-collision_mask-3b6faf94b4"></a>**PAR-PRESENTATION-MAIN-COLLISION_MASK-3B6FAF94B4**<br>相机障碍查询位标<br>配置相机障碍查询位标；适用对象与分支见来源、使用条件和关联公式。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → 21 | UNVERIFIED | bitmask（位标）<br>N/A…N/A | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-presentation-main-layers-74a7243107"></a>**PAR-PRESENTATION-MAIN-LAYERS-74A7243107**<br>场景属性：layers<br>配置MotherPlaceholder的layers；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → 0 | UNVERIFIED | bitmask（位标）<br>N/A…N/A | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-presentation-main-layers-9823174c37"></a>**PAR-PRESENTATION-MAIN-LAYERS-9823174C37**<br>场景属性：layers<br>配置EnemyPlaceholder的layers；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → 0 | UNVERIFIED | bitmask（位标）<br>N/A…N/A | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-presentation-p03-rig-juvenile-distal-regions-m"></a>**PAR-PRESENTATION-P03-RIG-JUVENILE-DISTAL-REGIONS-M**<br>P03 JUVENILE distal_regions_m 独立制作数据<br>独立P03实验绑定/被动RigMap元数据，不接生产碰撞或伤害 | N/A offline explicit geometry → {"hand.L":[[-0.105,0,-0.295],[-0.035,0.07,-0.218]],"hand.R":[[0.045,0,-0.295],[0.11,0.07,-0.218]]} | Verified isolated exported skin/posed hand matrix; production UNVERIFIED | m (Godot XYZ)<br>UNKNOWN | ↑Geometry dependent; not a balance multiplier<br>↓Geometry dependent | PROPOSED / VERIFIED |
| <a id="par-presentation-p03-rig-juvenile-hurtbox-size-m"></a>**PAR-PRESENTATION-P03-RIG-JUVENILE-HURTBOX-SIZE-M**<br>P03 JUVENILE hurtbox_size_m 暂定几何<br>独立P03实验绑定/被动RigMap元数据，不接生产碰撞或伤害 | N/A offline explicit geometry → {"neck":[0.064,0.047,0.074],"chest":[0.106,0.073,0.15],"hip":[0.092,0.059,0.068]} | Verified isolated exported skin/posed hand matrix; production UNVERIFIED | m (Godot XYZ)<br>UNKNOWN | ↑Geometry dependent; not a balance multiplier<br>↓Geometry dependent | PROPOSED / VERIFIED |
| <a id="par-presentation-p03-rig-juvenile-jaw-plane"></a>**PAR-PRESENTATION-P03-RIG-JUVENILE-JAW-PLANE**<br>P03 JUVENILE jaw_plane 暂定几何<br>独立P03实验绑定/被动RigMap元数据，不接生产碰撞或伤害 | N/A offline explicit geometry → {"hinge_z_m":-0.263,"tip_z_m":-0.343,"hinge_y_m":0.123,"tip_y_m":0.153} | Verified isolated exported skin/posed hand matrix; production UNVERIFIED | m (Godot XYZ)<br>UNKNOWN | ↑Geometry dependent; not a balance multiplier<br>↓Geometry dependent | PROPOSED / VERIFIED |
| <a id="par-presentation-p03-rig-juvenile-mouth-geometry"></a>**PAR-PRESENTATION-P03-RIG-JUVENILE-MOUTH-GEOMETRY**<br>P03 JUVENILE mouth_geometry 独立制作数据<br>独立P03实验绑定/被动RigMap元数据，不接生产碰撞或伤害 | N/A offline explicit geometry → {"head_center_x_m":0.022,"head_half_width_m":0.045,"head_min_y_m":0.085,"cut_epsilon_m":1E-06,"gum_inner_ratio":0.88,"cavity_depth_ratio":0.022,"teeth_per_side":10,"teeth_inset_rat…（完整值见注册表） | Verified isolated exported skin/posed hand matrix; production UNVERIFIED | m; dimensionless ratios; count; linear RGBA<br>UNKNOWN | ↑Geometry dependent; not a balance multiplier<br>↓Geometry dependent | PROPOSED / VERIFIED |
| <a id="par-presentation-p03-rig-juvenile-points"></a>**PAR-PRESENTATION-P03-RIG-JUVENILE-POINTS**<br>P03 JUVENILE points 暂定几何<br>独立P03实验绑定/被动RigMap元数据，不接生产碰撞或伤害 | N/A offline explicit geometry → {"root":[0,0,0],"pelvis":[0.022,0.048,0.008],"spine_01":[0.022,0.058,-0.036],"spine_02":[0.022,0.066,-0.079],"spine_03":[0.022,0.071,-0.122],"spine_04":[0.022,0.073,-0.161],"chest"…（完整值见注册表） | Verified isolated exported skin/posed hand matrix; production UNVERIFIED | m (Godot XYZ)<br>UNKNOWN | ↑Geometry dependent; not a balance multiplier<br>↓Geometry dependent | PROPOSED / VERIFIED |
| <a id="par-presentation-p03-rig-mother-distal-regions-m"></a>**PAR-PRESENTATION-P03-RIG-MOTHER-DISTAL-REGIONS-M**<br>P03 MOTHER distal_regions_m 独立制作数据<br>独立P03实验绑定/被动RigMap元数据，不接生产碰撞或伤害 | N/A offline explicit geometry → {"hand.L":[[-0.34,0.16,-0.94],[-0.22,0.235,-0.79]],"hand.R":[[0.12,0.16,-0.94],[0.24,0.235,-0.79]]} | Verified isolated exported skin/posed hand matrix; production UNVERIFIED | m (Godot XYZ)<br>UNKNOWN | ↑Geometry dependent; not a balance multiplier<br>↓Geometry dependent | PROPOSED / VERIFIED |
| <a id="par-presentation-p03-rig-mother-hurtbox-size-m"></a>**PAR-PRESENTATION-P03-RIG-MOTHER-HURTBOX-SIZE-M**<br>P03 MOTHER hurtbox_size_m 暂定几何<br>独立P03实验绑定/被动RigMap元数据，不接生产碰撞或伤害 | N/A offline explicit geometry → {"neck":[0.17,0.14,0.25],"chest":[0.25,0.22,0.46],"hip":[0.24,0.19,0.24]} | Verified isolated exported skin/posed hand matrix; production UNVERIFIED | m (Godot XYZ)<br>UNKNOWN | ↑Geometry dependent; not a balance multiplier<br>↓Geometry dependent | PROPOSED / VERIFIED |
| <a id="par-presentation-p03-rig-mother-jaw-plane"></a>**PAR-PRESENTATION-P03-RIG-MOTHER-JAW-PLANE**<br>P03 MOTHER jaw_plane 暂定几何<br>独立P03实验绑定/被动RigMap元数据，不接生产碰撞或伤害 | N/A offline explicit geometry → {"hinge_z_m":-1.055,"tip_z_m":-1.375,"hinge_y_m":0.32,"tip_y_m":0.385} | Verified isolated exported skin/posed hand matrix; production UNVERIFIED | m (Godot XYZ)<br>UNKNOWN | ↑Geometry dependent; not a balance multiplier<br>↓Geometry dependent | PROPOSED / VERIFIED |
| <a id="par-presentation-p03-rig-mother-mouth-geometry"></a>**PAR-PRESENTATION-P03-RIG-MOTHER-MOUTH-GEOMETRY**<br>P03 MOTHER mouth_geometry 独立制作数据<br>独立P03实验绑定/被动RigMap元数据，不接生产碰撞或伤害 | N/A offline explicit geometry → {"head_center_x_m":-0.075,"head_half_width_m":0.115,"head_min_y_m":0.25,"cut_epsilon_m":1E-06,"gum_inner_ratio":0.88,"cavity_depth_ratio":0.022,"teeth_per_side":12,"teeth_inset_rat…（完整值见注册表） | Verified isolated exported skin/posed hand matrix; production UNVERIFIED | m; dimensionless ratios; count; linear RGBA<br>UNKNOWN | ↑Geometry dependent; not a balance multiplier<br>↓Geometry dependent | PROPOSED / VERIFIED |
| <a id="par-presentation-p03-rig-mother-points"></a>**PAR-PRESENTATION-P03-RIG-MOTHER-POINTS**<br>P03 MOTHER points 暂定几何<br>独立P03实验绑定/被动RigMap元数据，不接生产碰撞或伤害 | N/A offline explicit geometry → {"root":[0,0,0],"pelvis":[-0.075,0.18,-0.16],"spine_01":[-0.075,0.20,-0.29],"spine_02":[-0.075,0.23,-0.43],"spine_03":[-0.075,0.25,-0.57],"spine_04":[-0.075,0.27,-0.69],"chest":[-0…（完整值见注册表） | Verified isolated exported skin/posed hand matrix; production UNVERIFIED | m (Godot XYZ)<br>UNKNOWN | ↑Geometry dependent; not a balance multiplier<br>↓Geometry dependent | PROPOSED / VERIFIED |
| <a id="par-presentation-p04-juvenile-animation-metadata"></a>**PAR-PRESENTATION-P04-JUVENILE-ANIMATION-METADATA**<br>P04 juvenile 动画制作与片段元数据<br>Offline clip generation and isolated inspection only; no production behavior changes | N/A; authoritative authoring Resource only → {"role":"juvenile","source_blend":"tools/animal_assets/rig_sources/juvenile_tripo_v2.blend","model":"assets/models/animals/rigged/juvenile_tripo_v2.glb","fps":30,"output_version":"…（完整值见注册表） | Isolated Godot preview: 2 clips sampled at5 phases/39heads; PASS1mm; no production animation integration | Composite: s, m, m/s, rad, dimensionless normalized phases; named fields explicit<br>UNKNOWN | ↑Depends on dictionary field; no global tuning interpretation<br>↓Depends on dictionary field | PROPOSED / VERIFIED |
| <a id="par-presentation-p04-mother-animation-metadata"></a>**PAR-PRESENTATION-P04-MOTHER-ANIMATION-METADATA**<br>P04 mother 动画制作与片段元数据<br>Offline clip generation and isolated inspection only; no production behavior changes | N/A; authoritative authoring Resource only → {"role":"mother","source_blend":"tools/animal_assets/rig_sources/caiman_tripo_v2.blend","model":"assets/models/animals/rigged/caiman_tripo_v2.glb","fps":30,"output_version":"v4","c…（完整值见注册表） | Isolated Godot preview: 30 clips sampled at5 phases/39heads; PASS1mm; no production animation integration | Composite: s, m, m/s, rad, dimensionless normalized phases; named fields explicit<br>UNKNOWN | ↑Depends on dictionary field; no global tuning interpretation<br>↓Depends on dictionary field | PROPOSED / VERIFIED |
| <a id="par-presentation-p09-bite_load_metadata"></a>**PAR-PRESENTATION-P09-BITE_LOAD_METADATA**<br>美洲豹咬击蓄力参数<br>Visual load and strike fitted to existing Resolver. No root displacement, hit range or cooldown change. | N/A; authored at the single AnimationSet source → 1.0 s clip, load .50 s, close .68 s. Pelvis down .105 m/back .055 m, drives forward .11 m, forepaws reach .075 m, neck pitch .19 rad. Swim pose: same clock, chest back 0.045 m then…（完整值见注册表） | P09 Encounter uses its existing layered bite. P12 pairing reuses the swim clip markers. Opt-in Main samples closure on the original Resolver's accepted impact. O05 开场将水咬片段的 0.68 s 闭颌标记对齐原 0.65 s 接触时点，双向接触回放已验。画面 UNVERIFIED。 | s / m / rad / normalized phase<br>N/A mixed units…N/A mixed units | ↑Depends on dictionary field; no global tuning interpretation<br>↓Depends on dictionary field | PROPOSED / IMPLEMENTED |
| <a id="par-presentation-p09-encounter-length_match"></a>**PAR-PRESENTATION-P09-ENCOUNTER-LENGTH_MATCH**<br>关卡实验豹对齐母鳄展示长度<br>Uniform presentation size derived from actual visible mother length and v3 Jaguar reference bounds. Logical shape is independent. | 1.0 fallback if a visible mother mesh or positive length is unavailable → 0.5 * 7.18930904015761 m / 1.4165270924568176 m = 2.53765320777893 on current map, giving 3.59465452007881 m | P09 real-map lab measured 3.59465452007881 m visible Jaguar length. The O06 opening scale is about 2.5008. At the escort waterline the display correction was −0.683 m; sampled swimming paws stayed submerged and the head stayed above water. | dimensionless scale<br>N/A mixed units…N/A mixed units | ↑Larger visible model only<br>↓Smaller visible model only | PROPOSED / IMPLEMENTED |
| <a id="par-presentation-p09-jaguar-animation-metadata"></a>**PAR-PRESENTATION-P09-JAGUAR-ANIMATION-METADATA**<br>美洲豹原rig动作元数据（P09实验）<br>唯一Resource同时驱动离线制作与共享AnimationDriver；不覆盖生产AI/攻击参数 | N/A; authoritative authoring Resource only → {"unsupported_aliases":["dive_enter","dive_loop","surface"],"role":"jaguar","model":"assets/models/animals/jaguar/p09/jaguar_native_review_v3.glb","rig_report":"assets/models/anima…（完整值见注册表） | Validated 32 clips and linked consumers headlessly; Godot visual UNVERIFIED | Composite: s, m, m/s, rad, dimensionless normalized phases; named fields explicit<br>N/A mixed units…N/A mixed units | ↑Depends on dictionary field; no global tuning interpretation<br>↓Depends on dictionary field | PROPOSED / IMPLEMENTED |
| <a id="par-presentation-p09-jaguar-rig-geometry"></a>**PAR-PRESENTATION-P09-JAGUAR-RIG-GEOMETRY**<br>bones;socket_bones;socket_offsets（P09实验）<br>Experimental P09 only; existing production movement/perception/water permissions unchanged | N/A; isolated Resource definition/override only → [gd_resource type="Resource" script_class="AnimalRigMap" format=3]  [ext_resource type="Script" path="res://scripts/animal/rig_map.gd" id="1_vj0p1"]  [resource] script = ExtResourc…（完整值见注册表） | 3441 exported rig/pose/sole/roundtrip checks passed; visual fit UNVERIFIED | bone-local m / basis<br>N/A mixed units…N/A mixed units | ↑Depends on the selected field; no monotonic difficulty claim<br>↓Depends on the selected field; no monotonic difficulty claim | PROPOSED / IMPLEMENTED |
| <a id="par-presentation-p09-swim_head_pitch_rad"></a>**PAR-PRESENTATION-P09-SWIM_HEAD_PITCH_RAD**<br>豹游泳抬头俯仰角<br>Authoring angle about Blender +X at neck_01 on four water clips. No root or physical waterline change. | 0.38 in current AnimationSet metadata → 0.38 rad applied in four v3 clips | Authored neck pitch sampled by shared water animation. Real float mouth clearance 0.082445 m. | rad<br>N/A mixed units…N/A mixed units | ↑More raised neck pitch in water clips<br>↓Less raised neck pitch in water clips | PROPOSED / IMPLEMENTED |
| <a id="par-presentation-p09-turn_step_metadata"></a>**PAR-PRESENTATION-P09-TURN_STEP_METADATA**<br>美洲豹转向迈步参数<br>Use arcing planted paw paths and actual angular displacement. No change to physical turning. | N/A; authored at the single AnimationSet source → Pivot ±0.58 rad/cycle with zero linear stride. Moving turns ±0.32 rad/cycle, stance travel 0.26 m. | Godot headless tested; visible blend and full terrain UNVERIFIED | s / m / rad / normalized phase<br>N/A mixed units…N/A mixed units | ↑Depends on dictionary field; no global tuning interpretation<br>↓Depends on dictionary field | PROPOSED / IMPLEMENTED |
| <a id="par-presentation-p10-tegu-clip_metadata"></a>**PAR-PRESENTATION-P10-TEGU-CLIP_METADATA**<br>泰加蜥动作与步态元数据<br>P10 independent Tegu experiment | N/A; experiment resource or exported property is the single tuning source → 27 native specs. P10.2 surface short lunge derives its neck and paddling pose from swim and gets timing from the existing AttackProfile. P10.1 retains four water locomotion poses. | Water locomotion blends by measured angular velocity; the surface lunge follows one action clock. Visual review UNVERIFIED. | s / m / m/s / rad / cycle<br>N/A…N/A | ↑Depends on field<br>↓Depends on field | PROPOSED / IMPLEMENTED |
| <a id="par-presentation-p10-tegu-review_scales"></a>**PAR-PRESENTATION-P10-TEGU-REVIEW_SCALES**<br>泰加蜥三实例展示比例<br>P10 independent Tegu experiment | N/A; experiment resource or exported property is the single tuning source → Vector3(1, 0.8, 1.2) for visual meshes only; Motor geometry stays on the existing P05 profile. | Vector3(1, 0.8, 1.2) for visual meshes only; Motor geometry stays on the existing P05 profile. | ratio<br>N/A…N/A | ↑Depends on field<br>↓Depends on field | PROPOSED / IMPLEMENTED |
| <a id="par-presentation-p10-tegu-surface_reveal_m"></a>**PAR-PRESENTATION-P10-TEGU-SURFACE_REVEAL_M**<br>泰加蜥水面可见高度补偿<br>Lift the Tegu model smoothly as it floats. | 0.10 m in the Tegu AnimationSet → 0.1 | 0–0.10 m after the P07 water-weight smoothstep | m<br>N/A…N/A | ↑Exposes more of the mesh above the surface.<br>↓Lowers the visible silhouette. | PROPOSED / IMPLEMENTED |
| <a id="par-presentation-p11-bite-reaction-limp_angle_rad"></a>**PAR-PRESENTATION-P11-BITE-REACTION-LIMP_ANGLE_RAD**<br>松软骨姿摆角上限<br>P11 独立实验的短时被咬反馈 | 0 → 0.4 | 按反馈相位衰减，局部骨旋转，不改骨骼缩放 | rad<br>0…1 | ↑UNKNOWN<br>↓UNKNOWN | PROPOSED / IMPLEMENTED |
| <a id="par-presentation-p11-bite-reaction-reach_m"></a>**PAR-PRESENTATION-P11-BITE-REACTION-REACH_M**<br>贴嘴展示最大位移<br>P11 独立实验的短时被咬反馈 | 0 → 0.55 | 每物理帧按最新嘴部与受击骨点计算偏移，展示位移按 0.55 m 封顶并通过整身净空检查 | m<br>0…1 | ↑UNKNOWN<br>↓UNKNOWN | PROPOSED / IMPLEMENTED |
| <a id="par-presentation-p11-bite-reaction-seconds"></a>**PAR-PRESENTATION-P11-BITE-REACTION-SECONDS**<br>被咬反馈上限<br>P11 独立实验的短时被咬反馈 | 0 → 0.18 | 限定闭颌松软段及其展示淡出；展示位移可从确认命中时提前起算，末帧命中仅展示一物理帧 | s<br>0…0.5 | ↑UNKNOWN<br>↓UNKNOWN | PROPOSED / IMPLEMENTED |
| <a id="par-presentation-p13-death_joint_span_deg"></a>**PAR-PRESENTATION-P13-DEATH_JOINT_SPAN_DEG**<br>死亡物理骨摆动与扭转限位<br>UNKNOWN | 22.0 → 22.0 | Resource default consumed by P13 land and water ragdolls. Visual effects and hardware UNVERIFIED. | deg<br>… | ↑UNKNOWN<br>↓UNKNOWN | PROPOSED / IMPLEMENTED |
| <a id="par-presentation-p13-death_speed_mps"></a>**PAR-PRESENTATION-P13-DEATH_SPEED_MPS**<br>死亡物理骨线速上限<br>UNKNOWN | 2.5 → 2.5 | Resource default consumed by P13 land and water ragdolls. Visual effects and hardware UNVERIFIED. | m/s<br>… | ↑UNKNOWN<br>↓UNKNOWN | PROPOSED / IMPLEMENTED |
| <a id="par-presentation-p13-death_spin_radps"></a>**PAR-PRESENTATION-P13-DEATH_SPIN_RADPS**<br>死亡物理骨角速上限<br>UNKNOWN | 3.0 → 3.0 | Resource default consumed by P13 land and water ragdolls. Visual effects and hardware UNVERIFIED. | rad/s<br>… | ↑UNKNOWN<br>↓UNKNOWN | PROPOSED / IMPLEMENTED |
| <a id="par-presentation-p13-distant_tail_m"></a>**PAR-PRESENTATION-P13-DISTANT_TAIL_M**<br>尾部探测降频距离<br>UNKNOWN | 24.0 → 24.0 | Resource default consumed by P13. Visual effects and hardware UNVERIFIED. | m<br>… | ↑UNKNOWN<br>↓UNKNOWN | PROPOSED / IMPLEMENTED |
| <a id="par-presentation-p13-distant_tail_period_s"></a>**PAR-PRESENTATION-P13-DISTANT_TAIL_PERIOD_S**<br>远处尾部探测间隔<br>UNKNOWN | 0.12 → 0.12 | Resource default consumed by P13. Visual effects and hardware UNVERIFIED. | s<br>… | ↑UNKNOWN<br>↓UNKNOWN | PROPOSED / IMPLEMENTED |
| <a id="par-presentation-p13-max_body_tilt_rad"></a>**PAR-PRESENTATION-P13-MAX_BODY_TILT_RAD**<br>胸盆倾角上限<br>UNKNOWN | 0.14 → 0.14 | Resource default consumed by P13. Visual effects and hardware UNVERIFIED. | rad<br>… | ↑UNKNOWN<br>↓UNKNOWN | PROPOSED / IMPLEMENTED |
| <a id="par-presentation-p13-max_tail_bend_rad"></a>**PAR-PRESENTATION-P13-MAX_TAIL_BEND_RAD**<br>尾部避障摆角上限<br>UNKNOWN | 0.32 → 0.32 | Resource default consumed by P13. Visual effects and hardware UNVERIFIED. | rad<br>… | ↑UNKNOWN<br>↓UNKNOWN | PROPOSED / IMPLEMENTED |
| <a id="par-presentation-p13-tail_rate_radps"></a>**PAR-PRESENTATION-P13-TAIL_RATE_RADPS**<br>尾部追随角速度上限<br>UNKNOWN | 2.0 → 2.0 | Resource default consumed by P13. Visual effects and hardware UNVERIFIED. | rad/s<br>… | ↑UNKNOWN<br>↓UNKNOWN | PROPOSED / IMPLEMENTED |
| <a id="par-presentation-splash-particle_lifetime_s"></a>**PAR-PRESENTATION-SPLASH-PARTICLE_LIFETIME_S**<br>原激水花粒子寿命<br>UNKNOWN | 0.6 → 0.6 | Main and P13 targeted pose checks passed. Visual appearance and hardware UNVERIFIED. | s<br>… | ↑UNKNOWN<br>↓UNKNOWN | PROPOSED / IMPLEMENTED |
| <a id="par-presentation-splash-pose-pitch_rad"></a>**PAR-PRESENTATION-SPLASH-POSE-PITCH_RAD**<br>激水花身体俯仰幅度<br>UNKNOWN | 0.22 → 0.22 | Main and P13 targeted pose checks passed. Visual appearance and hardware UNVERIFIED. | rad<br>… | ↑UNKNOWN<br>↓UNKNOWN | PROPOSED / IMPLEMENTED |
| <a id="par-presentation-splash-pose-tail_yaw_rad"></a>**PAR-PRESENTATION-SPLASH-POSE-TAIL_YAW_RAD**<br>激水花尾部摆动幅度<br>UNKNOWN | 0.48 → 0.48 | Main and P13 targeted pose checks passed. Visual appearance and hardware UNVERIFIED. | rad<br>… | ↑UNKNOWN<br>↓UNKNOWN | PROPOSED / IMPLEMENTED |
| <a id="par-presentation-tripo-cavity-extraction"></a>**PAR-PRESENTATION-TRIPO-CAVITY-EXTRACTION**<br>Tripo口腔提取阈值<br>Offline Tripo oral extraction/geometry fit; original body, bones and gameplay remain unchanged | N/A offline explicit authoring configuration → {"profile_samples":96,"max_ray_hits":12,"ray_epsilon_ratio":5E-05,"minimum_gap_ratio":0.025,"minimum_profile_stations":12,"surface_margin_ratio":0.1,"visibility_tolerance_ratio":0.…（完整值见注册表） | N/A offline config; derived GLB skin and Godot mapping verified, user visual UNVERIFIED | target m; source normalized units UNKNOWN; dimensionless ratios/count/color/PBR<br>UNKNOWN | ↑Depends on field: higher cavity dimensions deepen geometry; weights controlled by normalized source fraction<br>↓Depends on field; do not change without inspecting source/target lip geometry | PROPOSED / VERIFIED |
| <a id="par-presentation-tripo-cavity-juvenile-fit"></a>**PAR-PRESENTATION-TRIPO-CAVITY-JUVENILE-FIT**<br>Tripo幼体口腔几何拟合<br>Offline Tripo oral extraction/geometry fit; original body, bones and gameplay remain unchanged | N/A offline explicit authoring configuration → {"asset_id":"black_caiman_juvenile","candidate":"assets/models/animals/tripo_incoming/juvenile/candidate_01.glb","candidate_sha256":"00cfdd89ee4b18789c24a3c1512a4dcf69c7f8af06f3b6c…（完整值见注册表） | N/A offline config; derived GLB skin and Godot mapping verified, user visual UNVERIFIED | target m; source normalized units UNKNOWN; dimensionless ratios/count/color/PBR<br>UNKNOWN | ↑Depends on field: higher cavity dimensions deepen geometry; weights controlled by normalized source fraction<br>↓Depends on field; do not change without inspecting source/target lip geometry | PROPOSED / VERIFIED |
| <a id="par-presentation-tripo-cavity-mother-fit"></a>**PAR-PRESENTATION-TRIPO-CAVITY-MOTHER-FIT**<br>Tripo母体口腔几何拟合<br>Offline Tripo oral extraction/geometry fit; original body, bones and gameplay remain unchanged | N/A offline explicit authoring configuration → {"asset_id":"black_caiman_nhmw","candidate":"assets/models/animals/tripo_incoming/mother/candidate_01.glb","candidate_sha256":"db93bd17f65de42600e74dad7fc09af68a2de360e19e2cba4ee6a…（完整值见注册表） | N/A offline config; derived GLB skin and Godot mapping verified, user visual UNVERIFIED | target m; source normalized units UNKNOWN; dimensionless ratios/count/color/PBR<br>UNKNOWN | ↑Depends on field: higher cavity dimensions deepen geometry; weights controlled by normalized source fraction<br>↓Depends on field; do not change without inspecting source/target lip geometry | PROPOSED / VERIFIED |

### 类别 K

| ID／名称／用途 | 默认 → 当前实现 | 运行时有效值 | 单位／范围 | 增大／减小 | 设计／实现状态 |
|---|---|---|---|---|---|
| <a id="par-presentation-camera_rig-overview_position"></a>**PAR-PRESENTATION-CAMERA_RIG-OVERVIEW_POSITION**<br>全图调试镜头位置<br>配置全图调试镜头位置；适用对象与分支见来源、使用条件和关联公式。 | Vector3(-0.5, 100.0, -22.5) → Vector3(-0.5, 100.0, -22.5) | Main/CameraRig=Vector3(-0.5, 100, -22.5) | 混合/世界坐标；分量见源属性语义<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-presentation-camera_rig-overview_size"></a>**PAR-PRESENTATION-CAMERA_RIG-OVERVIEW_SIZE**<br>全图调试镜头尺寸<br>配置全图调试镜头尺寸；适用对象与分支见来源、使用条件和关联公式。 | 125.0 → 125.0 | Main/CameraRig=125.0 | UNKNOWN<br>20.0…250.0 | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |

### 本系统公式与计算案例

下列例子是说明运算步骤，不是新批准的设计值。每个公式的参数依赖由FORMULAS.json中的Parameter ID关联；同一参数修改后必须复核所有引用它的公式。

#### F-PRESENTATION-OPENING-JUNCTION-LOOKBACK — 避难湾回望与绕后引导



计算顺序：触发 = 入湾交接进入第 8 幕且未播放。镜头位置 = 首帧取景中点 + 场景偏移。每侧过渡 = clamp(配置时长, 0, 总时长 / 2)。

取整：距离 m，时间 s，逐物理帧检测，不取整。。限制：每轮一次。单侧过渡最多占基础时长一半。回镜等待母体停稳，随后等新的左右意向。退离窗口时暂停自动游行意向。。条件：独立开场第 8 幕，母体与五只幼体实际入湾，或从 Shift+8 排演入湾完成。。

例子：基础时长 4.0 s，两侧各 1.25 s，正常稳定取景至少 1.5 s。60 Hz 回放中路口停稳触发回镜，躯干前缘离路口约 0.05 m，豹在回望期间朝洞口前进约 5.05 m。

输入参数ID：PAR-FLOW-OPENING-REVEAL-SECONDS、PAR-PRESENTATION-OPENING-JUNCTION-LOOKBACK-BLEND-SECONDS、PAR-PRESENTATION-OPENING-JUNCTION-LOOKBACK-CAMERA-OFFSET、PAR-PRESENTATION-OPENING-FORWARD-DIM-OPACITY、PAR-PRESENTATION-OPENING-FORWARD-DIM-FADE-SECONDS、PAR-WORLD-OPENING-BAY-REFUGE-POSITION、PAR-WORLD-OPENING-BAY-BYPASS-ENTRY-POSITION、PAR-WORLD-OPENING-BAY-CAVE-ROUTE-POINTS、PAR-MOTHER-OPENING-P06-BODY-Z-BOUNDS-M、PAR-MOTHER-OPENING-P06-BODY-WIDTH-SCALE、PAR-MOTHER-MOTHER-COLLISION_MARGIN、PAR-MOTHER-MOTHER-TURN_INTENT_THRESHOLD、PAR-FLOW-OPENING-ESCORT-FOLLOW-GAP-M、PAR-WORLD-ANIMAL_LAB-PROFILE-BODY_SIZE_M、PAR-TERRITORY-JAGUAR_ROUTINE-STALK_SPEED、PAR-PRESENTATION-CAMERA_RIG-DEFAULT_PROFILE。输出是上述表达式的结果；不是另一个独立维护的配置值。

代码来源：scenes/opening/opening_sequence.tscn / scripts/opening/opening_sequence.gd / scripts/opening/opening_escort.gd / scripts/opening/opening_ambush.gd / tests/opening_escort_test.gd。公式状态：PROPOSED；Godot 4.7.2 无窗口键盘回放。窗口镜头观感 UNVERIFIED。。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。

#### F-P13-SPLASH-POSE — 激水花的蓄力、落点与回姿



计算顺序：phase=1-windup_remaining/windup_duration before release; phase=1 at actual release; phase=1+elapsed/particle_lifetime after release

取整：每物理步取样，实际喷溅帧精确提交相位 1。。限制：不合规请求和中断不保留姿态。Main 的旧模型用同一俯仰曲线，P13 的绑定骨用于胸、颈、尾。影响仅限展示。。条件：Main 激水花与 P13 母鳄水面实验。。

例子：默认蓄力约 0.2 s，喷溅后在既有 0.6 s 粒子寿命内回到基准。

输入参数ID：PAR-ENCOUNTERS-SPLASH_ESCAPE-WINDUP_SECONDS、PAR-ENCOUNTERS-SPLASH_ESCAPE-WATER_HEIGHT、PAR-PRESENTATION-SPLASH-POSE-PITCH_RAD、PAR-PRESENTATION-SPLASH-POSE-TAIL_YAW_RAD、PAR-PRESENTATION-SPLASH-PARTICLE_LIFETIME_S。输出是上述表达式的结果；不是另一个独立维护的配置值。

代码来源：scripts/level01/splash_escape.gd scripts/level01/splash_escape_effects.gd scripts/level01/splash_escape_pose.gd scripts/level01/splash_escape_pose_settings.gd。公式状态：PROPOSED；IMPLEMENTED_TARGETED_CHECKS。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。

#### F-P13-TERRAIN-SUPPORT — 脚锁与胸盆倾角



计算顺序：max_reach=max(length(authored_ankle-hip),(l1+l2)*reach); d=clamp(length(goal-hip),minimum,max(minimum,max_reach)); tilt=limit_length(atan2(average_support_normal),cap)

取整：浮点求解。用物理 tick 采样，不作整数取整。。限制：IK 权重随游泳和离地渐变。短时被咬时清零。Motor 继续控制根。。条件：P13 姿态实验场且对应层启用。

例子：总链长 0.40 m、伸长系数 0.94 时，基础修正上限为 0.376 m。原片段已伸到 0.39 m 时保留这个上限，求解仍不会把足推出 0.39 m。

输入参数ID：PAR-PRESENTATION-P13-MAX_BODY_TILT_RAD、PAR-PRESENTATION-P06-ANIMATION-GAIT_REACH_RATIO、PAR-PRESENTATION-P06-ANIMATION-FOOT_PROBE_DISTANCE_M、PAR-PRESENTATION-P06-ANIMATION-GAIT_SUPPORT_FRACTION、PAR-PRESENTATION-P06-ANIMATION-GAIT_BLEND_S、PAR-PRESENTATION-P06-ANIMATION-SWIM_BLEND_S。输出是上述表达式的结果；不是另一个独立维护的配置值。

代码来源：scripts/animal/terrain_pose_settings.gd scripts/animal/terrain_pose.gd scripts/animal/terrain_leg.gd。公式状态：PROPOSED；IMPLEMENTED_TARGETED_CHECKS。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。

#### F-P13-TAIL — 尾部避障采样与角度变化



计算顺序：wish=clamp(-turn_rate*turn_blend,-cap,cap); step=rate*dt; period=far ? distant_period : every_tick

取整：浮点求解。用物理 tick 采样，不作整数取整。。限制：只降频尾部探测。出招及短时被咬禁用尾部修正。。条件：P13 姿态实验场且对应层启用。

例子：0.12 s 的远距探测间隔在 60 Hz 下约每 8 tick 更新。

输入参数ID：PAR-PRESENTATION-P13-MAX_TAIL_BEND_RAD、PAR-PRESENTATION-P13-TAIL_RATE_RADPS、PAR-PRESENTATION-P13-DISTANT_TAIL_M、PAR-PRESENTATION-P13-DISTANT_TAIL_PERIOD_S、PAR-PRESENTATION-P06-ANIMATION-TURN_BLEND_S。输出是上述表达式的结果；不是另一个独立维护的配置值。

代码来源：scripts/animal/terrain_pose_settings.gd scripts/animal/terrain_pose.gd。公式状态：PROPOSED；IMPLEMENTED_TARGETED_CHECKS。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。

#### F-P13-DEATH-PHYSICS — 死亡物理骨约束



计算顺序：v=limit_length(v,speed); omega=limit_length(omega,spin); swing_span=twist_span=joint_span

取整：浮点求解。用物理 tick 采样，不作整数取整。。限制：物理骨只查询世界地形，各骨互不碰撞。Reset 停模拟后恢复身体层与掩码。。条件：P13 姿态实验场且对应层启用。

例子：已启用时，3 m/s 的线速度在摄影实验配置被限为 2.5 m/s。

输入参数ID：PAR-PRESENTATION-P13-DEATH_JOINT_SPAN_DEG、PAR-PRESENTATION-P13-DEATH_SPEED_MPS、PAR-PRESENTATION-P13-DEATH_SPIN_RADPS。输出是上述表达式的结果；不是另一个独立维护的配置值。

代码来源：scripts/animal/terrain_pose_settings.gd scripts/animal/death_pose.gd scripts/animal/death_physical_bone.gd。公式状态：PROPOSED；IMPLEMENTED_TARGETED_CHECKS。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。

#### F-P13-DEATH-BUOYANCY — 死亡物理骨水面浮力



计算顺序：r=min(hull_extent)/2; immersion=clamp((surface-y+r)/(2*r),0,1); equilibrium=surface+r-2*r*float_fraction; a_up=-g_y*immersion/float_fraction+(equilibrium-y)*spring*immersion; damping=exp(-rate*immersion*dt)

取整：浮点、秒及米制。在刚体物理步积分。。限制：物理骨只与世界碰撞，使用显式水平水域。无水或露出水面时浸没为零。。条件：P13 死亡物理骨已启用且物理骨浸水。。

例子：浸没等于浮游占比时，补偿竖直重力。骨中心位于由碰撞球半径和占比派生的平衡水位。

输入参数ID：PAR-WORLD-P07-WATER-FLOAT_FRACTION、PAR-WORLD-P07-WATER-SPRING_PER_S2、PAR-WORLD-P07-WATER-VERTICAL_DAMPING_PER_S、PAR-WORLD-P07-WATER-LATERAL_DAMPING_PER_S、PAR-PRESENTATION-P13-DEATH_SPEED_MPS、PAR-PRESENTATION-P13-DEATH_SPIN_RADPS、PAR-WORLD-P11-HULL-CAIMAN、PAR-WORLD-P11-HULL-JAGUAR、PAR-WORLD-P11-HULL-TEGU。输出是上述表达式的结果；不是另一个独立维护的配置值。

代码来源：scripts/animal/death_pose.gd scripts/animal/death_physical_bone.gd scripts/animal/water_settings.gd。公式状态：PROPOSED；IMPLEMENTED_TARGETED_CHECKS。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。

#### F-P11-BITE-REACTION — 命中后动态贴嘴与闭颌反馈



计算顺序：start=max(hit_time, close_or_land); end=min(start+duration, action_end); fade=(end-start)/2; weight=smoothstep(0,max(fade,start-hit_time),time-hit_time+dt)*smoothstep(0,fade,end-time); offset=clearance_checked(limit_length(ground_clamped(mouth-grip),reach)*weight); limp=sin(PI*(time-start)/(end-start)) during [start,end)

取整：秒和米不取整；物理 tick 离散采样。。限制：闭颌松软反馈受动作结束限制，位移受距离和碰撞检查限制。末帧反馈在下一物理帧复位。。条件：Standalone P11 or physical-water Main with native participants. Main uses accepted damage and the P06 action or P09 encounter clock.。

例子：P06 在 0.35 s 命中、0.50 s 闭颌时，模型同帧开始移动，至 0.50 s 贴合权重达 1；释放段至 0.68 s 渐回。

输入参数ID：PAR-PRESENTATION-P11-BITE-REACTION-SECONDS、PAR-PRESENTATION-P11-BITE-REACTION-REACH_M、PAR-PRESENTATION-P11-BITE-REACTION-LIMP_ANGLE_RAD。输出是上述表达式的结果；不是另一个独立维护的配置值。

代码来源：scripts/animal/bite_reaction_coordinator.gd scripts/animal/main_bite_reactions.gd scripts/animal/bite_limp_pose.gd resources/animal/p11_bite_reaction.tres。公式状态：；。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。

#### F-P10-TEGU-SURFACE — 蜥蜴浮游展示高度与转向混合

沿用水探针的浮游权重，展示根渐升；转向强度按实际水中角速度归一，全左或全右泳姿按一个平滑权重叠到直游或静浮。

计算顺序：visual_y=dry_y+surface_reveal_m*smoothstep(0,1,water_weight); turn=clamp(actual_yaw_radps/water_turn_limit_radps,-1,1); w=move_toward(last_turn,turn,dt/swim_blend_s); directional_weight=smoothstep(0,1,abs(w))

取整：No runtime rounding. Water and blend weights are bounded to [0,1], while signed turn weight is bounded to [-1,1].。限制：Bone marker samples, not rendered mesh or complete route coverage. Visual/hardware UNVERIFIED.。条件：P10 and P07 Tegu presentation only.。

例子：water_weight=0.5 gives 0.05 m visual rise; full weight gives 0.10 m. Measured jaw-tip idle clearance 0.122 m and 0.104 m minimum in tested directional sequence.

输入参数ID：PAR-PRESENTATION-P10-TEGU-SURFACE_REVEAL_M、PAR-PRESENTATION-P10-TEGU-CLIP_METADATA、PAR-WORLD-P07-WATER-FLOAT_FRACTION、PAR-WORLD-P07-WATER-BLEND_S、PAR-WORLD-P07-WATER-TURN_SPEED_RADPS、PAR-PRESENTATION-P06-ANIMATION-SWIM_BLEND_S。输出是上述表达式的结果；不是另一个独立维护的配置值。

代码来源：scripts/animal/tegu_animation_driver.gd scripts/animal/skeletal_animation_driver.gd scripts/animal/water_probe.gd resources/animal/tegu_p10_v1.tres。公式状态：PROPOSED；IMPLEMENTED_TARGETED_CHECKS。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。

#### F-CAMERA-LIMIT — 观察角被实际镜头视场裁剪

可观察偏角要扣掉镜头本身画面角宽。咬击视场角渐变时也按实际投影裁剪。

计算顺序：vertical_half=atan(1/projection.y.y); pitch_limit=max(0,mother_vertical_view/2-vertical_half); yaw_half=max over side=±1 of atan2(abs(ray.x),-ray.z), ray=pitch_basis*(1/projection.x.x,side/projection.y.y,-1); yaw_limit=max(0,mother_view/2-yaw_half); 手动yaw偏移限min(look_max,yaw_limit)；手动pitch先限look_pitch_max，再连同基础俯角按pitch_limit裁剪

取整：先角度换算再限幅，具体横纵取决于实际视口。限制：以表达式中的clamp/min/max及使用条件为准。条件：需实际视口和镜头FOV；例子是说明，非固定当前FOV换算结果。

例子：水平视域若为160°且投影边角算得半角60°，总朝向余量20°。垂直视域为140°时，镜头垂直视场角由75°加宽至82°，基础俯角与手动俯仰共同使用的余量由32.5°降为29°。

输入参数ID：PAR-PRESENTATION-CAMERA_RIG-MOTHER_VIEW_DEGREES、PAR-PRESENTATION-CAMERA_RIG-MOTHER_VERTICAL_VIEW_DEGREES、PAR-PRESENTATION-CAMERA_RIG-LOOK_MAX_DEGREES、PAR-PRESENTATION-CAMERA_RIG-LOOK_PITCH_MAX_DEGREES、PAR-PRESENTATION-ENGINE-CAMERA_FOV、PAR-PRESENTATION-CAMERA_RIG-ATTACK_VIEW_FOV_DEGREES。输出是上述表达式的结果；不是另一个独立维护的配置值。

代码来源：scripts/level01/camera_rig.gd:_view_yaw_limit/_view_pitch_limit。公式状态：UNKNOWN；UNVERIFIED（除另列启动采样值外）。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。

#### F-CAMERA-EXP — 镜头平滑与慢回中

平滑系数按秒计算，数值越大越快追上目标；它不是“完成需要几秒”。

计算顺序：alpha=1-exp(-response*dt); current=lerp(current,target,alpha); 每轴idle>=look_idle_seconds后按center_speed*dt回中；显示俯仰dt<=MAX_PITCH_FRAME_SECONDS并限角速度

取整：浮点计算；未显式取整。限制：以表达式中的clamp/min/max及使用条件为准。条件：当前源码分支；动态场景结果不据此冒充实测。

例子：response=2/s、dt=1/60s时alpha≈.03278；响应时间常数约.5s，1.5s约完成95%，不是2秒完成。

输入参数ID：PAR-PRESENTATION-CAMERA_RIG-FOLLOW_RESPONSE、PAR-PRESENTATION-CAMERA_RIG-ROTATION_RESPONSE、PAR-PRESENTATION-CAMERA_RIG-PROFILE_RESPONSE、PAR-PRESENTATION-CAMERA_RIG-LOOK_PITCH_RESPONSE、PAR-PRESENTATION-CAMERA_RIG-LOOK_PITCH_DISPLAY_SPEED、PAR-PRESENTATION-CAMERA_RIG-LOOK_IDLE_SECONDS、PAR-PRESENTATION-CAMERA_RIG-LOOK_PITCH_CENTER_SPEED_DEGREES、PAR-PRESENTATION-CAMERA_RIG-MAX_PITCH_FRAME_SECONDS。输出是上述表达式的结果；不是另一个独立维护的配置值。

代码来源：scripts/level01/camera_rig.gd:_physics_process/_advance_look/_process。公式状态：UNKNOWN；UNVERIFIED（除另列启动采样值外）。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。

#### F-CAMERA-ATTACK-VIEW — 母鳄咬击近头取景

常规跟随相机读取既有咬击状态，以母鳄朝向呈现出招过程。

计算顺序：local_mount = Vector3(0, head_AABB.end.y, head_AABB.end.z) × visual_scale + attack_view_offset_m；near = 跟随镜头当前启用且近头无障碍且 (咬击中或停留剩余 > 0)；p = move_toward(p, near, dt / max(过渡时长, 0.001 s))；w = smoothstep(0, 1, p)；pivot = lerp(常规安全候选, mother.to_global(local_mount), w)；目标臂长 = 常规目标臂长 × (1 − w)；FOV = lerp(常规FOV, max(常规FOV, attack_view_fov_degrees), w)。

取整：m、s、度。逐物理帧推进权重，显示俯角按原弧度限制。。限制：0 ≤ p,w ≤ 1。镜头俯仰沿用视域包络；场景可用距离仍受障碍限制。。条件：浅湾操作、完整开场和守护中处于当前跟随镜头。开场接续守护复用同一镜头。。

例子：模型倍率 2.5 时，头后参考点 z = −0.920 × 2.5 = −2.30 m，加上 1.10 m 后向偏移，咬击镜头局部目标为 (0, 0.695, −1.20) m，比原机位后移 0.40 m。满权重视场角 82°。推近及拉回各 1.00 s，咬击结束后停留约 0.40 s。

输入参数ID：PAR-PRESENTATION-CAMERA_RIG-ATTACK_VIEW_OFFSET_M、PAR-PRESENTATION-CAMERA_RIG-ATTACK_VIEW_PITCH_DEGREES、PAR-PRESENTATION-CAMERA_RIG-ATTACK_VIEW_FOV_DEGREES、PAR-PRESENTATION-CAMERA_RIG-ATTACK_VIEW_TRANSITION_SECONDS、PAR-PRESENTATION-CAMERA_RIG-ATTACK_VIEW_RETURN_SECONDS、PAR-PRESENTATION-CAMERA_RIG-ATTACK_VIEW_HOLD_SECONDS、PAR-PRESENTATION-ENGINE-CAMERA_FOV、PAR-WORLD-P11-HULL-CAIMAN、PAR-PRESENTATION-OPENING-P06-VISUAL-SCALE、PAR-PRESENTATION-MAIN-MOTHER-P06-VISUAL-SCALE、PAR-PRESENTATION-CAMERA_RIG-COLLISION_RADIUS、PAR-PRESENTATION-CAMERA_RIG-COLLISION_MARGIN、PAR-WORLD-P06-ATTACK-MOTION。输出是上述表达式的结果；不是另一个独立维护的配置值。

代码来源：scripts/level01/camera_rig.gd:_physics_process/_limit_view_pitch；scripts/guard_loop/guard_mother_actions.gd:is_biting/attack_view_anchor；resources/animal/p11_collision_fit.tres。公式状态：PROPOSED；三入口近头取景定向验证通过；实窗观感 UNVERIFIED。。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。

#### F-SCENE-COLLISION — 展示缩放不等于碰撞缩放

展示模型单独缩放；真正碰撞代理取Placeholder的Mesh尺寸，不能用模型比例修穿墙。

计算顺序：视觉=VisualRoot配置scale/offset/yaw；母体BoxShape.size=placeholder.mesh.AABB.size；弱敌Cylinder.radius=length(Vector2(mesh_size.x,mesh_size.z))*.5; height=mesh_size.y

取整：浮点计算；未显式取整。限制：以表达式中的clamp/min/max及使用条件为准。条件：当前源码分支；动态场景结果不据此冒充实测。

例子：弱敌Placeholder宽1m、长1.2m，碰撞半径sqrt(1²+1.2²)/2≈.7810m；把蜥蜴视觉scale改大，不会自动改变这个半径。

输入参数ID：PAR-PRESENTATION-ANIMAL_VISUAL-MODEL_SCALE、PAR-PRESENTATION-ANIMAL_VISUAL-HEIGHT_OFFSET、PAR-PRESENTATION-ANIMAL_VISUAL-HORIZONTAL_OFFSET、PAR-PRESENTATION-ANIMAL_VISUAL-YAW_DEGREES、PAR-PRESENTATION-MAIN-SIZE-2D12A37312、PAR-PRESENTATION-MAIN-SIZE-85172D6707。输出是上述表达式的结果；不是另一个独立维护的配置值。

代码来源：scripts/behavior/animal_visual.gd:_apply；enemy.gd:_ready；mother.gd:_ready。公式状态：UNKNOWN；UNVERIFIED（除另列启动采样值外）。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。

#### F-P03-ROSTRUM-PARTITION — 头颌空间分区与爪尖归属

只按z切头会误收幼体前爪。头区须同时满足前向、最低高度与头部横向窗口；切缝后面邻接符号选择上下颌，独立爪尖盒覆盖为对应hand。

计算顺序：head=(z<hinge_z)&&(y>head_min_y)&&abs(x-head_center_x)<head_half_width; jaw=head&&split_surface_tag==1; upper=head&&!jaw; distal_box overrides to hand.side=1

取整：Floating point; 1e-6m bisection tolerance from source config; no integer coordinate rounding。限制：No production collision/query; no opposite side limb influence; max4 weights; no axis-only head classification。条件：P03 v3 authoring and isolated preview。

例子：Juvenile v1 2663 low anterior paw vertices assigned jaw/head; v4 distal 32401L/35960R follow corresponding hand matrices within3.8e-8m

输入参数ID：PAR-PRESENTATION-P03-RIG-MOTHER-POINTS、PAR-PRESENTATION-P03-RIG-MOTHER-JAW-PLANE、PAR-PRESENTATION-P03-RIG-MOTHER-HURTBOX-SIZE-M、PAR-PRESENTATION-P03-RIG-JUVENILE-POINTS、PAR-PRESENTATION-P03-RIG-JUVENILE-JAW-PLANE、PAR-PRESENTATION-P03-RIG-JUVENILE-HURTBOX-SIZE-M、PAR-PRESENTATION-P03-RIG-MOTHER-MOUTH-GEOMETRY、PAR-PRESENTATION-P03-RIG-MOTHER-DISTAL-REGIONS-M、PAR-PRESENTATION-P03-RIG-JUVENILE-MOUTH-GEOMETRY、PAR-PRESENTATION-P03-RIG-JUVENILE-DISTAL-REGIONS-M。输出是上述表达式的结果；不是另一个独立维护的配置值。

代码来源：tools/animal_assets/rig_weights.py;mouth_geometry.py;landmarks.json。公式状态：PROPOSED；VERIFIED isolated skin/matrix; user visuals WAITING_VISUAL。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。

#### F-P03-ORAL-SECTION — 切缝截面驱动自建口腔

实际皮肤与口平面交线构成口腔轮廓，生成牙龈、上下颚内壁、舌面和牙齿。不是外部下载资产或AABB口部占位。

计算顺序：L=abs(tip_z-hinge_z); slope=(tip_y-hinge_y)/(tip_z-hinge_z); plane_y(z)=hinge_y+slope*(z-hinge_z); inner=C+(contour-C)*gum_inner_ratio; oral_y=plane_y +/- L*cavity_depth_ratio; tooth_radius=L*radius_ratio; tooth_height=L*height_ratio

取整：Floating point coordinates; teeth count integer, 8 sides per tooth mesh diagnostic topology。限制：Source/UV retained; authored oral palette is a proposal; physiological/visual accuracy not automatically inferred。条件：P03 original oral geometry; no new P04 clip or gameplay。

例子：At25degrees source upper oral error0; juvenile lower palate moves0.038684m; actual jaw/mouth appearance requires user review

输入参数ID：PAR-PRESENTATION-P03-RIG-MOTHER-POINTS、PAR-PRESENTATION-P03-RIG-MOTHER-JAW-PLANE、PAR-PRESENTATION-P03-RIG-MOTHER-HURTBOX-SIZE-M、PAR-PRESENTATION-P03-RIG-JUVENILE-POINTS、PAR-PRESENTATION-P03-RIG-JUVENILE-JAW-PLANE、PAR-PRESENTATION-P03-RIG-JUVENILE-HURTBOX-SIZE-M、PAR-PRESENTATION-P03-RIG-MOTHER-MOUTH-GEOMETRY、PAR-PRESENTATION-P03-RIG-MOTHER-DISTAL-REGIONS-M、PAR-PRESENTATION-P03-RIG-JUVENILE-MOUTH-GEOMETRY、PAR-PRESENTATION-P03-RIG-JUVENILE-DISTAL-REGIONS-M。输出是上述表达式的结果；不是另一个独立维护的配置值。

代码来源：tools/animal_assets/mouth_geometry.py;landmarks.json。公式状态：PROPOSED；VERIFIED isolated bound meshes; WAITING_USER_VISUAL。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。

#### F-P03-TRIPO-CAVITY-FIT — 实际Tripo内腔提取与双骨逆绑定

保留内向可见组织/连通牙齿及原UV；分别映射母幼真实v4切口截面，不使用骨缩放。

计算顺序：t=clamp((sourceX-x0)/(x1-x0),0,1); u=clamp(-sourceY/sourceHalfWidth,-maxWidth,maxWidth); f=clamp((sourceZ-floor)/(roof-floor),-.2,1.2); arch=max(0,1-u*u)*sin(pi*t); w=smoothstep(blendLower,blendUpper,f); P=fCompressed*H*upper+(1-fCompressed)*J*lower; bind=(w*H3+(1-w)*J3)^-1*(P-w*Ht-(1-w)*Jt); recess X using 1-(1-upperWidth)*w

取整：Integer samples/counts; float geometry, no position quantization。限制：Positive profile spans/widths/gaps and blendUpper>blendLower; invertible mixed matrix. No runtime clamp implied.。条件：Only these two hash-checked candidates and v4 contours; offline generation, no production migration。

例子：Mother gap.006m/arch.014m/floor.008m; juvenile.0018/.004/.0025m; blend fractions.35/.65. Mixed skin evaluated0/25/45deg max error<3e-7m; source units not metres.

输入参数ID：PAR-PRESENTATION-TRIPO-CAVITY-EXTRACTION、PAR-PRESENTATION-TRIPO-CAVITY-MOTHER-FIT、PAR-PRESENTATION-TRIPO-CAVITY-JUVENILE-FIT、PAR-PRESENTATION-P03-RIG-MOTHER-MOUTH-GEOMETRY、PAR-PRESENTATION-P03-RIG-JUVENILE-MOUTH-GEOMETRY。输出是上述表达式的结果；不是另一个独立维护的配置值。

代码来源：tools/animal_assets/tripo_cavity_extract.py:extract; tripo_cavity_fit.py:fit; tripo_fit.json。公式状态：PROPOSED；VERIFIED isolated actual skin/mapping; user visual and performance UNVERIFIED。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。

#### F-P04-SUPPORT-GAIT — P04原地支撑和连续回摆

Offline wrist/ankle targets only; no guarantee of skin contact or production Motor behavior

计算顺序：p=(time/duration+foot_phase)%1; support travel=.5-p/duty; swing u=(p-duty)/(1-duty), m=-(1-duty)/duty, travel=-.5+3u^2-2u^3+m*(2u^3-3u^2+u); lift=lift_m*sin(pi*u)^2; support_speed=stride_m/(duty*duration_s); stride_distance_m=stride_m/duty; longitudinal_offset=stride_m*travel*envelope*side_ratio*direction_sign; envelope=pulse?sin(pi*p)^2:start?smoothstep(p):stop?1-smoothstep(p):1

取整：Sample count round(duration_s*fps); fractional final frame retains .78s; float matrices。限制：0<stance_fraction<1 and duration>0 required. Current resources satisfy; no runtime gameplay clamp. Reference speed proposal is visual support velocity, not production movement。条件：Only mode=walk in offline P04 clips; juvenile idle/alert do not evaluate support formula。

例子：low_walk .10/(.72*1.6)=.08680556m/s; high_walk .11/(.72*1.2)=.12731481m/s. Reverse and drag direction_sign=-1; no Motor speed changes.

输入参数ID：PAR-PRESENTATION-P04-MOTHER-ANIMATION-METADATA、PAR-PRESENTATION-P04-JUVENILE-ANIMATION-METADATA。输出是上述表达式的结果；不是另一个独立维护的配置值。

代码来源：tools/animal_assets/author_caiman_actions.py:pose/limb; resources/animal/{mother,juvenile}_p04_v1.tres。公式状态：PROPOSED；VERIFIED sampled32clips including new walk variants; source IK <2.2e-7m; mesh contact and C1 runtime velocity UNVERIFIED。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。

#### F-P04-ACTION-CURVES — P04捕猎反应/水陆展示曲线

Offline pose authoring only. Curve amplitudes/axes/timings in mother AnimationSet; no gameplay displacement, hits or partner constraints.

计算顺序：p=t/duration; S=p^2*(3-2*p); sin=sin(2*pi*cycles*p+phase_rad); pulse=sin(pi*p)^2; ease=S; release=1-S; constant=1; angle_rad=bias_rad+amplitude_rad*curve; visual_pelvis_height_m=height_offset_m*curve; quaternion key sign flips if dot(previous,current)<0

取整：Frames round(duration*30); fractional end frame retained; float matrices/quaternions。限制：Current duration>0 and duty in(0,1); no production parameter clamping. Curves do not establish mesh-ground, water or paired interaction alignment.。条件：20 new mother display clips only; juvenile no new locomotion/action abilities。

例子：roll1.6s at p=.5: S=.5, pelvis Y rotation=2*pi*.5=pi; root translation zero. Death2.2s ends at pelvis .85rad / -.045m visual offset and holds; no gameplay death.

输入参数ID：PAR-PRESENTATION-P04-MOTHER-ANIMATION-METADATA。输出是上述表达式的结果；不是另一个独立维护的配置值。

代码来源：tools/animal_assets/caiman_action_poses.py:apply/curve; author_caiman_actions.py:bake; mother_p04_v1.tres。公式状态：PROPOSED；VERIFIED5phase head roundtrip per clip under1mm; new20visual UNVERIFIED。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。

#### F-P06-ANIMATION-CLOCK — P06.1单动作钟与实际速度步态

动作固定逻辑时钟，Tree按同钟seek；移动按实际速度，环境循环另有展示钟。

计算顺序：action_time fixed physical clock;generic active_start/end withlegacy fallback;newcharge clip times/markers derived fromAttackProfile.phases_seconds;Motion samples same previous/time,includes crossed trajectoryknots;Motor sole root writer;cancel clears clock windows andMotion segments,airbornefall continues;visual fade holds last time

取整：Float seconds/radians; gait cycle floor, phase positive modulo; seek clamped for nonloops。限制：No damage consumer; P06 support phase now authoritative for corrected legs, old source clip phases retained. Water still simulated.。条件：P06.1 standalone two-mother scene only; no damage consumer, no actual water probe; phase alignment/Look/Jaw and other species remain P06.2。

例子：Newprofile.3windup+.2active+.6recovery=1.1s;oldbite.15/.33/.78remain;bothsample sameclock.

输入参数ID：PAR-PRESENTATION-P04-MOTHER-ANIMATION-METADATA、PAR-WORLD-ANIMAL_LAB-PROFILE-GAIT_MIN_RATE、PAR-WORLD-ANIMAL_LAB-PROFILE-GAIT_MAX_RATE、PAR-WORLD-ANIMAL_LAB-PROFILE-MOTION_IDLE_SPEED_MPS、PAR-PRESENTATION-P06-ANIMATION-START_BLEND_S、PAR-PRESENTATION-P06-ANIMATION-GAIT_BLEND_S、PAR-PRESENTATION-P06-ANIMATION-STOP_BLEND_S、PAR-PRESENTATION-P06-ANIMATION-TURN_BLEND_S、PAR-PRESENTATION-P06-ANIMATION-WADE_BLEND_S、PAR-PRESENTATION-P06-ANIMATION-SWIM_BLEND_S、PAR-PRESENTATION-P06-ANIMATION-DIVE_BLEND_S、PAR-PRESENTATION-P06-ANIMATION-ACTION_BLEND_S、PAR-PRESENTATION-P06-ANIMATION-HURT_BLEND_S、PAR-PRESENTATION-P06-ANIMATION-DEATH_BLEND_S、PAR-PRESENTATION-P06-ANIMATION-BANK_BLEND_S、PAR-PRESENTATION-P06-ANIMATION-TURN_IDLE_THRESHOLD_RADPS、PAR-PRESENTATION-P06-ANIMATION-PREVIEW_CAMERA_POSITION_M、PAR-PRESENTATION-P06-ANIMATION-PREVIEW_SUN_DEGREES。输出是上述表达式的结果；不是另一个独立维护的配置值。

代码来源：scripts/animal/action_clock.gd; scripts/animal/skeletal_animation_driver.gd。公式状态：PROPOSED；29 charge/head+27 movement+63 contracts+40 action+25 posture PASS;visual/hardwareUNVERIFIED。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。

#### F-P06-CAMERA-FRAMING — P06当前母体观察取景

骨架静止包络决定构图，不使用未求值蒙皮原始AABB；视角跟随角色根平移，不跟随每帧头骨抖动。

计算顺序：rest_rig_bounds determines framed_span; perspective_distance=framed_span/min(viewport_aspect,1)/(2*tan(fov_rad/2)); seed offset gives azimuth/elevation; follow selected root translation preserving zoom/pan; F side/TAB refit

取整：Godot float metres and radians; orthographic size in metres; no gameplay changes。限制：Frustum pass covers rest bones only, not all deformed mesh vertices/actions; visual UNVERIFIED. Original orbit defaults unchanged, existing unmapped controls are not newly registered defaults.。条件：P06 standalone lab only。

例子：Perspective projection;60deg existing FOV; low side-front seed(4,1.5,3); selected actor framing/follow.

输入参数ID：PAR-PRESENTATION-P06-ANIMATION-PREVIEW_CAMERA_POSITION_M、PAR-WORLD-ANIMAL_LAB-PROFILE-BODY_SIZE_M、PAR-WORLD-ANIMAL_LAB-CONFIG-CAMERA_FOV_DEGREES。输出是上述表达式的结果；不是另一个独立维护的配置值。

代码来源：scripts/animal/animation_lab.gd; tools/animal_assets/preview_orbit_camera.gd。公式状态：PROPOSED；35 feedback and40 action checks PASS; final import/12frames0; perspective, visual UNVERIFIED。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。

#### F-P06-ADAPTIVE-SUPPORT — P06动态步幅/步频与支撑脚

原Motor移速不变，步幅和频率共同匹配实际速度，Tree后只改腿骨；P06派生clip解决重张嘴/游泳表现。

计算顺序：land_normal=across_limb_attachments cross(front_minus_rear_attachments);target ankles share support-height; max_stride from4 limb reaches; preferred=walk_cadence ifGround andspeed<=walk_speed (including float approximate equality),else originalpreferred; cadence=max(preferred,effective_speed/max_stride);stride=effective_speed/cadence;world planted anchors and2-bone IK afterTree unchanged;surface model pitch follows current head-tail axis and head-axis sitswater_level-axis_depth

取整：Float m/s,Hz,m,rad; floor cycle ID and positive modulo; technicalEPS1e-6 guards division/IK acos domain。限制：Flat lab support only; no full terrain/slope IK, mesh sole contact or realism/GPU/hardware proof. At4.5m/s small rig requires10.696Hz cadence; high-rate short-burst appearance must be reviewed. WaterSIM only.。条件：P06 standalone selected mother; support applied after same-tick Tree and before final event processing, disabled for swim/death/heavy hurt。

例子：Current .7m/s walk=.3674642m*1.904954Hz;normal Shift shortburst5/.35m/s unchanged; SurfaceSwim4.5m/s preserved. Old10.696Hz@4.5 is prior walk policy.

输入参数ID：PAR-PRESENTATION-P06-ANIMATION-GAIT_PREFERRED_CADENCE_HZ、PAR-PRESENTATION-P06-ANIMATION-GAIT_SUPPORT_FRACTION、PAR-PRESENTATION-P06-ANIMATION-GAIT_REACH_RATIO、PAR-PRESENTATION-P06-ANIMATION-GAIT_FOOT_LIFT_M、PAR-PRESENTATION-P06-ANIMATION-FOOT_SOLE_CLEARANCE_M、PAR-PRESENTATION-P06-ANIMATION-FOOT_PROBE_DISTANCE_M、PAR-PRESENTATION-P06-MOTHER-ANIMATION-OVERRIDES、PAR-PRESENTATION-P04-MOTHER-ANIMATION-METADATA、PAR-WORLD-ANIMAL_LAB-PROFILE-BODY_SIZE_M、PAR-WORLD-ANIMAL_LAB-PROFILE-MOTION_IDLE_SPEED_MPS。输出是上述表达式的结果；不是另一个独立维护的配置值。

代码来源：scripts/animal/adaptive_gait.gd; skeletal_animation_driver.gd; animation_graph.gd; resources/animal/mother_p06_v1.tres。公式状态：PROPOSED；25 posture+35 feedback+40 action regressions PASS;visual/hardware UNVERIFIED。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。

#### F-P06-WALK-SURFACE — P06步行独立降速与水平游泳姿态

用户最新要求覆盖上一轮全部保留速度；仅Ground普通步行降速，其他状态原速度；游泳在可见模拟平面匹配头背尾。

计算顺序：Ground && !sprint && !quick_turn =>forward*=min(1,walk_speed/(move_speed*(forward>=0?forward_multiplier:1))); preferredwalk frequency separate; limb_attachment_normal aligns fore/hind attachment planes;surfaceNormal=RIGHT cross(animatedHead-animatedTail);basis=slerp(land_basis,flattened_surface_basis,water_weight);surfaceHeight=water_level-actor_root_y-transformed_head_y-axis_depth;water_weight/speed_weight/turn_weight=move_toward(previous,target,dt/swim_blend_s);afterUNCHANGEDsurface bodyplacement,onlyneckrotation aligns calibratedskin snout towater;freeze baseline bodyplacement duringactualsurfaceleap andfall soheightcompensationdoesnotcancelMotor motion

取整：Float m/s,Hz,m,rad. is_equal_approx avoids.700006m/s measured speed selecting old cadence branch; no Inspector range or strict cap inferred.。限制：Blender CPU mesh check only3 isolatedphase.25 poses,notwhole-cycleGodotGPU; no realbuoyancy/P07 probe. Directional pose goals approved, exactvalues PROPOSED. Higher speed support retains earlier limits.。条件：步行限速同时用于 P06 原实验场与 P13 鳄鱼坡道。此条游泳姿态证据来自 P06 模拟水面。。

例子：Walk.7m/s/~1.905Hz retained;bodyrawreferenceatwater-.025,postnecksnoutatwater.35;actualhead canlift whileback/tail/modelplacement remainunchanged.

输入参数ID：PAR-PRESENTATION-P06-ANIMATION-WALK_SPEED_MPS、PAR-PRESENTATION-P06-ANIMATION-WALK_CADENCE_HZ、PAR-PRESENTATION-P06-ANIMATION-SWIM_WATER_LEVEL_M、PAR-PRESENTATION-P06-ANIMATION-SWIM_AXIS_DEPTH_M、PAR-PRESENTATION-P06-ANIMATION-SWIM_SURFACE_COLOR、PAR-PRESENTATION-P06-ANIMATION-SWIM_BLEND_S、PAR-PRESENTATION-P06-MOTHER-ANIMATION-OVERRIDES、PAR-PRESENTATION-P06-ANIMATION-GAIT_PREFERRED_CADENCE_HZ、PAR-WORLD-ANIMAL_LAB-PROFILE-BODY_SIZE_M。输出是上述表达式的结果；不是另一个独立维护的配置值。

代码来源：scripts/animal/animation_lab.gd;scripts/animal/animal_intent.gd;scripts/animal/terrain_pose_lab.gd;adaptive_gait.gd;skeletal_animation_driver.gd;resources/animal/mother_p06_v1.tres;author_caiman_actions.py。公式状态：PROPOSED；29 charge/head+27 movement+63 contracts+40 action+25 posture PASS;visual/hardwareUNVERIFIED。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。

#### F-P06-SURFACE-HEAD — P06只抬颈头对准嘴尖水面

保留既有body/back/tail/modeltransform,以源网格鼻尖绑定head骨localpoint,只旋转neck_01。

计算顺序：localTip=inverse(modelInv*skWorld*headRest)*measuredModelSkinPoint;worldTip=skWorld*headPose*localTip;pivot=skWorld*neckPose.origin;delta=tip-pivot;r=length(delta);theta=asin(clamp((waterY-pivotY)/r,-1,1))-atan2(delta.y,length(delta.xz));theta=clamp(theta,+/-maxpitch)*surface/recoveryweight;neck.basis=Quat(horizontal_tip crossUP,theta)*neck.basis

取整：floatmetres/radians,1e-6radiusguard;asinclamp;maxangle.35rad。限制：Onecalibratedsnoutskinpoint,notfullmouthmesh/contact/hitproof;visualGPU/realwaterUNVERIFIED。条件：AliveP06SurfaceSwim withnoaction;P04/defaultdriversunchanged。

例子：RawtipY.3144367=>.35000005;30breathing samples max8.34465e-8m;model/chest/pelvis/tailpointspreserved

输入参数ID：PAR-PRESENTATION-P06-ANIMATION-SWIM_SNOUT_TIP_MODEL_M、PAR-PRESENTATION-P06-ANIMATION-SWIM_HEAD_MAX_PITCH_RAD、PAR-PRESENTATION-P06-ANIMATION-SWIM_WATER_LEVEL_M、PAR-PRESENTATION-P06-ANIMATION-SWIM_AXIS_DEPTH_M。输出是上述表达式的结果；不是另一个独立维护的配置值。

代码来源：surface_head_alignment.gd;adaptive_gait.gd;animation_settings.gd;sourcecaiman_tripo_v2.blend。公式状态：PROPOSED；Head-onlydirected checksPASS,noactualGPUmeshproof。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。

#### F-P06-LOCAL-TRANSITIONS — P06局部叠层与SIM潜浮/上下岸过渡

低姿态独立子树共享脚相位；看向/下颌按意向限制且服从动作/交互/死亡优先级。潜浮上下岸仅推进动画，不推进真实水体物理。

计算顺序：look=clamp(input,-1,1)/max(1,abs(x)+abs(y));Q=Yaw(-x*yawLimit)*Pitch(y*pitchLimit);localRot=parentGlobalRest^-1*Q*boneGlobalRest;Jaw=Pitch(-clamp(open,0,1)*jawLimit);Dive:Enter->Loop after enter.duration;Surface->SurfaceSwim after surface.duration;Bank Enter->Ground or Exit->SurfaceSwim after clip.duration;surfaceFraction=clamp(stageTime/duration,0,1) or1-phase;waterWeight=move_toward(previous,surfaceFraction,dt/swimBlend)

取整：Float radians/seconds; phase clamped0..1, no integer timing quantization. Stage completion sampled once per physical tick.。限制：Known compatible Mother skeleton only; mandatory mask mismatch is an error; Jaguar/tegu rig/clip authoring belongs P09/P10; no GPU visual, capture gameplay, real water or hardware proof.。条件：P06 standalone lab, keyboard optional local controls and explicit SIM buttons。

例子：Yaw1=>.45rad, pitch1=>.25rad; diagonal1,1 normalized to.5,.5. Jaw1=>-.35rad skeleton-world X; bank timings reuse existing resource clip durations.

输入参数ID：PAR-PRESENTATION-P06-ANIMATION-LOOK_YAW_LIMIT_RAD、PAR-PRESENTATION-P06-ANIMATION-LOOK_PITCH_LIMIT_RAD、PAR-PRESENTATION-P06-ANIMATION-IDLE_JAW_OPEN_RAD、PAR-PRESENTATION-P06-ANIMATION-SWIM_BLEND_S、PAR-PRESENTATION-P06-ANIMATION-BANK_BLEND_S、PAR-PRESENTATION-P06-ANIMATION-DIVE_BLEND_S、PAR-PRESENTATION-P06-MOTHER-ANIMATION-OVERRIDES。输出是上述表达式的结果；不是另一个独立维护的配置值。

代码来源：scripts/animal/animation_settings.gd;scripts/animal/local_pose_graph.gd;scripts/animal/animation_context.gd;scripts/animal/animation_graph.gd;scripts/animal/skeletal_animation_driver.gd;scripts/animal/animation_clip_loader.gd;scripts/animal/adaptive_gait.gd;scripts/animal/animal_intent.gd;scripts/animal/animation_lab.gd;tests/animal_animation_remaining_test.gd。公式状态：PROPOSED；34 remaining+94 regression checks PASS; generation reset restarts death clock。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。

#### F-P06-ADAPTIVE-TURN — 母鳄按实际转角采样转向动画

Motor 实际角速度决定方向、幅度和取样进度，陆地与水面沿用原资源的转向片段。

计算顺序：signed_turn = sign(omega)*clamp((abs(omega)-idle_threshold)/(limit-idle_threshold),0,1); weight = move_toward(previous,signed_turn,dt/blend_s); clip contribution = abs(weight); land phase += abs(signed_turn)*dt/clip_duration; water phase += max(swim_speed_ratio,abs(signed_turn))*dt/reference_duration

取整：浮点弧度每秒、秒、状态权重；循环相位取 1 的余数。。限制：低于已有死区时幅度为零；转速上限不超过死区时不计算归一化。目标权重最大为 1。。条件：P06 母鳄，陆地及涉水叠加转身，水面叠加游泳转向。非母鳄仍沿用各自动画路径。。

例子：Main 上限 1 rad/s、死区 0.05 rad/s，实际 0.25 和 0.80 rad/s 分别得到约 0.211 和 0.789 的稳定权重。

输入参数ID：PAR-PRESENTATION-P06-ANIMATION-TURN_IDLE_THRESHOLD_RADPS、PAR-PRESENTATION-P06-ANIMATION-TURN_BLEND_S、PAR-PRESENTATION-P06-ANIMATION-SWIM_BLEND_S、PAR-MOTHER-MOTHER-TURN_SPEED、PAR-WORLD-P07-WATER-TURN_SPEED_RADPS。输出是上述表达式的结果；不是另一个独立维护的配置值。

代码来源：scripts/animal/animation_graph.gd scripts/animal/skeletal_animation_driver.gd tests/main_mother_p06_test.gd。公式状态：PROPOSED；Main 实际骨骼幅度、相位、换向和释放通过。GPU 画面与硬件 UNVERIFIED。。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。

#### F-P14-TEGU-DISPLAY-SCALE — Main 泰加蜥展示体长



计算顺序：display_length = posed_unscaled_length * tegu_p10_visual_scale

取整：Main uses scale 1.3. Bounds reported to 0.001 m.。限制：Only the visible model; measurements refer to the sampled pose.。条件：Main with use_tegu_p10.。

例子：1.210 * 1.3 = 1.573 m, compared with the current 1.575 m juvenile.

输入参数ID：PAR-PRESENTATION-MAIN-TEGU-P10-VISUAL-SCALE。输出是上述表达式的结果；不是另一个独立维护的配置值。

代码来源：scripts/core/game_loop.gd scripts/animal/tegu_ai_port.gd scripts/animal/skeletal_animation_driver.gd scenes/level01/juvenile_visual.tscn。公式状态：PROPOSED；VERIFIED_OPENGL_SKINNED_BOUNDS。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。

### 改数值之前

先从Parameter ID查询注册表的calculation_dependencies、formula_ids、scene_overrides、use_sites和runtime_assignments。后两项含词法候选，必须核对对象身份；确认覆盖链见注册表notes和[覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)。当前所属系统改变不重建Parameter ID；重命名要保留迁移别名。

未确认：绝大多数正式设计值、未采样状态的动态最终值、真实摄像头/USB/音频体感。纯配置直接赋值的公式为N/A；未知上下限或历史为UNKNOWN，不能猜测。

#### F-G02-JUVENILE-WATER-POSE — 幼体水线、游动骨姿与受惊混合

开场第七幕以护送速度维持划水，尾巴和四肢继续摆动。警报姿态、转向、水线及收势仍由同一水中动画处理。

计算顺序：水线局部高度 = lerp(骨盆高度, 头骨高度, 水线比例)。展示世界高度 = max(水底 − 网格最低点 × 展示比例, 水面 − 水线局部高度 × 展示比例 + 起伏 − 恐惧权重 × 下沉量)。

取整：米、秒和弧度以浮点计算。。限制：变更仅作用于模型及骨骼。视觉变量不驱动物理位姿、命中判定或生命。。条件：守护和开场水中幼体。警报状态驱动防御姿势，第七幕护送同时保持划水。。

例子：当前比例 2.25，受惊层附加下沉为 0.066 m，水底夹紧优先。定向样本持续态含起伏差约下降 0.071 m，头骨仍在水面上。直游时吻端展示局部横向峰峰值约 0.057 m。 受惊权重和游速采样均为 1 时，常规警戒划水强度为 0.18，稳定护送阶段的划水强度为 1。

输入参数ID：PAR-PRESENTATION-GUARD-JUVENILE-WATERLINE-BLEND、PAR-PRESENTATION-GUARD-JUVENILE-STROKE-RATE-HZ、PAR-PRESENTATION-GUARD-JUVENILE-TAIL-SWING-RAD、PAR-PRESENTATION-GUARD-JUVENILE-PADDLE-SWING-RAD、PAR-PRESENTATION-GUARD-JUVENILE-STEERING-BEND-RAD、PAR-PRESENTATION-GUARD-JUVENILE-SURFACE-BOB-M、PAR-PRESENTATION-GUARD-JUVENILE-FEAR-DIP-M、PAR-PRESENTATION-GUARD-JUVENILE-POSE-RESPONSE-PER-SEC、PAR-PRESENTATION-GUARD-JUVENILE-HEAD-SWIM-SWAY-RAD、PAR-PRESENTATION-GUARD-JUVENILE-HEAD-SCAN-RAD、PAR-PRESENTATION-GUARD-JUVENILE-FEAR-POSE-RAD、PAR-PRESENTATION-GUARD-JUVENILE-STARTLE-SECONDS、PAR-FLOW-JUVENILE-GROUP-SWIM-SPEED-LIMIT-MPS、PAR-FLOW-JUVENILE-GROUP-TURN-SPEED-DEGREES。输出是上述表达式的结果；不是另一个独立维护的配置值。

代码来源：scripts/guard_loop/juvenile_water_visual.gd scripts/guard_loop/guard_map.gd logs/agent_workflow/g02_juvenile_expression/final-expression-engine.log tests/opening_juvenile_swim_test.gd logs/agent_workflow/o16_opening_swim/summary.md。公式状态：PROPOSED；Godot 4.7.2 正常入口 35 项通过，含直游头骨和吻端实际摆动、静浮侧看、即时惊缩与持续恐惧、收势和解冻。窗口观感 UNVERIFIED。 O16 第七幕五只持续警报时均测到实际尾骨摆动，窗口观感 UNVERIFIED。。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。

#### F-G02-GUARD-DEATH-POSE — 守护副本死亡展示



计算顺序：设动画时长为 D，当前动画时间为 t。p = smoothstep(0,D,t)，速率 r = lerp(1,特写结束速度,p)，每物理帧的动画步长 = min(D − t,物理步长 × r)。幼体过渡权重 w = smoothstep(0,1,clamp(t / D,0,1))。展示高度 = max(水底高度 − 侧翻后模型包围盒最低点,死亡起始高度 − w × 下沉量)。母体播放时刻 = min(t,P04 死亡片段时长)。叠层透明度系数 = 配置 A 通道 × smoothstep(0,1,推进后动画时间 / D)。

取整：物理帧离散推进，动画步长以剩余动画秒数封顶。。限制：局部时钟只推进展示及骨姿。物理根保持在致命一击后的位置。特写保持末姿直到重载。。条件：独立守护、完整开场或合场守护中，幼体群或母体生命归零。。

例子：按 60 Hz 和默认 0.35 倍末速推算，幼体 1.35 s 动画用 136 个物理帧播完，母体 2.2 s 片段用 222 帧播完。幼体末姿侧倒 1.20 rad，下沉量仍受水底限制。推进到动画时间一半时默认叠层 A 为 0.11，末姿为 0.22。

输入参数ID：PAR-PRESENTATION-P06-ANIMATION-DEATH_BLEND_S、PAR-PRESENTATION-P04-MOTHER-DEATH-CLIP-SECONDS、PAR-PRESENTATION-GUARD-DEATH-SLOW-MOTION-RATE、PAR-PRESENTATION-GUARD-DEATH-TINT-COLOR、PAR-PRESENTATION-GUARD-JUVENILE-DEATH-SECONDS、PAR-PRESENTATION-GUARD-JUVENILE-DEATH-ROLL-RAD、PAR-PRESENTATION-GUARD-JUVENILE-DEATH-SINK-M、PAR-PRESENTATION-GUARD-JUVENILE-DEATH-HEAD-DROP-RAD。输出是上述表达式的结果；不是另一个独立维护的配置值。

代码来源：scripts/guard_loop/guard_loop.gd scripts/guard_loop/guard_death_view.gd scripts/guard_loop/juvenile_water_visual.gd scripts/animal/skeletal_animation_driver.gd resources/animal/mother_p04_v1.tres tests/guard_life_test.gd。公式状态：PROPOSED；历史守护死亡展示 79/79。2026-12-10 同入口验证首只、第五只及岸上和水中母体取景、渐慢、末姿和重开。独立守护及完整开场核查全屏橙色渐深、半透明末姿和重开清除。编辑器观感与真实敌人通关 UNVERIFIED。。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。

<!-- PARAMETER_REGISTRY_GENERATED_END -->
