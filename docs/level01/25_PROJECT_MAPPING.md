# 当前 Godot 项目路径映射（T00 基线 + S00A 增量）

## E01 增量（2026-11-04，WAITING_TEST）

- 独立入口`scenes/tests/perception_test.tscn`→`scripts/level01/perception_test.gd`；原project/main入口不变，F6测试。TerrainFixture直接实例现有terrain；GameplayZones仍查询S03倍率；母体/输入脚本原样复用，不是第二套关卡或敌人AI。
- `Observer/PerceptionComponent`→`scripts/level01/perception_component.gd`：`observe(observer,target,delta,cover_context)`以mask=4做双采样ray，过滤observer/target子碰撞；输出可见/确认/滞回警觉、last_seen/heard/known及有效期。`hear_noise(event,listener_position,own_id)`只消费事件快照，`reset()`清证据，不控制运动或phase。
- `NoiseEmitter`→`scripts/level01/noise_emitter.gd`：`sample(world_position,measured_speed,attack,delta,noise_multiplier,emitter_id)`，局部`noise_emitted(Dictionary)`；无autoload/class_name/EventBus。合同`{world_position:Vector3,radius:float,intensity:float,kind:String,emitter_id:int,timestamp:float}`，timestamp为发射器模拟秒数、reset保持单调。基础半径3/8/15/12m与间隔0.4/0.8s均export。
- `has_last_known=false`表示记忆过期，坐标保留历史值；新声音可更新last_known但不更新last_seen/独自确认。旧敌人尚未接入，留E02。独立F1/F3与1–3/Z/X/C/N不改变主场景快捷键或外设接口。
- `tests/perception_test.gd`47项、原cover1750项、core_loop通过；命令/退出码与6步人工验收见14_TASK_TRACKER的E01节，三个手测项均WAITING_FOR_USER_TEST。

## F01 增量（2026-11-04，WAITING_TEST）

- `Main/LevelDirector`：`scripts/level01/level_director.gd`，由原`game_loop.gd`运行时实例化；唯一`Phase`及目标所有者，无autoload、不改主场景。旧`game_loop.State`仍只代表原演示中的母体/弱敌交互循环，不是关卡phase副本。
- `Main/ObjectiveUI`：`scripts/ui/objective_ui.gd`，只订阅`objective_changed`并首次读取当前目标；不推进关卡。目标面板在既有底部区域诊断条上方，F1仅隐藏原调试层。
- 当前仅INTRO→LEARN→GUARD→WARNING可用；Enter开始/跳过，实际移动累计1.5且离幼体≥3.2结束最小学习；两个参数均可在运行时Director Inspector调整。完整区域教学/路线门控留F02。
- 接口：`start_level()`、`finish_learning(skipped)`、`report_offspring_danger()`是有前置状态保护的语义入口；`phase_changed(old,new,reason)`、`objective_changed(id,text)`只在真实变化时发一次。
- `snapshot()/restore_snapshot(Dictionary)`的F01合同为`{phase:int,objective_id:String,learn_travel:float}`，可JSON往返；目标文本由唯一phase表推导，未来阶段/目标不匹配/无效进度原子拒绝。不是I01的完整`LevelSnapshot`，不恢复角色世界状态或写磁盘存档。
- R经原InputGateway回调重置角色/反馈及Director INTRO；J重置后开始LEARN、K跳过、L仅GUARD触发警报，入口/提示均有`OS.is_debug_build()`保护。S04的4–7调试起点增加开始/跳过初始化，保持原返航可演示。
- 所有场景、母体/敌人、InputGateway、MediaPipe、DualSense、FeedbackManager源文件无diff；后续完整流程、结算、检查点均未实施。下方旧审计仍仅代表相应历史阶段。

## S00A 增量（2026-11-04，WAITING_TEST）

用户已确认 T00；本轮开始 HEAD `e281574`，工作区干净。以下旧 T00 正文保留为历史审计，不代表新增地形后的现状。

