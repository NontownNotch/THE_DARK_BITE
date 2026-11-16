# 第五阶段：Godot真实技术架构

## 2026-11-17当前审计增量（下方旧Jaguar/未接描述为历史）

真实Main现由GameLoop动态实例化`scenes/level01/jaguar_actor.tscn`，J09 StealthHealth/J10 Bypass/J11 JaguarIntegration均已接生产；旧Jaguar只保留隔离测试。Director已接有效死亡/存活绕过→THREAT_FADING→原Mother.begin_return→实际到达COMPLETE，搜索结束只作诊断。旧弱敌pursuit_return_enabled=false不阻断J11独立回归链。母体/弱敌/豹仍MeshInstance3D根，新CharacterBody/Motor只为后续方案。

精确路径、方法签名、运行时connect、根位姿写入者及当前单帧顺序见[动物系统审计](../docs/TDB_ANIMAL_SYSTEM_PLAN/BASELINE.md)与systems/flow、encounters IMPLEMENTATION顶部增量。P00.2已完成Blender有效蒙皮尺寸/真实窄渠物理采样；现有模型经用户确认均为占位，P02负责新资产筛选。无游戏架构/参数修改，视觉/完整路线/硬件未获本轮验收。下方2026-11-15图及旧状态表不能用于否定本段当前事实。

- Document ID: PK-P05
- 标题：第五阶段：Godot真实技术架构
- 文档版本：1.0
- 设计状态：UNKNOWN（本文为实现事实，不批准玩法）
- 实现状态：IMPLEMENTED（调查文档）
- 权威状态：当前源码和资源的可复核描述
- 证据来源：当前脚本/场景、evidence/script_symbols.json、scene_structure.json、只读调查报告
- 最后验证的 Git commit：296df9b2b67526bdf9a038cf0c8d9099790445b5
- 最后验证日期：2026-11-15（Asia/Hong_Kong）
- 相关模块：全项目技术结构
- 状态对象：本页调查/记录产物，不代表游戏功能已完成
- 验证状态：事实来源和运行/人工限制分别见正文与VALIDATION

## 组合方式

project.godot只有application/rendering设置：入口res://scenes/main.tscn，GL Compatibility，无Autoload、无序列化InputMap。所谓“全局管理器”实际是Main运行时添加的普通子节点。输入动作由InputGateway._ready动态添加。

Main根脚本GameLoop是组合根，按具体节点名找到MotherPlaceholder、EnemyPlaceholder、GameplayZones等。母体与弱敌直接挂在MeshInstance3D上，形状查询负责移动；不能照旧技术参考误写成CharacterBody3D。

### 磁盘主场景

~~~text
Main [game_loop]
├─ InputGateway [input_gateway]
├─ Ground
├─ MotherPlaceholder [mother]
│  └─ VisualRoot [animal_visual] → AnimalModel(GLB)
├─ Offspring1Placeholder / Offspring2Placeholder
├─ EnemyPlaceholder [enemy]
│  └─ VisualRoot [animal_visual] → AnimalModel(GLB)
├─ OffspringWarning
├─ MainCamera / Sun / DebugOverlay
├─ TerrainRoot (terrain.tscn → cover_dressing.tscn)
├─ GameplayZones (gameplay_zones.tscn)
└─ CameraRig → SpringArm3D
~~~

运行时InputGateway加PoseReceiver/DualSenseAdapter；GameLoop加LevelDirector、ObjectiveUI、FeedbackManager、NoiseEmitter、旧Jaguar、CombatResolver。母体加内部Waypoints；敌人加Perception，旧Jaguar加JaguarMotion；CameraRig将MainCamera重挂至SpringArm。DebugOverlay另外建立PosePreview层。完整静态节点和引用见SCENE_CATALOG及JSON；静态节点声明不是实例展开总数。

### 数据与控制流

