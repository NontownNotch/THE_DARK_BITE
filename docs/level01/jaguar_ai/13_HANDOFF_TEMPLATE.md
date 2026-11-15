# 13 — Jaguar AI Handoff

## 2026-11-16 · J03（当前，WAITING_TEST）
- 前置：用户tracker已将J02标PASS；FULL范围仅领地执行模块，未实现J04。
- 完成：功能锚点可达抽样→真实TRAVEL→REST/OBSERVE/SCENT_CHECK/WATER_CHECK→完成后Utility重选；无固定巡逻路线。按剩余路径距离/转弯收速与有限转速；旧JaguarMotion逐步球体扫掠保持。动作内只推进memory时钟，不中途重选；真实到达record_visit。受阻/无候选限时观察后重试。STALK仅显式有效可达clue_position，不接感知/母体实时位置。
- 接口：JaguarRoutine.setup(actor,map,director,motion)、begin_zone(id)->bool、advance(delta)、request_stalk(clue_position)->bool；公开state/zone_id/speed/remaining/duration/reason/completed供调试，无新增业务信号。新增最小执行层复用既有Map/Director/Motion，Main与共享接口不改。
- 新主要文件：scripts/level01/jaguar_routine.gd、scripts/level01/jaguar_routine_test.gd、scenes/tests/jaguar_routine_test.tscn、tests/jaguar_routine_test.gd、PROJECT_KNOWLEDGE/parameters/evidence/j03_routine_runtime.json；UID由Godot生成，完整清单见logs/agent_workflow/j03-summary.json。
- Inspector：Routine的observe_seconds(3,6)、scent_seconds(2,4)、water_seconds(4,7)、rest_seconds(6,12)；travel_speed/stalk_speed/acceleration/turn_speed/slowdown_distance/minimum_speed_ratio/blocked_seconds/glance_interval/glance_angle/random_seed。准确默认/执行边界见注册表14ID与生成territory DESIGN，不批准正式平衡。
- 自动：import/新场景12帧退出0；定向最终52项0失败，含真实地形四动作/时长/不移动/到达记忆/旋转与位移上界/完成重选，静态与规划后动态阻挡/无目标重试/无随机STALK/自主多轮。Main12帧退出0。无Python变更，无全套回归。既有证书/用户日志/编辑器设置权限错误保留。
- 精确命令（项目根）：`& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --editor --import`；同程序`--headless --path . res://scenes/tests/jaguar_routine_test.tscn --quit-after 12`；`--headless --path . --script tests/jaguar_routine_test.gd --quit-after 600`；`--headless --path . res://scenes/main.tscn --quit-after 12`；退出码与工具命令见logs/agent_workflow/j03-summary.json。
- 数值：14新ID/1公式，18旧ID仅增消费关联/历史且旧实现值保持；909ID/30公式。静态工具对14导出声明提取不支持（包括标量），已查源码并隔离读取默认；工具UNVERIFIED不冒称静态通过。正式UNKNOWN、新默认PROPOSED；只生成territory视图及全ID索引。
- 人工验收1–5全部WAITING_TEST；视觉/自然节奏/真实操作/硬件UNVERIFIED。Main仍旧Jaguar，新行为在F6隔离场景。
- 最短5步：①F5→F2复核原游戏；②打开scenes/tests/jaguar_routine_test.tscn按F6，F4看区域，Remote选Routine查看状态/速度/时间；③依次按1/2/3/4（F/E/D/C），每次等抵达，核对休息/嗅闻/观察/水面检查占位，无瞬移穿障；F含四动作，可临时清空fixture F其他活动锚点单验REST；④不按键观察至少4次活动完成，重开三次比较目标与停走节奏；⑤0切C阻挡再4核对拒绝/停留/重试，再0恢复；停止不保存临时参数，反馈J03结果。
- 下一步：J03人工PASS后J04；Main/灰盒/相机/母体/弱敌/硬件/共享导航保持；无commit/push/下载/删除。