- 接入：`Main/TerrainRoot` → `scenes/level01/terrain.tscn`；主场景仅新增资源引用及实例。原 Ground、母体、两幼体、敌人、相机、灯光、材质和所有行为/外设脚本原样保留；修改前副本在本机忽略目录 `.godot/s00a/main_before.tscn`，未自动提交。
- 原图确认为单块 28×28 BoxMesh 平面；新增水面 190×150、32 块闭合不规则外岸、3 泥洲、2 泥脊、A/G 浅滩、E/F 两级高岸。水面 Y=-0.135，无碰撞；A 滩顶约 Y=0，E 顶约 2.5，F 顶约 4.2。可阻挡岸体为第 1 层 StaticBody3D + 原生凸形状，与母体 mask=1 对接。
- `anchor_transform = Transform3D(Basis.IDENTITY, Vector3(-0.5,0,-52))`：蓝图 A `(0,57)` 映射幼体中点 `(-0.5,5)`；水平单位比例 1。元数据保存在 TerrainRoot Inspector。参考地貌锚点 A(-0.5,5)、B(-48.5,-39)、C(47.5,-39)、D(-2.5,-66)、E(-15.5,-106)、F(46.5,-101)、G(-53.5,-9)，坐标均 X/Z；这些是 Marker3D，**没有区域触发器或导航**。
- 母体实际 BoxShape 查询尺寸 1.6×0.55×2.8，横向半宽 0.8、半长 1.4；旋转包络半径约 1.61。B 最终净宽及转弯验证留 S00B，本轮只预留廊道，不宣称已完成窄渠或路线性能指标。
- 编辑：打开 terrain.tscn，在 Banks/Islands/RootChannels/Boundary 中分别选岸块调整 Transform；展开 Surface 的网格和 SolidBank 的凸形状可编辑资源。改轮廓需同步网格与碰撞，复制共享材质前先 Make Unique。没有运行时生成器或 @tool；修改不会被 F5 重建。Roots/Logs/Dressing 仅留空结构给后续任务。
- 固定 MainCamera 未改，能看到 A 和远岸高差，但不能随母体覆盖全图。地图探索镜头仍为限制，不在 S00A 偷改跟随逻辑。现有敌人直接改位置、不查询碰撞；本轮静态外围检测只证明母体尺寸的水位扫掠，**不证明敌人/自主返航全图封闭可达**。

### 自动检查（工作目录为工程根目录）

```powershell
& 'C:\Godot\Godot_v4.7.2-stable_win64_console.exe' --headless --path . --editor --import
& 'C:\Godot\Godot_v4.7.2-stable_win64_console.exe' --headless --path . --quit-after 12
& 'C:\Godot\Godot_v4.7.2-stable_win64_console.exe' --headless --path . --script tests/terrain_test.gd
& 'C:\Godot\Godot_v4.7.2-stable_win64_console.exe' --headless --path . --fixed-fps 60 --script tests/core_loop_test.gd
git -c safe.directory=C:/KAIXIN/the-dark-bite diff --check
```

以上最终退出码均为 **0**，最终日志无错误。import 无解析错误；terrain_test 为 **288 checks / 0 failures**：24 朝向出生旋转、前后扫掠、256 个外围方向（包括32接缝）、真实岸体阻挡、母体实际前进与重置；测试将实例的 UDP 端口设为 0 临时分配，生产端口仍是 5055。核心循环 **PASS / 0 failures**；原主场景12帧正常。首次主场景/核心循环有 **Pose UDP bind failed**：只读查询证实用户 Godot 进程 PID 5448 占用5055，未结束该进程或更改接口；随后占用自行解除，最终复跑原命令均无错。首次 authoring 沙箱运行有日志/证书权限错误，获准重跑后保存/import正常。Python未改，无语法检查项。

另用本机临时脚本 `--path . --script .godot/s00a/render.gd` 最终退出0、无错误，生成并检查原镜头及临时俯视截图；截图/作者脚本仅在忽略目录，不是运行依赖。地形网格和凸碰撞均序列化在场景内，无新依赖。

