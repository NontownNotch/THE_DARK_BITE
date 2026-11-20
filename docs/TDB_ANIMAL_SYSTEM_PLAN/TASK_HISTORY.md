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
| P06 | AnimationTree及动作同步 | COMPLETE（当前收口实施/自动通过） | [基础游泳收口](#p06-basic-swim)；37+40项通过，潜水禁用；[原用户确认](#p06-complete)保留，水仍SIM，豹/蜥归P09/P10 |
| P06.1 | 母体树、动作钟及独立实验入口 | COMPLETE / USER_CONFIRMED | 用户确认此前全部已交付修订，含慢走/支撑/游泳/只抬头/突进与降跃高；旧失败及设备边界保留 |
| P06.2 | 低姿态、局部控制及SIM动画过渡补齐 | COMPLETE / USER_CONFIRMED | 34新增+94回归通过；本次用户确认通过，旧待验/失败记录保留；未接P07/P08/P14 |
| P07 | 水陆游泳与上岸 | COMPLETE / USER_CONFIRMED | [用户确认](#p07-complete)，覆盖至P07.5；77项自动检查通过，沿用既有验证范围 |
| P07.1 | 显式水体、探针、浮游及Bank初版 | PARTIAL | 三物种代理浮游/水态完成；Bank达到两轮修复上限，剩余P07.2不自动执行 |
| P07.2 | 修复水陆判定、Bank及P06接入 | COMPLETE（实施及自动验收） | [记录](#p072-water)；原失败保留，人工视觉待验 |
| P07.3 | 持续 W 上岸与母体碰撞校准 | COMPLETE（实施及自动验收） | [记录](#p073-shore)；73项通过，视觉待验 |
| P07.4 | 水线前进速度连续性 | COMPLETE（实施及自动验收） | [记录](#p074-speed)；74项通过，画面待验 |
| P07.5 | 倒退上下岸状态同步 | COMPLETE（实施及自动验收） | [记录](#p075-reverse)；77项通过，画面待验 |
| P08 | 咬合命中与事件桥 | COMPLETE / USER_CONFIRMED | [用户完成确认](#p08-complete)；覆盖P08/.1–.4；86定向及前序证据保留 |
| P09 | 美洲豹角色及AI适配 | COMPLETE / USER_CONFIRMED | [用户确认](#p09-complete)；[浮游巡逻和扑咬](#p09-patrol-water-bite)，[组合验收](#p09-encounter) |
| P09.1 | 豹原rig保留与诊断预览 | COMPLETE / USER_CONFIRMED | [续批v3](#p09-continue)；舌颌/后喉/足底修正，旧v2记录保留 |
| P09.2 | 豹完整动作候选及消费同步 | COMPLETE / USER_CONFIRMED | [续批](#p09-continue)；27目标+完整pounce，当前入口/P07同步 |
| P09.3 | 豹扑击及JaguarMotionAdapter | COMPLETE / USER_CONFIRMED | [移动补测](#p09-opening-walk)，[组合验收](#p09-encounter)，[扑击验收](#p09-continue) |
| P10 | 泰加蜥角色及AI适配 | COMPLETE / USER_CONFIRMED | [用户确认](#p10-complete)，[P10 动作与实验 AI](#p10-tegu)，[P10.1 水线与转向](#p101-tegu-surface)，[P10.2 实图收口](#p102-tegu-map) |
| P11 | 双角色咬合与短时被咬反馈 | COMPLETE / USER_CONFIRMED | [用户确认](#p11-complete)，[P11 验收](#p11-bite-reaction)，[水面验收](#p11-water-attacks) |
| P12 | 伏击及伤害结果规则 | COMPLETE / USER_CONFIRMED | [用户确认](#p12-complete)，[定向验收](#p12-damage-policy)，[水面豹→鳄验收](#p12-jaguar-water) |
| P13 | 脚部IK、身体与死亡表现 | COMPLETE / USER_CONFIRMED | [用户确认](#p13-complete)，[实施与验收](#p13-terrain-pose) |
| P14 | 主关卡逐个迁移（含幼体接入） | AUTO PASS / WAITING_MANUAL | [生产组合与近身验收](#p144-close-contact) |
| P14.1 | 鳄批次的独立幼体展示与关卡合同 | AUTO PASS / WAITING_VISUAL | [验收](#p141-juvenile) |
| P14.2 | 母体 Motor、返航与生产动画/攻击 | AUTO PASS / WAITING_MANUAL | [平面 Motor](#p142a-mother-motor) · [P06 攻击](#p142b-mother-bite) · [浮力和姿态](#p142c-main-water) · [历史岸线试用，已取消](#p142c-bank) |
| P14.3 | 蜥 Motor、动作与遭遇 | AUTO PASS / WAITING_VISUAL | [Main 接入与撤离/死亡证据](#p143-main-tegu) |
| P14.4 | 豹 Motor、动作、伤害及主关卡组合验收 | AUTO PASS / WAITING_MANUAL | [P14.4a 豹接入](#p144-main-jaguar)，[P14.4b 生产反馈与碰撞](#p144-close-contact) |
| P15 | 调参、性能与Windows交付 | AUTO PASS / WAITING_MANUAL（正式 EXE 待验） | [初测](#p151-handoff) · [续批](#p152-close) |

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

<a id="p061"></a>
## P06.1 — 2026-11-18 母体双实例AnimationTree与动作钟（拆批）

- 当前P06由NOT_STARTED更新为PARTIAL；P06.1的实施/自动子范围完成，组合视觉与硬件UNVERIFIED。P04/P05用户已通过结论保持。仅P06范围，无生产迁移、素材下载/制作、Blender调用、Git分支/提交或后续编号。
- 入口：F6 `scenes/tests/animal_animation_lab.tscn`。双实例共享P04素材/只读Resource，图、playback、clock各自持有。Base/Ground/Move与Action全身覆盖、局部Hurt/Look/Jaw过滤层建立；AnimationPlayer只管理资源，Tree手动采样。P05旧入口/代理/生产Main不改；Actor仅加入可选prepare钩子。
- 动作时钟在Motor前推进，随后按同秒seek；窗口/marker复用P04元数据，既有biting 0.15–0.33/.78秒不变。低帧跨窗只保留受限扫掠诊断，事件按身份/generation/action_sequence去重，取消清窗口/动作位移。无CombatResolver伤害接入、无骨骼命中或双角色约束；死亡抑制所有覆盖并保持末骨姿，仅reset复活，ID不清零。
- 新唯一Resource入口AnimationSettings，14个新参数ID/4个旧ID消费历史/1公式；正式UNKNOWN/设计PROPOSED，原速度/形体/窗口/片段均未调整。presentation生成视图和模块目录同步。
- 验证：Godot4.7.2导入与修正后12帧启动exit0。最终40项动画、63项P01合同、27项P05原运动检查全通过；CPU/headless只证明该范围。命令/文件/退出码/日志：`logs/agent_workflow/p06/summary.json`，累计引擎时间低于5min。
- 失败保留：初次导入exit0但启动图构建报错（保留Start名称、不存在find_transition、后续参数/playback空）；改Starting、构建时直接配置转换后通过。首次suite 38项4失败：1.5s不足原片1.6s、闭颌与idle误比；改充分等待/0.05→0.20s张闭颌采样后39项通过。补idle测试误选不动的chest失败，依制作源码改测pelvis后40通过。初次参数工具ID拼写错误exit2；登记公式缺operations/use_conditions造成validate2，补字段后0。初次启动相对log-file落user路径拒写，后续改绝对workspace日志；证书错误仍存在。均不把exit0独自当通过。
- 人工：W/S+A/D起停/倒退、Shift、Space咬、H/J重/轻伤、K死亡/R重置、X取消、P冻结、TAB实例切换，检查连续过渡、脚底/尺度/滑脚、咬合首帧、重伤中断与死亡末姿。水按钮SIM只验树，不算P07。组合画面/GPU/设备/触觉UNVERIFIED，P04单片批准不能代替本组合批准。
- P06.2明确保留：豹/蜥完整映射；四脚contact_phase/foot_phase兼容与支撑相位切换（仅共用连续phase）；独立低姿态；左右局部伤及Look/Jaw实际驱动/抓捕抑制；水中快慢/转向、潜浮/双向Bank完整过渡；缺片兼容回退；人工连续演示验收。当前rig无独立舌骨，Look/Jaw权重0，不称实际功能通过。本轮停止，不自动补P06.2/P07/P08/P14。

## P06.1观察视角补调 — 2026-11-18

用户要求“将视角调整得更适合观察”。仅调整独立P06实验场相机：原固定世界原点镜头改为当前母体静止骨架自动取景的正交镜头，随角色根平移，初始方向种子(11,9,13)→(4,1.5,3)，约16.7°低侧前方。复用P04 preview_orbit_camera.gd，右键环绕/中键或Shift+右键平移/滚轮缩放/F侧视回中，TAB切母体重新取景；不修改生产、P04相机脚本、动作或碰撞。Inspector仍用原稳定Parameter ID；14新ID总量不变，新增1个取景公式并登记既有body_size.y仅作构图边距的消费，正式UNKNOWN/提案PROPOSED保持。

9项相机检查通过：正交/低俯角/全部静止骨点在视锥/跟随/缩放/环绕/平移/TAB取景/F回中；Godot4.7.2 import与12帧exit0。只做本次定向检查，原40/63/27结果为此前历史，未重复整套。视觉、变形后完整网格构图及硬件UNVERIFIED，系统证书错误保留；P06整体仍PARTIAL。F6 animal_animation_lab.tscn人工确认距离、咬合头部/脚接触观察、走动跟随和控制手感。

参数工具失败记录：同步脚本使用缩进匹配JSON时吞入三个相邻旧条目HEAD_EXTENT/TAIL_LENGTH/LIMB_SIZE，validate报dangling；首次误判为选择范围缺失，扩选后确认确实丢条目。已从任务前Git内容恢复且逐对象原文相同、旧ID齐全、无重复；最终定向param_validate和docs_sync退出0。游戏运行参数未丢失或改变；错误和修复脚本保存在logs/agent_workflow/p06_camera。不会使用该缩进正则继续修改注册表。完成后停止，无Git提交或下一阶段实施。完整变更与准确命令见该目录summary.json。

## P06.1 用户反馈修订 — 2026-11-18

用户要求透视、移速与动画匹配/单次张嘴/加强游泳前半身和转向摆尾/四肢接地，随后明确保留原移速，步幅及步频动态匹配。此次仅P06反馈修订，未启动P07/P08/P14；P06整体仍PARTIAL，组合视觉/设备UNVERIFIED。

根因：原片参考速度约.09–.23m/s，实际位移4.5m/s却钳制播放倍率，且高速仍播1.6秒起步；前爪静止高度约.19–.20m而后爪约.04m，粗略把模型根放到碰撞盒底面使尾部先贴地；咬合原片恢复段明确再次张嘴，结束/取消后淡出seek还归0。原SurfaceSwim只采swim_slow，未消费转向片段。

实施：隔离透视子类按真实FOV/纵向跨度决定距离；AdaptiveGait按骨长/偏移/可达余量计算最大步幅，cadence=max(preferred,speed/max_stride)，stride=speed/cadence，并按转向脚切向速度参与踏步；以同物理phase驱动Tree和Tree后支撑/摆脚IK，支撑脚锁世界点，真实根仅Motor写。四脚平面决定展示摆放，尾部不作接地点，当前只验证平地正向。动画覆盖只在P06独立派生AnimationSet，默认旧Set返回self，derived resolved产生临时数据，不改共享素材。

已通过Blender MCP原创导出bite_snap与swim_slow/fast/turn_L/R五片v7：咬合闭合后保持，视觉淡出保留末时间；游泳加入脊柱/胸颈波动，转向片加大尾摆，Tree按速度/角速混合。旧P04 Resource和旧资产字节不变，已有P04视觉批准仍只涵盖旧片；五个P06新片视觉UNVERIFIED。命中窗口保持.15/.33/.78s，无伤害/水体/抓捕结算。

自动：最终35定向及40动作回归0失败；import/12帧0。实际前进4.5m/s保留，步幅在.2/.6/1.2/2.4/4.5m/s分别.08/.24/.4207166/.4207166/.4207166m，频率2.5/2.5/2.8523/5.7046/10.6960Hz；80帧115支撑比较最大滑移5.3312e-7m、目标误差1.0715e-6m。975骨点最大.586mm；咬合41样本无二次张嘴。高步频生物自然性、网格脚底、倒退/转向/短冲接地品质、全地形及GPU/硬件未实测。Blender Python3.13语法检查通过，Python3.11未执行；引擎证书告警保留。

失败/审批记录：MCP后台只读探针久未返回后终止，改连接实例只读探查成功。自动审批拒绝直接改写共享P04 Set（影响原预览），故改隔离派生，未绕过拒绝修改共享文件。首个测试因Variant推断失败exit1，显式类型后首次35项2失败：支撑目标最大误差5.031mm略超5mm、v6原30fps采样最大1.795mm超1mm；为动画肩部留出可达余量，并仅P06重烘v7/60fps后35全部通过。旧v6文件/失败日志保留，不清除或冒充成功；测试预算<5分钟，无无界修复。日志中的V6_ROUNDTRIP为旧打印标签，test3实际读取Resource v7；后续已改中性标签。

7新Parameter ID（6支撑标量+1派生覆盖），旧ID只增加消费/历史，数值正式UNKNOWN/提案PROPOSED不变。更新F-P06动作钟/透视公式并保留旧expression历史，新增动态支撑公式。JSON按括号边界定向替换、完整旧ID保留/无重复，参数diff/validate/docs_sync0。STATUS/AI_HANDOFF/presentation DESIGN/模块目录同步。

F6 animal_animation_lab.tscn：核透视/缩放，W/S逐渐起停/倒退、A/D转向、Shift原短冲，查看面板stride/cadence及support拒绝原因；Space看一次开合且不在淡出重开；SIM SurfaceSwim下W/A/D核胸颈与左右尾摆。水仍仅面板模拟，不算P07。剩余其他物种/独立低姿态/局部层控制/潜浮及双向Bank/缺片回退与连续人工验收保留；当前编号到此停止，无Git提交。精确命令/退出码/文件/hash：logs/agent_workflow/p06_feedback/summary.json。

## P06.1 慢步行、水平游泳与明显弯身 — 2026-11-18

用户最新要求步行应降低速度/步频、其他状态保速；游泳放平，水面穿过头上半区/背并露局部尾；转向上半身明显弯曲，静动要衔接；步行后肢不高于前肢。此次只修当前P06实验，不继续P07/P08/P14、不改主场景/生产Motor或硬件协议。

实施：Lab.apply_walk_policy只限制Ground常规前/后步行意向至.7m/s；Shift/急转/其他模式绕过，保留原速度。新增步行首选1.25Hz，可达范围要求时增频，实际.700006m/s/1.904954Hz；原其他状态首选2.5Hz和Motor数值不改。视觉姿态由前后肢连接平面校平，不再按前后爪原始高度差倾斜整个躯干，四脚目标同地面。

SurfaceSwim用每tick动画头尾轴校平，并将头参考压到水平面下.025m补偿呼吸/弯身；SIM透明局部平面y=.35m，头尾参考y=.325m。只写展示，不做浮力/碰撞/水探针。速度/转向/姿态/水面透明度按原.3s混合渐进，循环时间连续。P06派生左右转片段v10/60fps使用六骨连续方向曲率，逐骨更新父子变换后再处理下骨；其余三片v7、共享P04不动。上一轮保留4.5m/s作为步行的结论已被最新用户指令覆盖；其他状态仍保速。

验收：25姿态检查通过，含前后慢走.7、低步频、肢体连接高度/脚可达、原Shift5/.35m/s、SurfaceSwim4.5m/s、其他模式意向不变、静动/转向中间权重、头尾水平/水面可见/入水深度、左右明显弯身、390新骨点误差<1mm。慢走连接高差9.686e-8m、脚目标误差1.067e-6m；弯身测试L.2215rad/R-.2546rad（约12.7°/14.6°），新片骨点max.586mm。相关35反馈回归/40动作回归通过，import/12帧0，预算<5min；旧35中右转检查改为等待渐进过渡，不再期待瞬时跳向。

离线BlenderCPU蒙皮在idle/L/R phase=.25三样本检查head/back/tail区域顶点：水面均在头部高度上半区，三区域min<water<max且部分顶点露出；不是区域面积/体积比例，不是全周期或GodotGPU实测。初始深度.01不能为头上半区留足余量，改.025后通过。最终组合画面、网格脚底/全周期接触、地形/高速品质、设备/触觉仍UNVERIFIED。

失败保留：首轮24检查4失败（.700006浮点值超.7+1e-6误走旧频率；呼吸使头高于水线；左右上身弯曲不足）；改近似等值判定/动态头尾高度及层级求值后第二轮24项仍左右2失败。诊断发现虽骨端转向但弯曲分布不足，加到六骨分布偏置并按渐进混合等待过渡后25项全通过。v8/v9均保留失败阶段，当前v10；日志中的V8_TURN标签来自旧打印，实际版本以Resource输出及文件路径为准。只做两轮定向修复，无无界循环。MCP Python3.13语法检查通过，Python3.11未执行；证书告警保留。

5新稳定ID（walk速度/频率、SIM水位/轴深/颜色）、1新公式；既有支撑公式/派生覆盖追加历史，正式值UNKNOWN/种子PROPOSED；旧ID无丢失/重复，param_diff/param_validate/docs_sync0。STATUS、AI_HANDOFF、presentation DESIGN及模块目录同步。运行F6 animal_animation_lab.tscn，人工核慢走前后肢、Shift/Q、游泳起停/左右弯身和水线；未标P06整体COMPLETE。文件/hash/精确命令/退出码：logs/agent_workflow/p06_posture/summary.json。本轮停止，无Git操作，不自动下一项。

## P06.1 仅抬颈头、按次蓄力突进与水中跃起 — 2026-11-18

用户要求提高游泳头部使嘴尖恰好达水面，攻击应有明显突进与蓄力张嘴咬合，水中还要跃起；随后明确其他部位高度已满足，只调高头。此次只扩当前P06实验，不执行完整P08结算或P07/P14；P06整体PARTIAL，组合视觉/硬件UNVERIFIED。

普通SurfaceSwim保留原body/back/tail/模型摆放、水位.35/原raw参考深度.025；在既有body计算之后只旋转neck_01，校准原源网格最前端head皮肤点并绑定head骨局部参考。嘴尖从Y.3144367→.35000005，30呼吸采样误差max8.34465e-8m；模型位姿和pelvis/chest/spine/tail参考点不变，实际皮肤/GPU画面仍需人验。共享RigMap、模型及P04资源不动。

新增P06 AttackProfile唯一源：windup/active/recovery=.3/.2/.6s，总≈1.1s；蓄力后归一化路径指定地面前冲1m，水中前冲1.3m/峰高.45m。Space按次自动完成，释放不取消；X、墙阻、硬直/死亡、失焦/重置取消。profile派生新clip时长、张闭口时刻与generic active_start/end；旧短咬与生产.15/.33/.78窗保持兼容。新动作是P06 charge_lunge/surface_charge_lunge，原bite_snap仍可显式请求。无HP/伤害/抓捕/反馈结算。

原地动画用Blender MCP新模块caiman_attack_poses.py制作2片v11：闭口开始，蓄势回缩/下沉、张到.7rad，突咬闭合并恢复；水中收肢/抬胸颈配真实跃起。source profile由离线脚本读取，不另存时间默认；GLB报告为输出证据。骨root始终原地，真实根只Motor写。ActionMotion每实例保存锁向/身份与本tick各路径段；低帧跨节点仍包含顶点。Actor.advance互斥Motion/原移动/下落/停止，Motor验证actor_id/generation/attack_id、原整身move_and_collide及地面余量滑动，墙阻关闭窗口和后续位移，空中取消继续重力落回。水跃期间冻结已捕获局部模型水线摆放，不让高度补偿把跃起抵消；落回渐进恢复。普通步行.7、游泳/Shift/Q原运动不改。

自动：28蓄力/嘴尖/轨迹/粗tick顶点/墙阻/落地/重置/原地片检查通过；27原运动、63合同、40旧动作、25姿态回归通过。实测地面1.0000005m，水中1.3003519m/根峰高.4502266m，嘴尖峰值高于水面.60984m；390骨点对照max.2236mm，根动画固定；新marker各一次。墙阻测试停止<.4m并清状态，空中Hurt后落地，重置不重播旧身份。旧姿态测试按用户澄清改验body基底与嘴尖，不能再以抬头后head/tail同高为条件。测试预算<5分钟，未扩全关卡或设备测试。

失败保留：自有Actor/Motor备份保存为.gd，Godot扫描携class_name导致重复全局类，初次import/start exit0但有解析错误不算通过；改自有备份扩展名.gd.txt后正常，不手改.godot缓存。新28项首次功能检查即通过（初版25项后补粗tick/骨root断言为28），源数据后仅补burst计时器清理并做最终定向复验。Blender Python3.13对新离线模块/author语法检查通过，Python3.11未运行。原证书告警保留。无未知二进制/依赖下载或清文件。

新3稳定Parameter ID（校准嘴尖模型坐标/头角限制/AttackProfile复合数值）、2公式；旧P06覆盖和水线/物理值只增来源/消费/历史，原正式状态不变。精确阶段/路径/头角种子PROPOSED、正式UNKNOWN，用户确认的是动作与仅抬头目标。旧ID无丢失/重复，param_diff/validate/docs_sync0；world设计/接口、presentation设计、模块目录、STATUS/AI_HANDOFF同步。

人工入口F6 animal_animation_lab.tscn，普通游泳看只抬头、背尾水线不变；Space轻点看.3s蓄力/张口→突咬/前冲→水中跃起落回，X/H/K/R与墙阻后核状态；步行与Shift/Q/相机原控制保持。水仍SIM、无真实浮力/水岸/骨命中伤害；新动画观感、网格穿插/GPU/硬件待验。剩余其他物种/独立低姿态/层控制/Bank/回退/视觉等P06后续保留，不自动开始。本轮无Git提交/分支操作，完整文件/hash/精确命令/退出码：logs/agent_workflow/p06_attack/summary.json。

补充只读性复核：代码检查发现新别名字典在深合并时需复制后再派生时序，已补Dictionary/Array深拷贝，避免修改缓存中的源覆盖字典（没有文件写回）。新增源P06/base字典不变断言，最终29项全通过；此前28项记录保留为当时范围。原运动27项在最后动作状态整理后再验通过。当前数值/窗口/物理结果不变，param_validate/docs_sync复查0。

## P06.1 水中攻击降低跃高 — 2026-11-18

用户要求降低攻击跳跃高度。只在既有p06_attack_profile.tres水中路径改两个Y：峰值.45→.25m、下降节点.25→.14m；所有XZ、地面路径、轨迹时间节点和.3/.2/.6s阶段保持。无需Blender或动画重烘，普通游泳嘴尖与躯干摆放、其他速度不改。原Parameter ID PAR-WORLD-P06-ATTACK-MOTION复用，公式运算不改、历史保留，精确值仍PROPOSED/正式UNKNOWN。

当前29项攻击回归通过，含粗tick顶点、真跃起/落地、墙阻/空中取消、只抬头/源资源只读；实测Ground1.0000005m、Surface1.3002455m、根峰值.2500877m，嘴尖峰值高于水面.40970m。import和关联场景12帧exit0，证书告警保留；未重跑旧27/63/40/25或全玩法。视觉仍UNVERIFIED，F6 SurfaceSwim→Space检查较低跃起与落回观感。

参数同步脚本先写完注册表后因公式此前没有history属性而失败；用Add-Member追加并续做未完成部分，未重复追加注册表历史。外部PowerShell传Apply开关一次类型转换失败，改显式-Apply后docs_sync0；repo_changed/param_diff均使用本轮工作区快照，validate0，错误保留日志，不以缺输出当通过。注册表无旧ID丢失/重复。本次更新STATUS/AI_HANDOFF/两系统设计数值视图，完整文件/hash/命令/退出码见logs/agent_workflow/p06_jump_lower/summary.json。P06仍PARTIAL，无Git提交/下一编号，本轮停止。

## P06.1用户验收通过与P06.2补齐（2026-11-18）

- 用户明确要求“将目前已完成的P06标记为通过，继续完成P06剩下部分”。此前已交付树/钟、透视、动态步幅步频/慢走/支撑、游泳水线和弯身、只抬头、蓄力突进及降跃高记COMPLETE/USER_CONFIRMED；原失败和当时UNVERIFIED记录保留。此为汇总确认，不新增设备/硬件实测或正式数值批准。
- 本轮P06.2补Ground/Low Idle/Move、左右局部伤、实际Look/Jaw及动作/交互/死亡抑制、Dive进入/循环/上浮、双向Bank动画阶段/取消，缺映射/元数据/文件兼容rest回退和缺片动作拒绝。深复制动画集、控制pose及Tree每实例独立，AnimationPlayer不自主播放；不动Motor、原烘焙资产或Main。
- 源资产记录明确豹/蜥语义链和完整动作制作归P09/P10；此前P06剩余清单将其列入过宽，现追加更正并保留旧清单。原1/3片段不能伪造完整映射；不越号制作，也不声称通用骨mask已适配。
- 主要scripts/animal/{animation_graph,skeletal_animation_driver,animation_clip_loader,animation_context,local_pose_graph,animation_lab,animation_settings,adaptive_gait,animal_intent}.gd及tests/animal_animation_remaining_test.gd；参数/公式和presentation DESIGN/IMPLEMENTATION、模块目录、STATUS/交接同步。完整文件/哈希/命令见logs/agent_workflow/p06_remaining/summary.json。
- 34新增+40动作+29蓄力/嘴尖+25姿态共128检查0失败，最终import/实验12帧0且无脚本错误。地面1.0000005m、水中1.3002455m/跃高.2500877m保持。首轮import exit0但含类型推导错误不算通过，补显式bool后通过；首轮新增suite33中1失败，因根基线放在前续移动前，修正为停稳后快照，再33/33。证书/editor设置写入环境告警保留；本地PowerShell结果收集解析错误已修，不冒称当次已运行游戏。
- 新3稳定Parameter ID：LOOK_YAW_LIMIT_RAD、LOOK_PITCH_LIMIT_RAD、IDLE_JAW_OPEN_RAD；新增F-P06-LOCAL-TRANSITIONS并复用3旧混合ID，全部精确种子PROPOSED/正式UNKNOWN，旧速度/攻击/片段时长不变。参数diff/validate/docs_sync通过，未重跑采集。
- 人工F6 animal_animation_lab：Ctrl低姿起停/松开，J/Shift+J，方向键/O与Space抑制，C/E及双向Bank、X/H/K/R中断和TAB实例。新姿态/过渡WAITING_NEW_VISUAL；抓捕仅interaction_peer fixture，水全SIM；真实水体/完整岸碰撞、GPU/实体设备UNVERIFIED。P06.2实施/自动完成，整体等待新增视觉；当前编号停止，不自动下一项，无Git提交/分支操作。

- 本批补充：重生generation变化时清死亡时钟/残留动作权重与状态名，修复再次死亡沿用旧末姿态时间；新增1回归，最终34新+94回归=128项。

<a id="p06-complete"></a>
## P06整体最终确认通过（2026-11-18）

- 用户明确“将P06标记为通过”：P06整体、P06.1和P06.2均记COMPLETE / USER_CONFIRMED，覆盖全部已交付母体动画树/动作钟与历次修订，含最新低姿态、左右局部受击、Look/Jaw及优先级、潜浮/双向Bank模拟动画、缺片回退和重生后死亡计时修复。
- 此为用户汇总验收，确认前WAITING_NEW_VISUAL及失败记录原样保留。128项自动检查、Godot导入及12帧启动结果沿用原日志logs/agent_workflow/p06_remaining/summary.json；本次没有重跑或新增Agent视觉/GPU/实体硬件/触觉测试，也不把具体数值升为正式批准。
- 实际仅更新docs/TDB_ANIMAL_SYSTEM_PLAN/STATUS.md、TASK_HISTORY.md、docs/AI_HANDOFF.md及PROJECT_KNOWLEDGE/systems/presentation/{DESIGN,IMPLEMENTATION}.md五个文档；定向检查确认任务表/状态/交接一致、交接不超过12行、历史保留和diff格式通过。准确命令/结果见logs/agent_workflow/p06_acceptance/summary.json。
- 当前水态仍SIM、抓捕仅peer接口fixture，豹/蜥完整动作仍按原计划归P09/P10；不将其标为已实现。后续可由用户单独指定P07，本轮仅登记通过后停止，不执行后续编号，无Git提交/推送/分支操作。

<a id="p06-basic-swim"></a>
## P06基础游泳范围收口（2026-11-18）

- 最新用户要求不再制作或启用潜水，仅基础游泳，不再制作水流/流速。本次不重做已确认P06动画，不启动其他编号；原验收及旧失败/潜浮制作历史保留。
- animation_lab仅Ground/SurfaceSwim按钮，移除C/E绑定，能力副本去dive；animation_context忽略旧潜浮意向并拒绝直接Dive请求；skeletal_animation_driver拒绝强制潜浮动作请求。旧素材/Tree及Bank兼容代码保留，Main不改，接口字段兼容，数值/Inspector资源未改。
- 上述三脚本、两项既有动画测试、02_DESIGN A范围增补、STATUS/本历史/AI_HANDOFF及presentation DESIGN/IMPLEMENTATION，共11文件。准确命令/退出码/文件/hash见logs/agent_workflow/p06_basic_swim/summary.json。
- 37项局部/禁潜通过；原40项回归首次1失败（旧测试期待允许Dive），修正为新合同后40项0失败。import/实验12帧均exit0，无脚本错误；证书/编辑器设置写入告警保留。自动测试在5分钟预算内。文档日志生成首次python命令不存在，改用PowerShell完成，无Python源码改动。
- F6 scenes/tests/animal_animation_lab.tscn：Ground/SurfaceSwim按钮、WASD/Shift/Ctrl、方向键/O/J、Space/X/H/K/R与TAB；C/E不得潜浮。新UI/视觉/硬件UNVERIFIED，基础游泳仍SIM，不算P07通过。实施/自动完成，到此停止；无分支/提交/推送或后续编号实施。

<a id="requirements-basic-swim"></a>
## 后续要求去除潜水与流速功能（2026-11-18，纯文档）

- 用户要求将后续要求中的潜水与流速功能描述全部去除。已直接清理可执行正文，不仅依赖范围声明：00_START_HERE的P07目标、02_DESIGN的能力位/Locomotion/动画表/树节点与过渡/Intent/键位/WaterVolume与Motor要求，以及P04动画清单、P07步骤及验收。
- 保留基础水面游泳、涉水、上下岸、支撑与浸没率滞回及原AI水域许可；水阻/侧向阻尼属于动物运动求解，未新增水流或环境流速。世界/表现DESIGN同步当前范围。历史验收、旧源资产及运行代码未改。
- 共9份文档；完整清单、变更前后哈希、定向文本/Markdown检查与退出码见logs/agent_workflow/requirements_basic_swim/summary.json。首次rg路径通配写法不适用，改用目录加glob；首次Set-Content位置参数绑定失败，改显式.NET UTF8写入完成，保留工具错误，不视为验证通过。
- 纯文档无运行数值变更，不启动Godot，不重新生成参数注册表或数值视图；新增视觉/硬件验收不适用，原UNVERIFIED边界保留。P07及其后未实施，不自动执行下一编号。

<a id="p071-water"></a>
## 2026-11-18 P07.1 — PARTIAL：真实水体/浮游完成部分，Bank未验收

- 用户要求执行P07并停止；仅加载合同、STATUS、BASELINE、设计A/B/E/F/G及任务相关源码/参数工具。P05/P06已通过前置；Git ownership以单次safe.directory解决只读查询，不改变全局设置。用户拥有分支管理，未切分支/commit/push；既有未提交改动保留。
- 实际新增显式水平WaterVolume（区域外不认水、底部未知null）、胸腹盆WaterProbe（实际碰撞支撑+浸没率+独立进入/退出滞回）、WaterSettings与派生WaterMotor（唯一根写者、带阻尼竖向弹簧、独立侧阻/转向、全身碰撞），Bank提案器检查坡度/落脚/身体角点/整身空间/路径后才推进。未知深度测试通过，不从材质或区域名推断水。
- 独立water lab复用P05场景/资源但实例副本组装；P05/P06源码、Main、硬件输入协议及AI水域许可不改。三物种有形分段代理可涉水/浮游，水权重/足支撑权重互补，深水不播步行。未完成正式母体真实水面骨动画/足IK连接，豹/蜥正式动作依后续资产阶段，不能把代理当正式表现完成。
- 运行入口F6 scenes/tests/animal_water_lab.tscn：W/S前后A/D转向、TAB实例/物种、R重置、V移除恢复水体。配置唯一Inspector water_settings/layout资源；28新稳定ID/2关联公式，数值PROPOSED/正式UNKNOWN。进入>.55/.15s且无支撑，退出<.35/.20s且有支撑；浮游目标surface+h*(.5-floatFraction)，h=.55、surface=.35、fraction=.65时根平衡y=.2675m。配置与公式细节见唯一注册表，未调原生产值。
- 自动：首轮57项1失败（低顶夹具高度未阻挡）；修正低顶夹具并增加Wade可提案Bank后58项2失败；第二轮Bank修复增加身体角落落脚高度和路径阻挡验证，初次corner类型推导解析失败，显式Vector3修复后仍58项2失败。最终56通过：三物种阻尼平衡/无地面步态/侧向阻尼/权重、单次水边沿、未知深度、水体移除与重置单调ID；浅水支撑、整身墙/低顶不穿、自然坡岸上岸及退水通过。失败：低顶附近可能重复进入Bank，正常坡岸路径没有实际触发BankTransition；不能用自然坡面通行替代Bank验收。两轮Bank修复上限已到，停止本轮，不继续无限调试。
- 最后补stop清Bank中断，只有最终12帧启动验证，分支行为UNVERIFIED；完整水陆套件的56/58证据在该补丁之前，不伪装相同源版本完整通过。最终原合同63/0失败（exit0）、headless import与12帧exit0；初始Array类型边界/解析失败和exit0伴脚本错误均保留，不作为通过。证书读取/编辑器设置写入及退出RID/ObjectDB告警仍存在。
- 参数param_diff28新增/validate28项0错误58告警/impact FULL/docs_sync预览均退出0；保守闭包涉及presentation，但该系统运行数值未改，只定向生成world数值区域及全局INDEX，保留已有用户文字，不重跑采集脚本。完整路径/哈希/精确命令/退出码见logs/agent_workflow/p07/summary.json、commands.log及原始日志；新注册条目标明当前哈希与自动套件之间的验证范围限制。
- 人工视觉/实体硬件/触觉均UNVERIFIED。需编辑器检查中心坡道往返、三物种浅深水、两侧墙岸/低顶、R/V失效与重置。三物种完整连续浅滩无抖动、Bank中途体积失效/超时/中断、实际骨动画/足IK尚未完整覆盖。
- 后续仍属P07.2：修复并实际验证Bank成功与失败恢复、连接母体真实水面骨动画/脚IK、补剩余物种与生命周期验收；本轮不执行，不启动P08。P07整体保留PARTIAL，所有既有历史结论与失败保留。

<a id="p072-water"></a>
## 2026-11-18 P07.2 — COMPLETE（实施及自动验收）

- 用户授权继续修复并完成P07。复现P07.1失败。低顶顶面被错认作坡岸，坡面中心射线未证明整身空间，深池底接触使状态反复变为涉水。统一Motor后采样提交，支撑复用现有浮游比例与吸附余量。Bank改为头顶验证、整身下扫掠和路径检查。稳定触地后回陆地，移除水体在位移前清Bank。陆地提案器和物理体复用同一margin。
- P07独立场景装配P06母体动画与足IK。驱动读取当前水陆态、水面、浸没率与权重，Bank动画追随物理计时。豹、蜥仍用有形代理。Main与生产AI水域许可保持。
- 验收71/71、P01合同63/63、P06基础37/37与动画40/40。上岸成功与三物种坡道真实往返均通过，低顶全程无Bank，墙及动态阻挡未穿越，移除/重置清Bank。首轮整身扫掠后发现上岸与陆地求解margin不一致。修正后追踪到退水时深底支撑误判。一轮5000帧退出无完成标记已排除，完整测试用12000帧上限。蜥回归先以母体远端坐标断言，观察已抵达干燥支撑点，改为检查真实干燥支撑且随后游回深水。远端夹具通行不在该断言证明范围。
- 导入及12帧无脚本错误，证书/编辑器设置写入诊断保留。参数原值未变，28稳定ID及2公式增补证据，validate 0错误/58告警。命令和清单见logs/agent_workflow/p07_2/summary.json与commands.log。F6水陆实验按W/S往返，TAB验三种动物，R/V查重置与水体。视觉、硬件和主关卡UNVERIFIED。P08待另行启动。

<a id="p073-shore"></a>
## 2026-11-18 P07.3 — 按住 W 连续上岸与碰撞校准

- 真正默认出生点、所有实例在场、单次 KEY_W 按下经网关复现。旧母体越岸后在 z≈-4.40 停滞并横向绕行。坡顶台和斜坡接面存在缝和高差。旧上岸用距离直接限速度，在抵达前不必要地逐步减速。修为对接坡顶并以余距除以 dt 后限速。
- 当前母体模型参考包络宽0.735819 m、长2.837085 m。P07躯干、头、尾固定盒的组合宽1.60→0.74m、总长5.00→2.85m，保守近似。正式值仍UNKNOWN，3新ID、平台位置原ID及Bank公式同步。旧模型与动画未缩放，生产及既有场景未改。
- 原断言使用旧盒的阻挡距离，按当前碰撞盒前缘及夹具前缘校正。初次平台重叠形成反向台阶，改为上下坡双向接面对齐。最终73/73，默认真实网关从x=-10持续W越岸至z<-9，实际约4.5m/s。导入和12帧退出0，无脚本错误。证书和编辑器设置诊断见日志。
- F6水陆实验，按住W越岸，再按S退水。Collision按钮叠加头、躯干及尾盒。人工检查脚部、甩尾等极端姿态与网格的贴合。视觉/设备UNVERIFIED，P08待另行启动。

<a id="p074-speed"></a>
## 2026-11-18 P07.4 — 水线前进速度连续性

- 从P07默认母体出生点一次W按下，采每个Bank和衔接陆地tick的实际前进速度。旧固定1m/s接岸，落脚确认几乎静止，最低约0。初次改动仍因上一tick失去接地出现一帧零速度。最终落脚段保持朝向速度，通过下压力、原吸附和实际碰撞验证连续支撑，拒绝/中止保持原逻辑。速度最低2.5158m/s。默认值不改，4个Parameter ID和Bank公式同步证据。74/74、headless导入及12帧启动退出0。环境告警见日志。F6持续W跨水线并S退水，画面/手感/设备UNVERIFIED。

<a id="p075-reverse"></a>
## 2026-11-18 P07.5 — 倒退上下岸状态同步

- 同一路线按S下水，碰撞后探针已测到支撑和水，仍保持Ground 13个tick。背对岸按S虽能走自然坡面，但旧Bank只接收正输入，不进入Bank。现在按意向方向下扫掠，倒退使用尾部尺寸，角色朝向不变。Ground/Wade在碰撞后同步，出入浮游仍按原时长。
- 定向回归从75/77到77/77，倒退入水Ground滞留13→0帧，倒退确实完成Bank。正向接岸最低2.52m/s保持。导入和12帧退出0，参数无调值，更新5ID证据和2公式。F6用W上岸再S退水，深水转身后S倒退进岸。画面、倒退过渡姿态及硬件UNVERIFIED。精确命令见logs/agent_workflow/p07_5/commands.log。

<a id="p07-complete"></a>
## 2026-11-18 P07 — COMPLETE / USER_CONFIRMED

用户要求“标记目前P07完成”。将截至P07.5的最终交付范围登记为用户确认完成。沿用77/77水陆检查及Godot导入、12帧启动证据。旧失败和未验证项保留，本次未新增视觉或硬件实测，未调整参数。P08待另行启动。

<a id="p08-bite"></a>
## 2026-11-18 P08 — 咬合命中与事件桥

- 状态：COMPLETE（实施与自动合同验收），WAITING_VISUAL；没有硬件输出/视觉实测，不将headless当作人工通过。P06/P07前置沿用已有结论，没有执行P09或其他编号。
- 实际变更：真实combat_resolver新增默认空候选入口；新增bite_settings/资源、mouth_sweep、bite_adapter、bite_event_bridge、bite_target、bite_lab/场景、animal_bite_test及UID；同步注册表/公式/生成数值视图、encounters设计/接口、DECISIONS、STATUS、AI_HANDOFF。本轮完整清单见logs/agent_workflow/p08/summary.json。
- F6入口scenes/tests/animal_bite_lab.tscn，WASD接近，Space立即短咬，Shift+Space冻结强档，TAB换母体，R重置。Inspector为CombatAdapter.settings→p08_bite_settings.tres；5新ID/F-P08-BITE，旧9参数默认/批准状态保持。新增为PROPOSED，正式UNKNOWN；逻辑嘴代理真实口腔贴合UNVERIFIED。
- Resolver唯一结算，沿原windup impact；Area显式查询、初始重叠/旋转子采样/平移cast、自体全RID排除、未知Area拒绝、World射线始终检查。先收集再按路径/稳定actor ID排序，多hurtbox/单口单目标；提交前销毁安全拒绝。generation桥内校验，旧attack_id跨实验桥及重置单调；busy拒绝不改在途ID，动画与权威ID对齐。强弱触发帧冻结，方法轨道不结算。
- 自动：首轮38/38，扩展真实骨动画链49/49，最终51/51，原Combat25/25；覆盖P08列出的11类接触/重放验收与结果/主要反馈各一次，另含旋转、未注册Area、跨桥旧ID、busy和实际骨颌触发帧/同钟/重置。Godot4.7.2导入exit0，修复后的实验12帧exit0无脚本错误；测试中实际场景也成功运行并触发咬击。
- 失败保留：首次WeakRef的Variant推断使依赖脚本编译失败；补显式类型后通过。初测未挂树的测试状态泄漏已修复，最终51无泄漏。参数工具首轮ExecutionPolicy拒绝后改用进程级Bypass；注册脚本对旧缩进边界解析失败及formula_ids遗漏导致5错误，定向修正，最终validate零错误/11设计或静态提取告警。未改全局策略；环境证书/编辑器设置告警及首轮user日志失败保留。具体命令、退出码、日志见logs/agent_workflow/p08/commands.log。
- 旧Main场景/生产默认/资产/分支保持，未调用Blender、未commit/push。仅模拟GameLoop/噪声/Feedback确认计数，无硬件或生产生命结果。连续窗口非首版范围；抓捕P11、生产迁移P14仍未实施。
- 人工：F6核Space触发即闭颌、贴靶major仅+1，远离后挥空只计次要反馈，R/TAB不重放旧结果；核代理与真实嘴的贴合。画面/移动体感/硬件UNVERIFIED。无实施阻碍；下一P09待单独授权，到此停止。

<a id="p081-unified"></a>
## 2026-11-18 P08.1 — 按用户更正统一P06攻击

- 用户明确要求：所有攻击动作使用P06更新动作，不分强弱。仅修订当前P08实验连接，不借此自动执行P09/P14生产迁移。
- 已移除P08对bite_snap的元数据重写和Shift选档；Space按介质请求原P06 charge_lunge/surface_charge_lunge，保持原动画/根轨迹。Adapter从唯一P06资源读取三阶段（旧实验.15/.18/.45→P06现有.3/.2/.6），一次impact对应active_start。所有传入grade统一normal，以现有strong_strength=1作为唯一强度来源，旧字段名仅内部兼容；不改旧生产weak/strong调用或默认数值。
- 重新接回Motor后，首次54项出现3失败：动画clock/state ID已映射而motion.identity未映射，Motor按stale_action取消。修复motion身份同步；实验靶高度按既有地面顶面+角色半高+嘴偏移推导，以匹配动作重力落地后的嘴位。该失败与日志保留，未删除/覆盖原P08结论。
- 最终55/55，旧Combat25/25；保留有效/远距/背向/隔墙/初始重叠/快速/旋转/多hurtbox/销毁/低帧/重复ID/重置等合同，新增原强弱请求归一、P06地面完整位移、水面跃起选择、阶段同源、motion身份与取消检查。导入及12帧启动exit0，原环境证书/编辑器设置告警保留；最初repo_changed逗号ID调用错误退出2，改分别查询后成功，未当作无变化。
- 实际代码4文件：bite_lab、bite_adapter、combat_resolver、animal_bite_test；同步DECISIONS/本计划A/STATUS/AI_HANDOFF/累计记录，encounters/world/presentation设计及encounters接口，注册表/公式/受影响数值视图。没有新参数或依赖，原嘴部5数值/P06资源/生产默认保持，新增消费与公式/历史证据不冒充数值批准。完整清单与命令见logs/agent_workflow/p08_1/summary.json及commands.log。
- 入口F6 scenes/tests/animal_bite_lab.tscn；Space陆地攻击，SurfaceSwim按钮后Space水面攻击，Shift不改变档位，WASD/TAB/R沿用。人工核与P06动作/位移一致、受阻取消、接触反馈仅一次。画面/真实嘴部贴合/实体设备UNVERIFIED。
- 当前P08.1实施与自动验收完成，WAITING_VISUAL；没有实施阻碍。原P08短咬/强弱冻结说明为历史，被本增量替代。到此停止，不自动进入P09。

<a id="p082-forgiving"></a>
## 2026-11-18 P08.2 — 全动作运动嘴域与角度容差

- 用户要求：加大命中时间与范围，整个动作和运动覆盖嘴域均判定，允许一定角度、不要求严格碰嘴。当前P08实验实现该意图，不自动迁移生产Main或执行P09。
- Resolver新增默认关闭的contact_window_seconds，由实验适配器从唯一P06 duration读取；0到动作结束逐tick查询，首个合法目标立即一次hit，未中到结束才一次miss。原生产单impact路径保持，取消/重置立即关闭查询，旧单调ID、统一normal档位和每口一个目标/结果/主要反馈保持。
- 嘴域半径0.16→0.6m；辅助前方2.4m/总角120°（左右各60°），嘴高容差±0.6m，按注册且启用的受击Area中心判定，不要求与嘴重叠。World沿真实目标方向、扫掠嘴路径和嘴到目标验证，仍受Resolver原最终距离限制。原靶半径0.16m独立成target_radius_m保留，避免扩大攻击时偷偷扩大靶体。3新稳定ID，1旧调值；意图已由用户要求，具体数值仍PROPOSED/正式UNKNOWN。
- Motor仅只读导出实际碰撞求解的action_path/tick；reset清缓存，Adapter只消费同tick路径。低帧跃起扫中间弧线各段，不把首尾直线当全路径；P06动作/位移资源、根写者、生产默认不变。
- 自动：初轮79项78通过/1失败，为测试未扣除前一次水面初始命中的累计计数；更正为本次前后增量，并新增“弧线外首尾直线无候选”断言。新断言初次Variant推断解析失败，显式Array后80/80；最后补辅助扇区实际目标方向隔墙测试，82/82。旧Combat25/25，headless导入与12帧startup退出0，无最终脚本错误。环境证书、编辑器设置/旧dummy material告警保留。所有失败和命令在logs/agent_workflow/p08_2/，未覆盖历史。
- 参数8项validate零错误/17设计或静态提取告警。首次同步公式时旧记录正则误把最后history对象边界当顶层结束，参数部分成功而公式部分exit1；仅修复公式尾部定位后成功，未重跑参数追加或制造重复ID。旧公式历史保留；注册表更新默认/当前实现/来源哈希/范围与消费证据，正式数值批准不冒充确认。仅生成encounters/world受影响数值视图。
- 实际代码7文件：bite_settings、mouth_sweep、bite_adapter、combat_resolver、animal_motor、bite_lab、animal_bite_test；同步DECISIONS/设计A/STATUS/累计历史/AI_HANDOFF、encounters设计/接口、world设计/路径接口、presentation设计、数值注册表/公式/视图。完整清单与准确命令/退出码见logs/agent_workflow/p08_2/summary.json及commands.log。
- 可运行入口F6 scenes/tests/animal_bite_lab.tscn，Space陆地攻击，SurfaceSwim后Space水面攻击，WASD/TAB/R沿用。Inspector CombatAdapter.settings调嘴域/辅助距离/总角/高度（高度复用mouth_radius_m）。人工核侧前方不贴嘴也可命中，动作早中晚检测、遮挡和反馈只一次。视觉/范围观感/手感/真实硬件UNVERIFIED；代理不是逐骨精准碰撞。
- 当前实施/自动验收完成，WAITING_VISUAL，无实施阻碍。P08与P08.1旧单impact结论保留为历史，由本增量替代。停止，不自动执行下一编号。

<a id="p083-narrow"></a>
## 2026-11-18 P08.3 — 前方与侧方略收窄

- 用户要求“略微减少前方与侧方的判定”。仅调同一bite_settings资源的3个现有默认：assist_range_m 2.4→2.2m、assist_arc_degrees 120→110°（左右各55°）、mouth_radius_m 0.6→0.55m，均约缩8.3%；复用半径的嘴高容差同步±0.55m。全P06动作窗口、实际运动嘴域、遮挡、统一档位、单口一次结果/反馈、原靶尺寸不变，不改生产Main。
- 3稳定ID沿用，无新参数、依赖或接口。缩窄意图由用户要求，具体数值仍PROPOSED、正式UNKNOWN；历史旧值保留。注册表更新默认/当前值/来源哈希/历史，F-P08-BITE更新案例并保留旧表达式/案例；只生成encounters数值区域。
- 实现bite_settings.gd；测试只将原55°边界合法点换为50°区内点（同时覆盖目标方向隔墙），未添加低影响镜像测试。82/82定向exit0，headless import/12帧exit0，参数8项validate0错误/17告警。无自动失败；环境证书/编辑器设置告警保留。未重跑无行为变化的生产Combat或全局回归。
- 同步encounters DESIGN/IMPLEMENTATION、STATUS、AI_HANDOFF、历史列表与参数/公式/生成视图。完整文件、准确命令及退出码见logs/agent_workflow/p08_3/summary.json和commands.log。F6 scenes/tests/animal_bite_lab.tscn，人工检查前距/侧向略收窄及水面/全动作仍能命中。视觉/手感/硬件UNVERIFIED。
- 当前实施/自动验收完成，WAITING_VISUAL；不自动执行P09，停止。前序P08/.1/.2结论及失败均保留。

<a id="p084-rear"></a>
## 2026-11-18 P08.4 — 继续收紧前、侧、后方

- 用户要求继续减小前方/侧方/后方判定。前距2.2→1.9m、总角110→90°（左右各45°）、嘴域半径0.55→0.4m，高度容差同步±0.4m。全动作、已实际经过的运动路径、World遮挡、单目标/结果/反馈、P06动作与统一档位不变。
- 定向源码核对发现，前方辅助扇区从根起算，仅缩球仍保留嘴后较长区域。因此新增mouth_rear_tolerance_m=.25m稳定ID，扇区/球域都要求目标Area中心沿水平前向的投影不超过采样嘴后.25m；球形重叠不能绕过后缘约束。目标中心位于嘴后.125m仍允许，嘴后.4m即使球域重叠也拒绝。原目标尺寸保持，不修改Main或实际运动。
- 自动86/86，headless import/12帧exit0，无自动失败；旧完整接触/重置/低帧等回归保留，补两项嘴后边界。合法辅助点50°/2m→40°/1.7m，角外点仍75°但距离也改1.7m以单独核角度；水面弧线测试靶高按嘴半径+靶半径+半个轨迹峰值推导，保留弧线中而首尾直线不中的证据，未削弱实际命中规则。9参数validate0错误/19设计或静态提取告警；环境证书/编辑器设置告警保留。
- 新后缘意图由用户缩后方要求落实；精确新值仍PROPOSED、正式UNKNOWN。注册表保留原值及历史，更新3旧ID与1新ID、来源哈希/默认/覆盖/验证；F-P08-BITE补后缘投影约束和新计算案例，旧公式历史保留。只生成encounters视图与ID索引。无依赖、资产、分支、commit或生产迁移。
- 实际代码bite_settings/mouth_sweep/animal_bite_test；修改前在DECISIONS记最短局部规则变更，同步encounters设计/接口、STATUS、AI_HANDOFF及本历史；注册表/公式/视图。完整清单、准确命令和退出码见logs/agent_workflow/p08_4/summary.json、commands.log。
- F6 scenes/tests/animal_bite_lab.tscn，Space/SurfaceSwim/WASD/TAB/R沿用；人工核前侧更紧、嘴后只有少量容差，动作中后段/运动路径仍有效。画面/范围手感/硬件UNVERIFIED。实施与自动验收完成，WAITING_VISUAL；停止，不执行P09。

<a id="p08-complete"></a>
## 2026-11-18 P08 — 用户完成确认与后续动画同步要求

- 用户明确指令“记录P08完成并要求后续的攻击动作与其他动作动画也能够及时更新”。P08现记COMPLETE / USER_CONFIRMED，覆盖P08及P08.1–P08.4最终交付，当前实现为P08.4。沿用86/86定向、import/12帧exit0与9参数校验零错误证据，没有重跑游戏或新增画面/硬件测量，也不据此审批具体数值。旧WAITING_VISUAL、失败与设备UNVERIFIED均按当时证据保留，不覆盖或删除历史。
- 在01_AGENT_CONTRACT第14条登记后续硬性同步规则：攻击和其他动作的动画更新，须在同一任务内同步当前边界全部已接入消费者（预览、实验和实际执行入口、资源/AnimationSet/Tree、AttackProfile及相关时钟/位移/命中/取消/过渡/反馈），以最新已选用动画及配套元数据验证；不允许只换预览或回接旧片段/复制旧时序。攻击沿用P06更新动作及统一档位，其他动作同样更新。
- 当前任务边界、人控Main与P14迁移限制保持；无法在本任务接入的路径必须明确列出待同步入口与所属任务，不以新规则擅自扩范围。后续每次定向验证并更新STATUS/交接，不把资源文件存在当作执行链已更新。
- 实际5文档：01_AGENT_CONTRACT、STATUS、TASK_HISTORY、AI_HANDOFF、presentation/IMPLEMENTATION。纯文档定向核对新增条款、完成状态、锚点/引用、历史保留及行数；准确命令/退出码见logs/agent_workflow/p08_complete/commands.log和summary.json。无源码/参数/依赖/场景变化，无新硬件能力声明、无Git操作。
- 本次确认已记录，P09仍NOT_STARTED，未执行下一编号；到此停止。

<a id="p091-native"></a>
## 2026-11-18 P09.1 原rig保留、导出诊断与预览（P09 PARTIAL）

- 用户授权执行P09，读取01合同/STATUS/BASELINE、02设计A/B/C/D/E/F/H/I及目标共享Motor/动画加载器/现有Jaguar接口。按FULL范围，未扫描整库。AGENTS规定用户管理分支，未按低优先合同自动建分支。
- 实际完成：Blender MCP导入已选豹，保留301骨、4网格/材质和原始绑定补偿，复用P02 mapfit父变换；独立v2诊断GLB、38语义骨/9被动插槽RigMap、report和单场景制作blend。原GLB哈希不变。源权重14958顶点，无未加权/>4影响，误差≤1.24e-7；原3Spine+Chest/3Neck/11Tail不为凑表强制重绑。
- 可运行入口：F6 `scenes/tests/jaguar_rig_preview.tscn`；SPACE参考/张口/转颈/前后抬肢/弯尾共11姿态，R参考，1/2/3正侧俯，白杆1m。Inspector camera_span_m仅影响取景。诊断时间轴按report同一pose/time_s采样，绝不映射为27个游戏动作；当前没有更换任何已选游戏动画，因此P06/P07/P08消费者不改。
- 自动：v2导出1scene/1skin/301joint/4mesh/1诊断clip；Godot import exit0、首次3437/3437写map，追加已保存map读取验证后3439/3439、预览12帧exit0；Blender Python compile和GLB重导入14958顶点/301骨/有限包络通过。准确命令/退出码在commands.log；MCP为进程内执行，无伪造进程exit0。
- 失败保留：首次连接不可用，用户开启MCP后恢复；首版Tail16前缀歧义改为精确数字后缀；v1错误包含3scene/2skin/9mesh（原场景），拒收并归档ignored日志，v2指定use_active_scene。导入日志中的4个Unable to find node来自被拒v1归档而非v2，随后该日志目录加.gdignore。系统证书及编辑器设置写入告警保留。
- 未通过/限制：45°张口颌喉皮肤需要视觉修核；舌网格不随单独转颌移动，生产bite需要联动姿态；嘴参考由JawEnd/Nose标记估算，脚参考仍原骨pivot，足底/最终插槽未批准。已查看Blender三视图及代表极限截图，不把这些静态观察当Godot视觉、步态/碰撞或硬件验收；均UNVERIFIED。
- 未完成的P09验收：27个D表完整动作及各自时长/脚相位/事件/取消元数据，潜行与跑步差异，共享AnimationDriver/Tree/AttackProfile/动作钟/Motor位移/命中/反馈同步，真实JaguarMotionAdapter消费AI意向/到达/受阻，扑击起跳/途中碰撞/落点/落空恢复/接触一次，原确认/搜索/潜行伤害回归。Encounter/Perception/Territory/Search/StealthHealth源码和路线/阈值/禁水许可不改。
- 拆批：先继续P09.1颌/舌/足底和插槽修核；P09.2完整动作并同步全部消费者；P09.3共享Motor/AI与扑击验收。生产Main替换仍P14。当前无缺资产或连接阻碍，尚余上述实现及验收工作，P09/P09.1保持PARTIAL；不能凭定向导出成功升COMPLETE。
- 文件清单/原hash/测试/截图：`logs/agent_workflow/p09_1/summary.json`、`commands.log`、`blender_checks.json`、`roundtrip.json`、`mesh_pose_checks.json`。原始作者/许可/片段全名附report；无下载/新依赖/正式数值批准，无游戏参数变更；同步STATUS/AI_HANDOFF/ASSET_MANIFEST及presentation设计/接口。到此停止，不执行P10，无commit/push/merge/分支操作。

<a id="p09-continue"></a>
## 2026-11-18 P09续批：原rig修正、完整动作候选与扑击/AI实验

- 用户明确“继续P09”，仅执行该编号；沿用先前未提交文件，保留原GLB/v2/用户Main/分支。读取合同/当前P09/STATUS/交接和已指定章节，源码仅共享动画/Motor与Jaguar目标接口。MCP一直可用；没有CLI启动Blender、下载或付费/新依赖。
- P09.1：新v3将有效参考姿态烘焙rest，网格局部误差1.89e-7；保留301骨与原材质/4网格/14958顶点，三条舌根改颌子级、150个后喉顶点交回已有主权重；不重新造骨或改变顶点/UV。眼在45°颌检查中位移0，舌约.099m。足底来自远端权重最低5%顶点，嘴来自牙齿包络。3443检查通过；口部/肩胯视觉未批准，9被动插槽仍非活动受击区。
- P09.2：27个D表目标+完整pounce共28候选。AnimationSet.native_clips为制作/运行单源，39别名仅映射，不另抄默认值；Loader实例解析显式路径，Graph/LocalPose按RigMap解析原骨名。走/快走v2、跑v3、潜行v2，其余v1；最初run/trot/walk足目标残差约.047/.037/.011，首轮缩短步幅/参考速度后run仍.023；第二轮降低run重心/起伏后近零，当前全选中候选最大trot约.000766骨架单位。所有旧候选、参数历史及失败保留，不再自动修第三轮。
- P09.3实验：`jaguar_animation_lab.tscn`实际使用共享Motor/AnimationDriver/Tree和豹profile副本；不改变P01逻辑尺寸。P07水陆场两豹同步新模型/骨动画，游泳仍无潜水/水流；P06/P08母体不换资源。起跳/航迹/落点多点支撑预检、Profile锁向位移、运行中碰撞取消；显式高度所有权不把蓄力误报腾空。Space自动完整pounce，不分强弱；全动作嘴域/单目标/一次结果仍由原resolver结算，语义桥无硬件输出。
- `JaguarMotionAdapter.bind(real,proxy,routes,nest,allowed)`只提交AI意向，反馈实际到达/受阻，reset使旧路径无效。绑定真实路线必须提供原Territory.allowed，缺许可拒绝；调用原路径权限且要求当前直段，不拿可绕行当直走许可。Routine仅加可选真实进展接口，默认原行为。当前实验消费真实Routine._travel请求，完整Encounter新角色组合尚未接入/验收；不假报生产Main迁移。原Perception/Territory/Search/StealthHealth规则保留。
- 自动：最终3443/3443骨架、788/788动作/扑击/AI；鳄40/40+29/29，原豹Perception43/Search27/Stealth41，水陆77均通过。import exit0；jaguar_animation_lab/animal_water_lab两个12帧exit0；4Python源Blender compile通过（MCP进程内，无伪造进程退出码）。测试为受控fixture，不是完整地图遍历、画面或硬件验收。
- 失败/日志边界：首轮新动作测试780中死亡定格1失败，取样时没有给状态过渡正常物理tick；修正场景验证步骤后通过，原日志不覆盖。Blender四片导出成功后工具返回list被拒，改dict并核对已有输出，未重复覆盖资源。参数工具一次逗号数组被当单ID失败exit2，改Query P09后4项校验0错误/9静态或批准告警。引擎证书、P07退出RID/资源占用告警保留；不修无关环境/生命周期。旧J09 evidence被测试重写时，已保留原来源hash/历史验证并追加本次回归字段。
- 参数：新增P09动画元数据/rig几何/扑击Profile/嘴偏移4稳定ID、F-P09-JAGUAR-MOTION公式。Profile .25+.4+.45=1.1s，前移2m/弧高.6m；嘴y=.388516426-.7/2=.038516426m。仅实验提案，正式UNKNOWN，不把修正批准为设计；旧生产参数/路线/禁水不改。docs_sync闭包提示7系统，实际只对数值变化的presentation/world/encounters调用render_designs，其余视图不机械重写。
- 人工步骤：F6新豹动作场，WASD/Shift/Ctrl/Space测试步态/扑击，TAB/Enter逐片，H/K/R测试中断/死亡/重置，V仅SIM泳，N真实Routine平地请求；再F6水陆场TAB到豹核涉水/游泳/上岸。检查全部循环接缝、肩胛/跗关节、颌舌、足滑和扑击范围；这些视觉、AI观感、完整地图/硬件均UNVERIFIED。
- **状态仍PARTIAL/WAITING_VISUAL**：现有独立实验实现与定向自动检查已交付；P09后续需完整Encounter/Perception/Territory/Search/StealthHealth新Motor组合受控验收与受击区域映射，不把旧接口回归冒充组合验收；地形IK属P12，生产替换P14。保留所有剩余步骤，不执行P10。详细文件、准确命令、哈希、参数/图像/初次失败见logs/agent_workflow/p09_continue/summary.json与commands.log。

<a id="p09-encounter"></a>
## 2026-11-18 P09.3 真实关卡独立组合验收

- 新入口实例化原关卡，关闭其物理调度。原豹决策代理驱动共享Motor实体，沿用Territory许可、Encounter/Perception/Search/StealthHealth及原攻击接收接口。颈/胸/髋Area挂原骨映射，以既有实验身体尺寸派生包围盒。面积贴合待验，旧潜行结算仍用原接收器。
- 关卡入口当前保留原豹AI攻击时序。新扑击有独立入口和验收，尚未替换关卡AI攻击。F6关卡实验观察确认与搜索，WASD/Space/R操作母体。F6动作实验复核潜行/跑及Space扑击。
- 组合17、动作788、Godot导入和12帧启动通过。首次与第一次调整的出生锚点视线受遮挡，改用净空验证真射线和一次失视请求。潜行命中、反应、冻结线索及重置仍在真实地图验证。历史日志保留，证书及退出对象告警仍可见。全地图巡逻、Godot人工画面及硬件UNVERIFIED。
- 命令和文件见 logs/agent_workflow/p09_encounter。原Main未编辑，到此停止。

<a id="p09-opening-walk"></a>
## 2026-11-18 P09.3 开场步行补测

- 复现原F出生姿态遭复合碰撞阻断，路径清空。坡地中心射线高度与实体支撑高度不同，旧路点判定也会造成停滞。仅实验场改用现有F观察点和嗅探点。适配器以水平进展确认路点，复用身体半径与路径到达容差，Motor继续检查路权和实际碰撞。
- F6关卡实验，开场等待约数秒看TRAVEL、实速和SCENT_CHECK。R重播。探针记录约0.99m实际平面位移且到达，20项组合和788项动作通过。导入及12帧exit0。后续较长巡逻曾收到route_not_permitted，视觉和完整巡逻UNVERIFIED。
- 代码、验证、命令与失败日志见 logs/agent_workflow/p09_move。原生产场景和路线未编辑，继续任务限于P09。
<a id="p09-water-gait"></a>
## 2026-11-18 P09.3 水面下沉、步态与岸边受阻补修

- 真地图关卡实验原来只装陆地Motor，贴图水面不提供支撑。按原水面PlaneMesh范围和变换绑定AnimalWaterVolume，复用P07水陆Motor和Probe。豹的1.4m/s上限由现有泳片参考推导，P07默认2.6m/s不改。确认落水数秒后实测根约-.2401m，目标由水面-.135m及原浮游比计算。
- 旧球体寻路不再否决已由原AI规划的每一小步。保留Territory与巢穴排除，步前检查中点及终点的原地图许可，Motor负责实体碰撞。陆地反馈只计算水平进度，垂直跌落不算到达。F到E原路线受控测试跨过先前受阻岸边并进入水道，20秒探针水平约9.34m，未验完整巡逻。
- 步态以实际速度在走、快走、跑元数据参考速度间混合，周期按实际纵向速度除以混合步幅。侧滑不会误选倒走，涉水用原wade。校验模型头部与Motor前向一致，脚底贴合和全部岸线视觉仍UNVERIFIED。
- Godot导入、12帧、25关卡、797豹动作、77水陆和40共享鳄动画通过。初次脚本变量错误日志保留，已修复。环境证书及RID退出告警保留。参数源和公式证据已同步，正式批准未变。
- F6关卡实验，R重置，开场走到SCENT_CHECK后按T，观察TRAVEL、速度和SurfaceSwim。文件与命令详见logs/agent_workflow/p09_terrain。无生产地图编辑或新编号。
<a id="p09-swim-chase"></a>
## 2026-11-18 P09.3 浮游追逐及划水补修

- 真地图复现：可见母体时持续CHASE/unreachable_mother，豹根X保持24。投影到原导航表面后同一路径direct_clear。P09适配只在SurfaceSwim/BankTransition给Encounter规划投影端点。可见性、攻击距离和Motor保持实际姿态，领地许可保留，旧生产入口不走该适配。
- Blender MCP烘焙v2直游、左转、右转和静浮，沿用原301骨。去掉泳片中的支撑脚时段，推水和回收分深浅弧，左右前肢交替，后肢错相位，转弯内外划幅不同。共29个原生片。关卡实验、动作实验、P07共享同一映射。旧GLB留存，视觉仍UNVERIFIED。
- 27关卡含水中CHASE位移、830豹动画、77水陆、32旧Encounter、导入和三个入口12帧通过。Blender语法通过，四片制作端足目标误差低于1e-7骨架单位。参数校验0错误，3条提案/静态解释告警。详见logs/agent_workflow/p09_swim_chase。F6关卡R后等SCENT_CHECK再按T入水，WASD移动母体到豹视野验证CHASE。独立动作场V切游泳展示。完整水道和观感待人工。
<a id="p09-size-bite"></a>
## 2026-11-18 P09.3 关卡尺寸匹配与AI咬击显示

- 按用户指定关卡母鳄大小，采用可见头尾长度匹配。母鳄当前7.189309m，豹原1.416527m，展示统一倍率5.075306。保持脚底和水线基准。既有碰撞、领地与命中判定尺寸保留，巨大模型经过岸线时可能出现可见接触与逻辑边界差异，画面待验。
- 原Encounter攻击以前只改变Resolver与语义状态。现在关卡动画层以其时钟采样v1原咬击，前摇与恢复两段映射，实际结算帧对应close。上半身遮罩保留游泳四肢。中断和重置清理显示，逻辑仍只结算一次。
- 35关卡含长度、碰撞、真实水中开闭颌、一次命中与重置；830豹、77水陆、40共享动画、导入与12帧通过。初次类型推断失败留档并修正，场景关闭仍有既有证书/RID告警。参数0错误、各3告警，视觉与硬件UNVERIFIED。
- F6豹关卡，确认母鳄与豹头尾展示等长。WASD移动母体到豹正前近距，观察ATTACK_WINDUP的张口、命中闭颌和恢复。水中可先用T走E路线。原Main及生产入口保持，日志p09_size_bite。
<a id="p09-half-head"></a>
## 2026-11-18 P09.3 豹减半与泳姿抬头

- 将用户“原来的一般”按上下文释为“一半”。关卡展示取母鳄可见长的0.5，豹头尾约7.189309→3.594655m，倍率5.075306→2.537653。模型同比例，碰撞、脚底、基础视觉水线及原结算保持。
- Blender MCP用同一+0.38 rad颈根俯仰更新直游、左右游转及静浮四个v3片，所有当前共享AnimationSet入口同步。咬击遮罩保留该颈根，陆地及涉水片不改。旧v2保留。静浮口部挂点实测水面上0.082445m，实地图水中一次咬合仍高于水面。
- 37关卡、830动画、77水陆、导入及三个实验12帧通过，Blender语法通过。初次P07使用2400帧上限导致未到测试结果，移除帧限后77项通过。既有环境告警保留。三个参数校验共0错误，画面/硬件UNVERIFIED。
- F6关卡实验比较缩小尺寸。等SCENT_CHECK后按T观察游泳水线和头部，母体靠近可检查水中咬击。STATUS、清单、知识库及参数公式已更新，日志p09_half_head。停止于P09。
<a id="p09-gait-charge"></a>
## 2026-11-18 P09.3 脚步衔接、转向与蓄力咬击

- Blender MCP重烘起步、停步、原地左右转与咬击，新增行进左右转。当前31原生片、七份新输出，报告/哈希齐备。旧输出保留。脚目标误差各低于1e-7骨架单位，代表蓄力和前探截图已保存，Godot完整循环视觉待验。
- 走路混合权重渐变，脚步由显示倍率后的步幅推导。起步完整收尾接到步态相位零。原地转和急转迈步各有状态，按Motor实际转角推进相位，地面推进仍由Motor负责。P12地形足IK不在此批。
- 咬击v2为1秒源片，.50s后移蓄力峰，.68s前探闭颌。实际地面AI整身使用该片并按原命中时钟重映射，水中保留原浮游腿和抬颈。原范围、物理根位移、冷却、命中次数及独立扑击不变。蓄力角/位移仅动画提案，不新增正式数值批准。
- 903豹动作含原地左转/行进右转、真实骨位下沉和前探；37关卡含水中咬击，40共享动画和77水陆通过。导入与三个实验12帧通过。首次解析corner_speed缺明确类型和测试取错元数据别名均已修正，失败日志保留。三参数校验0错误，每项3告警。旧环境告警保留。
- F6动作场用WASD观察起停与转弯，TAB选bite后Enter预览；关卡场让母体接近豹正前方观察实际蓄力咬击。视觉/硬件UNVERIFIED。无Main或后续编号。文件与日志p09_gait_charge。


<a id="p09-patrol-water-bite"></a>
## 2026-11-18 P09.3 浮游巡逻与扑咬

- 同一实地图浮游夹具复现观察结束后选点为空，测试38项中1项失败。将原浮游端点投影接到实验Territory入口，覆盖选区、活动锚点、追逐与搜索；原路线和禁区继续约束规划及Motor。修后同位姿选C并恢复位移。
- Blender MCP新增V1浮游扑咬，当前32个片。胸肩蓄力、前爪扫水和闭颌叠在原浮游基础层上，颈根抬头、后腿和尾巴延续泳姿。实测加载到闭颌时胸前探0.559m、左前爪0.358m，嘴仍在水面上。用原Resolver结算一次，根位移、伤害区间及独立陆地扑击采用原设置。
- Godot导入、三个实验12帧及40关卡、909动作、77水陆、52原巡逻、32旧遭遇通过。Blender Python解析通过；参数校验0错误、5项设计/静态分析提示。Godot完整视觉、全地图巡逻及硬件UNVERIFIED。F6关卡等SCENT_CHECK后按T，待浮游观察结束再靠近诱发扑咬。也可在动作场TAB选swim_bite再ENTER查看。日志 `logs/agent_workflow/p09_patrol_water_bite`。停止于P09，生产接入归P14。


<a id="p09-complete"></a>
## 2026-11-18 P09 — COMPLETE / USER_CONFIRMED

- 用户明确要求“将P09标记为通过”。P09 与已交付的 P09.1–P09.3 记为通过，覆盖豹骨架、动作、独立扑击、实验关卡 AI 以及最后的浮游巡逻和扑咬。
- 自动验证沿用既有记录。逐项画面、全地图巡逻和硬件没有新增实测证据。生产接入仍归 P14，P10 待单独授权。

<a id="p10-tegu"></a>
## 2026-11-18 P10 — 独立技术实现及定向验收

- 原 95 骨和蒙皮保留。骨位采样确认 idle 是呼吸循环、WALK_002 为交替步态、ATAC 为带骨盆前移且首尾不一致的攻击表演。前两者作为动作样本，三片原文件及 SHA256 不变。26 个规格包括静息呼吸、警戒冻结、走跑起停和转身、颌舌、短扑、挣扎、双侧受伤、死亡、涉水、直游/转向/静浮、上下岸。六节尾链加原末端，舌分叉观感由原网格决定，待人工核验。
- 主要文件 `tegu_clip_builder.gd`、`tegu_p10_v1.tres`、`tegu_p10.rig.tres`、`tegu_ai_port.gd`、`tegu_lab.tscn`。实际完整变更及准确命令见 `logs/agent_workflow/p10/`。P07 水陆实验同步使用该动画集，原始资产预览用于比对，生产 Main 迁移归 P14。
- 《原 Enemy》保持决策、警报、压力、准备和退出条件。实验代理从实体读 X/Z 和朝向，仅提交意向；计划高度仍采用原导航约定。原有水域许可继续由原路线决定。短扑由共享 Motor/Resolver 同步单档动作和整身体积，旧幼体语义无 HP；反馈只在实验桥统计。资源实例仅保存静态配置，独立时钟、碰撞、生命周期和去重在运行实例。
- P10 125/125，旧入口 35/35，P07 77/77，P08 86/86，P09 动画 909/909，参数 4 项 0 错误/9 提示，导入及两个入口 12 帧退出 0。旧遇敌 31/32，唯一失败为测试期待 0.000955 而 HEAD 场景值 0.002。初次类型解析、原地图无水体下坠、反馈桥世代未绑定的失败均留档。系统证书及退出 RID/ObjectDB 告警留档。
- 待 P10.1 人工验证三实例动作接续、脚底与地形贴合、颌舌与尾端变形、上下岸和出口画面，补完整实图换入口至退出记录。硬件 UNVERIFIED。F6 `scenes/tests/tegu_lab.tscn`，TAB/C/Enter 预览，N/U/K/R 测 AI，Space 测独立靶。生产只归 P14，此轮停止于 P10。

<a id="p101-tegu-surface"></a>
## 2026-11-18 P10.1 — 蜥蜴水线与转向衔接

- 以 `tegu_p10_v1.tres` 的 `gait_metadata.surface_reveal_m` 为唯一高度入口，抬升 0→0.10 m 随原水探针权重渐入渐出。浮力、碰撞和 AI 水域许可沿用原实现。四个表面片段沿用泳相，分节颈俯仰及颈头互相补偿，颈部向弯内转、外侧脚加大划水，回正及换侧按单权重过渡。P10 地图与 P07 水陆共用。
- 134 项针对性检查通过。地图水面嘴尖静浮高出约 12.2 cm，直游、换向和回正序列最低 10.4 cm，60 Hz 下头部局部位移单帧最大约 1.5 cm。覆盖真实水体移除后的渐退和重置复位。首轮测附件时未能同步取得骨位，后续改为同 tick 强制更新骨姿后采样。Godot 画面与硬件仍 UNVERIFIED。完整记录见 `logs/agent_workflow/p10_1_water/`。
- F6 `scenes/tests/animal_water_lab.tscn` 后 TAB 切蜥，浮起后松键、按 W、交替按 A/D，再走向浅水，观察水线、嘴角、颈尾和脚。P10 完整实图路线及人工形变仍待验，生产归 P14。

<a id="p102-tegu-map"></a>
## 2026-11-18 P10.2 — 水面遭遇收口

- 用户停止继续制作蜥蜴上下岸、岸行等功能，原有岸陆入口留作兼容。浮游沿原路线前视相近采样点，保留 Motor 扫掠、旧路线许可和终点精度。旧离群路线补测在 4300 帧仍处于途中；新实测从 D 经 G 完整游到巢边，累计 69.06 m，经过原警戒再短扑。
- 真实地图实验中，用已接受的阻挡记忆验证 G→C 改选，用已接受的有效阻挡证据触发原撤离决策。实际沿原路径退出至 E，水平误差约 3.4 cm，满足既有 4 cm 精度与区外停留，旧结果收到退出一次。带阻挡的 C 路线只验证改选，其完整穿行及其他场景组合 UNVERIFIED。
- `swim_lunge_short` 复用直游骨姿、原短扑 .55 s 和 0.32 m 轨迹，嘴域补偿读取已有水线抬升参数，仍由原 Resolver 只结算一次。无新平衡旋钮。原共享攻击默认轨迹依旧由各自资源供给。
- 自动实图 12/12、P10 137/137、P08 86/86、导入/两个入口 12 帧通过。视觉与硬件 UNVERIFIED。F6 `scenes/tests/tegu_lab.tscn`，等浮起后 Space 验短扑；N、U、K、R 验原状态。文件、命令和失败轨迹见 `logs/agent_workflow/p10_2/`。停在 P10。

<a id="p10-complete"></a>
## 2026-11-18 P10 — COMPLETE / USER_CONFIRMED

- 用户明确要求将 P10 标记完成，确认范围包含 P10.1、P10.2 及最终水面遭遇交付。沿用实图 12/12、定向 137/137、P08 86/86 和既有启动证据。
- C 路线全程、画面及硬件保留 UNVERIFIED。生产接入归 P14。此轮状态登记后停止。

<a id="p11-bite-reaction"></a>
## 2026-11-18 P11 — 双角色咬合与短时被咬反馈

- 用户将原配对任务收口为鳄咬蜥、鳄咬豹及豹咬鳄，沿原动作自动闭颌和松口。取消独立 Hold、拖拽、争夺、挣脱和 Roll。实验接共享 Resolver、最新 P06 突咬和 P09 扑咬，以及三物种原用骨架。
- Actor 同一物理 tick 采样完才由实验场提交攻击查询和配对；Coordinator 临时抑制目标根移动并发一次开始和释放，保留伤害权威及单调身份。目标用受限展示位移和 SkeletonModifier3D 做布娃娃式松软反馈，逻辑根与碰撞层保持原规则。远距离容差命中可只有原地松软。遮挡、中断及介质失效释放。最近嘴部残差鳄咬两组约 0.0 cm，豹扑样本 9.8 cm，均为插槽数值而非网格观感。
- 定向 37/37（原动作、物种、闭颌、一次命中/释放、隔墙、重置、死亡、角色切换、失焦、非法介质、销毁及骨骼修改回调），P08 86/86，P09 动画 909/909。导入、12 帧启动 exit 0，有既有 Windows 证书告警。前置调试中保留了斜坡出生、旧碰撞接触、展示锚点问题及改进日志。
- 3 个展示 Parameter ID 和 F-P11-BITE-REACTION，正式值 UNKNOWN。画面、实体手柄及完整水面配对 UNVERIFIED。F6 实验场，1/2/3、Space、R，重点查看豹扑咬尾段贴嘴及松口。完整文件和命令见 `logs/agent_workflow/p11/`。停在 P11。

<a id="p11-close-contact"></a>
## 2026-11-18 P11 — 贴身攻击碰撞修正

- 贴近实体身体箱复现 5 个失败。两组鳄咬已有命中却中断，近身豹扑被预检拒绝。预检虚拟查询略过合规攻击目标，仍检查地形和支撑。Motor 保留实际实体碰撞，接触后停止水平攻击位移，让原时间继续推进；命中仍由 Resolver 确认。
- P11 51/51，含三组贴身命中、完整释放、实体无穿透或拖拽和两种隔墙。P08 86/86、P09 动画 909/909，Godot 导入和独立场景 12 帧通过。早期尝试的 P09 类型错误保留，改用显式 RID 数组后复验。无参数或碰撞尺寸变更，观感和硬件 UNVERIFIED。
- F6 实验场，选配对后靠近目标，再按 Space 查前冲挡停及反馈。完整命令在 `logs/agent_workflow/p11_collision/`，停在 P11。

<a id="p11-fitted-hulls"></a>
## 2026-11-18 P11 — 按模型拟合碰撞与有限重叠

- Godot CPU 蒙皮测量已接入模型的中立姿态。按 X/Y/Z 米记录原→新完整包络。母鳄 .740/.550/2.850→.723/.288/2.827；豹 .800/.700/3.100→.346/.702/1.418；蜥 .600/.300/2.500→.450/.278/1.213。分别装配头、躯干和尾部，单一资源 `p11_collision_fit.tres`。测量为中立姿态采样，未覆盖全动作形变。
- 地形碰撞用完整复合体；动物互撞用对方缩小的躯干核心，水平尺寸 65%、原高度。斗咬仍从独立 Area 和原 Resolver 确认。豹用起扑高度检查朝低矮合法目标的水平推进，碰核心减速停止、重力落地，闭颌时钟继续。
- P11 61/61，含三物种碰撞资源、三组近距攻击有限重合、普通步行可进入外层、墙仍拒绝、一次性结果和恢复。P08 86/86、P09 909/909，导入及 12 帧启动通过。参数 4 项校验 0 错误/9 提示；正式数值 UNKNOWN。日志 `logs/agent_workflow/p11_collision_fit/` 承载测量、失败和完整命令。
- F6 实验场开 Collision 看地形箱，再用 W 靠近和空格，检查能贴近但不穿过核心。全动作模型穿插、完整水面配对和硬件 UNVERIFIED。P12 未开始。

<a id="p11-dynamic-hit"></a>
## 2026-11-19 P11 — 受击模型随嘴部动态调整

- Resolver 确认命中后在当帧选定受击骨点，每物理帧按攻击者当下嘴部位置重新计算模型偏移。位移受原 0.55 m 封顶并经整身净空查询；松口渐回，中断即时复位。最后一帧命中只显示一物理帧。闭颌后的松软骨姿与一次结算沿用原动作时钟。
- P11 67/67，新增命中同帧位移、闭颌前逐帧跟随、闭颌前重置、末帧预览和复位。P08 86/86，导入与 12 帧启动通过。无新数值，更新旧 ID 的运行语义及 F-P11-BITE-REACTION。命令在 `logs/agent_workflow/p11_dynamic_hit/`。
- F6 实验场，1/2/3 选配对，Space 看命中即靠嘴及松口回落。视觉、完整水面配对和硬件 UNVERIFIED。停在 P11。

<a id="p11-peer-escape"></a>
## 2026-11-19 P11 — 动物核心接触时的脱困

- 鳄鱼贴着蜥蜴核心松口后，原移动策略的起点恢复查询会把接触视为阻挡，后退、转向均为零。给拟合碰撞场景启用脱困判定，检查相对于当前核心的法线、接触深度及逐段转角。墙、新核心和实际 Motor 碰撞均继续参与。
- 修复后 6 帧后退约 0.30 m，30 帧旋转约 8.9°。P11 72/72，含继续挤压和背后的墙拒绝；Motor 27/27、P08 86/86，导入及 12 帧启动通过。尺寸、核心比例、安全边距数值保持。日志 `logs/agent_workflow/p11_peer_escape/`。
- F6 实验场，1 选鳄咬蜥，贴近咬并等松口，按 S 或 A/D 查看脱困。水面配对、完整穿插观感和硬件 UNVERIFIED。停在 P11。

<a id="p11-water-attacks"></a>
## 2026-11-19 P11 — 水面攻击验收预设

- F6 `scenes/tests/animal_bite_reaction_lab.tscn`，4 鳄咬蜥，5 鳄咬豹。两方在原水体深处浮到各自稳定水线后才开放首击。Space 使用原跃咬，R 重摆，V 可关水模拟介质失效。豹仍为地面扑击。
- 水面 23/23，覆盖两组真实 SurfaceSwim、原跃咬升高约 0.25 m、一次命中与释放、模型贴嘴和回到浮游、隔墙、开关水体与地面限定。原陆地 72/72，导入及 12 帧启动通过。早期浮稳不足导致鳄咬蜥挥空，另有测试断言类型修正，日志 `logs/agent_workflow/p11_water/`。
- 沿用水体和攻击参数，无新增游戏数值。水面画面和硬件 UNVERIFIED。停在 P11。

<a id="p11-complete"></a>
## 2026-11-19 P11 — COMPLETE / USER_CONFIRMED

- 用户确认 P11 完成，范围包含双角色咬合、动态贴嘴及松软反馈、碰撞拟合与脱困、两组水面攻击预设。
- 沿用陆地 72/72、水面 23/23、导入与 12 帧启动的既有证据。人工画面与硬件保持 UNVERIFIED，生产接入归 P14。P12 待授权。

<a id="p12-damage-policy"></a>
## 2026-11-19 P12 — 伏击及伤害结果规则

- 新增 `scenes/tests/animal_bite_damage_lab.tscn`、`scripts/animal/bite_damage_lab.gd` 与 `tests/animal_bite_damage_test.gd`。修改 `bite_target.gd`、`combat_resolver.gd`、`jaguar_stealth_health.gd`。实验接触经 Resolver 同步授权后转给原伤害接收器。原视觉取样点、时钟、资源与硬件接口沿用。
- 自动验收 25/25，覆盖警戒正面、背后隔墙、干扰防伏击、未重新接近拒绝、重新接近后第二次伏击死亡、豹扑鳄受理、母体存活及弱敌原死亡处理。J09 41/41、J10 32/32、J11 47/47，复测副本只重定向证据输出。P08 86/86、P09 实图 40/40、P11 陆地 72/72、水面 23/23。
- 原弱敌遭遇 31/32，旧断言期望 .000955，现有 Main 为 .002；与 P10 记录相同。导入、12 帧启动 exit 0。P11 与 P12 都有 Godot 退出资源泄漏诊断，完整日志、命令和退出码见 `logs/agent_workflow/p12/`。画面及硬件 UNVERIFIED。
- F6 新实验场，1/2/3 选陆上配对，4/5 选水面鳄跃咬，2/5 可按 F 对照正面，Space 攻击、R 重摆。实验保留真实接收器及感知证据，由 P09 实图实验验证原 AI 调度；P14 负责生产迁移。本次停止在 P12。

<a id="p12-water-input"></a>
## 2026-11-19 P12 — 水面空格攻击补修

- 两组水面预设原先在浮稳判定拒绝后丢弃空格。跃咬中断后，浮游未清除攻击 Motor 的离水标志，后续动作请求也会被拒。P12 复现首轮 25/31，两类缺陷均出现。
- `bite_reaction_lab.gd` 在既有浮稳门控内保留一次按键，重复按键合并；重摆、切换、失焦或失去预设水域时清理。`water_motor.gd` 在真实浮力接管时清除跃咬离水标志。原动作、伤害时序和浮力参数沿用。
- `animal_bite_water_test.gd` 32/32，包含两组早按、重按只发一次、重置和关水清缓冲、跃咬失焦中断后再攻击。P07 水陆 77/77、陆地 72/72、P12 25/25，导入及 12 帧 exit 0。退出仍有既有资源泄漏。命令见 `logs/agent_workflow/p12_water_input/`。
- 编辑器 F6 打开 P12 场景，按 4 或 5 后立即按 Space，检查浮稳后自动跃咬一次，松口后再按 Space 检查后续攻击。实际画面和硬件 UNVERIFIED。

<a id="p12-jaguar-water"></a>
## 2026-11-19 P12 — 水面美洲豹攻击母鳄

- 在现有咬合场新增第 6 组，按 Space 可在浮稳后出招。复用 P09 `swim_bite` 动画的蓄力、闭颌和结束标记，通过原扑击配置派生水平轨迹。Resolver 仍独占结算，确认由 MotherReceiver 受理一次，鳄鱼短时贴嘴、松软并松口。切回 3 恢复陆地 Profile。
- 共享代码为 `bite_reaction_lab.gd`、`bite_adapter.gd`、`bite_reaction_coordinator.gd`，P12 策略沿用 `bite_damage_lab.gd`，水面回归在 `animal_bite_water_test.gd`。既有资源、正式数值及 Main 场景沿用。新增派生关系 F-P12-JAGUAR-SURFACE-BITE。
- 验收水面 40/40，P09 动画 909/909、实图 40/40、P11 陆地 72/72、P12 25/25，导入与 12 帧通过。侧身试验残余嘴距约 13.5 cm，预设改为迎向后最小采样 0 m。参数校验 0 错误/8 提示。既有退出泄漏仍在，人工画面及硬件 UNVERIFIED。日志 `logs/agent_workflow/p12_jaguar_water/`。

<a id="p12-complete"></a>
## 2026-11-19 P12 — COMPLETE / USER_CONFIRMED

- 用户确认 P12 完成，范围包含伏击和伤害结果规则、水面空格攻击补修及水面美洲豹攻击母鳄。
- 沿用已有定向验收，P12 25/25、陆地 72/72、水面 40/40。人工画面、水面实玩与硬件仍 UNVERIFIED，生产配对迁移归 P14。P13 待授权。

<a id="p13-terrain-pose"></a>
## 2026-11-19 P13 独立地形姿态与有限死亡物理

- 在 P12 咬合实验基础上装配独立 P13。F6 `scenes/tests/animal_terrain_pose_lab.tscn`，F7/F8/F9 选择三物种坡道，B 切换并用 R 从同一路线重走。Y 死亡、R 重置。1–6 选择原配对，Space 出招；U + IJKL 演示头颈看向。
- 动画采样和结算沿用既有入口。姿态层在同一 tick 命中提交后获得采样，双骨足锁采用现有骨架和接触相位，脚链限长和 pole 保持绑定姿态方向。俯仰与横倾只写展示骨。水中与离地逐步撤掉足部修正，短时被咬时让出姿态和头控，远距仅降频尾部探测。
- 豹→鳄、鳄→豹和鳄→蜥沿用原动作及受理规则。贴嘴和松软展示随攻击时钟开始和释放；致死时生命接收器照常结算，实验展示在松口后进入死亡。原 Roll、争夺、独立 Hold 与拖拽均不进入本场动作。
- 死亡末帧启用胸、盆、头限位 PhysicalBone3D，物理骨之间不自碰，零初速度并限制线速与角速。原复合体及同伴核心撤出，重置前停模拟、恢复原碰撞、清姿态并交 Motor 重摆。Inspector 唯一新增配置 `pose_settings`，可分别关层；关闭死亡物理保留原死亡末帧。8 个新参数 ID、3 个公式，正式数值 UNKNOWN。
- P13 47/47，包括三物种极端伸长和 pole、坡面世界锚点、实际 Modifier 回调、离地渐退、远近尾采样、物理骨速度与碰撞接管、重置、咬合优先级和致死松口。陆地 72/72、水面 40/40、P12 25/25、J09/J10/J11 41/32/47，Godot 导入及 12 帧 exit 0。首轮变体类型、站到上平台、倾角分量与碰撞层断言失败保留在本次日志。参数校验 0 错误、19 提示。
- 手工画面 **UNVERIFIED**，对照坡面脚底滑动、地形边缘完整急转、尾部穿插及死亡蒙皮。尾部用骨链中心线射线，无法单凭该检查确认网格表面始终净空。硬件 **UNVERIFIED**。完整文件清单、命令、退出码及既有证书和资源退出诊断见 `logs/agent_workflow/p13/`。生产适配留给 P14，本次停止。

### 2026-11-19 P13 键位补修

- 物种坡道选择从 F7/F8/F9 改为键盘上排 7/8/9，分别对应鳄、豹、蜥。实验提示、STATUS 与交接同步。
- 向视口注入三组按键事件，均选中对应角色。P13 50/50，导入及 12 帧启动退出 0。命令在 `logs/agent_workflow/p13_keys/commands.log`。编辑器实按与画面 UNVERIFIED。

### 2026-11-19 P13 坡道步态补修

- 鳄鱼普通行进复用 P06 的 0.7 m/s 意向和步频。补修前前进达约 4.5 m/s，倒退触发离地动画；补修后连续着地前进约 0.684 m/s，着地下坡倒退约 0.706–0.707 m/s 并推进反向步态。
- 原 IK 将摆动脚拉向向前探地点，达到约 0.75 m。现摆动释放，支撑按接触窗口修正，两骨求解保留采样的弯曲方向，误差很小或已经接近伸直时保留原片段。蜥的坡道出生朝向与豹、鳄统一。
- 导入与 12 帧启动 exit 0。P13 58/58，P06 姿态 25/25。豹、蜥各四条摆动腿在同一骨骼更新内核对局部旋转，各四条支撑腿均有部分权重过渡。参数校验 0 错误、11 提示。首轮跨动画帧取样的失败、前后探针、文件清单与命令保留在 `logs/agent_workflow/p13_gait/`。画面和硬件 UNVERIFIED，P14 保持待授权。

### 2026-11-19 P13 泰加蜥死亡缩放与水面布娃娃演示

- 泰加蜥原骨骼世界尺度约 0.09623，原物理接管后跳为 1。现在死亡末帧记录展示骨缩放，物理模拟后还原。骨位置和朝向继续由模拟驱动。三物种测量胸、盆、头和未直接模拟的前后肢，泰加蜥骨骼尺度相对误差最大 0.000012。
- F6 运行 P13。7/8/9 选物种，N 切换坡面和水面，Y 触发，水中提前按 Y 会等浮游权重就绪，R 重演。水面演示沿用三物理骨与死亡碰撞交接。每骨按水位和碰撞球估算浸没，复用 P07 `water_settings`，无新增数值默认。
- P13 76/76。三物种从浮游进入死亡，随后近水面保持布娃娃并可重置。末段物理骨中心最大浸深分别为鳄 0.027 m、豹 0.047 m、蜥 0.037 m。导入与 12 帧 exit 0。早期严格水线容差令演示超过测试等待时长，已改用浮游状态与混合完成条件。日志、尺度样本和文件清单在 `logs/agent_workflow/p13_death_water/`，既有退出诊断保留。画面与硬件 UNVERIFIED，停在 P13。

### 2026-11-19 激水花动画适配

- Main 原水花功能在合规水域按 Q 触发。蓄势后在实际喷溅帧压身，随后回姿。原静态母鳄使用模型子节点俯仰，保留场景手调变换。P13 按 7、N，浮游后 G，演示同一时钟驱动的颈、胸及尾动作。G 与实验场 Q 快速转向分开。
- SplashEscape 仍负责受理、地形资格、冷却、噪声和干扰。喷溅特效放在配置水线，实际噪声仍由角色世界位置发出一次。取消和重置清姿态。身体和尾摆幅度使用 `splash_escape_pose.tres`，回姿共用原 0.6 s 粒子寿命。2 新幅度 ID、1 既有值补登及 1 公式，正式值 UNKNOWN。
- Main J08 41/41，使用真实水域并验证压身、释放、粒子水位、原位恢复和取消。P13 82/82，验证胸、颈、尾在同帧改变，以及旱地拒绝、释放仅一次、水面重摆。导入与实验场 12 帧均 exit 0。日志和文件清单 `logs/agent_workflow/p13_splash/`。画面与硬件 UNVERIFIED，P14 留待授权。

<a id="p13-complete"></a>
### 2026-11-19 P13 — COMPLETE / USER_CONFIRMED

- 用户要求将 P13 记为完成，范围包含脚部 IK 与身体姿态、坡道步态补修、陆地与水面布娃娃、泰加蜥死亡缩放修复及激水花动画适配。
- 沿用 P13 82/82、Main J08 41/41、导入和实验场 12 帧启动记录。视觉和硬件依现有记录保持 UNVERIFIED。P14 待授权。

<a id="p141-juvenile"></a>
### 2026-11-19 P14.1 — 幼体展示自动通过，P14 整体 PARTIAL

- P02/P03/P04 通过记录与免费来源见资产清单和本文件历史。派生展示复用 `juvenile_p04_v1.tres` 的既有模型和动作。源物种为 Cuvier 侏儒凯门鳄幼体，两实例分别采样同一套动画规格。
- Main Inspector 的 `use_juvenile_visuals` 默认开启。新场景挂在两原出生网格下，地面原点对齐原网格底，渲染层可以原样恢复。既有警报状态只负责选择 idle/alert。原巢区、两个出生节点的中点和返航半径继续用于守护与返航。无需新增参数或修改 Main 场景文件。
- 两套外观共 45/45。用真实 Main 实例完成教学阶段转换，在巢区定点触发弱敌警报，按输入动作移动母体，经原 Resolver 和弱敌死亡接收器解除威胁。用 D→C 的定点夹具通过 J10 合法绕过，再从 B 水道经原 Main 物理循环走到既有守护目标。T 保留进度，重复 R 保留实例数及恢复 idle。此为定点自动夹具，完整路线遍历、母幼比例/落脚/遮挡与硬件仍 UNVERIFIED。
- Godot 4.7.2 导入与 Main 12 帧均 exit 0。复用资源出现的既有证书和编辑器设置/用户日志告警见 `logs/agent_workflow/p14_1/`。本批不需要 Blender。
- 剩余 P14.2/.3/.4。母体目前的路点请求依赖 Main 父坐标，AnimalActor.advance 无旧 Mother 的实际到达返回值，Main 的水面也没有 P07 WaterVolume。先接 Mother/PoseReceiver 门面、真实返回、旧位移噪声唯一生产者、P06 动作与结算、P13 姿态，再逐个接蜥和豹。逐步验证回退、真实退出/死亡、有效伏击或绕过、代际、替换接线、失焦/断线和原硬件接口。生产配对与三成年角色验收尚未通过。

<a id="p141-juvenile-scale"></a>
### 2026-11-19 P14.1 — 主关卡幼体尺寸补修

- 用户要求放大至少两倍。展示场景根的无量纲比例 1→2.25，沿用脚底原点及原守护目标。缩放只作用于 P04 展示，唯一编辑入口为 `juvenile_visual.tscn` 根节点 Transform。未查询到该展示的既有 Parameter ID。变更只涉及展示，具体倍率待画面验收。
- Main 51/51，含两个实例的缩放、脚底对齐和重置回归，导入及 Main 12 帧 exit 0。画面和硬件 UNVERIFIED，准确命令和环境诊断见 `logs/agent_workflow/p14_1_scale/`。

<a id="p142a-mother-motor"></a>
### 2026-11-19 P14.2a — 母体主关卡平面 Motor 与实际返航

- 接入 `Main.use_mother_motor`，默认关。启动参数 `-- --main-mother-motor` 可启用。原 `MotherPlaceholder` 作为兼容门面，路点继续服务各角色。Motor 读取 InputGateway 规范化意向，使用旧碰撞盒、运动导出值和原返航策略，复用 LocalAvoidance 实际身体查询并发布已执行位姿。旧脚步声音仍由 GameLoop 的真实位移采样发布。未修改 `main.tscn`。
- R 递增母体 spawn_generation，归位并清路径。T 和失焦/断线共用一处中断处理，Motor 取消待结算攻击、清水花蓄势和反馈，保留当前返航请求与关卡进度。试验选项关闭仍走原母体位移和旧中断处理。
- 新/旧路径 61/61、53/53，覆盖原教学阶段转换、弱敌报警及死亡、J10 合法绕过、B 主渠及支渠实际返航至原幼体目标、T/R 和模拟失焦。导入及 Main 12 帧通过。移动、画面及完整流程手感、实体设备/断线、摄像头、触觉 **UNVERIFIED**。日志 `logs/agent_workflow/p14_2a/`。
- 沿用 `PAR-MOTHER-MOTHER-COLLISION_MARGIN`、`PAR-MOTHER-MOTHER-WAYPOINT_TOLERANCE`、`PAR-MOTHER-MOTHER-RETURN_SPEED` 等原值；定向变更检测、查询、影响和校验见日志。无数值调整或新正式值。
- P14.2b 仍需把实图水面映射到 P07 物理水体并核查双向岸线、P06 同钟运动/命中/结算、P13 骨架姿态与水花。其后 P14.3 蜥、P14.4 豹及组合验收。可先启用 Motor 从 B 主渠和支渠各走一次守护循环，观察镜头、转弯、贴岸、实际抵达及 R/T。

<a id="p142b-mother-bite"></a>
### 2026-11-19 P14.2b — 主关卡 P06 母鳄攻击试用

- Main 的 `use_mother_p06` 或启动参数 `-- --main-mother-p06` 同时启用母体 Motor 及 P06 动作。原 Main Mesh 门面、路点、游戏结果与环境反馈保留。原 P06 资源决定陆突咬、水跃咬的动作与轨迹。Main 原 CombatResolver 决定单次合法命中或动作结束挥空，攻击 grade 使用 normal。扫掠复用 P08 设置，弱敌及豹各用已有逻辑形体作为候选。
- 母体身份用实际 AnimalActor 的生成代际、逻辑 ID 与权威攻击 ID；到旧接收器时沿用母体门面实例 ID。StealthHealth 只在 Resolver 实际提交接触时接收新桥数据，保留原侧后、不被确认及重接近规则。水花姿态接现有 Q 能力和同一骨架。
- 15/15。实图开场水面跃咬抬升、移动、返回水面高度、单次弱敌接触至死亡；支撑夹具陆冲及完整动作一次挥空；原豹接收器单次伏击和拒绝重放；R 单调 ID 与 T 取消。P08 86/86、平面 Motor 61/61、旧路径 53/53、导入和开启后的 Main 12 帧通过。初次 Variant 解析失败、陆地夹具残留挡住后续伏击以及退出资源告警保存在日志 `logs/agent_workflow/p14_2b/`。
- Main 水域采用原 SplashEscape 地形与分区判定，基础游泳、陆上步态由 P06 驱动，普通移动仍沿 P14.2a 原平面。P14.2c 保留实图 P07 浮力/岸线、P13 地形适配和生产成套被咬/死亡反馈。P14.3、P14.4 尚待做。画面、无定点完整流程和实际硬件 UNVERIFIED。

<a id="p142b-mother-waterline"></a>
### 2026-11-19 P14.2b — 母鳄尺寸与实际水线补修

- 用户要求放大母体并对齐后续水面要求。保留用户已在 Main 保存的 P06 开关。新展示倍率 1→2，实际水面静浮中心从原开场 0.35 m 移到 -0.0825 m，吻端实测约 0.0 m。碰撞盒不随缩放，竖向扫掠尊重支撑，P06 动作仍使用原轨迹。
- Main 21/21，验收比例、实图开场水线、浅底夹具、攻击和 B 主渠实际返航。P06 攻击 29/29，旧入口 53/53。实验姿态 23/25，其两项转向失败用本次未修改前的脚本同样复现。日志 `logs/agent_workflow/p14_2b_mother_waterline/`。
- 登记 `PAR-PRESENTATION-MAIN-MOTHER-P06-VISUAL-SCALE` 和 `F-P14-MOTHER-WATERLINE`。既有 P07 占比与限速保持原值，具体展示倍率待视觉确认。F6 Main 可静候开场浮姿，再比较母幼比例、贴岸和 Space 跃咬。画面、硬件和完整岸线 **UNVERIFIED**。

<a id="p142b-visible-water"></a>
### 2026-11-19 P14.2b — 继续放大与可见水面修正

- 母鳄展示由 2 增至 2.5 倍。上批把 0 m 的旧水域判定阈值当作实际水面，主关卡可见水面实际在 -0.135 m。母鳄物理中心、骨架水线和 Q 喷溅使用同一个场景平面。物理中心由 -0.0825 降至 -0.2175 m；原碰撞盒和水域资格继续生效。
- 主关卡 26/26，含左右转向、吻端随水、喷溅、跃咬及实际返航。导入及 12 帧通过。CPU 蒙皮在静浮和左右转各抽样一帧，按主权重骨分区。头部水线位于区域高度上半区，约 21% 头部、27–30% 背部、25–29% 尾部采样顶点露出；百分比是顶点计数。GPU 画面、完整岸线和硬件 UNVERIFIED。测试及抽样在 `logs/agent_workflow/p14_2b_visible_water/`。

<a id="p142b-adaptive-turn"></a>
### 2026-11-19 P14.2b — 母鳄转向随实际幅度

- 陆地在原待机、步行、启停上连续混入左/右转身。水面用转向方向选已有片段，用幅度单次混合。实际角速度驱动权重和相位，反向渐变、释放归零。沿用阈值、转速上限、混合时长及原动画；登记 `F-P06-ADAPTIVE-TURN`，无新增数值常量。
- Main 36/36。实际角速度 0.25/0.8 rad/s 的稳定权重约 0.211/0.789，固定取样相位的姿态中，重转骨骼变化大于轻转。双向水线及攻击回归通过。导入、Main 12 帧和 P06 动画 40/40、姿态 25/25、豹 909/909；蜥 115/137 与改动前脚本同样失败 22 项。P06 测试夹具显式声明所测游泳能力，不受用户编辑的实验资源影响。
- F6 Main 在水面轻点及持续 A/D，观察幅度、松手和左右换向。画面、硬件 UNVERIFIED。完整命令、基线和退出诊断见 `logs/agent_workflow/p14_2b_adaptive_turn/`。

<a id="p142b-head-avoidance"></a>
### 2026-11-19 P14.2b — 母鳄吻部扫掠与贴墙脱困

- 夹具复现原躯干扫掠在吻先碰墙时判为净空。现仅在 Main P06 取 P11 拟合头盒乘既有展示倍率，增加早期平移扫掠、转向子步和墙面切向。原身体盒不扩大，吻部已有重叠允许不加深的退出方向。登记 `F-P14-MOTHER-HEAD-AVOIDANCE`，没有新增数值默认。
- 仅使用吻部探测时，2.5 倍模型在 B 返航初始转点停滞，提前多步挪位试验仍失败。现沿用原停滞检测和重规划门槛，触发后以原躯干盒完成返航，并在抵达后恢复吻部探测。回退期间的吻部净空和攻击贴墙画面仍未验证。
- Main 42/42，含迎墙、受限转向、绕过短墙、已贴墙后退、B 主渠实际返航及恢复吻部探测。旧 Motor 61/61、旧入口 53/53。导入及 Main 12 帧通过。编辑器可按 W 迎墙再按 A/D 绕开和 S 退离。完整地图、实际网格画面与硬件 UNVERIFIED，日志 `logs/agent_workflow/p14_2b_head_avoidance/`。

<a id="p142b-collision-width"></a>
### 2026-11-19 P14.2b — 母体碰撞显示与横向缩窄

- Main P06 的实际身体盒 X 从 1.60 m 到 1.20 m，高度 0.55 m、长度 2.8 m。Motor、母体门面和 Waypoints 共用实例盒。吻部探测及关卡语义区域维持原尺寸。Inspector 唯一输入 `mother_p06_body_width_scale`，实施倍率 0.75，正式值 UNKNOWN。
- 调试运行按 B 或点面板按钮显示青色躯干和橙色有效吻部探测。默认关，R 保留显示，返航回退使用躯干时隐藏吻部探测。显示取实际形状，线框无世界碰撞。
- Main 50/50，原躯干盒无法通过的 1.40 m 夹缝现可通过，并验证 B、按钮、R、B 主渠返航和 P06 攻击。旧 Motor 61/61。导入及 Main 12 帧 exit 0。F6 按 B 核青色线框与母体关系，沿窄道验证视觉贴合；实际画面及硬件 UNVERIFIED。日志 `logs/agent_workflow/p14_2b_collision_width/`。

<a id="p142b-torso-fit"></a>
### 2026-11-19 P14.2b — 躯干盒继续缩窄及缩短后侧

- 实图静浮 CPU 蒙皮抽样按主权重辨识躯干核心，横向最大绝对值约 0.458 m，足端约 0.947 m。宽度倍率 0.75→0.65，实际 1.20→1.04 m。前后边界最终为局部 -1.75/-0.15 m，中心 -0.95 m，长 1.60 m，高 0.55 m。Motor、路点扫掠和 B 线框使用同一位置，吻部探测尺寸沿用原值。
- 前边界到 -2.35 m 可包更多胸部，实图 B 返航停滞，沿回程挪位和绕盒心转试验也未解。已移除试验分支，采用实图复核通过的较短核心盒。因此部分前胸及腿可在线框外。不同前缘的实图探针及失败记录在 `logs/agent_workflow/p14_2b_torso_fit/`。
- Main 54/54，含上一版盒不能过的 1.10 m 夹缝、尾侧短行程后退、路点偏移、显示和实图 B 返航。旧 Motor 61/61，导入和 Main 12 帧 exit 0。Godot 画面/硬件 UNVERIFIED。F6 按 B 对照转向时躯干、四肢和前胸。

<a id="p142c-main-water"></a>
### 2026-11-19 P14.2c — 主关卡 P07 水面与 P13 姿态试用

- Main 试用开关 `use_mother_p07_water`、`use_mother_p13_pose`；后者包含前者。可命令行 `-- --main-mother-p07-water` 或 `-- --main-mother-p13-pose`。P07 水体读取原水面及其范围，胸腹盆依据实际躯干盒偏移采样。单一 Main Motor 仍负责水平与竖向根运动。竖向与实验 WaterMotor 复用同一参数方法，默认数值无变化。
- Main 在 Resolver 后采样可选 P13 脚底、胸盆、尾部及提交水域边沿，水花优先。R 清探针、竖速及锚点，水域边沿 ID 保留单调。T/失焦延续中断合同。开关默认关闭且未修改 Main 场景。
- Main 20/20，覆盖实水面开场浮稳、三点浸没、浅棚支撑与脚底、跃咬回浮、Q 优先、R/T 及 B 主渠实到。平面 P06 54/54。导入与开启后 Main 12 帧通过。日志 `logs/agent_workflow/p14_2c_main_water/`。完整岸线和完整被咬反馈尚待接，P14.3/.4 未启动，视觉/硬件 UNVERIFIED。
- 目前实验资源下，P07 实验 40/77、P13 实验 67/82。用修改前脚本与同一工作区资源对照，37 项和 15 项失败逐项相同。保留初次基线加载时的错误诊断及有效复跑，详细比较在 `baseline-compare.log`。

<a id="p142c-bank"></a>
### 2026-11-19 P14.2c — 岸线试用 PARTIAL

- Main 的 P07 开关下，BankTransition 以偏移后的躯干查找落脚点，扫掠躯干和吻部，连续干地支撑后落地。同一组 P07 参数和速度求解用于 Main 和实验场，数值及正式批准状态保留。平面 P06 回归入口在测试实例中明确关闭 P07 和 P13，以覆盖回退组合。
- 定向水陆 21/22。倒退方向进入 Bank 动画并落地，正向能进入 Bank 动画但因 `bank_head_blocked` 中止。两轮定向修复后保留实测失败。平面 54/54，含 B 实到。导入和按当前场景开关启动 12 帧退出 0。
- 独立 P07 仍为 40/77，错误行与既有同资源基线逐条一致。参数 diff、校验、同步预览及 world/mother 视图生成通过，校验 19 个静态告警、0 错误。
- 代码及测试清单见 `logs/agent_workflow/p14_2c_bank/files.log`，Godot 命令和退出码见同目录。F6 Main 检查浅岸 W/S 与 B 吻部/躯干线框。正向、实图岸线、成套被咬反馈、蜥/豹及组合验收未完成。画面和硬件 UNVERIFIED。

<a id="p143-main-tegu"></a>
### 2026-11-19 P14.3 — Main 泰加蜥接入

- 用户取消后续岸线制作与验收，保留既有试用代码及失败证据。本批接入可选 `use_tegu_p10`，默认关，命令行 `-- --main-tegu-p10`。复用 P10 Motor、骨架与短扑，保留旧 AI、撤离证据、受击接收和 Director。新路径在完整死亡片段后发出原移除事件。母体与蜥共用可见水面取样，母鳄 P06 受击区跟随蜥实际根。
- 补回工作区资源缺失的 P10 短扑四字段和泰加蜥能力字段，使用 P10 原值。保留其他物种和片段改动。实验场明确使用自身水体，避免 Main 已启用 P07 时存在同高水体。
- Main 13/13，实图 D 接近、预警后的单次水面短扑、T 中止、实际退出与区外驻留、R 重建及 P06 命中后的受击死亡。旧路线 55/55，P10 动作 137/137、地图 12/12、母体平面 54/54。导入、开启后 Main 12 帧退出 0。命令、文件清单与引擎诊断见 `logs/agent_workflow/p14_3_main_tegu/`。
- F6 Main 开启 `use_tegu_p10`，观察幼体预警后短扑，母鳄 Space 命中后的受击和死亡，R 后确认只有一只蜥。画面及硬件 UNVERIFIED。豹、成套被咬反馈及组合通关待验。

<a id="p143-start-crash"></a>
### 2026-11-19 P14.3 — 开始体验后巡逻中断修复

- 用户图形运行日志显示泰加蜥资源初始化失败，之后在旧巡逻分支调用了适配器的 `_walk()`，每帧访问空身体。本地用当前场景走 Enter 和跳过教学复现，泰加蜥停在出生点。
- 恢复 P10 短扑资源与蜥游泳能力的原字段。安装时验证必需数据，失败后调用旧 `_walk()`，旧遇敌与退出接口继续有效。
- 在独立进程用 Godot ResourceSaver 将资源保存到测试副本，再载入时保留了这些字段。此前文件丢失字段的编辑器操作未复现。
- 缺失资源对照下进入守护后旧巡逻移动约 16.77 m，修复后的当前场景启动已启用 P10，OpenGL 和 headless 均进入守护并移动约 9.07 m。Main 15/15，导入通过。日志和文件清单在 `logs/agent_workflow/p14_start_crash/`。编辑器内复验时重新载入项目资源，F6 后按两次 Enter。实体硬件 UNVERIFIED。

<a id="p144-main-jaguar"></a>
### 2026-11-19 P14.4a — Main 美洲豹接入

- `use_jaguar_p09` 默认关，命令行 `-- --main-jaguar-p09`。保留原 F 出生、领地许可、感知和两个 Resolver。P09 Motor 每帧独占实际根移动，共用 Main 水体。P09 咬击按旧 Resolver 时间采样，合法伏击触发豹受击及死亡，确认豹咬后触发母鳄方向受击。补回原 P09 所需的豹能力列表，原动作数值保持。
- 定向组合 16/16，覆盖实际 Enter、单次 Motor 推进、原领地拒绝、弱敌死亡、D 后合法绕过、实际 B 返航、R 双重重置、T 保留进度和豹咬闭颌。定点夹具用原 Resolver 验命中。J09 旧入口 41/41、P09 入口 43/43，泰加蜥 15/15。F 出生后实际水平约 1.57 m，随后该局部路线出现 Motor 阻挡，完整巡逻待人工验。
- 代码清单、命令和退出码在 `logs/agent_workflow/p14_4_main_jaguar/`。F6 打开 `use_jaguar_p09` 后复验豹水面动作、接触受击、绕过或两次伏击及返航。双角色贴嘴与松口归 P14.4b。画面及硬件 UNVERIFIED。
- Godot 导入、开启 P09 的 headless/OpenGL 12 帧启动均退出 0。参数校验与 presentation 数值视图同步完成。

<a id="p144-jaguar-model"></a>
### 2026-11-19 P14.4a — 修复真实主场景动物资源回退

- 用户报告无美洲豹模型与动作。当前 Main 已开启豹和蜥，但资源的能力数组为空，P10 短扑的内嵌时序及轨迹又被写丢。OpenGL 日志和定向测试均复现两个物种走回退。
- P09/P10 种子能力为空时由各自适配器补回已确认列表。P10 短扑的同一组原值迁到唯一外部资源，当前 Main 与实验场共享引用。场景保存的开关直接用于验证。
- 当前项目默认主场景用 OpenGL 验证 4 个可见豹网格、301 骨骼、51 个加载片段，实际步态推进且水面咬击存在。P10 也使用新体。组合 16/16、导入通过。文件清单及退出码在 `logs/agent_workflow/p14_4_jaguar_model/`。F6 后在 F 区核画面观感。硬件及 P14.4b 双角色效果待验。

<a id="p144-jaguar-patrol"></a>
### 2026-11-19 P14.4a — F 区美洲豹巡逻修复

- 原 F 石区出生点使 P09 复合碰撞体恢复位移约 1.59 m，此后 40 秒保持原位且重复找不到原规划可接受的目标。改用 F 已配置的观察点出生并面向首个嗅探点，保留原领地许可与路线数据。R 先恢复身体再规划。
- 主场景 OpenGL 在实图到达嗅探点并继续巡逻，约 35 秒累计水平轨迹 17.77 m。组合 16/16，要求实际到嗅探点且随后离开。P09 伏击 43/43，导入通过。日志和文件清单在 `logs/agent_workflow/p14_4_jaguar_patrol/`。
- F6 后按两次 Enter 进入守护，在 F 区看嗅探前后的移动。视觉观感与实体硬件 UNVERIFIED。P14.4b 仍待贴嘴、松口及人工验收。

<a id="p144-main-parity"></a>
### 2026-11-19 P14.4b — 主关卡同步 P09、P11、P12、P13

- Main 和 P09 实验场共用比例、脚底与浮姿计算。Main 追逐查询使用原地形坐标，实际移动按原领地许可及碰撞，正在合法转向的实体保留寻路结果。修复 P09/P12 内嵌 Main 又启用生产实体造成重复适配。已知可追的 F 水道样本本次修复前也可移动，玩家原卡点未提供坐标。
- Main 物理水面分支使用 P11 Coordinator 处理确认命中。P06 或 P09 攻击时钟驱动贴嘴、松软与释放；仅现有伤害结果开启效果，R/T/失焦清除。P12 母鳄浮稳前首击缓存一次。P13 在豹和蜥接入支撑姿态与死亡接管，蜥尸体独立留至 R，AI 仍按原结果移除。
- Main 27/27，OpenGL 同样 27/27，涵盖水中实际追逐、单次豹咬贴合与自动松口、一次首击缓存、豹蜥死态与重置、旧弱敌和绕过返航。P09 实图 40/40，P11 72/72，P12 25/25，导入与启动记录在 `logs/agent_workflow/p14_4_parity/`。
- 当前仍由 Main 原躯干盒和关卡碰撞控制角色。P11 贴身核心碰撞和前冲挡停连续性尚未同步，完整土地/水面配对画面、无定点全程和硬件 UNVERIFIED。岸线按用户决定取消。

<a id="p144-jaguar-slope"></a>
### 2026-11-19 P14.4b — 主关卡 F 区美洲豹坡面复验

- 当前 Main 的 `use_jaguar_p09` 与 `use_mother_p13_pose` 均已启用。由原观察点到嗅探点的实际坡面巡逻新增 220 帧采样，在 TerrainPose 前后读取同帧摆动腿骨姿。四足均记录到部分支撑权重，四条摆动腿最大关节旋转差 0.00098 rad，胸盆修正峰值 0.12776 rad，均满足现有 P13 条件。
- headless 和 OpenGL 主关卡各 30/30。未调整运行参数。本次变更为 `tests/main_jaguar_p09_test.gd` 及验收记录，命令与退出码见 `logs/agent_workflow/p14_4_jaguar_slope/`。F6，按两次 Enter，到 F 区观察豹在原坡面上下行或转身时的脚滑与身体贴坡观感。视觉观感和实体硬件 UNVERIFIED。

<a id="p143-tegu-size"></a>
### 2026-11-19 P14.3 — 泰加蜥体型与幼体对标

- Main 的 `tegu_p10_visual_scale` 从 1.0 调到 1.3。OpenGL 当前蒙皮的头尾轴长从 1.210 m 到 1.573 m，同姿态采样的幼体为 1.575 m。倍率在 P10 步态初始化前设置，脚底原点沿用原值，碰撞盒及短扑轨迹沿用原数据。
- 实际物理帧浮游的根高约 -0.180 m，实测吻端高出可见水面约 0.260 m。泰加蜥 17/17、组合 30/30、导入通过。F6 进守护，E 区检查体型与短扑，然后 R 验重建。画面观感及硬件 UNVERIFIED。文件清单和命令见 `logs/agent_workflow/p14_tegu_size/`。

<a id="p144-close-contact"></a>
### 2026-11-19 P14.4b — Main 近身核心与最终自动验收

- 物理水面与骨架分支使用 P11 同一比例，从各自当前 Main 躯干盒取核心，保留母鳄缩短后的形状和偏移。地形支撑使用原掩码。活体核心可阻挡运动；死态展示退出活体核心层。
- 许可目标实际挡停后，同一 tick 的接触点经原 Resolver 照常检查朝向、地形遮挡与 Receiver。前冲约在 0.367 s 停，原攻击钟到约 1.10 s，命中、贴嘴、松口各一次。近身还能按 S 退出，墙仍挡住。Main 近身 9/9，P11 72/72，泰加蜥 17/17。
- OpenGL 组合 30/30，覆盖 Enter、弱敌死亡、豹咬受击、活体绕过、原路线实际返回、R/T。Godot 导入退出 0。场景定点夹具和输入驱动的验收证据见 `logs/agent_workflow/p14_close_contact/`。
- 平面 P06 与原敌人对照 54/54。回归夹具显式关闭已保存的新敌人开关，以恢复原定位方式。参数校验 0 错误、16 个提示，world 视图已同步。
- 余人工完整遍历、画面与实体手柄反馈。F6 后在 E/F 近身复核判定、退让与动作闭合，解除两轮威胁后沿现有水道等待母鳄实到幼体。岸线仍取消。本轮停在 P14。

<a id="p143-tegu-pace"></a>
### 2026-11-19 P14.3 — Main 泰加蜥活动与撤离提速

- Main 活动倍率 1.35。巡逻 1.60→2.16 m/s 请求，接近 3.00→4.05 m/s 请求，持续有效施压 3.00→2.22 s。水中提高加速和转向响应。撤离请求由原 4.00 m/s 提升到母体持续移速上限，当前为 4.50 m/s。短冲未计入。受阻或丢路线后按现有规划间隔重试出口。
- 原实际出口与区外驻留证据保留。实图测试峰值 3.275 m/s 接近、3.184 m/s 撤离。模拟丢路线后重新选路并真实退出。Main 20/20、原路径 55/55、P10 地图 12/12、组合 30/30，Godot 导入及 OpenGL 启动通过。实际手感与硬件 UNVERIFIED。参数 `tegu_p10_pace_scale`，日志及文件清单见 `logs/agent_workflow/p14_tegu_pace/`。

<a id="p151-handoff"></a>
### 2026-11-20 P15.1 — 预设、压力测量及 Windows 交付手册（PARTIAL）

- 实际文件共 11 个。`scripts/animal/{water_lab.gd,stress_lab.gd,stress_lab.gd.uid}`、`scenes/tests/animal_stress_lab.tscn`、本目录 `{MANUAL_TUNING,WINDOWS_ACCEPTANCE,ATTRIBUTION,STATUS,TASK_HISTORY}.md`、`docs/AI_HANDOFF.md`、`PROJECT_KNOWLEDGE/systems/world/IMPLEMENTATION.md`。
- 既有骨架与姿态调度的六角色压力入口，三档只派生蜥陆地加速/制动。实验生成槽可选 Profile。未改生产场景、运行依赖和已登记参数源值。压力场三档有实际行程。Windows 1080p 帧间隔 P95 5.54 ms，GPU P95 1.45 ms。热启动全程 17.60 s，已有缓存的导入 11.57 s。
- Main 30/30、20/20、9/9。J09 41/41，J11 47/47，J10 30/32（旧双击死亡与提前死亡结果断言）。P07 47/77、P13 66/82、水咬 8/34。水咬单独用改动前 WaterLab 与当前 WaterLab 在 60 Hz 重放，26 项失败相同。P07/P13/J10 未做基线归因。关联启动退出 0。日志见 `logs/agent_workflow/p15/`。测试累计触及五分钟预算。
- P15.2 待补。定位独立实验的水陆、坡死、咬合及 J10 失败，以 K 固定镜头复验完整流程。核体型对碰撞、导航、镜头、脚和攻击采样的实际派生，补冷导入、首次出画、动画分项和导出实机。导出模板缺失。视觉及 USB DualSense、摄像头、触觉均 UNVERIFIED。随包署名和第四物种步骤已经交付。未启动下一批。

<a id="p152-close"></a>
### 2026-11-20 P15.2 — 实验修复、K 实录与 Windows 数据包

- P07/P11 缺失鳄豹游泳能力配置。P13 鳄实际躯干与根偏移导致地面支撑和下坡吸附漏探。两条探测读取同一已装躯干盒，轨迹、浮力设计值和 hurtbox 保留。J10 旧兼容攻击路径显式选定，两个伏击均把根与 P09 Motor 对齐至试验点。没有新增稳定数值 ID。
- P07 77/77，P11 陆 72/72、水 40/40，P13 Windows 82/82，J10 32/32，Main 组合 30/30。Main 岸线旧夹具 21/22，正向吻部净空阻断与 P14 对照一致，该制作和验收已取消。K 输出 AVI，含母鳄侧面匀速 10 秒和两角度实测，以及三物种坡、浮、死亡与重置。完整逐镜目测和实体硬件均 UNVERIFIED。
- 冷导入 61.17 s，独立 Windows PCK 经 OpenGL 及 headless Main 12 帧退出 0。首包丢数组的失败保留。关闭文本资源二进制化后确认包内三套 AttackProfile 有效。随包署名与清单。首帧/动画分项、主地图持续性能和缺模板的正式 EXE UNVERIFIED。未发布。
- 本续批文件共 13 个。`export_presets.cfg`、`project.godot`、`resources/animal/lab_config.tres`、`scripts/animal/{animal_motor,water_probe,water_lab}.gd`、`tests/jaguar_bypass_test.gd`、本目录 `{MANUAL_TUNING,WINDOWS_ACCEPTANCE,STATUS,TASK_HISTORY}.md`、`docs/AI_HANDOFF.md`、`PROJECT_KNOWLEDGE/systems/world/IMPLEMENTATION.md`。准确命令、失败和输出见 `logs/agent_workflow/p15_2/`。停止于 P15。
