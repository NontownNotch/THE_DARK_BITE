# 动物系统任务交接

## 当前 P08 — COMPLETE / USER_CONFIRMED（2026-11-18）

- 用户明确要求记录P08完成，覆盖P08及P08.1–P08.4最终交付；当前以P08.4为实现基线。沿用86/86定向、导入/12帧及9参数校验零错误证据。本次仅登记用户任务级确认，不新增逐画面/硬件实测或数值批准；历史待验/失败记录保留。见[完成确认](TASK_HISTORY.md#p08-complete)。
- 后续攻击及其他动作动画更新，须在同一任务内同步当前范围已接入的实验/预览与实际执行消费者、资源映射、时序/位移/命中/取消/反馈；不得回接旧动画或只更新预览。要求已写入01_AGENT_CONTRACT.md第14条与presentation接口交接；受边界限制的入口列明待同步任务，不擅改Main。
- 本轮纯文档，未改游戏、参数或启动新任务；P09仍NOT_STARTED。停止，等待用户后续编号。

## 历史 P08.4 — 实施/自动验收完成（用户汇总确认见上，2026-11-18）

- 按用户继续减小前/侧/后判定：辅助前距2.2→1.9m、总角110→90°（左右45°）、嘴域半径0.55→0.4m；高度容差同步±0.4m。新增嘴后0.25m限制，同时作用于扇区和球域，拒绝目标中心落在采样嘴位后方过远，修正仅缩球但根扇区仍覆盖嘴后的问题。
- 全P06动作/实际运动路径、遮挡、统一攻击与每口一次保持；原靶尺寸/Main不改。3旧稳定ID调值、1新嘴后ID，具体值PROPOSED/正式UNKNOWN。Inspector仍CombatAdapter.settings。
- 86/86定向、import/12帧exit0，9参数validate0错误/19告警；无自动失败。补嘴后内外边界，区内角调整40°/1.7m；水面测试靶高由容差及轨迹峰值推导，仍证明弧线命中而首尾直线不命中。视觉/手感/硬件UNVERIFIED。
- F6 `scenes/tests/animal_bite_lab.tscn`核前方/侧方进一步收紧、嘴后少量容差与整段运动命中。关键bite_settings/mouth_sweep/animal_bite_test及文档；完整清单/命令见 `logs/agent_workflow/p08_4/summary.json`、commands.log，[历史](TASK_HISTORY.md#p084-rear)。交接/数值视图同步，停止。

## 历史 P08.3 — COMPLETE（实施/自动验收），已由P08.4继续收紧（2026-11-18）

- 按用户“略微减少前方与侧方”，辅助前距2.4→2.2m、总角120→110°（左右各55°）、嘴域半径0.6→0.55m，约缩8.3%；高度容差同步±0.55m。全动作/运动路径/遮挡/统一档位/每口一次保持，靶体和生产Main不改。
- 只改现有3个Resource默认，沿用稳定ID；具体数值PROPOSED，正式UNKNOWN，无新参数/依赖。测试合法角度改为50°区内点，82/82通过，import/12帧exit0；8参数validate0错误/17告警，diff_check通过。画面/手感/硬件UNVERIFIED。
- F6 `scenes/tests/animal_bite_lab.tscn`，核前距和侧向略收窄、整段仍可命中。关键bite_settings/animal_bite_test及文档；清单/命令见 `logs/agent_workflow/p08_3/summary.json`、commands.log，[历史](TASK_HISTORY.md#p083-narrow)。交接与数值视图已同步，停止。

## 历史 P08.2 — COMPLETE（实施/自动验收），已由P08.3微调（2026-11-18）

- 按用户要求，命中窗口改为整个P06动作（当前1.1秒），包含蓄力/咬合/恢复。早期未中继续查询，首个合法目标立即一次hit，整段未中到结束才一次miss；中断/重置与单口单目标/结果保持。下方单impact描述均为历史。
- 嘴域半径0.16→0.6m，并加入前方2.4m/总角120°辅助扇区及±0.6m嘴高容差；不要求精确碰嘴。World沿实际目标与扫掠路径检查，原距离最终上限保持；背后/角外/高度外拒绝。原靶半径0.16m独立保留。3新稳定ID、1旧调值；数值PROPOSED、正式UNKNOWN，Inspector仍CombatAdapter.settings。
- Motor只读导出实际执行路径/tick，低帧水面弧线各段也扫，reset清缓存。P06动画/位移/统一档位保持；生产Main不迁移。
- 自动82/82、旧Combat25/25；覆盖整个窗口、55°宽容命中/75°拒绝、辅助区真实方向隔墙、结束后无伤害、低帧弧线命中但首尾直线不命中，以及原去重/重置/销毁等。导入与12帧exit0。参数8项validate零错误/17未批准或静态提取告警。
- F6 `scenes/tests/animal_bite_lab.tscn`：Space攻击，SurfaceSwim后Space跃起；WASD/TAB/R沿用。人工核侧前方不必贴嘴、动作中后段能命中且结果/主要反馈只计一次。视觉/嘴域观感/手感/硬件UNVERIFIED。
- 主要实现bite_settings/mouth_sweep/bite_adapter/combat_resolver/animal_motor等；完整清单、失败和精确命令见 `logs/agent_workflow/p08_2/summary.json`、commands.log；[累计记录](TASK_HISTORY.md#p082-forgiving)。交接与系统文档/数值视图已同步；停止，不进入P09。

## 历史 P08.1 — COMPLETE（实施/自动验收），已由P08.2扩展（2026-11-18）

- 用户更正已实施：所有当前实验攻击使用P06更新动作；Space按陆地/水面选择charge_lunge / surface_charge_lunge，不再用bite_snap旁路，不分强弱，Shift不选档。下方原P08短咬/强弱说明仅历史。
- AnimationDriver、Motor、Resolver共享原P06 AttackProfile三阶段与映射attack_id。P08从原.15/.18/.45映射为P06现有.3/.2/.6，impact在active_start；统一normal载荷/现有strength=1来源。没有修改P06资源数值或生产默认；正式数值批准状态不变。
- 修复接回Motor时motion.identity未映射导致stale_action；靶点高度由地面顶面+角色半高+嘴偏移推导，避免落地后脱靶。动作中断同tick关闭pending impact。5个原嘴部参数不改，无新参数/依赖。18项参数validate零错误/43设计或静态提取告警，已按目标来源核对。
- 自动55/55，旧Combat25/25；含原强弱输入归一、完整陆地突进、水面跃起选择、阶段同源、身份/取消及既有全部接触边界。首轮54项3失败及修复证据保留。导入/12帧startup退出0；环境证书/编辑器设置告警保留。
- F6 `scenes/tests/animal_bite_lab.tscn`，Space攻击，SurfaceSwim按钮后Space水面攻击，WASD/TAB/R沿用；人工核动画与P06相同、Shift不改档、贴靶反馈只计一次。画面、口腔代理贴合、硬件UNVERIFIED；未接生产Main。
- 主要文件bite_lab/bite_adapter/combat_resolver/animal_bite_test；注册表、公式、系统文档/本计划/AI交接已同步。清单/准确命令见 `logs/agent_workflow/p08_1/summary.json`、`commands.log`；[累计记录](TASK_HISTORY.md#p081-unified)。停止，不启动P09。

## 历史 P08 — COMPLETE（实施/自动验收），已由P08.1修订（2026-11-18）

- 仅执行P08；实际文件清单/准确命令/退出码见 `logs/agent_workflow/p08/summary.json`、`commands.log`，累计见 [P08](TASK_HISTORY.md#p08-bite)。未改Main、分支或资产；无需Blender。
- 新独立入口F6 `scenes/tests/animal_bite_lab.tscn`。WASD接近橙红双Area靶，Space立即短咬，Shift+Space强档，TAB切母体，R重置。只模拟结果/噪声/反馈计数；未替换生命或关卡结果。
- Resolver仍唯一结算，新增默认关闭contact_candidates；保留原impact/强弱/弧/World/旧receive_attack字段。逻辑嘴代理旋转子采样+平移cast+初始重叠，自体全RID排除；候选统一稳定排序、每口一个接受目标。generation桥内校验，旧整数ID跨实验实例和重置单调。
- Inspector唯一新增入口CombatAdapter.settings→`p08_bite_settings.tres`，5稳定ID、F-P08-BITE；原9项默认不改。数值PROPOSED、正式UNKNOWN；嘴位为逻辑代理，真实口腔贴合 **UNVERIFIED**。world mask保留旧5，hurtbox独立Area层。
- 自动51/51：有效/远距/背向/隔墙/初始重叠/快速及旋转扫掠/多hurtbox/目标销毁/低帧跨窗/重复ID/重置旧回调；真实P06骨动画入口首帧颌骨变化、impact前无伤害、同钟及重置均通过。结果/主要反馈各一次；原Combat25/25。
- headless导入exit0；修正首次Variant推断错误后12帧启动exit0，无脚本错误。参数validate 5项0错误/11告警（设计未批/静态提取未支持），源码与定向行为已核；不冒充默认值实测转储。首轮脚本/工具失败保留日志。
- 人工画面/目标贴嘴/整体移动及实体硬件 **UNVERIFIED**：F6核Space立即闭颌且只接触成功计major+1；W/S远离再咬核挥空；R后旧结果不再计数。通过headless不代替视觉确认。
- 无实施阻碍；不扩展连续窗口、抓捕、生产迁移。下一编号P09须另行授权；到此停止。

## 前置 P07 — COMPLETE / USER_CONFIRMED（2026-11-18）

- 用户确认当前 P07 交付完成，覆盖 P07.1–P07.5 最终合并后的范围。沿用最近 77/77 水陆检查及导入、12 帧启动证据。此前失败和未验证项保留为历史，本次无新增视觉或硬件实测。见 [用户确认](TASK_HISTORY.md#p07-complete)。P08 待另行启动。

- P07.5：倒退上岸按尾部方向验证落脚，不掉头。倒退下水遇可支撑的浅水，同一物理帧进入 Wade，实测延迟13→0帧。浮游滞回参数原值保持。77/77，导入与12帧启动通过。画面及硬件 UNVERIFIED。见 [P07.5](TASK_HISTORY.md#p075-reverse) 与 `logs/agent_workflow/p07_5/summary.json`。

- P07.4 修正持续 W 跨水线时被固定低速与原地落脚确认拖慢。接岸取当前前进意向的游速，碰撞后连续接地确认期间继续前进。默认路线实测最低前进速度约 0→2.52 m/s，水陆74/74，导入和12帧退出0。无新参数或默认值修改。F6持续W复核水线手感。画面/设备UNVERIFIED。见 [P07.4](TASK_HISTORY.md#p074-speed) 和 `logs/agent_workflow/p07_4/commands.log`。

- P07.3 修复默认出生点持续按 W 的坡顶绕行和落脚减速。坡面与平台对齐，上岸速度按本帧剩余距离 `distance/dt` 限速。母体固定三盒宽 1.60→0.74 m、长 5.00→2.85 m，按模型参考包络约 0.736×2.837 m 校准 X/Z。Inspector `layout` 可调。Collision 按钮显示三个实际碰撞盒。
- 当前水陆73/73，含一次 W 按下、完成 Bank 并恢复陆地速度。导入及12帧退出0。视觉贴合仍待人工检查。见 [P07.3](TASK_HISTORY.md#p073-shore) 与 `logs/agent_workflow/p07_3/commands.log`。

- P07.2 修正水陆状态不同步、深池底误判支撑、低顶误判岸面，以及上岸后运动受阻。物理求解后提交统一状态，边沿在同一 tick 末尾发出。原值保持，28个参数ID及2个公式已同步证据。
- 实验场母体使用 P06 骨架动画。真实水面高度、浸没率和浮游/脚部支撑权重驱动动画表现。上岸动画追随物理状态。豹与蜥使用分段代理，正式造型及动作归 P09/P10。
- Godot 4.7.2 导入和12帧启动退出0，无脚本错误。水陆71/71、原合同63/63、P06 77/77。覆盖三物种同一路线往返、墙/低顶、母体完成Bank、Bank中移除水体/遇阻/重置。历史失败及证书/编辑器设置告警保留。
- F6 `scenes/tests/animal_water_lab.tscn`，按W上坡再按S退回水，TAB切对象，R重置，V切水体。画面、网格穿插、主关卡及实体硬件 UNVERIFIED。Inspector `water_settings` / `layout` 仍是唯一P07配置。
- 主要文件为 `water_probe.gd`、`water_motor.gd`、`bank_transition.gd`、`water_lab.gd` 和 `animal_water_test.gd`。累计记录见 [TASK_HISTORY.md](TASK_HISTORY.md#p072-water)，清单及命令见 `logs/agent_workflow/p07_2/summary.json`。P08待另行启动。

## 历史 P07.1 — PARTIAL（2026-11-18）

- P05/P06前置已通过；本轮仅P07，未改Main或生产AI水域许可，未切分支/commit/push。旧结论与失败累计见[TASK_HISTORY.md](TASK_HISTORY.md#p071-water)。
- 新入口：F6 `scenes/tests/animal_water_lab.tscn`。W/S前后、A/D转向，TAB物种/实例，R重置，V显式移除/恢复水体；原Lab按钮保留。三物种目前为有形分段代理。
- 已实现：显式水平WaterVolume高度/法线/可未知底部；胸腹盆支撑与浸没率、进入/退出滞回；阻尼竖向浮游/侧向阻力/独立转向、整身碰撞；互补water/IK权重；单次水边沿事件与重置单调ID；Bank落脚/坡度/全身体积/路径验空及碰撞推进初版。
- 唯一Inspector入口：场景water_settings→`p07_water_settings.tres`；layout→`p07_water_lab.tres`。进入>.55持续.15s且无支撑，退出<.35有支撑持续.20s；弹簧18s^-2/竖阻8s^-1/限速1.5m/s、侧阻4s^-1、水速2.6m/s、角速.8rad/s。全为PROPOSED，正式UNKNOWN；28稳定ID/2公式已登记，不改原生产值。
- 自动结果：水陆58项中56通过/2失败（exit1）；原合同63通过（exit0）；headless import与最终实验12帧exit0、最终无脚本错误。参数validate 28项/0错误/58告警；diff新增28；docs_sync预览后只生成world数值区域及INDEX。准确命令/退出码/文件见`logs/agent_workflow/p07/summary.json`及commands.log。
- 未通过：低顶阻挡虽未穿透，但Bank可能重复进入；坡岸自然上岸/下水通过，却未实际触发BankTransition。已做两轮Bank修复，按AGENTS上限停止，不伪报整体通过。类型边界和角点类型解析失败均保留；环境证书/编辑器设置写入及退出RID/ObjectDB告警保留。
- 最终stop清Bank仅启动验证，分支行为UNVERIFIED。三物种完整连续浅滩往返、Bank中途移除/超时/中断、实际母体水面骨动画/足IK、画面/真实设备/触觉均UNVERIFIED；代理权重不等于骨IK完成。
- 人工步骤：中心路线W上坡再S退水观察抖动；TAB三物种核浅水/浮游；左右障碍核头尾/低顶；R/V核状态；重点复现上述Bank失败。画面通过不能代替剩余自动失败。
- 实际新增：water_volume/probe/settings/motor、bank_transition、water_animation_driver、water_lab/config及资源/场景/animal_water_test；同步世界知识库/注册表/交接。完整清单见本地summary。
- 下一补批仍P07.2：修复并实际证明Bank成功/失败恢复；接真实水面母体骨动画与足IK权重；补三物种连续浅滩、Bank中途失效/重置/中断及视觉验收。未授权自动执行P08或其他编号。

## 既有前置结论

- P05 COMPLETE / USER_CONFIRMED；P06基础游泳收口实施/自动通过（37+40），原P06.1/.2用户通过历史保留。原P06入口水仍SIM，P07新入口才显式物理水体。旧STATUS快照见`logs/agent_workflow/p07/status-before.md`；全部累计记录以TASK_HISTORY为准。