### F5 人工验收（仍 UNVERIFIED，未标 PASS）

1. 自行停止旧的运行游戏实例以释放5055，重新打开主场景按 F5；按 F1 隐藏面板，检查 A 青蓝浅滩、母体/幼体/橙红敌人、左侧低岸和远处高岸；确认错误面板没有新增报错。
2. W/S 前后、A/D 转向与松开停止，绕 A 浅湾转圈并靠近左岸，确认既能在水路移动，又不能穿岸；按 R 返回原出生点。等待警报，接近敌人按 Space，确认旧驱离循环仍可演示；F1 再次显隐。
3. 停止游戏，打开 terrain.tscn，选 TerrainRoot 框选并切俯视：核对 A 南、E 北、F 东北；三泥洲/两泥脊；B 西、C 东的预留水道以及 D 汇合空地。侧视核对浅滩、泥岸、岩岸不同高度，外围32块相接，无可直接走到水面矩形边缘的开放口。
4. 要在 F5 检查全图，可在 Remote 树临时把 MainCamera 设为 position=(-0.5,155,-52)、rotation_degrees=(-90,0,0)、Projection=Orthogonal、Size=210；仅改运行实例，不保存原镜头。沿可达水路用键盘靠近北/东北/东/东南/南/西南/西/西北及岸块接缝，尝试前进、转向、后退，确认不能穿出且能退出。按 R 回 A；重新 F5 恢复镜头。
5. 在 terrain.tscn 调整一个泥洲的高度后运行/重开，确认可持久编辑（自行撤回测试调整）。八方向实机移动、全程路线、旧敌人穿岸、RETURN全图路径、真实声音/摄像头/手柄均 **UNVERIFIED**，分别留对应后续任务；不以扫掠测试代替这些验收。S00A 确认后才进入 S00B。

审计日期：2026-11-04。状态：`WAITING_TEST`，不是人工验收 PASS。
基线 HEAD：`dc03fd0fb7b0b4bcf6169ea386532bedf2ac1424`（`chore: level01`）；开始时工作区干净。该提交是审计基线，尚不认定为人工确认的稳定版本。

## 1. 实际入口与范围

`project.godot` 的 `run/main_scene="res://scenes/main.tscn"`；实际引擎为 **Godot 4.7.2 Standard**，GL Compatibility，无 autoload 配置。
仅沿入口引用检查场景、行为/输入/反馈/UI 脚本、既有相关测试与 Python 桥接关键入口；`scenes/` 中只有 `main.tscn`。未遍历素材、模型、PDF 或全仓库源码。以下“未接入”均指当前 F5 引用链，不能推断其他未检查目录绝无实验实现。

当前保存的地图是 **28×28 平面灰盒**，不是已实现七区地形的关卡。没有独立母体/幼体/敌人子场景引用；不要按旧架构文档中的建议文件名另建一套。

```text
/root/Main                         Node3D，scripts/core/game_loop.gd
├── InputGateway                   Node，scripts/core/input_gateway.gd
│   ├── PoseReceiver               运行时创建，scripts/input/pose_receiver.gd
│   └── DualSenseAdapter           运行时创建，scripts/input/dualsense_adapter.gd
├── Ground                         MeshInstance3D，28×0.2×28
├── MotherPlaceholder              MeshInstance3D，scripts/behavior/mother.gd
├── Offspring1Placeholder          MeshInstance3D
├── Offspring2Placeholder          MeshInstance3D
├── EnemyPlaceholder               MeshInstance3D，scripts/behavior/enemy.gd
├── OffspringWarning               Label3D
├── MainCamera                     Camera3D，current=true
├── Sun                            DirectionalLight3D
├── DebugOverlay                   CanvasLayer，scripts/ui/debug_overlay.gd
│   └── StatusPanel                运行时创建，内含 StatusLabel
└── FeedbackManager                运行时创建，scripts/feedback/feedback_manager.gd
```

