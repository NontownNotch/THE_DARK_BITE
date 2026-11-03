# 任务看板（一次仅执行一个 ID）

状态：`TODO / IN_PROGRESS / WAITING_TEST / PASS / BLOCKED / DEFERRED`；**默认全部 TODO，不能因为灰盒已经搭好就认为空间测试全过**。

| ID | 类别 | 交付目标 | 依赖 | 人工闸门测试 | 状态 |
|---|---|---|---|---|---|
| T00 | 审计 | 把已有灰盒/脚本映射到新关卡，不改场景 | 无 | MAPPING 被人确认 | PASS |
| S00A | 地形 | 扩大水域/高差/三泥洲两泥脊/闭合外围 | T00 | 03A §4 人工闸门 | PASS |
| S00B | 地形 | 细窄B/水系回环/主要根木掩体 | S00A | 03A §5 | PASS |
| S00C | 地形 | 地貌层次/全周边与镜头验收 | S00B | 03A §6 | PASS |
| S01 | 空间 | 7区语义锚点/Area/区域进入事件 | S00C | S06 | PASS |
| S02 | 空间 | 现有路线连通性、碰撞/卡死修复 | S01 | S01–S03 | TODO |
| S03 | 空间 | 藏身、遮挡、暴露区差异 | S02 | S04–S05、P01 | TODO |
| S04 | 空间 | 返航/敌人可达航点、导航 debug | S02 | S07、X03 | TODO |
| F01 | 流程 | LevelDirector 基础状态、目标 UI 与事件 | S01 | F01、F02 | TODO |
| F02 | 流程 | 巢穴教学/幼体警报/路线目标 | F01,S03 | F01–F03 | TODO |
| F03 | 流程 | 驱离/绕行都可推进、阶段抗卡死 | F02,E02 | F04–F05 | TODO |
| E01 | 敌人 | 共用视觉/水声/记忆感知 | S03 | P01–P06 | TODO |
| E02 | 敌人 | 泰加蜥巡游→接近幼体→逃离 | E01,F02 | E01–E02 | TODO |
| E03 | 敌人 | 短距离攻击/威慑与受击判定 | E02 | E03–E04 | TODO |
| E04 | 敌人 | 美洲豹调查→搜索→追击→脱离 | E01,S04,F03 | E05–E07 | TODO |
| G01 | 守护 | 幼体安全与直接威胁/压力 | F03,E04 | G01–G02 | TODO |
| G02 | 守护 | 过度追杀识别与有限威胁升级 | G01 | G03–G04 | TODO |
| G03 | 守护 | 感知关注/语义音效和触觉接口 | G01 | G05 | TODO |
| G04 | 守护 | 安全条件、自主返回、可理解动作 | G01,S04,G03 | G06–G10 | TODO |
| I01 | 整合 | 完整关卡阶段/检查点/结算/重试 | F03,E04,G04 | F06–F09、X01–X05 | TODO |
| I02 | 整合 | 三条路径+节奏+数值调整 | I01,G02 | 全部主流程 3 次 | TODO |
| Q01 | 验收 | 自动冒烟/日志与手动回归 | 各阶段持续 | `12`, `13` | TODO |
| Q02 | 验收 | 无讲解试玩、Bug 归档与冻结 | I02,Q01 | 无 P0 阻断/能从头玩到结算 | TODO |

## 分块里程碑

### S01 当前交付（2026-11-04；IN_PROGRESS / WAITING_TEST）

用户已验收S00C，本轮仅执行`prompts/level01/S01_ZONES.md`；按24_HANDOFF紧凑版锚点落地，没有实施S02及后续任务。

五个主要实现/测试文件（Godot另生成三个脚本`.uid`）：

1. `scenes/main.tscn`：仅新增`7_zones`资源引用及`Main/GameplayZones`实例；原节点/transform/材质/相机/灯光逐行保留。
2. `scenes/level01/gameplay_zones.tscn`：七个原生Area3D、独立BoxShape3D、MotherProbe及只读调试显示。
3. `scripts/level01/gameplay_zones.gd`：跟随真实母体；精确探针身份过滤；对完整重叠集合做差后发送语义事件。
4. `scripts/level01/semantic_zone.gd`：Inspector区域ID/优先级、可选青蓝调试体、尺寸同步。
5. `tests/zones_test.gd`：真实F5场景/物理触发专项；实例UDP端口0，生产5055不改。

另更新`docs/AI_HANDOFF.md`、`24_HANDOFF.md`及本看板。地形、母体行为、game_loop、输入、反馈、UI原脚本、project.godot、Python及依赖均无差异；无commit/push/分支操作。下方S00C节保留历史交付记录，已由用户验收，当前进度以本节与24_HANDOFF为准。

**Inspector与节点**：打开`gameplay_zones.tscn`，各区`CollisionShape3D > Shape > Size`调体积；Area自身`Collision > Mask`调触发层，`zone_priority`调重叠首选。根`mother_path`指向现有母体；`probe_layer=2`与七区mask=2匹配。区layer=0/monitorable=false，不参与母体mask=1实体扫掠。MotherProbe为monitoring=false/monitorable=true/mask=0，Shape尺寸1.6×0.55×2.8，跟随完整global_transform；更换模型时人工同步探针Shape，不改变母体类型/运动。

