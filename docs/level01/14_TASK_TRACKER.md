# 任务看板（一次仅执行一个 ID）

状态：`TODO / IN_PROGRESS / WAITING_TEST / PASS / BLOCKED / DEFERRED`；**默认全部 TODO，不能因为灰盒已经搭好就认为空间测试全过**。

| ID | 类别 | 交付目标 | 依赖 | 人工闸门测试 | 状态 |
|---|---|---|---|---|---|
| T00 | 审计 | 把已有灰盒/脚本映射到新关卡，不改场景 | 无 | MAPPING 被人确认 | PASS |
| S00A | 地形 | 扩大水域/高差/三泥洲两泥脊/闭合外围 | T00 | 03A §4 人工闸门 | PASS |
| S00B | 地形 | 细窄B/水系回环/主要根木掩体 | S00A | 03A §5 | PASS |
| S00C | 地形 | 地貌层次/全周边与镜头验收 | S00B | 03A §6 | PASS |
| S01 | 空间 | 7区语义锚点/Area/区域进入事件 | S00C | S06 | PASS |
| S02 | 空间 | 现有路线连通性、碰撞/卡死修复 | S01 | S01–S03 | PASS |
| S03 | 空间 | 藏身、遮挡、暴露区差异 | S02 | S04–S05、P01 | PASS |
| S04 | 空间 | 返航/敌人可达航点、导航 debug | S02 | S07、X03 | PASS |
| F01 | 流程 | LevelDirector 基础状态、目标 UI 与事件 | S01 | F01、F02 | PASS |
| F02 | 流程 | 巢穴教学/幼体警报/路线目标 | F01,S03 | F01–F03 | PASS |
| F03 | 流程 | 驱离/绕行都可推进、阶段抗卡死 | F02,E02 | F04–F05 | PASS |
| E01 | 敌人 | 共用视觉/水声/记忆感知 | S03 | P01–P06 | PASS |
| E02 | 敌人 | 泰加蜥巡游→接近幼体→逃离 | E01,F02 | E01–E02 | PASS |
| E03 | 敌人 | 短距离攻击/威慑与受击判定 | E02 | E03–E04 | PASS |
| E04 | 敌人 | 美洲豹调查→搜索→追击→脱离 | E01,S04,F03 | E05–E07 | PASS |
| C01 | 相机 | 前向贴身/窄区上半身约50%屏高/F4全图调试 | S01,S04 | B/C/D与调试返回；自动33项通过，待人工取景验收 | PASS |
| G01 | 守护 | 幼体安全与直接威胁/压力 | F03,E04 | G01–G02 | TODO |
| G02 | 守护 | 过度追杀识别与有限威胁升级 | G01 | G03–G04 | TODO |
| G03 | 守护 | 感知关注/语义音效和触觉接口 | G01 | G05 | TODO |
| G04 | 守护 | 安全条件、自主返回、可理解动作 | G01,S04,G03 | G06–G10 | TODO |
| I01 | 整合 | 完整关卡阶段/检查点/结算/重试 | F03,E04,G04 | F06–F09、X01–X05 | TODO |
| I02 | 整合 | 三条路径+节奏+数值调整 | I01,G02（用户授权跳过G01–I01） | 现有遭遇三路线待人工；完整通关条件未具备 | IN_PROGRESS/WAITING_TEST |
| Q01 | 验收 | 自动冒烟/日志与手动回归 | 各阶段持续 | `12`, `13` | TODO |
| Q02 | 验收 | 无讲解试玩、Bug 归档与冻结 | I02,Q01 | 无 P0 阻断/能从头玩到结算 | TODO |

## 分块里程碑

### I02 参数平衡（2026-11-05；IN_PROGRESS/WAITING_TEST）

用户已验收上一任务，并明确跳过G01–I01。本轮只平衡现有F03/E04遭遇，不补做幼体安全、追杀升级、自主回归规则、结算/检查点；I02完整通关验收尚不具备。保留用户手改的E04/C01 PASS，未执行下一阶段。

修改5文件：`scripts/behavior/jaguar.gd`、`scripts/level01/level_director.gd`、`docs/AI_HANDOFF.md`、`docs/level01/24_HANDOFF.md`、本看板。所有场景、输入/外设/反馈、母体/弱敌/共享感知/导航无改动；无依赖或Git提交。目标文字增加D→C、B→G断线出口、F1状态提示及当前演示结束边界。

**仅调一组：强敌攻击后的恢复空间。**

| 参数 | 旧值→新值 | 依据与结果 | 保留 |
|---|---|---|---|
| Jaguar.attack_windup | 0.45→0.70s | 增加观察前摇后退开的时间；持续暴露仍受击 | 是，待手测 |
| Jaguar.escape_seconds | 1.20→1.80s | 延长既有接触/挥空/受击后的移动暂停，不新增无敌机制 | 是，待手测 |

攻击距离2m、冷却2.5s、追速3.1、搜索14s、警觉/RETURN均保留。基线为本轮开始工作区；原脚本/看板副本在忽略目录`.godot/i02/`，不自动回滚。

**自动路线重放，非人工通关**：真实main实例、`game._physics_process()`与Input动作，实际母体碰撞/转向、真实弱敌解除，无瞬移/U/强行阶段。相同开局先在A北湾`(0,-3)↔(0,2.3)`往返阻断弱敌并等待撤离。慢行为9/20帧按W，快速为持续W，速度上限仍3m/s，无独立冲刺键。路线工具仅本机忽略目录留档，不是发布依赖。

| 路线（任务A/B/C不等于地图区域） | 接近段秒 | 总秒：旧→新 | CHASE进入：旧→新 | 接触：旧→新 | 脱离/回A | 美洲豹边界次数 |
|---|---:|---:|---:|---:|---|---:|
| A 慢速：B北段(-19,-29)观察，退回(-25,-14)经G回A | 40.55 | 175.28→175.28 | 0→0 | 0→0 | 1/1→1/1 | 0 |
| B 快速：C→D→F水边，立即F→D→C→A | 27.80 | 192.60→192.28 | 6→5 | 3→2 | 1/1→1/1 | 1 |
| C 暴露：同B到F，多停留12s，沿EF→E→D→B→A | 27.80 | 231.40→231.93 | 4→5 | 6→4 | 1/1→1/1 | 1 |

三路均到THREAT_FADING、弱敌解除且无母体重叠，**不是COMPLETE或完整关卡通关**。CHASE包含失线重获，不是不同敌人数；边界为美洲豹活动/巢穴禁入边界，守护边界仍DISABLED。C以持续暴露代理过度追逐风险，G02追杀识别/升级未实现。A/B终点不同，接近段时间不作精确提速比例。东侧D/C、西侧E/B两条连续水路均可脱离，各单次1/1不代表真人成功率。紧凑遭遇模拟约3–4分钟，完整局8–15分钟未验。

首版工具在D等待未解除弱敌、回A后才进入强敌阶段，停在WAITING_D/F；另有追到岸边后脚本路径停滞。失败保留在`routes_before.log`，不当作生产Bug；修正工具开局/水路目标点后才采纳上表，未改已验收AI。

**准确命令**（工程根；自动检查墙钟<5分钟；Python未改）：

```powershell
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --editor --import --log-file .godot/i02/import.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --quit-after 12 --log-file .godot/i02/main.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --fixed-fps 60 --script .godot/i02/routes.gd --log-file .godot/i02/routes_baseline_final.log -- --baseline
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --fixed-fps 60 --script .godot/i02/routes.gd --log-file .godot/i02/routes_final.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --fixed-fps 60 --script tests/jaguar_test.gd --log-file .godot/i02/jaguar.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --fixed-fps 60 --script tests/director_test.gd --log-file .godot/i02/director.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --fixed-fps 60 --script tests/combat_test.gd --log-file .godot/i02/combat.log
git -c safe.directory=C:/KAIXIN/the-dark-bite diff --check
```

最终均退出0；Jaguar44/Director193/Combat25共262断言零失败。最终import/main正常权限下无ERROR/WARNING。初次沙箱import有系统证书/编辑器设置权限错误，正常权限复核解除；路线/专项沙箱运行仍有证书错误，Director/Combat另有交接已记录的`Parameter material is null`释放错误，**不算全绿，未修复**。

**13_REGRESSION**：R0 import/main/真实意向移动自动覆盖，视觉/F1待人验；R1两条返回路线实际步进无重叠，未扩测未改地形；R2既有阶段/重试、R3遮挡/失线/攻击冷却由Director/Jaguar/Combat覆盖；R4仅无击杀驱离与可停止暴露可测，守护RETURN/升级上限/结算属跳过项，UNVERIFIED。未跑全项目回归。

**F5人工验收：以下全部WAITING_FOR_USER_TEST。**

1. F5→Enter两次；W/S、A/D、Space核对，F1看状态、F4临时全图。在A北湾接近泰加蜥阻断其靠近幼体，等“弱敌撤离/北岸新动静”；勿用U代替自然驱离。核对原模型、水面、相机和外设接口，无新增报错。
2. R重来并完成步骤1。慢速路线A：间歇W走地图B到北段(-19,-29)，观察D后退回(-25,-14)，经G回A。记录用时/发现/接触/搜索，验证隐蔽绕过不会必然被发现。
3. R重来并完成步骤1。快速路线B：持续W经C→D→F水边(20,-44)，露面后沿F→D→C回A。观察CHASE/LOSE_TARGET/SEARCH与攻击前摇，试S退开，确认可脱离且风险高于慢行。
4. R重来并完成步骤1。路线C：到F后多停留/尝试继续接近12秒，观察更多前摇/接触提示，再沿F→E水边(-10,-47)→D→B（可经G）回A，确认仍可恢复。只验至THREAT_FADING；完整结算/守护边界/追杀升级/实体硬件UNVERIFIED，不进入下一阶段。

### 泰加蜥任务C：确认撤离、重试限制与节点删除（2026-11-04；WAITING_TEST）

按用户要求完成C的事件/门控/尝试限制与弱敌删除，**不新增守护边界判断、不启用既有返回配置**。`pursuit_return_enabled=false`保持原值；已有返回代码只适配删除后的缓存/空引用，未添加距离、方向或追逐阈值。C原第5项按用户要求暂缓，未标作通过。

事件契约：`enemy_evaded`=进入局部避让，`enemy_repositioned`=进入重新考虑接近，`enemy_repelled`=确实放弃目标，`enemy_exited_threat_zone`=确认撤离。停留同一状态不重复发送前两项，放弃/确认退出各一次。game_loop只消费**确认退出或死亡移除**推进Director；旧 `weak_threat_resolved` 保留兼容但不再作为管理器的完成输入，未证实的当前/旧节点回调均不能推进。F1展示最近事件、放弃原因、退出证明和删除后的缓存结果。

存活完成条件：`has_abandoned_target=true`，抵达既有可达撤离点 `_at_exit`，并在巢穴危险区外连续 `resolved_seconds`（默认3s）。只有退远、离区驻留但未到撤离点、路线受阻、局部EVADE/REPOSITION都不能完成。返回危险区会清零驻留时间；未确认前保持未解除状态，也不能提前累计旧循环完成次数。死亡为独立 `killed` 结果，不伪造放弃/退出事件。

重试限制：Inspector新增 `max_approach_attempts=3`，包含初次实际接近；达到上限后从REPOSITION转放弃/FLEE，不启动第4轮。视觉疑虑、同一轮内部重规划、单纯等待不增加轮次，B的东西入口失败学习保留。持续有效主动阻断/近距离威慑（原3s或3次）也可非杀伤驱离，无须命中；母体原地未施压、双方仍在观察并不自动当作放弃。

删除：死亡受击反应结束（默认0.18s）或存活确认撤离后，立即隐藏并从主场景移除节点，`queue_free()`在删除队列刷新时实际释放。管理器缓存原因、位置、次数、命中信息及退出证明，输入/战斗/声音/F1不再读取已删对象。R从运行时打包的**原敌人定义**恢复新实例，保留网格、材质及原Inspector配置，重连一次感知/事件；没有自动复活，只有重开恢复。没有改写人类主场景或引入其他敌人生命周期规则。

主要修改文件（5项）：`scripts/behavior/enemy.gd`、`scripts/core/game_loop.gd`、`tests/tegu_encounter_test.gd`、`tests/tegu_test.gd`、`tests/tegu_approach_test.gd`；另同步Combat/Director测试的删除后引用与结果名，更新AI_HANDOFF和DECISIONS，新增C测试的正常Godot UID。保留前轮全部未提交改动；未改场景/母体/共享导航/感知/美洲豹/外设/依赖，无commit/push。

自动验收：C31、A55、B35、Combat25、Director193，共 **339检查/0失败**；import及原场景12帧均退出0。C覆盖四类事件、拒绝旧解除信号/未确认退出、次数上限、放弃但仍在区内、离区但未到退出点、重入清零、真实非杀伤施压→实际撤离、命中死亡、实际释放、同帧R恢复/拒绝旧事件、单个感知组件/声音订阅、原网格材质、删除后F1/键盘/战斗安全。A减少的两项为用户暂缓的旧守护边界验证，已以删除后自由控制检查替代，不声称完成C第5项。

首轮C30/B35/Combat25/Director193通过；A旧测试还读取已脱离场景节点的global_position，导致1项断言失败及场景外读取错误（退出1）。同步有效引用/移除断言后A55通过；补充未确认退出拒绝用例后C最终31通过。没有改宽完成门控来消除测试失败。自动命令累计不足5分钟，Python源文件未改，不需语法检查；未扩展到全关卡、守护边界或硬件回归。

准确命令（PowerShell，项目根目录），以下均退出 **0**，最终日志无ERROR/WARNING：

```powershell
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --editor --import --log-file .godot/task_c_import_final.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --quit-after 12 --log-file .godot/task_c_main_final.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --fixed-fps 60 --script tests/tegu_encounter_test.gd --log-file .godot/task_c_encounter_final.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --fixed-fps 60 --script tests/tegu_test.gd --log-file .godot/task_c_tegu_final.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --fixed-fps 60 --script tests/tegu_approach_test.gd --log-file .godot/task_c_tegu_approach.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --fixed-fps 60 --script tests/combat_test.gd --log-file .godot/task_c_combat.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --fixed-fps 60 --script tests/director_test.gd --log-file .godot/task_c_director.log
```

人工验收（**UNVERIFIED**）：

1. F5→Enter两次→F1，接近观察；局部避让/重定位事件不能推进阶段。静止守护仍应试探东西入口后警戒，不仅凭发现母体就完成。
2. 无须命中，在可见近距离主动阻断或面向侧方空挥Space威慑（保留冷却，避免命中范围）。放弃时出现 `enemy_repelled`，阶段仍未解除；亲眼确认走到撤离点后才出现退出/删除事件，场景Remote树不再有该敌人，F1为REMOVED/exited。若退出路线受阻应停留，不允许假完成。
3. R重演，在实际重试中观察 `attempt_count/max_approach_attempts` 不超过默认3；达到上限应放弃撤离而不开始第4轮。Inspector可临时调低上限隔离观察，不保存到场景。单纯等待不消耗次数。
4. R重演，Space近距离命中一次：短受击反应后敌人及时消失，Remote树节点删除，F1为REMOVED/killed，没有虚假退出事件；继续W/S/A/D、Space、F1/F4不能报空引用。R应恢复原样敌人、干净计数和警报，连续重开不复制敌人或感知组件。
5. 守护边界本轮不添加、不启用、不验收；视觉/实际行走/硬件仍UNVERIFIED。幼体扣血/失败仍未接入，其他未验收任务保持原状态。等待用户验收C其余内容。

### 任务B补充：静止守护下的路线学习（2026-11-04；WAITING_TEST）

用户复现：母体不动，泰加蜥EVADE后仍沿同一路线冲出。实际原关卡D起点、静止母体 `(0,.35,2.3)` 的定向复现得到22.4/28.4/34.3/40.2s连续四次 `G_shallow→EVADE`，每次从相同位置重新接近。根因在逻辑/寻路层：路径只避开3m，行为5m内就退让，且未记住失败入口；B/G最后一段共用西侧瓶颈，换标签也不能解决。

修正：规划安全距离统一为 `max(approach_block_radius, effective_block_distance + approach_safety_margin)`，默认5.5m。记录已观察到的守护位置与受阻侧；B/G合并为西侧、C为东侧。完整可达的安全攻击路线仍优先；若幼体入口均被守护，则先选另一个未试过的现有通道安全观察点。真正抵达并检查后记住该侧；都被覆盖时REPOSITION警戒等待守护变化，不继续冲撞同一瓶颈。

失败记忆独立于6s视觉记忆，默认90s，当前再次看见母体仍在该处会刷新；实际看见母体移动至少3m后释放旧记录，未再观察到时按时限遗忘。隐藏母体的实时位置从不送入规划器。受阻侧增加20m等效评分成本，但不会禁止唯一真实安全的完整路径。记录最多东西两侧；**不增加A的有效施压/放弃计数，不引入C的遭遇事件或总尝试上限**，等待本身也不解除威胁。

地形限制：对巢后方绕行进行了真实S04可达性查询，西/东/G至巢后方的关键路径均未通过物理检查。因此保留现有地图与航点，采用可达入口试探及等待机会，不制造穿墙的后方路线。

Inspector新增：`approach_safety_margin=.5`、`approach_failure_memory_seconds=90`、`approach_failure_reset_distance=3`、`approach_failure_penalty=20`。观察点安全余量复用 `approach_sample_distance`，等待复用 `reposition_seconds`。F1增加 `probe` 与 `learned=[west,east]`，全部受守护时reason为 `guard_covers_approaches`。R清空学习记录。

本轮修改5文件：`scripts/behavior/enemy.gd`、`scripts/behavior/tegu_approach.gd`、`tests/tegu_approach_test.gd`、`docs/AI_HANDOFF.md`、本看板。保留此前全部未提交工作；无场景、共享导航、母体、感知、其他敌人、输入外设、依赖或关卡完成规则修改，无commit/push。

自动验收：B35+A57，共 **92检查/0失败**；import与原场景12帧均退出0。新增原场景静止母体150s的真实西→东移动与扫碰撞检查、短视觉记忆结束仍记得失败、两侧受守护后连续4s停留警戒、无假放弃/攻击/完成、隐藏位移不释放记录、观察到位移恢复完整路线、记忆期限及R重置。原A/B警戒、死亡、预警和中断等回归仍过；未扩大到全关卡，Combat/Director本轮未重复。自动命令累计不足5分钟，Python未改。

准确命令（PowerShell，项目根目录），以下均退出 **0**，最终日志无ERROR/WARNING：

```powershell
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --editor --import --log-file .godot/task_b_route_memory_import.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --quit-after 12 --log-file .godot/task_b_route_memory_main.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --fixed-fps 60 --script tests/tegu_approach_test.gd --log-file .godot/task_b_route_memory_approach_final.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --fixed-fps 60 --script tests/tegu_test.gd --log-file .godot/task_b_route_memory_tegu.log
```

初次临时巢后路径诊断有Vector3类型错误（退出1），补齐后查询成功执行（退出0），但各巢后关键路径不可达；未将其当作可用绕路。原问题复现日志 `.godot/route_repeat_probe.log`，修后同场景诊断 `.godot/task_b_route_memory_probe.log`。诊断与日志仅存忽略目录。

人工验收（**UNVERIFIED**）：

1. F5→Enter两次→F1，母体留在A不动，等泰加蜥完成巡逻并接近。应先检查西侧，再实际绕去东侧，`learned`逐步记录两侧；不再约每6s从同一位置出击。绕行经过既有长通道需要时间，检查实际路径与朝向，不只看入口名称。
2. 两侧都被守护后应REPOSITION警戒，reason为 `guard_covers_approaches`，仍保持威胁、不会自动推进阶段；只有真正受阻时才等待，不能把安全完整路线也永久封死。
3. 移动母体并让敌人实际看见守护位置改变，检查重新判断和接近机会；藏着移动不应让它立即知道位置。R应清掉 `learned`，原W/S/A/D、Space、F1/F4保留。幼体扣血/失败仍未接入。敌人手感、实际穿行、视觉和硬件仍UNVERIFIED；等用户验收B，不推进C。

### 泰加蜥任务B：主动幼体目标与路径选择（2026-11-04；WAITING_TEST）

按用户「继续任务B」实施，完成后停下等待Godot验收；任务C未实现。保留全部A及此前未提交工作，不自动把历史人工测试标为PASS。

完成内容：泰加蜥持续以幼体外围为目标，比较现有B西侧/C东侧/G浅滩入口。规划器复用S04 `request_path(..., allowed)`，根据真实可达性、已感知母体的位置快照、路径距离、遮挡暴露及近距离风险评分；3m母体阻断范围为硬过滤，当前入口保留少量切换成本避免抖动。入口名表示最后接近方向，实际路径由已有航点图生成，允许共用前段。无随机路线或新增航点、地图。母体失去视觉后的移动不影响规划，视觉记忆过期后不继续按旧位置阻断。

发现母体后：高风险仍EVADE；中等风险且有安全可达路线时可改走入口，均不等于放弃/完成。危险位置、视觉记忆、幼体目标改变或实际移动受阻时按间隔重规划；全部不可达则警戒/REPOSITION等待，不瞬移或假退出。A的躲藏再暴露、持续施压/有效阻断后才放弃、一次命中死亡及原守护配置保留。

未受有效阻挡到达幼体3.2m附近且攻击射线无实体遮挡时，进入 `ATTACK_PREPARE`。默认2s完整准备窗口，已有幼体Label3D显示橙红倒计时，并经FeedbackManager发警报；近距离危险、声音疑虑或命中可取消准备，恢复准备时重给完整窗口。计时结束仅一次 `enemy_attacked_offspring` 语义事件，转 `ATTACK_NEST` 保持直接威胁，不发解除信号。**幼体生命值、实际扣血/失败结算未实施**，属于后续守护/整合任务；未提前实施C的新遭遇事件协议与全局尝试上限。

Inspector：原 `offspring_stop_radius=3.2`；新增 `approach_replan_seconds=1`、`approach_block_radius=3`、`approach_caution_distance=12`、`approach_sample_distance=1`、`approach_risk_weight=2`、`approach_exposure_weight=.4`、`approach_switch_cost=2`、`attack_prepare_seconds=2`。危险位置变化阈值复用A的 `evade_threat_move_distance`。F1原五字段保留，额外显示 `nest_route`、准备剩余/总时长及攻击语义次数。

主要修改文件（5项）：`scripts/behavior/enemy.gd`、`scripts/behavior/tegu_approach.gd`、`scripts/core/game_loop.gd`、`tests/tegu_approach_test.gd`、`tests/tegu_test.gd`；新增脚本配套Godot UID，另更新AI_HANDOFF、本看板及DECISIONS最短模块/信号记录。原场景、共享导航、感知模块、母体、美洲豹、输入、外设和依赖未修改。`pursuit_return_enabled=false`仍保留；无commit/push。

自动验收：B26、A57、Combat25、Director193，共 **301检查/0失败**。确认真实航点上的初选G入口受阻后改走C、完整替代路径避开母体、隐藏移动不更新记忆、过期记忆释放阻断、断路不瞬移、实际D到幼体的扫碰撞移动、橙红准备预警/语义警报、完整准备时间、声音/近距离/最后一帧有效命中中断、恢复后完整倒计时、单次攻击事件不推进遭遇、攻击线路实体遮挡、R重置，以及A的警戒/再躲藏/静止不完成等回归。未运行全关卡测试或硬件测试。