表内 NodePath 从 `Main` 起；绝对路径前加 `/root/`。所有静态节点均保存于 `scenes/main.tscn`。

## 2. 职责到真实路径

`REUSE`=已有职责可保留；`MODIFY`=已有基础，后续编号任务增量适配；`NEW`=当前运行入口未接入。分类不是硬件或关卡验收结果。本轮没有改代码。

| 设计职责 | 真实节点 / 文件 | 分类 | 已有能力与限制 |
|---|---|---|---|
| F5 入口 / Level01 合成 | `Main` / `scenes/main.tscn` | REUSE | 使用同一场景；不迁移/重命名根节点 |
| MotherController / MotherBrain | `Main/MotherPlaceholder` / `scripts/behavior/mother.gd` | MODIFY | 同一脚本已承载转向、局部避障、分支意向、RETURN；不重复造控制器。不是 CharacterBody3D |
| 幼体 / 巢穴参照 | `Main/Offspring1Placeholder`、`Main/Offspring2Placeholder` | MODIFY | 位置 `(-1,0.22,4.8)`、`(0,0.22,5.2)`；循环取中点 `(-0.5,0.22,5)`，无独立幼体脚本/安全区域 |
| 弱敌基础 | `Main/EnemyPlaceholder` / `scripts/behavior/enemy.gd` | MODIFY | 复用占位及 APPROACH/FLEE；PATROL 当前只是静止等待，尚不是泰加蜥巡逻/感知 |
| 强敌 | 当前无对应节点/脚本引用 | NEW | 美洲豹、搜索、追击、脱离须后续 E04 新增 |
| 相机 | `Main/MainCamera` | REUSE | 固定镜头位置 `(0,13,17)`、旋转 `(-0.55,0,0)`；无跟随、遮挡消隐或相机碰撞逻辑 |
| 地图 / 地形视觉 | `Main/Ground` | REUSE | 中心 `(0,-0.24,0)`，X/Z 边界约 ±14；深青蓝平面。无七区根系/沉木/泥岸/岩岸/浮叶等几何或水体模拟 |
| 实体碰撞 / 场界 | `mother.gd::_is_clear()`，场景未配置碰撞体 | MODIFY + NEW | 复用 BoxShape3D 查询，尺寸取母体 mesh AABB（1.6×0.55×2.8），mask=1；需补真实障碍碰撞，Mesh 本身不阻挡 |
| GameplayZones / A–G | 当前无 Area3D / CollisionShape3D 区域 | NEW | 后续 S01 增量挂接；不挪动地形 |
| 航点 / Navigation | 当前无 Marker3D / NavigationRegion3D / NavigationAgent3D | NEW | `set_branch_context()` 仅为接口，无场景调用者；无路网或全局路径保障 |
| InputGateway / 键盘 | `Main/InputGateway` / `scripts/core/input_gateway.gd` | REUSE | `read_intent()`、`reset_requested`；W/S 进退、A/D 渐进转向、Space 攻击、R 重置；动作由脚本运行时注册 |
| MediaPipe / UDP | `Main/InputGateway/PoseReceiver` / `scripts/input/pose_receiver.gd`；`bridge/pose_bridge.py` | REUSE | Python 内 VideoCapture + PoseLandmarker；本机 JSON UDP `127.0.0.1:5055`，Godot 不收原图；F2 启停自有桥接，超时降级。实机摄像头本轮 UNVERIFIED |
| DualSense | `Main/InputGateway/DualSenseAdapter` / `scripts/input/dualsense_adapter.gd` | REUSE | 原生轴/运动传感器、校准、L2+R2 联合沿触发、失联键盘回退；本轮无实体设备测试 |
| FeedbackManager / Audio | `Main/FeedbackManager` / `scripts/feedback/feedback_manager.gd` | REUSE | 六种语义事件、程序音、优先级、有限脉冲、失焦停止；只经适配器请求基础 rumble，自适应扳机/HD Haptics 未接入、UNVERIFIED |
| UI / DebugOverlay | `Main/DebugOverlay` / `scripts/ui/debug_overlay.gd`；`Main/OffspringWarning` | MODIFY | F1 显隐及输入/状态/反馈可观察；无 current_zone、目标、开场、结算 UI |
| LevelDirector | `Main` / `scripts/core/game_loop.gd` | MODIFY | 复用循环入口、重置与参数；只有 GUARD/ALERT/APPROACH/DISENGAGE/RETURN，无 Level01 phase/检查点/胜败 |
| ThreatManager / GuardianshipManager | `game_loop.gd::_update_pursuit()`、`enemy.gd::threat_level` | MODIFY | 单敌威胁淡出与持续过度追逐检测；无多来源危险/压力、安全值、升级上限等新合同 |
| Perception / Noise / Cover | 当前无对应组件引用 | NEW | 母体避障不等于敌人感知；`water_ripple` 只是反馈，不是带世界位置/半径的噪声事件 |