| 节点 / ID | 中心X/Y/Z | Size X/Y/Z | zone_priority |
|---|---|---|---|
| NestZone / A | -0.5 / 0 / 5 | 22 / 5 / 19 | 40 |
| RootChannelZone / B | -25 / 0 / -17 | 28 / 5 / 36 | 10 |
| OpenWaterZone / C | 21 / 0 / -17 | 30 / 5 / 38 | 10 |
| AmbushZone / D | -1 / 0 / -32 | 40 / 5 / 14 | 20 |
| ThreatBankZone / E | -10 / 1 / -50 | 25 / 8 / 20 | 30 |
| JaguarBankZone / F | 24 / 1.5 / -46 | 24 / 10 / 22 | 30 |
| LeafRefugeZone / G | -27 / 0 / 0 | 24 / 5 / 14 | 30 |

E/F包含岸上锚点和水边接近点，不要求母体登岸。B/C为包络盒，不是地形精确轮廓；连接空段可显示NONE，部分岸体可在体积内，不产生藏身/安全/感知效果。重叠最高优先级胜出，同级按ID字母序，与遍历顺序无关。根信号为`zone_entered(zone_id:String, actor:Node3D)`、`zone_exited(zone_id:String, actor:Node3D)`、`current_zone_changed(previous_zone:String, next_zone:String)`，仅状态变化发出，不逐帧打印。前两者仅传真实母体，其他同层Area/PhysicsBody不会冒充母体。物理重叠缓存有数帧延迟，R/瞬移后等待约3物理帧；专项每定位等待6帧，不验证高速跨越整个体积的连续检测。

默认debug关闭；根`debug_volumes`控制全部，单区`debug_visible`可独立控制。编辑器看单区、运行时Remote看根开关；仅生成无碰撞辅助网格，不保存/重建地图。左下Label显示current_zone/全部overlaps/进出及变化计数，复用原`DebugOverlay.visible`，没有第二套F1输入处理。

**自动结果**：zones_test **86 checks / 0 failures**：A–G实际锚点、E/F水边、B/G及B/D重叠、停留120帧无重复、反转遍历稳定、同层非母体Area/实体留在区内及母体离开、mask/层/禁用Shape、R、debug尺寸/F1文本。原core_loop **PASS / 0 failures**；原terrain_test **2220 checks / 0 failures**，主闭环73.40s/61.58s、B倒退/岔路/北环保持。import、主场景12帧、原镜头渲染均退出0，最终日志无ERROR/WARNING；已查看`.godot/s01/f5.png`与`f1_hidden.png`。R0启动/键盘逻辑/显示、R1原通路/碰撞有软件证据；手操/长期镜头不能以此代替。Python未改，无语法检查项。

准确命令（工程根目录，最终每条退出码 **0**；Godot获准沙箱外串行执行）：

```powershell
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --editor --import --log-file C:/KAIXIN/the-dark-bite/.godot/s01/import.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --quit-after 12 --log-file C:/KAIXIN/the-dark-bite/.godot/s01/main.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --fixed-fps 60 --script tests/zones_test.gd --log-file C:/KAIXIN/the-dark-bite/.godot/s01/zones.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --fixed-fps 60 --script tests/core_loop_test.gd --log-file C:/KAIXIN/the-dark-bite/.godot/s01/core.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --script tests/terrain_test.gd --log-file C:/KAIXIN/the-dark-bite/.godot/s01/terrain.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --path . --script .godot/s01/render.gd --log-file C:/KAIXIN/the-dark-bite/.godot/s01/render.log
git -c safe.directory=C:/KAIXIN/the-dark-bite diff --check
git -c safe.directory=C:/KAIXIN/the-dark-bite diff --exit-code -- scenes/level01/terrain.tscn scripts/behavior scripts/core scripts/input scripts/feedback scripts/ui project.godot
```

失败尝试：首次import虽退出0，但有沙箱证书/设置权限错误和Area原生`priority`命名冲突；改`zone_priority`后获准复跑。一次PowerShell UTF-8 BOM造成场景首行解析失败，改无BOM后import无错。以上不计通过。日志/临时渲染脚本/PNG仅存忽略目录`.godot/s01/`，非运行依赖。

**F5最短人工验收（每项 WAITING_FOR_USER_TEST）**：

