# P02 资产筛选、导入与剩余验收

## P10 当前泰加蜥实验资产（2026-11-18）

原 GLB 及蒙皮不变，SHA256 为 `70b284cfc06fe97db59378e81c0e500fcf0a788531d5f3c4c3eab5b0e545c808`。Godot 原姿采样见 `logs/agent_workflow/p10/probe.log`。原 `idle` 是呼吸循环，`WALK_002` 有交替前后肢和横摆尾，均保留为派生样本。`ATAC` 约 1.6 秒，抬颈张颌后骨盆向前约 0.14 米，末姿与首姿不同，保留于原资产供审查。实验选用独立原地短咬展示及共享 Motor/Resolver 的短扑，避免叠加源片位移。26 个动作规格与原 95 骨 RigMap 接入 P10 和 P07 水陆实验。原尾链六节加末端，舌链原生，视觉形变、足底贴合和真实舌叉形态待人工核对。

## P09 当前豹实验资产（2026-11-18）

当前32个原生动作。新增浮游扑咬 `jaguar_swim_bite_v1.glb`，与地面咬击共用Resolver时间轴，动作实验可直接预览。JSON记录哈希和制作报告。较早的新版起停、转身及陆地咬击继续沿用，Godot画面待人工验收。

当前直游、左右转向和静浮为v3，烘焙同一抬颈角，保留v2。关卡、动作实验与P07共用动画集。关卡展示头尾缩到上一版一半，逻辑形体沿用原值。JSON附v3哈希。

泳片补修新增独立静浮并重烘直游、左右转各一片。当前共29个原生动作，关卡、动画与P07实验统一读取同一AnimationSet。四份v2资源哈希见JSON，旧片保留，视觉待验。

v3保留301骨及原网格，修正舌根、后喉权重、足底和嘴部标定。当前动画集为`resources/animal/jaguar_p09_v1.tres`，含27个目标动作及整段扑击。关卡AI实验、扑击实验与P07水陆实验都使用该模型和动画集。原文件来源/署名见下方v2记录，当前资产哈希见JSON及续批日志。Godot人工视觉待验。

## P09.1 美洲豹原rig诊断派生（2026-11-18，PARTIAL）

保留已选用`jaguar/jaguar.glb`原hash/材质/来源与301骨，复用P02 `jaguar_mapfit_v3.tscn`展示标定；新增`jaguar/p09/jaguar_native_review_v2.glb/.rig.tres/.report.json`及`tools/animal_assets/rig_sources/jaguar_native_review_v2.blend`。仅1scene/1skin/4mesh/301joint与11姿态诊断时间轴，**不是27动作完成或生产替换**。四网格14958顶点权重≤4，无未加权，Godot3439检查/导入12帧通过；v1多Scene错误保存在ignored日志，不作为候选。

F6 `scenes/tests/jaguar_rig_preview.tscn`：SPACE/R/1–3。45°颌极限皮肤形变、静止舌与未标定足底参考待修核；人工Godot画面/硬件UNVERIFIED。全部剩余动作/AI/扑击仍P09，Main属P14；原资产选择不变。原作者/许可字符串仅按已有metadata保留，不新增授权结论；没有下载/付费素材/新增依赖。详情见report与`logs/agent_workflow/p09_1`、TASK_HISTORY。

## P03.4 当前资产：实际Tripo内腔已取得并回接（2026-11-17）

用户提供`tripo_incoming/{mother,juvenile}/candidate_01.glb`，两份原档保留。母16605676 bytes/501308三角，SHA256 `db93bd17f65de42600e74dad7fc09af68a2de360e19e2cba4ee6a7c3f8fd8986`；幼16831156 bytes/501530三角，SHA256 `00cfdd89ee4b18789c24a3c1512a4dcf69c7f8af06f3b6c1f790a2ed34920285`。各1mesh/无skin/3张2K内嵌图，generator为Tripo；receipt缺失，实际模型版本/收费UNKNOWN，不冒称免费H2.5实证。本轮未调用生成/消耗积分/购买/新增依赖。

