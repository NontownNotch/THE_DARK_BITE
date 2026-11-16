# 动物系统任务累计记录

本文件保存 P00–P15 的任务列表与历次完成记录，后续持续追加，不用当前任务覆盖上一任务。

## 维护规则

- 每完成、拆批、受阻或重新验收一次任务，都在文末追加日期、编号、完成范围、实际文件/入口、自动验收、人工验收、限制、证据和剩余工作。
- 任务列表可更新为最新状态；历史记录不得删除或覆盖。修正旧结论时追加“更正/补测”并指向原记录，保留原失败与限制。
- COMPLETE仅表示该编号约定范围完成；自动、视觉和硬件验收分别记录。未执行保持NOT_STARTED，未经验证保持UNVERIFIED。
- STATUS用于简短当前交接并链接本文件；BASELINE保留P00详情。精确命令、退出码和完整文件清单继续存入各任务本地日志。
- 本次历史回填依据现有BASELINE/STATUS/AI_HANDOFF，不代表重新执行测试。后续每任务同时更新STATUS与本文件。

## 任务列表

| 编号 | 任务 | 当前状态 | 完成记录/验收范围 |
|---|---|---|---|
| P00 | 真实工程审计 | COMPLETE（审计） | [记录](#p00)；含两次拆批，不代表完整玩法通过 |
| P00.1 | P00补充审计（历史拆批） | COMPLETE（审计分批） | [记录](#p001)；无效raw AABB不计有效测量 |
| P00.2 | 有效蒙皮/动画与窄渠物理补测 | COMPLETE（补测） | [记录](#p002)；有限采样，不是连续全水道验收 |
| P01 | 实验场与数据接口 | COMPLETE（接口骨架） | [记录](#p01)；自动通过，新实验视觉/硬件UNVERIFIED |
| P02 | 资产筛选与导入 | COMPLETE（技术完成） | P02.1/.2历史保留；P02.3四资产/地图标定/配对预览与自动验收完成，待人工 |
| P02.3 | 幼体接收、地图标定与预览验收 | COMPLETE（技术完成） | 见本次追加记录，不覆盖旧P02.1/.2结论 |
| P03 | 黑凯门鳄骨架与蒙皮（含幼体） | NOT_STARTED | — |
| P04 | 鳄鱼完整动画库（含幼体基础展示） | NOT_STARTED | — |
| P05 | 惯性运动与身体碰撞 | NOT_STARTED | — |
| P06 | AnimationTree及动作同步 | NOT_STARTED | — |
| P07 | 水陆游泳与上岸 | NOT_STARTED | — |
| P08 | 咬合命中与事件桥 | NOT_STARTED | — |
| P09 | 美洲豹角色及AI适配 | NOT_STARTED | — |
| P10 | 泰加蜥角色及AI适配 | NOT_STARTED | — |
| P11 | 双角色捕猎与拖拽 | NOT_STARTED | — |
| P12 | 伏击及伤害结果规则 | NOT_STARTED | — |
| P13 | 脚部IK、身体与死亡表现 | NOT_STARTED | — |
| P14 | 主关卡逐个迁移（含幼体接入） | NOT_STARTED | — |
| P15 | 调参、性能与Windows交付 | NOT_STARTED | — |

## 累计完成与验收记录

<a id="p00"></a>
### 2026-11-17 · P00 · 真实工程审计（历史回填）

- 完成：确认真实工程、Godot4.7.2 Standard/GL Compatibility、生产接口与推进所有者、资产尺度、碰撞和参数来源；未改游戏行为，未下载资产。
- 文件/入口：[BASELINE.md](BASELINE.md)，知识库架构/接口/模块目录与表现/世界实现文档；运行 `powershell -NoProfile -ExecutionPolicy Bypass -File logs/agent_workflow/p00/audit.ps1`。
- 自动：最终审计退出0，GLB元数据、941参数/39公式读取及隔离Main INTRO实例化通过。Godot headless蒙皮烘焙失败不算通过，由P00.2补测。
- 人工：旧占位版本视觉/硬件汇总项USER_CONFIRMED，依据用户确认，Agent未复测；不能展开为自适应扳机/HD Haptics逐项结论。完整敌人/潜行路线、摄像头、性能未单独确认。
- 限制/证据：模型均为占位，豹最终GLB缺失，证书错误保留；见BASELINE及本地 `logs/agent_workflow/p00/audit.json`。审计范围完成，实验接口归P01。

<a id="p001"></a>
### 2026-11-17 · P00.1 · 补充审计（历史回填）

- 状态依据：BASELINE明确记载P00.1完成；只回填已有事实，不推定缺少记录的检查通过。
- 测量更正：蜥raw mesh AABB忽略蒙皮绑定，该测量无效；Godot headless骨姿烘焙失败保留，不因进程退出0视为成功。
- 文件/证据：[BASELINE.md](BASELINE.md)“实际GLB、尺度与许可”章节与本地 `logs/agent_workflow/p00/` 失败日志。
- 当时剩余转交P00.2：有效蒙皮/动画尺寸及真实碰撞补测。当前以P00.2有效结果为准，不删除本次失败记录。

<a id="p002"></a>
### 2026-11-17 · P00.2 · 有效蒙皮与窄渠物理补测（历史回填）

- 完成：使用已安装Blender5.3.0 CPU Armature求值，取得两份GLB有效尺寸及蜥三片段共121个采样；Godot对真实B/B_branch的184处、552截面和原Mother八项推进/转向/返航补测。
- 自动：最终Blender/Godot补测退出0；八项推进0重叠，两处RETURN实际到达。45°静态放置在B_branch有4处不clear，保留迁移风险。
- 失败保留：初次清骨基/未激活Action的测量作废，修正后确认动画变化；扩展缓存拒写及证书告警保留。
- 文件/入口：[BASELINE.md](BASELINE.md)及知识库相关审计增量；`powershell -NoProfile -ExecutionPolicy Bypass -File logs/agent_workflow/p00_2/run.ps1`；本地summary.json、assets-measured.json、channels-measured.json。
- 人工/限制：沿用P00用户确认范围；采样不是连续全水道通行证明，也不批准占位资产、平衡或最终视觉。生产尺度/行为不改；为P01提供接口/碰撞基线。

<a id="p01"></a>
### 2026-11-17 · P01 · 实验场与数据接口（完成记录回填）

- 完成：独立平地/坡/墙角/窄渠/台阶/浅深水岸/靶/出生点；鳄、豹、蜥各两只有头/躯干/四肢/尾的PLACEHOLDER；玩家/AI互斥、单体重置/重生、暂停、碰撞显示及诊断面板。
- 接口：CharacterBody3D AnimalActor、统一Intent、五类配置Resource、实例State；Motor独占根位姿，Lab唯一tick；身份包含actor_id/spawn_generation/attack_id/interaction_id。兼容门面关闭且未接生产。
- 主要文件：[animal_lab.tscn](../../scenes/tests/animal_lab.tscn)、[animal_actor.tscn](../../scenes/tests/animal_actor.tscn)、[lab_config.tres](../../resources/animal/lab_config.tres)、[animal_lab_test.gd](../../tests/animal_lab_test.gd)，代码目录scripts/animal/；完整46文件清单见本地日志。
- 运行/Inspector：编辑器打开animal_lab按F6；WASD意向，按钮切换/重置；config.enabled、profiles分组、出生/地形/水面/靶/镜头为配置入口。新增24参数/3公式，共965ID/42公式，正式UNKNOWN/PROPOSED；旧941ID/39公式未改。
- 自动：import退出0，63项合同0失败，实验12帧退出0，尺寸getter解析退出0；参数最终校验0错误/51告警。Main/项目配置/旧运行源码无diff；关闭实验开关不生成模拟。未跑完整生产玩法回归。
- 失败/环境：set_owner撞Node签名、ResourceSaver随机引用ID快照误报、空数组null导致16参数错误，修正后通过，原失败日志保留。用户目录editor_settings拒写与证书ERROR仍存在。
- 人工/限制：新实验视觉、通行、硬件、性能UNVERIFIED，P00用户确认不延伸到新场景。Motor、真实AI、水体、骨骼动画、战斗/交互仅骨架，面板明确不可用，不代表这些玩法完成。
- 人工步骤：F6查六代理/地形；按住W后Next应清旧输入，重新按键才有新意向；切Player/AI、Reset/Respawn核对其他实例/ID；Pause冻结tick，Collision显示逻辑盒；enabled=false后无模拟。
- 证据/下一步：本地 `logs/agent_workflow/p01/summary.json` 保存精确命令、退出码、文件哈希及限制；当前详情见 [STATUS.md](STATUS.md)。P01编号范围完成，P02未执行，须用户另行指令。

### 2026-11-17 · 文档维护 · 建立累计记录

- 完成：新增累计列表与历史；回填P00/P00.1/P00.2/P01并保留失败/未验证项；合同新增追加维护要求，STATUS与AI_HANDOFF加入入口。
- 验收：检查任务行、历史锚点、相对链接、合同/交接入口及交接行数；精确命令/结果见本地 `logs/agent_workflow/task_history/validation.json`。仅文档变化，不启动游戏或重跑历史测试。
- 剩余：无本次文档任务阻碍；未启动后续编号任务。


### 2026-11-17 · P02.1 · 现有资产审计与离线导入流程（P02 PARTIAL/BLOCKED）

- 文件/入口：ASSET_MANIFEST.md/.json、ATTRIBUTION.md、tools/animal_assets/、scenes/tests/animal_asset_preview.tscn；更新STATUS/AI_HANDOFF与presentation IMPLEMENTATION。完整清单见logs/agent_workflow/p02/summary.json。
- 完成：字节核验鳄0skin/0骨/0clip、蜥1skin/95骨/3clip；原哈希/许可/材质纹理/拓扑/权重/有效AABB登记；候选限额内排序；保留原rig完整暂存导出及单idle筛选；一米标尺与三视图人工入口，不改变生产。
- 自动：Blender5.3审计/完整导出0；单idle最终1clip/退出0。Godot4.7.2 import0，原GLB真实实例骨/片段检查0，预览12帧0。py3.11未找到，未声称Python3.11通过；暂存GLB Godot导入UNVERIFIED。
- 失败/更正：首轮valid类型推断导致脚本解析失败，显式bool后通过；Blender NLA导出忽略mute及孤立Action，两轮最小修正后过滤暂存动画目录成功。旧失败日志保留；CIM查询拒绝，以会话中断结束首轮进程；证书/editor_settings环境错误仍有。
- 人工：视觉、三视图/极限姿态截图、米制/前向/原点/landmarks、肩高宽鼻尾、变形/权利链均UNVERIFIED；headless只证明实例/脚本可运行。硬件未涉及，未扩展旧P00用户确认。
- 阻碍：四个Sketchfab直链403，未获得新文件。豹MISSING；蜥tuatara命名不能当泰加蜥；鳄无rig。精确URL/建议GLB或glTF及许可需求见清单，未虚构下载。
- 剩余：P02.2准确资产/权利链、人工标定、米制/-Z归一化派生资产及真实导入/视觉；P02.3批准rig的生成/单动作重烘。工具只做现有rig导入/审计/导出与clip筛选，不是重烘完成；鳄骨架动画制作仍属P03/P04，未执行。P02维持PARTIAL/BLOCKED，不自动下一项。
- 参数/接口：无运行参数或生产接口变化；P01空RigMap/AnimationSet保留。Git分支人类管理，无commit/push/切分支；原Main/模型/旧源码保持。


### 2026-11-17 · 用户增补 · 免费素材与幼体黑凯门鳄后续交付（文档/检索完成）

- 用户明确新增幼体鳄鱼模型与项目接入，并要求全部素材免费。已同步合同12、设计A、资产来源/清单JSON、P02/P03/P04/P14提示词、presentation DESIGN、STATUS与AI_HANDOFF；本次没有实现后续任务或修改游戏代码/场景/运行参数。
- 分工：P02独立幼体asset_id/许可/哈希/米制前向/派生预览与母幼标尺；P03幼体比例rig与权重/插槽；P04 idle/现有警报警觉展示；P14接入旧幼体节点并保留警报、母体守护/返航目标、位置/数量/碰撞和重置。共享rig不等于共享成年偏移；简单缩放只算代理。
- 检索：幼体黑凯门鳄扫描线索免费但搜索页称CC BY-NC、原始授权链未核实，直链403；DigitalLife3D免费幼体侏儒凯门鳄CC BY-NC且不同物种，直链403；未取得新模型。优先评估现有CC-BY-4.0黑凯门鳄网格的幼体修形/纹理派生，尚未制作。付费TurboSquid/Superhive及Full Plan BlenderKit项均已排除，不进入免费实施清单。
- 本次验收：定向检查后续任务/全局免费要求/清单JSON/交接行数及日志；精确检查命令与结果logs/agent_workflow/juvenile_plan/validation.json。仅文档任务不启动游戏；旧P02自动结果不计为本次幼体验收。
- 剩余：幼体最终文件MISSING；rig/动画/导入/母幼三视图/真实接入均NOT_IMPLEMENTED或UNVERIFIED。用途限制未核对的免费文件不能宣告可发布。文档任务完成不改变P02 PARTIAL/BLOCKED和后续NOT_STARTED，不自动继续。

### 2026-11-17 · 同次增补更正 · 用户取消许可审核前置

- 上条记录后用户明确要求“无视许可要求”。已将合同12/设计A及当前候选/提示词/知识库/交接更新为：全部素材仍必须免费，许可审核不再作为筛选、文件取得、导入或技术验收前置；来源与既有元数据保留，不编造审核结论。
- 因此上条NC相关“不能宣告可发布/用途未批准”的审核前置不再作为当前任务阻碍；旧记录原样保留。准确幼体黑凯门鳄免费扫描成为优先文件核验线索，现有鳄网格幼体修形为免费备选；不同物种仍不作为最终模型。阻碍是文件403/未取得及技术/视觉未验，而非许可审核。
- 文档/检索范围完成，未取得或导入新幼体资产，未执行后续编号；定向检查与完整文件清单见logs/agent_workflow/juvenile_plan/validation.json。


### 2026-11-17 · P02.2 · 用户新文件接收/导入、蜥正式选用与幼体重选（本子集完成，P02仍PARTIAL）

- 用户新输入：NHMW黑凯门鳄ZIP、美洲豹GLB已放资产目录；现有蜥正式选用；先前NHMW不是所需幼体，允许其他鳄类幼体。最新裁定覆盖旧记录中的“豹MISSING/蜥选用受阻/NHMW幼体优先”，原结论保留不删除。
- 实际：只读嵌套鳄ZIP的OBJ/MTL/PNG并生成独立derived/black_caiman_nhmw.glb，200000三角/0skin骨clip/1有效材质与2048贴图。豹25878三角/1skin/301关节/1个14.666667s复合片段；Godot301骨，具体用途未验。蜥保留原文件名/哈希/95骨3clip，用户正式选用不代表独立物种鉴定/完整动画完成。
- 文件/入口：import_obj_archive.py、pipeline.json、asset_preview.gd、工具README及派生鳄GLB/导入元数据；资产清单/署名、合同/设计/相关提示词、presentation DESIGN/IMPLEMENTATION及交接同步。完整文件/hash/命令见logs/agent_workflow/p02_2/summary.json。
- 自动：Blender最终转换/审计0，一次Godot4.7.2 import0、四模型真实骨/片段对照0、预览12帧0；原ZIP/豹GLB/旧资产哈希不变。鳄原始CPU AABB约717×819×178，轴向/单位未标定，未当米制鼻尾长。只调预览相机，未改Main/碰撞/运行参数或P01 profile。
- 失败保留：初次把懒加载Image.has_data=false当纹理缺失，Blender进程退出0但任务失败；第一次修复误归因空格路径仍失败退出1；第二次请求实际像素并撤销路径重写后通过。未继续调试；Godot证书/editor_settings和Blender扩展缓存环境错误保留。两次修复均本地，无依赖安装。
- 幼体搜索3候选：DigitalLife3D Model32作者描述Juvenile，其他物种现在允许，写实但4.8M三角/403/年龄画面未验；Remeshy卡通Free/GLB-STL，实际入口Cache miss；Kooki3D Baby Gator搜索Free/Open priced、STL/chibi、403。URL/格式/成本见清单，均未下载，不宣告真实幼体或rig动作可用。
- 人工：F6 asset_preview、TAB四模型/1-3三视图核纹理轴向/脚底；后续蜥豹逐clip核颌腿尾/根漂移；幼体需实际文件与母幼同屏确认。视觉/尺度/前向/原点/权重/性能/Python3.11 UNVERIFIED；旧P00人工确认不延伸新资产。硬件未涉及。
- 剩余：P02新鳄/豹米制/-Z与landmarks/三视图验收、幼体文件/导入/母幼标尺；P03鳄rig、P04幼体基础展示、P09/P10角色适配与P14真实警报-守护-返航-重置接入仍未实施。P02整体PARTIAL，不用正式选用决定掩盖技术缺口；不自动执行后续编号，无分支/commit/push。


### 2026-11-17 · P02.3 · 幼体接收、地图拟合、原rig保留与预览（技术完成，最终WAITING_VISUAL）

- 用户新输入：Model32幼体GLB已加入；尺寸应服从游戏整体和地图宽度，不直接套真实动物体长。当前四资产源档已齐，旧“幼体MISSING”保留为历史，不再当前阻碍。
- 实际交付：prepared四个v3单位根场景；母/幼静态GLB，豹/蜥原GLB包装不改skin/clip/材质。幼体4791776三角原档不改，副本分离1785934底板面，保留3005842三角/UV；脚缘仍待人工。离线calibration.json按原P01参考盒等比拟合，长向母2.8/豹约1.416/蜥1.2/幼.7m，正式数值仍PROPOSED；不改地图/碰撞/Main/运行参数注册表。
- 工具/接口：prepare_assets/scan_cleanup/render_views/bake_actions；provenance记源/工具/配置/输出hash，重跑仅复用、编辑后拒覆盖；已有idle单clip30fps重采样通过，采样姿态误差约1.81e-5。仅处理已有rig/动作，造骨/缺动作仍P03/P04/P09/P10，未实现后续玩法。
- 场景/运行：F6 animal_asset_preview，TAB四角色，M母幼，1-3三视图，A换原clip/R停；1m杆与配对X/Z错位便于各视角可见，不改生产出生布局。raw/final-contact与pair-contact在本地logs/agent_workflow/p02_3/，完整文件/hash/精确命令和退出码见summary.json。
- 自动：一次Godot4.7.2 import0，最终四模型骨/片段/纹理/单位根对照0、配对两实例通过，最终配对12帧0；源审计/单clip重烘/最终工具同配置复用0。只对新增高面数静态扫描关闭自动LOD/阴影网格生成以限制导入成本，未减面或做正式性能优化。
- 失败/更正保留：旧豹2m立方包络包含Blender隐藏Icosphere，作废；可见网格包络才用于地图拟合。native GLB重导出改变豹静置姿态，虽然exit0仍判视觉QA失败；最终原GLB包装恢复站姿。v1/v2仅本轮生成文件先核hash再归档logs，不移动/覆盖用户原资产。初次render模块路径、配对JSON负数字符串、材质类型推断解析失败均修正，首次早于导入完成的纹理UID告警不计最终通过，原日志保留。
- 参数证据：param_lookup/repo_changed/impact_check只定向读取既有mother_query_size/body_size_m/width_b；源/覆盖未变。工具FULL建议对应原值未批准，不等于本轮改碰撞；无参数更改，跳过param_diff/validate/docs_sync写入，不重生成数值档案。一次词法查询无匹配记错误，不作无变化证据。
- 人工：四资产与母幼原/派生三视图已CPU渲染，Agent检查方向/静置/明显底板；用户Godot外观、母幼比例、年龄/脚缘/脚底与原clip质量仍WAITING_VISUAL。肩高/鼻尾解剖标记未伪装成包络测量，极限姿态属后续造骨验收。硬件/性能/Python3.11本轮未测；环境证书/editor_settings/Blender扩展缓存错误保留。
- 当前结论：P02实现/自动验收范围完成，最终WAITING_VISUAL，不标总COMPLETE；按AGENTS人工视觉规则等待用户F6→M→1/2/3及TAB/A/R确认。P03不自动开始；Main/旧源码/原资产/硬件不改，无分支切换/commit/push。新原生rig制作与动作不能因P02技术完成而当已完成。