1. 停旧游戏释放5055；编辑器重载外部修改后F5，核对母体出生点、相机/灯光/构图与原版一致，左下current_zone=A。F1两次确认两个调试显示一起显隐，错误面板无新增报错。
2. 用W/S进退、A/D转向沿水路A→B(-25,-17)→D(-1,-32)→C(21,-17)→A，逐区看ID。必要时仅在Remote把MainCamera设Position=(-0.5,125,-22.5)、Rotation Degrees=(-90,0,0)、Orthogonal、Size=125，不保存镜头；沿下方S00C弯点走，不直穿岸。
3. B南口(-25,-14)→(-33,-12)→(-34,-5)→G(-27,0)，应为G且overlaps含B,G；松键停2秒，进入/退出/变化计数保持。轻微前后但仍在重叠内，不能无限跳区/刷屏，再经(-17,3)回A；可在Remote GameplayZones开debug_volumes。
4. 沿D–E–F原水边回环到E(-10,-47)、F(20,-44)，分别读E/F，不登高岸；旧敌人经过区域不能改变母体current_zone。非母体同层Area/实体身份排除已有专项证据。
5. 按R等数物理帧应回A；检查停止/转向、原警报/Space驱离及近巢循环。全图RETURN仍仅局部避障，本轮不宣称S04完成；真实声音/摄像头/DualSense实体行为UNVERIFIED。
6. 停游戏打开gameplay_zones.tscn，检查七区独立Shape/mask/zone_priority；临时调Shape尺寸及单区debug_visible，调试体应同步，撤回测试修改。保存重开确认无地图重建；不要同时保存main.tscn。

| 人工闸门 / R0–R1 | 状态 |
|---|---|
| 母体进入A/B/C/D/G，F1 current_zone正确 | PASS |
| 两Area重叠停留无事件无限刷屏 | PASS |
| 构图/相机/灯光/母体出生点未变，F5无新增错误 | PASS |
| 键盘/F1/R/原循环、原水路碰撞、编辑重开 | PASS |

下一步：用户人工验收并自行提交Git后，再授权S02；当前S01不得标PASS。

### S00C 当前交付（2026-11-04；仅此任务，人工闸门 WAITING_TEST）

**保留与新增**：保留95×75紧凑版219片原岸体与全部原水系/岔路/锚点；逐字验证原资源与原节点均未变（仅stage元数据更新）。`main.tscn` SHA256 `435D44EEF1788B22D4C15634D0E22A3B27CFF29F1D15C2F326F53CCF506F3802` 与任务前备份相同。新增内容均序列化在terrain.tscn内，无运行时生成器、下载、依赖、AI/输入/反馈改动。

- A低水湾/庇护板根落叶，B密集树基/板根与暗水细缝，C宽水面/稀疏树木，D原交叉倒木叠加岛背短木，E破碎泥岸，F高岩岸/暗红外壁，G浮叶/根后暗湾。三处新增泥洲在原实心岛上；蕨叶/落叶/浮叶无碰撞，主要树干/板根/倒木有匹配实体。
- 21段连续可见高岸覆盖外围，底Y=-2.5、外顶7.30…8.69、内顶6.60…7.99；共用接缝顶点，网格为完整三角面，凸碰撞使用同一顶点集。无纯隐形后备墙。原岸坡过渡到高岸，双层错落远林位于实体后方，无碰撞。新增内林树冠Alpha=0.32，实体根岸木不透明。
- F到C东岸原陆地带保留：参考(27,-48)→(37,-48)→(38,-39)→(38,-34)，未铺导航；坡度及动物实际可达性UNVERIFIED。

五个主要修改文件：`scenes/level01/terrain.tscn`、`tests/s00c_boundary_test.gd`（Godot另生成配套.uid）、`docs/AI_HANDOFF.md`、`24_HANDOFF.md`、本看板。原`terrain_test.gd`及生产脚本未改；任务前备份/作者脚本/PNG/日志在忽略目录`.godot/s00c/`，非运行依赖。无commit/push/分支操作。

**实测软件验收**：

| 检查 | 结果与界限 |
|---|---|
| 全外围 | 21段每≤0.2单位采样；21接缝各-0.03/0/+0.03偏移共63探点。Y=-1.4/0.35/2.5/5.8，母体1.6×0.55×2.8及当前敌人1×0.65×1.2代理，yaw=0/0.7/1.5，向外12单位扫掠均阻挡，细射线也命中。排除内陆碰撞，独立验证新增闭环，避免内岸先阻挡造成假通过。 |
| 原岸片接缝 | 333条共边，各端点/四分点/中点共5点，Y=-0.5/0.12，以半径0.002球检查连续实体。有限采样，不宣称数学穷尽全部表面。 |
| 八向高岸滑行 | Y=5.8，原生CharacterBody3D+母体体积，左右各120步move_and_collide后投影余量滑动，均在轮廓内。最大接触点距离0.0010294453，容差0.002含默认0.001安全余量/求解精度，不能写绝对零重叠。 |
| 水路冲击/B/G外支 | 原母体advance，测试实例120u/s（生产3.0），八起点各180帧，逐帧查范围/重叠，均不出图。起点(-10,-47)/(20,-44)/(34,-19)/(22,-7)/(0,2.3)/(-27,0)/(-34,-5)/(-25,-20)；末点原地拒绝外冲，仍可退主渠。 |
| 可见/镜头 | 新增实体VisibleSolid/Solid变换一致；凸体顶点均在实心三角网格中，圆柱半径高度匹配；远林无Collider。B/D六静态近景中心射线无遮挡，原镜头/全图/B俯视/B近景/D近景PNG已看图；长期游玩镜头仍UNVERIFIED。 |
| 专项总计 | S00C_BOUNDARY_CHECK：100559 checks / 0 failures，退出0。 |
| 原空间回归 | terrain_test：2220 checks / 0 failures，退出0；主闭环73.40s/61.58s、岔路/北环/B倒退保持，B抽检3.62495/C8.77878。 |
| 核心/运行 | core_loop PASS/0 failures；import、12帧启动、5视角渲染均退出0，最终日志无ERROR。Python未改，无语法检查项。 |