分别提取174820/123239个真实口腔三角及原UV/PBR，拟合到各自v4切口并head/jaw混合绑定。当前`rigged/{caiman,juvenile}_tripo_v2.glb/.rig.tres/.report.json`与`rig_sources/*_tripo_v2.blend`；各1Scene/39骨/4图/无clip，母2mesh、幼43mesh（含原42块扫描体表）。原体表/UV/前爪保留；母体只复制皮肤材质降低反光，原候选及v4哈希不变。源/输出/工具完整hash在JSON和report。

实施/自动检查完成，最终WAITING_USER_VISUAL：口缘色差、牙齿/嘴角接缝、幼体原扫描残留和脚缘未批准；GPU性能/硬件未测。F6骨架预览默认新候选，TAB/SPACE/V查看；旧v4可选landmarks配置。此前v1多Scene/Cube导出判失败已归档，v2限定活动Scene通过。下方P03.3资料准备/缺资产为历史；当前以本段及JSON `tripo_integration`为准。

## P03.3当前视觉结论与Tripo准备（2026-11-17）

用户否定v4嘴部真实感，P03整体PARTIAL；v4骨架/前爪技术证据保留。当前只准备`tools/animal_assets/tripo_kit`的两张独立AI参考图、备用文字提示词、免费流程/收据/回接工具，**未生成或取得任何Tripo网格**。参考图仅作概念输入，不是已批准游戏资产或生物学实证。实际GLB将放tripo_incoming，后续核实来源/hash并在新实验版本拟合；原GLB/ZIP、v4和Main不改。

## P03.2派生rig实现历史（2026-11-17）

母幼源文件和P02 v3静态副本保持原hash；当前绑定为`rigged/{caiman,juvenile}_rig_v4.glb/.rig.tres/.report.json`，对应制作blend在tools/animal_assets/rig_sources/.gdignore隔离目录。旧v1不覆盖。修复幼体前爪尖端误归头颌权重；在各自扫描皮肤切缝后分别自建内壁/牙龈/舌面/牙齿（53/45个网格），未取得第三方模型/新依赖，新增口腔全部原创，免费条件保持。

39骨/8插槽/4被动区域及真实抬肢、导出皮肤、Godot导入/12帧检查通过；不能将技术通过当作视觉通过。F6 caiman_rig_preview→TAB母幼→SPACE九姿态含25/45°张口→V口部近景；原扫描薄片/粗糙口缘、简化内壁、牙齿闭合穿插及年龄/比例仍WAITING_USER_VISUAL。当前完整证据logs/agent_workflow/p03_2/summary.json，来源JSON的p03指向新派生；下述P02 source统计仍描述原静态文件，并非新rig不存在。

## P02当前结论：P02.3技术交付完成，最终验收WAITING_VISUAL（2026-11-17）

本段优先于下方历史。幼体文件已由用户加入：`assets/models/animals/black_caiman_child/model_32_-_cuviers_dwarf_caiman.glb`，151628944 bytes、4791776三角、0skin/0骨/0clip，4096×4096纹理。内嵌作者DigitalLife3D、原模型URL/CC-BY-NC-4.0保留；按用户要求不作许可审核前置。作者页面称Juvenile，真实源物种Paleosuchus palpebrosus；角色ID仍black_caiman_juvenile，不声称它是黑凯门鳄。年龄/外观由用户在母幼对照中最终确认，现已不再MISSING。

### 米制与地图适配

用户明确尺寸应服从游戏/地图，不直接套真实体长或旧3.6/1.8/1.0提案。本轮参考已有`PAR-WORLD-ANIMAL_LAB-PROFILE-BODY_SIZE_M`和P00.2 B有限截面3.58166m。原P01逻辑盒是既有实现/提案，未升为新正式批准值，也未改任何碰撞。统一等比缩放 `s=min(limit.x/width,limit.y/height,limit.z/length)`，由可见网格CPU求值包络和PCA纵轴拟合；源上方向/头端符号经原始与派生三视图检查。脚底最低可见点到Y=0、水平包络中心为原点、鼻向-Z；这些是实验显示标定，不是假造解剖关节/鼻尾/肩高测量。

