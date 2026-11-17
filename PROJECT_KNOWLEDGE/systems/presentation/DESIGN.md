# 镜头、动物展示与界面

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

底部目标文字说明教学/遭遇阶段；F1调试面板显示状态，V开关身体识别小预览；F3显示区域/路径等开发辅助，F4是全图相机。J/K/L与U为开发行为快捷，不能作为正常通关证据。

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
| <a id="par-presentation-main-size-2d12a37312"></a>**PAR-PRESENTATION-MAIN-SIZE-2D12A37312**<br>场景属性：size<br>配置SubResource/Mesh_mother的size；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → Vector3(1.6, 0.55, 2.8) | UNVERIFIED | m（当前世界坐标约定）<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-presentation-main-size-527f81e549"></a>**PAR-PRESENTATION-MAIN-SIZE-527F81E549**<br>场景属性：size<br>配置SubResource/Mesh_ground的size；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → Vector3(28, 0.2, 28) | UNVERIFIED | m（当前世界坐标约定）<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-presentation-main-size-85172d6707"></a>**PAR-PRESENTATION-MAIN-SIZE-85172D6707**<br>场景属性：size<br>配置SubResource/Mesh_threat的size；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → Vector3(1, 0.65, 1.2) | UNVERIFIED | m（当前世界坐标约定）<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-presentation-main-size-9e1210b1fa"></a>**PAR-PRESENTATION-MAIN-SIZE-9E1210B1FA**<br>场景属性：size<br>配置SubResource/Mesh_hatchling的size；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → Vector3(0.5, 0.35, 0.9) | UNVERIFIED | m（当前世界坐标约定）<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-presentation-mother-collision_size"></a>**PAR-PRESENTATION-MOTHER-COLLISION_SIZE**<br>母体碰撞盒尺寸<br>复制Placeholder Mesh AABB，不随VisualRoot模型缩放改变 | N/A（由网格形状运行时计算） → Vector3(1.6, 0.55, 2.8) | Vector3(1.6, 0.55, 2.8) | m（宽高长）<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |

### 类别 I

