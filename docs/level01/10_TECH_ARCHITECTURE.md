# Godot Implementation Contract — 与现有灰盒/脚本适配

## 原则：适配已有项目，先映射再改代码
现有项目可能已有 `main.tscn`, `mother.gd`, `InputManager` 等。T00 必须先在 `25_PROJECT_MAPPING.md` 做实际对应表。下列都是**逻辑模块名**；有同等职责的已有模块应复用并在映射文件写明，不得为了满足命名重新创建平行组件。

## 推荐职责依赖图
```text
[Keyboard / Existing MediaPipe / Existing DualSense]
         │ only normalized intentions
         ▼
   InputGateway ─────► MotherController ─────► MotherBrain (RETURN)
                            │                       │
                      movement/noise                 │
                            ▼                       │
                 NoiseEmitter / CoverState           │
                            │                       │
                   PerceptionComponent ◄─────────────┘
                            │
           WeakEnemyBrain / StrongEnemyBrain
                            │ signals
                            ▼
              ThreatManager & GuardianshipManager
                            │ signals / state
                            ▼
                       LevelDirector
                        │        │
                   ObjectiveUI  FeedbackManager
                                  │ only semantic events
                              existing adapters
```

## 推荐 Godot Node 组织（不要机械照抄改掉旧节点）
```text
Level01 (Node3D)
├── ExistingEnvironment
├── GameplayZones
│   ├── NestZone (Area3D + CollisionShape3D)
│   ├── RootChannelZone
│   ├── OpenWaterZone
│   ├── AmbushZone
│   ├── ThreatBankZone
│   ├── JaguarBankZone
│   └── LeafRefugeZone
├── Waypoints (Node3D -> Marker3D nodes)
├── Actors
│   ├── Mother (CharacterBody3D)
│   ├── OffspringGroup (Node3D + Area3D)
│   ├── Tegu (CharacterBody3D)
│   └── Jaguar (CharacterBody3D)
├── LevelDirector
├── ThreatManager
├── GuardianshipManager
└── UI (CanvasLayer with start/objective/debug/end)
```

## 建议脚本边界
| 逻辑脚本 | 唯一主要责任 | 不能做什么 |
|---|---|---|
| `LevelDirector.gd` | 目标、phase、胜负、检查点 | 不负责敌人逐帧寻路；不直接发 HID 指令 |
| `MotherController.gd` | 归一化意向→角色速度/旋转/碰撞 | 不解析 UDP/摄像头/手柄驱动 |
| `MotherBrain.gd` | 接受/拒绝方向意向、避障/返回 | 不更改游戏胜利条件 |
| `PerceptionComponent.gd` | 视野、噪声、目标最后已知位置 | 不决定整个关卡阶段 |
| `EnemyBrain.gd` | 单个敌人的行为状态和动作 | 不自行宣告通关 |
| `ThreatManager.gd` | 综合直接危险和压力 | 不直接控制玩家输入 |
| `GuardianshipManager.gd` | 过度追逐、RETURN 资格条件 | 不覆盖输入适配器文件 |
| `FeedbackManager.gd` | 语义声音/触觉事件，优先级与淡出 | 不调用玩家角色变换 |
| `DebugOverlay.gd` | 只读状态、测试显示与开发快捷方式 | 正式构建中不可作弊推进关卡 |

## 核心事件/数据结构（最小合同）
```text
Intent: {side: -1|0|1, forward: -1..1, attack_pressed:bool, source:String}
NoiseEvent: {world_position:Vector3, radius:float, intensity:float, kind:StringName, emitter_id:int}
EnemyStatus: {id, state, direct_nest_threat, searching, fled, last_known_position}
ThreatSnapshot: {immediate_nest_danger:bool, mother_chased_now:bool, pressure:float}
GuardianshipSnapshot: {offspring_safety:int, excessive_pursuit:float, return_eligible:bool}
LevelSnapshot: {phase, checkpoint_id, enemy_reset_profile, mother_spawn, safety, pursuit}
```
这些是**语义合同**，具体可用 GDScript `class_name`、Resource、Dictionary 或 signals，但需要在 `25_PROJECT_MAPPING.md` 固定最终选型，避免 Agent 每一轮重新改数据结构。

## 碰撞与导航
- `CharacterBody3D` 受控运动，使用物理帧 `move_and_slide()`；不要重复乘 delta 导致帧率变化。
- `Area3D` 的 `body_entered/body_exited` 建立区域类型；设置碰撞层与 mask 并通过小测试验证。
- 视线建议 `PhysicsDirectSpaceState3D.intersect_ray` + `PhysicsRayQueryParameters3D` 或 `RayCast3D`；需要排除自身并一致使用遮挡层。
- 路径先沿已有可达航点。若已建立 NavigationRegion3D 可复用；`NavigationAgent3D` 仅提供下一个路径位置，不会自动移动实体。**禁止为了小任务重烘所有地形和 NavigationMesh**。

## 项目扩展设计要求
- 不在 `LevelDirector` 中用 `if enemy_name == "Tegu"` 写死行为，用 `is_direct_threat`/`enemy_fled` 语义。
- 不把每一个 Area3D 的 NodePath 复制到多个脚本；集中引用，必要时用 NodeGroup/导出 NodePath。
- 调试/配置参数优先 `@export` 放 Inspector，未来多敌种使用 `.tres` 定义，避免每次调参都需要 AI 修改脚本。
- 不添加大量 autoload singletons，除非已有项目统一使用且有明确好处。
- 游戏核心不依赖 Windows API，后续 Mac 需要替换的只是设备适配层。
