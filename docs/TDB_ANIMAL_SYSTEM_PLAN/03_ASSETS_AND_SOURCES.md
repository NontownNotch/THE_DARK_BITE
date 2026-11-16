# 资产候选与技术依据

核查日期2026-11-17。只核实网页信息，未下载验证模型、蒙皮、动作；本包不含第三方资产。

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
