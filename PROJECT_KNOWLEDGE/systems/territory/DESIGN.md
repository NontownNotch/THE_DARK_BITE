# 新美洲豹领地：现有基础与待实施方案

- Document ID: PK-M17-DESIGN
- 标题：新美洲豹领地：现有基础与待实施方案
- 文档版本：1.1
- 设计状态：UNKNOWN
- 实现状态：PARTIAL
- 权威状态：当前用户明确原则/源码事实/历史提案分列；不以实现代批准
- 证据来源：territory四脚本/两场景；Jaguar 00来源、01GDD、12tracker、13handoff
- 最后验证的 Git commit：296df9b2b67526bdf9a038cf0c8d9099790445b5
- 最后验证日期：2026-11-16（文档一致性；数值采样2026-11-15）
- 相关模块：M17
- 状态对象：本系统当前原型的功能代码范围；三类文档一致，不以未验收代替代码缺口
- 验证状态：副本J01自验56项0失败；未接Main；人工WAITING_TEST

这个新增系统打算让美洲豹像在自己的领地生活：根据休息、观察、嗅闻和水边检查等需要选择地方，再被声音或母体出现打断。它与主游戏里已经运行的旧美洲豹是两代东西。

“领地记忆”是记住哪些区域刚去过；“效用选择”是给候选地点打分后决定下一处。它们目前都只是提案，不能说已经会自主生态巡逻。

## 当前确实做了什么

完成了A–G七区资料及17个活动锚点。锚点是“这里适合某种活动”的地点记录，不是固定巡逻顺序。A没有日常旅行锚点，A/G低兴趣；F是核心岸域，E/B是通道，C水边，D观察点。

独立测试球可以沿现有可达路线走，并报告不可达原因。地图允许LAND/SHALLOW_WATER/SWIM三种通行标签；这些是配置许可，不代表美洲豹已拥有上岸、浅水和游泳动画，也不证明真实水深。

例如在测试场景选C，测试球会连续走向C；放一个实体障碍堵住C后，应报告失败并保持原位置，不会偷偷瞬移到目标。

~~~mermaid
flowchart LR
  D["已完成：七区/锚点数据"] --> P["已完成：路径许可与可视化"]
  P --> T["已验证：隔离测试球"]
  P -.-> U["未做J02：记忆/效用"]
  U -.-> R["未做J03+：日常/调查/战斗/水花/绕过"]
  R -.-> M["未做：接入主游戏"]
~~~

## 仍未确定/未实现

新完整方案的负责人批准原文不可达；J02–J12未开始。水花Q映射冲突、两次潜行伏击、新遭遇完成事件、J11依赖守护系统尚未解决。J01自动验证56项0失败，但人工视觉/锚点适宜度仍WAITING_TEST；不能以此跳过闸门。

<!-- PARAMETER_REGISTRY_GENERATED_BEGIN -->
## 数值档案（单一注册表生成）

整理日期：2026-11-16；源码基线296df9b；采集/隔离启动采样日期2026-11-15。

这些数值现在主要是J01数据与路径许可。适宜度、观察价值和巢穴规避权重尚无J02效用选择器消费，不能据存储值推断美洲豹已经按它选目标。

本节仅由[PARAMETERS.json](../../parameters/PARAMETERS.json)生成，禁止在这里另改一份数值。完整27项以上字段（类型、最小/最大、步长、场景节点、行号、依赖、历史、来源、备注）均按Parameter ID查注册表。正式设计值UNKNOWN表示没有独立批准证据；实现值不能自行升级为正式值。

实现状态VERIFIED仅覆盖明确的属性读取或资源头检查；运行时列仅是隔离键盘INTRO/独立J01数据采样，不代表完整动态流程、视觉或硬件。OVERRIDDEN表示某些实例有覆盖，须按上下文读，不能全局替换。

### 怎样读表

类别：A玩法，C战斗，E敌人与AI，G移动物理，H场景碰撞动画，I界面/视觉与感官表现，J技术配置，K调试。位置、索引、协议号与文件统计不是通用平衡旋钮。范围如来自export_range只约束Inspector编辑提示，代码另有clamp时才是运行限制。

### 类别 E