|角色|参考包络上限W×H×L（m）|派生包络W×H×L（m，取约值）|正式设计状态|
|---|---|---|---|
|母体鳄|1.6×0.55×2.8（原逻辑盒）|0.736×0.459×2.800|PROPOSED_MAP_FIT|
|豹|0.8×0.7×1.6（原P01豹盒）|0.345×0.700×1.416|PROPOSED_MAP_FIT|
|蜥|0.6×0.3×1.2（原P01蜥盒）|0.441×0.288×1.200|PROPOSED_MAP_FIT；网格已由用户正式选用|
|幼体|0.4×0.2×0.7（本轮显示提案，长度上限=原母体盒长/4）|0.334×0.175×0.700|PROPOSED_MAP_FIT，不是新逻辑体尺寸|

母体静态外观水平包络最坏投影约`sqrt(.736²+2.8²)=2.895m`，比已测有限截面3.58166m少约.687m；仅几何参考，未扣障碍/动态尾弯，也不替代真实通行。旧B_branch四处45°逻辑盒限制仍在，未以展示缩放“修好”。新标定唯一离线入口`tools/animal_assets/calibration.json`；未改运行Resource、参数注册表、地形、Main或P01逻辑盒，非数值集中化。

### 实际交付与非破坏流程

- 四个单位根派生场景：`assets/models/animals/prepared/caiman_mapfit_v3.tscn`、`jaguar_mapfit_v3.tscn`、`tegu_mapfit_v3.tscn`、`juvenile_mapfit_v3.tscn`。静态母体/幼体场景引用同目录v3 GLB；豹/蜥场景直接引用原GLB并施加统一父级变换，保留原skin/clip/材质字节，不对原骨单独缩放。
- `prepare_assets.py`+`calibration.json`统一导入/原rig适配/单位根与派生导出；每资产provenance记录源/配置/工具/output哈希、矩阵与测量。相同输入/工具/配置重跑只复用，已编辑或不匹配输出拒绝覆盖，换版本文件名。原文件哈希均保持。
- 幼体原扫描带整块底板。`scan_cleanup.py`在派生副本按低位白色纹理拟合底板平面，移除1785934三角，保留3005842三角，保持UV/材质；没有减面或修改原网格。脚缘/腹底可能有扫描残留或裁剪，需人工确认，不宣告最终权重/变形或性能合格。
- `bake_actions.py`支持已有原生片段单独重采样；本轮蜥idle以30fps、frame1–49重烘为1clip，三个采样姿态矩阵最大误差约1.81e-5，原GLB哈希不变。只是现有片段重采样，不生成缺失动作；新鳄/幼体造骨归P03，新动作归P04，豹/蜥完整动作归P09/P10。此前“P02.3重烘未实现”的既有动作部分现补齐，不冒充后续动画完成。
- 三视图原始/派生与母幼一米标尺对照已渲染，入口`logs/agent_workflow/p02_3/final-contact.png`、`pair-contact.png`及final-views/pair-views-final；原始对照raw-contact.png保留。这是Blender CPU QA，不是Godot视觉或硬件验收。

### Godot入口与接口

F6 `scenes/tests/animal_asset_preview.tscn`；TAB母体→豹→蜥→幼体，M母幼同屏，1/2/3正侧俯，A循环播放原片段、R停播。母幼预览在X/Z错开，防侧视遮挡；白杆长度1世界米。原逻辑/生产位置不变。`tools/animal_assets/pipeline.json`的source指原GLB、prepared_scene指派生场景；framing/配对位置只是预览，不是碰撞/平衡值。全部派生根scale=1；Inspector检查NativeSource父级变换，静态子源为prepared GLB。后续P03读取母体/幼体派生资产，P09/P10保留原Skeleton；P01 RigMap/AnimationSet继续不填猜测语义。

四资产骨/片段/材质纹理真实Godot实例检查：母0/0、豹301/1、蜥95/3、幼0/0，单位根全部通过；母幼两实例通过。新静态高面数扫描仅关闭自动LOD/阴影网格生成以限制导入成本，未减面，生产性能仍UNVERIFIED。一次导入退出0，最终检查有语义成功标记且退出0，配对12帧退出0；证书/editor_settings/Blender扩展缓存环境错误保留。Python3.11未安装，Blender内置Python实际执行通过，不冒称3.11实测。

### 发现、失败与证据边界