八向外缘坐标X/Z（实体墙位置，**不是玩家传送点**）：

| 北 | 东北 | 东 | 东南 | 南 | 西南 | 西 | 西北 |
|---|---|---|---|---|---|---|---|
| (-0.50,-59.70) | (36.76,-59.76) | (46.90,-22.50) | (34.61,12.61) | (-0.50,13.65) | (-37.45,14.45) | (-46.70,-22.50) | (-36.92,-58.92) |

中途失败记录：新增D短倒木触及B-D旁支，原回归1失败；缩回(-11,-27)→(-8,-27)泥洲后原测试2220项通过。原生滑行初用相交结果必须为空，微小接触计为失败；实测最大0.0010294453后使用明确0.002接触深度标准，范围判据/生产碰撞/原回归未放松。最初沙箱证书读取错误后获准沙箱外运行；作者PowerShell脚本执行策略阻止的尝试未改场景，随后仅该作者脚本进程使用ExecutionPolicy Bypass。失败尝试不算最终通过证据。

准确命令（工程根目录，以下最终退出码均 **0**）：

```powershell
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --editor --import --log-file C:/KAIXIN/the-dark-bite/.godot/s00c/import.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --quit-after 12 --log-file C:/KAIXIN/the-dark-bite/.godot/s00c/main.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --script tests/s00c_boundary_test.gd --log-file C:/KAIXIN/the-dark-bite/.godot/s00c/boundary.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --script tests/terrain_test.gd --log-file C:/KAIXIN/the-dark-bite/.godot/s00c/terrain_test.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --fixed-fps 60 --script tests/core_loop_test.gd --log-file C:/KAIXIN/the-dark-bite/.godot/s00c/core.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --path . --script .godot/s00c/render.gd --log-file C:/KAIXIN/the-dark-bite/.godot/s00c/render.log
git -c safe.directory=C:/KAIXIN/the-dark-bite diff --check
```

**F5人工验收步骤（待人验证）**：

1. 停旧运行，外部修改提示时重载terrain.tscn，F5确认警报/Space/过度追逐后自主返回；W/S前后、A/D意向转向、R重置、F1面板保持。原相机/灯光不改，先看出生母体/幼体未被树基遮住。
2. **整体俯视**：仅Remote MainCamera设Position=(-0.5,125,-22.5)、Rotation Degrees=(-90,0,0)、Orthogonal、Size=125；看七区标志/B-C宽差/回环/整圈高岸与远景，逐查四角。对照[overview.png](../../.godot/s00c/overview.png)，不保存Remote镜头。
3. **B俯视/近景**：A西口(-5,0)→(-13,0)→(-18,-5)→(-18,-10)→(-25,-14)→(-25,-20)，中段参考(-25.675,-17)。俯视Position=(-25,32,-17)、Rotation=(-90,0,0)、Orthogonal Size=25。近景Perspective、Position=(-25,9,-7)，朝向(-25.675,0.4,-17)，对应Rotation约(-40.63,3.86,0)度。检查树基板根贴岸，冠透明/根实体可读；停车、转向、S退至湾，再经(-20,-24)→(-19,-29)出渠。对照[b_top.png](../../.godot/s00c/b_top.png)、[b_close.png](../../.godot/s00c/b_close.png)。不可恢复卡死或长期遮挡即不通过。
4. **D/C/G闭环**：D(-1,-32)绕原沉木与新增岛背短木两侧；旁支(-19,-29)→(-14,-23)→(-7,-24)→D；C经(17,-32)→(24,-26)→(25,-21)→(18,-14)→(22,-7)→(15,-1)→(5,0)回A。再A→C→D→B→G(-27,0)→(-17,3)→A；撞G外根后S退出。D近景Perspective、Position=(-1,13,-19)、Rotation=(-45,0,0)，对照[d_close.png](../../.godot/s00c/d_close.png)。不用R/F5跳卡点冒充闭环通过。
5. **边界**：在上述路线及北部E(-10,-47)/F水边(20,-44)沿可达岸线往八向直冲/斜擦/倒退，重点B/G外侧假支汊、C东回环和凹口；首先接触必须是可见岸/根/木。外围高墙在厚陆地后，编辑器开View Collision Shapes检查整圈/拼缝，不把自由相机穿墙当角色越界。正常母体不能任意爬上高岸，自动高岸代理已测；未来实际敌人滑行另验。
6. **手调/重开**：停运行，在terrain.tscn选下列实体父节点改Transform，保存、重开、F5检查未自动重建，自行撤回验收改动。B净宽改成对原RootChannels/Shore岸片并同步根；route/width元数据只供审计，不会改渠。编辑后复跑两项地形测试。