| ID／名称／用途 | 默认 → 当前实现 | 运行时有效值 | 单位／范围 | 增大／减小 | 设计／实现状态 |
|---|---|---|---|---|---|
| <a id="par-presentation-animal_visual-height_offset"></a>**PAR-PRESENTATION-ANIMAL_VISUAL-HEIGHT_OFFSET**<br>动物展示高度偏移<br>配置动物展示高度偏移；适用对象与分支见来源、使用条件和关联公式。 | 0.0 → 0.0 | Main/MotherPlaceholder/VisualRoot=-0.7; Main/EnemyPlaceholder/VisualRoot=-0.325 | m（按当前世界坐标约定）<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / OVERRIDDEN |
| <a id="par-presentation-animal_visual-horizontal_offset"></a>**PAR-PRESENTATION-ANIMAL_VISUAL-HORIZONTAL_OFFSET**<br>动物展示水平偏移<br>配置动物展示水平偏移；适用对象与分支见来源、使用条件和关联公式。 | Vector2.ZERO → Vector2.ZERO | Main/MotherPlaceholder/VisualRoot=Vector2(0, 0); Main/EnemyPlaceholder/VisualRoot=Vector2(0.0069, -0.1173) | 混合/世界坐标；分量见源属性语义<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / OVERRIDDEN |
| <a id="par-presentation-animal_visual-model_scale"></a>**PAR-PRESENTATION-ANIMAL_VISUAL-MODEL_SCALE**<br>动物展示模型缩放<br>配置动物展示模型缩放；适用对象与分支见来源、使用条件和关联公式。 | 1.0 → 1.0 | Main/MotherPlaceholder/VisualRoot=0.4; Main/EnemyPlaceholder/VisualRoot=0.002 | UNKNOWN<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / OVERRIDDEN |
| <a id="par-presentation-animal_visual-model_tint"></a>**PAR-PRESENTATION-ANIMAL_VISUAL-MODEL_TINT**<br>动物展示着色<br>配置动物展示着色；适用对象与分支见来源、使用条件和关联公式。 | Color.WHITE → Color.WHITE | Main/MotherPlaceholder/VisualRoot=Color(0.5, 0.85, 1, 1); Main/EnemyPlaceholder/VisualRoot=Color(1, 0.42, 0.18, 1) | RGBA分量<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / OVERRIDDEN |
| <a id="par-presentation-animal_visual-yaw_degrees"></a>**PAR-PRESENTATION-ANIMAL_VISUAL-YAW_DEGREES**<br>动物展示偏航角<br>配置动物展示偏航角；适用对象与分支见来源、使用条件和关联公式。 | 0.0 → 0.0 | Main/MotherPlaceholder/VisualRoot=180.0; Main/EnemyPlaceholder/VisualRoot=180.0 | degree<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / OVERRIDDEN |
| <a id="par-presentation-camera_rig-anticipation_seconds"></a>**PAR-PRESENTATION-CAMERA_RIG-ANTICIPATION_SECONDS**<br>运动前瞻时间<br>配置运动前瞻时间；适用对象与分支见来源、使用条件和关联公式。 | 0.6 → 0.6 | Main/CameraRig=0.6 | s<br>0.0…1.5 | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-presentation-camera_rig-body_screen_bottom"></a>**PAR-PRESENTATION-CAMERA_RIG-BODY_SCREEN_BOTTOM**<br>母体屏幕底部比例<br>配置母体屏幕底部比例；适用对象与分支见来源、使用条件和关联公式。 | 0.96 → 0.96 | Main/CameraRig=0.96 | UNKNOWN<br>0.6…1.0 | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-presentation-camera_rig-collision_margin"></a>**PAR-PRESENTATION-CAMERA_RIG-COLLISION_MARGIN**<br>碰撞查询安全边距<br>配置碰撞查询安全边距；适用对象与分支见来源、使用条件和关联公式。 | 0.12 → 0.12 | Main/CameraRig=0.12 | m（按当前世界坐标约定）<br>0.01…0.5 | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-presentation-camera_rig-collision_radius"></a>**PAR-PRESENTATION-CAMERA_RIG-COLLISION_RADIUS**<br>镜头扫掠球半径<br>配置镜头扫掠球半径；适用对象与分支见来源、使用条件和关联公式。 | 0.35 → 0.35 | Main/CameraRig=0.35 | m（按当前世界坐标约定）<br>0.1…1.0 | ↑扩大对应查询/到达/影响范围；不同用途对难度可能相反，按公式判断。<br>↓缩小对应范围；可能改变识别、退出证明或可达性。 | UNKNOWN / VERIFIED |
| <a id="par-presentation-camera_rig-default_profile"></a>**PAR-PRESENTATION-CAMERA_RIG-DEFAULT_PROFILE**<br>默认镜头距离/俯角/前探<br>配置默认镜头距离/俯角/前探；适用对象与分支见来源、使用条件和关联公式。 | Vector3(4.2, 0.0, 1.2) → Vector3(4.2, 0.0, 1.2) | Main/CameraRig=Vector3(4.2, 0, 1.2) | 混合/世界坐标；分量见源属性语义<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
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
| <a id="par-presentation-camera_rig-pitch_degrees"></a>**PAR-PRESENTATION-CAMERA_RIG-PITCH_DEGREES**<br>镜头基础俯角<br>配置镜头基础俯角；适用对象与分支见来源、使用条件和关联公式。 | 20.0 → 20.0 | Main/CameraRig=20.0 | degree<br>10.0…80.0 | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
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

#### F-CAMERA-LIMIT — 观察角被实际镜头视场裁剪

可观察偏角要扣掉镜头本身画面角宽，不一定能达到Inspector上限。