## 3. 已有行为与数据合同

- 母体出生 `(0,0.35,2.3)`；输入是意向。W/S 沿实际朝向运动，A/D 有转向速率/惯性；开阔地不会自行追敌。`Motion` 为 MANUAL/BRANCH/AVOID/BLOCKED/RETURN，局部安全可拒绝移动。
- 母体在物理帧由循环调用 `advance(intent, delta)`；运动为直接位置增量加 `intersect_shape/cast_motion` 查询，没有 `move_and_slide()`、重力或刚体响应。地面/敌人也仅是 Mesh；母体不会被它们物理阻挡，场界未限制。
- 默认守护 2 秒后敌人接近；距幼体 7m 内警报。Space 在 2.4m 内驱离，冷却 0.8s；一次命中即 FLEE，威胁约 1.5s 淡出。无生命/伤害系统或不攻击推进关卡逻辑。
- RETURN 唯一决策者为循环：低威胁、敌人逃离、距幼体 >8m、持续前进且实际位移朝敌并远离幼体 ≥1.2s 才触发；进入幼体 3.2m 半径结束并重开循环。远处安全停留/侧行不会自动回家。RETURN 覆盖玩家意向，但仅局部绕障，不保证复杂地图可达。
- 已有 `Intent` 固定复用 **Dictionary**：`side:int`、`turn:float`、`forward:float`、`attack_pressed:bool`、`source:String`；`attack_strength` 可选，键盘由调用处默认 weak。不得丢掉连续 `turn` 或改写输入驱动。
- 已有信号 `reset_requested`、`pose_changed(side, tracking_lost, quality)`、`event_reported(event, strength, played)`；反馈使用 `emit_event(String, float)`。现有游戏状态为 enum + 单所有者直接调用，不是全局事件总线。
- `NoiseEvent/EnemyStatus/ThreatSnapshot/GuardianshipSnapshot/LevelSnapshot` **尚未实现**。后续首次落地按 `10_TECH_ARCHITECTURE.md` 字段以 Dictionary 适配既有模块，语义更新用局部信号；本轮不创建 Resource、全局类或单例。

## 4. 对照任务看板的复用矩阵