手调节点图（全部在TerrainRoot下，Inspector优先改整体父Transform/Scale）：

```text
RootChannels/Shore_*                    B岸片；改网格须同步SolidBank*点
Roots/B_RootFan1、B_RootFan2、G_RefugeRoot 原关键根
Logs/D_WestFallenTrunk、D_NorthFallenTrunk 原D沉木
Dressing/S00C
├─ Escarpment/Rim_00…20                 外缘局部高岸
│  ├─ Solid                            Shape/Points
│  └─ VisibleSolid                     ArrayMesh（与Solid轮廓成对维护）
├─ FloodForest/TreeBase_00…17           内林树基/Trunk/Buttress实体
│  ├─ HighCrown_VisualOnly              树冠材质Alpha0.32/尺寸/位置
│  ├─ FernUnderstory_VisualOnly          蕨叶
│  └─ FloodLitter_*                     落叶
├─ WetlandDetail
│  ├─ FallenTimber_18…21                D/外围新增倒木
│  ├─ MudLens_94…96                     三块泥洲高低/尺寸
│  └─ FloatingLeaf_*                    浮叶位置/尺寸，无碰撞
└─ DistantForest_VisualOnly/Horizon_*    远景树干/双层林冠，无碰撞
```

整体缩放同时作用可见/碰撞；单改Solid或VisibleSolid会错位；改Rim轮廓/宽度须维护相邻共顶点并复跑专项。B没有自动净宽滑杆，实际宽度由岸片与根位置决定。重开持久性仍需人工闸门。

**未完成/UNVERIFIED**：静态实体防逃已测；旧enemy.gd直接改position不查碰撞，实际敌人仍可能穿墙，不能宣称已防逃。后续敌人须通过第1层物理碰撞移动，S04导航范围须与本闭环一致。本轮依用户只做S00C，不实施AI修复/S01七区/S03视线暴露/S04全图RETURN。代理仅当前敌人尺寸，未来泰加蜥/美洲豹需重测；瞬移/高于壁顶/低于壁底不在验证范围。手操、长时镜头、自然衔接审美、编辑保存重开、动物岸坡可达性、外设/高级触觉均UNVERIFIED。S00C人验收后再执行下一授权任务。

以下S00B段落为历史记录，当前状态/证据以本S00C节与24_HANDOFF为准。

T00、S00A 已由用户验收（2026-11-04）。用户随后要求整图缩小至约1/4并重构水系，本轮作为 **S00B紧凑版返工**，WAITING_TEST；未执行S00C/S01。当前地形以紧凑版为准，旧大图坐标/尺寸和下方初版证据仅供历史参考。主场景、母体逻辑、输入、反馈和外设接口保持。

### S00B 紧凑版返工（当前版本，2026-11-04）

- 用户新要求覆盖 `03A_TERRAIN_BUILD.md` / `03_SPACE_BLUEPRINT.md` 中190×150、椭圆外围和旧B/C尺度：外包围改为 **95×75 = 原名义占地25%**，水平距离约减半；不是把母体和所有间隙一起缩半。A保留出生/幼体与旧守护演示净空，其余锚点和水湾重新衔接。本轮仅地形返工，不新增区域触发/敌人/潜行/导航/阶段。
- 不规则偏方外围有21个折点，四角保留大块岸地，取消明显圆环。低岸到内陆逐渐抬升，东北保留岩岸高差；水湾从连续岸地中分出、绕泥洲再汇合。静态地形分219块独立原生可编辑岸片，按Boundary/Banks/Islands/RootChannels分组；主要根木均有第1层StaticBody3D+CollisionShape3D，水面、浅滩和浮叶不阻挡。
- B主路从A西口至D含接近/汇流约64.42长、常规设计宽3.8，两个急弯局部扩大至约5宽；C从A东口至D约68.67长、设计宽7.6。水位下实体岸线抽检B约3.625、C约8.779（C抽检含弯湾扩口，非全渠最小宽）。母体仍1.6×0.55×2.8、速度3.0，未缩角色或提速。
- B有西侧回接岔路及D侧交汇旁支；C有向东绕岛回接的岔路；G连B返A；北岸有E–F水边–D回环。急弯局部回旋湾、浅岸起伏及连续河岸代替旧分离摆块。A北教学湾仍是尽端，不是跳过B/C直达D的通道。
- 新坐标X/Z：A幼体(-0.5,5)、B(-25,-17)、C(21,-17)、D(-1,-32)、E水边(-10,-47)/泥岸标记(-10,-53)、F水边(20,-44)/岩岸标记(27,-48)、G(-27,0)。旧 `anchor_transform` 不再适用于重排布局，直接读Landmarks；区域ID不变。根节点route_*元数据仅记录中心线供审计/测试，修改它不会自动改渠壁。
- 修改仍限5文件：`scenes/level01/terrain.tscn`、`tests/terrain_test.gd`、`docs/AI_HANDOFF.md`、`24_HANDOFF.md`、本看板。保留本轮开始时所有未提交文件副本于忽略目录 `.godot/s00b_compact/`；`main.tscn` SHA256与本轮备份一致。无commit/push、依赖或硬件改动；原母体、相机、灯光和输入/反馈脚本均未修改。
- 正式测试 **2220 checks / 0 failures / 退出0**：主闭环、B/C双向岔路、D交汇旁支、E-F-D回环、B的S倒退、真实母体每帧无重叠、21条外围边/接缝84个入射扫掠、偏方四角、原出生旋转、尺寸/移动/重置、原生可编辑实体。独立用例起点定位；闭环内不传送，始终调用原advance，目标容差0.5；专项UDP端口0，生产仍5055。
- A–B–D–E–D–C–A模拟73.40s，A–C–D–B–G–A模拟61.58s；B/C岔路往返21.30s/25.38s，B倒退8.27s。初版大图主闭环147.70s仅作历史参考：新旧路线及测试驾驶策略不同，不能当作精确实机提速百分比；手感及C/B实际用时差仍待人测。
- 最终import、主场景12帧、核心循环 **PASS/0 failures**、原镜头/俯视/B近景渲染均退出0，日志无ERROR。中间曾误取凸网格线表面产生法线错误，已改为带共边高度/正常三角面的岸坡；旧核心循环曾16失败，定位为A北侧固定演示位置落在新岸上，仅扩回教学湾后原核心测试通过，未放松核心测试或改行为。Python未改，无语法检查项。

