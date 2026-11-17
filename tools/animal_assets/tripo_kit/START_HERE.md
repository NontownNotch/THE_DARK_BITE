# 免费 Tripo 口腔生成与回接：从这里开始

本工具包核实日期：2026-11-17。当前模型仍是v4，口部真实感**未获用户认可**。这里交付生成资料和回接工具，不宣称已获得Tripo模型，也不能保证生成器一定重建口腔。现有母幼骨架、修好的前爪、原模型和Main均保留。

最省操作的路线：你完成下面第1–5步，把两份GLB放进接收目录，再告诉Agent“Tripo文件已放好”。后续提取、拟合、绑定和实验场验收可继续交给Agent。第6–9步给出完整的手动回接流程及已准备的脚本。

## 0．打开这些文件

|用途|文件|
|---|---|
|母体：直接上传Tripo的单张图|[references/mother_input.png](references/mother_input.png)|
|幼体：直接上传Tripo的单张图|[references/juvenile_input.png](references/juvenile_input.png)|
|母体备用文字路线|[prompts/mother_text_to_3d.txt](prompts/mother_text_to_3d.txt)|
|幼体备用文字路线|[prompts/juvenile_text_to_3d.txt](prompts/juvenile_text_to_3d.txt)|
|每次生成记录模板|[receipts/candidate.template.json](receipts/candidate.template.json)|
|建模来源/受保护v4哈希|[kit_manifest.json](kit_manifest.json)|

两张上传图由本会话内置imagegen生成，已保存在项目内，不占Tripo积分；它们是待审阅概念参考，**不是生物学测量或已批准素材**。母体按黑凯门鳄成年头型，幼体按现有源Paleosuchus palpebrosus头型分别制作，不是成年缩放。只有图片输入时上传单张PNG，**不要把两只动物、多个视角拼成一张图**。原v4截图中的失真口腔不用于本路线。

## 1．先确认免费计划和可导出版本