1. 旧豹原始AABB约2m立方体含Blender导入器隐藏骨形Icosphere，**该豹尺寸证据失效**；改为仅可见网格后用于标定。旧记录保留，不把隐藏辅助体当身体。
2. 第一批native GLB重导出虽然返回0，派生豹静置姿态异常，视觉QA判失败；最终改为原GLB+单位根场景，正确站姿已在CPU三视图复核。仅本轮自动生成的v1/v2先校验哈希后归档到logs/superseded，原用户文件/手工资产不动。原rig重导出不作为最终交付。
3. 首次render模块搜索路径缺失、配对JSON负数被PowerShell写成字符串、Godot材质变量类型推断失败均定向修正；失败日志保留。首次运行检查早于导入收尾出现纹理UID临时告警，不计最终通过；等待导入完成后最终检查无这些告警。exit0但无语义标记的解析失败不算通过。
4. 精确命令/退出码、所有源和派生哈希、失败、静态参数证据与文件清单在`logs/agent_workflow/p02_3/summary.json`；未跑完整玩法/实机/性能回归。

### 尚需用户验收（当前总状态WAITING_VISUAL）

请F6按M、1/2/3：确认母幼比例/来源幼体外形、朝向、脚底与幼体清理边缘；再TAB四资产，A/R检查豹/蜥原片段是否可用于后续映射。肩高/鼻尾端点等解剖landmarks仍未声称已精确标定，应由编辑器/后续P03标记确认；包络不是肩高。母体/幼体本来无rig，张口抬腿等极限姿态属于P03验收，当前不能伪造。用户视觉通过前不标总P02 COMPLETE、不执行P03。硬件与生产主关卡无改动。

下方P02.1/P02.2与旧候选/未完成记录为历史，当前以本段、JSON和TASK_HISTORY为准。

## 当前增量：P02.2新文件与幼体重选（2026-11-17）

**本段优先于下方历史。P02仍PARTIAL。** 用户提供NHMW鳄ZIP和豹GLB，现有蜥正式选用；先前NHMW扫描被用户否定为幼体，幼体范围扩大至其他鳄类。全部素材免费，不设许可审核前置；保留来源/既有元数据。

|角色|实际文件/技术证据|当前状态|
|---|---|---|
|新母体鳄候选|原包`assets/models/animals/black_caiman/black-caiman-nhmw-zoo-hs-31559.zip`，内嵌ZIP→OBJ/MTL/PNG；派生`assets/models/animals/black_caiman/derived/black_caiman_nhmw.glb`。200000三角、0skin/0骨/0clip、1个使用中材质/1张2048×2048纹理。|静态扫描，P03需建rig；不是用户所需幼体。尚未替换生产母体，也未归一化。|
|美洲豹|`assets/models/animals/jaguar/jaguar.glb`；25878三角、1skin/301 joints，Godot301骨，4材质/2图；1个`skeleton #1\|skeleton #1\|skeleton #1\|All Animations_skeleton #1`片段，14.666667s。|已取得、导入通过；P09保留原rig，语义链/动作实际内容待验，不能假定已含完整动作库。|
|蜥（正式选用）|用户明确“泰加蜥使用目前占位改成正式版”。沿用`assets/models/animals/tegu/tegu_placeholder.glb`、95骨/3片段与原哈希。|**资产选用已确认**，保留技术文件名避免破坏引用；不再因内部tuatara命名阻断选用。不代表独立物种鉴定、变形/片段/完整动作或P10已经完成；生产仍禁播。|

原ZIP/OBJ/MTL/PNG及GLB哈希见JSON和`logs/agent_workflow/p02_2/`。原包只读；提取在ignored日志目录，不执行包内代码。新增`tools/animal_assets/import_obj_archive.py`校验已有提取内容、防ZIP路径越界、拒绝覆盖派生输出；保持原OBJ/MTL。MTL声明2材质，导出实际使用1个；纹理已读取像素缓冲并内嵌GLB，不依赖日志路径。

Blender CPU默认姿态原始Godot XYZ包络：新鳄717.063263×818.782410×177.638550；豹1.902116×2.000000×2.000000。**未标定源单位/轴向/原点，不能当米制体长或鼻尾测量**。相机自动取景不改变模型比例，不暗自把扫描长轴改成-Z。

