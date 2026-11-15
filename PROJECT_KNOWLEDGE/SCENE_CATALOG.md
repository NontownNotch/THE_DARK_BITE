# 完整场景与资源引用目录

- Document ID: PK-SCENES
- 标题：完整场景与资源引用目录
- 文档版本：1.0
- 设计状态：UNKNOWN
- 实现状态：IMPLEMENTED
- 权威状态：静态实现事实，非设计批准
- 证据来源：9份tscn原文；evidence/scene_structure.json
- 最后验证的 Git commit：296df9b2b67526bdf9a038cf0c8d9099790445b5
- 最后验证日期：2026-11-15（Asia/Hong_Kong）
- 相关模块：世界/表现/测试
- 状态对象：本页调查/记录产物，不代表游戏功能已完成
- 验证状态：事实来源和运行/人工限制分别见正文与VALIDATION

## 全部文本场景

原始节点声明、行号、外部资源、序列化连接见 evidence/scene_structure.json。所有9个文本场景均已解析。GLB场景节点只能由导入后的运行树补充，不把二进制名当骨架或动画证据。

### experiments/dualsense_test.tscn

节点声明1；外部引用1；序列化signal连接0；文本Animation资源0。

外部引用：

- L3 `[ext_resource type="Script" path="res://experiments/dualsense_test.gd" id="1_test"]`

节点：

- L5 `[node name="DualSenseTest" type="Control"]`

### scenes/HapticLab.tscn

节点声明1；外部引用3；序列化signal连接0；文本Animation资源0。

外部引用：

- L3 `[ext_resource type="Script" path="res://scripts/ui/haptic_lab.gd" id="1"]`
- L4 `[ext_resource type="Script" path="res://scripts/feedback/haptic_texture.gd" id="2"]`
- L5 `[ext_resource type="Script" path="res://scripts/feedback/haptic_composer.gd" id="3"]`

节点：

- L44 `[node name="HapticLab" type="Control"]`

### scenes/level01/cover_dressing.tscn

节点声明353；外部引用0；序列化signal连接0；文本Animation资源0。

外部引用：


节点（前40；全部节点见JSON，避免数千行地形淹没职责）：

