# 13 — Jaguar AI Handoff

## 2026-11-15 · J01（当前）
- 前置：用户已在tracker将J00标PASS；当前J01为WAITING_TEST，J02未开始。
- 已完成：A–G Resource配置、五类行为锚点、陆地/浅水/游泳许可、自定义waypoint适配、只读调试及隔离F6测试；无巡逻/Utility决策，无正式遭遇挂接。
- 新增4个Jaguar专属脚本及4个Godot UID、2个场景；修改tracker、映射及两份handoff。关键文件：`scenes/level01/jaguar_territory.tscn`、`scenes/tests/jaguar_territory_test.tscn`、`scripts/level01/jaguar_territory_map.gd`、`scripts/level01/jaguar_territory_zone.gd`、`docs/AI_HANDOFF.md`；无删除，无既有玩法文件修改。
- 接口：setup(routes,zones,nest)、get_zone(id)、ground(local_position)、allowed(point)、request_path(from,to)、path_to_zone(from,id)、validate()；report含区域/锚点ok与reason，connections含实际路径；无新信号。
- Inspector：Territory.zones展开配置ID/role/三项0–1权重/movement flags/语义路径/导航路径/各类锚点；导航采样Y，不盲用地标Y；地图参数含shallow_water_routes/swim_routes、connector_half_width、land_surface_height、nest_exclusion_radius；调试debug_visible/label_height，fixture.probe_speed。
- 自动：以下命令均在项目根执行，退出码均0；最终56项/0失败，测试含核心连续扫掠移动、所有17个锚点、零许可/禁游泳/关闭水道/实体阻挡/无瞬移及F4开关；B/G可达，A有意无日常锚点。
  - `& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --editor --import`
  - `& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . res://scenes/tests/jaguar_territory_test.tscn --quit-after 12`
  - `& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . res://scenes/tests/jaguar_territory_test.tscn --quit-after 600 -- --verify-territory`
  - `& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . res://scenes/main.tscn --quit-after 12`
- 未通过/限制：无自动失败；有既有证书库/用户日志/编辑器设置权限错误。Python未改；未跑全套回归。视觉、人工遍历、真实水深/行为锚点适宜度、硬件均UNVERIFIED；当前测试球不代表新AI完成。
- 最终范围：`git -c safe.directory=C:/KAIXIN/the-dark-bite diff --check` →0；`git -c safe.directory=C:/KAIXIN/the-dark-bite diff --exit-code -- project.godot scenes scripts bridge assets config tests` →0（既有受控项目文件不变）；新文件另查status，仅上述专属脚本/UID/场景。4文档及6个新主文件无行尾空白，根handoff12行；自动测试低于5分钟。
- 人工5步：①F5→F2→Enter两次复核原操作/相机；②打开新测试场景F6；③Inspector检查zones，F4切边界/ID/用途/锚点/连接；④按2→3→4→1依次等球到达，5/6查B/G，不能瞬移；⑤按0放置C障碍、再4应拒绝且给原因，再0/4恢复，停止后反馈J01验收。
- 下一步：用户PASS后才J02；只读本交接/tracker、J02提示、01/02/03规格及上述领地数据/接口。Main、地形、母体、相机、弱敌、输入、硬件、导演/守护均未改；Q冲突与旧Search/Return差异仍留待对应任务。

## 2026-11-15 · J00
- 状态：WAITING_TEST；审计与映射完成，人工未验收，J01未开始。
- 主场景：`scenes/main.tscn`；灰盒：`scenes/level01/terrain.tscn`；区域：`scenes/level01/gameplay_zones.tscn`。
- 已有Jaguar：`scripts/behavior/jaguar.gd`、`scripts/level01/jaguar_motion.gd`，Main动态创建球体，无独立场景；旧调查/追击/搜索存在，本包完整AI未实现。
- 修改4文件：本目录 `16_PROJECT_MAPPING_TEMPLATE.md`、`12_TASK_TRACKER.md`、本文件及 `docs/AI_HANDOFF.md`；新增/删除0、玩法脚本/场景0、接口/Inspector变化0。
- 可复用：waypoint、区域、Perception、NoiseEmitter、CombatResolver、InputGateway、FeedbackManager；真实路径/信号/碰撞层见映射。
- 未完成：领地数据/Utility/Routine、水花、两次潜行命中、killed/bypassed、完整Guardianship；旧调查转Search、Q急转冲突、return默认关闭等仅记录。
- 根目录命令：`& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --editor --import` →0；同程序 `--headless --path . res://scenes/main.tscn --quit-after 12` →0。
- 自动结果：导入/短启动退出0，无脚本报错；证书库读取、user日志/编辑器设置写入有环境错误；Python未改，语法检查不适用；未跑全套测试。
- 路径检查：PowerShell正则提取映射中42条唯一文件路径并Test-Path，41条存在，1条明确标为拟议的scenes/level01/jaguar.tscn不存在，意外缺失0；四文档行尾空白0，根handoff为12行，检查命令退出0。
- `git -c safe.directory=C:/KAIXIN/the-dark-bite diff --check` →0；`git -c safe.directory=C:/KAIXIN/the-dark-bite diff --exit-code -- project.godot scenes scripts bridge assets config tests` →0；初始/最终status均无玩法目录未跟踪文件。Jaguar文档和prompts原为未跟踪目录，保持原状；未改prompts。
- 人工验收WAITING_TEST；游玩、音效/视觉、摄像头/手柄UNVERIFIED；A–G锚点及体型通行NEED_USER_CONFIRMATION。5项J00验收中路径/无玩法变更/J01范围已静态核对，F5外观与真实地图通行待人工。
- 下一任务J01仅在J00人工PASS后；读取AGENTS、handoff/tracker/映射、J01提示、01/02/03规格及区域/waypoint/地形相关范围；先做专属数据与隔离调试，不改Main/共享系统。
- 最短人工操作：F5→F2→Enter两次→WASD/Space/方向键；F1/F3核对区域；查Landmarks/沉木及B/D/E/F/G待确认点；Remote核对旧Jaguar；停止后查仅4份文档变化并反馈。详细5步见映射末尾。

## 保留的前序摘要
- 上一任务将观察备用键J/L/I/K改为方向键；J/K/L仍是导演调试。此前输入126/0、镜头60/0及import/12帧启动退出0为历史结果，本轮未重跑输入/镜头测试。
- 不可破坏：灰盒/主场景/相机/灯光、母体移动、MediaPipe、DualSense、InputGateway、弱敌与现有守护；不commit/push、不下载、不自动修复本轮玩法差异。