计算顺序：vertical_half=atan(1/projection.y.y); pitch_limit=max(0,mother_vertical_view/2-vertical_half); yaw_half=max over side=±1 of atan2(abs(ray.x),-ray.z), ray=pitch_basis*(1/projection.x.x,side/projection.y.y,-1); yaw_limit=max(0,mother_view/2-yaw_half); 手动yaw偏移限min(look_max,yaw_limit)；手动pitch先限look_pitch_max，再连同基础俯角按pitch_limit裁剪

取整：先角度换算再限幅，具体横纵取决于实际视口。限制：以表达式中的clamp/min/max及使用条件为准。条件：需实际视口和镜头FOV；例子是说明，非固定当前FOV换算结果。

例子：水平视域若为160°且投影边角算得半角60°，总朝向余量20°；它可能小于look_max=24°。垂直还要计入基础俯角，不能直接把总视域余量当上下手动偏角。

输入参数ID：PAR-PRESENTATION-CAMERA_RIG-MOTHER_VIEW_DEGREES、PAR-PRESENTATION-CAMERA_RIG-MOTHER_VERTICAL_VIEW_DEGREES、PAR-PRESENTATION-CAMERA_RIG-LOOK_MAX_DEGREES、PAR-PRESENTATION-CAMERA_RIG-LOOK_PITCH_MAX_DEGREES、PAR-PRESENTATION-ENGINE-CAMERA_FOV。输出是上述表达式的结果；不是另一个独立维护的配置值。

代码来源：scripts/level01/camera_rig.gd:_view_yaw_limit/_view_pitch_limit。公式状态：UNKNOWN；UNVERIFIED（除另列启动采样值外）。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。

#### F-CAMERA-EXP — 镜头平滑与慢回中

平滑系数按秒计算，数值越大越快追上目标；它不是“完成需要几秒”。

计算顺序：alpha=1-exp(-response*dt); current=lerp(current,target,alpha); 每轴idle>=look_idle_seconds后按center_speed*dt回中；显示俯仰dt<=MAX_PITCH_FRAME_SECONDS并限角速度

取整：浮点计算；未显式取整。限制：以表达式中的clamp/min/max及使用条件为准。条件：当前源码分支；动态场景结果不据此冒充实测。

例子：response=2/s、dt=1/60s时alpha≈.03278；响应时间常数约.5s，1.5s约完成95%，不是2秒完成。

输入参数ID：PAR-PRESENTATION-CAMERA_RIG-FOLLOW_RESPONSE、PAR-PRESENTATION-CAMERA_RIG-ROTATION_RESPONSE、PAR-PRESENTATION-CAMERA_RIG-PROFILE_RESPONSE、PAR-PRESENTATION-CAMERA_RIG-LOOK_PITCH_RESPONSE、PAR-PRESENTATION-CAMERA_RIG-LOOK_PITCH_DISPLAY_SPEED、PAR-PRESENTATION-CAMERA_RIG-LOOK_IDLE_SECONDS、PAR-PRESENTATION-CAMERA_RIG-LOOK_PITCH_CENTER_SPEED_DEGREES、PAR-PRESENTATION-CAMERA_RIG-MAX_PITCH_FRAME_SECONDS。输出是上述表达式的结果；不是另一个独立维护的配置值。

代码来源：scripts/level01/camera_rig.gd:_physics_process/_advance_look/_process。公式状态：UNKNOWN；UNVERIFIED（除另列启动采样值外）。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。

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

### 改数值之前

先从Parameter ID查询注册表的calculation_dependencies、formula_ids、scene_overrides、use_sites和runtime_assignments。后两项含词法候选，必须核对对象身份；确认覆盖链见注册表notes和[覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)。当前所属系统改变不重建Parameter ID；重命名要保留迁移别名。

未确认：绝大多数正式设计值、未采样状态的动态最终值、真实摄像头/USB/音频体感。纯配置直接赋值的公式为N/A；未知上下限或历史为UNKNOWN，不能猜测。
<!-- PARAMETER_REGISTRY_GENERATED_END -->
