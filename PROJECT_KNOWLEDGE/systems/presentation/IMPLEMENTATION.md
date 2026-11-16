# 镜头、模型与UI技术实现

## P02.3技术交付/人工待验增量（2026-11-17）

幼体原GLB151628944 bytes、4791776三角/无skin骨clip、4K图已接收；原文件哈希不变。scan_cleanup在派生副本分离1785934底板三角，保留3005842三角/UV/材质，不做减面；脚缘和扫描残留人工待验。prepared目录四个v3.tscn单位根场景：静态母/幼使用v3 GLB，豹/蜥直接引用原GLB并施加calibration矩阵，保留原skin/clip/材质。全体源/工具/配置/输出哈希记录provenance，重跑相同输入只复用、改过的输出拒绝覆盖。

源数据包络算法改为可见网格：旧豹2m立方体统计含Blender隐藏Icosphere，已作废，不再用于尺寸。第一次native GLB重导出改变豹静置姿态，视觉QA判失败；最终原GLB包装路线已CPU三视图复核。首两批本轮生成副本先核哈希后归档logs/superseded，不移动用户原文件。bake_actions支持已有原片段单独重采样；蜥idle30fps单clip、采样矩阵最大误差约1.81e-5通过，不是缺失动作制作。

F6 animal_asset_preview：TAB母/豹/蜥/幼，M母幼同屏，1/2/3三视图，A循环原clip、R停；双方向1m杆，母幼Z错开避免侧面遮挡。Godot四模型骨/clip/纹理/单位根/配对最终0通过；配对12帧0。首次检查早于导入结束的UID警告、材质类型推断解析失败等原日志保留，不把exit0当语义通过。证书/editor_settings/Blender缓存环境错误仍有。

P02当前TECHNICAL_COMPLETE/WAITING_VISUAL：自动结果不代表用户画面、肩高/鼻尾解剖标记、脚缘、极限姿态、硬件或性能通过；Python3.11未安装。新标定只是地图实验显示提案，未改生产/Main/逻辑盒/注册表/P01 RigMap。完整证据与文件见logs/agent_workflow/p02_3/summary.json；不自动P03。

## P02.2文件接收/导入增量（2026-11-17，覆盖旧资产缺失/选用状态）

用户新鳄原ZIP为嵌套OBJ/MTL/PNG，`tools/animal_assets/import_obj_archive.py`只读原档/校验提取、防越界/拒覆盖，派生`assets/models/animals/black_caiman/derived/black_caiman_nhmw.glb`。200000三角/无skin骨clip/1个有效材质与2048贴图；源单位轴向未标定，P03需建rig。原用户豹`assets/models/animals/jaguar/jaguar.glb`25878三角/1skin/301 joints/1个14.666667s复合命名片段；Godot301骨/1clip，实际动作语义待P09核验。蜥由用户正式选用，原路径/哈希/95骨3clip保留，内部tuatara不再阻碍选用；不代表完整动作或变形通过，生产仍禁播。

独立预览TAB含旧鳄/蜥/新鳄/豹；CPU AABB配置只帮助相机自动取景，不改变模型/碰撞或批准真实尺寸。Godot import/四模型骨片段实例检查/12帧均0；Blender最终转换/审计0，原始文件哈希保持。初次懒加载图像误判及第一次错误路径假设均保留，第二次请求像素后通过；证书/editor_settings/Blender扩展缓存环境错误仍有。Python3.11/视觉/前向/权重/性能UNVERIFIED，未迁移生产或运行参数。

用户否定NHMW为幼体，允许其他鳄类幼体；3个免费候选见ASSET_MANIFEST顶部，均未取得，不生成假幼体。P02整体仍PARTIAL，未执行P03/P09/P10/P14。精确文件/命令/退出码见logs/agent_workflow/p02_2/summary.json，历史结论保留在下方。

## P02.1 资产审计与独立离线工具增量（2026-11-17）

P02整体PARTIAL/BLOCKED。`tools/animal_assets/pipeline.py`+pipeline.json在Blender5.3读取原GLB并审计/暂存原rig导出，拒绝覆盖已有派生文件；支持单clip筛选，尚无rig生成/动作重烘/批准米制归一化。清单与署名见`docs/TDB_ANIMAL_SYSTEM_PLAN/ASSET_MANIFEST.md/.json`、ATTRIBUTION.md；原文件哈希未变。鳄2116三角/0skin/0骨/0clip；蜥6786三角/1skin/95骨/3clip，权重统计0未权重/0超过4影响；不证明颌/左右肢变形或蜥物种正确。

独立`scenes/tests/animal_asset_preview.tscn`提供一米白杆、TAB切鳄蜥、1/2/3正侧俯；根scale=1，子展示使用既有.4/.002和180°作为未批准校准预览，不修改Main或逻辑碰撞。Godot4.7.2 import/真实原GLB骨片段检查/12帧均退出0；Blender完整暂存保留3clip，单idle导出最终1clip。初次解析及clip过滤失败保留本地日志。视觉/标定/截图/极限姿态、Python3.11及暂存GLB的Godot导入UNVERIFIED。