- L486 `[node name="S03Cover" type="Node3D" unique_id=169524390]`
- L488 `[node name="B_ShadedChannel" type="Node3D" parent="." unique_id=589915677]`
- L490 `[node name="Tree_00_Overhang" type="Node3D" parent="B_ShadedChannel" unique_id=357714916]`
- L494 `[node name="CanopyBough" type="StaticBody3D" parent="B_ShadedChannel/Tree_00_Overhang" unique_id=1440455501]`
- L499 `[node name="Wood" type="MeshInstance3D" parent="B_ShadedChannel/Tree_00_Overhang/CanopyBough" unique_id=1788557920]`
- L503 `[node name="Solid" type="CollisionShape3D" parent="B_ShadedChannel/Tree_00_Overhang/CanopyBough" unique_id=2088826426]`
- L506 `[node name="CrownBranch_0" type="StaticBody3D" parent="B_ShadedChannel/Tree_00_Overhang" unique_id=37173376]`
- L511 `[node name="Wood" type="MeshInstance3D" parent="B_ShadedChannel/Tree_00_Overhang/CrownBranch_0" unique_id=85914738]`
- L515 `[node name="Solid" type="CollisionShape3D" parent="B_ShadedChannel/Tree_00_Overhang/CrownBranch_0" unique_id=2022064488]`
- L518 `[node name="WaterRoofFronds_0" type="MeshInstance3D" parent="B_ShadedChannel/Tree_00_Overhang" unique_id=1848896250]`
- L523 `[node name="CrownBranch_1" type="StaticBody3D" parent="B_ShadedChannel/Tree_00_Overhang" unique_id=333359038]`
- L528 `[node name="Wood" type="MeshInstance3D" parent="B_ShadedChannel/Tree_00_Overhang/CrownBranch_1" unique_id=938681556]`
- L532 `[node name="Solid" type="CollisionShape3D" parent="B_ShadedChannel/Tree_00_Overhang/CrownBranch_1" unique_id=1205112893]`
- L535 `[node name="WaterRoofFronds_1" type="MeshInstance3D" parent="B_ShadedChannel/Tree_00_Overhang" unique_id=992623985]`
- L540 `[node name="CrownBranch_2" type="StaticBody3D" parent="B_ShadedChannel/Tree_00_Overhang" unique_id=55697211]`
- L545 `[node name="Wood" type="MeshInstance3D" parent="B_ShadedChannel/Tree_00_Overhang/CrownBranch_2" unique_id=475221160]`
- L549 `[node name="Solid" type="CollisionShape3D" parent="B_ShadedChannel/Tree_00_Overhang/CrownBranch_2" unique_id=20639940]`
- L552 `[node name="WaterRoofFronds_2" type="MeshInstance3D" parent="B_ShadedChannel/Tree_00_Overhang" unique_id=349951474]`
- L557 `[node name="CrownBranch_3" type="StaticBody3D" parent="B_ShadedChannel/Tree_00_Overhang" unique_id=1469506185]`
- L562 `[node name="Wood" type="MeshInstance3D" parent="B_ShadedChannel/Tree_00_Overhang/CrownBranch_3" unique_id=960044177]`
- L566 `[node name="Solid" type="CollisionShape3D" parent="B_ShadedChannel/Tree_00_Overhang/CrownBranch_3" unique_id=1768154055]`
- L569 `[node name="WaterRoofFronds_3" type="MeshInstance3D" parent="B_ShadedChannel/Tree_00_Overhang" unique_id=1167423490]`
- L574 `[node name="BankCrown_0" type="MeshInstance3D" parent="B_ShadedChannel/Tree_00_Overhang" unique_id=197389969]`
- L579 `[node name="BankCrown_1" type="MeshInstance3D" parent="B_ShadedChannel/Tree_00_Overhang" unique_id=2104065496]`
- L584 `[node name="BankCrown_2" type="MeshInstance3D" parent="B_ShadedChannel/Tree_00_Overhang" unique_id=1979570623]`
- L589 `[node name="ShoreFern_00_00" type="MeshInstance3D" parent="B_ShadedChannel" unique_id=1730785136]`
- L594 `[node name="ShoreFern_00_01" type="MeshInstance3D" parent="B_ShadedChannel" unique_id=1144301466]`
- L599 `[node name="ShoreFern_00_04" type="MeshInstance3D" parent="B_ShadedChannel" unique_id=1494034133]`
- L604 `[node name="ShoreFern_00_07" type="MeshInstance3D" parent="B_ShadedChannel" unique_id=2068330131]`
- L609 `[node name="ShoreFern_00_09" type="MeshInstance3D" parent="B_ShadedChannel" unique_id=411471010]`
- L614 `[node name="Tree_01_Overhang" type="Node3D" parent="B_ShadedChannel" unique_id=564193356]`
- L618 `[node name="CanopyBough" type="StaticBody3D" parent="B_ShadedChannel/Tree_01_Overhang" unique_id=330312462]`
- L623 `[node name="Wood" type="MeshInstance3D" parent="B_ShadedChannel/Tree_01_Overhang/CanopyBough" unique_id=1917061965]`
- L627 `[node name="Solid" type="CollisionShape3D" parent="B_ShadedChannel/Tree_01_Overhang/CanopyBough" unique_id=127848995]`
- L630 `[node name="CrownBranch_0" type="StaticBody3D" parent="B_ShadedChannel/Tree_01_Overhang" unique_id=1955665379]`
- L635 `[node name="Wood" type="MeshInstance3D" parent="B_ShadedChannel/Tree_01_Overhang/CrownBranch_0" unique_id=1781478074]`
- L639 `[node name="Solid" type="CollisionShape3D" parent="B_ShadedChannel/Tree_01_Overhang/CrownBranch_0" unique_id=1945502720]`
- L642 `[node name="WaterRoofFronds_0" type="MeshInstance3D" parent="B_ShadedChannel/Tree_01_Overhang" unique_id=1445613774]`
- L647 `[node name="CrownBranch_1" type="StaticBody3D" parent="B_ShadedChannel/Tree_01_Overhang" unique_id=1736461925]`
- L652 `[node name="Wood" type="MeshInstance3D" parent="B_ShadedChannel/Tree_01_Overhang/CrownBranch_1" unique_id=586418829]`