首轮B22/Combat25/Director193通过，A57中1项旧断言仍要求「视觉确认一律EVADE」而失败（退出1）；依据B明确允许中等风险安全绕路，调整该断言为「EVADE或安全幼体路线、绝不自动放弃」，复测57项通过。新增中断时序和攻击遮挡检查后B最终26项通过。自动命令累计执行不足5分钟；Python未改。日志在忽略目录。

准确命令（PowerShell，项目根目录），以下均退出 **0**，日志无ERROR/WARNING：

```powershell
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --editor --import --log-file .godot/task_b_import_final.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --quit-after 12 --log-file .godot/task_b_main_final.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --fixed-fps 60 --script tests/tegu_approach_test.gd --log-file .godot/task_b_approach_final.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --fixed-fps 60 --script tests/tegu_test.gd --log-file .godot/task_b_tegu_final.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --fixed-fps 60 --script tests/combat_test.gd --log-file .godot/task_b_combat.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --fixed-fps 60 --script tests/director_test.gd --log-file .godot/task_b_director.log
```

人工验收（**UNVERIFIED**）：

1. F5→Enter两次→F1。让其巡逻后接近，观察 `current_goal=approach_offspring` 与 `nest_route`；母体离开时敌人仍往幼体走，不随玩家远走。留在A等待150s不应自动完成遭遇。
2. R重演，经B/C接近当前入口，在中距离露面阻断它的路线，观察改选其他可达入口，或先EVADE再REPOSITION换路；贴近进入HIGH时仍应害怕避让。检查不穿根木、不瞬移，不被全地图隐藏位置追踪。若所有入口确实被阻断，应保持警戒，不能假完成。
3. 放开幼体通路，观察接近后出现橙红「准备扑咬」倒计时和警报。默认完整2s后F1攻击事件次数才变1，阶段仍未解除；目前只演示攻击语义，不验收扣血/失败。确认文字、音量、视野中的预警是否足够明显。
4. R重演，在倒计时内靠近阻挡或Space命中（保留原攻击起手时间），应取消本次准备；只听到水声应停下检查，恢复准备后重新给完整2s。再验证躲藏被发现仍会再次躲藏、R状态归零及原W/S/A/D、F1/F4。实际路线、敌人手感、视觉和实体手柄/触觉仍UNVERIFIED。验收B后才讨论C。

### 任务A补充：EVADE持续警戒与再次躲藏（2026-11-04；WAITING_TEST）

用户补充：躲藏时仍须保持警戒，再暴露后还会躲藏。本轮只修此项；保留前轮未提交改动，不推进B/C。

最短复现/根因：敌人停在EVADE躲藏点，母体再次进入其可确认视野；原逻辑只允许风险降低后REPOSITION，不会重新选避让点，且REPOSITION还错误要求pressure才响应确认。感知层在更新，缺的是逻辑层响应。

修正：EVADE停靠后转向警戒，沿用现有FOV/遮挡射线/证据累积，不读取隐藏母体位置决定行为。躲藏点再次暴露、避让失败或可见危险位置显著改变时重新选局部避让路径；REPOSITION遇到重新确认的视觉危险也立即避让。Inspector增加 `evade_replan_seconds=1.0`、`evade_threat_move_distance=1.0`、`vigilance_degrees_per_second=90.0`，避免移动中每帧重算。再次躲藏不增加接近失败计数、不放弃目标、不解除威胁；不可达仍安全停止并保持警戒。R清除新计时/证据。

本轮修改4文件：`scripts/behavior/enemy.gd`、`tests/tegu_test.gd`、`docs/AI_HANDOFF.md`、本看板。原场景/感知接口/关卡推进/母体/其他敌人/输入外设均无本轮改动，无依赖、commit或push。

自动：新增复现先得到54项/3失败、退出1（`.godot/task_a_vigilance_repro.log`），实现修正后通过；补齐节流及重置断言后最终 **57项/0失败**。覆盖躲藏点再暴露、REPOSITION再发现、从后方经真实感知发现并重新避让、移动危险更新、重规划节流、R清除证据，以及原A静止等待不完成/死亡/撤离等回归。前轮Combat25/Director193未重复。自动命令累计不足5分钟，Python未改。

准确命令（PowerShell，项目根目录），以下均退出 **0**，最终日志无ERROR/WARNING：

```powershell
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --editor --import --log-file .godot/task_a_vigilance_import.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --quit-after 12 --log-file .godot/task_a_vigilance_main.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --fixed-fps 60 --script tests/tegu_test.gd --log-file .godot/task_a_vigilance_tegu.log
```

人工（**UNVERIFIED**）：F5→Enter两次→F1，从B/C接近E，待其EVADE停靠后，从掩体侧面露面；F1 visible/confirmed成立后应再次移动寻找遮挡，阶段不得完成。移开后再从侧后方接近，观察警戒转向和再次避让；持续可见时不应每帧抖动重选路径。R重开后原地等150s仍不得被动解除。避让观感/实际穿行/硬件仍待用户Godot验收；验收A后再讨论B。

### 泰加蜥任务A：避让与彻底逃离分离（2026-11-04；WAITING_TEST）

仅任务A，等待用户Godot验收；B/C未实施，旧E02/E03的PASS不代表本次玩法验收。

根因/最短复现：F5→Enter两次→留在A等待。原 `enemy.gd::advance()` 的 `if perception.target_confirmed: debug_flee()` 把视觉确认直接升级为彻底撤离；FLEE离巢满3s发出 `weak_threat_resolved`，`game_loop.gd::_on_weak_resolved()` 随即推进Director。问题在敌人逻辑层。

完成：先评估近期视觉证据与距离，进入EVADE。沿已有可达路径优先选8m内遮挡点，无可用掩体则有限距离后退。风险降低后REPOSITION，等待1.5s可沿原路线重新接近；避让不发解除事件，遭遇警报保留。近距离5m、可见的母体主动推进或已听见的近距离空挥威慑才计压力；持续3s或3次有效阻断才放弃并FLEE。静止可见/记忆/普通声音不消耗放弃预算。参数Inspector可调，F1新增五字段。`approach_route`目前表示局部避让/原路径状态；B的多路线评分、攻击准备及C的新事件协议/总重试上限均未添加。活敌FLEE沿用既有离巢驻留门控。

一次有效命中→短暂HIT_REACT→DEAD：尸体保留、停止威胁、单次解除；Director记录 `killed`，不伪造enemy_fled。逃离中的敌人仍可被击杀，重复攻击ID拒收。

主要修改文件（5项）：`scripts/behavior/enemy.gd`、`scripts/core/game_loop.gd`、`tests/tegu_test.gd`、`tests/combat_test.gd`、`tests/director_test.gd`；另更新本看板及AI_HANDOFF。无场景/母体/感知模块/其他敌人/外设/依赖改动，无Git提交。`pursuit_return_enabled=false`保持用户暂停设置，测试实例局部启用后恢复。

自动结果：Tegu49、Combat25、Director193，共267检查零失败；覆盖静止150s不推进、原巡逻/扫碰撞、风险与重新尝试、真实E弯道遮挡及8m预算、声音快照、持续有效施压/重复有效阻断、既有存活撤离门控、命中死亡/尸体/单次事件、R重置和键盘/F1。未扩展到全关卡回归。

准确命令（PowerShell，项目根目录），以下均退出 **0**，最终日志无ERROR/WARNING：

```powershell
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --editor --import --log-file .godot/task_a_import_final.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --quit-after 12 --log-file .godot/task_a_main.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --fixed-fps 60 --script tests/tegu_test.gd --log-file .godot/task_a_tegu_final.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --fixed-fps 60 --script tests/combat_test.gd --log-file .godot/task_a_combat_final.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --fixed-fps 60 --script tests/director_test.gd --log-file .godot/task_a_director_final.log
```

首轮沙箱导入有类型及证书/编辑器设置错误，不计通过；补类型后通过自动授权的正常Godot环境复核。施压测试最初3项失败，延长等待未解决；诊断证实敌人在确认前已走出视野，第二次修复冻结该用例接近速度以隔离压力规则后通过。临时遮挡诊断补齐类型后通过，已纳入正式测试。自动命令累计运行不足5分钟，Python未改，日志/诊断仅存忽略目录。

人工验收（**UNVERIFIED**；不要按U提前撤离作为玩法验收）：

1. F5→Enter两次→F1，留在A直到警报，再等150s。应出现EVADE/REPOSITION/再次接近，放弃为false，阶段保持WARNING/APPROACH，无自动完成。接近路径仍相同属于B待办。
2. R重开，从B/C接近D/E；确认敌人发现母体后先局部避让。F1观察risk及 `evade_cover`，无掩体时允许 `evade_distance_fallback`。失去视觉证据后应重新考虑接近，不能仅退远就解除警报；检查根木碰撞、朝向和退让观感。
3. 跟至退让停靠点，保持F1 visible=true、HIGH风险及5m内，主动短距离推进或朝侧方空挥Space（避开2.8m命中范围，冷却后再按）。持续有效压力3s后应放弃/FLEE，撤离后走既有解除流程；也可在重新接近时反复施压，观察blocked计数。静止旁观本身不得增加压力；默认参数手感需用户判断。
4. R重开，近距离面向敌人Space命中一次：短暂受击后DEAD，尸体停留、阶段只推进一次；R恢复同一敌人并清空新状态，W/S/A/D、F1/F4仍可用。视觉/全路线/真实手柄与触觉UNVERIFIED。验收A后才讨论B。

### C01 开阔区进一步拉近（2026-11-04；WAITING_TEST）

本轮只改`camera_rig.gd`、本看板、`docs/AI_HANDOFF.md`三项，保留此前全部未提交相机/测试改动；无场景/角色/外设/依赖或Git提交操作。非窄区距离缩短约四分之一：默认5.5→4.2m、A5.2→4、C6→4.5、D5.2→4、E/F5.8→4.3、RETURN5.6→4.2。窄区B/G仍1.1m、可见前半身约半屏；20°碰撞臂、身体下沿.96、F4及跟随响应均保留。Lag Distance Ratio由.22→.28，补偿短臂对滞后位移的限制，保留原突变输入惯性检查，不放宽断言。

已有camera_test原样复用：最终 **33项零失败、4782采样帧**；C尾端Y=.96009、身体中部=.74260、前端底部=.64636，全身贴下沿且在画内；B可见前半身占屏高仍50.9%。B/C/b_cross/真实D调试返巢最大单帧位移.113/.059/.112/.103m，F4、惯性及实体遮挡收放通过。初次拉近时惯性位移限幅断言失败，补偿上述比例后通过；不扩大玩法测试。Python未改。

准确命令（工程根目录PowerShell，正常用户环境，以下均退出 **0**，Godot日志无ERROR/WARNING，自动耗时不足5分钟）：

```powershell
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --editor --import --log-file .godot/c01_open_close_import.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --quit-after 12 --log-file .godot/c01_open_close_main.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --fixed-fps 60 --script tests/camera_test.gd --log-file .godot/c01_open_close_camera.log
git -c safe.directory=C:/KAIXIN/the-dark-bite diff --check
git -c safe.directory=C:/KAIXIN/the-dark-bite diff --exit-code -- project.godot scenes scripts/behavior scripts/core scripts/input scripts/feedback tests/core_loop_test.gd tests/terrain_test.gd
```

人工待验：F5→Enter两次→F1隐藏UI，在A/C前进、停下、转向，确认比上一版更近且全身贴下沿；C→D→B检查渐变、B仍前半身约半屏；贴根木收放镜头，F4往返切换。需要再调时选CameraRig修改各Profile.X。视觉舒适度、实际全路线/窗口宽高比、F/G调试返回与硬件 **UNVERIFIED**；追逐触发自动返航仍暂停，旧S02斜墙失败不变，不标人工PASS。

### C01 上半身约占50%屏高、更向前（2026-11-04；WAITING_TEST）

用户已明确“50%”指母体可见的上半身约占画面高度50%，不是远景占比。本节替代旧相机参数；开阔全身、窄区前半身的分区规则保持。保留此前未提交改动，本轮仍仅修改`camera_rig.gd`、`camera_test.gd`、本看板、`docs/AI_HANDOFF.md`四项，场景/外观/母体/输入/外设/感知/依赖不变，无commit/push。

**参数**：CameraRig Pitch Degrees从30→20，Focus Height从.45→.1；B/G Root Profile=(1.1,0,.2)，其他区域距离保留上一节5.2–6m。身体下沿仍=.96、窄区裁切=.5；Follow2/Rotation1.2/Profile1.4及F4不变。稳定构图下C/B实际镜头向下角均小于12°（碰撞臂角与最终取景角不同），看向前方的程度增加；超近景镜头位于身体上方，尾部可在镜头后方。模型/镜头FOV未改；修改参数仍通过Inspector。

**自动结果**：1280×720投影，B可见前半身AABB从最高点至画面裁切线占屏高 **.509**，符合45%–55%范围；身体中部Y=.95737、前端底部Y=.61186，后半身不入镜。C尾端Y=.96007，全身仍贴下沿。33项零失败、4782路线/调试返回采样帧；B/C/b_cross/实际D调试返巢最大单帧位移.140/.067/.140/.136m，可见身体采样点在画内且视线无遮挡，F4/惯性保持。第一次1m试值占53.8%，再微调至1.1m得到50.9%；后部投影检查同时识别“在镜头后方”的画外情况，未改变跳变/遮挡阈值。

**准确命令**（工程根目录PowerShell，正常用户环境，各退出 **0**，Godot日志无ERROR/WARNING，自动总耗时不足5分钟）：

```powershell
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --editor --import --log-file .godot/c01_half_import.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --quit-after 12 --log-file .godot/c01_half_main.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --fixed-fps 60 --script tests/camera_test.gd --log-file .godot/c01_half_camera.log
git -c safe.directory=C:/KAIXIN/the-dark-bite diff --check
git -c safe.directory=C:/KAIXIN/the-dark-bite diff --exit-code -- project.godot scenes scripts/behavior scripts/core scripts/input scripts/feedback tests/core_loop_test.gd tests/terrain_test.gd
```

**人工**：F5→Enter两次→F1隐藏UI，在C检查更向前且完整身体贴下沿；沿原路线入B停车观察，头/前半身约占画面下方一半，后部画外。W/S/A/D慢行、倒退、转向、贴近根木，再出B确认平滑恢复；F4往返、F3→4调试返回照常可用。Inspector可调Pitch/Focus Height/Root Profile.X微调远近角度，Narrow Body Crop控制身体裁切，Body Screen Bottom控制下沿。不同宽高比、运动中构图舒适度、真实键盘全路线/F/G返回镜头及硬件 **UNVERIFIED**，不将投影检查标为人工PASS。追逐触发自动返航仍暂停；原S02两个斜墙失败保留。Python未改，无语法检查项。

### C01 贴近身体构图（2026-11-04；WAITING_TEST）

本节为当前相机参数与验收，替代下方旧远景参数；保留用户暂停追逐触发自动返航的配置，不修改该功能。本轮起步Git干净，仅修改4项：`scripts/level01/camera_rig.gd`、`tests/camera_test.gd`、本看板、`docs/AI_HANDOFF.md`。原场景、镜头资源属性、地形/材质/灯光、母体/输入/外设/感知均未改，无依赖/commit/push。

**实现**：沿用30°物理碰撞臂和原惯性响应，距离缩短为默认5.5m、A=5.2、B/G=3.6、C=6、D=5.2、E/F=5.8、RETURN=5.6。Profile仍是`(距离,俯角偏移,前向留白上限)`，可在Inspector继续调节。新增Body Framing：Body Screen Bottom=.96、Narrow Body Crop=.5、Framing Response=2。按母体现有mesh AABB长度计算取景锚点：开阔区锚定身体尾端，窄区B/G锚定身体中部，通过原Camera3D的局部俯仰平滑放到画面下沿；后者有意裁掉后半身，保留朝前的头/前半身。没有移动角色、改网格或缩放FOV。低俯角镜头/距离因避障可暂时收缩，身体取景会逐渐恢复；F4全图仍固定、切回同一跟随镜头。

**自动验收**：1280×720（16:9）投影实测，C尾端Y=.96008、身体中部=.77907、头端=.67370；B尾端Y=1.51966（画外）、中部=.95919、头端=.75382。单位为屏幕高度比例。30项零失败，4782帧路线/返回采样；B/C/b_cross最大单帧镜头位移.082/.065/.081m，真实D调试返航.077m，所有路线被检查的可见身体部分均在画内且中心视线无遮挡。窄区连续性检查改为前半身采样点，适配用户明确要求的后半身裁切；1m跳变阈值、实体遮挡/F4/惯性检查保留。当前渲染构图目标通过投影验证，正式视觉体感仍UNVERIFIED。

**准确命令**（工程根目录PowerShell，正常Godot用户环境；各退出码 **0**，Godot日志无ERROR/WARNING；自动耗时不足5分钟）：

```powershell
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --editor --import --log-file .godot/c01_close_import.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --quit-after 12 --log-file .godot/c01_close_main.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --fixed-fps 60 --script tests/camera_test.gd --log-file .godot/c01_close_camera.log
git -c safe.directory=C:/KAIXIN/the-dark-bite diff --check
git -c safe.directory=C:/KAIXIN/the-dark-bite diff --exit-code -- project.godot scenes scripts/behavior scripts/core scripts/input scripts/feedback tests/core_loop_test.gd tests/terrain_test.gd
```

Python未改，不适用语法检查；未扩大全玩法、全地形或硬件测试。原S02地形回归的两个既有斜墙失败不在本任务修复范围，不改为PASS。

**人工验收（WAITING_FOR_USER_TEST）**：

1. 停止旧运行，F5→Enter两次；F1隐藏原诊断遮挡画面。在A及C水道正常前进、停下与转向，镜头应更贴近，身体完整入镜、尾端约贴画面下沿，前方仍能判断水路；惯性保持，不应突然锁定朝向。
2. 沿旧C01记录的实际路线进入B暗渠，检查逐渐拉近到约3.6m，画面下沿裁在身体中部附近，只留头/前半身；停下、倒退、通过根系后恢复。B/G与开阔区来回跨界，裁切和镜头俯仰应渐变，没有突然切镜。与根木发生相机避障时优先保持前半身可见。
3. Inspector/CameraRig中用Profile的X调距离；Body Screen Bottom越接近1身体越靠下，Narrow Body Crop=0为全身、.5为前半身；Framing Response越小取景调整越慢。先在Remote试调，确认后按需保存Local参数。不同窗口宽高比和真实视觉舒适度由用户验证。
4. F4全图→F4切回，确认原贴身构图恢复；F3→4调试D返航检查窄渠/出渠变化。追逐触发自动返航仍保持暂停，不要求驱离后持续追逐触发。实机全路线/F/G返航镜头与硬件仍UNVERIFIED。

### 临时配置：暂停驱离后追逐触发自动回归（2026-11-04；WAITING_TEST）

用户明确要求暂时暂停此内容。`game_loop.gd`新增Inspector开关`pursuit_return_enabled=false`；关闭时持续追逐不累计计时、不触发RETURN，清空旧计时，安全提示不再预告追逐返航。保留玩家自行回到幼体附近后的结算、母体返回能力及调试返回入口；恢复时勾选主节点的Pursuit Return Enabled。不推进G02或删除原逻辑。

本轮修改4项：`scripts/core/game_loop.gd`、`tests/core_loop_test.gd`、`docs/AI_HANDOFF.md`、本看板；保留上一轮连续弯道的未提交改动，未改场景/依赖，无commit/push。新增默认关闭、实际追逐移动、计时清零及提示检查；测试随后显式开启开关，原追逐条件/两轮流程/返回回归继续通过。

准确命令（工程根目录PowerShell，正常用户环境，三条退出码均0，无ERROR/WARNING；不足5分钟）：

```powershell
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --editor --import --log-file .godot/pursuit_pause_import.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --quit-after 12 --log-file .godot/pursuit_pause_main.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --fixed-fps 60 --script tests/core_loop_test.gd --log-file .godot/pursuit_pause_core.log
```

CORE_LOOP_TEST: PASS/0 failures。Python未改。人工：F5→Enter两次，驱离弱威胁后远离幼体持续追逐，应保持自由移动；如需恢复，在主节点Inspector勾选Pursuit Return Enabled再运行。实际玩法/硬件UNVERIFIED。此临时要求优先于旧章节“持续追逐应触发返航”的验收说明。

### S02 定向修复：连续弯道的累计转向（2026-11-04；WAITING_TEST）

核心行为层：持续W、不给新转向意向，左右长弯均于累计±0.8rad（约46°）停住1032帧。`_avoid_goal`保留旧方向，身体偏角上限阻止后续转弯。仅在找到安全绕行方向、完成本段转向且还需同向转弯时，将局部基准推进到实际身体朝向。保留角速度、扫掠、死路拒绝、松开停止及新意向；RETURN/BRANCH固定目标不推进。

修改4项：`scripts/behavior/mother.gd`、`tests/terrain_test.gd`、`docs/AI_HANDOFF.md`、本看板。起步Git干净；未改场景/依赖/架构，无commit/push/回退。

最终定向12项零失败：左右长弯均超过180°，两个120°反向弯均完整通过，四例无重叠/停滞，松W停止。import、原main12帧、CORE_LOOP均退出0无ERROR/WARNING。新增测试的类型推断错误已修正；交替弯检查点从弯内移至第二弯出口，安全阈值不变。

地形回归在补充交替弯前执行：2519项/2失败、退出1。仅斜墙±0.6rad停147帧；HEAD原母体局部对照33项/同2失败、退出1，位置/朝向一致，属于既有问题，不标全绿。原两障碍、死路、S退出、新转向/分支及路线通过；补充交替弯后只重跑定向检查。

准确命令（工程根目录PowerShell，正常用户环境；自动运行累计不足5分钟）：

```powershell
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --editor --import --log-file .godot/bend_import.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --quit-after 12 --log-file .godot/bend_main.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --fixed-fps 60 --script tests/terrain_test.gd --log-file .godot/bend_terrain.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --fixed-fps 60 --script tests/core_loop_test.gd --log-file .godot/bend_core.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --fixed-fps 60 --script .godot/bend_baseline_test.gd --log-file .godot/bend_baseline_local.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --fixed-fps 60 --script tests/terrain_test.gd --log-file .godot/bend_focused.log -- --bends-only
git -c safe.directory=C:/KAIXIN/the-dark-bite diff --check
git -c safe.directory=C:/KAIXIN/the-dark-bite diff --exit-code -- project.godot scenes
```

退出码依次0、0、1、0、1、0、0、0。HEAD母体脚本及局部对照仅写入`.godot/`，不是产品依赖；最初沙箱根证书错误在正常环境重跑后消失。Python未改，缓存/日志不入库。

人工两步复现：①F5→Enter两次，W前进、A/D进入原卡点水道；②松A/D、保持W，旧版后续弯在累计约46°后可能卡住。
人工两步回归：①同路线持续W走同向及交替弯，检查持续缓转、无贴岸停死；②松W停车、S退开、A/D改向，F4可观察全图。实际路线/视觉/硬件UNVERIFIED。下一步仅手验此修复，C01/E04保留WAITING_TEST，无需Git回退。

### C01 反馈调整：前向视野、较大惯性、全图调试（2026-11-04；WAITING_TEST）

本节为当前状态；下方初次实现记录只作历史。保留此前所有未提交文件，本轮只改4项：`scripts/level01/camera_rig.gd`、`tests/camera_test.gd`、本看板、`docs/AI_HANDOFF.md`。本轮没有再改main.tscn或原MainCamera的保存属性，没有改地形/材质/灯光/输入/外设/敌人感知，无依赖、commit/push。