| 任务 | 分类 | 最小增量（均未在 T00 实施） |
|---|---|---|
| T00 | MODIFY | 真实映射与交接，等待人工确认 |
| S01 | NEW | A–G Area、母体触发适配、进入/退出事件及 current_zone |
| S02 | MODIFY + NEW | 复用母体扫掠；补/核对通道和真实障碍碰撞，不重建地图 |
| S03 | NEW | 遮挡、藏身/暴露规则，配合真实碰撞遮挡 |
| S04 | MODIFY + NEW | 接入既有分支/RETURN 方法，新增可达航点及导航调试 |
| F01 | MODIFY + NEW | 从 `game_loop.gd` 接入 phase/事件及目标 UI，避免双状态所有者 |
| F02 | MODIFY + NEW | 复用警报 Label/语义反馈，新增教学和路线目标门控 |
| F03 | NEW | 驱离/绕行共同推进与抗卡死；当前只有命中后重开循环 |
| E01 | NEW | 共用视觉/水声/遮挡/记忆感知 |
| E02 | MODIFY | 从 `enemy.gd` 扩展真正巡逻、接近幼体、逃离状态 |
| E03 | MODIFY | 复用距离、攻击沿、冷却、弱/强反馈，补命中/威慑判定 |
| E04 | NEW | 美洲豹实例及调查/搜索/追击/脱离 |
| G01 | MODIFY + NEW | 复用 threat_level，补幼体安全、直接威胁与压力聚合 |
| G02 | MODIFY | 复用持续追逐证据，补有限升级与上限 |
| G03 | REUSE + MODIFY | 复用 FeedbackManager→DualSenseAdapter，扩充语义，不改 HID |
| G04 | MODIFY | 复用 begin_return/抵达半径，补安全资格和可达路线 |
| I01 | NEW | 检查点/胜败/结算/重试；R 重置不能冒充检查点 |
| I02 | MODIFY + NEW | 保留原输入/运动调参；三路径与节奏待新关卡可玩后验证 |
| Q01 | REUSE + NEW | 复用三个现有软件回归入口，再按已实现阶段补最小用例 |
| Q02 | NEW | 人工完整试玩、Bug 归档与冻结，不能用冒烟代替 |

## 5. 接入风险与 S01 的具体范围

1. **母体不是 PhysicsBody3D。** 只加七个 Area 并接 `body_entered` 不会检测母体。S01 建议在新增 `Main/GameplayZones` 子树内管理专用母体 Area 探针，跟随 `MotherPlaceholder.global_transform`，使用 `area_entered/area_exited`、专用层/mask 和身份过滤；不为检测区域改造母体为 CharacterBody3D。探针仅作语义检测，不能冒充实体碰撞修复。
2. **设计坐标不能照抄。** 文档 A `(0,+32)`、F `(+23,-25)` 等超出当前 ±14m 平面，也可能超出固定镜头。S01 只在当前可演示范围增添语义锚点/可调区域，A 参照幼体实际中点；B–G 布局需用户确认，不能宣称已有对应地形、路线或遮挡。
3. **单一状态所有者。** 旧循环会 2 秒后自行激活敌人并在结束后重置；F01 以后必须协调它与关卡 phase，不能同时运行第二套竞争的导演。本轮保持原行为。
4. **S01 文件与节点边界。** 候选新增路径 `scenes/level01/gameplay_zones.tscn`、`scripts/level01/gameplay_zones.gd`（尚未创建），主场景仅增加 `GameplayZones` 实例及必要资源引用；不移动/改名旧节点，不改相机、材质、光照、驱动或母体脚本。区域 ID/尺寸/探针 mask 用 Inspector 参数；进出只在状态变化时发事件，重叠使用稳定优先级。
5. **调试沿用 F1。** S01 的 current_zone 以独立只读显示接入现有 DebugOverlay 可见性，不新增竞争的 F1 输入处理；若需改既有 UI 脚本，先明确最小 diff 是否在该任务边界内。
6. **不提前做后续内容。** S01 不做地形重建、实体障碍、NavMesh、敌人感知/新敌种、LevelDirector 或硬件升级；区域不等于 S02–S04 验收完成。T00 人工确认并由用户提交后才进入 S01，本轮未执行 S01。
7. **输入/设备约束。** InputMap 在运行时注册，不能因配置无 `[input]` 判定无键盘。5055 为单接收端口，游戏/测试须串行，双开有冲突风险。默认桥接解释器依赖本地 `.venv`，不能推断部署完成或添加依赖。硬件矩阵的历史实测不替代本轮验收。

## 6. 本轮自动验证（2026-11-04）