### scenes/level01/gameplay_zones.tscn

节点声明19；外部引用2；序列化signal连接0；文本Animation资源0。

外部引用：

- L3 `[ext_resource type="Script" path="res://scripts/level01/gameplay_zones.gd" id="1_manager"]`
- L4 `[ext_resource type="Script" path="res://scripts/level01/semantic_zone.gd" id="2_zone"]`

节点：

- L30 `[node name="GameplayZones" type="Node3D"]`
- L33 `[node name="MotherProbe" type="Area3D" parent="."]`
- L38 `[node name="CollisionShape3D" type="CollisionShape3D" parent="MotherProbe"]`
- L41 `[node name="NestZone" type="Area3D" parent="."]`
- L50 `[node name="CollisionShape3D" type="CollisionShape3D" parent="NestZone"]`
- L53 `[node name="RootChannelZone" type="Area3D" parent="."]`
- L66 `[node name="CollisionShape3D" type="CollisionShape3D" parent="RootChannelZone"]`
- L69 `[node name="OpenWaterZone" type="Area3D" parent="."]`
- L81 `[node name="CollisionShape3D" type="CollisionShape3D" parent="OpenWaterZone"]`
- L84 `[node name="AmbushZone" type="Area3D" parent="."]`
- L96 `[node name="CollisionShape3D" type="CollisionShape3D" parent="AmbushZone"]`
- L99 `[node name="ThreatBankZone" type="Area3D" parent="."]`
- L108 `[node name="CollisionShape3D" type="CollisionShape3D" parent="ThreatBankZone"]`
- L111 `[node name="JaguarBankZone" type="Area3D" parent="."]`
- L120 `[node name="CollisionShape3D" type="CollisionShape3D" parent="JaguarBankZone"]`
- L123 `[node name="LeafRefugeZone" type="Area3D" parent="."]`
- L135 `[node name="CollisionShape3D" type="CollisionShape3D" parent="LeafRefugeZone"]`
- L138 `[node name="ZoneDebug" type="CanvasLayer" parent="."]`
- L141 `[node name="Status" type="Label" parent="ZoneDebug"]`

### scenes/level01/jaguar_territory.tscn

节点声明2；外部引用3；序列化signal连接0；文本Animation资源0。

外部引用：

- L3 `[ext_resource type="Script" path="res://scripts/level01/jaguar_territory_map.gd" id="1_map"]`
- L4 `[ext_resource type="Script" path="res://scripts/level01/jaguar_territory_zone.gd" id="2_zone"]`
- L5 `[ext_resource type="Script" path="res://scripts/level01/jaguar_territory_debug.gd" id="3_debug"]`

节点：

- L86 `[node name="JaguarTerritory" type="Node3D"]`
- L90 `[node name="TerritoryDebug" type="Node3D" parent="."]`

### scenes/level01/terrain.tscn

节点声明3813；外部引用1；序列化signal连接0；文本Animation资源0。

外部引用：

- L3 `[ext_resource type="PackedScene" path="res://scenes/level01/cover_dressing.tscn" id="1_s03_cover"]`

节点（前40；全部节点见JSON，避免数千行地形淹没职责）：

