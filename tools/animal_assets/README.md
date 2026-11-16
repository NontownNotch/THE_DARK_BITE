# 离线动物资产工具（P02.1）

## P02.3当前正式工具入口

- 原始来源GLB/ZIP不变。calibration.json唯一维护地图拟合上限/源上向/头端符号/幼体底板清理条件；参考原P01逻辑盒，未改游戏碰撞参数。prepared目录四个v3.tscn是当前派生入口，旧v1/v2自动生成实验副本已按哈希归档logs，不能当最终资产。
- prepare_assets.py以可见网格求值（排除Blender骨形Icosphere），PCA纵轴+人工观察符号对齐-Z，脚底Y0，均匀拟合至游戏参考包络。静态模型输出GLB+包装场景；native骨架保留原GLB，输出单位根tscn父级变换。原生骨架GLB重导出曾改变豹静置姿态，故pipeline.py的通用export-dir仅供实验，不作为native最终交付。
- prepare重跑验证来源/工具/配置/输出hash，相同输入复用；修改或不匹配时拒绝覆盖，需要新版本文件名。static两个单位根包装tscn无脚本，可安全在后续加逻辑；原骨架/素材不覆写。
- bake_actions.py只重采样原生已有动作；没有骨架/片段明确拒绝。造骨、新动作仍留P03/P04/P09/P10。
- F6 animal_asset_preview；TAB四资产，M母幼，1-3正侧俯，A换原clip并播放/R停。source是原GLB，prepared_scene是最终包装场景；白杆1m，配对X/Z偏移只为三视图可见。root scale1，变换在SourceCalibration/NativeSource，不传给角色逻辑碰撞。

```powershell
& 'C:/Program Files/Blender Foundation/Blender 5.3/blender.exe' --background --factory-startup --python-exit-code 1 --python tools/animal_assets/prepare_assets.py -- --report logs/agent_workflow/p02_3/reuse-review.json
& 'C:/Program Files/Blender Foundation/Blender 5.3/blender.exe' --background --factory-startup --python-exit-code 1 --python tools/animal_assets/pipeline.py -- --report logs/agent_workflow/p02_3/source-review.json
& 'C:/Program Files/Blender Foundation/Blender 5.3/blender.exe' --background --factory-startup --python-exit-code 1 --python tools/animal_assets/bake_actions.py -- --source assets/models/animals/tegu/tegu_placeholder.glb --clip 'Armature|idle' --output logs/agent_workflow/p02_3/new-idle.glb --report logs/agent_workflow/p02_3/new-idle.json
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . res://scenes/tests/animal_asset_preview.tscn --quit-after 12 -- --asset-check
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . res://scenes/tests/animal_asset_preview.tscn --quit-after 12 -- --pair
```

render_views.py读取source与可选godot_transform或members配对，CPU离线三视图；实际配置/命令见logs/agent_workflow/p02_3/*views*。final-contact.png与pair-contact.png是审阅入口，非Godot/用户视觉通过。为限制新高面数扫描导入耗时，仅对应.import关闭自动LOD/阴影网格生成，不改源数据或做LOD优化。肩高/鼻尾解剖landmarks、脚缘、缺失极限姿态与运行性能均不得从包络/headless推定通过。

以下保留P02.1/.2工具历史，当前以本段为准。

在工程根目录使用已安装Blender5.3，不安装依赖。唯一离线配置pipeline.json；它不是AnimalProfile/运行平衡配置。原始GLB只读；不保存blend，不修改导入缓存，不覆盖已有派生资产，不读取人工blend。

P02.2：TAB预览依次为旧鳄、用户正式选用蜥、新NHMW鳄、用户豹。新模型依CPU包络自动取景，只动相机，源单位/轴向未归一化。expected_bones/clips仅是字节与Godot导入对照，不是平衡参数。Main/P01 profile不接线。

鳄原包为ZIP内嵌ZIP→OBJ/MTL/PNG。下列工具只读原包，校验提取内容、防路径越界，拒绝覆盖任何派生输出；原始文件不变，不套缩放/旋转，不建骨。

```powershell
& 'C:/Program Files/Blender Foundation/Blender 5.3/blender.exe' --background --factory-startup --python-exit-code 1 --python tools/animal_assets/import_obj_archive.py -- --archive assets/models/animals/black_caiman/black-caiman-nhmw-zoo-hs-31559.zip --work logs/agent_workflow/p02_2/unpacked --output assets/models/animals/black_caiman/derived/black_caiman_nhmw.glb --report logs/agent_workflow/p02_2/conversion.json
```

该输出已存在，重跑会有意拒绝覆盖；需另取派生文件名，不能删除用户文件来重跑。图像通过请求像素缓冲验证，不能用懒加载has_data=false判缺失。其他Blender命令也建议带`--python-exit-code 1`，避免异常仍退出0。

```powershell
& 'C:/Program Files/Blender Foundation/Blender 5.3/blender.exe' --background --factory-startup --python tools/animal_assets/pipeline.py -- --report logs/agent_workflow/p02/recheck.json
# 只允许工程logs内暂存；目录中任何同名输出存在即拒绝。
& 'C:/Program Files/Blender Foundation/Blender 5.3/blender.exe' --background --factory-startup --python tools/animal_assets/pipeline.py -- --report logs/agent_workflow/p02/export.json --export-dir logs/agent_workflow/p02/new-staging
# 单片段筛选导出（不是重烘）：
& 'C:/Program Files/Blender Foundation/Blender 5.3/blender.exe' --background --factory-startup --python tools/animal_assets/pipeline.py -- --asset tegu_placeholder --clip 'Armature|idle' --report logs/agent_workflow/p02/idle.json --export-dir logs/agent_workflow/p02/new-idle
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . res://scenes/tests/animal_asset_preview.tscn --quit-after 12 -- --asset-check
```

每资产从factory empty场景重新导入，无重复叠加骨/材质；固定seed=0并报告Blender版本/输入哈希。相同来源审计不生成新rig。校准未批准，导出保持原单位/rig/材质与全部原片段；未产生正式米制资产。单clip在导出JSON目录过滤，其余二进制buffer保持，暂存可能包含未引用动画数据。

F6预览：TAB换动物、1/2/3正侧俯视，一米标尺。展示变换仅用于校准，不改变生产或逻辑碰撞。无完整截图/视觉批准，不输出landmarks假数据。缺骨生成、动作重烘、归一化批准与最终模型仍见ASSET_MANIFEST.md P02.2/.3。