入口仍F6 `scenes/tests/animal_asset_preview.tscn`；TAB依次旧鳄、正式选用蜥、新鳄、豹，1/2/3正侧俯。`tools/animal_assets/pipeline.json`新增条目scale=1/yaw=0只保持原几何；framing_center/span仅相机取景，expected_bones/clips为字节/真实导入对照；不是游戏运行或平衡参数。原Main/旧模型/碰撞/P01 profile不改。

自动：Blender最终转换/审计0；Godot4.7.2一次import、四模型骨/片段真实实例检查、预览12帧均0。原文件哈希保持。初次把懒加载has_data=false当缺纹理，进程退出0但任务失败；第一次修复误归因空格路径仍退出1；第二次实际请求像素缓冲，删除无效路径重写后通过。准确命令与失败日志保留。证书/editor_settings及Blender扩展缓存环境错误仍存在；Python3.11、视觉/权重变形/尺度前向/性能UNVERIFIED，不以headless通过代替。

### 本轮幼体候选（扩大范围后最多3个）

NHMW扫描按用户裁定退出幼体候选，不因旧页面描述重新推荐。`black_caiman_juvenile`保留历史角色ID，真实素材物种单列；允许其他鳄鱼/短吻鳄/凯门鳄幼体，不能用成年或仅缩放模型自动通过。