- 默认俯角50°→**30°**；Profile变为`(距离m,俯角偏移°,前向留白上限m)`：默认12/0/3.2、A=11/0/2、B/G=8/6/1、C=15/0/4、D=12/2/2.8、E/F=13/0/3、RETURN=13/0/3.3。低角度增加前方水路视野；B/G保留36°障碍构图。
- Follow Response **6→2**、Rotation Response **3→1.2**、Profile Response **2.5→1.4**；数值越小响应越慢、惯性感越大。回伸1.8→1.1、预测收镜9→4，实际碰撞仍立即安全限制。参数全部在CameraRig Inspector，不写入母体行为。
- 低角度配合大惯性时，短臂不能支撑完整前向留白；按实际可用臂长限制留白（Lead Distance Ratio=.18）及跟随偏移（Lag Distance Ratio=.22），防止遮挡收镜后把母体挤出画面。不放宽原1m连续性断言。
- **F4**（Inspector可改Overview Key）在原MainCamera与固定正交DebugOverview之间切换。调试相机仅debug build运行时创建，继承原相机视觉属性；Overview Position默认(-.5,100,-22.5)，Size=125，均Inspector可调。跟随镜头始终在后台更新，切回不重新初始化，不暂停母体/关卡。无敌人标记、轮廓或透墙能力；全图镜头仅用于调试，不进入release build。

**最终自动检查**：28项/0失败、4782路线/返回采样帧；B/C/b_cross最大单帧位移 **.204/.147/.135m**，D真实返巢 **.907m**，全程中心无遮挡且母体在画内。包含实际F4处理、全图固定/四角覆盖、切回原Camera、单帧惯性/最终转向收敛、实体遮挡收臂/回伸及原返回路径；原返航失败在当前参数下已通过，尚不等于人眼认为镜头完全平顺。首次新参数测试出现收镜时母体靠近屏幕底部，通过上述动态留白修复后通过；未改断言。视觉体感仍 **UNVERIFIED**。

**准确命令**（工程根目录PowerShell，正常Godot用户环境；各退出 **0**，日志无ERROR/WARNING；自动耗时合计不足5分钟）：

```powershell
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --editor --import --log-file .godot/c01_forward_import.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --quit-after 12 --log-file .godot/c01_forward_main.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --fixed-fps 60 --script tests/camera_test.gd --log-file .godot/c01_forward_camera.log
git -c safe.directory=C:/KAIXIN/the-dark-bite diff --check
git -c safe.directory=C:/KAIXIN/the-dark-bite diff --exit-code -- project.godot scenes/level01 scripts/behavior scripts/core scripts/input scripts/feedback
```

Python未改，不适用语法检查；未扩大全玩法回归，未测试实体硬件。日志在忽略目录，不加入Git。

**人工验收（WAITING_FOR_USER_TEST）**：

1. 停旧游戏释放5055，F5→Enter两次，W/S进退、A/D转向再松开：应看到更多前方水路，位置/转向渐进跟上，母体仍在画内。Local或Remote选CameraRig查看Pitch=30、Follow=2、Rotation=1.2；可以继续调低响应增加惯性。F1仍显隐原UI。
2. 按**F4**查看整个A–G灰盒；继续W/A/D，地图不跟着母体移动，游戏仍在运行；再按F4应切回已持续跟随的镜头。检查四边/巢穴在全图内。Remote/CameraRig的Overview Position、Size可调整调试范围；切回确认无隐藏敌人轮廓/额外坐标提示。
3. 按下方旧记录的B/C/D实际水路慢行/倒退/转向，但采用本节30°与新参数，不恢复旧50°。贴近B根系和D浮木，确认碰撞收镜时母体仍可见、留白适当缩小，离开后缓慢回伸；镜头角度/滞后舒适度由用户确认。
4. F3→4触发既有D自主返回，观察D/B连接(-19.67,-27.75)及抵巢构图；途中F4查看全图、再F4切回，确认不会打断返回。F3→6及7分别复验F/G返回；R重新捕获母体。视觉、实际键盘全路线、F/G镜头、帧率和硬件 **UNVERIFIED**。

### C01 初次实现历史（2026-11-04；旧参数/旧结果，以上方调整节为准）

**修改文件（5项）**：`scripts/level01/camera_rig.gd`、`scenes/main.tscn`、`tests/camera_test.gd`、本看板、`docs/AI_HANDOFF.md`。两个脚本附Godot `.uid`。起步工作区干净，无commit/push、依赖或下一阶段实现。主场景仅追加脚本引用及CameraRig/SpringArm共10行；原MainCamera的UID、保存Transform、镜头属性及所有地形/灯光/材质保留，运行时延迟将同一个Camera3D挂到SpringArm并置本地单位变换，不创建替代相机。

**已实现**：默认50°斜俯视、后上方平滑跟随/转向、前向留白；CameraRig Inspector中References/Framing/Smoothing/Obstruction均可调。Profile向量为`(距离m, 俯角偏移°, 前向留白m)`：A=10/0/.8、B/G=7/8/.45、C=14/0/2.2、D=10/4/1.4、E/F搜索地域=11/2/1.4、RETURN=12/0/1.8；B/G狭窄构图优先于RETURN。只读既有区域与母体returning，不读敌人位置/状态，不改InputGateway/MediaPipe/DualSense/敌人感知。

