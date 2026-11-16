# 动物系统任务交接

- 累计记录：[TASK_HISTORY.md](TASK_HISTORY.md)。P00/P01完成；P02 **技术交付/自动验收完成，最终WAITING_VISUAL**；不标总COMPLETE，不自动P03。
- 2026-11-17收到幼体GLB；真实源物种Paleosuchus palpebrosus，作者称Juvenile，角色ID保留black_caiman_juvenile。原文件151628944 bytes/4791776三角/0skin骨clip/4K纹理，哈希不变；不是缩小成年鳄。
- 幼体副本分离1785934扫描底板三角，保留3005842三角、UV/材质；无减面。脚缘/腹底残留或裁剪及年龄外形人工待验。母体/幼体无rig，P03再制作，不能假装极限姿态通过。
- 用户尺寸原则：依据地图/游戏辨识，不套真实体长。calibration.json按原P01参考盒等比拟合，数值仍PROPOSED_MAP_FIT；不改Main/地图/碰撞/运行Resource/参数注册表。
- 当前显示包络W×H×L约：母.736×.459×2.8；豹.345×.7×1.416；蜥.441×.288×1.2；幼.334×.175×.7（幼长为母体逻辑盒长/4的本轮提案）。脚底最低点Y0、鼻向-Z、单位根；不是精确鼻尾/肩高/关节landmarks测量。
- 母体水平包络最坏投影约2.895m vs P00.2 B有限净宽3.58166m；仅静态推导，未扣障碍/动态尾弯/完整路线。旧B_branch45°逻辑盒4处受阻风险仍在，未以外观缩放掩盖。
- 四派生入口assets/models/animals/prepared/{caiman,jaguar,tegu,juvenile}_mapfit_v3.tscn；静态母/幼引用同目录v3 GLB；豹/蜥直接包原GLB保留skin/clip/材质字节。全部根scale1；原始文件均保留。
- F6 scenes/tests/animal_asset_preview.tscn；TAB母→豹→蜥→幼，M母幼同屏，1/2/3正侧俯，A循环原clip、R停。白杆1m；配对X/Z错开仅为侧视可见，不改实际出生位置。Inspector根与NativeSource/SourceCalibration变换。
- 单一离线标定tools/animal_assets/calibration.json；pipeline.json的source为原GLB、prepared_scene为派生场景。prepare_assets/scan_cleanup/render_views/bake_actions负责非破坏处理、三视图和原片段重采样；不建新rig/新动作。
- 自动：Godot一次导入0；最终四资产骨/片段/纹理/单位根对照0（母0/0、豹301/1、蜥95/3、幼0/0）及母幼两实例通过；最终配对12帧0。源审计/原idle单片段重烘/最终同配置复用均0，原片段采样矩阵最大误差约1.81e-5。
- QA修正：豹旧2m立方体AABB含Blender隐藏Icosphere，作废；native重导出曾改豹静置姿态，最终采用原GLB包装；v1/v2仅本轮生成副本校验hash后归档logs。脚本路径/配对JSON字符串/GDScript类型推断及导入未完UID告警的失败均留日志，exit0不当语义成功。
- 环境：证书/editor_settings/Blender扩展缓存错误保留；Python3.11本轮未执行，离线工具使用Blender自带Python；硬件、性能、Godot画面/动作质量UNVERIFIED。新高面数静态扫描关闭自动LOD/阴影网格生成以限制导入成本，非生产优化。
- 审阅图：logs/agent_workflow/p02_3/final-contact.png（四资产三视图）、pair-contact.png（母幼1m标尺）；仅CPU QA，不等于用户Godot视觉通过。详细文件、哈希、命令与退出码logs/agent_workflow/p02_3/summary.json。
- 尚需人工：F6→M→1/2/3确认母幼比例、幼体年龄外形与脚缘/脚底；TAB四资产查朝向/纹理，再A/R看豹/蜥原clip。肩高/鼻尾解剖标记待编辑器/P03核对，极限姿态留P03；用户视觉确认后才能总P02 COMPLETE。
- 源与设计/缺动作/署名见ASSET_MANIFEST顶部与JSON、ATTRIBUTION；全免费与不设许可审核前置保持。原蜥网格用户正式选用，但完整动作/P10未做。
- P01 animal_lab仍六分段代理/单tick意向接口，真实Motor/AI/水/战斗/AnimationTree未做；P01空RigMap/AnimationSet不填猜测映射，生产原机制保持。
- 当前分支feat/models@1db46e3fbb00cac3b09cdba67fa5e449f45b35df；未切分支/commit/push/覆盖原资产或主场景，当前任务停止。