## 2026-11-16 · J02（历史；现tracker已由用户标PASS）
- 前置：用户tracker将J01标PASS并要求J02；代码已完成，人工WAITING_TEST，J03未开始。
- 已做：每区访问/陈旧度/近期惩罚/兴趣记忆；归一化评分、真实路径成本、Top候选加权抽选、当前/前驱/不可达排除、目标保持/滞回、节流重算、无目标HOLD_OBSERVE；独立面板显示各项贡献与原因。
- 新增4脚本及UID、1场景、1数值证据JSON；更新任务/交接和领地知识/数值文档。关键5文件：`scripts/level01/jaguar_territory_director.gd`、`scripts/level01/jaguar_territory_memory.gd`、`scenes/tests/jaguar_utility_test.tscn`、`tests/jaguar_utility_test.gd`、`docs/AI_HANDOFF.md`。无删除、commit/push、下载；原Main/灰盒/相机/母体/弱敌/硬件/导航/导演/守护未改。
- 接口：memory.reset/advance/visit/add_interest/state；director.setup(map,initial_zone)、advance(delta,from,behavior_finished)、record_visit(id)、evaluate(from)、selection()；返回zone_id/action/position/points/reason；candidates含输入/贡献/总分/排除原因，无新信号。record_visit由到达调用者负责，当前区按最后显式到达维护。
- Inspector：Director内效用/惩罚权重、归一化距离、候选数、重算周期、分差/保持时间/最低分/种子；memory内陈旧度/近期/兴趣时窗。数值只从PARAMETERS.json生成文档视图；正式值UNKNOWN，新默认PROPOSED，不能当平衡批准。
- 自动：import、新场景12帧、原Main12帧均退出0；最终定向119项/0失败，含独立算例、三种种子序列/复现、不折返、无目标、保持到期、真实C实体阻挡。三组序列是地图double中的逻辑序列；测试模拟到达未移动角色。
  - `& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --editor --import`
  - `& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . res://scenes/tests/jaguar_utility_test.tscn --quit-after 12`
  - `& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --script tests/jaguar_utility_test.gd --quit-after 600`
  - `& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . res://scenes/main.tscn --quit-after 12`
- 数值：新增20 ID（17项默认读取、3项布局仅静态）、19项旧区域字段增加消费关联、3公式；895 ID/29公式，无重复/悬空/反向关联缺失，旧875项实现值未变。render_designs仅重生成territory与全ID索引，其余7系统Design哈希不变；证据/命令见parameters/COVERAGE_AND_VALIDATION.md。
- 限制：未接Main、未执行新巡逻/日常/观察动画；HOLD_OBSERVE是可读意向，J03才执行动作。Python未改，未跑全套回归；证书/日志/编辑器设置错误及忽略既存验证副本提示保留；视觉/物理巡逻/硬件UNVERIFIED。
- 最终范围：`git -c safe.directory=C:/KAIXIN/the-dark-bite diff --check` →0；`git -c safe.directory=C:/KAIXIN/the-dark-bite diff --exit-code -- project.godot scenes scripts tests bridge assets config` →0（新增文件另列status，既有玩法未改）；根handoff12行。JSON新增空白曾使diff检查退出2，清理后退出0，不涉及数值变更；Godot定向命令总耗时低于5分钟。
- 人工5步：①F5→F2核对原操作；②新utility测试场景F6，在Inspector查看Director/memory，F4看区域；③V模拟到达，R重开三次比较逻辑序列，确认球未瞬移；④I注入C兴趣，观察衰减/陈旧度；R回F后0阻挡C确认不可达排除，再0恢复；⑤其他权重保持默认，临时把minimum_score设到Inspector最大值，应HOLD_OBSERVE，停止不保存改值，反馈J02验收。
- 下一任务：用户PASS后J03；只读本交接/tracker、J03提示、相关规格与director/memory/J01地图。原旧Jaguar及Q/Return差异保持，不恢复历史六点巡逻。

## 2026-11-15 · J01（历史）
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
