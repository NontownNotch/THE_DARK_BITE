# 动物系统任务交接

## 当前 P15.2 — 自动验收通过，正式 EXE 与人工待验（2026-11-20）

- 恢复实验鳄/豹游泳能力。支撑及贴地吸附使用实际拟合的躯干，J10 对齐兼容母鳄与豹的伏击坐标。无已登记数值改动。P07 77/77，P11 陆 72/72、水 40/40，P13 Windows 82/82，J10 32/32，Main 组合 30/30。已取消的 Main 正向岸线夹具维持 21/22。
- 冷导入 61.17 s。Windows 预设成功输出 PCK；独立包 OpenGL 与 headless Main 12 帧，三物种攻击资源有效。缺正式导出模板，EXE **UNVERIFIED**。K 母鳄 10 秒及三物种坡/水/死亡录像、PCK 和准确命令见 `logs/agent_workflow/p15_2/`。
- [Windows 清单与人工复现](WINDOWS_ACCEPTANCE.md) · [调参与第四物种](MANUAL_TUNING.md) · [署名与资产余项](ATTRIBUTION.md) · [变更与累计结果](TASK_HISTORY.md#p152-close)。逐镜画面、摄像头、实体手柄及触觉待验。只停在 P15。

## 历史 P15.1 — 初测 PARTIAL（2026-11-20）

- F6 `scenes/tests/animal_stress_lab.tscn`。1 鳄、1 豹、4 蜥，Inspector **Tegu land inertia** 切 Baseline/Heavy/Agile。仅实验蜥陆地惯性引用现有加速/制动源。水陆实验新增生成槽 Profile 选择接口。生产配置与体型参数未调。
- Windows 1920×1080 RTX 4060 Laptop，热测帧间隔 P95 5.54 ms，物理回调 5.01 ms，姿态采样 0.43 ms，渲染 GPU 1.45 ms。已有缓存导入与两个场景 12 帧退出 0。Main 组合/蜥/近身 30/20/9 项全过。J09/J11 41/47 项全过。
- P07 47/77、P13 66/82、J10 30/32。水咬 8/34，改动前后的同命令对照失败条目一致。原件与历史结论保留。
- [调参和第四物种](MANUAL_TUNING.md) · [Windows 验收矩阵](WINDOWS_ACCEPTANCE.md) · [资产署名与缺口](ATTRIBUTION.md) · [完整文件清单和拆批](TASK_HISTORY.md#p151-handoff)。命令及退出码 `logs/agent_workflow/p15/commands.log`。
- 初测余项已在 P15.2 分别复验并更新。

## 前置 P14 — AUTO PASS / WAITING_MANUAL（2026-11-19）

- Main 泰加蜥活动倍率 1.35，缩短有效施压与重新接近的等待，撤离卡路后重新规划。实测接近峰值 3.28 m/s、撤离 3.18 m/s，配置上限按母体持续最大移速 4.50 m/s。Main 20/20。[调速验收](TASK_HISTORY.md#p143-tegu-pace)。
- P14.4b 近身核心已接 Main。许可目标能挡停前冲，原闭颌和恢复继续，结算一次命中、一次贴嘴与松口。后退可脱离，新墙仍阻挡。Main 近身 9/9、OpenGL 组合 30/30、P11 72/72、泰加蜥 17/17，导入通过。[最终自动验收](TASK_HISTORY.md#p144-close-contact)。

- 泰加蜥 Main 展示倍率从 1.0 调到 1.3。OpenGL 蒙皮测得蜥 1.573 m、幼体 1.575 m。水面浮游与短扑通过，Main 泰加蜥 17/17、组合 30/30。[尺寸验收](TASK_HISTORY.md#p143-tegu-size)。
- P13 美洲豹坡面已在 Main 的 F 区实测。四足支撑修正均渐入渐出，四条摆动腿保留原片段骨姿，胸盆最大合成倾角约 7.3°。主关卡 headless/OpenGL 各 30/30。[坡面实测](TASK_HISTORY.md#p144-jaguar-slope)。
- P14.4b 同步 P09 比例、脚底、浮姿与追逐路径，接入 P11/P12 确认命中后的贴嘴和松口、浮稳前首击缓存，以及 P13 豹蜥坡面与死亡物理。Main headless/OpenGL 各 27/27，P09 40/40、P11 72/72、P12 25/25。[生产同步](TASK_HISTORY.md#p144-main-parity)。
- P14.4a 修复 P09 豹出生卡住。沿 F 区原观察点到嗅探点，随后自主巡逻。OpenGL 实走约 18 m，组合 16/16、P09 伏击 43/43。[巡逻修复](TASK_HISTORY.md#p144-jaguar-patrol)。
- P14.4a 修复 Main 已开 P09 仍退回旧模型。当前主场景 OpenGL 验证 4 个可见网格、301 骨骼、51 个片段，步态推进，蜥 P10 同时启用。组合 16/16，贴嘴、松口、画面观感和硬件待验。[资源修复](TASK_HISTORY.md#p144-jaguar-model)。
- P14.4a 美洲豹 P09 已接 Main。Inspector `use_jaguar_p09` 默认关，也可用 `-- --main-jaguar-p09`。组合 16/16，旧/新两次伏击 41/41 与 43/43。组合测试覆盖真实弱敌死亡、活体绕过与 B 路实际返航。双角色贴嘴、松口、画面与硬件待验。[接入记录](TASK_HISTORY.md#p144-main-jaguar)。
- P14.3 启动修复。泰加蜥资源缺失时回退到可玩的旧巡逻，已补回短扑与游泳字段。Main 15/15，实际 OpenGL 进入守护通过。[复现与验收](TASK_HISTORY.md#p143-start-crash)。
- 用户取消后续岸线制作与验收。P14.3 泰加蜥已接入，Inspector `use_tegu_p10` 默认关，也可用 `-- --main-tegu-p10`。Main 13/13、旧路线 55/55、实验 137/137 与实图夹具 12/12、母体平面 54/54。覆盖真实水路预警、短扑、退出与受击死亡。画面及硬件待验。[接入记录](TASK_HISTORY.md#p143-main-tegu)。
- P14.2c 岸线试用接入同一个 Main Motor 与 P07 资源，按实际躯干偏移找干地并扫掠吻部。Main 水陆 21/22，夹具倒退实际落干地，正向受吻部净空中止。关闭水陆开关的 P06 54/54，现有开关组合启动及导入 exit 0。实图岸线、被咬反馈、蜥/豹、画面和硬件未验收。[岸线验收](TASK_HISTORY.md#p142c-bank)。
- P14.2c 可选 P07 竖向浮力和 P13 姿态试用已接 Main。Inspector `use_mother_p07_water`、`use_mother_p13_pose`，后者包含前者。Main 20/20、平面 P06 54/54、导入及开启后 12 帧通过。正式岸线、被咬反馈、蜥/豹和画面/硬件仍待验。[验收](TASK_HISTORY.md#p142c-main-water)。
- P14.2b 躯干盒贴合。宽 1.20→1.04 m、长 2.80→1.60 m，后缘局部 Z 从 +1.40 到 -0.15 m。青色盒覆盖躯干核心并留部分前胸在线外，保护实图返航。Main 54/54、旧 Motor 61/61，线框和硬件 **UNVERIFIED**。[验收](TASK_HISTORY.md#p142b-torso-fit)。
- P14.2b 碰撞盒补修。Main P06 身体宽 1.60→1.20 m，两侧各缩 0.20 m。B 可显示青色身体盒和橙色有效吻部探测。Main 50/50、旧 Motor 61/61。线框画面与硬件 **UNVERIFIED**。[验收](TASK_HISTORY.md#p142b-collision-width)。
- P14.2b 自动避障补修。Main P06 用吻盒提前绕墙，转弯扫吻部弧线，已经贴墙可退出。B 返航重规划时沿原躯干盒走完。Main 42/42、旧 Motor 61/61、旧入口 53/53。贴墙网格、返航回退阶段和硬件 **UNVERIFIED**。[验收](TASK_HISTORY.md#p142b-head-avoidance)。
- P14.2b 转向补修。陆地与水面按 Motor 实际角速度连续混入转向片，轻转小弯、重转大弯，转向周期随运动。Main 36/36、P06 动画 40/40、姿态 25/25、豹 909/909。蜥 22 项失败与基线相同，画面及硬件 **UNVERIFIED**。[验收](TASK_HISTORY.md#p142b-adaptive-turn)。
- P14.2b 可见水面补修。母鳄展示 2→2.5 倍。Main 水面实际 -0.135 m，吻端及 Q 喷溅对齐该面，浮姿中心 -0.2175 m。主关卡 26/26；头、背、尾蒙皮在静浮及左右转弯抽样部分露出。实际画面和硬件 **UNVERIFIED**。[记录](TASK_HISTORY.md#p142b-visible-water)。
- P14.2b 尺寸与水线补修。已启用的 Main P06 母鳄展示 1→2 倍。开场实测吻端贴水，逻辑中心水面下 8.25 cm，浅底碰撞限制下沉。Main 21/21，P06 攻击 29/29，旧入口 53/53。实验姿态有两项基线同样失败的转向断言。画面和硬件 **UNVERIFIED**。[补修记录](TASK_HISTORY.md#p142b-mother-waterline)。
- P14.2b。Main 可用 Inspector `use_mother_p06` 或启动参数 `-- --main-mother-p06` 试用骨架母鳄，默认关闭。Space 或双扳机走 P06 同一陆上突咬/水面跃咬及 Main 原 Resolver，Q 水花接入同一骨架。新攻击 15/15，P08 86/86，平面 Motor 61/61，旧路径 53/53，导入及开启后的 Main 12 帧通过。
- 实图开场水面、陆上支撑夹具、弱敌死亡和豹单次伏击均有自动证据。组合实玩、母幼比例、骨骼水线和硬件 **UNVERIFIED**。[攻击验收](TASK_HISTORY.md#p142b-mother-bite)。
- P14.2a 母体平面 Motor 已接 Main。Inspector `use_mother_motor` 默认关，可用 Main 启动参数 `-- --main-mother-motor` 试用。原命名门面继续供镜头、PoseReceiver、区域和攻击读取。唯一位移噪声仍由 GameLoop 产生。
- 新/旧路径实图 61/61 和 53/53。定点从 B 主渠、支渠实际返航，覆盖 T、R 代际、失焦暂停及取消攻击与水花。平面 Motor 的实图验收见 [接入记录](TASK_HISTORY.md#p142a-mother-motor)。
- P14.1 尺寸补修。主关卡两只幼体的展示场景从 1→2.25 倍等比缩放，沿用脚底原点。51/51，导入和 Main 12 帧 exit 0。放大后的落脚、比例和遮挡 **UNVERIFIED**。[补修记录](TASK_HISTORY.md#p141-juvenile-scale)。
- P14.1 幼体展示已接入 Main，自动 45/45。Main Inspector 的 `use_juvenile_visuals` 默认开启，关闭恢复原网格。两实例沿用已确认的 P04 幼体模型和 idle/alert，警报源、巢区、出生节点和母体返航目标沿用原场景。无新增数值。
- 实图定点对照两套外观，原弱敌警报、键盘接近、Resolver 命中至弱敌死亡、J10 合法绕过及 B 水道逐帧返航到 COMPLETE 均通过。T 保留进度，重复 R 保留两只幼体且下一轮警报一次。Godot 导入与 Main 12 帧均 exit 0。
- 画面 **UNVERIFIED**。在 Main 开场完成教学，检查两只幼体的母幼比例、脚底和遮挡。触发原弱敌警报，核对 idle/alert，接近解决威胁后观察自主返航。关闭开关对照，再重复 R。硬件 **UNVERIFIED**，完整人工遍历待验。
- 关键文件 `game_loop.gd`、`juvenile_visual.gd`、`juvenile_visual.tscn`、`main_juvenile_visual_test.gd`。准确命令、环境诊断、完整文件清单在 `logs/agent_workflow/p14_1/`。见 [累计记录](TASK_HISTORY.md#p141-juvenile).
- 余人工全流程、动画观感和实体手柄验收。岸线维持取消。

## 历史 P13 — COMPLETE / USER_CONFIRMED（2026-11-19）

- 用户确认 P13 完成，包含坡道步态、陆地与水面死亡、泰加蜥死亡缩放及激水花动画补修。[确认记录](TASK_HISTORY.md#p13-complete)

- F6 `scenes/tests/animal_terrain_pose_lab.tscn`。数字 7/8/9 选鳄、豹、蜥走同一坡面，W/S 行进、A/D 转向，B 切基线，R 重走。U 后用 IJKL 看向，Y 触发死亡。
- 坡道动作补修。鳄鱼沿 P06 的 0.7 m/s 请求和原步频，上坡实测 0.684 m/s，下坡倒退 0.706–0.707 m/s 且持续播放倒退。豹和蜥的摆动腿保留原骨姿，支撑修正渐入渐出。P13 58/58、P06 姿态 25/25。画面待人工核验，日志 `logs/agent_workflow/p13_gait/`。
- 死亡补修。物理接管保留原骨骼尺度。泰加蜥接管前后均约 0.09623。7/8/9 选物种，N 进水面，Y 等浮游后死亡，R 原场重演。胸、盆、头受原 P07 浮力与阻尼。76/76，导入与 12 帧通过。画面及硬件 UNVERIFIED，日志 `logs/agent_workflow/p13_death_water/`。
- 激水花动画。正式关卡到合规水域按 Q；P13 按 7、N，浮游后 G。SplashEscape 负责蓄势、实际喷溅和回姿相位，原模型压身，骨架版追加胸、颈、尾动作。Main J08 41/41、P13 82/82；画面与硬件 UNVERIFIED。日志 `logs/agent_workflow/p13_splash/`。
- 1–6 是原三组陆地与水面配对，Space 出招。豹只咬鳄，鳄可咬豹与蜥。原动作自动闭颌、短时贴嘴与松软、自动松口，致死命中先显示该段反馈。范围排除 Roll、争夺、独立 Hold 和拖拽。
- Inspector `pose_settings` 控制脚、胸盆、Look、尾和死亡物理。采样在咬合结算之后，Modifier 局部写骨。死亡末帧由胸、盆、头三处限位物理骨接管，重置恢复原碰撞和动画。P13 累计 11 个登记 ID、5 条公式，正式值 UNKNOWN。
- 键位补修后 P13 50/50，包含 7/8/9 的输入事件验证，Godot 4.7.2 导入与 12 帧启动通过。日志 `logs/agent_workflow/p13_keys/`。沿用陆地 72/72、水面 40/40、P12 25/25、J09/J10/J11 41/32/47。参数校验 0 错误、19 提示。既有证书及退出资源诊断保留。
- 人工 **UNVERIFIED**。同路线切换对比脚底滑动、边缘急转与过水；对照三物种死亡形变和贴嘴、松口。尾避障采中心线，自动测试不测网格接触或极端地形全过程。硬件未测。
- 主要入口 `animal_terrain_pose_lab.tscn`、`terrain_pose.gd`、`terrain_leg.gd`、`death_pose.gd`、`p13_terrain_pose.tres`。全量变更和命令在 `logs/agent_workflow/p13/`。[累计验收](TASK_HISTORY.md#p13-terrain-pose)。停止在 P13，P14 待授权。

## 历史 P12 — COMPLETE / USER_CONFIRMED（2026-11-19）

- 用户确认 P12 完成，含伏击与伤害规则、水面输入补修和水面豹→鳄配对。[确认记录](TASK_HISTORY.md#p12-complete)

- F6 `scenes/tests/animal_bite_damage_lab.tscn`。1/2/3 选陆上鳄→蜥、鳄→豹、豹→鳄，4/5/6 选对应水面配对。第 6 组沿用豹原游泳咬击。按 Space 攻击，浮稳前的首次按键会保留至浮稳。2/5 可用 F 切换正面与背面，R 重摆。
- 水面豹→鳄补充通过 40 项水面检查，覆盖实际前冲、一次受理、鳄鱼贴嘴松软和自动松口、遮挡以及恢复陆地配置。P09 动画 909/909、实图 40/40、P11 陆地 72/72、P12 25/25。视觉及硬件仍 UNVERIFIED。[补测记录](TASK_HISTORY.md#p12-jaguar-water)
- 水面输入补修。浮稳前只缓存一击，重摆、切换、失焦或失去实验水域时清理。中断跃咬后，实际浮游接管时清除旧离水标志，允许再出招。水面 32/32、陆地 72/72、P12 25/25。[补测记录](TASK_HISTORY.md#p12-water-input)
- `bite_damage_lab.gd` 将 P11 扫掠接触交原 StealthHealth、MotherReceiver 或 Enemy。同步受理后播放短时被咬；母体计数仅用于诊断。感知沿用原体采样参数，实验射线对准实验地形层。Inspector 继续使用 `reaction_settings`、`collision_fit` 和既有 AttackProfile。
- 新接口 `CombatResolver.is_committing_contact`、`BiteTarget.damage_policy`、`StealthHealth.receive_contact`。结果可区分几何命中被拒和无接触，水花干扰及最后一个干扰采样帧不能授予伏击。没有新数值入口。
- P12 25/25，J09/J10/J11 41/32/47 项全过，P08 86/86，P09 实图 40/40，P11 陆地 72/72、水面 23/23。旧蜥遭遇 31/32，已知 Main 比例断言仍失败。导入及 12 帧 exit 0；P11/P12 退出均报告既有对象泄漏。
- 贴嘴画面、水面实玩及硬件 **UNVERIFIED**。P12 仅调度感知与接收器验收，实地图完整 AI 沿用 P09 实验；生产配对迁移归 P14。停止在 P12。[累计验收](TASK_HISTORY.md#p12-damage-policy)

## 历史 P11 — COMPLETE / USER_CONFIRMED（2026-11-19）

- 用户确认 P11 完成，覆盖双角色咬合、动态受击反馈、碰撞拟合与脱困及水面预设。沿用陆地 72/72、水面 23/23。人工视觉和硬件保持 UNVERIFIED。[确认记录](TASK_HISTORY.md#p11-complete)

- 2026-11-19 水面预设。F6、4 选鳄→蜥，5 选鳄→豹。提示消失后 Space 测跃咬，R 重摆，V 可关水验证释放。水面 23/23，陆地 72/72。画面与硬件待验。[水面验收](TASK_HISTORY.md#p11-water-attacks)
- 2026-11-19 核心接触脱困。允许后退、沿接触面移动及脱离方向的转向，墙体和新核心仍正常阻挡。贴身复现实测后退 0.30 m、转向约 8.9°。P11 72/72，见 [脱困验收](TASK_HISTORY.md#p11-peer-escape)。
- 2026-11-19 动态受击位置。命中同帧，受击模型开始向攻击者当前嘴部位置移动，随后按同 tick 骨姿跟随。近身贴合、远距封顶，阻挡时回到原位。末帧命中只展示一物理帧。P11 67/67，见 [动态位移验收](TASK_HISTORY.md#p11-dynamic-hit)。
- 模型碰撞重拟合已通过。母鳄、豹和蜥各用实际蒙皮拟合的头/身/尾，对地形保留完整碰撞，动物互撞允许进入外层但在对方 65% 水平躯干核心阻挡。Inspector `collision_fit`。当前 61/61，见 [测量与回归](TASK_HISTORY.md#p11-fitted-hulls)。
- 贴身碰撞修正：贴箱时母鳄命中后反馈曾被中断，豹的近身扑击曾在预检拒绝。现合规目标挡停实际前冲，动作钟仍走完，墙和落地检查保持。三组贴身确认一次命中与一次释放，根无穿透。当前 51/51，详见 [碰撞回归](TASK_HISTORY.md#p11-close-contact)。
- P11 独立入口 `scenes/tests/animal_bite_reaction_lab.tscn`。F6，按 1/2/3 选鳄→蜥、鳄→豹、豹→鳄，Space 出招，R 重摆。一次命中自动闭颌、短暂贴嘴/松软摆动、松口。按用户裁定取消独立 Hold、拖拽、争夺、挣脱和 Roll。
- 关键文件为场景、`bite_reaction_coordinator.gd`、`bite_reaction_participant.gd`、`bite_limp_pose.gd`、`p11_bite_reaction.tres`。时钟及轨迹沿用 P06/P09，Resolver 仍唯一确认命中。Coordinator 在同 tick 采样后提交一次开始与释放，双方身份含代际及攻击 ID。Motor 检查展示偏移，不改角色根或碰撞层。
- Inspector 的 `reaction_settings` 是唯一实验入口。三个提案值为反馈最多 0.18 秒、展示偏移最多 0.55 米及局部摆角最多 0.40 弧度。近距净空才贴嘴，容差命中较远时原地松软。晚命中受原动作剩余时间限制。
- P11 37/37，P08 86/86，P09 动画 909/909；Godot 导入和场景 12 帧通过。隔墙、重置、死亡、销毁、失焦、切换、非法介质和一次性事件均有定向证据。豹扑咬样本最小嘴部残差 9.8 cm。
- 人工嘴部贴合、肢体下垂、完整水面配对和硬件均 **UNVERIFIED**。豹沿用 P09 独立地面扑击；P11 未接入真实关卡。见 [累计验收](TASK_HISTORY.md#p11-bite-reaction) 和 `logs/agent_workflow/p11/`。P12 未开始，生产归 P14。

## 历史 P10 — COMPLETE / USER_CONFIRMED（2026-11-18）

- 用户确认 P10 完成，覆盖 P10.1 水线与转向、P10.2 水面短扑和实图遭遇。沿用既有验收范围。[确认记录](TASK_HISTORY.md#p10-complete)

- P10.2 按用户要求收口水面范围，后续不制作上下岸和岸行，已交付的岸陆路径作兼容。新短扑共用原时长和前移曲线；水道转向可合并短距离同向路点，终点仍按原精度抵达。记忆阻挡触发 G→C；真实地图无阻 D→G 警戒/扑击/受压撤离至 E 获确认，全程水面。[验收](TASK_HISTORY.md#p102-tegu-map)
- P10.1 浮游抬高 0.10 m。静浮、直游、左右转共用泳相，嘴尖静浮约高出 12.2 cm，转向序列最低约 10.4 cm。画面和硬件 UNVERIFIED。[验收](TASK_HISTORY.md#p101-tegu-surface)
- 泰加蜥 95 骨、原蒙皮继续使用。现有 27 个动作规格共用 Skeleton、AnimationTree 和动作钟，P07 实验共享动画集。原三片去留、RigMap 和原哈希见 [资产记录](ASSET_MANIFEST.md#p10-当前泰加蜥实验资产2026-11-18)。
- F6 `scenes/tests/tegu_lab.tscn`。N 测原入口选择，U 请求撤离，Space 测短扑靶，K 测受击至死亡，R 重置。TAB 切三只不同朝向/展示尺寸的蜥，2/3 可用 C 与 Enter 选片预览。Inspector 调 `tegu_p10_v1.tres` 的 `gait_metadata.native_clips` / `attack_profile`，嘴域在 CombatAdapter.settings。数值沿用原参数 ID，正式值 UNKNOWN。
- 125 项 P10 定向通过，覆盖真实地图开场浮游巡逻及三个入口候选、净空短扑/隔墙、准备与压力触发、实体到达退出、死亡与重置、三实例隔离。导入及两个入口 12 帧通过，P07/P08/P09 回归 77/86/909 通过，旧入口 35 通过。旧遭遇 31/32，Git 基线 Main 已为 0.002，旧比例断言期待 0.000955。参数 4 项 0 错误/9 提示。
- 最新自动验收为 P10 137/137、实图 12/12、P08 86/86，导入及两个入口 12 帧均通过。完整 G→E 样例已通过，其他地图组合、人工画面/形变和硬件 UNVERIFIED。水面观察 F6 蜥实验，等浮起后 Space，N/U 观察入口与退出，R 重置。生产仍归 P14，当前停止。文件与命令见 `logs/agent_workflow/p10_2/`。

## 历史 P09 — COMPLETE / USER_CONFIRMED（2026-11-18）

- 用户确认 P09 通过，覆盖 P09.1–P09.3 已交付的骨架、动作、扑击和独立关卡 AI 适配，包括浮游巡逻与扑咬修订。[确认记录](TASK_HISTORY.md#p09-complete)。
- 汇总验收沿用既有自动验证。逐项画面、全地图巡逻及硬件没有新增实测记录。生产接入归 P14。

## 历史 P09 — 用户确认前的独立组合技术验收（2026-11-18）

- 浮游巡逻与扑咬：原浮游位置结束观察时选点失败；实验Territory统一投影到原导航表面后选到C区并继续位移。新增 `native_clips.swim_bite` 胸肩收放和前爪划水，实际闭颌仍在Resolver结算帧。当前32片。40关卡、909动作、77水陆、52原巡逻、32原遭遇及三个场景12帧通过。F6关卡，等 `SCENT_CHECK` 后可按T进入水道，待观察结束检查巡逻恢复，再靠近看扑咬。全图巡逻和视觉待验，生产接入仍归P14。[记录](TASK_HISTORY.md#p09-patrol-water-bite)。
- 此前迈步与陆地咬击更新包含起停、原地和行进左右转，以及压低后全身前探。脚步随展示步幅与实际转速。其完整步态和脚底贴合待验。[记录](TASK_HISTORY.md#p09-gait-charge)。
- 尺寸与抬头调整：上一版可见长度7.19m→3.59m，保留碰撞、脚底和基础视觉水线。现用v3直游、转向及静浮四片。静浮嘴部高出水面约8.2cm，实地图水中咬击也保持在水面上。37关卡、830动画、77水陆、导入及三个入口12帧通过。画面待验。[记录](TASK_HISTORY.md#p09-half-head)。
- 尺寸/攻击补修：实验关卡按母鳄当前可见7.19m头尾长度同比放大豹5.0753倍。脚底和水线框定，碰撞规则沿用原尺寸。AI攻击时原Resolver控制咬击时间，实际命中采样咬合标记，水中四肢保留泳姿。35关卡、830豹动画、77水陆、40共享动画、导入和12帧均通过。人工核比例、贴合和攻击观感。[记录](TASK_HISTORY.md#p09-size-bite)。
- 水中追逐补修：原CHASE因实际浮游高度无法附着旧导航；浮游/上岸寻路端点按原导航表面投影，实体、视线及攻击距离继续用实际姿态。v2连续四肢划水分直游与左右转，独立静浮，划水随实际位移/转速。27关卡、830豹动画、77水陆、32旧Encounter通过。动画观感与完整水道人工待验。[记录](TASK_HISTORY.md#p09-swim-chase)。
- 水岸补修：当前豹在原地图水面浮游，沿E路线通过先前岸边受阻段。地面按前后实速、各步态参考速度与混合步幅同步，侧滑不会触发倒走。F6关卡实验，R重置后等SCENT_CHECK，T请求E路线，观察TRAVEL和SurfaceSwim。完整巡逻与Godot视觉待验。[记录](TASK_HISTORY.md#p09-water-gait)。
- 移动补测：关卡实验原出生碰撞受阻，现用F已有观察点朝嗅探点开场，R重播。Motor实体约0.99m后进入SCENT_CHECK，20项组合和788项动作检查通过。修改实验场和适配器，F区原许可不变。长程巡逻仍可受地形/许可阻断，画面UNVERIFIED。[记录](TASK_HISTORY.md#p09-opening-walk)。
- F6 `scenes/tests/jaguar_encounter_lab.tscn`。WASD移动母体，Space攻击，R重置。在真实地图实例中，原Encounter、Perception、Territory、Search、StealthHealth与共享Motor、v3骨架、AnimationTree组合。母体攻击走原结算，豹的实验扑击仍在独立动作场测试。
- 新场景用原Territory许可、实际移动反馈和单tick调度。颈/胸/髋Area随RigMap骨骼，沿用实验受击层与既有身体尺寸派生。新Area可查询，现有潜行结算仍以旧接收接口为准。无新数值入口或正式批准。
- 17项组合检查、788项动作回归、Godot导入与12帧启动通过。确认/失视在净空夹具验证，伏击/硬直/冻结线索和重置在真实地图验证。完整巡逻、视觉与硬件UNVERIFIED。Main未改，未执行P10。
- [续批记录](TASK_HISTORY.md#p09-encounter)及 `logs/agent_workflow/p09_encounter/{summary.json,commands.log}`。

## 历史 P09 — 动作与扑击实验续批

- P09.1技术修正+P09.2动作候选+P09.3独立扑击/原Routine适配已实现并定向验证；完整关卡AI组合/被击区域仍需续核。没有执行P10；Main未改、未建分支或提交。
- v3保留301骨/4网格，参考rest烘焙最大误差1.89e-7局部单位；3舌根随颌、150后喉顶点修正、4足底来自实际网格。v2和原GLB保留，颌眼位移0、舌45°样本约.099m；人工形变待验。
- `jaguar_p09_v1.tres`：27目标动作+完整pounce，39别名仅指向28原生规格；走/快走v2、跑v3、潜行v2，其余v1。最大足目标残差约.000766制作骨架单位；早期候选/失败保留，不当最终视觉批准。
- F6 `scenes/tests/jaguar_animation_lab.tscn`：WASD、Shift跑、Ctrl潜行、Space自动扑击、TAB/Enter选片、H受伤、K死亡、R重置、V基础游泳SIM、N真实Routine平地fixture。实际共享Motor/AnimationTree；P07水陆场豹也同步新资源。原rig诊断入口仍可SPACE/1–3。
- 扑击唯一Profile阶段.25/.4/.45s，累计前移2m/弧高.6m，提案非生产覆盖；预检查起跳/航迹/落点，运行中撞墙取消，落空恢复，接触前不吸附。沿用P08全动作一次结算/normal与World遮挡，嘴偏移由v3牙齿中心减现有身体中心得到。
- JaguarMotionAdapter只发Intent、消费真实到达/受阻/重置；真实routes必须给原Territory.allowed，缺许可拒绝，绕行不授权直走。旧Routine可选反馈分支，原确认/搜索/潜行和路线/阈值/禁水许可未改。当前仅原Routine fixture接新角色，未声称完整Encounter已迁移。
- 3443骨架+788动作/扑击/AI通过；鳄动画40/原攻击29、豹感知43/搜索27/潜行41、水陆77通过。import及两个实验12帧exit0，4Python源经Blender compile通过；证书/水陆退出RID告警保留。首次死亡定格取样过早失败及两轮步幅修正均留档。
- 4新Parameter ID、1关联公式；实现与正式分离，PROPOSED/正式UNKNOWN。唯一Resource入口；P01豹逻辑尺寸仍保留，不随模型暗改。数值视图只生成直接受影响presentation/world/encounters，其余旧参数复用原证据。
- **未完成验收/后续仍P09**：Godot全部动作循环/接缝、肩胯/颌舌/足滑与范围手感人工UNVERIFIED；完整Encounter/Perception/Territory/Search/StealthHealth的新Motor组合与受击区域映射需续核，现有接口回归不冒充新组合全验。地形足IK归P12、生产替换P14、硬件未验。
- Inspector：AnimationSet.native_clips与AttackProfile、CombatAdapter.settings；模型RigMap被动插槽仍待人工贴合。日志/全文件/哈希/命令/截图见`logs/agent_workflow/p09_continue/summary.json`、commands.log；[累计记录](TASK_HISTORY.md#p09-continue)。到此停止，不执行下一编号。
## 历史 P08 — COMPLETE / USER_CONFIRMED（2026-11-18）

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
