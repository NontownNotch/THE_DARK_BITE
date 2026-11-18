# 动物系统任务交接

## 当前 P07 — COMPLETE / USER_CONFIRMED（2026-11-18）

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