- L18911 `[node name="TerrainRoot" type="Node3D" unique_id=46942457]`
- L18935 `[node name="Water" type="Node3D" parent="." unique_id=521053013]`
- L18937 `[node name="FloodWater_NoCollision" type="MeshInstance3D" parent="Water" unique_id=1034416959]`
- L18942 `[node name="Banks" type="Node3D" parent="." unique_id=1567081891]`
- L18944 `[node name="A_NestShallow" type="MeshInstance3D" parent="Banks" unique_id=469343440]`
- L18948 `[node name="G_ShallowBasin" type="MeshInstance3D" parent="Banks" unique_id=1432321217]`
- L18952 `[node name="Shore_02_07_37" type="StaticBody3D" parent="Banks" unique_id=979716939]`
- L18956 `[node name="SolidBank0" type="CollisionShape3D" parent="Banks/Shore_02_07_37" unique_id=895292011]`
- L18959 `[node name="Surface1" type="MeshInstance3D" parent="Banks/Shore_02_07_37" unique_id=1101981812]`
- L18963 `[node name="SolidBank2" type="CollisionShape3D" parent="Banks/Shore_02_07_37" unique_id=382633985]`
- L18966 `[node name="Surface3" type="MeshInstance3D" parent="Banks/Shore_02_07_37" unique_id=1833983303]`
- L18970 `[node name="SolidBank4" type="CollisionShape3D" parent="Banks/Shore_02_07_37" unique_id=892607034]`
- L18973 `[node name="Surface5" type="MeshInstance3D" parent="Banks/Shore_02_07_37" unique_id=1216677038]`
- L18977 `[node name="Shore_02_08_38" type="StaticBody3D" parent="Banks" unique_id=1222818406]`
- L18981 `[node name="SolidBank0" type="CollisionShape3D" parent="Banks/Shore_02_08_38" unique_id=867933894]`
- L18984 `[node name="Surface1" type="MeshInstance3D" parent="Banks/Shore_02_08_38" unique_id=1569097080]`
- L18988 `[node name="SolidBank2" type="CollisionShape3D" parent="Banks/Shore_02_08_38" unique_id=1989691582]`
- L18991 `[node name="Surface3" type="MeshInstance3D" parent="Banks/Shore_02_08_38" unique_id=533545309]`
- L18995 `[node name="SolidBank4" type="CollisionShape3D" parent="Banks/Shore_02_08_38" unique_id=691960608]`
- L18998 `[node name="Surface5" type="MeshInstance3D" parent="Banks/Shore_02_08_38" unique_id=102452807]`
- L19002 `[node name="SolidBank6" type="CollisionShape3D" parent="Banks/Shore_02_08_38" unique_id=1141177680]`
- L19005 `[node name="Surface7" type="MeshInstance3D" parent="Banks/Shore_02_08_38" unique_id=1179301259]`
- L19009 `[node name="Shore_02_08_39" type="StaticBody3D" parent="Banks" unique_id=1417960142]`
- L19013 `[node name="SolidBank0" type="CollisionShape3D" parent="Banks/Shore_02_08_39" unique_id=2102173681]`
- L19016 `[node name="Surface1" type="MeshInstance3D" parent="Banks/Shore_02_08_39" unique_id=899636077]`
- L19020 `[node name="SolidBank2" type="CollisionShape3D" parent="Banks/Shore_02_08_39" unique_id=400512761]`
- L19023 `[node name="Surface3" type="MeshInstance3D" parent="Banks/Shore_02_08_39" unique_id=955042479]`
- L19027 `[node name="SolidBank4" type="CollisionShape3D" parent="Banks/Shore_02_08_39" unique_id=651641440]`
- L19030 `[node name="Surface5" type="MeshInstance3D" parent="Banks/Shore_02_08_39" unique_id=1835133632]`
- L19034 `[node name="SolidBank6" type="CollisionShape3D" parent="Banks/Shore_02_08_39" unique_id=1935786218]`
- L19037 `[node name="Surface7" type="MeshInstance3D" parent="Banks/Shore_02_08_39" unique_id=1541978810]`
- L19041 `[node name="SolidBank8" type="CollisionShape3D" parent="Banks/Shore_02_08_39" unique_id=1316541714]`
- L19044 `[node name="Surface9" type="MeshInstance3D" parent="Banks/Shore_02_08_39" unique_id=479684995]`
- L19048 `[node name="SolidBank10" type="CollisionShape3D" parent="Banks/Shore_02_08_39" unique_id=1014399634]`
- L19051 `[node name="Surface11" type="MeshInstance3D" parent="Banks/Shore_02_08_39" unique_id=478759232]`
- L19055 `[node name="SolidBank12" type="CollisionShape3D" parent="Banks/Shore_02_08_39" unique_id=1184971311]`
- L19058 `[node name="Surface13" type="MeshInstance3D" parent="Banks/Shore_02_08_39" unique_id=2017326564]`
- L19062 `[node name="SolidBank14" type="CollisionShape3D" parent="Banks/Shore_02_08_39" unique_id=611093830]`
- L19065 `[node name="Surface15" type="MeshInstance3D" parent="Banks/Shore_02_08_39" unique_id=1674754954]`
- L19069 `[node name="SolidBank16" type="CollisionShape3D" parent="Banks/Shore_02_08_39" unique_id=265069844]`

