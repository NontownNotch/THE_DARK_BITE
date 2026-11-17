# 离线动物资产工具（P02.1）

## P04 当前动画入口（COMPLETE：32片技术采样通过 / 视觉USER_CONFIRMED）

F6 `scenes/tests/caiman_action_preview.tscn`，右键拖动环绕、中键或Shift+右键拖动平移、滚轮缩放、F默认侧面；TAB母幼，左右clip保留视角，SPACE暂停，R重播。母体30片完整表+幼体独立idle/alert；用户先后确认原12片及新增20片视觉全部通过，P04记为完成；新增20片从high_walk开始。死亡/受伤/上下岸等非循环片段播放结束保持末姿态；它们不改变生命、Motor或交互状态。

新20片：high_walk、reverse、crawl、burst、lunge_bite、hold、drag、release、struggle、roll、hurt_L/R、death、swim_turn_L/R、dive_enter、dive_loop、surface、bank_enter/exit。新GLB仅39骨动画载体和技术三角形，不显示该三角形，预览复用原母幼网格。动画不新增伤害/警报/双角色约束/水岸碰撞，幼体不新增移动或捕猎能力。生产接线留后续任务。

唯一制作参数 `resources/animal/{mother,juvenile}_p04_v1.tres` 的gait_metadata。旧12片全局output_version=v4，新20片各自clips[alias].output_version=v5。改某一片时指定新唯一版本并只改该alias的版本覆盖，其他片段不覆盖；旧GLB、原资产与源blend均保留。新曲线参数有高度m、幅度/相位rad、时长s、周期数，轴为Blender制作坐标；bone_curves的sin/pulse/ease/release/constant只生成局部骨姿，根固定。

```python
# 通过Blender MCP执行；已存在输出拒绝覆盖。实际版本须选尚未使用的新名称。
import importlib.util
spec = importlib.util.spec_from_file_location('p04', 'C:/KAIXIN/the-dark-bite/tools/animal_assets/author_caiman_actions.py')
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)
result = module.bake('mother', 'roll', 'new_unique_version')
```

author_caiman_actions.py负责解析IK/采样/四元数符号连续/单片段导出，caiman_action_poses.py负责资源曲线。每片对应独立rig_sources/p04_*版本.blend及GLB旁JSON：原始制作settings、来源/输出hash、腕踝目标误差、5组参考骨头坐标、当前Godot采样/视觉状态和历史失败。`stride_m`是支撑脚后向行程，`stride_distance_m=stride_m/stance_fraction`，参考速度为其除以duration；reverse/drag的direction_sign=-1。不把参考速度当作Motor运行速度。

