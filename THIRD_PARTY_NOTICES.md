# THE DARK BITE · 第三方署名与许可

[项目版权声明](LICENSE)仅覆盖工作室享有权利的原创部分。下列作品的权利归各自权利人。署名不代表原作者为本项目背书，也不表示已取得额外授权。

**发布前请先检查**　幼体模型带有非商业限制。菜单音乐、美洲豹试听音效、母鳄扫描和部分录音的授权范围仍待确认。下文的 **UNVERIFIED** 表示现有记录不足以确认相应使用或分发权限。发布源码、素材包或游戏前，需按实际包含的文件核实授权，必要时取得许可或移除、替换相关素材。

## 音乐

**We Still Don't Trust You** · Future, Metro Boomin & The Weeknd。词曲及录音版权声明见 [README 的音乐署名](README.md#music)。项目将提供的 WAV 转码为菜单音乐 `assets/audio/main_menu_music.ogg`。词曲与录音在游戏中的使用、随包分发和仓库公开授权均为 **UNVERIFIED**。

## 动物模型

| 原作与作者 | 项目中的使用和改动 | 许可依据 |
| --- | --- | --- |
| [Black Caiman (NHMW-ZOO-HS-31559)](https://sketchfab.com/3d-models/black-caiman-nhmw-zoo-hs-31559-60234b94b7d34c538dad2a9ac6ca03ae) · NHMWien / Natural History Museum Vienna | 母体扫描转换为 GLB，重新绑骨、适配口腔并制作动画 | 已记录来源，具体许可 **UNVERIFIED** |
| [Model 32 – Cuvier’s Dwarf Caiman](https://sketchfab.com/3d-models/model-32-cuviers-dwarf-caiman-cfded694ed2e4d078c498fd2d5aed4ee) · DigitalLife3D | 用作幼体。移除扫描底板，调整前爪绑定、口腔与动画 | [CC BY-NC 4.0](https://creativecommons.org/licenses/by-nc/4.0/)，仅限非商业用途，商业使用需另行授权 |
| [Jaguar](https://sketchfab.com/3d-models/jaguar-91c61c329d2a4668816f81f08dfcd492) · Ear.Rodriguez | 调整口舌权重和四足支撑，制作动画 | [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) |
| [Lizard](https://sketchfab.com/3d-models/lizard-2405fa5c4338474ebb646a21aaf81f2d) · Froggreen | 用作泰加蜥。适配口部、足底和动画 | [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) |
| [Black Caiman](https://sketchfab.com/3d-models/black-caiman-3981f8c8f0e24821b17d6ae543bf1952) · ograndiosolil | 仓库保留的早期占位模型，与现用母体扫描分列 | [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) |

母体和幼体还使用了项目提供的 Tripo 口腔素材。原始候选与派生内容的授权凭证 **UNVERIFIED**。模型署名和许可取自[原始资产记录](docs/TDB_ANIMAL_SYSTEM_PLAN/ATTRIBUTION.md)与[模型清单](docs/TDB_ANIMAL_SYSTEM_PLAN/ASSET_MANIFEST.json)中的来源标签和文件元数据。

## 环境与界面

以下四组环境素材由 [Poly Haven 以 CC0 发布](https://polyhaven.com/license)，用于河岸地表、白木、阔叶植被及树冠叶片。

| 素材 | 作者 |
| --- | --- |
| [Brown Mud Leaves 01](https://polyhaven.com/a/brown_mud_leaves_01) | Rob Tuytel |
| [Dead Tree Trunk 02](https://polyhaven.com/a/dead_tree_trunk_02) | Jenelle van Heerden、Rico Cilliers |
| [Calathea Orbifolia 01](https://polyhaven.com/a/calathea_orbifolia_01) | Rico Cilliers、Rob Tuytel |
| [Pachira Aquatica 01](https://polyhaven.com/a/pachira_aquatica_01) | Rico Cilliers、Rob Tuytel |

- **Source Han Sans SC Bold** · Copyright 2014–2025 Adobe。保留字体名称 Source。见随附的 [SIL Open Font License 1.1 全文](assets/fonts/source_han_sans/LICENSE.txt)。
- **DualSense 按键图标** · L1、L2、R1、R2。Copyright (c) 2024 Al. Lopez。见随附的 [MIT 许可全文](assets/textures/ui/dualsense/LICENSE.txt)。
- [UI 参考图](references/ui/README.md)由项目提供。原作者和再分发权限 **UNVERIFIED**。

## 声音与触觉

### 游戏中的录音

| 用途 | 来源、处理及许可 |
| --- | --- |
| 幼体弱警报 | 眼镜凯门鳄接触叫，来源为 Nicolas Mathevon、Thierry Aubin、Amélie Vergne 的[美国声学学会研究演示](https://acoustics.org/pressroom/httpdocs/165th/1pAB1_Mathevon.html)。取原 WAV 循环播放，分发许可 **UNVERIFIED**。 |
| 幼体强警报 | [Spatial release from masking in crocodilians 研究数据](https://doi.org/10.5281/zenodo.5971364)，Julie Thévenet、Léo Papet、Nicolas Mathevon、Nicolas Grimault、Michael Greenfield、Zilca Campos、Nicolas Boyer。截取巴拉圭凯门鳄幼体实验回放前 17 秒。[CC BY 4.0](https://creativecommons.org/licenses/by/4.0/)。 |
| 美洲豹低吼与嘶声 | Sound Ideas，经 [SoundDogs](https://sounddogs.com/search?category=Animals&subcategory=Jaguars) 提供。编号 10287004、10465880 的试听片段经裁切、单声道转换后用于游戏。10465358 仅作参考。正式使用和分发授权 **UNVERIFIED**。 |
| 林风、跃水与四段水步 | Nox_Sound，依据 `forest_wind.wav`、`Footsteps_Water_Jump_Big_02.wav`、`guard/jaguar_water_step_01.wav` 至 `04.wav` 的作者字段。水步另有低频触觉版本。分发许可 **UNVERIFIED**。 |
| 团聚短叫、夜林与游泳 | `brv_79_sm_audios2.wav`、`brv_79_sm_audios6.wav`、`brv_79_sm_audios7.wav`、`forest_night.wav`、`Output 1-2.wav` 及相关 NOX 触觉文件。原作者和分发范围 **UNVERIFIED**。 |
| 断枝 | [kyles · Freesound 452570](https://freesound.org/people/kyles/sounds/452570/)，转为游戏音效与触觉波形。[CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/)。 |

### 触觉波形与采样

以下录音经截取、滤波、转换为 PCM 或制作循环。各文件与派生波形的关系见[触觉来源](assets/haptics/SOURCES.json)、[处理参数](assets/haptics/BAKE.json)及[声音来源记录](assets/audio/sources/README.md)。

| 录音 | 用途 | 许可 |
| --- | --- | --- |
| [Stream Sounds](https://opengameart.org/content/stream-sounds) · kurt | 溪流与瀑布片段制成 `water_flow` 和 `water_turbulence` | [CC BY 3.0](https://creativecommons.org/licenses/by/3.0/) |
| [40 CC0 water / splash / slime SFX](https://opengameart.org/content/40-cc0-water-splash-slime-sfx) · rubberduck | 水花和捕食者扰动 | [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/) |
| [Wood Surface Rubbing 1_2](https://freesound.org/people/Joao_Janz/sounds/485320/) · Joao_Janz | 树根摩擦 | [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/) |
| [Daen23](https://freesound.org/people/Daen23/sounds/431627/)、[TheSupremeMuffinPooter](https://freesound.org/people/TheSupremeMuffinPooter/sounds/525275/)、[KoimeMatsuchiya](https://freesound.org/people/KoimeMatsuchiya/sounds/872227/) | 水波、布料摩擦、轻触样本与循环 | [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/) |

### 仓库中的参考录音

[`assets/audio/sources/`](assets/audio/sources/README.md) 保存原始链接、试听文件和处理记录。Godot 跳过此目录，公开源码仓库时仍需核对目录内文件的许可。

- Günter Tembrock / Tierstimmenarchiv 的豹叫录音及降噪剪辑。2002 年录音适用 [CC BY-SA 3.0 德国版](https://creativecommons.org/licenses/by-sa/3.0/de/)，1967 年录音适用 [CC BY-SA 3.0](https://creativecommons.org/licenses/by-sa/3.0/)。相应改编录音按各自许可相同方式共享。
- Freesound 的 Vortichez（树枝摩擦）和 Garuda1982（蛇嘶声）适用 [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/)。dawidwmika（湖中游泳）和 Sara Lana（入水，felix.blume 上传）为 [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/)。
- Guillermo 和 Amanda Luísa 的两段 iNaturalist 观察录音记录为 CC BY-NC，具体版本见[原观察一](https://www.inaturalist.org/observations/241289079)与[原观察二](https://www.inaturalist.org/observations/310228470)。
- Fábio Teixeira / Instituto Impacto、Northern Jaguar Project 的豹叫，以及 Vergne、Aubin、Taylor、Mathevon 的黑凯门鳄幼体录音，分发许可 **UNVERIFIED**。

## 引擎与外部依赖

- **Godot Engine 4.7.2 Standard** 采用 [MIT 许可](https://godotengine.org/license/)。分发游戏时请保留引擎许可信息，并随包提供对应版本的[引擎第三方版权与许可清单](https://github.com/godotengine/godot/blob/4.7.2-stable/COPYRIGHT.txt)。参见 [Godot 分发说明](https://docs.godotengine.org/en/stable/about/complying_with_licenses.html)。
- [Python 桥接依赖](bridge/requirements.txt)单独安装。MediaPipe 采用 [Apache 2.0](https://github.com/google-ai-edge/mediapipe/blob/master/LICENSE)。opencv-python 的打包代码采用 [MIT 许可](https://github.com/opencv/opencv-python/blob/4.x/LICENSE.txt)，内含组件见[第三方条款](https://github.com/opencv/opencv-python/blob/4.x/LICENSE-3RD-PARTY.txt)。
- Pose Landmarker 和 Face Landmarker 模型单独取得，来源与模型卡见[桥接说明](bridge/README.md)。如另行打包运行环境或模型，请核对实际版本附带的条款。
