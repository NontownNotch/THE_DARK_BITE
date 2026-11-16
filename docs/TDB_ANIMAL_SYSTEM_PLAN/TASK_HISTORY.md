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
| P02 | 资产筛选与导入 | NOT_STARTED | — |
| P03 | 黑凯门鳄骨架与蒙皮 | NOT_STARTED | — |
| P04 | 鳄鱼完整动画库 | NOT_STARTED | — |
| P05 | 惯性运动与身体碰撞 | NOT_STARTED | — |
| P06 | AnimationTree及动作同步 | NOT_STARTED | — |
| P07 | 水陆游泳与上岸 | NOT_STARTED | — |
| P08 | 咬合命中与事件桥 | NOT_STARTED | — |
| P09 | 美洲豹角色及AI适配 | NOT_STARTED | — |
| P10 | 泰加蜥角色及AI适配 | NOT_STARTED | — |
| P11 | 双角色捕猎与拖拽 | NOT_STARTED | — |
| P12 | 伏击及伤害结果规则 | NOT_STARTED | — |
| P13 | 脚部IK、身体与死亡表现 | NOT_STARTED | — |
| P14 | 主关卡逐个迁移 | NOT_STARTED | — |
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
