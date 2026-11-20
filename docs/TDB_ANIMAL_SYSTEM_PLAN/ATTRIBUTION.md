# 第三方占位模型署名

## P15 Windows 随包署名与资产余项（2026-11-20）

| 运行资产 | 来源与派生 |
|---|---|
| 母鳄 `caiman_tripo_v2.glb`、P04/P06 动画 | NHMWien / Natural History Museum Vienna 黑凯门鳄扫描。工程重新绑骨、制作动作，并用用户提供的 Tripo 候选拟合口腔、绑定到头颌。原 ZIP、贴图与派生哈希见清单。旧网格署名见下。 |
| 幼体 `juvenile_tripo_v2.glb`、P04 idle/alert | DigitalLife3D 的居氏侏儒凯门鳄幼体，实际物种为 *Paleosuchus palpebrosus*。工程去扫描底板、重绑前爪、制作动作，并拟合 Tripo 口腔。来源与内嵌 CC BY-NC 4.0 见下。 |
| 美洲豹 P09 v3、P09 AnimationSet | Ear.Rodriguez 的 Jaguar。原 GLB 内嵌 CC BY 4.0。工程保留原材质，适配舌根、喉部权重与四足支撑并制作新片段。 |
| 泰加蜥 P10 与旧蜥网格 | Froggreen 的 Lizard（原内部命名 tuatara），内嵌 CC BY 4.0。工程以该选用网格派生 P10 动作与口部、足底插槽适配。 |

源链接、原始字节和哈希随 [资产清单](ASSET_MANIFEST.md) 与 [JSON 清单](ASSET_MANIFEST.json) 保留。Tripo 口腔仅记录用户提供与生成器已有元数据，收据和费用历史仍 UNKNOWN。本轮未取得新资产。待验实景包括母幼口缘与闭颌接缝、幼体扫描边缘、豹四足/颌舌变形和蜥近岸浮游。幼体渲染成本及完整导出运行待实测。

## P02.3幼体接收与派生说明（2026-11-17）

新增原始幼体：`assets/models/animals/black_caiman_child/model_32_-_cuviers_dwarf_caiman.glb`。内嵌作者DigitalLife3D（https://sketchfab.com/DigitalLife3D），来源：https://sketchfab.com/3d-models/model-32-cuviers-dwarf-caiman-cfded694ed2e4d078c498fd2d5aed4ee ，内嵌CC-BY-NC-4.0及 http://creativecommons.org/licenses/by-nc/4.0/ 。只保留既有元数据，不设许可审核前置；原下载日期未知，接收日2026-11-17。实际源物种按作者为Paleosuchus palpebrosus，不冒称黑凯门鳄。

原GLB未改。派生静态幼体副本移除扫描底板面，保留UV/材质，再做基于地图的等比缩放/坐标对齐。母体派生同样只做显示标定；豹/蜥最终场景直接引用原GLB，不改skin/clip/材质字节。所有来源/派生SHA256及处理版本见ASSET_MANIFEST.json和prepared/*.provenance.json。此说明不代表原作者背书，人工年龄/外观验收仍待确认。

## 2026-11-17新文件/正式选用增量

- 用户鳄原包来源：https://sketchfab.com/3d-models/black-caiman-nhmw-zoo-hs-31559-60234b94b7d34c538dad2a9ac6ca03ae 。作者来源标签NHMWien / Natural History Museum Vienna（OBJ内只有Artec导出器信息，非作者证明）；派生GLB只是原OBJ/MTL/PNG静态格式转换，未建骨/修形。原包和派生哈希见清单；原下载日未知，本轮接收日2026-11-17。
- jaguar.glb内嵌作者Ear.Rodriguez（https://sketchfab.com/Ear.Rodriguez），来源：https://sketchfab.com/3d-models/jaguar-91c61c329d2a4668816f81f08dfcd492 ，内嵌CC-BY-4.0及 http://creativecommons.org/licenses/by/4.0/ 。原文件未改，只审计和预览。
- Froggreen蜥网格由用户正式选用，原作者/来源/技术文件名/哈希保留；不表示完整动画已经完成。幼体候选未取得，不计为已使用素材。

按用户指令不设许可审核前置，保留已有元数据，不编造审核结论。以下为历史记录，其中“豹未取得”以此增量更正。

Black Caiman by ograndiosolil — https://sketchfab.com/3d-models/black-caiman-3981f8c8f0e24821b17d6ae543bf1952

Lizard by Froggreen — https://sketchfab.com/3d-models/lizard-2405fa5c4338474ebb646a21aaf81f2d

两者内嵌许可均为 **Creative Commons Attribution 4.0 International (CC BY 4.0)**：https://creativecommons.org/licenses/by/4.0/ 。作者主页分别为 https://sketchfab.com/ograndiosolil 与 https://sketchfab.com/Froggreen 。来源为工程既有GLB，原下载日期未知；SHA256见ASSET_MANIFEST.json。

本轮原GLB未改。独立预览仅施加旧展示比例/旋转；ignored暂存导出为Blender原rig重导出，另有仅保留idle的实验副本，均非作者背书。分发派生文件时应附此署名、许可链接及修改说明；暂存文件不因导出而丢弃原作者权利。

当前在线页面403，权利链与发布条件UNVERIFIED；此文件记录内嵌授权事实，不代表法律审查。未取得的豹/其他候选不计入已使用素材，不虚构其署名许可版本。