准确命令（工程根目录执行，最终退出码均 **0**）：

```powershell
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --editor --import --log-file C:/KAIXIN/the-dark-bite/.godot/s00b_compact/import.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --quit-after 12 --log-file C:/KAIXIN/the-dark-bite/.godot/s00b_compact/main.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --log-file C:/KAIXIN/the-dark-bite/.godot/s00b_compact/terrain_test.log --script tests/terrain_test.gd
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --fixed-fps 60 --script tests/core_loop_test.gd --log-file C:/KAIXIN/the-dark-bite/.godot/s00b_compact/core.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --path . --log-file C:/KAIXIN/the-dark-bite/.godot/s00b_compact/render.log --script .godot/s00b_compact/render.gd
git -c safe.directory=C:/KAIXIN/the-dark-bite diff --check
```

### 紧凑版 F5 人工验收（当前，UNVERIFIED）

1. 停旧游戏，编辑器如提示地形文件外部修改，重新载入terrain.tscn后F5；检查错误面板。W/S进退、A/D转向，F1面板、R回出生点。确认母体/幼体尺寸、原相机/光照保留；先在A湾等警报，Space驱离，尝试持续过度追逐后原自主返回。摄像头/手柄按已有流程另测，未声称高级触觉完成。
2. 检查全图：从原相机看两侧弯渠/回接支汊；如需精查，只在Remote暂设MainCamera position=(-0.5,100,-22.5)、rotation_degrees=(-90,0,0)、Projection=Orthogonal、Size=105。B近景可用(-22,40,-16)、Size=52。不要保存相机修改；原镜头现在取景更远、画面下部留有整图，转向可读性仍需人验收。忽略截图 `.godot/s00b_compact/{overview,f5,b}.png` 可对照，不是运行依赖。
3. **A→B→D→E→D→C→A**：A出西口(-5,0)→(-13,0)→(-18,-5)→(-18,-10)→(-25,-14)→(-25,-20)→(-20,-24)→(-19,-29)→(-9,-33)→D(-1,-32)；再经(-3,-37)、(-10,-41)到E水边(-10,-47)。返回D，经(17,-32)、(24,-26)、(25,-21)、(18,-14)、(22,-7)、(15,-1)、(5,0)反走C回A。沿曲线行走，坐标是大致弯点，不要求贴点急转。
4. **A→C→D→B→G→A**：按步骤3反向C到D，沿B逆行到(-25,-14)岔口，向西经(-33,-12)、(-34,-5)、G(-27,0)、(-17,3)、(-6,1)回A。B两个回旋湾允许停W转正后继续；试S倒退，确认不需R/F5才脱困。
5. **左右真岔路**：B在(-18,-5)转西经(-29,-5)、(-31,-10)回接(-25,-14)，双向各走一次；D旁支从(-19,-29)经(-14,-23)、(-7,-24)回D。C在(22,-7)转东经(31,-11)、(34,-19)、(30,-26)回接(24,-26)，双向各走一次。D绕沉木两端，验证可选路线；E–F水边–D北环可经(3,-48)、(18,-44)、(12,-38)回D，不登F高岸。
6. **卡点/边界/编辑**：重点撞B急弯、C东岔回接口、D木端、G根障，松W转正或S能退出；A北教学湾尽端应能回头。沿方形四边、四角和凹口尝试越界，不能穿岸。在terrain.tscn各组选择单独Shore_*岸片或Roots/Logs障碍，Inspector改Transform；改轮廓需同步Surface网格和SolidBank点，浅滩/浮叶仅视觉。自行撤回测试改动，重开确认没有运行时重生成。