候选网页403，豹文件仍缺，蜥内部tuatara不能批准为泰加蜥，鳄需要P03绑定；未取得新资产。P01实验RigMap/AnimationSet未填未知映射，生产仍禁播。详见STATUS及logs/agent_workflow/p02/summary.json；不把工具/代理降级标成最终资产完成，不自动执行P03。
## 用户人工验收更新（2026-11-17）

当前占位版本的**视觉汇总项 USER_CONFIRMED**：用户明确回复“我已确认这两项”，对应此前视觉/硬件清单。Agent未进行画面复测；完整敌人/潜行路线、性能及未来新模型/动画未单独确认。下方审计时视觉UNVERIFIED为历史证据边界，当前汇总状态以此段为准。硬件确认详见feedback/IMPLEMENTATION顶部；统一记录见动物系统STATUS/BASELINE。

## P00当前资产审计（2026-11-17，覆盖下方历史缺口）

用户确认现有模型全部为占位资产，不能视为最终动物资产。两份GLB字节元数据均含CC-BY-4.0、作者/来源（鳄ograndiosolil，蜥Froggreen）；外站授权链未在线核验。鳄无skin/骨/clip；蜥1skin、95骨、3clip，AnimalVisual仍禁播；豹仅程序球体/鼻子。无生产AnimalProfile/RigMap/AnimationTree。

Blender已安装并实测：`C:/Program Files/Blender Foundation/Blender 5.3/blender.exe`，5.3.0、hash02f0899d78e3。CPU求值保留导入逆绑定补偿，按Main现有scale/yaw/offset转换：鳄静态XYZ包络约1.36172×.87771×7.18931；蜥导入默认姿态约.91650×.59777×2.49403。蜥ATAC/WALK.002/idle分别采40/41/40个时间点，包络约1.02885×.84371×2.81436、1.14611×.61069×2.50874、.86158×.64331×2.50253；是帧采样并集，不是连续时间严格最大值或视觉验收。旧raw mesh AABB忽略蒙皮，异常巨大值作废，不据此改scale。

证据：`docs/TDB_ANIMAL_SYSTEM_PLAN/BASELINE.md`、`logs/agent_workflow/p00_2/assets-measured.json`及最终命令日志；Blender最终退出0，鳄包络与Godot静态测量吻合。无游戏/资产/参数或批准变更。P00仅审计完成；视觉/完整玩法/硬件UNVERIFIED。后续P02（前置P00/P01）负责新资产筛选、每物种最多3候选、许可/骨/动作/尺度清单与署名；P03/P04负责鳄骨架/动画。本轮未执行这些后续任务。

- Document ID: PK-M15-16-IMPLEMENTATION
- 标题：镜头、模型与UI技术实现
- 文档版本：1.0
- 设计状态：UNKNOWN
- 实现状态：IMPLEMENTED
- 权威状态：当前用户明确原则/源码事实/历史提案分列；不以实现代批准
- 证据来源：camera_rig.gd:86/99/264；animal_visual.gd:33/47；ui三脚本；GLB JSON
- 最后验证的 Git commit：296df9b2b67526bdf9a038cf0c8d9099790445b5
- 最后验证日期：2026-11-15（Asia/Hong_Kong）
- 相关模块：M15-16
- 状态对象：本系统当前原型的功能代码范围；三类文档一致，不以未验收代替代码缺口
- 验证状态：无显示启动；视觉/镜头体感/真实预览UNVERIFIED

CameraRig普通Node3D读取Mother、区域与camera_look_requested；_ready将MainCamera重挂至SpringArm3D。跟随、惯性、区域构图、碰撞缩臂与视域包络在现有脚本。相机不读敌人位置、不改变感知证据。

Adapter输出规范yaw/pitch观察；pitch须约30°/s、0.18s、12°同向确认，15°/s停止；键盘箭头无此确认。CameraRig两轴独立等待1.8s再回中，100ms无新输入走失效处理；画面俯仰另有显示平滑/限速，游戏视域不是生物学实测。

AnimalVisual为@tool Node3D，导出model_scene/scale/height/yaw/tint，展示独立于Mother/Enemy碰撞。鳄GLB3节点无skin/动画；蜥蜴110节点/1skin/3动画，但脚本禁用AnimationPlayer。没有生产AnimationTree/动作状态绑定。

ObjectiveUI运行时Control只订阅Director.objective_changed。DebugOverlay生成F1文本与独立PosePreview CanvasLayer，HTTPRequest拉取127.0.0.1:5056/preview.jpg，用Image解码衍生JPEG成纹理。预览与调试面板独立隐藏，不参与输入就绪判定。

HapticLab的运行时UI在独立场景，详见feedback；无正式Outcome画面。F3/F4/开发快捷可改变调试状态，测试时须说明使用情况。
