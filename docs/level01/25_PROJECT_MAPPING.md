# 当前 Godot 项目路径映射（T00，待用户确认）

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
| 打开项目 F5，灰盒/入口/相机/材质/transform 原样，编辑器无新错误 | WAITING_FOR_USER_TEST |
| 核对玩家/相机/地形/输入路径与编辑器一致 | WAITING_FOR_USER_TEST |
| 确认场景没有被删除、重命名或重建 | WAITING_FOR_USER_TEST |
| W/S 移动停止、A/D 转向、R 重置，InputGateway 继续工作 | WAITING_FOR_USER_TEST |
| F1 可显隐，运行中无持续报错/刷屏 | WAITING_FOR_USER_TEST |

1. 原工程按 F5，核对平面、母体、两幼体、敌人和镜头构图，无新增错误。
2. 按 W/S、A/D 后松开，观察进退/转向与停止；按 R 确认重置。
3. 按 F1 两次确认显隐；等待幼体警报，接近后重新按 Space，观察敌人逃离/威胁淡出。
4. 对照 Scene/Remote 树确认路径（FeedbackManager、输入子节点运行时出现）。
5. 用 GitHub Desktop 确认仅本文、`24_HANDOFF.md`、`14_TASK_TRACKER.md` 和根规则要求的 `docs/AI_HANDOFF.md` 改动；确认后由用户提交，再开始 S01。声音、手柄、摄像头本轮仍为 UNVERIFIED。