### scenes/main.tscn

节点声明19；外部引用11；序列化signal连接0；文本Animation资源0。

外部引用：

- L3 `[ext_resource type="Script" uid="uid://m8iamoquaywu" path="res://scripts/ui/debug_overlay.gd" id="1_debug_overlay"]`
- L4 `[ext_resource type="Script" uid="uid://b6k0qtq5pxf6" path="res://scripts/core/game_loop.gd" id="2_loop"]`
- L5 `[ext_resource type="Script" uid="uid://bog08xifuthxk" path="res://scripts/core/input_gateway.gd" id="3_input"]`
- L6 `[ext_resource type="Script" uid="uid://suq8tk5n7jvt" path="res://scripts/behavior/mother.gd" id="4_mother"]`
- L7 `[ext_resource type="Script" uid="uid://3mpdxe8vvm4a" path="res://scripts/behavior/enemy.gd" id="5_enemy"]`
- L8 `[ext_resource type="PackedScene" path="res://scenes/level01/terrain.tscn" id="6_terrain"]`
- L9 `[ext_resource type="PackedScene" path="res://scenes/level01/gameplay_zones.tscn" id="7_zones"]`
- L10 `[ext_resource type="Script" uid="uid://bda7td06tt8ar" path="res://scripts/level01/camera_rig.gd" id="8_camera"]`
- L11 `[ext_resource type="Script" uid="uid://dqw5lvu3t7lmw" path="res://scripts/behavior/animal_visual.gd" id="9_visual"]`
- L12 `[ext_resource type="PackedScene" uid="uid://cqo6j4sybil8j" path="res://assets/models/animals/black_caiman/black_caiman_placeholder.glb" id="10_caiman"]`
- L13 `[ext_resource type="PackedScene" uid="uid://bhuwqx827lynd" path="res://assets/models/animals/tegu/tegu_placeholder.glb" id="11_tegu"]`

节点：

- L39 `[node name="Main" type="Node3D" unique_id=304207712]`
- L42 `[node name="InputGateway" type="Node" parent="." unique_id=730510528]`
- L45 `[node name="Ground" type="MeshInstance3D" parent="." unique_id=775399890]`
- L50 `[node name="MotherPlaceholder" type="MeshInstance3D" parent="." unique_id=1924977433]`
- L57 `[node name="VisualRoot" type="Node3D" parent="MotherPlaceholder" unique_id=1312499461]`
- L66 `[node name="AnimalModel" parent="MotherPlaceholder/VisualRoot" unique_id=218871249 instance=ExtResource("10_caiman")]`
- L68 `[node name="Offspring1Placeholder" type="MeshInstance3D" parent="." unique_id=1967759681]`
- L73 `[node name="Offspring2Placeholder" type="MeshInstance3D" parent="." unique_id=819342624]`
- L78 `[node name="EnemyPlaceholder" type="MeshInstance3D" parent="." unique_id=1057781231]`
- L85 `[node name="VisualRoot" type="Node3D" parent="EnemyPlaceholder" unique_id=880067372]`
- L95 `[node name="AnimalModel" parent="EnemyPlaceholder/VisualRoot" unique_id=1195396504 instance=ExtResource("11_tegu")]`
- L97 `[node name="OffspringWarning" type="Label3D" parent="." unique_id=1215368]`
- L104 `[node name="MainCamera" type="Camera3D" parent="." unique_id=1786342611]`
- L108 `[node name="Sun" type="DirectionalLight3D" parent="." unique_id=805261609]`
- L112 `[node name="DebugOverlay" type="CanvasLayer" parent="." unique_id=896033820]`
- L115 `[node name="TerrainRoot" parent="." unique_id=1063259464 instance=ExtResource("6_terrain")]`
- L117 `[node name="GameplayZones" parent="." unique_id=1967795729 instance=ExtResource("7_zones")]`
- L119 `[node name="CameraRig" type="Node3D" parent="." unique_id=350855201]`
- L122 `[node name="SpringArm3D" type="SpringArm3D" parent="CameraRig" unique_id=807297180]`