完成：紧凑占地、偏方外围、连续坡岸、蜿蜒双路与可回接岔路、软件闭环和原核心回归。待验收：主观自然衔接/移动节奏、手操卡点/原镜头朝向/编辑持久性及真实外设，均 **UNVERIFIED**。外围采样与手动意向闭环不证明旧敌人碰撞或全图RETURN导航完成；S00C/S01/S03/S04未实施，待用户验收本次返工后再推进。

### S00B 初版交付与自动证据（历史大图，已被紧凑版替代）

- 仅修改5文件：`scenes/level01/terrain.tscn`、`tests/terrain_test.gd`、`docs/AI_HANDOFF.md`、`24_HANDOFF.md`、本看板。开始 HEAD `d5d1cea`，工作区干净；无 commit/push、依赖或外设变更。忽略备份 `.godot/s00b/{terrain_before,main_before}.tscn`。
- 新增 B 连续根岸浅弯、C 双岸宽渠/孤立沉木、D 两根绕行沉木/观察凹湾、G 浮叶/根障/封死短支汊。主要障碍均为第1层 StaticBody3D + CollisionShape3D，网格与碰撞轮廓对应；浮叶无碰撞。物体可独立选中，资源序列化，无运行时生成器。
- 母体宽1.6、长2.8；B主体32.261，X向间距2.500，各段法向净宽2.463–2.497（r=0.8，符合2r+0.45…0.90）。B两端直径6.2柱形净空通过。C常规横向净宽15，孤立木头靠一侧；三截面抽检仍为11–19且超过B四倍。
- `tests/terrain_test.gd` 最终 **449 checks / 0 failures / 退出0**：保留原288项，新增B/C实体净宽、两端回旋空间、两条完整闭环、D两种绕木、B侧擦拒绝重叠/原位反向转正后S恢复、长扫掠不穿根木、可编辑实体结构。闭环内无传送，每帧经原 `advance()` 传意向并查重叠；只有独立用例起点定位。专项UDP端口0，生产仍5055。
- 闭环模拟147.70s / 129.62s，B侧擦后S恢复7.25s。单向脚本停转走点A→B→D→E为67.62s、A→C→D→E为78.75s；**未达到脚本中C快15–30%的初始目标**，不宣称实玩更快。人工用时、B单段20–45s体感及噪声/曝光差异仍 UNVERIFIED；本轮未调整原速度或实现感知/节奏系统。
- 原地形资源前缀、全部原节点文本比对通过（仅stage元数据更新），`main.tscn`与备份SHA256相同。原镜头、俯视及B近景已渲染检查，B根系不盖住通行缝；忽略截图 `.godot/s00b/{f5,overview,b}.png` 非运行依赖。原镜头远处角色较小，转向可读性待人工闸门。

准确命令如下，工作目录 `C:\KAIXIN\the-dark-bite`；最终每条退出码 **0**、日志无ERROR。最初沙箱尝试有证书/用户日志目录权限错误，获准沙箱外复跑后解除；临时审计脚本的离树get_path错误已修正，不计作通过。Python未改，无语法检查项。

```powershell
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --editor --import --log-file C:/KAIXIN/the-dark-bite/.godot/s00b/import.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --quit-after 12 --log-file C:/KAIXIN/the-dark-bite/.godot/s00b/main.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --log-file C:/KAIXIN/the-dark-bite/.godot/s00b/terrain_test.log --script tests/terrain_test.gd
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --fixed-fps 60 --script tests/core_loop_test.gd --log-file C:/KAIXIN/the-dark-bite/.godot/s00b/core.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --path . --log-file C:/KAIXIN/the-dark-bite/.godot/s00b/render.log --script .godot/s00b/render.gd
git -c safe.directory=C:/KAIXIN/the-dark-bite diff --check
```

### S00B F5 人工验收（待测，不是PASS）