| ID／名称／用途 | 默认 → 当前实现 | 运行时有效值 | 单位／范围 | 增大／减小 | 设计／实现状态 |
|---|---|---|---|---|---|
| <a id="par-territory-jaguar_territory_map-connector_half_width"></a>**PAR-TERRITORY-JAGUAR_TERRITORY_MAP-CONNECTOR_HALF_WIDTH**<br>未标宽连接走廊半宽<br>配置未标宽连接走廊半宽；适用对象与分支见来源、使用条件和关联公式。 | 1.0 → 1.0 | J01:JaguarTerritory=1.0 | UNKNOWN<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-territory-jaguar_territory_map-nest_exclusion_radius"></a>**PAR-TERRITORY-JAGUAR_TERRITORY_MAP-NEST_EXCLUSION_RADIUS**<br>禁入幼体区半径<br>配置禁入幼体区半径；适用对象与分支见来源、使用条件和关联公式。 | 18.0 → 18.0 | J01:JaguarTerritory=18.0 | m（按当前世界坐标约定）<br>UNKNOWN | ↑扩大对应查询/到达/影响范围；不同用途对难度可能相反，按公式判断。<br>↓缩小对应范围；可能改变识别、退出证明或可达性。 | UNKNOWN / VERIFIED |
| <a id="par-territory-jaguar_territory_zone-habitat_suitability"></a>**PAR-TERRITORY-JAGUAR_TERRITORY_ZONE-HABITAT_SUITABILITY**<br>领地适宜度数据权重<br>配置领地适宜度数据权重；适用对象与分支见来源、使用条件和关联公式。 | 0.5 → 0.5 | J01:JaguarTerritory/@zones/0=0.0; J01:JaguarTerritory/@zones/1=0.25; J01:JaguarTerritory/@zones/2=0.7; J01:JaguarTerritory/@zones/3=0.65; J01:JaguarTerritory/@zones/4=0.8; J01:JaguarTerritory/@zones/5=1.0; J01:JaguarTerritory/@zones/6=0.05 | 无量纲（含比例/权重/门槛，非全部0–1）<br>0.0…1.0 | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / PARTIAL |
| <a id="par-territory-jaguar_territory_zone-has_travel_anchor"></a>**PAR-TERRITORY-JAGUAR_TERRITORY_ZONE-HAS_TRAVEL_ANCHOR**<br>是否配置日常旅行锚点<br>配置是否配置日常旅行锚点；适用对象与分支见来源、使用条件和关联公式。 | true → true | J01:JaguarTerritory/@zones/0=False; J01:JaguarTerritory/@zones/1=True; J01:JaguarTerritory/@zones/2=True; J01:JaguarTerritory/@zones/3=True; J01:JaguarTerritory/@zones/4=True; J01:JaguarTerritory/@zones/5=True; J01:JaguarTerritory/@zones/6=True | N/A（开关）<br>N/A…N/A | ↑true启用该分支；是否有生产调用见条件。<br>↓false关闭该分支，不等同删除实现。 | UNKNOWN / OVERRIDDEN |
| <a id="par-territory-jaguar_territory_zone-nest_avoidance"></a>**PAR-TERRITORY-JAGUAR_TERRITORY_ZONE-NEST_AVOIDANCE**<br>领地巢穴规避数据权重<br>配置领地巢穴规避数据权重；适用对象与分支见来源、使用条件和关联公式。 | 0.0 → 0.0 | J01:JaguarTerritory/@zones/0=1.0; J01:JaguarTerritory/@zones/1=0.0; J01:JaguarTerritory/@zones/2=0.0; J01:JaguarTerritory/@zones/3=0.0; J01:JaguarTerritory/@zones/4=0.0; J01:JaguarTerritory/@zones/5=0.0; J01:JaguarTerritory/@zones/6=0.9 | 无量纲（含比例/权重/门槛，非全部0–1）<br>0.0…1.0 | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / PARTIAL |
| <a id="par-territory-jaguar_territory_zone-observation_value"></a>**PAR-TERRITORY-JAGUAR_TERRITORY_ZONE-OBSERVATION_VALUE**<br>领地观察价值数据权重<br>配置领地观察价值数据权重；适用对象与分支见来源、使用条件和关联公式。 | 0.5 → 0.5 | J01:JaguarTerritory/@zones/0=0.0; J01:JaguarTerritory/@zones/1=0.25; J01:JaguarTerritory/@zones/2=0.9; J01:JaguarTerritory/@zones/3=0.85; J01:JaguarTerritory/@zones/4=0.6; J01:JaguarTerritory/@zones/5=0.95; J01:JaguarTerritory/@zones/6=0.2 | 无量纲（含比例/权重/门槛，非全部0–1）<br>0.0…1.0 | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / PARTIAL |
| <a id="par-territory-jaguar_territory_zone-travel_anchor"></a>**PAR-TERRITORY-JAGUAR_TERRITORY_ZONE-TRAVEL_ANCHOR**<br>日常旅行锚点局部坐标<br>配置日常旅行锚点局部坐标；适用对象与分支见来源、使用条件和关联公式。 | Vector3.ZERO → Vector3.ZERO | J01:JaguarTerritory/@zones/0=Vector3(0, 0, 0); J01:JaguarTerritory/@zones/1=Vector3(-25.075, 0, -17); J01:JaguarTerritory/@zones/2=Vector3(24, 0, -26); J01:JaguarTerritory/@zones/3=Vector3(-2, 0, -32); J01:JaguarTerritory/@zones/4=Vector3(-10, 0, -47); J01:JaguarTerritory/@zones/5=Vector3(28, 0, -48); J01:JaguarTerritory/@zones/6=Vector3(-27, 0, 0) | 混合/世界坐标；分量见源属性语义<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / OVERRIDDEN |
| <a id="par-territory-jaguar_territory-habitat_suitability-216e380867"></a>**PAR-TERRITORY-JAGUAR_TERRITORY-HABITAT_SUITABILITY-216E380867**<br>领地适宜度数据权重<br>配置领地适宜度数据权重；适用对象与分支见来源、使用条件和关联公式。 | 0.5 → 0.65 | UNVERIFIED | 无量纲（含比例/权重/门槛，非全部0–1）<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / OVERRIDDEN |
| <a id="par-territory-jaguar_territory-habitat_suitability-792cdff916"></a>**PAR-TERRITORY-JAGUAR_TERRITORY-HABITAT_SUITABILITY-792CDFF916**<br>领地适宜度数据权重<br>配置领地适宜度数据权重；适用对象与分支见来源、使用条件和关联公式。 | 0.5 → 1.0 | UNVERIFIED | 无量纲（含比例/权重/门槛，非全部0–1）<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / OVERRIDDEN |
| <a id="par-territory-jaguar_territory-habitat_suitability-ae19827fef"></a>**PAR-TERRITORY-JAGUAR_TERRITORY-HABITAT_SUITABILITY-AE19827FEF**<br>领地适宜度数据权重<br>配置领地适宜度数据权重；适用对象与分支见来源、使用条件和关联公式。 | 0.5 → 0.7 | UNVERIFIED | 无量纲（含比例/权重/门槛，非全部0–1）<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / OVERRIDDEN |
| <a id="par-territory-jaguar_territory-habitat_suitability-b05442836f"></a>**PAR-TERRITORY-JAGUAR_TERRITORY-HABITAT_SUITABILITY-B05442836F**<br>领地适宜度数据权重<br>配置领地适宜度数据权重；适用对象与分支见来源、使用条件和关联公式。 | 0.5 → 0.25 | UNVERIFIED | 无量纲（含比例/权重/门槛，非全部0–1）<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / OVERRIDDEN |
| <a id="par-territory-jaguar_territory-habitat_suitability-bf0714b1eb"></a>**PAR-TERRITORY-JAGUAR_TERRITORY-HABITAT_SUITABILITY-BF0714B1EB**<br>领地适宜度数据权重<br>配置领地适宜度数据权重；适用对象与分支见来源、使用条件和关联公式。 | 0.5 → 0.8 | UNVERIFIED | 无量纲（含比例/权重/门槛，非全部0–1）<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / OVERRIDDEN |
| <a id="par-territory-jaguar_territory-habitat_suitability-d79e59b5c2"></a>**PAR-TERRITORY-JAGUAR_TERRITORY-HABITAT_SUITABILITY-D79E59B5C2**<br>领地适宜度数据权重<br>配置领地适宜度数据权重；适用对象与分支见来源、使用条件和关联公式。 | 0.5 → 0.0 | UNVERIFIED | 无量纲（含比例/权重/门槛，非全部0–1）<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / OVERRIDDEN |
| <a id="par-territory-jaguar_territory-habitat_suitability-f331a5d109"></a>**PAR-TERRITORY-JAGUAR_TERRITORY-HABITAT_SUITABILITY-F331A5D109**<br>领地适宜度数据权重<br>配置领地适宜度数据权重；适用对象与分支见来源、使用条件和关联公式。 | 0.5 → 0.05 | UNVERIFIED | 无量纲（含比例/权重/门槛，非全部0–1）<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / OVERRIDDEN |
| <a id="par-territory-jaguar_territory-has_travel_anchor-fd41bcb3dc"></a>**PAR-TERRITORY-JAGUAR_TERRITORY-HAS_TRAVEL_ANCHOR-FD41BCB3DC**<br>是否配置日常旅行锚点<br>配置是否配置日常旅行锚点；适用对象与分支见来源、使用条件和关联公式。 | true → false | UNVERIFIED | N/A（开关）<br>N/A…N/A | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / OVERRIDDEN |
| <a id="par-territory-jaguar_territory-nest_avoidance-2d7c162296"></a>**PAR-TERRITORY-JAGUAR_TERRITORY-NEST_AVOIDANCE-2D7C162296**<br>领地巢穴规避数据权重<br>配置领地巢穴规避数据权重；适用对象与分支见来源、使用条件和关联公式。 | 0.0 → 0.9 | UNVERIFIED | 无量纲（含比例/权重/门槛，非全部0–1）<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / OVERRIDDEN |
| <a id="par-territory-jaguar_territory-nest_avoidance-3ae02d3b8c"></a>**PAR-TERRITORY-JAGUAR_TERRITORY-NEST_AVOIDANCE-3AE02D3B8C**<br>领地巢穴规避数据权重<br>配置领地巢穴规避数据权重；适用对象与分支见来源、使用条件和关联公式。 | 0.0 → 1.0 | UNVERIFIED | 无量纲（含比例/权重/门槛，非全部0–1）<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / OVERRIDDEN |
| <a id="par-territory-jaguar_territory-observation_anchors-85eb4710fc"></a>**PAR-TERRITORY-JAGUAR_TERRITORY-OBSERVATION_ANCHORS-85EB4710FC**<br>场景属性：observation_anchors<br>配置SubResource/Zone_D的observation_anchors；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → PackedVector3Array(-2, 0, -32) | UNVERIFIED | 混合/世界坐标；分量见源属性语义<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-territory-jaguar_territory-observation_anchors-869a0b7be0"></a>**PAR-TERRITORY-JAGUAR_TERRITORY-OBSERVATION_ANCHORS-869A0B7BE0**<br>场景属性：observation_anchors<br>配置SubResource/Zone_C的observation_anchors；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → PackedVector3Array(24, 0, -26) | UNVERIFIED | 混合/世界坐标；分量见源属性语义<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-territory-jaguar_territory-observation_anchors-e7bf1ec9b0"></a>**PAR-TERRITORY-JAGUAR_TERRITORY-OBSERVATION_ANCHORS-E7BF1EC9B0**<br>场景属性：observation_anchors<br>配置SubResource/Zone_F的observation_anchors；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → PackedVector3Array(27, 0, -44) | UNVERIFIED | 混合/世界坐标；分量见源属性语义<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-territory-jaguar_territory-observation_value-1ce9250123"></a>**PAR-TERRITORY-JAGUAR_TERRITORY-OBSERVATION_VALUE-1CE9250123**<br>领地观察价值数据权重<br>配置领地观察价值数据权重；适用对象与分支见来源、使用条件和关联公式。 | 0.5 → 0.6 | UNVERIFIED | 无量纲（含比例/权重/门槛，非全部0–1）<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / OVERRIDDEN |
| <a id="par-territory-jaguar_territory-observation_value-4c47e533d8"></a>**PAR-TERRITORY-JAGUAR_TERRITORY-OBSERVATION_VALUE-4C47E533D8**<br>领地观察价值数据权重<br>配置领地观察价值数据权重；适用对象与分支见来源、使用条件和关联公式。 | 0.5 → 0.2 | UNVERIFIED | 无量纲（含比例/权重/门槛，非全部0–1）<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / OVERRIDDEN |
| <a id="par-territory-jaguar_territory-observation_value-61fc162166"></a>**PAR-TERRITORY-JAGUAR_TERRITORY-OBSERVATION_VALUE-61FC162166**<br>领地观察价值数据权重<br>配置领地观察价值数据权重；适用对象与分支见来源、使用条件和关联公式。 | 0.5 → 0.0 | UNVERIFIED | 无量纲（含比例/权重/门槛，非全部0–1）<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / OVERRIDDEN |
| <a id="par-territory-jaguar_territory-observation_value-69b4092303"></a>**PAR-TERRITORY-JAGUAR_TERRITORY-OBSERVATION_VALUE-69B4092303**<br>领地观察价值数据权重<br>配置领地观察价值数据权重；适用对象与分支见来源、使用条件和关联公式。 | 0.5 → 0.25 | UNVERIFIED | 无量纲（含比例/权重/门槛，非全部0–1）<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / OVERRIDDEN |
| <a id="par-territory-jaguar_territory-observation_value-802e963bfb"></a>**PAR-TERRITORY-JAGUAR_TERRITORY-OBSERVATION_VALUE-802E963BFB**<br>领地观察价值数据权重<br>配置领地观察价值数据权重；适用对象与分支见来源、使用条件和关联公式。 | 0.5 → 0.9 | UNVERIFIED | 无量纲（含比例/权重/门槛，非全部0–1）<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / OVERRIDDEN |
| <a id="par-territory-jaguar_territory-observation_value-89e42ddf80"></a>**PAR-TERRITORY-JAGUAR_TERRITORY-OBSERVATION_VALUE-89E42DDF80**<br>领地观察价值数据权重<br>配置领地观察价值数据权重；适用对象与分支见来源、使用条件和关联公式。 | 0.5 → 0.85 | UNVERIFIED | 无量纲（含比例/权重/门槛，非全部0–1）<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / OVERRIDDEN |
| <a id="par-territory-jaguar_territory-observation_value-d3cd07b94f"></a>**PAR-TERRITORY-JAGUAR_TERRITORY-OBSERVATION_VALUE-D3CD07B94F**<br>领地观察价值数据权重<br>配置领地观察价值数据权重；适用对象与分支见来源、使用条件和关联公式。 | 0.5 → 0.95 | UNVERIFIED | 无量纲（含比例/权重/门槛，非全部0–1）<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / OVERRIDDEN |
| <a id="par-territory-jaguar_territory-rest_anchors-1e4559a694"></a>**PAR-TERRITORY-JAGUAR_TERRITORY-REST_ANCHORS-1E4559A694**<br>场景属性：rest_anchors<br>配置SubResource/Zone_F的rest_anchors；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → PackedVector3Array(28, 0, -48) | UNVERIFIED | 混合/世界坐标；分量见源属性语义<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-territory-jaguar_territory-scent_anchors-afbf4835af"></a>**PAR-TERRITORY-JAGUAR_TERRITORY-SCENT_ANCHORS-AFBF4835AF**<br>场景属性：scent_anchors<br>配置SubResource/Zone_E的scent_anchors；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → PackedVector3Array(-10, 0, -47) | UNVERIFIED | 混合/世界坐标；分量见源属性语义<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-territory-jaguar_territory-scent_anchors-d95c605a5d"></a>**PAR-TERRITORY-JAGUAR_TERRITORY-SCENT_ANCHORS-D95C605A5D**<br>场景属性：scent_anchors<br>配置SubResource/Zone_F的scent_anchors；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → PackedVector3Array(27, 0, -45) | UNVERIFIED | 混合/世界坐标；分量见源属性语义<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-territory-jaguar_territory-search_anchors-4a712c53b7"></a>**PAR-TERRITORY-JAGUAR_TERRITORY-SEARCH_ANCHORS-4A712C53B7**<br>场景属性：search_anchors<br>配置SubResource/Zone_B的search_anchors；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → PackedVector3Array(-25.075, 0, -17) | UNVERIFIED | 混合/世界坐标；分量见源属性语义<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-territory-jaguar_territory-search_anchors-8deddc02bb"></a>**PAR-TERRITORY-JAGUAR_TERRITORY-SEARCH_ANCHORS-8DEDDC02BB**<br>场景属性：search_anchors<br>配置SubResource/Zone_F的search_anchors；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → PackedVector3Array(24, 0, -44) | UNVERIFIED | 混合/世界坐标；分量见源属性语义<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-territory-jaguar_territory-search_anchors-f5f0a42f30"></a>**PAR-TERRITORY-JAGUAR_TERRITORY-SEARCH_ANCHORS-F5F0A42F30**<br>场景属性：search_anchors<br>配置SubResource/Zone_D的search_anchors；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → PackedVector3Array(1, 0, -32) | UNVERIFIED | 混合/世界坐标；分量见源属性语义<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-territory-jaguar_territory-travel_anchor-1f6b8721ba"></a>**PAR-TERRITORY-JAGUAR_TERRITORY-TRAVEL_ANCHOR-1F6B8721BA**<br>日常旅行锚点局部坐标<br>配置日常旅行锚点局部坐标；适用对象与分支见来源、使用条件和关联公式。 | Vector3.ZERO → Vector3(24, 0, -26) | UNVERIFIED | 混合/世界坐标；分量见源属性语义<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / OVERRIDDEN |
| <a id="par-territory-jaguar_territory-travel_anchor-353968dc5f"></a>**PAR-TERRITORY-JAGUAR_TERRITORY-TRAVEL_ANCHOR-353968DC5F**<br>日常旅行锚点局部坐标<br>配置日常旅行锚点局部坐标；适用对象与分支见来源、使用条件和关联公式。 | Vector3.ZERO → Vector3(-2, 0, -32) | UNVERIFIED | 混合/世界坐标；分量见源属性语义<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / OVERRIDDEN |
| <a id="par-territory-jaguar_territory-travel_anchor-464de7261a"></a>**PAR-TERRITORY-JAGUAR_TERRITORY-TRAVEL_ANCHOR-464DE7261A**<br>日常旅行锚点局部坐标<br>配置日常旅行锚点局部坐标；适用对象与分支见来源、使用条件和关联公式。 | Vector3.ZERO → Vector3(28, 0, -48) | UNVERIFIED | 混合/世界坐标；分量见源属性语义<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / OVERRIDDEN |
| <a id="par-territory-jaguar_territory-travel_anchor-569f446240"></a>**PAR-TERRITORY-JAGUAR_TERRITORY-TRAVEL_ANCHOR-569F446240**<br>日常旅行锚点局部坐标<br>配置日常旅行锚点局部坐标；适用对象与分支见来源、使用条件和关联公式。 | Vector3.ZERO → Vector3(-10, 0, -47) | UNVERIFIED | 混合/世界坐标；分量见源属性语义<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / OVERRIDDEN |
| <a id="par-territory-jaguar_territory-travel_anchor-aa5ee9754a"></a>**PAR-TERRITORY-JAGUAR_TERRITORY-TRAVEL_ANCHOR-AA5EE9754A**<br>日常旅行锚点局部坐标<br>配置日常旅行锚点局部坐标；适用对象与分支见来源、使用条件和关联公式。 | Vector3.ZERO → Vector3(-27, 0, 0) | UNVERIFIED | 混合/世界坐标；分量见源属性语义<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / OVERRIDDEN |
| <a id="par-territory-jaguar_territory-travel_anchor-de7294360e"></a>**PAR-TERRITORY-JAGUAR_TERRITORY-TRAVEL_ANCHOR-DE7294360E**<br>日常旅行锚点局部坐标<br>配置日常旅行锚点局部坐标；适用对象与分支见来源、使用条件和关联公式。 | Vector3.ZERO → Vector3(-25.075, 0, -17) | UNVERIFIED | 混合/世界坐标；分量见源属性语义<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / OVERRIDDEN |
| <a id="par-territory-jaguar_territory-water_check_anchors-b2a1662a58"></a>**PAR-TERRITORY-JAGUAR_TERRITORY-WATER_CHECK_ANCHORS-B2A1662A58**<br>场景属性：water_check_anchors<br>配置SubResource/Zone_C的water_check_anchors；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → PackedVector3Array(25, 0, -21) | UNVERIFIED | 混合/世界坐标；分量见源属性语义<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-territory-jaguar_territory-water_check_anchors-cfcd034e0b"></a>**PAR-TERRITORY-JAGUAR_TERRITORY-WATER_CHECK_ANCHORS-CFCD034E0B**<br>场景属性：water_check_anchors<br>配置SubResource/Zone_F的water_check_anchors；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → PackedVector3Array(26, 0, -44) | UNVERIFIED | 混合/世界坐标；分量见源属性语义<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |

### 类别 H

| ID／名称／用途 | 默认 → 当前实现 | 运行时有效值 | 单位／范围 | 增大／减小 | 设计／实现状态 |
|---|---|---|---|---|---|
| <a id="par-territory-jaguar_territory_map-land_surface_height"></a>**PAR-TERRITORY-JAGUAR_TERRITORY_MAP-LAND_SURFACE_HEIGHT**<br>陆地许可判定表面高度门槛<br>配置陆地许可判定表面高度门槛；适用对象与分支见来源、使用条件和关联公式。 | 0.05 → 0.05 | J01:JaguarTerritory=0.05 | m<br>UNKNOWN | ↑N/A（编码/选择值，不能按大或小调平衡）<br>↓N/A（编码/选择值，不能按大或小调平衡） | UNKNOWN / VERIFIED |
| <a id="par-territory-jaguar_territory_test-size-a3a09953da"></a>**PAR-TERRITORY-JAGUAR_TERRITORY_TEST-SIZE-A3A09953DA**<br>场景属性：size<br>配置Overview的size；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → 108.0 | UNVERIFIED | m（当前世界坐标约定）<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |

### 类别 J

| ID／名称／用途 | 默认 → 当前实现 | 运行时有效值 | 单位／范围 | 增大／减小 | 设计／实现状态 |
|---|---|---|---|---|---|
| <a id="par-territory-jaguar_territory_map-land"></a>**PAR-TERRITORY-JAGUAR_TERRITORY_MAP-LAND**<br>技术常量：LAND<br>源码中固定的技术/复合常量；完整表达式和实际使用位置保留，未推断负责人意图。 | 1 → 1 | J01:JaguarTerritory=1 | bitmask（位标）<br>N/A…N/A | ↑N/A（编码/选择值，不能按大或小调平衡）<br>↓N/A（编码/选择值，不能按大或小调平衡） | UNKNOWN / VERIFIED |
| <a id="par-territory-jaguar_territory_map-shallow_water"></a>**PAR-TERRITORY-JAGUAR_TERRITORY_MAP-SHALLOW_WATER**<br>技术常量：SHALLOW_WATER<br>源码中固定的技术/复合常量；完整表达式和实际使用位置保留，未推断负责人意图。 | 2 → 2 | J01:JaguarTerritory=2 | bitmask（位标）<br>N/A…N/A | ↑N/A（编码/选择值，不能按大或小调平衡）<br>↓N/A（编码/选择值，不能按大或小调平衡） | UNKNOWN / VERIFIED |
| <a id="par-territory-jaguar_territory_map-swim"></a>**PAR-TERRITORY-JAGUAR_TERRITORY_MAP-SWIM**<br>技术常量：SWIM<br>源码中固定的技术/复合常量；完整表达式和实际使用位置保留，未推断负责人意图。 | 4 → 4 | J01:JaguarTerritory=4 | bitmask（位标）<br>N/A…N/A | ↑N/A（编码/选择值，不能按大或小调平衡）<br>↓N/A（编码/选择值，不能按大或小调平衡） | UNKNOWN / VERIFIED |
| <a id="par-territory-jaguar_territory_zone-allowed_movement_modes"></a>**PAR-TERRITORY-JAGUAR_TERRITORY_ZONE-ALLOWED_MOVEMENT_MODES**<br>区域通行许可位标<br>配置区域通行许可位标；适用对象与分支见来源、使用条件和关联公式。 | 7 → 7 | J01:JaguarTerritory/@zones/0=2; J01:JaguarTerritory/@zones/1=7; J01:JaguarTerritory/@zones/2=4; J01:JaguarTerritory/@zones/3=7; J01:JaguarTerritory/@zones/4=7; J01:JaguarTerritory/@zones/5=7; J01:JaguarTerritory/@zones/6=2 | bitmask（位标）<br>N/A…N/A | ↑N/A（编码/选择值，不能按大或小调平衡）<br>↓N/A（编码/选择值，不能按大或小调平衡） | UNKNOWN / OVERRIDDEN |
| <a id="par-territory-jaguar_territory-allowed_movement_modes-24490842c8"></a>**PAR-TERRITORY-JAGUAR_TERRITORY-ALLOWED_MOVEMENT_MODES-24490842C8**<br>区域通行许可位标<br>配置区域通行许可位标；适用对象与分支见来源、使用条件和关联公式。 | 7 → 4 | UNVERIFIED | bitmask（位标）<br>N/A…N/A | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / OVERRIDDEN |
| <a id="par-territory-jaguar_territory-allowed_movement_modes-b0685cfdc7"></a>**PAR-TERRITORY-JAGUAR_TERRITORY-ALLOWED_MOVEMENT_MODES-B0685CFDC7**<br>区域通行许可位标<br>配置区域通行许可位标；适用对象与分支见来源、使用条件和关联公式。 | 7 → 2 | UNVERIFIED | bitmask（位标）<br>N/A…N/A | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / OVERRIDDEN |
| <a id="par-territory-jaguar_territory-allowed_movement_modes-dda56be2ac"></a>**PAR-TERRITORY-JAGUAR_TERRITORY-ALLOWED_MOVEMENT_MODES-DDA56BE2AC**<br>区域通行许可位标<br>配置区域通行许可位标；适用对象与分支见来源、使用条件和关联公式。 | 7 → 2 | UNVERIFIED | bitmask（位标）<br>N/A…N/A | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / OVERRIDDEN |