1. 打开[Tripo Studio](https://studio.tripo3d.ai/)，自行登录，确认账号为Free、记下当前剩余积分及当月已用导出次数。无需绑定银行卡、购买积分或安装插件；不用API/CLI，Studio免费额度不等于API余额。
2. 官方目前列Free每月200积分、普通H2.5生成15积分；免费导出只支持H2.5，H系列文档列每月25次导出。**以你页面实际显示为准**，这些是官方文档信息，本工具包没有登录实测你的账号。[积分规则](https://www.tripo3d.ai/product-doc/getting-started/pricing-credits)、[H2.5导出规则](https://www.tripo3d.ai/product-doc/ai-3d-models/h-series-hd-model)
3. 进入Model/3D Workspace，选择Best Quality/HD Model/H Series后，**手动选择H2.5**。不要沿用默认H3.1，也不要选P系列；能试生成不代表Free能下载。
4. 找不到H2.5或导出要求订阅时，先停止并记录页面情况，不消耗积分去赌其他版本。第一次只生成母体一份，确认能免费下载GLB，再做幼体。

## 2．按90积分上限规划，先花15而非一次花完

|阶段|母体|幼体|普通生成按15积分计|
|---|---|---|---|
|第一轮|候选01|候选01|合计30；先验证母体15积分即可导出|
|必要时第二轮|候选02|候选02|再30，累计60|
|最后一次纠错|候选03|候选03|再30，累计90|

这是工作预算，不是Tripo收费保证。每角色最多3候选；余额不足时减次数。每次点击Generate前读取总报价，填记录；每次只能使用账号已有免费积分，不能出现购买/升级/支付步骤。剩下积分留作余量，不为“凑满200”继续生成。关闭Ultra、4K/8K升级、独立重纹理、Smart UV、Retopo、Rig、Animation、Segmentation等额外操作；2K/标准、三角拓扑优先。若某开关并非免费或报价改变，关闭后再核对。

## 3．推荐路线：单张图生3D

1. Image to 3D → H2.5；上传`mother_input.png`，一张图一个角色。
2. 标准/2K纹理、Triangle、额外后处理关闭。不要把上面的英文提示词再贴到图片入口：官方说明图生3D不同时支持文字输入。[图生3D步骤与限制](https://www.tripo3d.ai/product-doc/model-generation/image-to-3d)
3. 核对免费余额和报价再Generate，等状态完成。
4. 在3D视图中旋转、放大、从正面/侧面/斜上方看进嘴里；检查上下颚有真实厚度，内壁和舌面是几何，牙齿确实从牙龈长出，口腔没有被一块皮封住。把整个头部保留下来下载，之后只提取内口腔；不用付费分割功能。
5. 图像里看得见不代表背面也有几何。若内部只有黑贴图、烂三角/大片缺面、上下颚粘死、舌头漂浮，记为FAIL，不直接接入游戏。下一候选可换备用文字路线，或让Agent修参考图；仍计入该角色最多3次。
6. 母体成功导出后，用`juvenile_input.png`重复；不可把母体结果直接缩小当幼体。

## 4．备用路线：文字生3D

Text to 3D → H2.5 → 粘贴对应`*_text_to_3d.txt`，不上传图片，设置与积分核对同上。文字路线同样是候选生成，不能保证真实口腔。提示词已明确头部、45°张口、曲面内壁/硬腭、低位附着舌、后部软组织及大小错落牙齿；不是要求生成整只动物。[官方文字路线](https://www.tripo3d.ai/product-doc/model-generation/text-to-3d)

## 5．下载并放回项目（到这里即可交给Agent）

完成后Export → GLB → Include textures开启；不用Rig/Animation。只执行页面明确免费的H2.5下载。[官方导出步骤](https://www.tripo3d.ai/product-doc/export-and-integration/export-dcc)

保存为：

```text
C:/KAIXIN/the-dark-bite/assets/models/animals/tripo_incoming/
  mother/candidate_01.glb
  mother/candidate_01.receipt.json
  juvenile/candidate_01.glb
  juvenile/candidate_01.receipt.json
```

第二、三候选改成02/03，不覆盖01。把`candidate.template.json`复制为相应receipt并填写实际版本、生成链接/ID、时间、报价、消耗、剩余积分、是否免费下载；没有的字段留null，不编造。下载带有的原始元数据、署名、贴图/ZIP一并保留。若只拿到OBJ/FBX，把原ZIP和完整贴图也放同目录，不要只改后缀冒充GLB；准备脚本当前只接收真GLB，其他格式先由Agent离线转换。

incoming有.gdignore，不会自动进入Godot，也还没有完成接缝/权重适配。**不要覆盖现有v4文件。**此时可以发给Agent：

> Tripo母幼文件已放进tripo_incoming。请先核对receipt、哈希、真实口腔和纹理，再分别拟合口腔、保留现有39骨与前爪权重，输出新版本并在隔离预览验收。不要改Main或推进P04。

## 6．可选：创建Blender拟合工作副本

以下PowerShell命令都在项目根目录执行；使用已安装Blender，无需Tripo Bridge。

```powershell
& 'C:/Program Files/Blender Foundation/Blender 5.3/blender.exe' --background --factory-startup --python-exit-code 1 --python tools/animal_assets/tripo_kit/prepare_workspace.py -- --asset mother --candidate assets/models/animals/tripo_incoming/mother/candidate_01.glb --output tools/animal_assets/tripo_kit/workspaces/mother_candidate01.blend
```

幼体把`--asset mother`改成`juvenile`，两处路径也对应改成juvenile。已有输出会拒绝覆盖，换候选编号。脚本先核对v4制作源哈希，另存工作副本，隐藏旧程序口腔，将原骨架张到45°，把候选放在`TRIPO_CANDIDATE_UNFITTED`集合下；这只是准备，不是自动完成拟合。`TRIPO_ALIGN`空物体用于整体平移/旋转/均匀缩放候选；Target_JawHinge/HeadTop是原模型标记。

## 7．在工作副本中提取、分件和手工对齐

1. 打开新工作.blend，保留原`CaimanRig`的CTRL_jaw为45°。源皮肤/骨架不改；逐角色对齐候选的吻部方向、口宽、颌轴、咬合线和内壁。AI头壳只作提取来源，不能直接叠一整个新头到旧头上。
2. 在Tripo头的Edit Mode面选择中，选内口腔需要的面；Shift+D→Enter复制这些面，P→Selection分离。UV/纹理应保留。若L会选中整个头，就手工选面，不能机械按一个z切上下颌。
3. 上颚内壁、上牙龈/上牙命名`TRIPO_HEAD_Roof`、`TRIPO_HEAD_Teeth`等；下颚内壁、舌面、下牙龈/下牙命名`TRIPO_JAW_Floor`、`TRIPO_JAW_Tongue`等。每个对象只能由对应一根骨驱动。跨上下颌的桥接面必须分开或另行正确蒙皮，不能强塞一个前缀。
4. 只修改候选，修口缘和接缝、补缺面、调整牙齿错位/大小/材质。需要时对候选应用自身修改器/形态键；导出助手不接受未应用的修改器或预先绑定的Armature，以免双重变形。不要改原骨架rest或原前爪权重，也不要把原皮肤重命名为TRIPO部件。
5. 保留吻部上下厚度，口腔没有漂浮纸片/黑洞，眼睛和上颌不被下颌牵动；舌面应低位附着而不是人类伸舌。参考图只是目标，必要时依据真实鳄类资料修正。保存这份工作副本。

## 8．导出独立新版本：处理张口姿态到绑定空间

```powershell
& 'C:/Program Files/Blender Foundation/Blender 5.3/blender.exe' --background --factory-startup --python-exit-code 1 --python tools/animal_assets/tripo_kit/finalize_parts.py -- --workspace tools/animal_assets/tripo_kit/workspaces/mother_candidate01.blend --output-stem assets/models/animals/rigged/caiman_tripo_c01
```

助手只接受明确命名的上/下口腔部件；把45°视觉拟合空间逆变换回对应骨的绑定空间，然后给上部head=1、下部jaw=1，恢复闭口休止姿态。**不能把45°生成网格直接绑定到闭口骨架**，否则闭不上或再次张口会重复变形。助手保留原皮肤和39变形骨，排除旧程序口腔和候选整头，只导出所需部件；另存blend/GLB/同骨架RigMap/报告/独立preview.json。存在同名交付会拒绝覆盖。不会修改默认landmarks、Main或生产配置。

这不是一键自动拟合：只有第7步真正分件、对齐后才可执行。初次真实Tripo导出/接缝质量仍需验收。没有TRIPO_HEAD或TRIPO_JAW部件时助手会报错，不能以导出文件存在当作通过。

## 9．Godot回看与最终验收

新增GLB先由Godot导入；可在编辑器等待导入完成，或命令行：

```powershell
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --editor --path . --import
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --path . res://scenes/tests/caiman_rig_preview.tscn -- --rig-config=res://tools/animal_assets/tripo_kit/workspaces/caiman_tripo_c01.preview.json
```

该实验配置只替换本次角色，另一个仍是v4；幼体同理用自己的preview.json。默认F6仍是v4，**不要据此误判新模型没有接入**。TAB切母幼、SPACE九姿态、1/2/3视图、V近景。必须核查：闭口牙齿/舌面无明显穿插、25°/45°内部无缺面或拉伸、上颌/眼区稳定、左右抬前肢全部爪尖跟随、颈/尾姿态及米制尺度正确、原体表纹理保留。

建议先做headless定向骨映射检查并记录真实日志：

```powershell
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . res://scenes/tests/caiman_rig_preview.tscn --quit-after 12 -- --rig-config=res://tools/animal_assets/tripo_kit/workspaces/caiman_tripo_c01.preview.json --rig-check
```

实际Tripo尚未取得，此处是完整操作流程，实际导入/视觉/性能当前均UNVERIFIED。通过后由Agent登记新资产来源/hash、更新P03状态；主场景迁移仍留P14，不因这个导出助手直接替换Main。

## 文件包和验收边界

- 文件包在项目`deliverables/Tripo_Mouth_Free_Kit_2026-11-17.zip`；解压回`tools/animal_assets/tripo_kit`使用脚本，脚本依赖本项目现有v4源，不是独立安装程序。
- 两张imagegen参考已人工查看，避免旧平面口腔；生成提示原文也在prompts。已有资料按原来源保留，不编造许可/生物学结论。
- 工具准备/导出链会用本地合成夹具验证；这不代表实际Tripo候选已合格。你还需完成登录、真实生成/免费下载与人工拟合/视觉验收。
- 原始v4和Main不变；没有替你在Tripo点击Generate，没有消耗你的Tripo积分或安装任何插件。