工作目录均为 `C:\KAIXIN\the-dark-bite`；以下 Godot 命令在获准沙箱外串行执行，无摄像头实测或手柄输出验收：

```powershell
& 'C:\Godot\Godot_v4.7.2-stable_win64_console.exe' --headless --path . --editor --import
& 'C:\Godot\Godot_v4.7.2-stable_win64_console.exe' --headless --path . --quit-after 12
& 'C:\Godot\Godot_v4.7.2-stable_win64_console.exe' --headless --path . --fixed-fps 60 --script tests/core_loop_test.gd
& 'C:\Godot\Godot_v4.7.2-stable_win64_console.exe' --headless --path . --script tests/feedback_test.gd --quit-after 300
& 'C:\Godot\Godot_v4.7.2-stable_win64_console.exe' --headless --path . --script tests/input_gateway_test.gd
```

| 检查 | 退出码 | 实际结果 |
|---|---|---|
| headless import（获准重跑） | 0 | 无错误日志，编辑器初始化完成 |
| 原 F5 主场景 12 帧 | 0 | 无错误日志 |
| CORE_LOOP_TEST | 0 | PASS，0 failures；键盘进退/转向/停止、R、模拟避障/分支、RETURN 条件、两轮循环 |
| FEEDBACK_TEST | 0 | PASS，24 checks、0 failures；语义/优先级/模拟输出/失焦停止及实际调试文本 |
| INPUT_GATEWAY_TEST | 0 | PASS，61 checks、0 failures；合成输入/超时/回退/校准/攻击沿；默认桥接 `--simulate`，未开实机摄像头 |

首次沙箱内 import 退出 **0**，但出现系统证书读取/编辑器设置保存权限错误；不能算无错通过，申请权限后同命令重跑，以上为最终结果。Python 未改，无语法检查项。核心循环避障用例使用合成查询结果，**不证明实际地形碰撞或七区导航通过**。

`13_REGRESSION.md` 本阶段只适用 **R0**：解析/运行与键盘逻辑已有自动证据；构图、编辑器 F5、F1 实际按键仍待人工。R1–R4 尚未进入对应任务阶段，不标 PASS。

Git 只读检查使用 `git -c safe.directory=C:/KAIXIN/the-dark-bite ...`（规避属主检测，不改全局配置）。最终差异检查命令：

```powershell
git -c safe.directory=C:/KAIXIN/the-dark-bite diff --check
git -c safe.directory=C:/KAIXIN/the-dark-bite diff --exit-code -- project.godot scenes scripts bridge tests
```

两项退出码均为 **0**：文档空白检查通过，入口/场景/源码/测试与基线无差异；未添加缓存或虚拟环境到版本控制。

## 7. 人工验收与最短复核

| T00 / R0 人工项 | 状态 |
|---|---|
| 打开项目 F5，灰盒/入口/相机/材质/transform 原样，编辑器无新错误 | PASS |
| 核对玩家/相机/地形/输入路径与编辑器一致 | PASS |
| 确认场景没有被删除、重命名或重建 | PASS |
| W/S 移动停止、A/D 转向、R 重置，InputGateway 继续工作 | PASS |
| F1 可显隐，运行中无持续报错/刷屏 | PASS |

1. 原工程按 F5，核对平面、母体、两幼体、敌人和镜头构图，无新增错误。
2. 按 W/S、A/D 后松开，观察进退/转向与停止；按 R 确认重置。
3. 按 F1 两次确认显隐；等待幼体警报，接近后重新按 Space，观察敌人逃离/威胁淡出。
4. 对照 Scene/Remote 树确认路径（FeedbackManager、输入子节点运行时出现）。
5. 用 GitHub Desktop 确认仅本文、`24_HANDOFF.md`、`14_TASK_TRACKER.md` 和根规则要求的 `docs/AI_HANDOFF.md` 改动；确认后由用户提交，再开始 S01。声音、手柄、摄像头本轮仍为 UNVERIFIED。