先前尾链误差已修复：Godot的optimizer/enabled属于AnimationPlayer节点，而非单个Animation。必须使用 `_subresources.nodes["PATH:AnimationPlayer"]` 配置 `optimizer/enabled=false`、`compression/enabled=false`；保留不可变轨道。此前错放animations.Animation，实际73键被简化到9键；纠正后旧GLB不变，12片头位置误差<0.0009mm。[Godot官方导入器实现](https://github.com/godotengine/godot/blob/master/editor/import/3d/resource_importer_scene.cpp)提供节点作用域依据，实际4.7.2效果已本地验证。不要手改.godot缓存。

验收命令：`Godot_v4.7.2-stable_win64_console.exe --headless --path . res://scenes/tests/caiman_action_preview.tscn --quit-after 12 -- --action-check`。当前32片时长/循环端姿态/root/非静态通过，160组×39头位置对照最大0.530402mm<1mm，exit0；11非循环结束/末姿态保持也通过。该对照不是网格接地、C1全帧速度、配对交互、GPU/硬件或Python3.11实测。新增20片的这些视觉项目已获用户确认；以后改动可复查脚底、方向、腹部高度、颌/松口、360°翻滚、死亡、潜浮和上下岸。用户确认不覆盖上面列出的独立实测边界。

完整清单/哈希/准确命令/退出码与旧失败更正：`logs/agent_workflow/p04_continue/summary.json`；P04.1失败日志仍在原目录。P04现已完成；本次确认记录见logs/agent_workflow/p04_complete/summary.json，不自动执行P05/P06/P14。

## P03.4 当前入口：实际Tripo口腔已回接

F6 `scenes/tests/caiman_rig_preview.tscn`默认`tripo_fitted_preview.json`中的母幼`*_tripo_v2`；TAB切换、SPACE九姿态、1/2/3视图、V近景。旧v4加`--rig-config=res://tools/animal_assets/landmarks.json`。当前技术检查通过，色差、牙齿/嘴角接缝及原扫描残留仍WAITING_USER_VISUAL；下方P03.3“尚未取得”是历史。

新制作配置`tripo_fit.json`，原候选/v4hash受保护。`tripo_cavity_extract.py`保留真实内腔/牙齿原UV；`tripo_cavity_fit.py`按各自切口截面拟合曲面，并逆解45°head/jaw混合权重回闭口bind。派生`.blend`保留制作约束，GLB仅39变形骨，原身体/前爪保留。母体仅派生皮肤材质降低反光。现有输出拒覆盖；再次制作先在唯一配置改为新版本路径。

在Blender Python Console或MCP执行（仅已安装Blender依赖）：

```python
import sys
sys.path.insert(0, 'C:/KAIXIN/the-dark-bite/tools/animal_assets')
import tripo_cavity_fit
ctx = tripo_cavity_fit.fit('mother')  # juvenile独立执行
# 检查45°实际拟合，再导出；现有v2将明确拒覆盖
tripo_cavity_fit.export(ctx)
```

`.blend`位于`rig_sources/*_tripo_v2.blend`，运行资产位于`assets/models/animals/rigged/`。原始Tripo文件留`tripo_incoming/`，receipt未提供，版本/账户费用UNKNOWN；本轮无生成服务调用。完整证据/18张近景/测试命令在`logs/agent_workflow/p03_tripo_fit/`；不改生产Main，不自动P04。

## P03.3 当前交接：Tripo免费生成资料包（实际候选尚未取得）

用户明确否定v4嘴部真实感；P03整体仍PARTIAL，P03.2技术检查不等于美术通过。完整免费流程、两张独立母幼imagegen参考、备用英文文字提示词、收据模板和Blender回接脚本见[tripo_kit/START_HERE.md](tripo_kit/START_HERE.md)。原始下载放`assets/models/animals/tripo_incoming/{mother,juvenile}/candidate_01.glb`，同时保留实际生成记录。

本轮没有调用Tripo或消耗积分。用户在Studio Free手动选H2.5，先15积分验证母体能免费下载GLB，再做幼体，每角色最多3候选、基础预算最多90积分，实际报价/余额为准。参考图是AI概念而非准确解剖测量；Tripo结果仍需几何/纹理/接缝验收。全部新参考图已保存项目，内置imagegen提示原文随包附带。

prepare_workspace只创建受保护v4的45°拟合副本并导入原始候选；手工提取内壁后按TRIPO_HEAD_*/TRIPO_JAW_*明确命名。finalize_parts先将张口拟合网格逆变换回绑定空间，再重用head/jaw与39骨，只导出原体表+所选口腔；它不自动理解未知网格或自动完成拟合。原v4/Main不覆盖。预览新增可选`--rig-config=...`，默认仍是原landmarks；真实候选工具输出通过后才可试新的隔离配置。

验证：合成GLB导入→拟合副本→绑定空间转换→39骨/仅原皮肤与两个选定部件导出通过，原v4哈希不变；缺少明确部件命名时拒绝输出。Godot一次导入、自定义配置骨映射和默认12帧通过。**真实Tripo输入/导出/拟合/视觉/性能均UNVERIFIED**；证据`logs/agent_workflow/p03_tripo/summary.json`。文件包`deliverables/Tripo_Mouth_Free_Kit_2026-11-17.zip`；不含账号/API/新插件/生产迁移。

## P03.2 v4实现历史（技术通过，嘴部真实感随后被用户否定）

当前`landmarks.json`明确引用`*_rig_v4`，原v1资产/制作源完整保留。v2/v3是本轮诊断产物，按报告hash校验后分别归档`logs/agent_workflow/p03_2/superseded-v2/`与`superseded-v3/`。不要按下面历史v1文件名加载当前模型。

幼体问题是旧`z < hinge_z`条件把前爪尖端刷成jaw/head权重，非完全没有权重。现在`rig_weights.py`同时限制头区前向/高度/横向边界，独立`distal_regions_m`覆盖手掌与爪尖；母幼前肢和头/躯干中心依据扫描截面分别修正。导出GLB实际逐顶点检查手骨权重为1；Blender两侧抬前肢时，每个对应顶点必须匹配真实手骨矩阵，允许恰在旋转轴上的点合法静止，不再以权重和=1作为修复证据。

`mouth_geometry.py`使用已安装Blender内置[BMesh](https://docs.blender.org/api/current/bmesh.ops.html)切开真实扫描表面并分离口缝，保留UV/体表。切面采样轮廓生成上下颚内壁、牙龈、束缚舌面与牙齿，母幼分别53/45个小网格，独立head/jaw权重；没有下载模型/新依赖，全部新增口腔为原创建模。轮廓取切线凸包、内壁简化，扫描薄片/口缘粗糙与牙齿闭合穿插仍需人工审美确认，不声称解剖精确。

F6 `caiman_rig_preview.tscn`，TAB母幼、SPACE九姿态（增加45°张口）、1/2/3正侧俯、V切口腔近景；全身白杆1米。Inspector同原RigMap字典（39骨/8插槽/4被动区域），无新刚体/战斗逻辑。新几何数据在landmarks的`mouth_geometry`/`distal_regions_m`，10个复合Parameter ID及2个F-P03公式记录单位/运算/原值/当前值/来源；正式值仍UNKNOWN。

```powershell
& 'C:/Program Files/Blender Foundation/Blender 5.3/blender.exe' --background --factory-startup --python-exit-code 1 --python tools/animal_assets/rig_caiman.py -- --report logs/agent_workflow/p03_2/new-reuse.json
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . res://scenes/tests/caiman_rig_preview.tscn --quit-after 12 -- --rig-check
& 'C:/Program Files/Blender Foundation/Blender 5.3/blender.exe' --background --factory-startup --python-exit-code 1 --python tools/animal_assets/rig_review.py -- --output logs/agent_workflow/p03_2/new-review --max-seconds 75
& 'C:/Program Files/Blender Foundation/Blender 5.3/blender.exe' --background --factory-startup --python-exit-code 1 --python tools/animal_assets/rig_mouth_review.py -- --output logs/agent_workflow/p03_2/new-mouth-review
```

当前自动证据：幼体32401左/35960右手区域顶点抬肢误差<3.8e-8m，母体<1.23e-7m；张口上颚口腔误差0、下颚内壁实际运动；导出无未权重/异侧/超过4影响。Godot导入/骨映射/12帧和同输入重跑均0。48张全身三视图在`p03_2/v4-views`，18张0/25/45°口部近景在`v4-mouth`；旧错误/误判不删除，完整命令/退出码与本轮文件见`summary.json`。当前只等P03人工视觉验收，不自动P04。

## P03.1 历史初始绑定（以下为修复前记录）

`landmarks.json`是唯一离线关节/颌分区/受击区几何入口，Godot XYZ米制，逐资产源hash锁定P02 v3；不是再缩放，也不是游戏平衡配置。母幼分别取可见关节中心/尾部曲线，隐蔽颌轴为暂定估计。六个稳定Parameter ID前缀`PAR-PRESENTATION-P03-RIG-{MOTHER,JUVENILE}-`登记POINTS/JAW-PLANE/HURTBOX-SIZE-M，正式值UNKNOWN。姿态角度仅为固定诊断用例，非新动作/玩法参数。

```powershell
& 'C:/Program Files/Blender Foundation/Blender 5.3/blender.exe' --background --factory-startup --python-exit-code 1 --python tools/animal_assets/rig_caiman.py -- --report logs/agent_workflow/p03/reuse-check.json
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . res://scenes/tests/caiman_rig_preview.tscn --quit-after 12 -- --rig-check
& 'C:/Program Files/Blender Foundation/Blender 5.3/blender.exe' --background --factory-startup --python-exit-code 1 --python tools/animal_assets/rig_review.py -- --output logs/agent_workflow/p03/new-review --max-seconds 90
```

制作输出：`tools/animal_assets/rig_sources/{caiman,juvenile}_rig_v1.blend`（含.gdignore，Godot不导入，运行机不依赖Blender）；`assets/models/animals/rigged/*_rig_v1.glb/.report.json/.rig.tres`。每份39变形骨+5独立非变形控制骨；导出仅39骨，控制约束在导出副本静置姿态烘焙，不交付动作。相同工具/配置/hash仅复用；已改输出拒覆盖，新版本应改output_stem。首次新版本导入后加`--write-rig-maps`生成新.tres；已有.tres拒绝覆盖，后续仅检查。GLB及blend hash受报告保护，RigMap由Godot真实rest生成，原P01空映射不填。

F6 `scenes/tests/caiman_rig_preview.tscn`；TAB切母幼，SPACE依次闭口/张口/左右抬前肢/左右转颈/左右尾弯，1/2/3正侧俯；白杆1米。Inspector查看Skeleton骨链及独立`.rig.tres`的bones/socket_bones/socket_offsets/hurtbox_bones/hurtbox_offsets/hurtbox_sizes_m；偏移为骨局部米制，不产生Area/刚体/伤害查询。Mouth/Grab/JawTip遵守head插槽合同；BodyCenter挂pelvis，四脚接触点分别标定。

**张口FAIL**：平面分区虽可产生合法权重，封闭扫描口缝牵拉成块状，未建立可信上下颌/口腔。不能只签字就宣称解决；P03.2需修口缝拓扑/口腔及下颌权重，再细化肩胯/尾根和独立幼体脚缘。48张最终图在`logs/agent_workflow/p03/views-final/`；CPU检查不是Godot或用户视觉通过，姿态也不是P04动画。源/标定hash未变，未改Main/逻辑碰撞/输入/硬件。精确命令、失败、验收矩阵及完整文件列表见该目录上一级summary.json。

## P02.3当前正式工具入口

- 原始来源GLB/ZIP不变。calibration.json唯一维护地图拟合上限/源上向/头端符号/幼体底板清理条件；参考原P01逻辑盒，未改游戏碰撞参数。prepared目录四个v3.tscn是当前派生入口，旧v1/v2自动生成实验副本已按哈希归档logs，不能当最终资产。
- prepare_assets.py以可见网格求值（排除Blender骨形Icosphere），PCA纵轴+人工观察符号对齐-Z，脚底Y0，均匀拟合至游戏参考包络。静态模型输出GLB+包装场景；native骨架保留原GLB，输出单位根tscn父级变换。原生骨架GLB重导出曾改变豹静置姿态，故pipeline.py的通用export-dir仅供实验，不作为native最终交付。
- prepare重跑验证来源/工具/配置/输出hash，相同输入复用；修改或不匹配时拒绝覆盖，需要新版本文件名。static两个单位根包装tscn无脚本，可安全在后续加逻辑；原骨架/素材不覆写。
- bake_actions.py只重采样原生已有动作；没有骨架/片段明确拒绝。造骨、新动作仍留P03/P04/P09/P10。
- F6 animal_asset_preview；TAB四资产，M母幼，1-3正侧俯，A换原clip并播放/R停。source是原GLB，prepared_scene是最终包装场景；白杆1m，配对X/Z偏移只为三视图可见。root scale1，变换在SourceCalibration/NativeSource，不传给角色逻辑碰撞。

```powershell
& 'C:/Program Files/Blender Foundation/Blender 5.3/blender.exe' --background --factory-startup --python-exit-code 1 --python tools/animal_assets/prepare_assets.py -- --report logs/agent_workflow/p02_3/reuse-review.json
& 'C:/Program Files/Blender Foundation/Blender 5.3/blender.exe' --background --factory-startup --python-exit-code 1 --python tools/animal_assets/pipeline.py -- --report logs/agent_workflow/p02_3/source-review.json
& 'C:/Program Files/Blender Foundation/Blender 5.3/blender.exe' --background --factory-startup --python-exit-code 1 --python tools/animal_assets/bake_actions.py -- --source assets/models/animals/tegu/tegu_placeholder.glb --clip 'Armature|idle' --output logs/agent_workflow/p02_3/new-idle.glb --report logs/agent_workflow/p02_3/new-idle.json
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . res://scenes/tests/animal_asset_preview.tscn --quit-after 12 -- --asset-check
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . res://scenes/tests/animal_asset_preview.tscn --quit-after 12 -- --pair
```

render_views.py读取source与可选godot_transform或members配对，CPU离线三视图；实际配置/命令见logs/agent_workflow/p02_3/*views*。final-contact.png与pair-contact.png是审阅入口，非Godot/用户视觉通过。为限制新高面数扫描导入耗时，仅对应.import关闭自动LOD/阴影网格生成，不改源数据或做LOD优化。肩高/鼻尾解剖landmarks、脚缘、缺失极限姿态与运行性能均不得从包络/headless推定通过。

以下保留P02.1/.2工具历史，当前以本段为准。

在工程根目录使用已安装Blender5.3，不安装依赖。唯一离线配置pipeline.json；它不是AnimalProfile/运行平衡配置。原始GLB只读；不保存blend，不修改导入缓存，不覆盖已有派生资产，不读取人工blend。

P02.2：TAB预览依次为旧鳄、用户正式选用蜥、新NHMW鳄、用户豹。新模型依CPU包络自动取景，只动相机，源单位/轴向未归一化。expected_bones/clips仅是字节与Godot导入对照，不是平衡参数。Main/P01 profile不接线。

鳄原包为ZIP内嵌ZIP→OBJ/MTL/PNG。下列工具只读原包，校验提取内容、防路径越界，拒绝覆盖任何派生输出；原始文件不变，不套缩放/旋转，不建骨。

```powershell
& 'C:/Program Files/Blender Foundation/Blender 5.3/blender.exe' --background --factory-startup --python-exit-code 1 --python tools/animal_assets/import_obj_archive.py -- --archive assets/models/animals/black_caiman/black-caiman-nhmw-zoo-hs-31559.zip --work logs/agent_workflow/p02_2/unpacked --output assets/models/animals/black_caiman/derived/black_caiman_nhmw.glb --report logs/agent_workflow/p02_2/conversion.json
```

该输出已存在，重跑会有意拒绝覆盖；需另取派生文件名，不能删除用户文件来重跑。图像通过请求像素缓冲验证，不能用懒加载has_data=false判缺失。其他Blender命令也建议带`--python-exit-code 1`，避免异常仍退出0。

```powershell
& 'C:/Program Files/Blender Foundation/Blender 5.3/blender.exe' --background --factory-startup --python tools/animal_assets/pipeline.py -- --report logs/agent_workflow/p02/recheck.json
# 只允许工程logs内暂存；目录中任何同名输出存在即拒绝。
& 'C:/Program Files/Blender Foundation/Blender 5.3/blender.exe' --background --factory-startup --python tools/animal_assets/pipeline.py -- --report logs/agent_workflow/p02/export.json --export-dir logs/agent_workflow/p02/new-staging
# 单片段筛选导出（不是重烘）：
& 'C:/Program Files/Blender Foundation/Blender 5.3/blender.exe' --background --factory-startup --python tools/animal_assets/pipeline.py -- --asset tegu_placeholder --clip 'Armature|idle' --report logs/agent_workflow/p02/idle.json --export-dir logs/agent_workflow/p02/new-idle
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . res://scenes/tests/animal_asset_preview.tscn --quit-after 12 -- --asset-check
```

每资产从factory empty场景重新导入，无重复叠加骨/材质；固定seed=0并报告Blender版本/输入哈希。相同来源审计不生成新rig。校准未批准，导出保持原单位/rig/材质与全部原片段；未产生正式米制资产。单clip在导出JSON目录过滤，其余二进制buffer保持，暂存可能包含未引用动画数据。

F6预览：TAB换动物、1/2/3正侧俯视，一米标尺。展示变换仅用于校准，不改变生产或逻辑碰撞。无完整截图/视觉批准，不输出landmarks假数据。缺骨生成、动作重烘、归一化批准与最终模型仍见ASSET_MANIFEST.md P02.2/.3。