### scenes/tests/jaguar_territory_test.tscn

节点声明5；外部引用2；序列化signal连接0；文本Animation资源0。

外部引用：

- L3 `[ext_resource type="Script" path="res://scripts/level01/jaguar_territory_test.gd" id="1_test"]`
- L4 `[ext_resource type="PackedScene" path="res://scenes/level01/jaguar_territory.tscn" id="2_territory"]`

节点：

- L6 `[node name="JaguarTerritoryTest" type="Node3D"]`
- L9 `[node name="JaguarTerritory" parent="." instance=ExtResource("2_territory")]`
- L11 `[node name="Overview" type="Camera3D" parent="."]`
- L18 `[node name="UI" type="CanvasLayer" parent="."]`
- L20 `[node name="Status" type="Label" parent="UI"]`

### scenes/tests/perception_test.tscn

节点声明16；外部引用7；序列化signal连接0；文本Animation资源0。

外部引用：

- L3 `[ext_resource type="Script" path="res://scripts/level01/perception_test.gd" id="1"]`
- L4 `[ext_resource type="PackedScene" path="res://scenes/level01/terrain.tscn" id="2"]`
- L5 `[ext_resource type="PackedScene" path="res://scenes/level01/gameplay_zones.tscn" id="3"]`
- L6 `[ext_resource type="Script" path="res://scripts/behavior/mother.gd" id="4"]`
- L7 `[ext_resource type="Script" path="res://scripts/core/input_gateway.gd" id="5"]`
- L8 `[ext_resource type="Script" path="res://scripts/level01/perception_component.gd" id="6"]`
- L9 `[ext_resource type="Script" path="res://scripts/level01/noise_emitter.gd" id="7"]`

节点：

- L32 `[node name="PerceptionTest" type="Node3D"]`
- L35 `[node name="TerrainFixture" parent="." instance=ExtResource("2")]`
- L37 `[node name="MotherPlaceholder" type="MeshInstance3D" parent="."]`
- L43 `[node name="InputGateway" type="Node" parent="."]`
- L46 `[node name="Observer" type="StaticBody3D" parent="."]`
- L51 `[node name="Mesh" type="MeshInstance3D" parent="Observer"]`
- L55 `[node name="CollisionShape3D" type="CollisionShape3D" parent="Observer"]`
- L58 `[node name="PerceptionComponent" type="Node" parent="Observer"]`
- L61 `[node name="NoiseEmitter" type="Node" parent="."]`
- L64 `[node name="DebugOverlay" type="CanvasLayer" parent="."]`
- L67 `[node name="Panel" type="PanelContainer" parent="DebugOverlay"]`
- L71 `[node name="Status" type="Label" parent="DebugOverlay/Panel"]`
- L74 `[node name="GameplayZones" parent="." instance=ExtResource("3")]`
- L77 `[node name="Camera" type="Camera3D" parent="."]`
- L82 `[node name="Sun" type="DirectionalLight3D" parent="."]`
- L86 `[node name="Water" type="MeshInstance3D" parent="."]`