|优先级|免费候选/年龄与格式证据|限制与获取结果|
|---|---|---|
|1 写实|[DigitalLife3D — Model 32 Cuvier’s Dwarf Caiman](https://sketchfab.com/3d-models/model-32-cuviers-dwarf-caiman-cfded694ed2e4d078c498fd2d5aed4ee)：作者明写Juvenile、Paleosuchus palpebrosus，Download Free，约4.8M三角。|其他物种现允许，重新纳入；作者标幼体不等于已确认符合游戏出生幼体。直链403，官方Download优先GLB/glTF（是否提供待确认）；未取得/未验rig与动画，可能需减面重拓扑。|
|2 卡通备选|[Remeshy — Cartoon Baby Crocodile Figurine](https://remeshy.com/model/cartoon-baby-crocodile-figurine-decd8792)：页面Free、STL/GLB、baby cartoon。|大眼/分段打印玩具风格，不能称写实黑凯门鳄；实际入口`https://remeshy.com/stl-creator?community=c9dbe51f-abcf-4b1d-ac6d-97e8c1119de0`工具Cache miss，未下载。作者页面Anonymous/搜索索引irvinramirezomar不一致，保留差异；骨/UV/动画UNKNOWN。|
|3 卡通低优先|[Kooki3D — Baby Gator](https://cults3d.com/en/3d-model/art/baby-gator)：搜索页Free/Open priced、Baby Alligator mini、STL。|卡通/chibi打印格式，直链403，未下载；没有rig/材质/动画保证。若不能零价取得则排除，不因mini称呼直接批准自然幼体比例。|

优先取得候选1并核验年龄外形；不合适再考虑现有网格幼体修形。未取得任何新幼体文件，均未通过视觉/技术验收；卡通只是外观方向比较，不自动入生产。P02母幼同屏/米制标定、P03幼体rig、P04基础展示、P14旧警报/返航接入仍未完成。下方为此前证据/候选历史，以本增量及TASK_HISTORY为当前结论。


2026-11-17：**P02 PARTIAL/BLOCKED**。P02.1完成现有文件审计、独立预览与离线流程；不能把占位资产或网页候选当最终动物。机器可读清单见 [ASSET_MANIFEST.json](ASSET_MANIFEST.json)，署名见 [ATTRIBUTION.md](ATTRIBUTION.md)。原文件未改，不重写导入缓存或生产场景。

## 候选排序与获取阻碍

2026-11-17新增全局门槛：**全部素材免费取得**，包括模型/纹理/动画等依赖；付费/订阅不进入实施清单。原有拒绝项只保留历史。用户随后要求忽略许可审核：当前以免费、物种、取得文件、技术与视觉筛选，保留来源/已有许可元数据，不以许可核验阻断导入或技术验收；本增补覆盖本文旧许可前置。

每物种最多3候选；下面是本次实际评估范围。排序先物种、许可，再rig/动作、拓扑和修改成本，未知不记作合格。2026-11-17四个Sketchfab直链均403；搜索摘要只能补充网页证据，不能替代文件核验。不购买、不安装下载器、不绕过登录。

|物种/排序|候选与精确入口|许可/技术/成本结论|
|---|---|---|
|鳄1|[现有 Black Caiman / ograndiosolil](https://sketchfab.com/3d-models/black-caiman-3981f8c8f0e24821b17d6ae543bf1952)|标题准确，外形人工待验；内嵌CC-BY-4.0；2116三角，无skin/骨/clip。保留网格，P03新增rig，成本高；非最终批准。|
|鳄2|[Crocodile / planeta-elefante](https://sketchfab.com/3d-models/crocodile-172fe452ff70488191ba92779e5f4c31)|03来源称CC Attribution/4.9k三角，本轮403；准确物种、许可版本、rig/动作/拓扑均未核实。未取得文件，不优于已取得鳄。|
|鳄线索，不计可用候选|[Darwin Museum集合](https://sketchfab.com/darwinmuseum.ru/collections/state-darwin-museum-ru-cc0-4fa3317cd324488f9145c71f5b6bc9b6)|没有已确认的具体模型URL，不从集合名推断单资产CC0；搜索未建立有效具体候选。|
|豹1|[jaguar / Ear.Rodriguez](https://sketchfab.com/3d-models/jaguar-91c61c329d2a4668816f81f08dfcd492)|搜索页显示CC Attribution、25.9k三角、AR用途；直链403；未下载，骨/skin/动作/修改成本UNKNOWN，BLOCKED。|
|蜥1|[现有 Lizard / Froggreen](https://sketchfab.com/3d-models/lizard-2405fa5c4338474ebb646a21aaf81f2d)|内嵌CC-BY-4.0；6786三角、1skin/95骨/3clip。内部tuatara命名，不能批准为泰加蜥；优先保留原rig作技术试验，物种替换成本高。|
|蜥2（拒绝）|[Tegu – Articulated Lizard / Raki-Box](https://thangs.com/designer/Raki-Box/3d-model/Tegu%20-%20Articulated%20Lizard-1653996)|网页仅允许个人打印，禁止再分发数字文件含改版；打印关节不等于skin。许可不满足游戏分发，未下载。|

需要人工获取豹时：使用上表精确模型页，在Download中优先选 **glTF/GLB**，保留原ZIP、所有纹理和许可；若仅提供其他格式，先记录格式，不伪称可用。鳄替代同理。不得将头骨扫描、其他游戏或打印件当完整游戏角色。此次未取得任何新第三方文件。

## 字节与工具验收

SHA256、原/派生路径、内嵌许可、全部骨名、skin、材质/嵌入纹理、动画channels与秒数均写JSON。鳄0skin/0骨/0clip；蜥1skin/95骨，ATAC与idle约1.6000s，WALK.002约1.6333s；Godot导入改名WALK_002，未创建正式动作映射。不得仅凭ATAC名称批准bite。

Blender5.3 CPU有效默认姿态（Godot XYZ，未乘生产展示比例）：鳄3.404298×2.194269×17.973274；蜥458.250854×298.887026×1247.014008。蜥包含导入绑定补偿，不用raw mesh误判。蜥0未权重、0超过4影响，最大权重和误差约1.34e-7；此统计包含顶点组，不证明左右肢/颌/极限姿态变形正确。鳄没有skin，权重统计不适用。

完整暂存导出保留蜥3clip与材质/纹理字段；单idle导出最终仅1clip；完整导出未用于游戏。原GLB哈希未变。新文件导入及原GLB真实Godot实例骨/片段检查通过；独立预览12帧退出0。**暂存导出GLB的Godot导入、跨Blender版本、Python3.11运行 UNVERIFIED**（本机py启动器未发现3.11，脚本由Blender内置Python执行）。

## 尺度、前向与派生预览

F6运行 `scenes/tests/animal_asset_preview.tscn`；TAB切现有鳄/蜥，1正视/2侧视/3俯视；白杆为1米。无豹文件，豹继续使用P01分段代理。派生包装根scale=1，无碰撞/游戏逻辑；只在显示子节点读取pipeline.json的旧比例.4/.002、yaw180，**不是新尺度批准或已完成米制归一化**。

人工需记录鼻尖/尾尖、肩高、宽、脚底、原点、朝向，确认鼻子向Godot -Z；当前方向由旧场景继承，UNVERIFIED。不得用AABB长度冒充鼻尾测量，不自动套用3.6/1.8/1.0提案。待landmarks与尺寸批准后才作归一化派生导出；不改Main scale或碰撞。正侧俯截图和极限姿态截图均UNVERIFIED，尚未交付，不以headless代替。

## Rig路线与D逐项动画缺口

鳄缺全部链和插槽，P03重建/绑定；本轮不提前造rig。豹文件MISSING，不能选择有效rig；取得后先检原rig。蜥保留95骨，不为统一名字重绑；RigMap语义、jaw/颈/尾/四肢链、MouthSocket/JawTip/GrabSocket/ShoulderSocket/BodyCenter/foot_contact与neck/chest/hip区域逐一待人工标定。所有骨链/插槽均未批准，空P01 RigMap/AnimationSet保持原样。

下列均为 **MISSING/UNVERIFIED**，并非动画已制作：

- 鳄陆地：idle_breathe、low_walk、high_walk、start、stop、reverse、turn_L/R、crawl、burst；反应：bite_snap、lunge_bite、hold、drag、release、struggle、roll、hurt_L/R、death；水中：float_idle、swim_slow/fast、swim_turn_L/R、dive_enter、dive_loop、surface、bank_enter/exit。
- 豹陆地：idle、alert、walk、trot、run、stalk、start、stop、pivot_L/R、reverse；反应：pounce_takeoff/air/land、bite、pin_hold、release、struggle、hurt_L/R、death；水中：wade、swim、swim_turn_L/R、bank_enter/exit。
- 蜥陆地：idle、tongue_flick、walk、run、freeze、alert、turn_L/R、reverse；反应：bite、lunge_short、struggle、hurt_L/R、death、tail_threat（可选）；水中：wade、swim、swim_turn_L/R、bank_enter/exit。已有idle/WALK.002/ATAC只算原始片段，尚未验收idle/walk/bite别名。

所有片段loop、原地/根运动、参考速度m/s、步幅m、四足接触区间、事件时刻、允许状态/取消区间、骨mask与视觉均UNKNOWN/UNVERIFIED；JSON留空而非编造。来源版本由原始哈希锁定。首轮八类别（idle/walk/turn左右/bite/hurt/death/swim）三物种均未完全具备。

## 拆批与接口

- P02.1：本轮现有资产审计/工具/署名/预览入口完成；技术工具不新增玩法设计或运行参数。
- P02.2剩余：取得许可合适的准确三物种模型（豹缺文件、蜥物种未确认）、核实权利链、landmarks/米制/-Z与单体派生归一化、正侧俯/极限姿态视觉和最终Godot导入验收。
- P02.3剩余：在批准rig上提供配置驱动build_rig/bake_actions或等价流程、单动作重烘与变形检查。本轮pipeline只提供导入/审计/保留原rig导出及单clip筛选，**不冒充骨架生成/动作重烘**；鳄制作分工仍属P03/P04，不自动执行。
- 后续仍用P01 AnimalRigMap.bones/socket_offsets和AnimalAnimationSet.clips/gait_metadata；不推送未知映射。可由用户另行安排P05继续使用代理，但P02不可改标COMPLETE。

## 幼体黑凯门鳄增补（2026-11-17，用户要求；尚未加入运行项目）

目标asset_id=`black_caiman_juvenile`，物种Melanosuchus niger，年龄幼体；独立来源/哈希/派生场景/rig与动画状态，不能因成年鳄清单通过而自动通过幼体。当前最终文件MISSING，SHA256/原始路径/骨/skin/clip/尺寸均UNKNOWN，Godot导入与视觉UNVERIFIED。本轮只修改后续任务要求并检索，不生成假资产记录或直接改Main。

### 免费路线与筛选结果

按免费门槛、物种准确性、rig/动画、拓扑/修改成本排序；许可元数据只记录。母幼共用现有鳄候选记录，本轮不重复下载试用；下列为3条免费路线，不把付费项放入推荐。搜索未找到已经验证、可直接导入且文件已取得并通过技术验证的免费绑定黑凯门鳄幼体成品。

|排序|免费来源/路线|来源元数据、物种与成本|结论|
|---|---|---|---|
|1|[Black Caiman by Natural History Museum of Vienna](https://cults3d.com/en/3d-model/art/black-caiman-by-natural-history-museum-of-vienna)|搜索页称免费幼体黑凯门鳄扫描、原始来源NHMWien、CC Attribution-NonCommercial；本轮直链403，原始模型精确URL/许可版本与转传授权链未核实。骨/动作/拓扑UNKNOWN，扫描到游戏资产仍需减面/重拓扑/绑定。|**优先核验的准确幼体免费成品线索**；NC只保留元数据，不再作为筛选阻碍。未下载、技术未验，不将其页面长度直接设为游戏尺寸。|
|2|[已取得Black Caiman / ograndiosolil](https://sketchfab.com/3d-models/black-caiman-3981f8c8f0e24821b17d6ae543bf1952)，原文件与哈希沿用上表|内嵌CC-BY-4.0；原成年/年龄未确认网格2116三角，无rig/clip。派生时重新制作幼体头身/吻部/肢尾比例及纹理，保留署名和修改说明；成本为建模修形+P03/P04绑定动画，不能仅scale。|**免费制作备选路线**，未制作/未批准视觉；不是已找到最终幼体成品。|
|3|[Model 32 — Cuvier’s Dwarf Caiman / DigitalLife3D](https://sketchfab.com/3d-models/model-32-cuviers-dwarf-caiman-cfded694ed2e4d078c498fd2d5aed4ee)|搜索页明确免费幼体侏儒凯门鳄Paleosuchus palpebrosus、CC Attribution-NonCommercial、约4.8M三角；**不是黑凯门鳄**，直链403。文件/rig/动画未验，重拓扑与物种修形成本高。|**不作最终物种资产**；仅保留免费幼体形态参考线索，NC仅记录元数据。|

用户最新指令：许可审核不再是后续任务前置；不删除已有元数据，不宣称审核通过。优先核验上表准确幼体扫描文件；若无法取得/技术成本过高，再评估现有网格幼体派生。

免费要求提出前发现的TurboSquid Black Caiman Baby Looks Up、Superhive Baby Crocodile，以及随后核实标为Full Plan的BlenderKit Baby Crocodile均**已因付费/订阅排除**，不购买、不安装插件、不记为免费成品。未下载任何新文件。

### 后续编号与验收

- **P02补充幼体**：核查既有幼体展示来源（到实施时只沿当前节点查源码），确认免费来源；交付独立asset_id/原文件哈希/已有署名/派生GLB及场景、米制/-Z、母幼同屏一米标尺和正侧俯图。原型可用代理，但最终幼体外形/纹理/年龄识别需人工通过。未批准尺寸、数量不填提案默认值。
- **P03幼体批次**：原rig有效则保留，或在母体制作流程上按幼体landmarks适配；独立校验颌/四肢/尾权重、骨映射及插槽，不能继承成年偏移假装有效。
- **P04幼体批次**：idle与对应现有警报的警觉展示；独立片段元数据/逐clip预览。walk/swim待明确实际移动需求再做，幼体不自动继承母体捕猎动作与玩法。
- **P14幼体接入**：先读真实幼体节点及警报/守护/返航调用；只迁移已验收外观与必要展示动画，保持数量/位置/逻辑区域/警报信号/目标引用/重置语义。独立开关可回退；重复R无双实例/双事件；守护→警报→接近→解除威胁→返回幼体循环不退化。

本增补的文档与检索任务完成；资产制作/导入/rig/动画/主关卡接入均**NOT_IMPLEMENTED/BLOCKED**，无新运行参数、无场景或生产行为变更。运行入口仍P02.1原预览，尚不含幼体。详细任务要求已同步prompts/P02/P03/P04/P14与设计A，不自动执行这些编号。