防遮挡使用球形扫掠、初始重叠/母体至镜头对角线检查、运动转向0.6s预测、0.3s延迟回伸和SpringArm最终碰撞保护。原固体/遮挡mask5，另给FloodForest的`*Crown_VisualOnly`建立原网格运行时碰撞，仅layer5(bit16)、mask0；相机mask21，母体/敌人不会检测树冠代理。没有淡化或透墙高亮。代理启动时复制Transform，编辑树冠后须重启F5；远景不加碰撞，突然接触可能立即安全收镜。参考：[Godot 4.7 SpringArm](https://docs.godotengine.org/en/4.7/tutorials/3d/spring_arm.html)。

**自动结果**：最终import及原main12帧均退出0无错；camera_test **22项/1失败、退出1、4782路线/返航采样帧**。B/C/连接D的b_cross均保持母体在屏幕5%安全边距内、中心视线无遮挡，最大单帧镜头位移分别 **.651/.197/.154m**。真实D自主返回成功到巢且中心无遮挡，但D/B连接母体约`(-19.669,.35,-27.745)`仍有 **1.006m/帧**跳变，超过1m测试阈值；**不标PASS，不放宽断言**。预测收臂已改善原B/返航树冠边缘1.91m跳变；两次自动修复后仍有连续性失败，按AGENTS上限停止。下一任务只修C01剩余跳变。阈值不替代人眼对平滑的判断。

**准确命令**（工程根目录PowerShell；自动命令耗时合计不足5分钟；本地日志不入库）：

```powershell
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --editor --import --log-file .godot/c01_import.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --quit-after 12 --log-file .godot/c01_main.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --fixed-fps 60 --script tests/camera_test.gd --log-file .godot/c01_camera.log
git -c safe.directory=C:/KAIXIN/the-dark-bite diff --check
git -c safe.directory=C:/KAIXIN/the-dark-bite diff --exit-code -- project.godot scenes/level01 scripts/behavior scripts/core scripts/input scripts/feedback
```

退出码依次 **0、0、1、0、0**。首次沙箱import虽退出0但有系统证书/编辑器设置权限错误，获准正常用户环境重跑后无错；初次相机重挂接时机错误已用延迟调用修复，最终启动无报错。Python未改，无语法检查项；不扩大全玩法/硬件回归。

**Godot人工验收（全部UNVERIFIED，先知悉上述未通过项）**：

1. 停旧游戏释放5055，打开main.tscn选Local/CameraRig，确认Pitch Degrees=50并试调45后改回50；展开7个Profile和Obstruction检查可编辑。F5→Enter两次，W/S进退、A/D转向，检查后上方跟随、前方留白与渐进转向；F1显隐原UI。Remote下原MainCamera应在CameraRig/SpringArm3D中。不要套用旧文档的Remote固定俯视镜头。
2. **B暗渠**：从A沿实际弯水路`(-5,0)→(-13,0)→(-18,-5)→(-18,-10)→(-25,-14)→(-25.675,-17)→(-25,-20)→(-20,-24)→(-19,-29)`慢行；坐标为X/Z参考，不直穿岸。停车、倒退、再进和转向，尤其往返(-25,-20)树冠边缘：母体不能长期被遮满，收镜不应抽动、离开后缓慢回伸。Remote/CameraRig读profile_id；F3调试关掉后再看真实遮挡。
3. **C水道**：R→Enter两次，沿东水路`(5,0)→(15,-1)→(22,-7)→(18,-14)→(25,-21)→(24,-26)→(3,-33)`到D。应比B远、前方路线可读；多次跨C/D边界和停车转向，构图逐渐变换，没有切镜。
4. **D交汇/搜索区**：D约(-1,-32)，从西沉木(-9,-28)、北沉木(4,-37.5)两侧低速接近/退开/换向，检查母体可见且收放平滑。沿合法水路去E/F水边，F约(20,-44)，检查地域构图变化；掩体仍不透明，隐藏敌人不出现轮廓/位置提示。实际敌人玩法不计本任务验收。
5. **自主返回/已知复现**：F3开启原导航调试，按4触发原有D→A返回，松开移动观察全程；D/B连接(-19.67,-27.75)仍可能跳镜，此项目前未通过。再按6检查F水边→A、按7检查G→A，窄渠使用B/G近景、出渠渐变、抵巢恢复A。R应重新捕获母体，不飞越地图。关闭F3再看一次。不要移动母体/敌人坐标或改感知以掩盖失败。

视觉舒适度、树冠整体体感、实际键盘全路线/帧率、F/G返回镜头与实体硬件均 **UNVERIFIED**；自动D返回不等于人工PASS。

### E04 修复：玩家赶路时遭遇过早结束（2026-11-04；WAITING_TEST）

**根因（核心行为层）**：用户确认球返回岸上时母体仍在A或赶路。旧阶段信号立即开始F水边小范围调查，玩家未到北岸就能完成搜索、永久设置cleared/active=false。最短复现确认为：A等待60s，旧THREAT_FADING/cleared=true/active=false；再接近F，仍REST、感知停在旧out_of_range。初次测试错误地把“停留A即可完成”作为绕过遭遇，现已纠正。

**本轮修改主项（5项）**：`scripts/behavior/jaguar.gd`、`scripts/level01/level_director.gd`、`tests/jaguar_test.gd`、`docs/AI_HANDOFF.md`、本看板；另同步关卡交接。保留此前所有未提交工作，无场景/project/母体/弱敌/输入/外设改动，无依赖/commit/push，无需Git回退，不进入下一阶段。

- 阶段信号只挂起遭遇；母体接近D或F水边水平22m内才触发介绍，或被真实水声/视觉提前惊动。介绍调查固定D点，沿F→D既有路线接近北岸；不读取隐藏母体位置来追踪。
- F1新增WAITING_D/F状态，目标明确沿B/C接近D/F。等待/赶路不会消费搜索预算；原地A不算经过强敌阶段。进入北侧B后隐蔽退回G仍可不被发现、不攻击结束，保持有限搜索和原有遮挡/冷却/碰撞，不以延长计时掩盖问题。
- 修后同一复现：A等待60s仍SEARCH_ENCOUNTER/active=true，之后接近F能进入CHASE/clear_body_sample。新增等待后抵达、挂起不消费、隐蔽进入后绕行的回归。

**准确检查命令**（工程根目录PowerShell，正常用户环境，每条Godot命令退出 **0**；最终日志无ERROR/WARNING）：

```powershell
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --editor --import --log-file C:/KAIXIN/the-dark-bite/.godot/e04_late/import.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --quit-after 12 --log-file C:/KAIXIN/the-dark-bite/.godot/e04_late/main.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --script .godot/e04/keyboard_smoke.gd --quit-after 12 --log-file C:/KAIXIN/the-dark-bite/.godot/e04_late/smoke.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --fixed-fps 60 --script .godot/e04_late/repro.gd --log-file C:/KAIXIN/the-dark-bite/.godot/e04_late/after.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --fixed-fps 60 --script tests/jaguar_test.gd --log-file C:/KAIXIN/the-dark-bite/.godot/e04_late/jaguar.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --fixed-fps 60 --script tests/director_test.gd --log-file C:/KAIXIN/the-dark-bite/.godot/e04_late/director.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --fixed-fps 60 --script tests/tegu_test.gd --log-file C:/KAIXIN/the-dark-bite/.godot/e04_late/tegu.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --fixed-fps 60 --script tests/core_loop_test.gd --log-file C:/KAIXIN/the-dark-bite/.godot/e04_late/core.log
git -c safe.directory=C:/KAIXIN/the-dark-bite diff --check
git -c safe.directory=C:/KAIXIN/the-dark-bite diff --exit-code -- project.godot scenes scripts/behavior/mother.gd scripts/behavior/enemy.gd scripts/core/input_gateway.gd scripts/input scripts/feedback
```

Jaguar **44**、Director **193**、Tegu **29**，共 **266项/零失败**；CORE_LOOP **PASS/0 failures**。关联R0启动/原样保护、R2阶段顺序与R3等待后感知/追逐/有限搜索通过定向自动检查。未扩大到全地图/硬件回归；本次主场景5055绑定正常。Python未改，自动命令不足5分钟；忽略目录中的复现和临时端口脚本不作为产品依赖。

**两步复现核对 + 两步回归（F5，均WAITING_FOR_USER_TEST）**：

1. 停旧运行实例，F5→Enter两次→U，留A等待60s。旧版此时已THREAT_FADING；修后应仍SEARCH_ENCOUNTER，F1为WAITING_D/F，豹留岸待机，不应提前结束遭遇。
2. 随后用W/S/A/D沿B/C到D，再靠近F水边；不用Remote挪豹或重开关卡。应看到它沿F→D调查；露面后能确认/CHASE，不能因晚到完全无交互。可在开阔水边Space制造水花观察调查，未被看见时不能直接定位。
3. 追击后利用D/B/G根木断线，确认最后目击点→最多三点有限搜索→返F；近身前摇时退开应挥空，母体正面Space只短退、不一击完成。实际路线、视觉与声音/控制器效果UNVERIFIED。
4. R重开→Enter两次→U，沿B接近北侧（如B至D的(-19,-29)一带）后隐蔽转G退出，不攻击也应在有限搜索/返F后THREAT_FADING；再次R清证据。仅一直停在A不再作为“经过阶段的隐蔽绕行”。

三项E04玩法仍等待人工验收；以上步骤替代初次实现中“留A也能自动完成”的错误验收条件。

### E04 初次实现记录（2026-11-04；验收步骤以上方修复记录为准）

用户已验收F03，E01/S04/F03前置均PASS；干净工作区起步。仅E04；所有保存场景、手调Transform/相机/材质/灯光、project、母体/弱敌/输入/反馈/MediaPipe/DualSense源码均无diff；无依赖、commit/push或下一阶段实现。

主要修改文件（列5项）：`scripts/behavior/jaguar.gd`、`scripts/level01/jaguar_motion.gd`、`scripts/level01/waypoint_routes.gd`、`scripts/core/game_loop.gd`、`scripts/level01/level_director.gd`。另增加定向测试、适配旧弱敌阶段断言及多目标未命中原因，按规则同步两份交接/本看板及最短架构决定。新脚本附常规Godot `.uid`；`.godot/e04`仅本地忽略的日志/审计入口，无缓存入库。

实现与边界：

- Main运行时仅一只Jaguar，F合法岸肩(28,3.521,-48)出生；橙红球占位与S04真实扫掠半径0.4一致，沿已有坡岸/水边移动，不重建灰盒或制作正式动物模型。
- 复用E01感知（18m视距、mask5，含实体及遮挡层）。弱敌攻击/游动水声经原NoiseEmitter局部接线；NOTICE停顿.7s后调查事件快照，阶段介绍仅给F水边位置，不提供母体坐标。
- 视觉累积确认且当帧可见才CHASE；失视立即取消接触前摇、锁最后目击位置，LOSE_TARGET到线索→最多3个可达观察点，搜索总预算14s。调查/赶往最后线索各限25s；新声音不重置预算，不跟踪不可见母体位置。
- 活动半径80m、幼体18m禁入参与逐段图搜索，不仅拒绝最终路径。B中段一处树根导致球体地表采样断路，增加0.6m东侧水道绕行航点；母体不使用此专属边，既有母体导航回归保留。F→D→G→F逐帧实走/边界检查通过，无瞬移；新动态障碍会安全停止并显示path_unreachable，不宣称能自动解决任意堵路。
- 反击前兆.45s，真实接触时重查视线/距离，2.5s冷却，命中/挥空均有1.2s停止追击的逃生窗口；同一攻击ID不重复接收。母体Space可使豹短退，不会一击杀死或直接完成。接触仅经既有FeedbackManager发语义反馈；本轮无生命、失败、结算或完整检查点系统。
- 返F且2.5s未见母体，单次发strong_encounter_cleared，Director只据此从SEARCH_ENCOUNTER到THREAT_FADING；完全未被发现也能推进。到此边界停止，不实施G01以后内容。R取消搜索/前摇/过渡与旧证据；追逐中不会因为弱敌已淡出错误开启旧返航。

自动检查（工程根目录PowerShell；正常用户环境，以下分别退出 **0**）：

```powershell
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --editor --import --log-file C:/KAIXIN/the-dark-bite/.godot/e04/import_final.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --script .godot/e04/keyboard_smoke.gd --quit-after 12 --log-file C:/KAIXIN/the-dark-bite/.godot/e04/keyboard_smoke.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --fixed-fps 60 --script tests/jaguar_test.gd --log-file C:/KAIXIN/the-dark-bite/.godot/e04/jaguar_final.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --fixed-fps 60 --script tests/director_test.gd --log-file C:/KAIXIN/the-dark-bite/.godot/e04/director.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --fixed-fps 60 --script tests/waypoints_test.gd --log-file C:/KAIXIN/the-dark-bite/.godot/e04/waypoints.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --fixed-fps 60 --script tests/combat_test.gd --log-file C:/KAIXIN/the-dark-bite/.godot/e04/combat_final.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --fixed-fps 60 --script tests/perception_test.gd --log-file C:/KAIXIN/the-dark-bite/.godot/e04/perception.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --fixed-fps 60 --script tests/tegu_test.gd --log-file C:/KAIXIN/the-dark-bite/.godot/e04/tegu_final.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --fixed-fps 60 --script tests/core_loop_test.gd --log-file C:/KAIXIN/the-dark-bite/.godot/e04/core.log
git -c safe.directory=C:/KAIXIN/the-dark-bite diff --check
git -c safe.directory=C:/KAIXIN/the-dark-bite diff --exit-code -- project.godot scenes scripts/behavior/mother.gd scripts/behavior/enemy.gd scripts/core/input_gateway.gd scripts/input scripts/feedback
```

Jaguar **40**、Director **193**、Waypoints **52**、Combat **25**、Perception **47**、Tegu **29**，共 **386项零失败**；CORE_LOOP **PASS/0 failures**。上述最终日志无ERROR/WARNING。keyboard_smoke只实例化原main，将该测试实例的UDP端口设为0；生产5055不变，不是替代场景。适用13_REGRESSION的R0解析/原样保护/键盘/停止/转向/F1及R3感知、声音证据、断线、有限搜索、冷却已定向覆盖；原核心返航及S04路径定向回归通过，未跑全地图/全流程。Python未改，自动命令累计不足5分钟。

以下环境相关检查如实保留：

```powershell
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --quit-after 12 --log-file C:/KAIXIN/the-dark-bite/.godot/e04/main_final.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --script tests/input_gateway_test.gd --log-file C:/KAIXIN/the-dark-bite/.godot/e04/input.log
Get-NetUDPEndpoint -LocalPort 5055 -ErrorAction SilentlyContinue | Select-Object LocalAddress,LocalPort,OwningProcess
```

原main12帧退出 **0**，但有`Pose UDP bind failed`，不能称无错启动；INPUT_GATEWAY退出 **1**（61项中1失败：F2 starts Python bridge）。只读端口查询退出0，证实用户Godot进程 **PID15280** 占127.0.0.1:5055；未结束用户进程、未改驱动/生产端口、未反复跑相同失败命令。释放旧运行实例后主入口/该F2项需人类复测，当前 **UNVERIFIED**。沙箱首次证书/编辑器设置权限噪声在正常用户环境解除。早期G路线失败经边界选路/树根绕行两次修补后通过；旧攻击测试远处第二目标覆盖近处未命中原因已修根因，旧弱敌长测试现在按真实Jaguar cleared核对阶段。定向测试快速模拟曾造成退出音频资源警告，仅测试关闭真实音频混音后消除，仍验证语义反馈接线。

F5人工验收（6步，三个玩法验收均 **WAITING_FOR_USER_TEST**）：

1. 自行停止旧游戏释放5055，再F5→Enter两次。检查原构图/错误面板、W/S/A/D和松开停止、F1/R。为看全图，可仅Remote临时设MainCamera position=(-.5,100,-22.5)、rotation_degrees=(-90,0,0)、Projection=Orthogonal、Size=105，不保存场景。F1含Jaguar状态、可见/确认、声音种类、known、搜索点、前摇/冷却、路径原因。
2. **声音调查（验收①）**：R→Enter两次，先不按U；仅Remote将MotherPlaceholder设(18,.35,-44)，Space挥空制造真实attack_impact水花。看到Jaguar NOTICE后，将母体移到G(-27,.35,0)停住、不继续发声。应先停顿/转向，再沿F岸肩调查原(18,-44)声源；不能直接CHASE隐藏的G母体。也可真实游到F水边附近制造游动水声。Remote定位仅隔离证据测试，不代替路线验收。
3. **追逐/断线（验收②）**：R→Enter两次→U，等SEARCH_ENCOUNTER；可仅Remote把母体起点设(17,.35,-44)。让Jaguar从F实际靠近并看见，累积到CHASE；沿F水边→(12,-38)→D(-1,-32)，再沿原B通道至G(-27,0)利用根系/浮叶断线。应LOSE_TARGET走最后目击点→SEARCH检查最多3点→有限时间后RETURN_TO_BANK，known不能随着隐藏母体实时移动。直接Remote移到G只能辅助隔离断线，实际G潜行效果仍须这条手操路线验收。
4. **隐蔽绕行（验收③）**：R→Enter两次→U，从A沿B/G慢行、避开F视野（也可先留A隔离未发现路径）。从未CHASE也应完成调查/有限搜索并返F，phase到THREAT_FADING；不能要求攻击/击杀或强制先被发现。若听到新水声或再次露面，按真实证据观察，不能把仍在看见母体时的持续追逐判为失败。
5. **接触/防御**：重开一轮在F水边让Jaguar确认并靠到2m内，观察.45s前兆、每次接触间至少2.5s及1.2s停顿；前兆时退开应挥空，无延迟命中。母体朝向豹、2.8m内Space仅短退/反馈，不应立即完成遭遇。声音/触觉的主观可读性及真实控制器均UNVERIFIED。
6. 搜索或接触前摇中R至少两次，确认INTRO、Jaguar回F、证据/搜索/前摇清零，无延迟跳阶段或第二只豹；停止再F5恢复所有Remote临时参数。重新核对释放5055后的原主入口/F2及错误面板。三项玩法、视觉/手操、摄像头/手柄/高级触觉仍待人验；确认后用户自行提交，再指定下一任务。

### F03 弱敌解除与阶段防卡死（2026-11-04；PASS）

用户已验收E02/E03；起点只有用户对本看板的E03 PASS修改，保留。本轮仅F03，无E04/Jaguar AI、结算或检查点；无依赖、commit/push。主要修改文件（最多5项）：`scripts/level01/level_director.gd`、`scripts/core/game_loop.gd`、`tests/director_test.gd`、`tests/tegu_test.gd`、本看板；另按规则同步两份交接。project、全部场景/视觉、enemy.gd、母体、输入/外设/反馈源码无diff。

复用E02的`nest_danger_radius=16`和`resolved_seconds=3`：FLEE不再接近巢穴，离圈连续N秒才发`weak_threat_resolved`，回圈清零；命中/击杀/看见敌人均不是推进条件。Director从GUARD/WARNING/APPROACH消费事件，记录`weak_resolution={enemy_id,method}`，进入FIRST_RESOLVED。原目标UI显示解除/北岸动静文字；`first_resolved_seconds=2.5`后SEARCH_ENCOUNTER并仅发一次`search_encounter_requested`，供后续订阅，本轮停在该接口。R清结果及计时，无延迟回调。旧F01/F02快照仍仅恢复INTRO至APPROACH，后续完整检查点留I01。

准确命令（工程根目录PowerShell，正常用户环境，以下最终退出码均 **0**）：

```powershell
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --editor --import --log-file C:/KAIXIN/the-dark-bite/.godot/f03/import_final.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --quit-after 12 --log-file C:/KAIXIN/the-dark-bite/.godot/f03/main_final.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --fixed-fps 60 --script tests/director_test.gd --log-file C:/KAIXIN/the-dark-bite/.godot/f03/director_final.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --fixed-fps 60 --script tests/tegu_test.gd --log-file C:/KAIXIN/the-dark-bite/.godot/f03/tegu_final.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --fixed-fps 60 --script tests/combat_test.gd --log-file C:/KAIXIN/the-dark-bite/.godot/f03/combat_final.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --fixed-fps 60 --script tests/core_loop_test.gd --log-file C:/KAIXIN/the-dark-bite/.godot/f03/core_final.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --script tests/input_gateway_test.gd --log-file C:/KAIXIN/the-dark-bite/.godot/f03/input_final.log
git -c safe.directory=C:/KAIXIN/the-dark-bite diff --check
git -c safe.directory=C:/KAIXIN/the-dark-bite diff --exit-code -- project.godot scenes scripts/behavior scripts/core/input_gateway.gd scripts/input scripts/feedback
```

DIRECTOR **193**、TEGU **29**、COMBAT **25**、INPUT **61**，共 **308项/零失败**；CORE_LOOP **PASS/0 failures**。最终日志无ERROR/WARNING，自动命令合计不足5分钟。适用13_REGRESSION：R0启动/原样保护、键盘移动停止转向/F1；R2开场/跳过/警报/非攻击解除/重复重启已定向覆盖。结算未实现，不宣称R2全关卡通过，不跑地图全回归。Python未改。

首次沙箱import/启动退出0但有证书和编辑器设置权限错误，正常用户环境复核已解除。首次TEGU退出1（29项中1失败）：新增解除回调重复进入DISENGAGE，使旧循环多计一次；已限制只从ALERT/APPROACH切入，复测29项通过，未放宽断言。

F5人工验收（5步；三项均 **PASS**）：

1. 停旧游戏释放5055，F5→Enter两次跳过教学，F1查看phase；检查W/S/A/D、松开停止、错误面板及原构图。Remote/Main/LevelDirector可临时把`first_resolved_seconds`调5方便看提示；不保存运行时调整。
2. **沿B不攻击**：从A西口进B，向D/E接近，允许弱敌看见母体后撤离，不按Space。离幼体16m圈连续3s后应FIRST_RESOLVED/暂时安全提示，随后SEARCH_ENCOUNTER，不能卡WARNING/APPROACH。到达前已逃离也应推进。验收①：**PASS**。
3. **沿C攻击后逃离**：R→Enter两次；为隔离原“看见就逃”，仅Remote/EnemyPlaceholder/PerceptionComponent把`sight_gain`及`near_gain`调0。沿C到D/E寻找弱敌，正面2.8m内Space，确认HIT→HIT_REACT→FLEE；圈内不能因命中直接解除，离圈连续3s后FIRST_RESOLVED。若需隔离命中定位，仅Remote设母体(21,.35,-16)/旋转0，弱敌(21,.35,-18)、wander_speed/approach_speed=0、flee_speed=4；按L发警报后Space，观察真实逃离。验收②：**PASS**。
4. **提前离开及重开两次**：停止后重新F5恢复临时参数；Enter两次，未见弱敌即U/右上按钮请求真实撤离，约3s应FIRST_RESOLVED。过渡中R，等待超过2.5s仍应INTRO；再Enter两次重玩，至少重复R两次，不能残留resolved/跳阶段/停滞。验收③：**PASS**。
5. 停止再F5核对原场景、错误面板。视觉/路线/声音/真实摄像头/手柄/高级触觉均 **UNVERIFIED**。SEARCH_ENCOUNTER仅状态接口，无强敌出现或最终结算，验收到此边界；动态堵路沿E02安全停止，沿B/C实际可达及逃离仍需人工验证。

完成：三种事件时序、圈外连续计时/重入保护、短过渡/单次接口、重复phase断言。等待人工三项；用户验收后自行提交并指定下一任务，本轮不实施E04。

### E03 短距离攻击、威慑和受击去重（2026-11-04；PASS）

用户已验收E02；开始工作区干净。本轮仅E03，不实施F03/E04或母体受伤系统。project、全部场景/地形/相机/灯光/材质/Transform、母体运动、InputGateway、MediaPipe、DualSense与FeedbackManager源码无diff；无依赖、commit/push。

主要修改文件（列5项）：`scripts/level01/combat_resolver.gd`、`scripts/core/game_loop.gd`、`scripts/behavior/enemy.gd`、`tests/combat_test.gd`、`tests/core_loop_test.gd`。另适配原`tests/tegu_test.gd`的延迟命中及`tests/director_test.gd`的驱离注入，同步两份交接及本看板；两新脚本附Godot常规`.uid`，无缓存/虚拟环境入库。

实现与范围：
- 原距离即时结算移入运行时`Main/CombatResolver`，复用attack_pressed。READY→WINDUP(.15s)→ACTIVE(.18s)→RECOVERY(.45s)，总间隔=max(.8s,时段之和)。ACTIVE入口仅结算一次，在命中时读取实际位置与母体朝向，不追踪/传送目标。
- 2.8m/90°前方扇形：3D距离加水平朝向，ray检查mask5（实体1及遮挡4），排除双方子碰撞。单次attack_id对每个实例至多结算一次，结果信号也去重。弱敌receive_attack(Dictionary)->bool再按attacker_id+attack_id拒绝重放；ID跨R单调。合同`{attack_id,attacker_id,world_position,hit_position,strength,grade}`供后续强敌复用。
- 弱敌HIT_REACT(.18s)后接既有FLEE/真实路网，无击杀；原视觉威慑与非攻击驱离保持。没有新增母体伤害/受击cooldown，攻击计时独立。
- 命中/未命中在真实impact发原攻击NoiseEvent，半径12m乘区域倍率；被拒绝的输入不发攻击声。该实例NoiseEmitter.attack_interval=0，由resolver节流；原组件默认值与移动声节流不改。MISS经原FeedbackManager.water_ripple发水花，F1显示MISS与outside_arc/out_of_range/occluded；命中沿原attack_weak/strong链。
- 范围/角度/三段时间/冷却/弱强强度在Remote/Main/CombatResolver Inspector；HIT_REACT时长在原敌人Inspector。RETURN及不可操作phase取消待命中但保留剩余冷却；R为明确重启。教学占位攻击、后续phase、外设协议不变。

准确命令（工程根目录PowerShell，正常用户环境；最终每条退出码均 **0**，最终日志无ERROR/WARNING）：

```powershell
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --editor --import --log-file C:/KAIXIN/the-dark-bite/.godot/e03/import_final.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --quit-after 12 --log-file C:/KAIXIN/the-dark-bite/.godot/e03/main_final.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --fixed-fps 60 --script tests/combat_test.gd --log-file C:/KAIXIN/the-dark-bite/.godot/e03/combat_final.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --fixed-fps 60 --script tests/tegu_test.gd --log-file C:/KAIXIN/the-dark-bite/.godot/e03/tegu_final.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --fixed-fps 60 --script tests/core_loop_test.gd --log-file C:/KAIXIN/the-dark-bite/.godot/e03/core.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --fixed-fps 60 --script tests/director_test.gd --log-file C:/KAIXIN/the-dark-bite/.godot/e03/director_final.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --fixed-fps 60 --script tests/perception_test.gd --log-file C:/KAIXIN/the-dark-bite/.godot/e03/perception_final.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --script tests/input_gateway_test.gd --log-file C:/KAIXIN/the-dark-bite/.godot/e03/input_final.log
git -c safe.directory=C:/KAIXIN/the-dark-bite diff --check
git -c safe.directory=C:/KAIXIN/the-dark-bite diff --exit-code -- project.godot scenes scripts/behavior/mother.gd scripts/core/input_gateway.gd scripts/input scripts/feedback
```

COMBAT **25**、TEGU **29**、PERCEPTION **47**、INPUT **61**、DIRECTOR **125**，合计 **287项/零失败**；另CORE_LOOP **PASS/0 failures**。适用13_REGRESSION的R0及R3已实现项：原输入/停止/转向/F1/重启、真实沉木遮挡、声音快照而非确认、攻击冷却/去重、原非攻击驱离/逐步逃离/自主返航均定向检查。不跑全地图回归；强敌搜索和母体受伤未实施，不标PASS。Python未改，无语法检查项。

首次专项脚本动态get_node类型推断解析错误已修，同时使用实际D_WestFallenTrunk路径；最终25项通过。首次沙箱import/主场景退出0但有根证书/编辑器设置目录权限噪声，正常用户环境复核全部解除；不以退出0单独当无报错证明。最后增加同ID结果信号防重后再次专项25项通过。自动命令合计不足5分钟。

F5人工验收（5步；三项均 **PASS**）：

1. 停旧实例释放5055，F5→Enter两次；检查错误面板、W/S/A/D移动/停止/转向、F1与R。为隔离E02默认“看见就逃”，只在 **Remote** 临时设Main.guard_seconds=1000，EnemyPlaceholder.wander_speed=0、approach_speed=0，子节点PerceptionComponent.sight_gain=0、near_gain=0；保留flee_speed=4。不要保存这些修改。
2. R→Enter两次，Remote设母体Position=(0,.35,2.3)、Rotation Degrees=(0,0,0)，弱敌Position=(0,.35,.3)。聚焦游戏按Space：先WINDUP，约.15s后HIT，短暂HIT_REACT后FLEE，不死亡。验收①正面范围内单次命中并逃离：**PASS**。Remote/Main/CombatResolver可看attack_id/阶段/remaining。
3. R→Enter两次，重复步骤2定位，但母体Rotation Degrees=(0,180,0)，Space应MISS outside_arc，不进入HIT_REACT/FLEE；有水花反馈及F1原因，原反馈优先级可能暂时抑制声音。再把敌人放(0,.35,-2)，母体转回0°，等冷却后Space应MISS out_of_range。
4. R→Enter两次，Remote设母体Position=(-10.2,.65,-28)、Rotation Degrees=(0,-90,0)，弱敌Position=(-7.8,.65,-28)，两者隔既有D_WestFallenTrunk、距离2.4m。必要时仅Remote/MainCamera暂设Position=(-9,20,-28)、Rotation Degrees=(-90,0,0)、Projection=Orthogonal、Size=12。Space应MISS occluded，不命中；F1可见噪声的最后听闻位置，不能视觉确认。验收②背向/隔根木不命中且有未命中反馈：**PASS**。
5. R→Enter两次并按步骤2重新定位，长按Space至少1.5秒，attack_id只增加1，不会冷却结束自动再打；松开再按才增加下一ID。验收③长按不连续伤害：**PASS**。停止重开F5恢复Remote修改，检查默认威慑/原构图。视觉手感、真实音效/摄像头/手柄/高级触觉均 **UNVERIFIED**。

风险：单次扇形/中心射线原型，无正式咬击动画或体积扫掠；动态堵路沿E02安全停止，专项不替代全图手操。下一步仅用户人工验收E03并自行提交Git，再指定任务；F03/E04仍TODO。

### E02 泰加蜥巡游、警报与非攻击驱离（2026-11-04；PASS）

用户已验收E01/F02；起点工作区干净。仅E02，不实施E03/F03。原project、全部场景/手调视觉、母体/输入/反馈/外设源码无diff，无依赖、commit或push。保存的EnemyPlaceholder Transform不改，运行时出生到E水边；没有第二套灰盒或敌人模型。

主要修改文件（列5项）：scripts/behavior/enemy.gd、scripts/core/game_loop.gd、tests/tegu_test.gd、tests/core_loop_test.gd、tests/director_test.gd。另同步docs/AI_HANDOFF.md、24_HANDOFF.md和本看板，新测试附.uid。

实现与边界：
- E巡游复用terrain.route_e末端四点和S04路网，短暂停顿后接近巢穴。使用E水边，避开不可达的高处泥岸标记。规划复用母体水平包络；实际弱敌以mesh尺寸圆柱逐步扫第1层实体，失败停止并显示path_unreachable，不穿墙或瞬移。
- 共用E01感知与S03倍率：WANDER/APPROACH/SUSPICIOUS/FLEE/EXITED。声音只检查最后证据，1.2s后恢复；视觉累积确认可无攻击逃离。原receive_attack(Vector3)命中入口保留，不提前做E03判定。loop按实际速度/归一化攻击喂NoiseEmitter并局部连接receive_noise，无设备API。
- 逻辑NestDangerZone以幼体中点/XZ半径判断，唯一参数enemy.nest_danger_radius=16m，替代旧loop.warning_radius。外圈先于12m视觉触发警报，确保母体静守时仍可先收到警报。入圈发enemy_started_threatening_nest，原Director在GUARD只接一次，不扣幼体血。
- FLEE选E/F/G有效出口；圈外连续3s才发weak_threat_resolved一次，回圈清计时。到出口且已解除才enemy_fled/EXITED，保留可见节点、active_in_level=false，不自动重刷。loop.weak_threat_cleared保存结果，存在退出节点不阻断。
- 局部RETURN保留原淡出时机，并检查真实危险占用；3s语义事件不延迟返航或重复结束同一遭遇。U/右上按钮提前逃离；R重置，F1/F3仍由原模块控制。后续FIRST_RESOLVED/强敌/阶段推进留F03，解除后目标可能仍在WARNING/APPROACH。

准确命令（工程根目录PowerShell；下列最终退出码均 **0**，最终日志无ERROR）：

```powershell
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --editor --import --log-file C:/KAIXIN/the-dark-bite/.godot/e02/import_final.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --quit-after 12 --log-file C:/KAIXIN/the-dark-bite/.godot/e02/main_final.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --fixed-fps 60 --script tests/tegu_test.gd --log-file C:/KAIXIN/the-dark-bite/.godot/e02/tegu_final.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --fixed-fps 60 --script tests/core_loop_test.gd --log-file C:/KAIXIN/the-dark-bite/.godot/e02/core_final.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --fixed-fps 60 --script tests/director_test.gd --log-file C:/KAIXIN/the-dark-bite/.godot/e02/director_final.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --fixed-fps 60 --script tests/perception_test.gd --log-file C:/KAIXIN/the-dark-bite/.godot/e02/perception.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --script tests/input_gateway_test.gd --log-file C:/KAIXIN/the-dark-bite/.godot/e02/input.log
git -c safe.directory=C:/KAIXIN/the-dark-bite diff --check
git -c safe.directory=C:/KAIXIN/the-dark-bite diff --exit-code -- project.godot scenes scripts/behavior/mother.gd scripts/core/input_gateway.gd scripts/input scripts/feedback
```

TEGU **28**、PERCEPTION **47**、INPUT **61**、DIRECTOR **125**，合计 **261项/零失败**；另CORE_LOOP **PASS/0 failures**。适用13_REGRESSION的R0、R3和已有R2前半段；尚未实现的强敌搜索、后续阶段/结算不标PASS。tegu检查默认四点巡游→真实水路→警报→视觉驱离→有效出口、逐步无重叠/位移上限、3s单次解除/不重复计数、声音快照/有限检查、U/按钮、攻击冷却、圈内不解除/不返航、动态障碍停止、R/F1及原返航边界。

测试维护：core近场命中用例仅关闭视觉增益来隔离原键盘攻击沿，R重置后重复两次；默认无攻击驱离由tegu_test覆盖。director延长真实E走路预算、改用新半径，断言不放宽。中间核心回归6失败定位为本轮误把3s事件耦合到返航，母体停在C口(15.82756,0.35,-4.329068)；恢复原淡出时机后core/tegu/director均通过，未修改母体导航，也不承诺任意点全图返航。

初次沙箱import退出0但证书/编辑器设置权限报错，正常用户环境复核解除；首次tegu听觉超时用例因母体留在转头后的视野内而正确确认，隔离视觉后通过。Python未改，无语法检查项。缓存/虚拟环境未加入版本控制。

F5人工验收（5步；三项均 **PASS**，未亲自操作用户硬件）：

1. 停旧实例释放5055，原工程F5→Enter两次进GUARD；试W/S/A/D移动/停止/转向、F1显隐和R，再Enter两次。确认原构图/材质/灯光和错误面板；不要用L模拟警报替代自然验收。
2. 若原镜头看不清E，仅在Remote/MainCamera临时设Position=(-10,20,-44)、Rotation Degrees=(-90,0,0)、Projection=Orthogonal、Size=18，观察橙红弱敌四点巡游与停顿，不保存镜头。验收①巡游接近、幼体警报：**PASS**。
3. Remote镜头改Position=(-0.5,100,-22.5)、Orthogonal Size=105看全图。母体留A、不按Space，等待弱敌沿既有水路接近外圈并报警；它看见母体后应SUSPICIOUS→FLEE。也可适度靠近帮助露面。验收②只靠近/被看见即可驱离：**PASS**。
4. F1看danger/圈外计时/resolved：须连续离圈3s后resolved=true，到出口后EXITED、threat=0，节点仍在且不重刷；F3辅助观察岸木处无穿越/瞬移。验收③合理逃离且不再威胁：**PASS**。
5. R→Enter两次，立即U或点右上按钮；约3s后应EXITED/resolved=true，Remote/Main.weak_threat_cleared=true，无击杀也留下结果。后续phase推进留F03，本轮不实现结算。停止重开F5恢复镜头；视觉/手操/摄像头/手柄/高级触觉均 **UNVERIFIED**。动态封路只安全停止；若卡住记录位置和route_reason。

人工通过后由用户自行提交Git并指定下一满足依赖任务，本轮不提前实施E03/F03。

### E01 视线、水声与证据记忆（2026-11-04；PASS）

用户已验收F02，S03前置PASS；起点工作区干净。本轮仅共用组件与独立测试，不接敌人AI，不实施E02/F03。所有既有场景、地形/相机/灯光/材质/Transform、project.godot、母体/敌人、输入/反馈/外设源码无diff；无commit/push/依赖改动。

主要修改文件（列5项）：

1. `scripts/level01/perception_component.gd`：FOV/距离/双身体采样真实ray、自身排除、滞回/衰减、视觉与听觉快照。
2. `scripts/level01/noise_emitter.gd`：实测速度/攻击的Dictionary NoiseEvent，慢/正常/快3/8/15m、攻击12m，间隔0.4/0.8s。
3. `scenes/tests/perception_test.tscn`：直接实例现有terrain/GameplayZones，复用原母体及InputGateway，新增静止观察者。
4. `scripts/level01/perception_test.gd`：独立测试组装、F1面板、复用S03的F3并画FOV/ray/噪声事件半径/记忆十字；1–3预设、Z/X/C速度、N禁声。
5. `tests/perception_test.gd`：47项定向检查。另同步两份handoff、映射及本看板；4份新脚本配套.uid，无缓存加入版本控制。

接口/范围：`observe(observer,target,delta,cover_context)`使用S03第3层mask=4、排除Area及observer/target子碰撞；中心/头部至少一个无遮挡才可见。12m/110°为弱敌初值，参数均export。开阔约0.67s积累确认，近距更快，cover有非零下限。警觉/调查/确认进入退出阈值20/12、50/38、80/60；失视0.4s撤销确认，无证据0.8s后每秒衰减18，6s后has_last_known=false，历史坐标保留但不再代表有效线索。

`hear_noise(event,listener_position,own_id)`只消费事件世界位置快照，拒绝自身/重复事件；声音可调查但不能单独确认。新听觉证据可更新last_known，不更新last_seen。`NoiseEvent={world_position:Vector3,radius:float,intensity:float,kind:String,emitter_id:int,timestamp:float}`；timestamp为发射器模拟秒数，reset不倒退。`noise_emitted`为显式连接的局部信号，无全局总线/单例；环境倍率影响声音半径。静止/撞墙无游动噪声；独立场景攻击仅产生噪声，不改变原攻击/反馈。CALM/SUSPICIOUS/INVESTIGATE/DETECTED只是感知等级，没有巡逻/追击/搜索AI，旧敌人暂不消费新组件。

准确命令（工程根目录PowerShell；最终每条退出码均 **0**、最终日志无ERROR）：

```powershell
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --editor --import --log-file C:/KAIXIN/the-dark-bite/.godot/e01/import_verified.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . res://scenes/tests/perception_test.tscn --quit-after 12 --log-file C:/KAIXIN/the-dark-bite/.godot/e01/fixture_verified.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --quit-after 12 --log-file C:/KAIXIN/the-dark-bite/.godot/e01/main.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --fixed-fps 60 --script tests/perception_test.gd --log-file C:/KAIXIN/the-dark-bite/.godot/e01/perception_verified.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --fixed-fps 60 --script tests/cover_test.gd --log-file C:/KAIXIN/the-dark-bite/.godot/e01/cover.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --fixed-fps 60 --script tests/core_loop_test.gd --log-file C:/KAIXIN/the-dark-bite/.godot/e01/core.log
git -c safe.directory=C:/KAIXIN/the-dark-bite diff --check
```

PERCEPTION_TEST **47 checks / 0 failures**，COVER_TEST **1750 checks / 0 failures**，CORE_LOOP_TEST **PASS / 0 failures**；两场景各12帧正常。初次沙箱证书/编辑器设置权限错误经正常用户环境复核解除；首次独立场景3个局部变量类型推断错误已显式类型修复。Godot报错可能仍返回0，因此同时核查日志。Python未改，无语法检查项。

适用最小回归：R0解析/两场景启动、原输入移动/停止/F1与场景保护；R3真实根系/沉木遮挡、声音只调查、失视快照/记忆过期、噪声节流及原攻击冷却/自主返回已自动检查。没有运行整图路线或后续AI搜索回归，不以自动检查代替手操。

F5人工验收（6步；三个E01验收项全部 **PASS**）：

1. 停旧运行实例释放5055，原工程F5→Enter两次，确认原W/S/A/D、Space、F1、R及守护循环保留，错误面板无新增错误；停止运行。
2. 打开`scenes/tests/perception_test.tscn`，F6运行当前场景；原F5仍main。如必须用F5测独立场景，在Project Settings→Application→Run临时把Main Scene选为此文件，结束后恢复`res://scenes/main.tscn`，不保存地形/相机改动。也可用上方CLI直接指定场景；一次只开一个游戏实例。
3. 按1：橙红观察者和青蓝母体相距8m，D原倒木挡住两条ray，F1显示occluded/visible_now=false，F3看实体遮挡。按N禁声，以W/S/A/D沿木端绕出，确认无遮挡后才积累发现；按2比较同为8m的C开阔预设，应逐渐确认。验收①遮挡/逐渐发现：**PASS**。
4. 3→Z，W约1秒松开：背向观察者慢游不调查；再3→C，W约1秒松开：应INVESTIGATE且visible_now=false/confirmed=false。F3比较半径（基础3/8/15m会乘C暴露倍率）；Space检查攻击事件不每帧暴增。验收②高速更易调查：**PASS**。
5. 按2等确认，N禁声后W向北越过观察者视野，继续移动；outside_fov后last_seen/last_known和黄色十字不能追随母体，约6秒valid=false，警觉回落。N用于隔离声音，正常新声音更新last_heard/known是合法证据。验收③最后位置不跟踪：**PASS**。
6. R/1–3应清证据；F1隐藏、F3关闭后仍能游动；停止重开无重复事件。步骤2若改过Main Scene，恢复main再F5复核。视觉、木端手操、字体排版、真实声音/摄像头/手柄均 **UNVERIFIED**；不声明自适应扳机/HD Haptics完成。

通过后由用户自行提交Git并指定下一满足依赖任务，不自动推进E02。

### F02 教学、单次幼体警报与双路线目标（2026-11-04；PASS）

用户已验收F01；F01/S03前置均PASS，开始工作区干净。本轮只实施F02，不实现E01/E02弱敌AI、F03解决条件或后续阶段。全部场景及手调视觉、母体/敌人、输入/反馈/外设源文件无diff；未提交、推送、添加依赖。

主要修改文件（列5项）：

1. `scripts/level01/level_director.gd`：教学意向进度、单次语义警报、B/C与D/E目标、快照增量。
2. `scripts/core/game_loop.gd`：把规范化意向交给教学；消费区域上下文；语义信号接原FeedbackManager，移除间隔重复警报。
3. `scripts/ui/objective_ui.gd`：教学/守护青蓝、威胁目标橙红；继续只读订阅。
4. `tests/director_test.gd`：扩展真实主场景定向检查，最终125项零失败。
5. `docs/level01/14_TASK_TRACKER.md`：本节命令及人工步骤；另按规则更新两份handoff。

实现与边界：

- 教学逐项观察规范化W/S/A/D/攻击意向（可来自原硬件或键盘），加原实际移动/离巢阈值；Enter随时跳过。教学攻击只通过现有FeedbackManager播放attack_weak/strong占位，不调用敌人受击，不提前实现E03。
- **逻辑NestOuterZone**复用`game_loop.warning_radius=7`的幼体距离检测，不新建/覆盖人类场景。旧占位弱敌进入外圈触发GUARD→WARNING；debug L模拟同一语义入口，J/K/L继续有debug构建保护。E02后可由真实弱敌信号调用`report_offspring_danger()`，本轮不实现新弱敌路线/搜索。
- `LevelDirector.semantic_event`连接`FeedbackManager.emit_event`，警报只在GUARD→WARNING真实变化后发一次`offspring_warning`；长时间停留、L重复、换路及恢复快照均不重播。保留原程序音/Label3D占位和适配器接口。
- 点查询复用`GameplayZones.get_exposure_at()`，不依赖探针延迟。B/C任一进入APPROACH，到D/E变`observe_threat`；直接到D/E同样有效，回头/换路不倒退。进路不用攻击，没有特定路线硬门槛。APPROACH保持至重置，不做F03驱离结算。
- JSON快照保留旧phase/objective_id/learn_travel，新增learn_actions/near_threat；缺新增字段按旧值兼容，同phase教学恢复也刷新目标。不是世界检查点或存档；旧game_loop.State仍管理原演示驱离/追逐/返航。

准确自动命令（工程根目录PowerShell；定向检查在5分钟预算内，以下最终退出码均 **0**）：

```powershell
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --editor --import --log-file C:/KAIXIN/the-dark-bite/.godot/f02/import_verified.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --quit-after 12 --log-file C:/KAIXIN/the-dark-bite/.godot/f02/main.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --fixed-fps 60 --script tests/director_test.gd --log-file C:/KAIXIN/the-dark-bite/.godot/f02/director_final.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --fixed-fps 60 --script tests/core_loop_test.gd --log-file C:/KAIXIN/the-dark-bite/.godot/f02/core.log
git -c safe.directory=C:/KAIXIN/the-dark-bite diff --check
```

流程检查 **125 checks / 0 failures**，核心循环 **PASS / 0 failures**，最终日志无ERROR。首次沙箱import退出0但有证书/编辑器设置权限错误，正常用户环境复核后消失，未改代码规避环境错误。Python未改，无语法检查项。Git使用单次`-c safe.directory`读取状态/差异，未改全局设置。

适用回归：R0解析/主场景启动、原键盘移动/停止/转向、F1及场景保护已自动检查；R2开场→教学完成/跳过→外圈警报、原驱离/自主返航、R/场景重开已检查。区域用例仅各独立起点定位核查目标语义，**不证明人工全程通行**。非攻击解决与结算重启仍留F03/I01；未运行全地形/敌人/硬件回归。

F5人工验收（5步；验收1教学、验收2单次警报、验收3双路推进均 **PASS**）：

1. 停旧游戏释放5055，F5并聚焦游戏；Enter开始。在A巢穴用W向北试游、S后退、A/D各转向、Space试威慑，查看五项逐个打勾，达到离巢阈值后到GUARD。若已勾全但还在LEARN，再向北安全试游。R→Enter→Enter应直接跳过到GUARD，不被教学锁住。
2. 在GUARD等待旧占位敌人进入外圈，或按一次L模拟；F1应显示WARNING，橙红目标指出B/C向北接近D/E，原幼体警报图示可见。保持10秒并重复L，确认没有重复警报音/目标刷屏；F1隐藏后正常目标仍在。自动测试已计数语义事件，真实声音仍需人验。
3. 从A走西侧B暗渠到D沉木交汇（可继续E水边）：F1应从WARNING变APPROACH，目标先提示接近D/E，进入D/E改为观察弱敌。无需攻击；沿途可倒退/改路，目标不回退。沿用现有镜头；需要俯视时只在Remote临时设置MainCamera=(-0.5,100,-22.5)、Rotation=(-90,0,0)、Orthogonal Size=105，不保存场景。
4. R重来，Enter两次跳过教学，等待警报或L；改从东侧C开阔水道到D/E，应得到相同APPROACH/观察目标。允许B↔C中途切换，不要求补走某一条路或登上E/F高岸。F02在APPROACH停留是预期，驱离结算未实施。
5. R确认回INTRO、进度清零；J→K→L再重复一轮；停运行并重新F5确认无重复订阅/新增错误。另在原巢穴演示区域接近旧敌人Space驱离、持续过度追逐检查原自主返回；W/S/A/D、F1与原S04的F3+4–7入口保留。不要用开发传送替代步骤3/4真实路线验收。

风险/UNVERIFIED：旧占位敌人仍在原巢穴演示位置，D/E目标仅核查关卡路线语义，真实北岸弱敌接入留E02；实体敌人穿岸的旧限制未改。原镜头下全程路读、窗口/字体排版、真实声音/摄像头/手柄及高级触觉未亲测；不声称自适应扳机/HD Haptics完成。人工验收后由用户自行提交，再选看板下一满足依赖任务。

### F01 阶段与目标骨架（2026-11-04；PASS）

用户已验收上一任务S04；S01前置为PASS。本轮开始工作区干净，仅实施F01。所有`.tscn`、手调Transform/材质/相机/灯光及外设接口文件均无diff；没有commit/push、依赖变更或下一阶段实现。

主要修改文件（列5项）：

1. `scripts/level01/level_director.gd`：唯一关卡Phase、两类变化信号、合法事件入口及可JSON往返的阶段/目标快照。
2. `scripts/ui/objective_ui.gd`：只读目标订阅层，位于原底部区域调试条上方。
3. `scripts/core/game_loop.gd`：运行时接入、开场/学习门控、原警报转发、R初始化及debug快捷键。
4. `tests/director_test.gd`：真实F5场景55项检查，含输入时序、快照拒绝/恢复、重复重置/重载与信号计数、UI边界。
5. `docs/level01/14_TASK_TRACKER.md`：本节证据和人工步骤。

兼容性小改：`waypoint_debug.gd`在原4–7起点重置后调用Director开始/跳过，以保留已验收S04入口；`core_loop_test.gd`在测试初始化/重置后显式开始/跳过，原移动、攻击、追逐、返航断言保留。两份handoff、25_PROJECT_MAPPING及DECISIONS同步；新增3份Godot脚本配套`.uid`。完整差异以本机git diff为准。

已实现：INTRO→LEARN→GUARD→WARNING；Enter开始，学习可移动或Enter跳过；守护复用原敌人警报。开场/学习不推进敌人。目标仅变更时订阅更新，无日志刷屏。R重置INTRO，F5重开重新初始化，连接只在ready建立。枚举包含后续phase名称，但F01不开放后续转换；WARNING保持至R/J，不把原演示循环的DISENGAGE/RETURN伪装成关卡后续流程。

快照合同与节点映射见`25_PROJECT_MAPPING.md` F01节；只有阶段/目标/最小学习进度，可序列化，无磁盘存档或角色检查点。J=重置并进入LEARN，K=仅LEARN跳过，L=仅GUARD初始化现有敌人警报，开发入口与说明仅debug构建生效。正式导出运行尚未亲测，UNVERIFIED。

准确自动命令（工程根目录，Godot 4.7.2；定向自动检查在5分钟预算内）：

```powershell
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --editor --import --log-file C:/KAIXIN/the-dark-bite/.godot/f01/import_final.log
# exit 0
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --quit-after 12 --log-file C:/KAIXIN/the-dark-bite/.godot/f01/main.log
# exit 0
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --fixed-fps 60 --script tests/director_test.gd --log-file C:/KAIXIN/the-dark-bite/.godot/f01/director_final.log
# exit 0; 55 checks / 0 failures
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --fixed-fps 60 --script tests/core_loop_test.gd --log-file C:/KAIXIN/the-dark-bite/.godot/f01/core.log
# exit 0; CORE_LOOP_TEST PASS / 0 failures
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --fixed-fps 60 --script tests/waypoints_test.gd --log-file C:/KAIXIN/the-dark-bite/.godot/f01/waypoints.log
# exit 0; 52 checks / 0 failures
git -c safe.directory=C:/KAIXIN/the-dark-bite diff --check
# exit 0
```

最终上述日志无ERROR。首次沙箱import退出0但有证书/用户编辑器设置权限错误，经自动授权的正常Godot环境复核后解除。首次阶段测试因模拟按键未等待派发出现6个断言失败，修正测试等待后通过；布局诊断发现headless默认64×64导致文字折行溢出，定向UI检查显式采用正常桌面1152×648视口后通过。没有把headless布局检查当视觉验收。Python未改，无语法检查项。

适用最小回归：R0导入/启动、键盘/停止/转向、F1和原样文件保护自动检查完成；R2本阶段开场→学习可跳过→警报、原弱敌驱离重复循环及重启已自动检查。R2后续非攻击解决/结算由F03/I01实施，本轮未实现；R1因保留S04调试入口定向复核航点52项，未跑全地形。原S02两项斜墙停滞DEFERRED未改；不扩大调试范围。

F5人工验收（五步，全部 **WAITING_FOR_USER_TEST**）：

1. 停旧游戏释放5055后F5；看开场和当前任务，确认原场景/相机/材质保留、无新增错误。Enter进入LEARN，W/S及A/D试游；离巢试游后应到GUARD。也可第二次Enter跳过学习。
2. F1查看`phase`/`objective`；等待原弱敌进入警报半径，应变WARNING，目标只变一次。F1隐藏后目标仍可见，底部旧区域诊断条与目标不重叠。保持警报10秒检查无持续日志刷屏。
3. 试原W/S进退、A/D转向与松开停止，靠近后Space驱离，再持续过度追逐观察原自主返回；本轮phase仍停WARNING，不提前进入F03后续流程。
4. R应恢复INTRO、母体/敌人初始状态；重复Enter→Enter→R三次，再停止并F5重开，确认phase清零、目标无重复闪变/重复警报音。自动55项已计数单次变化信号，人工不以肉眼替代信号计数。
5. debug运行J→LEARN、K→GUARD、L→WARNING，再按L不能重复推进。F3配合4–7应仍可从原S04测试点自主返航；R回开场。外设/摄像头/声音/真实触觉按原流程另验，均UNVERIFIED。

F01验收1（F5开场/任务/LEARN/GUARD）、验收2（F1阶段/目标不刷屏）、验收3（恢复/重开phase清零且无重复信号）均 **PASS**。风险：窄窗口/字体排版、手操体验和正式导出debug屏蔽需人工验证；自适应扳机/HD Haptics仍未完成。下一步等用户验收并自行提交，不执行F02。

#### F01 快捷键冲突修正（2026-11-04；PASS）

- 用户报告F8退出游戏。输入层根因最可能是本轮开发快捷键与Godot编辑器冲突：F6运行当前场景、F7暂停、F8停止。[Godot官方快捷键表](https://docs.godotengine.org/en/4.6/tutorials/editor/default_key_mapping.html)确认绑定；本机最新godot.log仅有引擎/渲染器信息，无脚本崩溃记录。WARNING已实现，本现象不能作为未实现阶段的正常行为。
- 最小修正：`game_loop.gd`只将三个调试键改J/K/L；`level_director.gd`改显示提示；`director_test.gd`改相同测试输入；两份handoff、本看板和路径映射同步。阶段/警报/场景/外设接口均未改，不需要通过GitHub Desktop回退上一提交。
- 两步原复现（按用户报告，未亲自操作编辑器复现）：①编辑器F5运行；②按F8，项目被停止。此前headless合成输入未覆盖编辑器快捷键截获，本次不再把CLI检查视为这项手工验收通过。
- 两步回归：①F5并聚焦游戏，Enter两次到GUARD后按L，F1应显示WARNING且窗口保持运行；②按J→K→L重复一轮，再按L不重复推进、R回INTRO。两项均**PASS**；编辑器实按及真实外设UNVERIFIED。

本次准确命令（工程根目录；最终日志无ERROR；Python未改）：

```powershell
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --editor --import --log-file C:/KAIXIN/the-dark-bite/.godot/f01/hotkey_import.log
# exit 0
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --quit-after 12 --log-file C:/KAIXIN/the-dark-bite/.godot/f01/hotkey_main.log
# exit 0
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --fixed-fps 60 --script tests/director_test.gd --log-file C:/KAIXIN/the-dark-bite/.godot/f01/hotkey_director.log
# exit 0; 55 checks / 0 failures
git -c safe.directory=C:/KAIXIN/the-dark-bite diff --check
# exit 0
```

### S04 返航与敌人可达路径（2026-11-04；PASS）

用户已验收S03，S02在看板为PASS。本轮起点工作区干净，只执行S04；沿用DECISIONS已有固定航点决定。全部场景、手调Transform/材质/灯光、原输入/反馈/外设文件无diff，无commit/push/依赖变更。

关键修改文件（5项；两份handoff及Godot生成的3份配套`.gd.uid`同步）：

1. `scripts/behavior/mother.gd`：既有RETURN改为分段目标；保持原触发与手动意向、真实碰撞扫掠。
2. `scripts/level01/waypoint_routes.gd`：复用当前地形route_*，补D/F/G/巢口连接及豹岸坡路点，不重建地形。
3. `scripts/level01/waypoint_debug.gd`：跟随原F3，显示路径、下一目标、可达性、断路和独立测试起点。
4. `tests/waypoints_test.gd`：真实母体12次返航、豹双向建议路径、断路/动态阻挡和调试快捷键检查。
5. `docs/level01/14_TASK_TRACKER.md`：本节命令、结果和手测；`docs/AI_HANDOFF.md`/`24_HANDOFF.md`同步交接。

接口在运行时`Main/MotherPlaceholder/Waypoints`内部节点，不序列化到用户场景：`request_path(from:Vector3,to:Vector3,role="mother") -> {ok,reason,points:PackedVector3Array}`，`path_reachable(...) -> bool`调用同一验证，也更新最近调试结果。输入/输出为世界坐标，`anchor("A/D/E/F/G",role)`提供合法候选点；角色为mother/jaguar，未知角色明确失败。没有NavigationRegion，复用terrain中route_b/c/g/e/f/ef/b_branch/c_branch/b_cross，所有连接按角色体积扫掠；无端点连接/断路给出解释性path_unreachable，不瞬移。`disabled_routes`可在Remote Inspector更改；每次查询重验实体碰撞。

母体D/E/F水边/G→A具备西侧B/G出口与东侧C备用组合。12次真实advance回放覆盖正常、断C、断B+G出口三组配置，约7.75–31.83模拟秒，途中无重定位/重叠。停滞5秒最多重规划一次，仍失败保持BLOCKED等待R或显式重试，无自动无限循环；未改RETURN资格条件或实现G04状态机。

豹候选点：F肩部(28,3.521,-48)→(28,-47)→(27,-46)→(27,-45)→(27,-44)→(26,-44)→(24,-44)→F水边(20,-44)→原F支水道→D(-1,0.9,-32)，可反走。Y按现有碰撞地表采样，双向各171点。原F名义Marker落在板根内，选邻近合法肩部，没有挪动原树/Marker。半径0.4球代理、中心离地0.9、坡度0.8、最大台阶0.4是S04建议通行合同；坡岸末端有小台阶，地表采样与实体扫掠共同验证。路线含岸缘浅水连接，**不证明未来动物全陆地行走或实际体型可达**；E04需复测真实运动体/水陆策略。未新增实际美洲豹/AI，旧enemy.gd直接移动的限制未改。

准确自动命令（工程根目录；Godot 4.7.2，五分钟测试预算内）：

```powershell
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --editor --import --log-file C:/KAIXIN/the-dark-bite/.godot/s04/import_final.log
# exit 0
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --quit-after 12 --log-file C:/KAIXIN/the-dark-bite/.godot/s04/main_final.log
# exit 0
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --fixed-fps 60 --script tests/waypoints_test.gd --log-file C:/KAIXIN/the-dark-bite/.godot/s04/waypoints_final.log
# exit 0; 52 checks / 0 failures
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --fixed-fps 60 --script tests/core_loop_test.gd --log-file C:/KAIXIN/the-dark-bite/.godot/s04/core_final.log
# exit 0; PASS / 0 failures
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --fixed-fps 60 --script tests/terrain_test.gd --log-file C:/KAIXIN/the-dark-bite/.godot/s04/terrain.log 2>&1 | Out-File -Encoding utf8 .godot/s04/terrain_console.log
$terrainExit = $LASTEXITCODE
# $terrainExit = 1; 2513 checks / 2 existing failures
git -c safe.directory=C:/KAIXIN/the-dark-bite diff --check
# exit 0
```

前四项最终正常Godot环境日志无ERROR；首次沙箱有证书/编辑器设置目录权限错误，获准正常环境复核后解除。地形回归仍仅原`Held W does not pin on oblique wall: ±0.6`两项失败（S02 DEFERRED），其日志另有沙箱证书噪声；原闭环、支汊、倒退、根木和外围检查保持，不重启无关修复。R0导入/启动/原核心键盘循环、R1通行碰撞自动检查已执行，视觉/镜头/手操仍待人工。Python未改，无语法检查项。日志/临时诊断在忽略目录.godot/s04/，不是运行依赖。

F5人工验收（六步，均 **PASS**）：

1. 停旧运行释放5055，F5；先试原W/S、A/D、Space警报驱离、F1与R，确认原视觉和错误面板无新增异常。看全图只在Remote暂设MainCamera Position=(-0.5,100,-22.5)、Rotation Degrees=(-90,0,0)、Orthogonal、Size=105，不保存相机调整。
2. F3开启原遮挡/区域与新增路径调试；按4从D返回A，按5从E、6从F水边、7从G分别重做。观察青蓝路线、目标编号、return_path_ok=true及根木绕行。数字键会定位新的独立测试起点；路线途中不可穿岸/传送，持续按方向键仍由母体自主返回。
3. 正常配置按0一次关闭B+G出口，再按4/5/6/7比较备用路线；再按0关闭C后重复。两组均应可达并回A，转向/移动不永久卡死；只用数字键开始独立测试，不在返航中拖动角色。
4. 再按0隔离A，按4，应显示return_path_ok=false和path_unreachable，停在D，等待15秒不能无限重试、误报到巢或瞬移。再按0恢复，按4重试。只拔除路网连接，不删除用户场景节点。
5. 确认0已恢复正常，按8预览豹F→D、按9看D→F；建议路径应沿F肩部/现有坡面/岸缘，可达且无直穿根或断崖。这里只预览代理路线，未新增真实豹AI，实际动物实走仍UNVERIFIED。
6. R、F3关闭调试，再做原守护→警报→Space驱离→持续过度追逐→自主返回；停止重开F5确认调试起点/断路不持久化，编辑器原场景无新增保存修改。摄像头/手柄/高级触觉UNVERIFIED。

S04验收1（D/E/G返回绕碰撞）、验收2（豹F↔D建议路线）、验收3（断连接可解释失败无循环）均**PASS**。S04保持WAITING_TEST，等待用户验收并自行Git提交，不提前做下一阶段。

### S03 实景植被补充（2026-11-04；历史交付，用户已验收）

用户补充要求区域差异落实为实际场景布置，而非只有环境数据；据此继续S03，不进入下一阶段。保留上一轮全部未提交工作。本轮只改/新增 **5个文件**：`scenes/level01/cover_dressing.tscn`、`scenes/level01/terrain.tscn`、`docs/AI_HANDOFF.md`、`docs/level01/24_HANDOFF.md`、本看板。未改任何运行脚本、主场景、外设接口或依赖，未commit/push。

**实际场景**：terrain的`Dressing/S03Cover`实例化原生可编辑子场景，内分`B_ShadedChannel`、`G_LeafRefuge`、`D_LogPockets`。B在5处已有岸树上延伸架空枝冠、加密岸边蕨叶，形成断续的水上顶盖；G在2处已有岸树上形成较低密植冠层，并补60片浮叶；D在2处原树/沉木旁补局部枝冠与观察掩体，保留交汇口和两侧绕行空间。C不添加植被，沿用原稀疏岸树与孤立沉木，水道上空保持开放，不改其他区现有树木或材质。

共9处枝冠、45根架空硬枝、82簇岸边蕨叶、60片浮叶。硬枝为与可见柱形匹配的原生CylinderShape，Layer 1+3，最低离水高度约3.38，远高于母体碰撞顶部；岸叶/冠叶/浮叶是软植被视觉，不新设水位阻挡或假隐身碰撞。硬枝增加物理遮挡，低处原根木仍负责身体高度的遮挡；不能把高处树冠理解为任意方向绝对挡视线。叶片使用有间隙的尖叶网格，岸冠不透明、水上冠Alpha=0.24，保留角色观察缝。没有更改太阳/阴影设置，不将视觉树冠等同新增光照或敌人感知系统。

**编辑入口**：打开`cover_dressing.tscn`，按B/G/D组移动各`Tree_XX_Overhang`整体，枝木在`CanopyBough`/`CrownBranch_*`，水上叶在`WaterRoofFronds_*`，岸冠在`BankCrown_*`，岸蕨在`ShoreFern_*`，G浮叶在`FloatingLeaf_*`。Inspector可调位置、缩放、共享材质Alpha；只改某簇请先Make Unique。硬枝修改尺寸须同步Wood和Solid的Mesh/Shape，维持离水净空。子场景内保存了全部资源，无运行时生成器；`.godot/s03_dressing/author.gd`仅为一次性作者脚本，不是运行依赖，不需再次运行。新枝冠以已有TreeBase位置为支撑，手动挪原TreeBase后需同步相应Overhang（supported_by元数据标出来源）；不覆盖人类原树Transform。

**原样证据**：从本轮terrain删去新增的资源引用与S03Cover实例后，与`.godot/s03_dressing/terrain_before.tscn`逐字相同。main SHA256仍为`B027779CDE26656CD2C72BE107E45B5A9BBFA53D4EA9D0AAD05B17CC55339651`；上轮脚本/七区/测试未改，外设接口原样。

**准确自动命令/退出码**（工程根目录；Godot 4.7.2，自动检查在5分钟预算内）：

```powershell
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --editor --import --log-file C:/KAIXIN/the-dark-bite/.godot/s03_dressing/import.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --quit-after 12 --log-file C:/KAIXIN/the-dark-bite/.godot/s03_dressing/main.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --fixed-fps 60 --script tests/cover_test.gd --log-file C:/KAIXIN/the-dark-bite/.godot/s03_dressing/cover.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --fixed-fps 60 --script tests/core_loop_test.gd --log-file C:/KAIXIN/the-dark-bite/.godot/s03_dressing/core.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --fixed-fps 60 --script tests/terrain_test.gd --log-file C:/KAIXIN/the-dark-bite/.godot/s03_dressing/terrain.log 2>&1 | Out-File -Encoding utf8 .godot/s03_dressing/terrain_console.log
$terrainExit = $LASTEXITCODE
Get-Content .godot/s03_dressing/terrain_console.log -Tail 2
exit $terrainExit
```

前四条退出0、无ERROR：cover **1750项/0失败**，core_loop **PASS/0失败**，import/主场景12帧正常。terrain仍 **2513项/2失败/退出1**，只有原±0.6斜墙停滞；主闭环/支汊/倒退/根木碰撞保持，S02失败DEFERRED，不重开修补。Python未改，无语法检查项。`git -c safe.directory=C:/KAIXIN/the-dark-bite diff --check`退出0。

实际隐藏窗口渲染命令如下，分别在新增前、首版和调薄枝冠后运行，均退出0；最终已检查B/C/G/D和俯视PNG。首版水上枝冠太厚，已将叠层5降为4、Alpha从0.48降为0.24，母体观察缝改善；最终实机可读性仍由用户验收。

```powershell
$renderProcess = Start-Process -FilePath 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' -ArgumentList '--path . --script .godot/s03_dressing/render.gd --log-file C:/KAIXIN/the-dark-bite/.godot/s03_dressing/render_after.log' -WindowStyle Hidden -PassThru -Wait
Get-Content .godot/s03_dressing/render_after.log -Tail 7
exit $renderProcess.ExitCode
```

对照图：[B前](../../.godot/s03_dressing/before_b.png) / [B后](../../.godot/s03_dressing/after_b.png)、[C后](../../.godot/s03_dressing/after_c.png)、[G后](../../.godot/s03_dressing/after_g.png)、[D后](../../.godot/s03_dressing/after_d.png)、[全图](../../.godot/s03_dressing/after_overview.png)。截图/作者脚本/副本只在本地忽略目录，不作为版本控制依赖。

**最短F5人工验收（4步，均WAITING_FOR_USER_TEST）**：

1. 停旧游戏，编辑器重载外部修改后F5，F1/F3关闭调试辅助，确认原出生点/镜头/水面/灯光不变。W/S、A/D、Space与R仍可用，无新增报错。
2. 比较B(-25,-17)与C(23,-17)的水面上空：B应看见从两岸伸出的枝冠/密蕨，C应是露天宽水道和稀疏岸植。需查看全图时，只在Remote将MainCamera临时设Position=(-0.5,125,-22.5)、Rotation Degrees=(-90,0,0)、Orthogonal Size=125，不保存镜头。沿上一S03节的实际路线正常进入，不用调试色代替植物差异。
3. G(-27,0)看浮叶/低垂冠，D(-1,-32)看局部沉木植被口袋；正常行进、停车与倒退，确认水下路线未被新枝木堵住，枝叶下仍能判断母体位置/朝向；D仍有可见的开放出口。按F3检查新增高枝/原根木的黄色实体线框，重按恢复视觉。
4. 停止运行打开cover_dressing.tscn，检查B/G/D可独立选中编辑；核对原terrain/main手调Transform保留。重新F5应持久显示植物而不运行作者脚本。若临时手调，验收后自行撤回测试值。

人工闸门：实景隐蔽/开放差异、枝叶下角色可读性、R0/R1手操/编辑持久性全部 **WAITING_FOR_USER_TEST**；摄像头/手柄/高级触觉仍UNVERIFIED。S03总状态WAITING_TEST，未提前做S04/EnemyAI。下面数据层初次交付作为历史记录，当前布置以本节为准。

### S03 环境遮蔽与视线层（2026-11-04；WAITING_TEST）

用户已验收S02并授权本任务。仅执行S03，不执行S04/E01，不重启S02卡角修复。开始工作区干净；保留紧凑版七区、手调Transform/材质/灯光/相机、原硬件/键盘/反馈接口。无commit/push、改依赖或Python。

**数据与调参**：复用七区的Area与semantic_zone脚本，增加Inspector可调的environment_kind（Neutral/CoverZone/ExposureZone）、cover_multiplier、noise_multiplier。B=0.55/0.65，G=0.60/0.60，D=0.75/0.85，C=1.20/1.35，其余及离区=1/1；最低0.05。体积仍是S01包络近似，表示环境对后续发现积累和水声的影响，不保证区内每个位置有实体遮挡，不授予绝对隐身。C增益供后续快游水声使用；本轮未添加速度、NoiseEmitter或敌人感知，不能声称现有敌人已会听声/潜行。

**只读合同**：`Main/GameplayZones.get_exposure_at(world_position: Vector3) -> Dictionary`返回独立的`{zone_id, cover_multiplier, noise_multiplier, occluder_mask}`。不改变母体/current_zone/事件；直接把世界点转至实际Shape局部空间，支持手调位移/旋转/缩放、禁用Shape，不依赖物理入场缓存。重叠沿用优先级/ID裁决，不连乘；离区和R立即恢复。点查询与完整母体探针的边缘可能不同，文字分别显示current_zone和environment。

**实体遮挡/F3**：terrain仅447个有直接可见Mesh的StaticBody增加`collision_layer=5`，保留移动第1层、新增视线第3层（mask=4）；远景/树冠/浮叶不新造碰撞。后续Perception须用此mask实际射线并过滤自身，不只看区域系数。F3仅debug build生效：青蓝CoverZone、橙红ExposureZone、淡灰中性区、黄色实际Shape线框，再按隐藏；线框无碰撞、不保存。F1继续控制两个文字面板，F3空间显示独立。

**变更文件（5组）**：

1. `scripts/level01/gameplay_zones.gd`、`scripts/level01/semantic_zone.gd`：只读查询、环境参数、F3。
2. `scenes/level01/gameplay_zones.tscn`：四区环境数据和调试文字高度；区域Transform不改。
3. `scenes/level01/terrain.tscn`：仅新增447行层标记；移除新增行与任务前副本逐字相同。
4. `tests/cover_test.gd`及UID、`tests/terrain_test.gd`：新专项；旧单项层断言从恰等于1改为同时含移动/视线位（`&5==5`），通行/无重叠/斜墙断言保留。
5. `docs/AI_HANDOFF.md`、`docs/level01/24_HANDOFF.md`、本看板：进度、命令和人工闸门。

**准确自动命令**（工程根目录，Godot 4.7.2；5分钟测试预算内）：

```powershell
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --editor --import --log-file C:/KAIXIN/the-dark-bite/.godot/s03/import.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --quit-after 12 --log-file C:/KAIXIN/the-dark-bite/.godot/s03/main.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --fixed-fps 60 --script tests/cover_test.gd --log-file C:/KAIXIN/the-dark-bite/.godot/s03/cover.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --fixed-fps 60 --script tests/zones_test.gd --log-file C:/KAIXIN/the-dark-bite/.godot/s03/zones.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --fixed-fps 60 --script tests/core_loop_test.gd --log-file C:/KAIXIN/the-dark-bite/.godot/s03/core.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --fixed-fps 60 --script tests/terrain_test.gd --log-file C:/KAIXIN/the-dark-bite/.godot/s03/terrain.log 2>&1 | Out-File -Encoding utf8 .godot/s03/terrain_console.log
$terrainExit = $LASTEXITCODE
Get-Content .godot/s03/terrain_console.log -Tail 4
Write-Output "EXIT_CODE=$terrainExit"
exit $terrainExit
```

前五条最终退出码均0：import/主场景12帧无ERROR，cover **1660项/0失败**，zones **86项/0失败**，core_loop **PASS/0失败**。cover检查四区系数、查询无副作用/立即离区/重叠/禁用/Transform、Roots/Logs六实体四方向实际射线命中与绕过不命中、B/C无遮挡线非隐身、F3开关/重复键过滤/线框隐藏和R。专项实例UDP端口0，生产5055未改。

terrain通过管道收日志并保存真实Godot退出码：**2513项/2失败/退出1**，仅原±0.6斜墙接侧岸停滞147帧；主闭环、支汊、倒退和实体扫掠保持。不声称地形全绿或卡角已修。首次227失败中225项是旧`collision_layer==1`断言冲突，适配单项层断言后仅剩原2项。首次沙箱import退出0但有证书/设置权限错误，经批准同命令沙箱外复跑解除。Python未改，无语法检查项。

`git -c safe.directory=C:/KAIXIN/the-dark-bite diff --check`退出0。R0/R1软件证据：main SHA256仍为`B027779CDE26656CD2C72BE107E45B5A9BBFA53D4EA9D0AAD05B17CC55339651`；terrain去新增层行后与`.godot/s03/terrain_before.tscn`完全相同。原键盘/攻击/自主返回/F1由core/zones回归覆盖；镜头/手操另验。Git只用命令级safe.directory，无全局配置/分支操作；忽略目录的日志与副本非运行依赖。

**F5人工验收（以下5步均WAITING_FOR_USER_TEST）**：

1. 停旧游戏释放5055，编辑器重载外部修改后F5。出生environment A、cover/noise=1/1，原相机/水面/材质/角色位置不变；W/S、A/D、Space、R可用。F1两次显隐文字；F3两次显隐体积/黄色线框；无新增报错。
2. F3开启，需要全图时仅Remote MainCamera暂设Position=(-0.5,125,-22.5)、Rotation Degrees=(-90,0,0)、Orthogonal Size=125，不保存镜头。R后向西经(-5,0)→(-13,0)→(-18,-5)→(-18,-10)→(-25,-14)到B(-25,-17)，读0.55/0.65；经西支到G(-27,0)读0.60/0.60，回A恢复1/1。坐标为X/Z参考，沿已有水路行走。
3. R后走C，经(5,0)→(15,-1)→(22,-7)→(18,-14)→(25,-21)读1.20/1.35，再经(24,-26)→(17,-32)→D(-1,-32)读0.75/0.85。C为橙红、B/G/D为青蓝；重叠D优先、不叠乘。当前是环境数据，声音/敌人感知留E01，勿用旧敌人反应判定新潜行。
4. 在B/G根和D沉木旁看黄色实际碰撞轮廓，Remote选相应StaticBody确认Layer 1+3；与`cover_test.gd`四方向实射线证据对照，绕木开放角度有差异。B中无遮挡短射线仍可通，不把入区等同消失；敌人视线AI未接入，视觉可读性待人验。
5. 停止运行，检查原main/terrain关键手调Transform/材质/灯光未丢；打开gameplay_zones.tscn看四区Inspector环境参数/原Shape。再次F5确认数据稳定，F3关闭恢复原视觉；临时调参数请自行撤回，不把Remote镜头保存到主场景。

| S03人工闸门 | 状态 |
|---|---|
| F3区分隐蔽/开放区域；离区数值恢复 | PASS |
| 根系实际挡射线；无遮挡时不绝对隐身 | PASS |
| 用户手调场景Transform未丢 | PASS |

风险/UNVERIFIED：S02两项卡角仍DEFERRED，原enemy直接移动/距离反应保持；本任务不证明敌人潜行或全图RETURN。包络体积近似、实际镜头/走图/编辑重开、摄像头/手柄仍待人测，高级触觉未新增。等待S03验收，不提前执行下一编号任务。

### S02 用户确认通过（2026-11-04；PASS，斜墙已知问题暂缓）

用户明确要求“将任务标记为通过，暂时不再修复”。据此将S02标记PASS，已知斜墙卡角问题记为DEFERRED，停止修补，不自动进入下一阶段。此为用户接受当前任务状态；下方terrain **2513项/2失败/退出1**的历史证据、失败断言与UNVERIFIED设备项均保留，不改写为自动全通过。

本次仅更新本看板、`docs/AI_HANDOFF.md`、`docs/level01/24_HANDOFF.md`，未改代码/场景/测试，无Git提交或回退；文档变更不重跑Godot/Python，`git -c safe.directory=C:/KAIXIN/the-dark-bite diff --check`退出0。后续任务等待用户另行授权。

以下为上轮修补与验证历史：

用户补充主要复现为直行遇到前方斜墙；上轮按该触发修碰撞响应，未推进S03/S04。当时最终terrain 2513项仍有2项失败，达到每问题2次自动修补上限后停止。当前任务状态以本节顶部的用户确认PASS为准，已知失败暂缓。

**根因/证据**：原处理只截短碰撞位移并尝试整段前探方向，缺少接触面的切向响应；窄道中长前探都受阻，即使沿斜墙短移可行也会停。另有角部转身净空问题，当前姿态可放下，但下一帧旋转扩出的角部无空间。

- 镜像角部基线：原1.6×0.55×2.8 Box位于三面窄道前壁，yaw=±0.32；持续W+A/D 45帧，位置仅变约0.0006、yaw仅变约0.0011，4项失败。
- 依用户补充建立7宽窄道，侧岸x=±3.5、斜障碍3.2×2×0.4，左右存在可供原尺寸顺行的缝。以开始时脚本直行W240帧，斜墙±0.25/±0.6弧度四例停滞234–239帧，8项全部失败。基线脚本/开始代码仅存忽略目录`.godot/s02_corner/`。

**五个修改文件**：`scripts/behavior/mother.gd`、`tests/terrain_test.gd`、`docs/AI_HANDOFF.md`、`docs/level01/24_HANDOFF.md`、本看板。保留此前未提交工作；main/terrain与开始备份SHA256一致，视觉/相机/外设/输入接口未改，无依赖/Python/Git操作。

**本轮实现（仍待修完）**：

1. 从接触法线投影原直行意向的切向位移；原朝向可能已转成正对斜墙，不能用它替代原意向。直行安全段与余下滑动段分别经原全尺寸扫掠、起终点重叠检查。
2. 转身角受阻时，尝试低速短退/侧移；只有该位移安全且马上能容纳下一帧转身才提交，单次脱困累计上限`corner_release_distance=0.25`，速度`corner_release_speed=0.8`，Inspector可调。没有缩小Box或放宽穿墙。
3. 裁剪接触位移后预留collision_margin空间，预测让位后的转身也保留余量，减少局部坐标应用后的边界数值问题。
4. 新斜墙四镜像用例、左右角部用例保留失败断言。角部位移改累计路程验证，避免退开再前进时净位移小被误判；原长步长测试由“纵向终点必须停在墙前”改为“未扫掠直线必须被拒绝、实际滑动后不重叠”，因合法绕木滑动可能有纵向进展。原全段碰撞/无重叠断言保留，未调低斜墙停滞标准。

API参考：[Godot PhysicsDirectSpaceState3D](https://docs.godotengine.org/en/stable/classes/class_physicsdirectspacestate3d.html#get-rest-info)：get_rest_info忽略motion，因此查询接触姿态后取normal；只是取法线的查询可探入，实际母体位移仍只提交安全扫掠。

**最终结果/准确命令**（工程根目录）：

```powershell
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --editor --import --log-file C:/KAIXIN/the-dark-bite/.godot/s02_corner/import.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --quit-after 12 --log-file C:/KAIXIN/the-dark-bite/.godot/s02_corner/main.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --script tests/terrain_test.gd --log-file C:/KAIXIN/the-dark-bite/.godot/s02_corner/terrain.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --fixed-fps 60 --script tests/core_loop_test.gd --log-file C:/KAIXIN/the-dark-bite/.godot/s02_corner/core.log
git -c safe.directory=C:/KAIXIN/the-dark-bite diff --check
```

| 检查 | 退出码 | 结果 |
|---|---|---|
| import / 主场景12帧 | 各0 | 无ERROR/WARNING |
| terrain | **1** | **2513 checks / 2 failures**；±0.25斜墙4秒用例通过，±0.6与侧岸交接处仍停滞147帧、未重叠，不能称已解决直行斜墙 |
| core_loop | 0 | PASS/0 failures，原键盘/分支/守护/返回保持 |
| diff --check | 0 | 无空白错误 |

左右角部转身净空用例通过；原自动绕木/防掉头/选向/死路S退出/外围/路线保持通过，主闭环73.30s/61.10s、B倒退8.15s（模拟）。terrain日志的两个ERROR为明确保留的斜墙失败；其他最终日志无ERROR/WARNING。首轮滑动后仍有浅角停滞；两次有界修补分别增加接触余量、改按原意向投影/探测法线，最终仍未全过，依规则停止。实际Godot命令运行合计小于5分钟；未运行全项目回归。最后只移除诊断打印中的切向详情，没有改变断言/运动代码。

**上轮建议的两步复现+两步回归（历史记录，本轮未重验）**：

1. 在原Main的B/D/C斜岸或斜木前保持W，不按A/D；重点复现前角贴斜面、旁边还有岸体的情况，观察是否沿面移动，以及是否在斜墙末端停住。
2. 贴住后先松W，再分别W+A/W+D；确认是否需要S短退才能重获转身净空。R仅重开用例，不能作为脱困方式。
3. 走A–B–D–E往返与A–C–D–B–G–A，检查选向和松W停止、防穿墙、封闭岸端S退；不以浅角改善代替所有斜墙通过。
4. A内演示警报→Space驱离→过度追逐→自主返回，检查F1/相机及原外设流程。

大角斜墙末端与侧岸同时接触的已知约束现为DEFERRED；按用户决定不继续修复。S02为PASS，不自动提交、回退或恢复文件；开始脚本/测试副本留在`.godot/s02_corner/`。硬件与未亲自执行的F5操作仍UNVERIFIED，不将状态更新表述为新的实测证据。

### S02 避障强度/岔路选向修复（2026-11-04；历史记录，当前自动失败见上节）

用户反馈窄处自动掉头、岔路难以选向，本轮仅收紧S02母体运动修正。已读AGENTS.md与当前交接，保留开始时五个未提交文件的改动；不改场景、外设、阶段逻辑或后续导航。

**根因/复现**：旧`_avoid_heading`不检查相对新意向的角差就优先复用，新的连续转向也不会立即清掉旧绕行目标；自动身体转向没有相对整次绕行原意向的上限。隔离物理用例保留之前绕行状态来模拟临近岔路改变意向：旧方向在新意向背后时可被选中，按A/D或连续turn=±0.25时仍被旧方向压制。基线 **2497项/5失败/退出1**：1项反向旧目标、4项连续选向失败；已有确认分支接口两个用例基线即通过，未将它们记作新复现。

**五个修改文件**：`scripts/behavior/mother.gd`、`tests/terrain_test.gd`、`docs/AI_HANDOFF.md`、`docs/level01/24_HANDOFF.md`、本看板。

- 新增`avoidance_turn_limit=0.8`弧度（约46°，Inspector 0.1–1.5）：限制自动身体朝向相对本次绕行意向的修正；安全侧划方向仍可横向，不允许复用落在新意向后方的旧目标。玩家明确转向和既有自主RETURN仍能改变意向。
- 明确连续转向超过`turn_intent_threshold=0.1`（Inspector 0.01–0.5）立即清掉旧绕行目标，以新输入一侧优先；先试该侧最小可行角度，所选侧均不安全时仍保留局部安全决策。
- 玩家选向期间用原`look_ahead=1.5`预判，避免2.7m远处另一支岸壁压过近处选向；直行仍保留提前探测。选定分支方向变化也清旧目标。
- 基础速度/尺寸/硬件Intent/API、真实全段扫掠/终点重叠、提前避障与真正受阻才侧划均保留。不新接岔路识别或航点，仍通过原键盘/连续turn与既有分支接口传意向。

**最终自动结果**：terrain **2497 checks/0 failures/退出0**；防旧目标掉头、连续±1/±0.25左右转、确认分支左右选择、无重叠通过。之前持续W正常/贴障起步绕两障碍仍零停滞；死路BLOCKED/S退出、四根木/长步长/外围/双向岔路保持。两主闭环模拟73.30s/61.10s，B倒退8.15s；原core_loop **PASS/0 failures/退出0**。最终import和主场景12帧退出0，四份最终日志无ERROR/WARNING。Python未改；定向自动命令累计运行小于5分钟，没有全项目回归或自动修复循环。

准确命令（工程根目录；以下最终退出码均 **0**）：

```powershell
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --editor --import --log-file C:/KAIXIN/the-dark-bite/.godot/s02_steering/import.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --quit-after 12 --log-file C:/KAIXIN/the-dark-bite/.godot/s02_steering/main.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --script tests/terrain_test.gd --log-file C:/KAIXIN/the-dark-bite/.godot/s02_steering/terrain.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --fixed-fps 60 --script tests/core_loop_test.gd --log-file C:/KAIXIN/the-dark-bite/.godot/s02_steering/core.log
git -c safe.directory=C:/KAIXIN/the-dark-bite diff --check
```

**两步复现/两步回归（F5，全部WAITING_FOR_USER_TEST）**：

1. 原Main F5，到B窄渠/木端处持续W，不按A/D；确认提前避让仍在，但不会由旧避障目标自行转到反向。F1区分AVOID与原有正常RETURN，不能把原守护自主返回当作该问题。
2. 在B与G回接口、B–D旁支口靠近时分别W+A、W+D，必要时松W先转正，比较两侧选向；刚从另一侧绕木后反向选路，确认旧绕行不持续抢方向。连续姿态/摇杆转向手感另测。
3. 持续W正撞/斜擦D沉木与C孤木，含贴障起步；应仍能安全绕开、松W停止，封闭岸端可S退，不恢复穿墙或长时卡死。
4. 走A–B–D–E往返及A–C–D–B–G–A，再演示警报→Space驱离→过度追逐→自主返回；检查B/D镜头与F1无新增错误。

**状态/风险**：F5狭窄空间、真实岔路选向、连续硬件输入及观感仍UNVERIFIED，不以模拟通过代替；对不安全意向仍可能局部避让/停步。`main.tscn`、`terrain.tscn`与本轮开始备份SHA256一致；没有改相机/材质/外设/依赖/核心测试。忽略备份/日志在`.godot/s02_steering/`。无需回退上一提交；本轮继续S02等待人验，未实施S03/S04。

### S02 避障卡死修复（2026-11-04；历史记录，强度与选向修复见上节）

用户反馈一般障碍前仍会卡死，授权继续修复S02。已重读AGENTS.md与BUG_FIX要求，保留开始时五个未提交文件的既有改动；没有执行后续编号任务。

**根因与最短复现**：原母体只试四个较大转角，选定绕行方向后仍按尚未转开的朝向前进，长体型贴障后可能既转不开也走不动。原2476项检查侧重扫掠阻挡/手动S退出，没有验证持续W自行绕过。新增同控制器/同尺寸、x=200隔离物理夹具：两块4×2×1.2普通障碍，分别从z=6和z=2.1朝前持续W；旧运动12秒后分别停在(-0.999,0.35,1.873)、(-0.001,0.35,2.046)，持续停滞618/718帧（退出1，4项失败），明确在运动层复现。

**只改五文件**：`scripts/behavior/mother.gd`、`tests/terrain_test.gd`、`docs/AI_HANDOFF.md`、`docs/level01/24_HANDOFF.md`、本看板。生产修改限原母体小模块；无新依赖/脚本、无架构迁移。开始前脚本/测试及场景副本在忽略目录`.godot/s02_avoidance/`。

- 提前探测距离取max(原look_ahead, 速度×anticipation_seconds, 本帧位移)，默认速度3时由1.5增至2.7；碰撞体尺寸已包含在扫掠内。
- 每侧8档细角度，保留安全绕行方向及原意向朝向，避过后逐渐转回；玩家转向仍可修正意向，松开前进清除局部绕行目标。
- 转弯按夹角降速。优先正常转向前进；仅在转不开或本帧前进将碰撞时，选择当前身体姿态可完整扫掠通过的侧向划水，避让后继续前进。
- 没有安全方向时仍由原安全扫掠截短直行/停步；三面死路保持BLOCKED，S可退。所有位移保留起点、整段扫掠及终点重叠检查，不穿墙。
- Inspector新增`anticipation_seconds=0.9`（0.1–2.0）及`avoidance_min_speed=0.4`（0.1–1.0，转大弯时最低速度比例）；原look_ahead、avoidance_angle、collision_margin、尺寸/基础速度均保留。

**最终结果**：terrain **2486 checks / 0 failures / 退出0**；新增正常接近/贴障起步持续W均能通过两障碍、零停滞帧、无重叠，正常接近首次AVOID在z=4.70（尚未接触）。三面实体死路验证停止/无重叠/S退出。原四根木贴墙、长步长、外围、岔路、两闭环保持；主闭环74.83s/63.40s，B倒退9.53s，均模拟时间。原core_loop **PASS/0 failures/退出0**。最终import/主场景12帧退出0，最终四份日志无ERROR/WARNING；Python未改。测试命令合计运行小于5分钟，未扩大到全仓库回归。

准确命令（工程根目录，以下最终退出码均 **0**）：

```powershell
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --editor --import --log-file C:/KAIXIN/the-dark-bite/.godot/s02_avoidance/import.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --quit-after 12 --log-file C:/KAIXIN/the-dark-bite/.godot/s02_avoidance/main.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --script tests/terrain_test.gd --log-file C:/KAIXIN/the-dark-bite/.godot/s02_avoidance/terrain.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --fixed-fps 60 --script tests/core_loop_test.gd --log-file C:/KAIXIN/the-dark-bite/.godot/s02_avoidance/core.log
git -c safe.directory=C:/KAIXIN/the-dark-bite diff --check
```

过程中新增测试函数插入位置错误导致解析退出1，移回独立函数后取得有效基线。首轮提前避障仍有贴障起步失败；只在转向受阻时优先当前姿态的安全侧划后修复。随后过度优先侧划影响B-D旁支/原追逐RETURN触发，最终限制为真正受阻才侧划，保留原触发语义，未放宽原断言或改核心循环测试。

**两步复现/两步回归（F5，全部WAITING_FOR_USER_TEST）**：

1. 原Main F5，沿C到`Logs/C_LoneSnag`或D两沉木，正面/斜面持续W且不按A/D；观察未碰到前开始转向减速，能自行绕开，之后继续原大致朝向。
2. 在木端附近松W停车，再持续W尝试贴障起步；观察身体转不开时能安全侧划脱困，松开W仍应停下，不能穿木或反复左右抽动。R只用于重开用例，不能当作脱困方式。
3. 走原A–B–D–E往返及A–C–D–B–G–A；在B急弯/窄口检查转向与侧划手感、F1状态及B/D镜头。再演示原警报→Space驱离→持续过度追逐→自主返回。
4. A北尽端或封闭高岸前持续W，确认不穿岸；确无安全方向时停止，S可退出。设备输入/触觉按原流程另验，仍UNVERIFIED。

`main.tscn`、`terrain.tscn`与本轮开始备份SHA256一致；不改相机、灯光、材质、Area、外设接口。保持S02等待人工验收，不需GitHub Desktop回退上一提交。**风险/UNVERIFIED**：更早避让略增加窄渠用时；局部侧划观感/所有真实障碍组合/实机设备仍需人测。悬崖/高岸沿用既有实体碰撞，不声称已新增悬空高度检测；凹地全局绕行、全图RETURN留后续。

### S02 初次交付（2026-11-04；历史记录，卡死修复见上节）

用户已验收S01；仅执行S02。沿用95×75紧凑版与原母体Mesh扫掠，不重建地形，不增加导航/潜行。开始工作区干净；备份/日志在忽略目录`.godot/s02/`。

五个修改文件：`scripts/behavior/mother.gd`、`tests/terrain_test.gd`、`docs/AI_HANDOFF.md`、`docs/level01/24_HANDOFF.md`及本看板。

**根因/修补**：运动层look_ahead=1.5内无替代方向时直接return，会拒绝实际安全步长；拒绝旋转时也拒绝后退。保留自主选向，改为最多10次二分截短受阻步长，拒绝转向仍可沿原朝向退离。每次位移验证起点、整段cast_motion及终点重叠，不通过transform跳墙。新增Inspector `collision_margin=0.01`（0.001–0.1）；原速度3.0、尺寸1.6×0.55×2.8、转向/前探/输入合同保留。

**真实卡点审计**：下表节点相对`Main/TerrainRoot`。两条闭环均未发现需修改地形的断路；现有根木均为第1层StaticBody3D+SolidTrunk/CylinderShape，不重复补形状、不改根缝视觉。

| 路段 | 真实节点 | 结果 |
|---|---|---|
| B急弯/逆行 | `Roots/B_RootFan1/SolidTrunk`、`Roots/B_RootFan2/SolidTrunk`及现有RootChannels岸片 | 路线、B岔路、倒退及结构检查通过；16方向8m取样未取得适合两根的独立水侧接触起点，不冒称贴墙专项通过。 |
| B→D木端 | `Logs/D_WestFallenTrunk/SolidTrunk` | 旧近墙起点X/Z=(-6.43,-28)前探拒绝安全前进；修复后截短接触、S退出。 |
| D→E北木 | `Logs/D_NorthFallenTrunk/SolidTrunk` | 旧起点(0.46,-37.5)同类提前停住；修复及E水边/北环通过。 |
| C孤木 | `Logs/C_LoneSnag/SolidTrunk` | 旧起点(27,-21.79)同类提前停住；修复及C双向/东岔路通过。 |
| B→G→A根障 | `Roots/G_RefugeRoot/SolidTrunk` | 旧起点(-29,1.65)同类提前停住；修复后接触、后退通过。 |

贴墙专项临时将avoidance_angle设0，模拟没有可用替代方向，结束恢复原值0.8；不代表默认避障每种斜擦角度都已人工验证。四个暴露根木各测安全近墙前进、2秒长步长、60帧顶撞无重叠及S退出。各独立用例开始定位；闭环内始终advance传意向，无传送。

**原样保护**：main.tscn SHA256=`B027779CDE26656CD2C72BE107E45B5A9BBFA53D4EA9D0AAD05B17CC55339651`；terrain.tscn=`D6A07F6C901A8CB933CC4DAAEAF5F24B3E4DB527C1D656939EDDD45617E4B867`，均与任务前副本相同。相机/半透明树冠/灯光/材质/七区/外设接口未改；没有新增加速、镜头、依赖、Python或Git提交。B/D长期镜头可读性仍需F5人验。

准确命令（工程根目录，以下最终退出码均 **0**）：

```powershell
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --editor --import --log-file C:/KAIXIN/the-dark-bite/.godot/s02/import.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --quit-after 12 --log-file C:/KAIXIN/the-dark-bite/.godot/s02/main.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --script tests/terrain_test.gd --log-file C:/KAIXIN/the-dark-bite/.godot/s02/terrain.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --fixed-fps 60 --script tests/core_loop_test.gd --log-file C:/KAIXIN/the-dark-bite/.godot/s02/core.log
git -c safe.directory=C:/KAIXIN/the-dark-bite diff --check
```

**最终自动结果**：terrain **2476 checks/0 failures**；A–B–D–E–D–C–A **73.40s**、A–C–D–B–G–A **61.57s**（模拟时间，非人工用时）；B倒退8.25s。原core_loop **PASS/0 failures**，import/主场景12帧退出0；四份最终日志无ERROR/WARNING。R0解析/启动/键盘逻辑与R1通路/实体阻挡有软件证据；未改Python，无语法检查项。实际自动命令耗时小于5分钟。

失败记录：初次沙箱import退出0但证书/编辑器设置权限报错，经申请沙箱外重跑无错。首版新增测试类型推断解析失败退出1，明确Dictionary后运行。旧运动2474项/6失败：4项为提前停住，2项为B根独立取样起点不足，后者明确限定专项覆盖，保留路线/结构检查。首次运动修补出现凸形扫掠clear而终点重叠，补终点检查后通过；无重叠断言未放宽。

**最短F5人工验收（全部UNVERIFIED）**：

1. 停旧游戏释放5055，F5启动原Main。W/S进退、A/D转向、松键停止，R复位、F1显隐；无新增错误。A内按原流程警报→Space驱离→过度追逐→自主返回。
2. A西口沿B到D再到E水边，原路回A：大致X/Z为`(-5,0)→(-18,-5)→(-18,-10)→(-25,-14)→(-25,-20)→(-19,-29)→D(-1,-32)→(-3,-37)→(-10,-41)→E(-10,-47)`。B急弯可松W转正再走，不登E高岸。
3. R后走C到D，再沿B逆行到G回A：`(5,0)→(15,-1)→(22,-7)→(18,-14)→(25,-21)→(24,-26)→(17,-32)→D`；反走B到`(-25,-14)→(-33,-12)→(-34,-5)→G(-27,0)→(-17,3)→(-6,1)→A`。
4. 在B急弯、D两沉木、C孤木与G根障持续顶撞、斜擦、A/D，确认缩短步长/停住而不穿墙；松W转正或S退出。B狭段不要求原地180°，不能必须R/F5才能脱困。
5. 原镜头经过B和D，确认始终可辨母体及朝向；F1看current_zone，再隐藏面板检查遮挡。手感/可读性不能由headless代替。

| 人工闸门 / 本阶段R0–R1 | 状态 |
|---|---|
| 键盘A–B–D–E往返、C可走、D–B–G–A可走 | WAITING_FOR_USER_TEST |
| 根系/沉木不能穿墙、顶撞后可退出 | WAITING_FOR_USER_TEST |
| 原镜头B/D主角与方向可辨，F5/F1无新增错误 | WAITING_FOR_USER_TEST |

**限制**：镜头、每种斜擦角度、实机外设UNVERIFIED；局部安全拒绝移动仍有效。旧enemy穿岸/全图RETURN导航留后续，不实施R2–R4新流程/敌人/守护功能。用户验收S02并自行提交Git后，再授权下一编号任务。

### S01 历史交付（2026-11-04；用户已验收，保留原自动证据）

用户已验收S00C，本轮仅执行`prompts/level01/S01_ZONES.md`；按24_HANDOFF紧凑版锚点落地，没有实施S02及后续任务。

五个主要实现/测试文件（Godot另生成三个脚本`.uid`）：

1. `scenes/main.tscn`：仅新增`7_zones`资源引用及`Main/GameplayZones`实例；原节点/transform/材质/相机/灯光逐行保留。
2. `scenes/level01/gameplay_zones.tscn`：七个原生Area3D、独立BoxShape3D、MotherProbe及只读调试显示。
3. `scripts/level01/gameplay_zones.gd`：跟随真实母体；精确探针身份过滤；对完整重叠集合做差后发送语义事件。
4. `scripts/level01/semantic_zone.gd`：Inspector区域ID/优先级、可选青蓝调试体、尺寸同步。
5. `tests/zones_test.gd`：真实F5场景/物理触发专项；实例UDP端口0，生产5055不改。

另更新`docs/AI_HANDOFF.md`、`24_HANDOFF.md`及本看板。地形、母体行为、game_loop、输入、反馈、UI原脚本、project.godot、Python及依赖均无差异；无commit/push/分支操作。下方S00C节保留历史交付记录，已由用户验收，当前进度以本节与24_HANDOFF为准。

**Inspector与节点**：打开`gameplay_zones.tscn`，各区`CollisionShape3D > Shape > Size`调体积；Area自身`Collision > Mask`调触发层，`zone_priority`调重叠首选。根`mother_path`指向现有母体；`probe_layer=2`与七区mask=2匹配。区layer=0/monitorable=false，不参与母体mask=1实体扫掠。MotherProbe为monitoring=false/monitorable=true/mask=0，Shape尺寸1.6×0.55×2.8，跟随完整global_transform；更换模型时人工同步探针Shape，不改变母体类型/运动。

| 节点 / ID | 中心X/Y/Z | Size X/Y/Z | zone_priority |
|---|---|---|---|
| NestZone / A | -0.5 / 0 / 5 | 22 / 5 / 19 | 40 |
| RootChannelZone / B | -25 / 0 / -17 | 28 / 5 / 36 | 10 |
| OpenWaterZone / C | 21 / 0 / -17 | 30 / 5 / 38 | 10 |
| AmbushZone / D | -1 / 0 / -32 | 40 / 5 / 14 | 20 |
| ThreatBankZone / E | -10 / 1 / -50 | 25 / 8 / 20 | 30 |
| JaguarBankZone / F | 24 / 1.5 / -46 | 24 / 10 / 22 | 30 |
| LeafRefugeZone / G | -27 / 0 / 0 | 24 / 5 / 14 | 30 |

E/F包含岸上锚点和水边接近点，不要求母体登岸。B/C为包络盒，不是地形精确轮廓；连接空段可显示NONE，部分岸体可在体积内，不产生藏身/安全/感知效果。重叠最高优先级胜出，同级按ID字母序，与遍历顺序无关。根信号为`zone_entered(zone_id:String, actor:Node3D)`、`zone_exited(zone_id:String, actor:Node3D)`、`current_zone_changed(previous_zone:String, next_zone:String)`，仅状态变化发出，不逐帧打印。前两者仅传真实母体，其他同层Area/PhysicsBody不会冒充母体。物理重叠缓存有数帧延迟，R/瞬移后等待约3物理帧；专项每定位等待6帧，不验证高速跨越整个体积的连续检测。

默认debug关闭；根`debug_volumes`控制全部，单区`debug_visible`可独立控制。编辑器看单区、运行时Remote看根开关；仅生成无碰撞辅助网格，不保存/重建地图。左下Label显示current_zone/全部overlaps/进出及变化计数，复用原`DebugOverlay.visible`，没有第二套F1输入处理。

**自动结果**：zones_test **86 checks / 0 failures**：A–G实际锚点、E/F水边、B/G及B/D重叠、停留120帧无重复、反转遍历稳定、同层非母体Area/实体留在区内及母体离开、mask/层/禁用Shape、R、debug尺寸/F1文本。原core_loop **PASS / 0 failures**；原terrain_test **2220 checks / 0 failures**，主闭环73.40s/61.58s、B倒退/岔路/北环保持。import、主场景12帧、原镜头渲染均退出0，最终日志无ERROR/WARNING；已查看`.godot/s01/f5.png`与`f1_hidden.png`。R0启动/键盘逻辑/显示、R1原通路/碰撞有软件证据；手操/长期镜头不能以此代替。Python未改，无语法检查项。

准确命令（工程根目录，最终每条退出码 **0**；Godot获准沙箱外串行执行）：

```powershell
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --editor --import --log-file C:/KAIXIN/the-dark-bite/.godot/s01/import.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --quit-after 12 --log-file C:/KAIXIN/the-dark-bite/.godot/s01/main.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --fixed-fps 60 --script tests/zones_test.gd --log-file C:/KAIXIN/the-dark-bite/.godot/s01/zones.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --fixed-fps 60 --script tests/core_loop_test.gd --log-file C:/KAIXIN/the-dark-bite/.godot/s01/core.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --script tests/terrain_test.gd --log-file C:/KAIXIN/the-dark-bite/.godot/s01/terrain.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --path . --script .godot/s01/render.gd --log-file C:/KAIXIN/the-dark-bite/.godot/s01/render.log
git -c safe.directory=C:/KAIXIN/the-dark-bite diff --check
git -c safe.directory=C:/KAIXIN/the-dark-bite diff --exit-code -- scenes/level01/terrain.tscn scripts/behavior scripts/core scripts/input scripts/feedback scripts/ui project.godot
```

失败尝试：首次import虽退出0，但有沙箱证书/设置权限错误和Area原生`priority`命名冲突；改`zone_priority`后获准复跑。一次PowerShell UTF-8 BOM造成场景首行解析失败，改无BOM后import无错。以上不计通过。日志/临时渲染脚本/PNG仅存忽略目录`.godot/s01/`，非运行依赖。

**F5最短人工验收（每项 WAITING_FOR_USER_TEST）**：

1. 停旧游戏释放5055；编辑器重载外部修改后F5，核对母体出生点、相机/灯光/构图与原版一致，左下current_zone=A。F1两次确认两个调试显示一起显隐，错误面板无新增报错。
2. 用W/S进退、A/D转向沿水路A→B(-25,-17)→D(-1,-32)→C(21,-17)→A，逐区看ID。必要时仅在Remote把MainCamera设Position=(-0.5,125,-22.5)、Rotation Degrees=(-90,0,0)、Orthogonal、Size=125，不保存镜头；沿下方S00C弯点走，不直穿岸。
3. B南口(-25,-14)→(-33,-12)→(-34,-5)→G(-27,0)，应为G且overlaps含B,G；松键停2秒，进入/退出/变化计数保持。轻微前后但仍在重叠内，不能无限跳区/刷屏，再经(-17,3)回A；可在Remote GameplayZones开debug_volumes。
4. 沿D–E–F原水边回环到E(-10,-47)、F(20,-44)，分别读E/F，不登高岸；旧敌人经过区域不能改变母体current_zone。非母体同层Area/实体身份排除已有专项证据。
5. 按R等数物理帧应回A；检查停止/转向、原警报/Space驱离及近巢循环。全图RETURN仍仅局部避障，本轮不宣称S04完成；真实声音/摄像头/DualSense实体行为UNVERIFIED。
6. 停游戏打开gameplay_zones.tscn，检查七区独立Shape/mask/zone_priority；临时调Shape尺寸及单区debug_visible，调试体应同步，撤回测试修改。保存重开确认无地图重建；不要同时保存main.tscn。

| 人工闸门 / R0–R1 | 状态 |
|---|---|
| 母体进入A/B/C/D/G，F1 current_zone正确 | PASS |
| 两Area重叠停留无事件无限刷屏 | PASS |
| 构图/相机/灯光/母体出生点未变，F5无新增错误 | PASS |
| 键盘/F1/R/原循环、原水路碰撞、编辑重开 | PASS |

本节为S01历史记录；用户现已验收，表格S01为PASS，最新进度以S02节及24_HANDOFF为准。

### S00C 当前交付（2026-11-04；仅此任务，人工闸门 WAITING_TEST）

**保留与新增**：保留95×75紧凑版219片原岸体与全部原水系/岔路/锚点；逐字验证原资源与原节点均未变（仅stage元数据更新）。`main.tscn` SHA256 `435D44EEF1788B22D4C15634D0E22A3B27CFF29F1D15C2F326F53CCF506F3802` 与任务前备份相同。新增内容均序列化在terrain.tscn内，无运行时生成器、下载、依赖、AI/输入/反馈改动。

- A低水湾/庇护板根落叶，B密集树基/板根与暗水细缝，C宽水面/稀疏树木，D原交叉倒木叠加岛背短木，E破碎泥岸，F高岩岸/暗红外壁，G浮叶/根后暗湾。三处新增泥洲在原实心岛上；蕨叶/落叶/浮叶无碰撞，主要树干/板根/倒木有匹配实体。
- 21段连续可见高岸覆盖外围，底Y=-2.5、外顶7.30…8.69、内顶6.60…7.99；共用接缝顶点，网格为完整三角面，凸碰撞使用同一顶点集。无纯隐形后备墙。原岸坡过渡到高岸，双层错落远林位于实体后方，无碰撞。新增内林树冠Alpha=0.32，实体根岸木不透明。
- F到C东岸原陆地带保留：参考(27,-48)→(37,-48)→(38,-39)→(38,-34)，未铺导航；坡度及动物实际可达性UNVERIFIED。

五个主要修改文件：`scenes/level01/terrain.tscn`、`tests/s00c_boundary_test.gd`（Godot另生成配套.uid）、`docs/AI_HANDOFF.md`、`24_HANDOFF.md`、本看板。原`terrain_test.gd`及生产脚本未改；任务前备份/作者脚本/PNG/日志在忽略目录`.godot/s00c/`，非运行依赖。无commit/push/分支操作。

**实测软件验收**：

| 检查 | 结果与界限 |
|---|---|
| 全外围 | 21段每≤0.2单位采样；21接缝各-0.03/0/+0.03偏移共63探点。Y=-1.4/0.35/2.5/5.8，母体1.6×0.55×2.8及当前敌人1×0.65×1.2代理，yaw=0/0.7/1.5，向外12单位扫掠均阻挡，细射线也命中。排除内陆碰撞，独立验证新增闭环，避免内岸先阻挡造成假通过。 |
| 原岸片接缝 | 333条共边，各端点/四分点/中点共5点，Y=-0.5/0.12，以半径0.002球检查连续实体。有限采样，不宣称数学穷尽全部表面。 |
| 八向高岸滑行 | Y=5.8，原生CharacterBody3D+母体体积，左右各120步move_and_collide后投影余量滑动，均在轮廓内。最大接触点距离0.0010294453，容差0.002含默认0.001安全余量/求解精度，不能写绝对零重叠。 |
| 水路冲击/B/G外支 | 原母体advance，测试实例120u/s（生产3.0），八起点各180帧，逐帧查范围/重叠，均不出图。起点(-10,-47)/(20,-44)/(34,-19)/(22,-7)/(0,2.3)/(-27,0)/(-34,-5)/(-25,-20)；末点原地拒绝外冲，仍可退主渠。 |
| 可见/镜头 | 新增实体VisibleSolid/Solid变换一致；凸体顶点均在实心三角网格中，圆柱半径高度匹配；远林无Collider。B/D六静态近景中心射线无遮挡，原镜头/全图/B俯视/B近景/D近景PNG已看图；长期游玩镜头仍UNVERIFIED。 |
| 专项总计 | S00C_BOUNDARY_CHECK：100559 checks / 0 failures，退出0。 |
| 原空间回归 | terrain_test：2220 checks / 0 failures，退出0；主闭环73.40s/61.58s、岔路/北环/B倒退保持，B抽检3.62495/C8.77878。 |
| 核心/运行 | core_loop PASS/0 failures；import、12帧启动、5视角渲染均退出0，最终日志无ERROR。Python未改，无语法检查项。 |

八向外缘坐标X/Z（实体墙位置，**不是玩家传送点**）：

| 北 | 东北 | 东 | 东南 | 南 | 西南 | 西 | 西北 |
|---|---|---|---|---|---|---|---|
| (-0.50,-59.70) | (36.76,-59.76) | (46.90,-22.50) | (34.61,12.61) | (-0.50,13.65) | (-37.45,14.45) | (-46.70,-22.50) | (-36.92,-58.92) |

中途失败记录：新增D短倒木触及B-D旁支，原回归1失败；缩回(-11,-27)→(-8,-27)泥洲后原测试2220项通过。原生滑行初用相交结果必须为空，微小接触计为失败；实测最大0.0010294453后使用明确0.002接触深度标准，范围判据/生产碰撞/原回归未放松。最初沙箱证书读取错误后获准沙箱外运行；作者PowerShell脚本执行策略阻止的尝试未改场景，随后仅该作者脚本进程使用ExecutionPolicy Bypass。失败尝试不算最终通过证据。

准确命令（工程根目录，以下最终退出码均 **0**）：

```powershell
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --editor --import --log-file C:/KAIXIN/the-dark-bite/.godot/s00c/import.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --quit-after 12 --log-file C:/KAIXIN/the-dark-bite/.godot/s00c/main.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --script tests/s00c_boundary_test.gd --log-file C:/KAIXIN/the-dark-bite/.godot/s00c/boundary.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --script tests/terrain_test.gd --log-file C:/KAIXIN/the-dark-bite/.godot/s00c/terrain_test.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --fixed-fps 60 --script tests/core_loop_test.gd --log-file C:/KAIXIN/the-dark-bite/.godot/s00c/core.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --path . --script .godot/s00c/render.gd --log-file C:/KAIXIN/the-dark-bite/.godot/s00c/render.log
git -c safe.directory=C:/KAIXIN/the-dark-bite diff --check
```

**F5人工验收步骤（待人验证）**：

1. 停旧运行，外部修改提示时重载terrain.tscn，F5确认警报/Space/过度追逐后自主返回；W/S前后、A/D意向转向、R重置、F1面板保持。原相机/灯光不改，先看出生母体/幼体未被树基遮住。
2. **整体俯视**：仅Remote MainCamera设Position=(-0.5,125,-22.5)、Rotation Degrees=(-90,0,0)、Orthogonal、Size=125；看七区标志/B-C宽差/回环/整圈高岸与远景，逐查四角。对照[overview.png](../../.godot/s00c/overview.png)，不保存Remote镜头。
3. **B俯视/近景**：A西口(-5,0)→(-13,0)→(-18,-5)→(-18,-10)→(-25,-14)→(-25,-20)，中段参考(-25.675,-17)。俯视Position=(-25,32,-17)、Rotation=(-90,0,0)、Orthogonal Size=25。近景Perspective、Position=(-25,9,-7)，朝向(-25.675,0.4,-17)，对应Rotation约(-40.63,3.86,0)度。检查树基板根贴岸，冠透明/根实体可读；停车、转向、S退至湾，再经(-20,-24)→(-19,-29)出渠。对照[b_top.png](../../.godot/s00c/b_top.png)、[b_close.png](../../.godot/s00c/b_close.png)。不可恢复卡死或长期遮挡即不通过。
4. **D/C/G闭环**：D(-1,-32)绕原沉木与新增岛背短木两侧；旁支(-19,-29)→(-14,-23)→(-7,-24)→D；C经(17,-32)→(24,-26)→(25,-21)→(18,-14)→(22,-7)→(15,-1)→(5,0)回A。再A→C→D→B→G(-27,0)→(-17,3)→A；撞G外根后S退出。D近景Perspective、Position=(-1,13,-19)、Rotation=(-45,0,0)，对照[d_close.png](../../.godot/s00c/d_close.png)。不用R/F5跳卡点冒充闭环通过。
5. **边界**：在上述路线及北部E(-10,-47)/F水边(20,-44)沿可达岸线往八向直冲/斜擦/倒退，重点B/G外侧假支汊、C东回环和凹口；首先接触必须是可见岸/根/木。外围高墙在厚陆地后，编辑器开View Collision Shapes检查整圈/拼缝，不把自由相机穿墙当角色越界。正常母体不能任意爬上高岸，自动高岸代理已测；未来实际敌人滑行另验。
6. **手调/重开**：停运行，在terrain.tscn选下列实体父节点改Transform，保存、重开、F5检查未自动重建，自行撤回验收改动。B净宽改成对原RootChannels/Shore岸片并同步根；route/width元数据只供审计，不会改渠。编辑后复跑两项地形测试。

手调节点图（全部在TerrainRoot下，Inspector优先改整体父Transform/Scale）：

```text
RootChannels/Shore_*                    B岸片；改网格须同步SolidBank*点
Roots/B_RootFan1、B_RootFan2、G_RefugeRoot 原关键根
Logs/D_WestFallenTrunk、D_NorthFallenTrunk 原D沉木
Dressing/S00C
├─ Escarpment/Rim_00…20                 外缘局部高岸
│  ├─ Solid                            Shape/Points
│  └─ VisibleSolid                     ArrayMesh（与Solid轮廓成对维护）
├─ FloodForest/TreeBase_00…17           内林树基/Trunk/Buttress实体
│  ├─ HighCrown_VisualOnly              树冠材质Alpha0.32/尺寸/位置
│  ├─ FernUnderstory_VisualOnly          蕨叶
│  └─ FloodLitter_*                     落叶
├─ WetlandDetail
│  ├─ FallenTimber_18…21                D/外围新增倒木
│  ├─ MudLens_94…96                     三块泥洲高低/尺寸
│  └─ FloatingLeaf_*                    浮叶位置/尺寸，无碰撞
└─ DistantForest_VisualOnly/Horizon_*    远景树干/双层林冠，无碰撞
```

整体缩放同时作用可见/碰撞；单改Solid或VisibleSolid会错位；改Rim轮廓/宽度须维护相邻共顶点并复跑专项。B没有自动净宽滑杆，实际宽度由岸片与根位置决定。重开持久性仍需人工闸门。

**未完成/UNVERIFIED**：静态实体防逃已测；旧enemy.gd直接改position不查碰撞，实际敌人仍可能穿墙，不能宣称已防逃。后续敌人须通过第1层物理碰撞移动，S04导航范围须与本闭环一致。本轮依用户只做S00C，不实施AI修复/S01七区/S03视线暴露/S04全图RETURN。代理仅当前敌人尺寸，未来泰加蜥/美洲豹需重测；瞬移/高于壁顶/低于壁底不在验证范围。手操、长时镜头、自然衔接审美、编辑保存重开、动物岸坡可达性、外设/高级触觉均UNVERIFIED。S00C人验收后再执行下一授权任务。

以下S00B段落为历史记录，当前状态/证据以本S00C节与24_HANDOFF为准。

T00、S00A 已由用户验收（2026-11-04）。用户随后要求整图缩小至约1/4并重构水系，本轮作为 **S00B紧凑版返工**，WAITING_TEST；未执行S00C/S01。当前地形以紧凑版为准，旧大图坐标/尺寸和下方初版证据仅供历史参考。主场景、母体逻辑、输入、反馈和外设接口保持。

### S00B 紧凑版返工（当前版本，2026-11-04）

- 用户新要求覆盖 `03A_TERRAIN_BUILD.md` / `03_SPACE_BLUEPRINT.md` 中190×150、椭圆外围和旧B/C尺度：外包围改为 **95×75 = 原名义占地25%**，水平距离约减半；不是把母体和所有间隙一起缩半。A保留出生/幼体与旧守护演示净空，其余锚点和水湾重新衔接。本轮仅地形返工，不新增区域触发/敌人/潜行/导航/阶段。
- 不规则偏方外围有21个折点，四角保留大块岸地，取消明显圆环。低岸到内陆逐渐抬升，东北保留岩岸高差；水湾从连续岸地中分出、绕泥洲再汇合。静态地形分219块独立原生可编辑岸片，按Boundary/Banks/Islands/RootChannels分组；主要根木均有第1层StaticBody3D+CollisionShape3D，水面、浅滩和浮叶不阻挡。
- B主路从A西口至D含接近/汇流约64.42长、常规设计宽3.8，两个急弯局部扩大至约5宽；C从A东口至D约68.67长、设计宽7.6。水位下实体岸线抽检B约3.625、C约8.779（C抽检含弯湾扩口，非全渠最小宽）。母体仍1.6×0.55×2.8、速度3.0，未缩角色或提速。
- B有西侧回接岔路及D侧交汇旁支；C有向东绕岛回接的岔路；G连B返A；北岸有E–F水边–D回环。急弯局部回旋湾、浅岸起伏及连续河岸代替旧分离摆块。A北教学湾仍是尽端，不是跳过B/C直达D的通道。
- 新坐标X/Z：A幼体(-0.5,5)、B(-25,-17)、C(21,-17)、D(-1,-32)、E水边(-10,-47)/泥岸标记(-10,-53)、F水边(20,-44)/岩岸标记(27,-48)、G(-27,0)。旧 `anchor_transform` 不再适用于重排布局，直接读Landmarks；区域ID不变。根节点route_*元数据仅记录中心线供审计/测试，修改它不会自动改渠壁。
- 修改仍限5文件：`scenes/level01/terrain.tscn`、`tests/terrain_test.gd`、`docs/AI_HANDOFF.md`、`24_HANDOFF.md`、本看板。保留本轮开始时所有未提交文件副本于忽略目录 `.godot/s00b_compact/`；`main.tscn` SHA256与本轮备份一致。无commit/push、依赖或硬件改动；原母体、相机、灯光和输入/反馈脚本均未修改。
- 正式测试 **2220 checks / 0 failures / 退出0**：主闭环、B/C双向岔路、D交汇旁支、E-F-D回环、B的S倒退、真实母体每帧无重叠、21条外围边/接缝84个入射扫掠、偏方四角、原出生旋转、尺寸/移动/重置、原生可编辑实体。独立用例起点定位；闭环内不传送，始终调用原advance，目标容差0.5；专项UDP端口0，生产仍5055。
- A–B–D–E–D–C–A模拟73.40s，A–C–D–B–G–A模拟61.58s；B/C岔路往返21.30s/25.38s，B倒退8.27s。初版大图主闭环147.70s仅作历史参考：新旧路线及测试驾驶策略不同，不能当作精确实机提速百分比；手感及C/B实际用时差仍待人测。
- 最终import、主场景12帧、核心循环 **PASS/0 failures**、原镜头/俯视/B近景渲染均退出0，日志无ERROR。中间曾误取凸网格线表面产生法线错误，已改为带共边高度/正常三角面的岸坡；旧核心循环曾16失败，定位为A北侧固定演示位置落在新岸上，仅扩回教学湾后原核心测试通过，未放松核心测试或改行为。Python未改，无语法检查项。

准确命令（工程根目录执行，最终退出码均 **0**）：

```powershell
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --editor --import --log-file C:/KAIXIN/the-dark-bite/.godot/s00b_compact/import.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --quit-after 12 --log-file C:/KAIXIN/the-dark-bite/.godot/s00b_compact/main.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --log-file C:/KAIXIN/the-dark-bite/.godot/s00b_compact/terrain_test.log --script tests/terrain_test.gd
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --fixed-fps 60 --script tests/core_loop_test.gd --log-file C:/KAIXIN/the-dark-bite/.godot/s00b_compact/core.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --path . --log-file C:/KAIXIN/the-dark-bite/.godot/s00b_compact/render.log --script .godot/s00b_compact/render.gd
git -c safe.directory=C:/KAIXIN/the-dark-bite diff --check
```

### 紧凑版 F5 人工验收（当前，UNVERIFIED）

1. 停旧游戏，编辑器如提示地形文件外部修改，重新载入terrain.tscn后F5；检查错误面板。W/S进退、A/D转向，F1面板、R回出生点。确认母体/幼体尺寸、原相机/光照保留；先在A湾等警报，Space驱离，尝试持续过度追逐后原自主返回。摄像头/手柄按已有流程另测，未声称高级触觉完成。
2. 检查全图：从原相机看两侧弯渠/回接支汊；如需精查，只在Remote暂设MainCamera position=(-0.5,100,-22.5)、rotation_degrees=(-90,0,0)、Projection=Orthogonal、Size=105。B近景可用(-22,40,-16)、Size=52。不要保存相机修改；原镜头现在取景更远、画面下部留有整图，转向可读性仍需人验收。忽略截图 `.godot/s00b_compact/{overview,f5,b}.png` 可对照，不是运行依赖。
3. **A→B→D→E→D→C→A**：A出西口(-5,0)→(-13,0)→(-18,-5)→(-18,-10)→(-25,-14)→(-25,-20)→(-20,-24)→(-19,-29)→(-9,-33)→D(-1,-32)；再经(-3,-37)、(-10,-41)到E水边(-10,-47)。返回D，经(17,-32)、(24,-26)、(25,-21)、(18,-14)、(22,-7)、(15,-1)、(5,0)反走C回A。沿曲线行走，坐标是大致弯点，不要求贴点急转。
4. **A→C→D→B→G→A**：按步骤3反向C到D，沿B逆行到(-25,-14)岔口，向西经(-33,-12)、(-34,-5)、G(-27,0)、(-17,3)、(-6,1)回A。B两个回旋湾允许停W转正后继续；试S倒退，确认不需R/F5才脱困。
5. **左右真岔路**：B在(-18,-5)转西经(-29,-5)、(-31,-10)回接(-25,-14)，双向各走一次；D旁支从(-19,-29)经(-14,-23)、(-7,-24)回D。C在(22,-7)转东经(31,-11)、(34,-19)、(30,-26)回接(24,-26)，双向各走一次。D绕沉木两端，验证可选路线；E–F水边–D北环可经(3,-48)、(18,-44)、(12,-38)回D，不登F高岸。
6. **卡点/边界/编辑**：重点撞B急弯、C东岔回接口、D木端、G根障，松W转正或S能退出；A北教学湾尽端应能回头。沿方形四边、四角和凹口尝试越界，不能穿岸。在terrain.tscn各组选择单独Shore_*岸片或Roots/Logs障碍，Inspector改Transform；改轮廓需同步Surface网格和SolidBank点，浅滩/浮叶仅视觉。自行撤回测试改动，重开确认没有运行时重生成。

完成：紧凑占地、偏方外围、连续坡岸、蜿蜒双路与可回接岔路、软件闭环和原核心回归。待验收：主观自然衔接/移动节奏、手操卡点/原镜头朝向/编辑持久性及真实外设，均 **UNVERIFIED**。外围采样与手动意向闭环不证明旧敌人碰撞或全图RETURN导航完成；S00C/S01/S03/S04未实施，待用户验收本次返工后再推进。

### S00B 初版交付与自动证据（历史大图，已被紧凑版替代）

- 仅修改5文件：`scenes/level01/terrain.tscn`、`tests/terrain_test.gd`、`docs/AI_HANDOFF.md`、`24_HANDOFF.md`、本看板。开始 HEAD `d5d1cea`，工作区干净；无 commit/push、依赖或外设变更。忽略备份 `.godot/s00b/{terrain_before,main_before}.tscn`。
- 新增 B 连续根岸浅弯、C 双岸宽渠/孤立沉木、D 两根绕行沉木/观察凹湾、G 浮叶/根障/封死短支汊。主要障碍均为第1层 StaticBody3D + CollisionShape3D，网格与碰撞轮廓对应；浮叶无碰撞。物体可独立选中，资源序列化，无运行时生成器。
- 母体宽1.6、长2.8；B主体32.261，X向间距2.500，各段法向净宽2.463–2.497（r=0.8，符合2r+0.45…0.90）。B两端直径6.2柱形净空通过。C常规横向净宽15，孤立木头靠一侧；三截面抽检仍为11–19且超过B四倍。
- `tests/terrain_test.gd` 最终 **449 checks / 0 failures / 退出0**：保留原288项，新增B/C实体净宽、两端回旋空间、两条完整闭环、D两种绕木、B侧擦拒绝重叠/原位反向转正后S恢复、长扫掠不穿根木、可编辑实体结构。闭环内无传送，每帧经原 `advance()` 传意向并查重叠；只有独立用例起点定位。专项UDP端口0，生产仍5055。
- 闭环模拟147.70s / 129.62s，B侧擦后S恢复7.25s。单向脚本停转走点A→B→D→E为67.62s、A→C→D→E为78.75s；**未达到脚本中C快15–30%的初始目标**，不宣称实玩更快。人工用时、B单段20–45s体感及噪声/曝光差异仍 UNVERIFIED；本轮未调整原速度或实现感知/节奏系统。
- 原地形资源前缀、全部原节点文本比对通过（仅stage元数据更新），`main.tscn`与备份SHA256相同。原镜头、俯视及B近景已渲染检查，B根系不盖住通行缝；忽略截图 `.godot/s00b/{f5,overview,b}.png` 非运行依赖。原镜头远处角色较小，转向可读性待人工闸门。

准确命令如下，工作目录 `C:\KAIXIN\the-dark-bite`；最终每条退出码 **0**、日志无ERROR。最初沙箱尝试有证书/用户日志目录权限错误，获准沙箱外复跑后解除；临时审计脚本的离树get_path错误已修正，不计作通过。Python未改，无语法检查项。

```powershell
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --editor --import --log-file C:/KAIXIN/the-dark-bite/.godot/s00b/import.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --quit-after 12 --log-file C:/KAIXIN/the-dark-bite/.godot/s00b/main.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --log-file C:/KAIXIN/the-dark-bite/.godot/s00b/terrain_test.log --script tests/terrain_test.gd
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --fixed-fps 60 --script tests/core_loop_test.gd --log-file C:/KAIXIN/the-dark-bite/.godot/s00b/core.log
& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --path . --log-file C:/KAIXIN/the-dark-bite/.godot/s00b/render.log --script .godot/s00b/render.gd
git -c safe.directory=C:/KAIXIN/the-dark-bite diff --check
```

### S00B F5 人工验收（待测，不是PASS）

1. 停止旧游戏后F5，确认无新增错误；W/S进退、A/D转向、F1显隐、R重置。在原镜头下比较左侧B窄缝/右侧C宽渠，确认能判断母体朝向。全图检查可只在 **Remote** 临时将MainCamera设position=(-0.5,155,-52)、rotation_degrees=(-90,0,0)、Projection=Orthogonal、Size=210；B精查用position=(-47,35,-36)、Size=49。不要保存镜头修改；临时俯视不能替代原镜头闸门。
2. **路线一A→B→D→E，可沿B返回**：坐标均X/Z，北=-Z。从A(0,2.3)先北到(0,-1)，再向西绕A岸唇，经(-18,-1)、(-32,-9)至B入口湾(-46.5,-17)。朝北略偏西入渠，经中段(-48.4,-37)、出口湾(-45,-61)，再经(-41,-65)、(-25,-68)，绕西沉木南端(-12,-73)到D(-2.5,-66)。向北经(-3,-81)至E水边(-15,-89)，**不登E高岸锚点**；返回D后沿B原路回A，检查双向通过。
3. **路线二A→C→D→E，D→C→A返回**：A→(23,-8)→C南口(47.5,-18)，沿宽渠经(45.5,-42)、(47.5,-60)到回环口(49,-70)。向西经(35,-71)，从原岩岸/泥脊连接口(30,-73.5)→(27,-76)→(23,-80)→(10,-82)→(-2.5,-80)入D，接步骤2到E水边。返回D后反走C回A；沿C边缘撞孤立沉木，比较B/C同视角宽度并记录用时。
4. **路线三D→B→G→A**：D绕西沉木南端(-12,-73)，经(-25,-68)、(-41,-65)到B北湾；穿B向南出渠，入口湾向西南到G(-53.5,-9)，绕根障东侧，经(-42,-5)、(-30,0)、(-18,-1)、(0,-1)回A。再完成A–B–D–E–D–C–A、A–C–D–B–G–A两条全闭环，排除单向卡死。
5. **碰撞/恢复**：B中部停车，缓慢A/D侧擦至拒绝旋转，反向转正后S倒退到入口湾；核心段不要求原地180°掉头，两端湾应可掉头。D西沉木另经(-22,-60)、(-10,-59)、(-2.5,-60)绕北面；北沉木经(10,-66)、(11,-74)、(8,-81)、(-3,-81)绕一圈。G约1.1宽根缝应挡住母体，退回主浅湾，不把封死支汊误当返巢出口。
6. **潜在卡点/编辑**：检查B斜身入渠/连续小弯、C-D岩岸口、D木端、A西唇、G假支汊。受阻先停W、转正或S退回开阔湾，不应需R/F5才恢复。停止运行后打开terrain.tscn：RootChannels/B_*RootBank0…7调整成对渠壁Transform（改轮廓同步Surface网格与SolidBank points），Roots/B_*Buttress*调根距，Logs/D_*调沉木；Dressing/G_FloatingLeaf*仅装饰。自行撤回测试调整，确认重开不被重建。

完成：静态地形/碰撞、软件闭环及回归。未完成验收：上述F5手操/镜头/编辑持久性、实际用时差、摄像头/手柄/声音均 **UNVERIFIED**；自适应扳机/HD Haptics仍未接入。旧敌人不查碰撞，RETURN仅局部避障，本轮闭环不证明敌人/自主返航全图可达。S00C/S01/S03/S04未实施；待用户验收S00B后再执行S00C。

- `M1 SPACE`：S01–S04 通过；现有灰盒得到真实的连通和潜行空间，保留用户视觉。
- `M2 FIRST ENCOUNTER`：F01/F02/E01/E02/E03/F03 通过；第一场弱敌遭遇完整且可重玩。
- `M3 SEARCH`：E04 通过；强敌能搜、能失去线索，玩家能脱离。
- `M4 GUARDIANSHIP`：G01–G04 通过；真实守护边界和自主返回。
- `M5 PLAYABLE`：I01/I02/Q01/Q02 通过；完整关卡与结算可玩。

## 关键依赖提示
- 在 T00 前不做任何大场景重构。
- S01–S04 可以逐项执行，不要求同一天完成。
- F03 需等 E02 实现，若顺序导致等待可以先做 F01/F02，再做 E01/E02/E03，最后做 F03。
- Q01 贯穿全程，不要等最后一天才补自动检查。

## 精确的 Agent 任务提示词文件

- `T00`：`prompts/level01/T00_AUDIT.md`
- `S00A`：`prompts/level01/S00A_TERRAIN.md`（后续B/C按用户指定提示执行）
- `S01`：`prompts/level01/S01_ZONES.md`
- `S02`：`prompts/level01/S02_TRAVERSAL.md`
- `S03`：`prompts/level01/S03_COVER.md`
- `S04`：`prompts/level01/S04_WAYPOINTS.md`
- `F01`：`prompts/level01/F01_DIRECTOR.md`
- `F02`：`prompts/level01/F02_WARNING.md`
- `E01`：`prompts/level01/E01_PERCEPTION.md`
- `E02`：`prompts/level01/E02_TEGU.md`
- `E03`：`prompts/level01/E03_ATTACK.md`
- `F03`：`prompts/level01/F03_RESOLVE.md`
- `E04`：`prompts/level01/E04_JAGUAR.md`
- `G01`：`prompts/level01/G01_SAFETY.md`
- `G02`：`prompts/level01/G02_PURSUIT.md`
- `G03`：`prompts/level01/G03_ATTENTION.md`
- `G04`：`prompts/level01/G04_RETURN.md`
- `I01`：`prompts/level01/I01_CHECKPOINT.md`
- `I02`：`prompts/level01/I02_BALANCE.md`
- `Q01`：`prompts/level01/Q01_TEST_AUTOMATION.md`
- `Q02`：`prompts/level01/Q02_FINAL_PLAYTEST.md`
