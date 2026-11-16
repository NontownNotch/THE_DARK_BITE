# 资产候选与技术依据

## P02.3当前状态（2026-11-17，优先于旧缺失记录）

用户已提供DigitalLife3D Model32幼体GLB，真实文件/内嵌作者/来源/原始哈希已核验，幼体不再MISSING；实际源物种为其他凯门鳄，符合用户扩展范围。母、幼、豹、蜥四资产均有单位根派生场景，Godot导入通过；地图拟合尺寸和人工视觉待确认。此前三个幼体候选及403记录保留为历史，不再要求重复下载已取得文件。当前文件/工具/验收见ASSET_MANIFEST顶部；未开始P03造骨或生产迁移。

## 2026-11-17最新输入（优先于旧候选表）

用户提供NHMW鳄ZIP及Ear.Rodriguez豹GLB，已审计/导入；现有蜥由用户正式选用。技术明细、SHA256、派生路径与当前3个幼体候选见ASSET_MANIFEST顶部/JSON；旧“豹未取得/蜥选用阻碍”失效。NHMW扫描被用户否定为幼体，退出幼体推荐；其他鳄类幼体允许使用，仍全部免费，不设许可审核前置。

扩大范围后的3候选：DigitalLife3D Model32幼体侏儒凯门鳄（作者明确Juvenile，其他物种现在允许；下载403，仍需文件/年龄外观核验）、Remeshy Cartoon Baby Crocodile（Free、GLB/STL但卡通玩具）、Kooki3D Baby Gator（搜索页Free/Open priced、STL/chibi，403）。URL/格式/获取失败/成本均见清单；全部未下载，不把作者baby称呼或小尺寸当视觉验收。

核查日期2026-11-17。只核实网页信息，未下载验证模型、蒙皮、动作；本包不含第三方资产。

2026-11-17用户增补：**全部素材免费**，不再采用付费购买或订阅候选；范围明确包含幼体黑凯门鳄。用户随后要求忽略许可审核：当前只以免费、物种、文件与技术/视觉条件筛选，保留来源和既有元数据，不将许可核验设为前置。本增补覆盖下方历史许可前置。幼体本轮免费路线详见[ASSET_MANIFEST.md](ASSET_MANIFEST.md)“幼体黑凯门鳄增补”；优先评估现有CC-BY-4.0鳄网格的幼体派生。准确幼体扫描可进入候选；NC仅记录已有元数据，不再作为阻碍。未取得文件，技术可用仍待核验。旧付费候选仅保留历史，不进入实施。

|用途|候选|网页信息与限制|
|---|---|---|
|准确黑凯门鳄外形|[Darwin Museum CC0 collection](https://sketchfab.com/darwinmuseum.ru/collections/state-darwin-museum-ru-cc0-4fa3317cd324488f9145c71f5b6bc9b6)|检索含Black caiman；集合名CC0不能替代单资产许可。直接访问遇403，需确认具体模型页面。未证实骨架/动画。|
|鳄类替代|[Crocodile — planeta-elefante](https://sketchfab.com/3d-models/crocodile-172fe452ff70488191ba92779e5f4c31)|页面CC Attribution，4.9k三角；没有动作说明，未确认黑凯门鳄物种。|
|美洲豹|[jaguar — Ear.Rodriguez](https://sketchfab.com/3d-models/jaguar-91c61c329d2a4668816f81f08dfcd492)|页面CC Attribution，25.9k三角，AR用途说明；未证实绑定/动画。|
|泰加蜥|优先工程现有GLB|知识库称1 skin、3 clips；需实际文件核查物种/许可/片段。此次未确认可靠的免费完整绑定泰加蜥，不拿头骨扫描充当角色。|

每物种最多试3候选。优先已有合法资源，再免费准确物种，再允许修改的近似动物，最后形体代理。登录下载需要用户时给准确链接和格式，独立工程工作可继续；资产阶段仍标BLOCKED。网页免费不保证权利链，来源于他人商业包的转传不选。近似动物标明物种不准确。

资产清单必须含asset_id、准确物种、作者、来源URL、许可全称/版本/URL、署名文本、下载日期、SHA256、原始/派生路径、三角/skin/骨数、clip名称/时长/loop、贴图、尺度/前向、工具版本、权重和视觉状态。许可未知不宣告可发布。

Agent生成Blender脚本build_rig.py、bake_actions.py、export_glb.py及配置JSON（可合并但支持单动作重烘）。保留原始资产；重复运行不重复建骨/材质；记录随机种子和工具版本。先适配有效原rig，不能为了命名一致重绑好模型。

官方资料：

- [AnimationTree 使用/根运动](https://docs.godotengine.org/en/stable/tutorials/animation/animation_tree.html)：根运动提取后交移动控制；不自动保证碰撞。
- [AnimationTree 类](https://docs.godotengine.org/en/stable/classes/class_animationtree.html)：树控制播放过渡，AnimationPlayer管理clip。
- [CharacterBody3D](https://docs.godotengine.org/en/stable/classes/class_characterbody3d.html)：脚本控制体；惯性/浮力由项目实现。
- [ShapeCast3D](https://docs.godotengine.org/en/stable/classes/class_shapecast3d.html)：形状查询，Area查询显式开启；直线扫掠不覆盖旋转全过程。
- [SkeletonModifier3D](https://docs.godotengine.org/en/stable/classes/class_skeletonmodifier3d.html)：动画之后的骨骼修正入口，实际API须按项目版本验证。

stable链接随时间变。P00记录真实版本后固定版本文档，不因本文升级引擎。骨架、时序、步态、数值均为本项目设计，不是官方或动物学测量结论。