~~~mermaid
flowchart LR
  PY["Python 摄像头与推理"] -->|UDP v3| PR["PoseReceiver"]
  PR --> IG["InputGateway"]
  DS["DualSenseAdapter"] --> IG
  KB["键盘"] --> IG
  IG -->|意向| GL["GameLoop"]
  GL --> MO["Mother"]
  GL --> CO["CombatResolver"]
  GL --> DI["LevelDirector"]
  GL --> NO["NoiseEmitter"]
  NO --> PE["Enemy / Jaguar Perception"]
  CO --> EN["Tegu / 旧Jaguar"]
  EN -->|语义结果| GL
  DI --> UI["ObjectiveUI"]
  GL --> FM["FeedbackManager"]
  DI --> FM
  FM --> DS
  DS --> TB["Python HID / PCM桥"]
  ZO["GameplayZones"] --> GL
  MO --> WP["Waypoints / 物理扫掠"]
  IG -->|观察信号| CA["CameraRig"]
~~~

图中反馈输出与输入读取是Adapter不同接口。PoseReceiver另外只读Mother.returning，发动态中立上下文给Python；这是一条已存在的跨层观察例外。DebugOverlay的HTTP JPEG预览独立于UDP，不参与运动就绪判定。J01 TerritoryMap没有连接这条Main生产链。

## 单物理帧顺序

GameLoop先read_intent并更新扳机可攻击/释放条件。INTRO只推进不允许攻击的Combat后返回；LEARN移动母体、记录教学意向/距离、更新环境反馈后返回。

正常遭遇：弱敌advance → 母体advance → 按实际位移发噪声 → 旧Jaguar.advance → Combat.advance → 处理新攻击/缓存攻击请求 → 返回/追逐检测 → 更新警报、区域、Director → 反馈。攻击请求进入前摇后在后续有效帧做距离/朝向/遮挡判定，不是按键直接伤害。

## 状态所有权

| 所有者 | 管理什么 | 不能混同 |
|---|---|---|
| GameLoop.State | GUARD/ALERT/APPROACH/DISENGAGE/RETURN；循环计数 | 不是关卡全部phase |
| LevelDirector.Phase | 教学、弱敌结算、强敌遭遇、目标文字 | COMPLETE/FAILED仅枚举未接通 |
| Mother | 转向/局部移动/返回/短动作 | 不读原始硬件 |
| Enemy | 泰加蜥局部行为及退出证明 | 不直接决定关卡通关 |
| Jaguar | 旧强敌七状态 | 不等于新领地方案 |
| CombatResolver | READY/WINDUP/ACTIVE/RECOVERY | 不管理敌人寻路 |
| PerceptionComponent | 视觉/听觉证据和记忆 | 不移动角色 |
| InputGateway | 模式、校准门控、攻击/急转重武装 | 不管理游戏进度 |
| FeedbackManager | 反馈优先级与语义输出 | 不判定命中或守护结局 |

## 引用、信号、动画、存档

9个文本场景无序列化signal connection；主要连接在_ready中，见INTERFACES。资源使用preload/new、tscn实例与内嵌Resource；J01七区数据在领地场景内。没有Autoload事件总线、数据库、全局DI、NavMesh或addons。

AnimalVisual是@tool展示层，鳄无动画；蜥蜴GLB有3片段但运行时AnimationPlayer禁用。没有独立Shader源码，地形使用StandardMaterial3D。镜头与敌人感知相互独立，镜头不会把敌人的位置作为构图依据。

没有生产游戏场景切换、存档落盘、世界检查点或完整Outcome UI。Director snapshot仅保存早期phase/教学统计，restore不重建世界。R是现有整关重置：弱敌移除后由运行时PackedScene模板重建，保留原场景配置；不是读取存档。

## 耦合与维护边界

生产依赖Main兄弟节点路径；J01直接读取Waypoints._points/_links/_surface和Terrain宽度metadata；PoseReceiver依赖Mother.returning。它们是现有事实，未来改接口时须同步测试。超过约200行的母体、弱敌、网关、相机等作为维护风险记录，本任务不拆分、不重构。