### 类别 K

| ID／名称／用途 | 默认 → 当前实现 | 运行时有效值 | 单位／范围 | 增大／减小 | 设计／实现状态 |
|---|---|---|---|---|---|
| <a id="par-territory-jaguar_territory_debug-debug_visible"></a>**PAR-TERRITORY-JAGUAR_TERRITORY_DEBUG-DEBUG_VISIBLE**<br>调试可视化开关<br>配置调试可视化开关；适用对象与分支见来源、使用条件和关联公式。 | true → true | J01:JaguarTerritory/TerritoryDebug=True | N/A（开关）<br>N/A…N/A | ↑true启用该分支；是否有生产调用见条件。<br>↓false关闭该分支，不等同删除实现。 | UNKNOWN / VERIFIED |
| <a id="par-territory-jaguar_territory_debug-label_height"></a>**PAR-TERRITORY-JAGUAR_TERRITORY_DEBUG-LABEL_HEIGHT**<br>领地调试文字高度<br>配置领地调试文字高度；适用对象与分支见来源、使用条件和关联公式。 | 3.0 → 3.0 | J01:JaguarTerritory/TerritoryDebug=3.0 | m（按当前世界坐标约定）<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-territory-jaguar_territory_test-current-7217def707"></a>**PAR-TERRITORY-JAGUAR_TERRITORY_TEST-CURRENT-7217DEF707**<br>场景属性：current<br>配置Overview的current；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → true | UNVERIFIED | N/A（开关）<br>N/A…N/A | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-territory-jaguar_territory_test-offset_left-dac344fbad"></a>**PAR-TERRITORY-JAGUAR_TERRITORY_TEST-OFFSET_LEFT-DAC344FBAD**<br>场景属性：offset_left<br>配置UI/Status的offset_left；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → 16.0 | UNVERIFIED | UNKNOWN<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-territory-jaguar_territory_test-offset_top-5405e2e53d"></a>**PAR-TERRITORY-JAGUAR_TERRITORY_TEST-OFFSET_TOP-5405E2E53D**<br>场景属性：offset_top<br>配置UI/Status的offset_top；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → 16.0 | UNVERIFIED | UNKNOWN<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-territory-jaguar_territory_test-position-04631adcf3"></a>**PAR-TERRITORY-JAGUAR_TERRITORY_TEST-POSITION-04631ADCF3**<br>场景属性：position<br>配置Overview的position；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → Vector3(0, 85, -22) | UNVERIFIED | 混合/世界坐标；分量见源属性语义<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-territory-jaguar_territory_test-probe_speed"></a>**PAR-TERRITORY-JAGUAR_TERRITORY_TEST-PROBE_SPEED**<br>领地测试球速度<br>配置领地测试球速度；适用对象与分支见来源、使用条件和关联公式。 | 3.0 → 3.0 | UNVERIFIED | m/s<br>UNKNOWN | ↑相应速度/变化率/幅度更高；须区分控制输入、角色速度和反馈幅度。<br>↓相应变化更慢/更弱；实际结果还受限幅、状态、碰撞约束。 | UNKNOWN / IMPLEMENTED |
| <a id="par-territory-jaguar_territory_test-projection-cde68a6f03"></a>**PAR-TERRITORY-JAGUAR_TERRITORY_TEST-PROJECTION-CDE68A6F03**<br>场景属性：projection<br>配置Overview的projection；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → 1 | UNVERIFIED | UNKNOWN<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-territory-jaguar_territory_test-rotation_degrees-1e3df4d989"></a>**PAR-TERRITORY-JAGUAR_TERRITORY_TEST-ROTATION_DEGREES-1E3DF4D989**<br>场景属性：rotation_degrees<br>配置Overview的rotation_degrees；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → Vector3(-90, 0, 0) | UNVERIFIED | degree<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-territory-jaguar_territory_test-theme_override_colors_font_shadow_color-fa1c7502b9"></a>**PAR-TERRITORY-JAGUAR_TERRITORY_TEST-THEME_OVERRIDE_COLORS_FONT_SHADOW_COLOR-FA1C7502B9**<br>场景属性：theme_override_colors/font_shadow_color<br>配置UI/Status的theme_override_colors/font_shadow_color；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → Color(0, 0, 0, 1) | UNVERIFIED | RGBA分量<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-territory-jaguar_territory_test-theme_override_constants_shadow_offset_x-3fb4e24a66"></a>**PAR-TERRITORY-JAGUAR_TERRITORY_TEST-THEME_OVERRIDE_CONSTANTS_SHADOW_OFFSET_X-3FB4E24A66**<br>场景属性：theme_override_constants/shadow_offset_x<br>配置UI/Status的theme_override_constants/shadow_offset_x；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → 2 | UNVERIFIED | UNKNOWN<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-territory-jaguar_territory_test-theme_override_constants_shadow_offset_y-2394abd12b"></a>**PAR-TERRITORY-JAGUAR_TERRITORY_TEST-THEME_OVERRIDE_CONSTANTS_SHADOW_OFFSET_Y-2394ABD12B**<br>场景属性：theme_override_constants/shadow_offset_y<br>配置UI/Status的theme_override_constants/shadow_offset_y；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → 2 | UNVERIFIED | UNKNOWN<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |
| <a id="par-territory-jaguar_territory_test-theme_override_font_sizes_font_size-d6c05f6ba6"></a>**PAR-TERRITORY-JAGUAR_TERRITORY_TEST-THEME_OVERRIDE_FONT_SIZES_FONT_SIZE-D6C05F6BA6**<br>场景属性：theme_override_font_sizes/font_size<br>配置UI/Status的theme_override_font_sizes/font_size；位置/形状/光色等归场景，不自动等同玩法平衡。 | UNKNOWN（场景显式值不是引擎默认；若绑定脚本可追源ID） → 17 | UNVERIFIED | UNKNOWN<br>UNKNOWN | ↑按该属性分量改变摆放/形状/显示；方向取决于轴和对象，不能一概当作更强。<br>↓反向改变对应分量；会间接影响通行、视线或构图，需人工核对。 | UNKNOWN / IMPLEMENTED |