1. 停止旧游戏后F5，确认无新增错误；W/S进退、A/D转向、F1显隐、R重置。在原镜头下比较左侧B窄缝/右侧C宽渠，确认能判断母体朝向。全图检查可只在 **Remote** 临时将MainCamera设position=(-0.5,155,-52)、rotation_degrees=(-90,0,0)、Projection=Orthogonal、Size=210；B精查用position=(-47,35,-36)、Size=49。不要保存镜头修改；临时俯视不能替代原镜头闸门。
2. **路线一A→B→D→E，可沿B返回**：坐标均X/Z，北=-Z。从A(0,2.3)先北到(0,-1)，再向西绕A岸唇，经(-18,-1)、(-32,-9)至B入口湾(-46.5,-17)。朝北略偏西入渠，经中段(-48.4,-37)、出口湾(-45,-61)，再经(-41,-65)、(-25,-68)，绕西沉木南端(-12,-73)到D(-2.5,-66)。向北经(-3,-81)至E水边(-15,-89)，**不登E高岸锚点**；返回D后沿B原路回A，检查双向通过。
3. **路线二A→C→D→E，D→C→A返回**：A→(23,-8)→C南口(47.5,-18)，沿宽渠经(45.5,-42)、(47.5,-60)到回环口(49,-70)。向西经(35,-71)，从原岩岸/泥脊连接口(30,-73.5)→(27,-76)→(23,-80)→(10,-82)→(-2.5,-80)入D，接步骤2到E水边。返回D后反走C回A；沿C边缘撞孤立沉木，比较B/C同视角宽度并记录用时。
4. **路线三D→B→G→A**：D绕西沉木南端(-12,-73)，经(-25,-68)、(-41,-65)到B北湾；穿B向南出渠，入口湾向西南到G(-53.5,-9)，绕根障东侧，经(-42,-5)、(-30,0)、(-18,-1)、(0,-1)回A。再完成A–B–D–E–D–C–A、A–C–D–B–G–A两条全闭环，排除单向卡死。
5. **碰撞/恢复**：B中部停车，缓慢A/D侧擦至拒绝旋转，反向转正后S倒退到入口湾；核心段不要求原地180°掉头，两端湾应可掉头。D西沉木另经(-22,-60)、(-10,-59)、(-2.5,-60)绕北面；北沉木经(10,-66)、(11,-74)、(8,-81)、(-3,-81)绕一圈。G约1.1宽根缝应挡住母体，退回主浅湾，不把封死支汊误当返巢出口。
6. **潜在卡点/编辑**：检查B斜身入渠/连续小弯、C-D岩岸口、D木端、A西唇、G假支汊。受阻先停W、转正或S退回开阔湾，不应需R/F5才恢复。停止运行后打开terrain.tscn：RootChannels/B_*RootBank0…7调整成对渠壁Transform（改轮廓同步Surface网格与SolidBank points），Roots/B_*Buttress*调根距，Logs/D_*调沉木；Dressing/G_FloatingLeaf*仅装饰。自行撤回测试调整，确认重开不被重建。

完成：静态地形/碰撞、软件闭环及回归。未完成验收：上述F5手操/镜头/编辑持久性、实际用时差、摄像头/手柄/声音均 **UNVERIFIED**；自适应扳机/HD Haptics仍未接入。旧敌人不查碰撞，RETURN仅局部避障，本轮闭环不证明敌人/自主返航全图可达。S00C/S01/S03/S04未实施；待用户验收S00B后再执行S00C。

- `M1 SPACE`：S01–S04 通过；现有灰盒得到真实的连通和潜行空间，保留用户视觉。
- `M2 FIRST ENCOUNTER`：F01/F02/E01/E02/E03/F03 通过；第一场弱敌遭遇完整且可重玩。
- `M3 SEARCH`：E04 通过；强敌能搜、能失去线索，玩家能脱离。
- `M4 GUARDIANSHIP`：G01–G04 通过；真实守护边界和自主返回。
- `M5 PLAYABLE`：I01/I02/Q01/Q02 通过；完整关卡与结算可玩。

## 关键依赖提示
- 在 T00 前不做任何大场景重构。
- S01–S04 可以逐项执行，不要求同一天完成。
- F03 需等 E02 实现，若顺序导致等待可以先做 F01/F02，再做 E01/E02/E03，最后做 F03。
- Q01 贯穿全程，不要等最后一天才补自动检查。

## 精确的 Agent 任务提示词文件

- `T00`：`prompts/level01/T00_AUDIT.md`
- `S00A`：`prompts/level01/S00A_TERRAIN.md`（后续B/C按用户指定提示执行）
- `S01`：`prompts/level01/S01_ZONES.md`
- `S02`：`prompts/level01/S02_TRAVERSAL.md`
- `S03`：`prompts/level01/S03_COVER.md`
- `S04`：`prompts/level01/S04_WAYPOINTS.md`
- `F01`：`prompts/level01/F01_DIRECTOR.md`
- `F02`：`prompts/level01/F02_WARNING.md`
- `E01`：`prompts/level01/E01_PERCEPTION.md`
- `E02`：`prompts/level01/E02_TEGU.md`
- `E03`：`prompts/level01/E03_ATTACK.md`
- `F03`：`prompts/level01/F03_RESOLVE.md`
- `E04`：`prompts/level01/E04_JAGUAR.md`
- `G01`：`prompts/level01/G01_SAFETY.md`
- `G02`：`prompts/level01/G02_PURSUIT.md`
- `G03`：`prompts/level01/G03_ATTENTION.md`
- `G04`：`prompts/level01/G04_RETURN.md`
- `I01`：`prompts/level01/I01_CHECKPOINT.md`
- `I02`：`prompts/level01/I02_BALANCE.md`
- `Q01`：`prompts/level01/Q01_TEST_AUTOMATION.md`
- `Q02`：`prompts/level01/Q02_FINAL_PLAYTEST.md`
