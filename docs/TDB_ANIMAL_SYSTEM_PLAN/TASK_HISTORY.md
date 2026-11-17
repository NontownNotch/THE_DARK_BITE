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
| P03 | 黑凯门鳄骨架与蒙皮（含幼体） | COMPLETE | P03.4实际Tripo口腔已分别拟合绑定，自动检查完成，人工待验 |
| P03.1 | 母幼独立骨架、初始蒙皮与诊断姿态 | COMPLETE（拆批范围） | 39变形骨/5控制骨各一份；不代表完整P03通过 |
| P03.2 | 幼体前爪修复与母幼口腔建模 | COMPLETE（实施/自动验收） | v4保留v1；实际抬肢、皮肤、口腔与映射检查通过，人工WAITING_VISUAL |
| P03.3 | Tripo免费流程、参考与回接资料包 | COMPLETE（资料/工具准备） | 实际Tripo候选未生成/取得，口腔优化未完成 |
| P03.4 | 实际Tripo内腔提取、拟合和绑定 | COMPLETE（实施/自动检查） | 独立v2；当前口缘/牙齿/接缝与Godot画面待人工验收 |
| P04 | 鳄鱼完整动画库（含幼体基础展示） | COMPLETE | 母体30+幼体2片技术采样通过；用户先后确认全部视觉，见最终确认追加记录 |
| P04.1 | 母体10基础片段/幼体idle与alert | COMPLETE（技术补测） | 2026-11-17用户确认既有视觉；修正导入节点作用域后12片对照通过，原失败保留 |
| P04.2 | 后半20个母体动作 | COMPLETE | 制作/采样通过；2026-11-17用户明确确认新增20片视觉并要求记为完成 |
| P05 | 惯性运动与身体碰撞 | COMPLETE / USER_CONFIRMED | [用户通过记录](#p05-complete)；P05.1/.2/.3完成，旧策略/失败历史保留 |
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

### 2026-11-17 · P03.1 · 母幼独立初始绑定（拆批交付，P03整体PARTIAL）

- FULL级，仅P03：母幼从P02 v3单位根副本分别标记关节/尾曲线，原/派生hash锁定；保留2.8/.7m地图拟合提案，不再套真实体长。幼体独立坐标/肢长/颌轴/脚接触点，源物种不改称黑凯门鳄。P02年龄/比例/脚缘人工状态仍WAITING_VISUAL。
- 实际文件：tools/animal_assets/landmarks.json、rig_caiman.py、rig_review.py、rig_preview.gd；两份rig_sources/*.blend（.gdignore隔离），rigged目录两份GLB/report/RigMap及导入纹理；scenes/tests/caiman_rig_preview.tscn。完整清单/命令/退出码在logs/agent_workflow/p03/summary.json，不在此粘全部日志。
- 初步实现：各39变形骨，root/pelvis/4脊柱/chest/2颈/head/jaw/12尾/四肢16骨，5个独立非变形控制骨；导出副本烘焙静置约束，只导出39骨，无动作片段。每顶点最多4权重，初始距离权重加异侧肢体排除、尾区限制、头/颌平面分区；不声称完成精细权重。
- 接口：AnimalRigMap保留旧字典，新增socket_bones、hurtbox_bones/offsets/sizes_m。Godot真实rest反算8插槽骨局部偏移，4处头/颈/胸/盆被动数据；头区暂沿用颈包络，不假装解剖验收。不创建刚体/Area/命中查询，不接生产AnimalProfile或后续AI/战斗。
- 可运行入口/Inspector：F6 caiman_rig_preview，TAB母幼、SPACE八诊断姿态、1/2/3三视图、白杆1m；Skeleton骨链与两份.rig.tres字典可检查。制作由landmarks单向生成；已有输出hash不匹配拒覆盖，新版本另名。原P01空映射不填。
- 自动验收：Godot4.7.2导入exit0；最终39骨/骨scale1/8插槽/4区域映射exit0且具语义成功标记；预览12帧exit0；GLB真实权重0未绑定/0异侧/无WEIGHTS_1且归一误差<1e-5；重复构建hash复用exit0。最终48张CPU图（各8姿态×3视角）。Python工具由Blender内置Python运行，3.11本身UNVERIFIED。
- 参数：初始param_lookup rig_map无匹配exit1（工具JSON exit_code2），未当无变化。登记6个PAR-PRESENTATION-P03-RIG母幼几何复合ID；旧值MISSING→暂定数据，正式UNKNOWN、PROPOSED/PARTIAL。repo_changed/lookup/impact/diff/validate/docs_sync与应用均exit0，FULL建议、0错误/12告警；仅生成presentation视图，未改生产参数或既有批准值。
- 失败与更正：首次解除父级未保留标定变换，全母体权重错落头颌；build exit0仍判FAIL。只将本轮报告hash匹配的产物归档failed-transform，修为world矩阵应用到网格并设单位变换后重建。初版张口方向向上/母体顶视裁切已修正，旧图保留；最初3区域映射留superseded-maps，最终补齐头/颈4区。文档补丁首次受BOM匹配失败，未产生部分修改，改锚点后应用。
- **视觉未通过：张口FAIL**。最终CPU图封口扫描表面仍块状牵拉，没有可信上下颌/口腔；平面分权不能代替修口拓扑。肩胯/尾根与幼体脚缘仍是初始状态；其余极限姿态/左右脚向/眼部不受牵拉须人工Godot检视。CPU截图不证明用户视觉或Godot画面通过，不能把降级标最终完成。
- 未验证/限制：Python3.11、硬件、性能、Godot实际画面UNVERIFIED；高面数扫描保留，无减面/性能优化；证书/editor_settings/Blender扩展与缩略图缓存错误保留。硬件不涉及，不增加许可审核前置，不下载/新增付费依赖。
- 剩余P03.2：修母幼可分离口缝/口腔及下颌权重，细化肩胯/尾根，单独确认幼体脚缘/比例及骨长，再出完整姿态/权重/插槽/标尺验收；若拆批继续保留母幼两份要求。P04/P14未启动，Main/旧逻辑/原档/标定不改，未切分支/commit/push。

### 2026-11-17 · P03.2 · 幼体双前爪修复与母幼口腔建模（实施/自动验收完成，最终WAITING_USER_VISUAL）

- 用户明确反馈：幼体两前肢尖端不随骨骼运动，母幼口腔可能需自行建模，授权继续完成并可寻找第三方工具。范围仍P03，没有执行P04动画/幼体AI/生产迁移。
- 最短复现：v1预览TAB幼体→SPACE左右抬前肢，爪尖仍随头/颌；直接查原.blend发现2663个前爪低位顶点误赋head/jaw。它们有合法权重，旧“0未权重”不证明归属正确。根因为bind仅用z<hinge_z覆盖全部头颌，误收比吻轴靠前的爪尖。
- 修根因：rig_weights.py采用前向/高度/横向联合头区，末端区域分别给匹配hand=1；母幼按真实扫描截面分别校准前肢高度/颌轴/躯干中心。landmarks.json保留原/派生hash，不改地图比例/骨scale；母体前爪原估计高度过低也同步纠正，不复用成年偏移。
- 口腔：使用已安装免费Blender5.3内置BMesh，查官方API后直接bisect/split扫描口缝，保留源UV/体表。邻接面符号区分重复边界顶点的head/jaw；真实切面轮廓自建牙龈、上下颚内壁、束缚舌面与牙齿，分别53/45小网格。新增内容原创，无第三方素材下载/新依赖/驱动。内部凸截面及简化内壁不宣称解剖精确。
- 实际文件：landmarks/rig_caiman/rig_weights/mouth_geometry/rig_review/rig_mouth_review/rig_preview及工具README；两份rigged/*_rig_v3 GLB/RigMap/report、rig_sources/*_rig_v3.blend和导入纹理；参数注册/公式/生成视图、manifest、STATUS/AI_HANDOFF/本累计记录、presentation设计/实现。完整本轮清单在logs/agent_workflow/p03_2/summary.json。
- 运行/Inspector：F6 caiman_rig_preview，TAB母幼、SPACE九姿态（25°/45°张口）、1/2/3正侧俯、V切口腔近景；白杆1米。39变形/5制作控制骨不变，RigMap还是39语义骨/8插槽/4头颈胸盆被动区域，偏移米制；头区包络暂沿用颈区，不新增活动Area/刚体/命中查询。唯一离线几何在landmarks，制作不覆盖已有文件。
- 自动：最终GLB逐顶点0未权重/0异侧/无WEIGHTS_1且归一误差<1e-5；幼体32401L/35960R末端顶点抬肢后与对应手骨矩阵误差<3.8e-8m，母体5742L/6837R误差<1.23e-7m。25°张口上颚口腔位移误差0，下颚内壁实际移动母.147199/幼.038684m；前端皮肤三角无混合head/jaw跨刚性面（0）。
- Godot4.7.2最终导入exit0，母幼各39骨/骨scale1/8插槽/4区域映射exit0，预览12帧exit0；重复制作hash复用exit0、原source与v1保护hash通过。Blender执行覆盖Python语法/实际运行，不虚称Python3.11测试。最终48张全身姿态三视图+18张0/25/45°正侧斜口部近景供审阅，均为CPU QA。
- 参数：6旧ID按同ID更新实现/来源/历史，新增母幼MOUTH-GEOMETRY与DISTAL-REGIONS-M共4ID，合计10；新增F-P03-ROSTRUM-PARTITION和F-P03-ORAL-SECTION，记录先后顺序、单位、非零分母、容差/取整与约束。正式UNKNOWN/设计PROPOSED保留，VERIFIED仅指隔离技术范围。repo_changed/lookup/impact/diff/validate/docs_sync预览/应用全0，validate0错误/22告警；只生成presentation数值视图。
- 失败/更正保留：v2母体低位末端盒没有任何顶点，定向变形检查退出1；按扫描实际前爪.17~.23m高度与位置修正，而不是删测试。v2幼体有顶点接近旋转轴，最小位移0.000030m导致“所有点必须移动”的断言误判；改为所有点匹配手骨矩阵+区域整体确有位移，保留原失败证据。v2输出/诊断图先核hash后归档superseded-v2，原v1不动。最后v3检查通过后未重复整套回归。
- 视觉：Agent检查最终口部近景已能张开并显示内壁/牙齿/舌面、上颌稳定，未再把封口拉伸当张口。原扫描口缘粗糙/薄片、简化内壁与牙齿闭合穿插仍需用户审美确认，不称最终美术通过；肩胯/尾根/左右脚方向/母幼年龄尺寸也以Godot人工为准。建议V近景分别核闭口/25/45°与眼部，再回全身抬左右前肢核每根爪尖。
- 限制/环境：Godot实际画面/GPU、性能、设备和Python3.11 UNVERIFIED；证书/editor_settings/Blender缓存告警仍保留。未修改原GLB/ZIP/P02派生/calibration/Main/地图/逻辑碰撞/输入硬件协议，未切分支/commit/push。当前P03技术完成、最终WAITING_USER_VISUAL；停止等待本编号人工验收，不启动P04/P14。

#### P03.2末次定向补测/更正：v4（同日，保留上方v3当时结论）

- 上方v3通过项只覆盖口腔新网格的上颚稳定，不应扩写成原扫描眼区也已测。追加原扫描上半吻部皮肤检查时退出1：幼体Object_41有一个顶点在口平面上方约0.000076m、靠近颌轴，邻接面平均符号误归jaw。不是靠阈值放宽掩盖；mouth_geometry改为平面容差外优先顶点实际有符号距离，仅缝线上重复点使用邻接面符号。
- 当前交付改为*_rig_v4，源/原v1仍不改；v2/v3只对本轮生成且报告hash匹配的输出归档superseded-v2/-v3，归档hash日志保留。数值未再次调值，仅工具分类次序修正和输出版本变化；注册表配置hash/调用链及公式顺序已同步，原v3历史/失败不删除。
- v4最终实际GLB权重、母幼双前爪逐点手骨变换、原扫描上颚/眼区及自建上颚稳定（误差0）、下颚运动均通过；48张全身图在v4-views、18张口部图在v4-mouth，重新检查近景后仍将扫描薄片/粗糙口缘/简化内壁列为人工视觉限制。
- v4 Godot导入0、39骨/8插槽/4区域映射0、12帧启动0，最终工具同hash复用0；准确命令和完整退出码见summary.json。最终仍WAITING_USER_VISUAL，不以CPU或headless通过当美术批准。停止当前编号，未启动P04。

### 2026-11-17 · P03.3 · Tripo免费流程与文件包（准备完成，口腔仍PARTIAL）

- 用户当前要求是完整免费生成流程、准备所需文件及生成后回接项目；之前明确认为v4嘴部不够真实。因此P03总体PARTIAL，v4旧技术检查仍有效但不代表口部美术通过；未取得Tripo候选，不虚称口腔优化完成。
- 核对官方Studio定价/H2.5权限/图生与文字路线/导出说明：Free200积分/月、普通H2.5生成15积分、免费H2.5导出25次/月，以账号实际界面为准。流程先一份母体验证可下载，再幼体；每角色最多3候选、最多90基础积分，额外后处理关闭，余额不足降次数，无付费/新依赖/API调用。
- 交付tools/animal_assets/tripo_kit/START_HERE.md、两张母幼独立内置imagegen概念参考PNG、备用英文文字提示词与图像源提示、receipt模板、kit_manifest（受保护v4 hash与来源）、prepare_workspace/finalize_parts脚本；原始接收区tripo_incoming有.gdignore。打包deliverables/Tripo_Mouth_Free_Kit_2026-11-17.zip，不包括庞大基线/测试工作副本；脚本在本项目目录结构中使用。
- 参考图根据各自v4外表编辑内口腔，母体黑凯门鳄、幼体实际源Paleosuchus palpebrosus分别处理；AI概念不作生物学或外形批准证据。使用内置imagegen，原prompt随包保留，选中输出已从Codex generated_images复制进项目，未留作唯一外部引用。
- 回接协议：先人工下载真GLB/纹理/receipt，候选工作副本在45°张口基线下手工提取和对齐；明确TRIPO_HEAD_*/TRIPO_JAW_*才导出。助手先把pose空间逆变换回骨bind空间，再赋head/jaw并闭口，保留原皮肤与39骨，旧程序口腔/整颗候选头不导出；新GLB/blend/RigMap/report/preview.json另名，拒覆盖。没有自动分割/拟合未知网格的假承诺。
- rig_preview.gd增加可选--rig-config路径，默认仍原landmarks，Main不改。新模型只进入独立实验preview；F6/TAB/九姿态/1-3/V及39骨8插槽4被动区域保持，不增加玩法或幼体AI。
- 定向验证：本地两个立方体GLB合成候选导入工作副本，人工模拟分件/对齐后导出；逆姿态闭口质心误差head约9.22e-8/jaw3.73e-8m、39骨、仅3个应选网格、原v4 hash不变，通过。缺少明确部件命名时Blender退出1且不产生交付（预期拒绝）。幼体无候选工作副本通过。Godot一次导入0、配置分支39骨映射0、默认12帧0；脚本由Blender内置Python执行覆盖语法/实际路径，不虚称Python3.11本身。
- 验收边界：实际Tripo账号余额/生成/免费下载、实际候选几何/贴图/分件/接缝/闭合牙齿和Godot视觉/性能全部UNVERIFIED，不能以合成夹具代替。原口腔真实感仍未通过；工具包是准备范围COMPLETE，实际资产WAITING_ASSET。
- 文档/接口事实已同步STATUS/AI_HANDOFF/manifest/本累计历史与presentation设计/实现。无游戏数值更改，跳过参数注册/生成；额度为外部服务预算，45°沿用现有诊断，不当新正式玩法值。证书/editor_settings/Blender缩略图缓存告警保留。
- 详细命令、真实退出码、完整本轮文件、图像/包哈希与检查在logs/agent_workflow/p03_tripo/summary.json；原v4/原档/P02标定、Main、地图、碰撞、旧AI/输入/反馈/硬件均不改，未切分支/commit/push。下一步等待用户按指南1–5生成并放回GLB/receipt，再仅做P03拟合验收，不自动P04/P14。

### 2026-11-17 · P03.4 · 实际Tripo口腔提取/拟合/绑定（技术完成，WAITING_USER_VISUAL）

- 用户已提供母幼两份candidate_01.glb，并授权社区Blender MCP辅助建模。初次MCP握手失败，后来execute_blender_code/look实际成功；未安装额外工具/依赖，未调用生成服务或支付/花积分。原未保存Blender场景先备份live_before.blend，保留原Scene，独立Scene制作。receipt缺失，实际生成版本/额度/费用UNKNOWN，不能以旧免费指南冒充证据。
- 原母16605676bytes/501308三角，幼16831156bytes/501530三角，各3张2K图、无skin。保留原档和hash，从实际内部组织/可见面/连通牙齿提取174820/123239三角，保留逐角UV/PBR；按各自v4真实切口截面拟合弧形上腭和口底，源尺寸不宣称米制。嘴角head/jaw混合，在45°姿态逆解回闭口绑定；不缩骨或复制成年偏移。
- 当前资产rigged/{caiman,juvenile}_tripo_v2.glb/.rig.tres/.report.json和rig_sources/*_tripo_v2.blend；原体表顶点/UV/前爪权重及原v4hash保留。母体复制皮肤材质roughness0→.65、specular.25和白色tint减少原白色反光，原文件不动。GLB母2mesh/幼43mesh（42块原扫描+口腔），各1Scene/39deform骨/4图/0动画；blend保留5控制骨和约束，RigMap仍39骨/8插槽/4被动区域。
- 新配置tripo_fit.json、提取/拟合脚本与独立preview配置；默认F6 caiman_rig_preview已切新候选，TAB母幼、SPACE九姿态、1/2/3视图、V近景。旧v4加--rig-config=res://tools/animal_assets/landmarks.json。输出存在会拒覆盖；后续必须新版本，不覆盖用户原档。
- 实际GLB零未权重/异侧/超过4影响；混合蒙皮0/25/45°误差母≤2.085e-7m/幼≤7.62e-8m，上颚/眼区稳定，双前爪逐点匹配手骨矩阵。Godot4.7.2映射与12帧exit0；导入日志完成。Blender检查和18张最终近景有完成标记，但该批工具输出截断后未保留进程退出码，记UNVERIFIED；不伪造exit0，MCP成功OS退出码N/A。准确命令/捕获范围见summary.json。
- 失败/修正保留：提取早期有孔/口外碎片，保留原型并加入组织色/连通片和内收规则；首份母体导出未限定活动Scene，含Cube及6Scene，虽MCP成功仍判语义FAIL。只核hash归档本轮v1至failed-multiscene，限定use_active_scene后v2检查通过。注册辅助脚本首次PowerShell嵌套数组错误，尚未写文件；纠正枚举后第二次成功，不抹原日志。
- 新增3复合离线ID（提取/母拟合/幼拟合）和F-P03-TRIPO-CAVITY-FIT，唯一配置不重复注册旧landmarks；原10ID当前值/历史不改。正式UNKNOWN/设计PROPOSED，VERIFIED仅技术范围。repo_changed/lookup/impact/diff/validate/docs_sync预览/应用均0，validate7告警0错误，只生成presentation数值视图，未改游戏平衡/物理参数。
- Agent实际查看原候选及最终闭口/25°/45°CPU近景和MCP画面；新立体纹理口腔已接入，但最终美术未通过人工。口缘色差、牙齿形状/嘴角接缝、幼体原扫描残留/脚缘仍需Godot人工验收。先V近景核嘴/眼，再回全身抬左右前爪、颈尾、比例/年龄与1m标尺。性能/GPU/设备/Python3.11 UNVERIFIED；证书/user日志/editor_settings、Blender空库场景与采样器告警保留。
- STATUS/AI_HANDOFF/manifest/系统设计实现和工具README已同步；完整27个修改文件（不含用户原始导入及既有改动）、hash/数据/命令/日志见logs/agent_workflow/p03_tripo_fit/summary.json。Main/原候选/v4/landmarks/地图/碰撞/AI/输入反馈未改，无分支操作/commit/push。整体P03仍PARTIAL/WAITING_USER_VISUAL；本轮停止，不执行P04/P14。

## P04.1 — 2026-11-17 基础动画拆批 / PARTIAL / ROUNDTRIP_FAIL

- 用户明确执行P04，P03当前资产/视觉限制保留。通过Blender MCP离线原创建帧，未购买、下载或增加依赖；原活动Scene及Cube/Camera/Light保留，未保存/替换用户场景。
- 实际12片：母体idle_breathe/low_walk/start/stop/turn_L/R/bite_snap/float_idle/swim_slow/fast；幼体独立idle/alert。唯一制作资源resources/animal/{mother,juvenile}_p04_v1.tres；每clip *_v4.glb/.json/.import和独立rig_sources/p04_*_v4.blend，39变形骨。author_caiman_actions.py支持单clip新版本拒覆盖，预览action_preview.gd/caiman_action_preview.tscn。完整清单及哈希见logs/agent_workflow/p04_1/summary.json。
- 源四脚错相、支撑后行/摆动抬脚，解析IK目标残差<2e-7m；立方回摆匹配支撑端斜率，仅数学/源目标，不等于网格脚底或运行速度通过。普通root无漂移；bite从25°准备态即闭颌，.78s映射现有Combat .15/.18/.45，与D的.50s提案差异明确保留，衔接留P06。动画不发伤害；幼体idle/alert独立制作，无移动/攻击/死亡失败新增，未来只消费已确认警告，P14未接线。
- 自动基础通过：Godot4.7.2 import24.19s/exit0，预览12帧exit0；12片时长/循环端姿态/非静态/根无漂移检查通过。Python语法在Blender3.13.13通过，3.11未安装UNVERIFIED。引擎证书/editor_settings写入错误保留，不能称无错误。
- 验收失败：60组×39骨前后对照，11片超过1mm阈值；最大14.5386mm尾链，bite约0.0004mm通过。第一次assert失败时Godot仍exit0，旧测量也exit0，仅是诊断成功；最终明确P04_BASIC_CHECK_OK count12 + P04_ROUNDTRIP_FAILED clips11，exit1。两次最小修复：禁用不可变轨道裁剪/优化（保留117轨道）与rest补偿，仍未解尾链。Blender回导idle尾点吻合，进一步Godot映射/播放定位未完成；按预算/中断规则停止，不自动扩展排查。
- 初期低步行IK因依赖图未及时更新有约5cm误差，更新每级求值后<2e-7m；早期回摆端速度不连续改立方。v3仍带5制作控制骨，派生v4仅39骨；旧v1/v2/v3及源blend均移ignored drafts保留。一次MCP结果错误用了list，实际导出已发生，后查文件且不覆盖，未伪造工具/进程退出码。
- F6固定侧面：TAB母幼、左右逐片、SPACE暂停、R重播；人工需分验脚底/摆动、闭口、循环速度、幼体idle与alert。最终画面/参考视频校正/GPU/硬件UNVERIFIED，未宣称任何触觉能力。无自动渲染或人工视觉通过记录。
- 参数：2新复合ID+F-P04-SUPPORT-GAIT，正式UNKNOWN/设计PROPOSED/实现PARTIAL；已有Combat值未改。参数工作流完成，只生成presentation视图/INDEX。一次命令把两ID逗号串误当单ID报exit2，改PowerShell数组后通过；不是无变化证据。
- 下一步仍P04.1：修roundtrip并补视觉；P04.2剩20片high_walk/reverse/crawl/burst/lunge_bite/hold/drag/release/struggle/roll/hurt_L/R/death/swim_turn_L/R/dive_enter/dive_loop/surface/bank_enter/exit。P04完整库未完成，不让P06假通过，不自动P05/P06/P14。原模型/Main/生产AI/运动/输入/反馈未改，无commit/push/分支操作。

## P04预览增量 — 2026-11-17 自由视角控制

- 用户单独要求“为预览添加更自由的视角控制”。仅实现该项，不重启P04动画排查或后半片段制作。新增tools/animal_assets/preview_orbit_camera.gd/.uid，挂到caiman_action_preview.tscn的OrbitCamera，action_preview.gd复用相机并更新屏幕提示。
- 操作：右键环绕，中键或Shift+右键平移，滚轮缩放，F恢复侧面；切母幼自动重取景，切clip保留视角。俯仰/缩放有界限，拖动依事件button_mask不持有锁定状态，不捕获鼠标。场景Inspector导出灵敏度rad/pixel、角度上限deg、缩放倍率/相对范围及平移倍率，均仅预览；无生产平衡/移动/输入协议参数变化，无注册表更新。
- 验证：Godot4.7.2 headless import及12帧启动exit0；经Viewport.push_input注入事件，母幼两角色共25项检查全部通过（旋转、俯仰上限/有限矩阵、中键与Shift右键平移、放大缩小边界、F复位取景/缩放、模型及动画时间不变、角色切换取景）。最后input-final-command.json exit0，有PREVIEW_CAMERA_CHECK_DONE failures=0标记；准确命令、耗时、文件清单/哈希在logs/agent_workflow/preview_camera/summary.json。
- 首轮失败保留：泛型InputEvent分支的pan变量类型无法推导，显式bool/float后修复；测试用pause令current_animation为空，改为与真实暂停相同的speed_scale=0。首轮脚本失败未自动quit，旧测试通过exec会话Ctrl+C停止（会话exit1）；CIM查询拒绝未获得进程列表，不推断进程身份/结束其他Godot。中间重跑input因日志文件占用未启动，即使LASTEXITCODE沿用0也不算通过；最终独立日志实跑通过。首次import退出0仍有脚本错误，不作解析通过，最终import日志无该脚本错误。系统证书/editor_settings写入错误沿用，未宣称日志全清洁。
- 手工：F6该场景，确认右键全身环绕、放大口部、中键平移、F复位，TAB幼体重复，切clip保留视角。实际鼠标手感/GPU画面UNVERIFIED。既有P04.1的11片roundtrip失败与视觉未验状态不变，不用相机检查推翻历史结果。
- 同步STATUS、12行AI_HANDOFF、表现DESIGN和工具README；本次共9文件含相机UID和5文档，未改Main、模型、动画数据、原生产镜头、硬件、依赖、Git分支/提交；完成此项后停止。

## P04.1补测 / P04.2 — 2026-11-17 旧视觉确认、导入根因修复与完整表补齐

- 用户明确“视觉验收可以通过，继续后续任务”。记录此前已展示的12片和自由预览为USER_CONFIRMED，不将确认扩展到未制作20片、GPU/硬件或正式数值。先继续P04未完成部分，未跳到P05。
- P04.1补测通过：原GLB每旋转通道73键，Godot导入后9键，查官方resource_importer_scene.cpp确认optimizer属于AnimationPlayer节点。将.import优化/压缩关闭放在_subresources.nodes.PATH:AnimationPlayer，原错放animations.Animation不生效。纠正12个.import后，旧GLB字节hash不变，原最大14.5386mm降至<0.0009mm。首次续做定位/修复即通过，不改阈值/幅度/骨架，不重复上一轮无效rest修复；旧失败/误判exit0/两次未解记录原样保留。
- P04.2实际补20片（母体完整表30、幼体仍2）：high_walk/reverse/crawl/burst/lunge_bite/hold/drag/release/struggle/roll/hurt_L/R/death/swim_turn_L/R/dive_enter/dive_loop/surface/bank_enter/exit。Blender MCP原创、免费、无下载/购买/依赖新增。新版本v5每clip独立GLB/JSON/.import和rig_sources/p04_mother_*_v5.blend，39骨，不覆盖旧v4；源缓存仅复用本工具刚加载的只读模板，原用户活动Scene不变。
- 复用母体AnimationSet增加逐片版本与完整单位/loop/参考速度/步幅/接触计划/marker/mask/取消窗口/源/质量元数据；幼体只更新验收状态。author_caiman_actions.py加反向行程、pulse步态、连续四元数符号、正确节点导入预设；caiman_action_poses.py依Resource生成曲线。原地root，骨盆偏移只展示；现有Combat .15/.18/.45不动，lunge .85s是设计提案展示时长，动画不结算攻击。hold/drag/roll无真实配对约束，bank无碰撞或水体采样，死亡只播放并保持末姿态，不创建失败逻辑。
- Godot4.7.2 import/12帧exit0；32片时长、循环端姿态、root固定、非静态全通过，160组×39骨头位置最大0.530401478mm<原1mm阈值；新11个非循环动作结束和末姿态保持0失败。最大误差在1.75s游泳转弯，分数帧/30fps采样范围，未声称全时刻精确。源新步态腕踝IK残差<2.2e-7m；这不证明网格脚底/C1全帧速度。Python两脚本Blender3.13语法检查，3.11仍UNVERIFIED；证书/editor_settings告警保留。
- 预览保留自由相机，左右切新clip，high_walk起为新增20；新增逐clip版本回退、非循环完成后时间显示保护，避免无current_animation报错。自动验证含非循环结束显示和死亡保持。未动生产Main/模型/镜头/AI/输入/反馈，未新增硬件能力，无Git分支/提交/推送。
- 参数：复用2个复合ID，追加前后值/历史/来源hash/验证范围；F-P04-SUPPORT-GAIT增量加入direction和pulse，新增F-P04-ACTION-CURVES。正式UNKNOWN、设计PROPOSED不变，技术VERIFIED仅采样范围；新20视觉UNVERIFIED。参数工具及presentation数值视图同步。工作流驱动首次foreach直接管道语法失败、未执行写入，括号化结果后成功；失败不当作无变化。原始采集未重跑。
- 交付入口/Inspector/操作/来源与限制见STATUS和工具README；完整文件/哈希/准确命令/退出码/样本范围见logs/agent_workflow/p04_continue/summary.json。旧12视觉确认不因技术补测被抹去，修复后尾部可复看；新20需分别核脚接触/起停/反向/腹部高度、颌与松口、翻滚360°、死亡末姿态、潜浮及上下岸。参考视频校正/GPU/硬件仍UNVERIFIED。
- 当前P04.1技术完成，P04.2制作/采样通过、WAITING_VISUAL；P04整体PARTIAL/WAITING_NEW_VISUAL。没有剩余未制作别名，但不能把视觉草稿当完整验收；本轮停止，先验新20视觉，再按前置条件进入P05，不自动P06/P14。

## P04最终确认 — 2026-11-17 COMPLETE / USER_CONFIRMED

- 用户明确“视觉验收通过，将这些记为完成”。在此前12片及自由相机已确认基础上，新增20个母体片段视觉现记USER_CONFIRMED；P04/P04.1/P04.2均COMPLETE，母体30+幼体独立idle/alert共32片。历史PARTIAL/失败/待验结论保留，以本次增量为当前状态。
- 同步STATUS/12行AI_HANDOFF/表现DESIGN/README，以及母体AnimationSet中20片quality/visual_status、对应20份JSON验收记录和同一Parameter ID当前元数据/历史。仅状态字段，全部动作时长、幅度、clip映射、旧GLB和原数值批准状态不变；官方数值UNKNOWN/设计PROPOSED继续保留。
- 自动验收复用p04_continue的32片/160组×39头位置<1mm、11非循环保持和import/12帧结果，不伪造新玩法或设备测试。本次只做记录解析/参数校验/元数据资源加载与定向启动检查，命令退出码见logs/agent_workflow/p04_complete/summary.json。
- 用户视觉通过不等于独立全帧C1/网格物理接地、配对约束、真实水岸碰撞、GPU性能、硬件或Python3.11实测；这些范围仍按原边界标UNVERIFIED。生产Main/AI/输入/反馈不变，未提交/推送。
- 本编号已完成并停止；下一编号P05未启动，本次不继续执行。

<a id="p051"></a>
### 2026-11-18 · P05.1 · 惯性Motor与身体碰撞（拆批/自动验收通过）

- 只执行P05；读取合同/STATUS/BASELINE/设计A/B/F/G/K、P01目标源码与参数证据。工作区初始干净；单次git safe.directory读取，无分支/提交/推送/Main迁移。
- Motor实现线性/角惯性、先制动再转、高速限转、头躯干尾凸盒、旋转中间包络；短冲有duration/recovery与上升沿约束，同普通移动共用move_and_slide；坡度/snap/重力、离地、角色/Area区分、台阶受阻。相机水平方向与Legacy互斥，原硬件网关/双扳机/MediaPipe/校准算法不改。
- 旧三物种速度3及形体保持，17新ID PROPOSED/正式UNKNOWN；4旧ID增消费证据，F-P01-INTENT-VELOCITY保留历史并更新，新增F-P05-ROTATION-BODY；只生成world数值视图。实际位移送AnimationDriver/EventBridge.snapshot，真实播放率/NoiseEvent消费尚未完成，整体P05 PARTIAL。
- 最终物理33项0失败，P01合同63项0失败（短冲增量前）；最终Godot4.7.2 import0/实验12帧0。30/60/120Hz停止距离1.557334/1.582223/1.594668m，最大差.037334m；覆盖起停/180°/墙转/短冲撞墙/窄渠倒退/坡面/台阶/离地/角色与Area/失焦暂停。
- 失败保留：首轮expected类型推导解析失败，明确Vector3修复；低速omega<=v/r限幅突降改连续降幅；墙转断言从.3改.6rad以符合真实长盒接触。180°仍失败是邻近出生角色占据空间，隔离其他角色后28项通过，未取消角色阻挡。加短冲后30项通过；补地形33项时倒退1.5s窗口不够先制动再退，延至2s后全通过，未调游戏制动值。
- 检查窗口00:06:47—00:10:46不足5分钟，通过后停止扩测。相对log-file被解释为user路径拒写，改工作区绝对路径；证书/editor_settings目录拒写环境告警保留。无Python改动，未要求Python语法检查；py报告无本机解释器，不影响本轮GDScript路径。
- 运行与Inspector见STATUS；三物种固定拍、最终脚接地/头尾视觉、MediaPipe/USB双扳机/校准/触觉均UNVERIFIED。P05.2剩真实动画/噪声消费闭环及人工验收；脚探针/水陆未实现。本轮停止，不自动P06/P14。准确命令、退出码、哈希与完整文件清单见logs/agent_workflow/p05/summary.json。

### 2026-11-18 · P05碰撞死锁修复 · 在主游戏接触逻辑基础上完善

- 用户报告面对障碍经常卡死，并明确碰撞/自动避障等应以主游戏现有系统为基础。读取Mother接触滑动/角落释放/候选绕行相关段落，保留生产系统不改，以其保留行进意向与受阻仍可退离的原则适配新Motor；完整候选绕行/角落释放尚未迁移，不宣称完整自动绕障。
- 最短复现：animal_lab原生模式前进到墙前，输入斜向贴墙或相反方向退离；旋转受长体碰撞拒绝，heading驱动又丢失世界切向/反向意向。新增回归旧实现36项中两项失败（斜向滑动/退离）。
- 最小实现：rotation_blocked后用原意向生成限速目标并取消短冲，仍经原a/b惯性与唯一move_and_slide；接触释放状态保留至朝向差改善，防止单帧通过/拒绝交替打断退让；无意向/legacy/reset清状态。Legacy全转向不再令前进/倒退归零。身体尺寸/中间旋转包络/旧速度不变，没有直接传送。
- 新contact_release_speed_mps=.8m/s取现有Mother.corner_release_speed作为实验种子，稳定新ID、正式UNKNOWN/设计PROPOSED，3旧ID增加消费与历史，F-P05-CONTACT-RELEASE新增，world生成视图同步。Bug修复不批准正式平衡。
- 首轮备份放在ignored日志目录但扩展名为.gd，引擎仍扫描出同名AnimalMotor类；导入exit0同时存在Parse Error，测试无法完成并中止（exit1）。备份改.gd.txt后重新导入0；未手改缓存、未删除证据。首轮修复35/36，退离状态间歇中断；第二轮保留释放状态后36/36通过。原停止距离不变，实验场12帧exit0。证书/user设置目录拒写告警保留。
- 修改运行源码仅animal_motor.gd/animal_profile.gd，另增量修改既有animal_motor_test.gd及参数/公式、world设计实现、STATUS/AI_HANDOFF/本历史；保留上一轮所有未提交改动。人工F6撞墙后斜向滑动、退离、窄渠/墙角仍UNVERIFIED，完整封闭空间不能保证逃离；硬件未测。整体P05仍PARTIAL，不执行其他编号，无Git提交/分支操作。
- 本次准确命令/退出码/增量清单/哈希与测试范围：logs/agent_workflow/p05_unstick/summary.json。原P05.1历史与失败保留。

### 2026-11-18 · P05实验坡道正面入口修复

- 用户报告“没有上坡功能”，随后确认animal_lab从坡道正面接近。初测沿原+X坡向可攀爬（maxY1.85784m，38项通过），不能据此否定用户复现；改为从出生区侧沿−Z正面接近，角色停z≈−.799499、maxY=.28m，38项中爬坡/过顶2项失败。旧坡面测试仅空投接地，先前验收范围不足，保留该历史。
- 根因为Ramp原绕Z倾斜，正面是立侧壁。最小修改animal_lab.gd旋转轴Z→X，使低端+Z/上坡−Z；lab_config.gd中唯一位置参数Ramp.y .65→.399973m，按floor_top+depth/2*sin(a)−thickness/2*cos(a)让低端与平地接合，尺寸/坡度/Motor不变；新增入口Label3D，不支持自动爬台阶。
- 参数复用FIXTURE_POSITIONS_M/FIXTURE_SIZES_M/RAMP_ANGLE_RAD三旧ID，位置登记前后值及历史，新增F-P05-RAMP-ENTRY；仍PROPOSED/正式UNKNOWN，Bug修复不批准正式设计。world数值视图生成同步，未动生产地图或用户场景。
- 修后38项全过：母体从平地进坡、获得支撑高度、越过坡顶，终点(−10,.275943,−11.15865)，maxY1.460244m；旧36项碰撞脱困/停止距离保持，Godot4.7.2 import/实验12帧exit0。证书/用户settings拒写告警保留；无Python改动，无需Python语法检查。
- 仍UNVERIFIED：编辑器视觉/脚掌接触、三物种所有坡道路线、真实GPU与硬件。F6 animal_lab，从入口标识+Z一侧接近并向−Z上坡，核起坡/停坡/过顶后落地。整体P05 PARTIAL，自动绕障/动画噪声消费剩余不变；本次不执行其他编号，不commit/push/改分支。
- 完整增量文件、参数前后值、精确命令/退出码与哈希：logs/agent_workflow/p05_ramp/summary.json。STATUS/AI_HANDOFF/world设计实现已同步，旧记录未覆盖。

### 2026-11-18 · P05默认Legacy与进退同时转向

- 用户明确运动采用Legacy，并要求前后移动时像主游戏一样转向。当前默认从相机方向改为Legacy；W/S身体进退，A/D转向，Camera为显式可选模式，UI显示当前模式。用户新方向要求优先于方案F默认相机模式。
- 根因：Legacy turn×braking_angle被用作伪朝向差，满幅A/D且速度>pivot时误入大角差omega=0门禁。对照Mother._steer，Legacy改omega_target=−turn×turn_limit（保留模拟量），大角差停转仅native；反向转向先制动过零再加速，进退与角速度独立。未改旧运动/坡度/碰撞数值或生产代码。
- 测试旧实现48项中6失败：默认模式、W语义与四个前进/倒退×左/右移动转向组合；修后48/48通过，原坡道/脱困/碰撞/30/60/120Hz停止距离回归保留。P01合同63/63通过；Godot4.7.2 import与实验12帧exit0。证书/user settings拒写告警保留，视觉/实体硬件仍UNVERIFIED。
- 参数复用4个turn/braking既有ID，只增消费说明/历史/源码哈希，F-P01-INTENT-VELOCITY更新并保留旧表达式；无新数值或正式批准。首次参数写入工具出现局部JSON拼接错误，param_diff/validate退出2，未当作无变化；从本轮修改前snapshot恢复目标连续对象区间并应用更新，保持998ID/50公式，JSON解析与定向validate随后通过。完整失败/恢复证据见本地日志，不覆盖先前坡道/接触变更。
- 运行源码3个文件：animal_motor.gd、lab_input_gateway.gd、animal_lab.gd；测试及world设计实现、参数、STATUS、AI_HANDOFF同步。人工F6默认Legacy，依次W+A/W+D/S+A/S+D、松开转向/反向转向、右键观察、贴墙进退转向；实际手感/设备待用户验收。整体P05 PARTIAL，不推进下一编号，无commit/push/分支操作。
- 精确命令/退出码/增量清单/哈希：logs/agent_workflow/p05_legacy/summary.json。本次停止后不自动继续自动绕障或动画噪声剩余任务。

<a id="p052"></a>
### 2026-11-18 · P05.2 · 局部避障与实际位移反馈（实现/自动验收完成）

- 延续用户Legacy默认与“以主游戏基础完善”要求，只执行P05剩余实现，不执行P06/P14。读取合同/当前状态/BASELINE/设计A/B/F/G/K及Mother绕行/角落释放、Actor/端口/代理/NoiseEvent目标来源；保留已有未提交改动和生产入口。
- LocalAvoidance沿Mother候选扇形/保持选侧/请求侧优先/转弯折扣/安全侧移/角落释放预算适配，helper只做通路查询及提案；Motor唯一执行转向和平移，新增纯虚拟offset/apply=false查询中间yaw，前进/倒退共用几何策略。角落实际速度受剩余budget/dt上限，累计实际水平距离；封闭死角仍受阻。无全局路径图/territory/生产返回AI迁移。
- 实际位移→分段代理AnimationPlayer四肢轨道，MANUAL物理tick采样Walk/Reverse，倍率clamp.65–1.45，近零/离地Idle；无根轨道、AnimationTree或P04资产更改，不伪装P06完整动作树/脚锁。EventBridge用共享NoiseEvent规范生成地面ENVIRONMENT_DISTURBANCE并由Lab消费，按实际速度限频/强度，停墙不继续发移动噪声；actor_id/generation/count身份与clock/count单调保留，release/reset/失焦清缓存。不是实际音频/硬件能力交付。
- 参数16新ID（Mother相关种子、代理步态、地面噪声）、4旧ID增消费/历史、2新公式；唯一运行入口lab_config.tres及AnimalProfile默认，旧三物种速度/形体/加减速不变，新种子PROPOSED/正式UNKNOWN。参数写入用不可变原文从左到右组装并解析/查重，未复用上一轮偏移损坏流程；validate124静态/批准告警、0错误，param_diff/docs_sync成功，生成仅world视图/ID索引。
- 自动：一次Godot4.7.2 import0；48运动回归关闭策略以验证固定身体/inertia合同，全通过；新联动初18项通过，补母体倒退/角落纯提案/预算后22项全过；P01合同63项全过，实验12帧0。最后角落余量速度硬上限补强只重跑关联22项，全过。检查00:52:09—00:55:07约3分钟，无失败修复循环；首份文档patch因目标标题未匹配原子拒绝，改正确标题后写入，与游戏测试无关。
- 三物种前绕终点母(2.035841,.275942,−9.02759)、豹(2.39132,.350941,−10.98502)、蜥(2.107102,.150942,−10.86717)；母倒绕(56.43134,.275459,16.12617)。旧30/60/120Hz停止距离1.557334/1.582223/1.594668m保持。引擎证书/user settings拒写告警保留；headless不证明GPU/视觉/设备。
- 运行F6 animal_lab，Legacy默认；面板新增avoid状态/角落释放距离/proxy片段与倍率/ground noise计数。三物种固定拍、绕行手感/脚接触、真实MediaPipe/双扳机/校准/失联均UNVERIFIED；坡度/坡边/头尾/角色阻挡与失焦请人工复看。水陆/骨骼支撑/真实音频不是本轮完成声明。
- 当前P05实现与自动验收完成，整体WAITING_MANUAL，不能在用户确认前标整体COMPLETE；下一步只等本编号人工验收，不自动下项。STATUS/AI_HANDOFF/world设计实现/模块目录同步。完整文件/哈希/准确命令/退出码：logs/agent_workflow/p05_2/summary.json；无Git分支/提交/推送/Main覆盖。

<a id="p053"></a>
### 2026-11-18 · P05.3 · 用户要求完全按主游戏移动策略

- 用户反馈头过躯干卡、狭窄转向卡、撞正墙不选侧、窄岔路转不进，并进一步明确“完全按照主游戏里的移动策略”。这次替换P05.2近似算法，不继续在其上叠加补丁；完整读取Mother/MotherBurst、相关场景导出与分支调用范围，生产两个源码与main.tscn未改。
- local_avoidance.gd改extends生产Mother，直接调用原advance/steer/navigate/bypass/corner/safe_fraction和MotherBurst，不复制策略实现。隐藏虚拟MeshInstance3D只作策略位姿计算，无实体碰撞；Motor同步真实位姿、执行原策略、验证整身yaw/位移并提交一次CharacterBody运动。仅_ready实验路网边界、整身物理查询/墙法线适配；原生产返回图/地图/攻击结算留P14/相应任务。
- 物理查询检查所有接触、候选姿态+扫掠+终点，忽略可步行地面法线而非只信首个头部/地面碰撞；实际转角采样中间姿态。若主策略角落释放先移位才能转，Motor先以旧朝向移动、到实际终点再验yaw，避免把只在新位置合法的转角先装旧位置引发穿透恢复。
- Legacy输入保留side独立turn，quick_turn_pressed走原算法，实验Q边沿、Shift冲刺；中断调用原clear_motion保留冷却，显式reset调用原reset_actor清冷却。空main_movement_overrides Resource直接继承主游戏导出默认，无第二套种子；旧21个实验运动参数保留但不消费，原值未改，当前前进3×1.5=4.5m/s，松键原停步。26生产ID仅增继承消费证据；1新复合ID/1新公式，原设计批准/UNKNOWN保持。
- 测试从“符合近似算法”切为“原Mother作基准”：tests/animal_main_movement_test.gd当前权威，旧motor/integration入口转发；旧48/22全文先保存为日志.gd.txt，历史记录不删、不宣称其制动假设仍有效。最终27项全通过：前进/倒退/组合转向/松键XZ误差<2mm、yaw<1e-4rad；dash/quickturn轨迹一致；保留side通道；1m口拒绝1.6m躯干；20m墙选侧绕开；2m窄渠转不动仍能倒退；已进入4m确认岔口后转右支；缓存、generation与冷却语义保持。P01合同63项通过，修复后import/12帧exit0。
- 失败保留：初次动态属性proposed/basis/yaw推导失败，Godot import/startup虽exit0但有Parse Error，判无效；明确类型后通过。首版18检查2失败：开口测试新静态体未等physics同步；岔路在入口外过早确认分支，要求长体原地转90°。补同步、将确认点放在真实岔口内后18全过，后补短动作/窄渠/冷却/side至27全过。原失败日志保留，不改游戏数值掩盖测试。
- 实际引擎命令累计运行远低于5分钟，定向检查完停止扩测；证书/editor settings拒写告警保留。有限测试不等于所有尺寸都能过：头宽能过不代表躯干可过；真实现场四个问题仍需用户F6复验，三物种/脚接触/设备/GPU UNVERIFIED。接口Motor.set_branch_context保留原确认岔路语义，不臆测未确认的路径元数据。
- STATUS/AI_HANDOFF/world和mother设计/模块目录、对应数值视图同步，P05 WAITING_MANUAL而非整体COMPLETE；本轮停止，不自动P06/P14，无分支/提交/推送/用户场景覆盖。完整文件、哈希、命令、退出码及生产源码零diff证据：logs/agent_workflow/p05_main_strategy/summary.json。

<a id="p05-complete"></a>
### 2026-11-18 · P05 · 用户确认通过

- 用户明确指令“将P05记为通过”，现将P05整体及P05.1/P05.2/P05.3补批记COMPLETE / USER_CONFIRMED。当前实现仍为生产Mother/MotherBurst直接复用策略，原P05.2近似算法被替换的事实不变。
- 仅登记用户汇总验收；保留旧失败、修正、拆批、WAITING_MANUAL及27项主策略/几何与63项合同自动证据，不删除或回写历史结论。不据此生成Agent新硬件/触觉/GPU实测、逐物种逐条件采样或数值正式批准。
- 修改5份文档：STATUS、TASK_HISTORY、AI_HANDOFF、world DESIGN与MODULE_CATALOG。无游戏/场景/运行配置/参数值变化，因此只检查状态字符串、交接行数、历史追加与diff格式，不启动游戏。
- P05编号完成后停止，不自动执行P06/P14，无Git提交/推送/分支操作。文档检查命令、退出码和本轮哈希见logs/agent_workflow/p05_complete/summary.json。