### 本系统公式与计算案例

下列例子是说明运算步骤，不是新批准的设计值。每个公式的参数依赖由FORMULAS.json中的Parameter ID关联；同一参数修改后必须复核所有引用它的公式。

#### F-TERRITORY-PERMIT — 领地通行许可与走廊半径

先排除巢圈，再看区域许可和已配置水道；许可标签不是真实水深。

计算顺序：corridor_radius=max(0,width/2-routes.jaguar_radius); nest_horizontal_distance<nest_exclusion_radius拒绝; LAND if center_y-jaguar_height>land_surface_height; 区域允许位标按OR合并；水道最近距离<=radius

取整：浮点计算；未显式取整。限制：以表达式中的clamp/min/max及使用条件为准。条件：当前源码分支；动态场景结果不据此冒充实测。

例子：若水道宽2m，球半径.4m，中心可偏离中线.6m。1|2|4=7为三种许可，不代表速度7。

输入参数ID：PAR-TERRITORY-JAGUAR_TERRITORY_MAP-CONNECTOR_HALF_WIDTH、PAR-TERRITORY-JAGUAR_TERRITORY_MAP-LAND_SURFACE_HEIGHT、PAR-TERRITORY-JAGUAR_TERRITORY_MAP-NEST_EXCLUSION_RADIUS、PAR-TERRITORY-JAGUAR_TERRITORY_MAP-LAND、PAR-TERRITORY-JAGUAR_TERRITORY_MAP-SHALLOW_WATER、PAR-TERRITORY-JAGUAR_TERRITORY_MAP-SWIM、PAR-TERRITORY-JAGUAR_TERRITORY_ZONE-ALLOWED_MOVEMENT_MODES、PAR-WORLD-WAYPOINT_ROUTES-JAGUAR_RADIUS。输出是上述表达式的结果；不是另一个独立维护的配置值。

代码来源：scripts/level01/jaguar_territory_map.gd:setup/allowed。公式状态：UNKNOWN；UNVERIFIED（除另列启动采样值外）。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。

### 改数值之前

先从Parameter ID查询注册表的calculation_dependencies、formula_ids、scene_overrides、use_sites和runtime_assignments。后两项含词法候选，必须核对对象身份；确认覆盖链见注册表notes和[覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)。当前所属系统改变不重建Parameter ID；重命名要保留迁移别名。

未确认：绝大多数正式设计值、未采样状态的动态最终值、真实摄像头/USB/音频体感。纯配置直接赋值的公式为N/A；未知上下限或历史为UNKNOWN，不能猜测。
<!-- PARAMETER_REGISTRY_GENERATED_END -->
