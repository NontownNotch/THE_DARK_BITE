# 输入与校准：玩家怎样表达意向

## P 系列设计｜移动、观察和咬击（P05、P06、P08、P12、P14）

- **移动与观察（给设计者）**。W/S 沿动物身体向前或倒退，A/D 转动身体。守护副本按一下 E，母鳄在开阔处原地掉头半圈，遇到障碍会停，按住只转一次。转动镜头可以单独看周围。P05 的相机朝向移动供实验场对照。
- **一套咬击**。主关卡当前骨架母鳄用 Space 或同时按 L2+R2 请求一次咬击，陆上突咬，水面跃咬。按深或按久也走同一套动作。双扳机要松开才能发下一次请求。启用物理水面时，入水尚未浮稳的一次咬击请求会保留至浮稳。
- **甩水花**。Q 和完成摄像头校准后快速左右摇头请求同一个动作，遵守相同水域、准备时间和冷却规则。键盘可以独立演示整关。摄像头识别和手柄手感仍待实机验证。
- **独立浅湾（O02）**。默认键盘。W/S 进退，A/D 转向，E 请求一次快转，Space 咬合，Q 甩水。F2 开摄像头，F3 切 USB 手柄模式。双肩键快转、双扳机咬合。切回焦点后先松键并回中，按住 E 或肩键组合只发一次。键位用于开场排演文案。
- **开场校准（O04）**。完整开场默认启动摄像头模式。摄像头校准并回中后，沿用普通跟随镜头再停五秒，随后切到白木。USB 手柄就绪后切镜。只用键盘时按 F2 切回键盘，再按 Enter 确认。
- **白木接近与咬合（O04）**。按住 W 或低头前进，松键或回中停下。母鳄自行转向，到位后画面暂停。新的双扳机组合或空格会直接发起一次咬合。攻击收招前屏蔽其余操作。
- **浅水甩水教学（O06）**。第 6 幕暂停时只接收新按下的 Q 和已校准的快速摇头。按住的 Q 需要松开后再按。解除暂停的那次输入同时发起甩水。
- **跟随幼体（O06）**。第 7 幕按 W 或低头前进，按 S 后退，两个方向都由母鳄自行对准水道。左右手动转向锁定，可用原键位攻击、快转和甩水。
- **路口左右教学（O07）**。镜头回到母鳄身后时暂停。新的 A/D 或校准后的左右移身解除暂停，并把同方向的输入交给母鳄。已按住的键要松开后再按，已偏向一侧的身体要先回中。

[动作与水面输入验收](../../../docs/TDB_ANIMAL_SYSTEM_PLAN/STATUS.md) · [声画反馈](../feedback/DESIGN.md)

- Document ID: PK-M01-03-DESIGN
- 标题：输入与校准：玩家怎样表达意向
- 文档版本：1.1
- 设计状态：UNKNOWN
- 实现状态：IMPLEMENTED
- 权威状态：当前用户明确原则/源码事实/历史提案分列；不以实现代批准
- 证据来源：本次AGENTS；InputGateway/PoseReceiver/Adapter；CONTROL_SPEC各时期记录
- 最后验证的 Git commit：296df9b2b67526bdf9a038cf0c8d9099790445b5
- 最后验证日期：2026-11-16（文档一致性；数值采样2026-11-15）
- 相关模块：M01-03
- 状态对象：本系统当前原型的功能代码范围；三类文档一致，不以未验收代替代码缺口
- 验证状态：静态核对/隔离键盘启动；现行Python/身体识别/USB均UNVERIFIED

这个系统把身体、手柄和键盘的动作转换为“向左一点”“往前走”“发起攻击”等请求，再交给母体判断。它不直接把母体搬到指定位置。保持键盘可演示是已确认要求；下面具体头肩映射是当前实现，尚无可独立引用的负责人批准原文。

## 当前玩家操作

启动会尝试开启摄像头和手柄模式。头部低/抬的俯仰提供进退，双肩中心左右移动提供转向；不是头部侧歪转向，也不是手柄俯仰进退。头与肩分别校准，某一通道丢失时只清掉对应轴；旧帧过期则全部归零。

W/S 前后、A/D 转向、Space 攻击始终可接管相应动作。F2 切为纯键盘，再按恢复摄像头和手柄。方向键观察镜头。L2 和 R2 同时超过 20% 形成一次请求，两者都回到 10% 以下才能重新触发。兼容输入仍按扳机深度标记旧档位，当前主关卡骨架母鳄统一使用上文的咬击动作。

L1+R1可请求一次180°急转，须双释放才可再触发。开启摄像头并完成校准后，快速左右或右左摆头可请求一次甩水花。Q 也可请求同一动作。母体在水里且动作可用时才会甩出水花。缓慢转头、单向转头和点头都不会触发。摄像头手感待实机验证。

T只重新校准并冻结母体运动，保留位置与关卡进度；敌人和计时仍继续。R是整关重置并重校准。校准后要回中并释放移动键/攻击键/肩键/扳机，避免旧输入突然恢复动作。

## 举例

玩家靠近水道时右肩移出画面：符合严格边缘条件时允许用另一肩和校准宽度估算；两肩都不见、画内遮挡或没有新结果时不会保持旧转向。玩家可立即用A/D接管。相机丢失不会让母体继续用上一条非零身体指令走下去。

~~~mermaid
flowchart LR
  A["新鲜身体/手柄数据"] --> B["校准、质量与时效检查"]
  B --> C["规范意向"]
  K["键盘对应动作"] --> C
  C --> D["母体判断"]
  B -->|过期/失效| Z["对应轴归零并提示"]
~~~

## 边界与未确定

Python负责摄像头原始画面；Godot接UDP数值，另可显示已标注的小预览。镜头观察与母体转向分开。具体阈值、识别可靠性、USB按键映射和手感都未在本轮实机验证；当前电脑的Python环境不可用。历史“手柄俯仰、Shift/Q、甩动”文段不能当今天的操作说明。

<!-- PARAMETER_REGISTRY_GENERATED_BEGIN -->
## 数值档案（单一注册表生成）

整理日期：2026-11-16；历史调查基线296df9b（采样2026-11-15）。后续增量的实际commit、源码哈希、采样日期与验证范围以注册表及COVERAGE_AND_VALIDATION为准，不把调查基线当作所有条目的当前版本。

输入数字决定何时把身体/手柄动作认作意向。门槛更低通常更易触发，但不同轴、校准和失效门槛不能混用；历史手柄进退/甩动参数仍在代码中，当前网关不转发那些动作。

本节仅由[PARAMETERS.json](../../parameters/PARAMETERS.json)生成，禁止在这里另改一份数值。完整27项以上字段（类型、最小/最大、步长、场景节点、行号、依赖、历史、来源、备注）均按Parameter ID查注册表。正式设计值UNKNOWN表示没有独立批准证据；实现值不能自行升级为正式值。

实现状态VERIFIED仅覆盖条目明确记录的验证范围。运行时列汇集不同日期、对象和范围的证据，既有历史隔离INTRO/J01数据，也有后续Jaguar实验台及真实Main组合的隔离检查；必须结合每条runtime_effective_value的context、node、source与scope读取，不能混成单一当前值，也不代表整局动态流程、视觉或硬件通过。OVERRIDDEN表示某些实例有覆盖，须按上下文读，不能全局替换。

### 怎样读表

类别：A玩法，C战斗，E敌人与AI，G移动物理，H场景碰撞动画，I界面/视觉与感官表现，J技术配置，K调试。位置、索引、协议号与文件统计不是通用平衡旋钮。范围如来自export_range只约束Inspector编辑提示，代码另有clamp时才是运行限制。

### 类别 A

| ID／名称／用途 | 默认 → 当前实现 | 运行时有效值 | 单位／范围 | 增大／减小 | 设计／实现状态 |
|---|---|---|---|---|---|
| <a id="par-input-pose_receiver-head_shake_sweep_degrees"></a>**PAR-INPUT-POSE_RECEIVER-HEAD_SHAKE_SWEEP_DEGREES**<br>摇头触发水花的单程偏航差<br>相反方向的两段横摆各自须达到的角差 | 18.0 → 18.0 | 18.0，Main 合成 UDP v3 手势边界通过。摄像头 UNVERIFIED。 | degree<br>1.0…50.0 | ↑每一程需要更大的横摆<br>↓较小的反向横摆即可触发 | PROPOSED / VERIFIED |
| <a id="par-input-pose_receiver-head_shake_window_seconds"></a>**PAR-INPUT-POSE_RECEIVER-HEAD_SHAKE_WINDOW_SECONDS**<br>双向摇头的最长识别窗口<br>用采集时间限制两段相反横摆的总时长 | 0.45 → 0.45 | 0.45，Main 合成 UDP v3 手势边界通过。摄像头 UNVERIFIED。 | s<br>0.1…1.0 | ↑允许动作更慢<br>↓需要更快完成反向横摆 | PROPOSED / VERIFIED |

### 类别 C

| ID／名称／用途 | 默认 → 当前实现 | 运行时有效值 | 单位／范围 | 增大／减小 | 设计／实现状态 |
|---|---|---|---|---|---|
| <a id="par-input-input_gateway-attack_cooldown"></a>**PAR-INPUT-INPUT_GATEWAY-ATTACK_COOLDOWN**<br>攻击冷却<br>配置攻击冷却；适用对象与分支见来源、使用条件和关联公式。 | 0.8 → 0.8 | Main/InputGateway=0.8 | UNKNOWN<br>UNKNOWN | ↑相应动作/更新更迟或更少；与其他阶段总时长同时约束。<br>↓更早/更频繁；不保证能绕过其他冷却或释放门槛。 | UNKNOWN / VERIFIED |
| <a id="par-input-input_gateway-strong_threshold"></a>**PAR-INPUT-INPUT_GATEWAY-STRONG_THRESHOLD**<br>强攻击触发门槛<br>配置强攻击触发门槛；适用对象与分支见来源、使用条件和关联公式。 | 0.85 → 0.85 | Main/InputGateway=0.85 | UNKNOWN<br>0.0…1.0 | ↑抬高对应比较门槛；进入/退出和大于/小于判定不能混同。<br>↓降低比较门槛，可能更易触发或更难退出；详见源码条件。 | UNKNOWN / VERIFIED |
| <a id="par-input-input_gateway-trigger_press"></a>**PAR-INPUT-INPUT_GATEWAY-TRIGGER_PRESS**<br>双扳机触发门槛<br>配置双扳机触发门槛；适用对象与分支见来源、使用条件和关联公式。 | 0.20 → 0.20 | Main/InputGateway=0.2 | UNKNOWN<br>0.0…1.0 | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-input-input_gateway-trigger_release"></a>**PAR-INPUT-INPUT_GATEWAY-TRIGGER_RELEASE**<br>双扳机重新武装门槛<br>配置双扳机重新武装门槛；适用对象与分支见来源、使用条件和关联公式。 | 0.10 → 0.10 | Main/InputGateway=0.1 | UNKNOWN<br>0.0…1.0 | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |

### 类别 E

| ID／名称／用途 | 默认 → 当前实现 | 运行时有效值 | 单位／范围 | 增大／减小 | 设计／实现状态 |
|---|---|---|---|---|---|
| <a id="par-input-input_gateway-opening-quick-turn-key"></a>**PAR-INPUT-INPUT_GATEWAY-OPENING-QUICK-TURN-KEY**<br>开场键盘快转键<br>键盘给出一次快转意向。 | KEY_E → KEY_E | E 启动快转，长按不连发，松按再武装。Q 仍只甩水。 | physical key<br>UNKNOWN | ↑UNKNOWN<br>↓UNKNOWN | PROPOSED / VERIFIED |
| <a id="par-input-input_gateway-splash_key"></a>**PAR-INPUT-INPUT_GATEWAY-SPLASH_KEY**<br>J08水花 splash_key<br>Splash Escape semantic ability / Jaguar targeted disorientation; existing movement and hardware unchanged | 81 → 81 | J08_REAL_MAIN_KEYBOARD_NO_HARDWARE=81; O02 独立浅湾键盘定向=81 | Godot physical Key enum<br>UNKNOWN | ↑See F-J08-SPLASH branch, not uniformly monotonic<br>↓See F-J08-SPLASH runtime bounds | PROPOSED / VERIFIED |

### 类别 J

| ID／名称／用途 | 默认 → 当前实现 | 运行时有效值 | 单位／范围 | 增大／减小 | 设计／实现状态 |
|---|---|---|---|---|---|
| <a id="par-input-dualsense_adapter-calibration_dropout_seconds"></a>**PAR-INPUT-DUALSENSE_ADAPTER-CALIBRATION_DROPOUT_SECONDS**<br>手柄校准失效容忍<br>配置手柄校准失效容忍；适用对象与分支见来源、使用条件和关联公式。 | 0.35 → 0.35 | Main/InputGateway/DualSenseAdapter=0.35 | s<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-input-dualsense_adapter-calibration_pose_tolerance_degrees"></a>**PAR-INPUT-DUALSENSE_ADAPTER-CALIBRATION_POSE_TOLERANCE_DEGREES**<br>手柄中立姿态容差<br>配置手柄中立姿态容差；适用对象与分支见来源、使用条件和关联公式。 | 6.0 → 6.0 | Main/InputGateway/DualSenseAdapter=6.0 | degree<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-input-dualsense_adapter-calibration_seconds"></a>**PAR-INPUT-DUALSENSE_ADAPTER-CALIBRATION_SECONDS**<br>手柄中立校准采样时间<br>配置手柄中立校准采样时间；适用对象与分支见来源、使用条件和关联公式。 | 2.0 → 2.0 | Main/InputGateway/DualSenseAdapter=2.0 | s<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-input-dualsense_adapter-coast_deceleration"></a>**PAR-INPUT-DUALSENSE_ADAPTER-COAST_DECELERATION**<br>历史手柄回中滑停率<br>配置历史手柄回中滑停率；适用对象与分支见来源、使用条件和关联公式。 | 0.35 → 0.35 | Main/InputGateway/DualSenseAdapter=0.35 | 无量纲（含比例/权重/门槛，非全部0–1）<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-input-dualsense_adapter-drive_acceleration"></a>**PAR-INPUT-DUALSENSE_ADAPTER-DRIVE_ACCELERATION**<br>历史手柄催动加速率<br>配置历史手柄催动加速率；适用对象与分支见来源、使用条件和关联公式。 | 0.35 → 0.35 | Main/InputGateway/DualSenseAdapter=0.35 | 无量纲（含比例/权重/门槛，非全部0–1）<br>UNKNOWN | ↑相应速度/变化率/幅度更高；须区分控制输入、角色速度和反馈幅度。<br>↓相应变化更慢/更弱；实际结果还受限幅、状态、碰撞约束。 | UNKNOWN / VERIFIED |
| <a id="par-input-dualsense_adapter-drive_deceleration"></a>**PAR-INPUT-DUALSENSE_ADAPTER-DRIVE_DECELERATION**<br>历史手柄减档减速率<br>配置历史手柄减档减速率；适用对象与分支见来源、使用条件和关联公式。 | 0.55 → 0.55 | Main/InputGateway/DualSenseAdapter=0.55 | 无量纲（含比例/权重/门槛，非全部0–1）<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-input-dualsense_adapter-gait_hysteresis_degrees"></a>**PAR-INPUT-DUALSENSE_ADAPTER-GAIT_HYSTERESIS_DEGREES**<br>历史快慢档回差角<br>配置历史快慢档回差角；适用对象与分支见来源、使用条件和关联公式。 | 3.0 → 3.0 | Main/InputGateway/DualSenseAdapter=3.0 | degree<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-input-dualsense_adapter-gravity_maximum"></a>**PAR-INPUT-DUALSENSE_ADAPTER-GRAVITY_MAXIMUM**<br>手柄有效重力幅度上界<br>配置手柄有效重力幅度上界；适用对象与分支见来源、使用条件和关联公式。 | 12.5 → 12.5 | Main/InputGateway/DualSenseAdapter=12.5 | UNKNOWN<br>UNKNOWN | ↑抬高对应比较门槛；进入/退出和大于/小于判定不能混同。<br>↓降低比较门槛，可能更易触发或更难退出；详见源码条件。 | UNKNOWN / VERIFIED |
| <a id="par-input-dualsense_adapter-gravity_minimum"></a>**PAR-INPUT-DUALSENSE_ADAPTER-GRAVITY_MINIMUM**<br>手柄有效重力幅度下界<br>配置手柄有效重力幅度下界；适用对象与分支见来源、使用条件和关联公式。 | 7.0 → 7.0 | Main/InputGateway/DualSenseAdapter=7.0 | UNKNOWN<br>UNKNOWN | ↑抬高对应比较门槛；进入/退出和大于/小于判定不能混同。<br>↓降低比较门槛，可能更易触发或更难退出；详见源码条件。 | UNKNOWN / VERIFIED |
| <a id="par-input-dualsense_adapter-look_deadzone_degrees"></a>**PAR-INPUT-DUALSENSE_ADAPTER-LOOK_DEADZONE_DEGREES**<br>水平观察角速度死区<br>配置水平观察角速度死区；适用对象与分支见来源、使用条件和关联公式。 | 3.0 → 3.0 | Main/InputGateway/DualSenseAdapter=3.0 | degree<br>1.0…30.0 | ↑抬高对应比较门槛；进入/退出和大于/小于判定不能混同。<br>↓降低比较门槛，可能更易触发或更难退出；详见源码条件。 | UNKNOWN / VERIFIED |
| <a id="par-input-dualsense_adapter-look_full_rate_degrees"></a>**PAR-INPUT-DUALSENSE_ADAPTER-LOOK_FULL_RATE_DEGREES**<br>观察满幅角速度<br>配置观察满幅角速度；适用对象与分支见来源、使用条件和关联公式。 | 90.0 → 90.0 | Main/InputGateway/DualSenseAdapter=90.0 | degree/s<br>30.0…180.0 | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-input-dualsense_adapter-look_pitch_activation_degrees"></a>**PAR-INPUT-DUALSENSE_ADAPTER-LOOK_PITCH_ACTIVATION_DEGREES**<br>垂直观察启动累计角度<br>配置垂直观察启动累计角度；适用对象与分支见来源、使用条件和关联公式。 | 12.0 → 12.0 | Main/InputGateway/DualSenseAdapter=12.0 | degree<br>2.0…25.0 | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-input-dualsense_adapter-look_pitch_confirm_seconds"></a>**PAR-INPUT-DUALSENSE_ADAPTER-LOOK_PITCH_CONFIRM_SECONDS**<br>垂直观察启动确认时间<br>配置垂直观察启动确认时间；适用对象与分支见来源、使用条件和关联公式。 | 0.18 → 0.18 | Main/InputGateway/DualSenseAdapter=0.18 | s<br>0.05…0.4 | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-input-dualsense_adapter-look_pitch_sign"></a>**PAR-INPUT-DUALSENSE_ADAPTER-LOOK_PITCH_SIGN**<br>垂直观察正负号<br>配置垂直观察正负号；适用对象与分支见来源、使用条件和关联公式。 | 1 → 1 | Main/InputGateway/DualSenseAdapter=1 | UNKNOWN<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-input-dualsense_adapter-look_pitch_start_rate"></a>**PAR-INPUT-DUALSENSE_ADAPTER-LOOK_PITCH_START_RATE**<br>垂直观察启动角速度<br>配置垂直观察启动角速度；适用对象与分支见来源、使用条件和关联公式。 | 30.0 → 30.0 | Main/InputGateway/DualSenseAdapter=30.0 | degree/s<br>5.0…60.0 | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-input-dualsense_adapter-look_pitch_stop_rate"></a>**PAR-INPUT-DUALSENSE_ADAPTER-LOOK_PITCH_STOP_RATE**<br>垂直观察停止角速度<br>配置垂直观察停止角速度；适用对象与分支见来源、使用条件和关联公式。 | 15.0 → 15.0 | Main/InputGateway/DualSenseAdapter=15.0 | degree/s<br>1.0…30.0 | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-input-dualsense_adapter-look_sign"></a>**PAR-INPUT-DUALSENSE_ADAPTER-LOOK_SIGN**<br>水平观察正负号<br>配置水平观察正负号；适用对象与分支见来源、使用条件和关联公式。 | 1 → 1 | Main/InputGateway/DualSenseAdapter=1 | UNKNOWN<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-input-dualsense_adapter-maximum_still_gyro"></a>**PAR-INPUT-DUALSENSE_ADAPTER-MAXIMUM_STILL_GYRO**<br>手柄校准最大静止角速度<br>配置手柄校准最大静止角速度；适用对象与分支见来源、使用条件和关联公式。 | 0.35 → 0.35 | Main/InputGateway/DualSenseAdapter=0.35 | UNKNOWN<br>UNKNOWN | ↑抬高对应比较门槛；进入/退出和大于/小于判定不能混同。<br>↓降低比较门槛，可能更易触发或更难退出；详见源码条件。 | UNKNOWN / VERIFIED |
| <a id="par-input-dualsense_adapter-minimum_calibration_samples"></a>**PAR-INPUT-DUALSENSE_ADAPTER-MINIMUM_CALIBRATION_SAMPLES**<br>手柄中立最少样本<br>配置手柄中立最少样本；适用对象与分支见来源、使用条件和关联公式。 | 20 → 20 | Main/InputGateway/DualSenseAdapter=20 | 无量纲（含比例/权重/门槛，非全部0–1）<br>UNKNOWN | ↑抬高对应比较门槛；进入/退出和大于/小于判定不能混同。<br>↓降低比较门槛，可能更易触发或更难退出；详见源码条件。 | UNKNOWN / VERIFIED |
| <a id="par-input-dualsense_adapter-motion_recovery_seconds"></a>**PAR-INPUT-DUALSENSE_ADAPTER-MOTION_RECOVERY_SECONDS**<br>手柄运动重获等待<br>配置手柄运动重获等待；适用对象与分支见来源、使用条件和关联公式。 | 0.12 → 0.12 | Main/InputGateway/DualSenseAdapter=0.12 | s<br>0.0…1.0 | ↑相应动作/更新更迟或更少；与其他阶段总时长同时约束。<br>↓更早/更频繁；不保证能绕过其他冷却或释放门槛。 | UNKNOWN / VERIFIED |
| <a id="par-input-dualsense_adapter-pitch_deadzone_degrees"></a>**PAR-INPUT-DUALSENSE_ADAPTER-PITCH_DEADZONE_DEGREES**<br>历史手柄进退死区角<br>配置历史手柄进退死区角；适用对象与分支见来源、使用条件和关联公式。 | 8.0 → 8.0 | Main/InputGateway/DualSenseAdapter=8.0 | degree<br>UNKNOWN | ↑抬高对应比较门槛；进入/退出和大于/小于判定不能混同。<br>↓降低比较门槛，可能更易触发或更难退出；详见源码条件。 | UNKNOWN / VERIFIED |
| <a id="par-input-dualsense_adapter-pitch_fast_degrees"></a>**PAR-INPUT-DUALSENSE_ADAPTER-PITCH_FAST_DEGREES**<br>历史手柄快档倾角<br>配置历史手柄快档倾角；适用对象与分支见来源、使用条件和关联公式。 | 45.0 → 45.0 | Main/InputGateway/DualSenseAdapter=45.0 | degree<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-input-dualsense_adapter-pitch_sign"></a>**PAR-INPUT-DUALSENSE_ADAPTER-PITCH_SIGN**<br>历史手柄俯仰正负号<br>配置历史手柄俯仰正负号；适用对象与分支见来源、使用条件和关联公式。 | -1 → -1 | Main/InputGateway/DualSenseAdapter=-1 | UNKNOWN<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-input-dualsense_adapter-rein_braking"></a>**PAR-INPUT-DUALSENSE_ADAPTER-REIN_BRAKING**<br>历史手柄上倾刹车率<br>配置历史手柄上倾刹车率；适用对象与分支见来源、使用条件和关联公式。 | 1.4 → 1.4 | Main/InputGateway/DualSenseAdapter=1.4 | UNKNOWN<br>UNKNOWN | ↑相应速度/变化率/幅度更高；须区分控制输入、角色速度和反馈幅度。<br>↓相应变化更慢/更弱；实际结果还受限幅、状态、碰撞约束。 | UNKNOWN / VERIFIED |
| <a id="par-input-dualsense_adapter-reverse_delay_seconds"></a>**PAR-INPUT-DUALSENSE_ADAPTER-REVERSE_DELAY_SECONDS**<br>历史手柄后退等待<br>配置历史手柄后退等待；适用对象与分支见来源、使用条件和关联公式。 | 0.35 → 0.35 | Main/InputGateway/DualSenseAdapter=0.35 | s<br>UNKNOWN | ↑相应动作/更新更迟或更少；与其他阶段总时长同时约束。<br>↓更早/更频繁；不保证能绕过其他冷却或释放门槛。 | UNKNOWN / VERIFIED |
| <a id="par-input-dualsense_adapter-reverse_speed_ratio"></a>**PAR-INPUT-DUALSENSE_ADAPTER-REVERSE_SPEED_RATIO**<br>历史手柄后退比例<br>配置历史手柄后退比例；适用对象与分支见来源、使用条件和关联公式。 | 0.10 → 0.10 | Main/InputGateway/DualSenseAdapter=0.1 | 无量纲（含比例/权重/门槛，非全部0–1）<br>0.01…0.2 | ↑相应速度/变化率/幅度更高；须区分控制输入、角色速度和反馈幅度。<br>↓相应变化更慢/更弱；实际结果还受限幅、状态、碰撞约束。 | UNKNOWN / VERIFIED |
| <a id="par-input-dualsense_adapter-stick_deadzone"></a>**PAR-INPUT-DUALSENSE_ADAPTER-STICK_DEADZONE**<br>历史手柄摇杆死区<br>配置历史手柄摇杆死区；适用对象与分支见来源、使用条件和关联公式。 | 0.18 → 0.18 | Main/InputGateway/DualSenseAdapter=0.18 | 无量纲（含比例/权重/门槛，非全部0–1）<br>UNKNOWN | ↑抬高对应比较门槛；进入/退出和大于/小于判定不能混同。<br>↓降低比较门槛，可能更易触发或更难退出；详见源码条件。 | UNKNOWN / VERIFIED |
| <a id="par-input-dualsense_adapter-walk_speed_ratio"></a>**PAR-INPUT-DUALSENSE_ADAPTER-WALK_SPEED_RATIO**<br>历史手柄慢档比例<br>配置历史手柄慢档比例；适用对象与分支见来源、使用条件和关联公式。 | 0.25 → 0.25 | Main/InputGateway/DualSenseAdapter=0.25 | 无量纲（含比例/权重/门槛，非全部0–1）<br>0.01…0.5 | ↑相应速度/变化率/幅度更高；须区分控制输入、角色速度和反馈幅度。<br>↓相应变化更慢/更弱；实际结果还受限幅、状态、碰撞约束。 | UNKNOWN / VERIFIED |
| <a id="par-input-dualsense_triggers-enabled"></a>**PAR-INPUT-DUALSENSE_TRIGGERS-ENABLED**<br>技术常量：enabled<br>源码中固定的技术/复合常量；完整表达式和实际使用位置保留，未推断负责人意图。 | true → true | Main/InputGateway/DualSenseAdapter/@adaptive_triggers=True | N/A（开关）<br>N/A…N/A | ↑true启用该分支；是否有生产调用见条件。<br>↓false关闭该分支，不等同删除实现。 | UNKNOWN / VERIFIED |
| <a id="par-input-dualsense_triggers-pulse_hz"></a>**PAR-INPUT-DUALSENSE_TRIGGERS-PULSE_HZ**<br>扳机脉冲频率<br>配置扳机脉冲频率；适用对象与分支见来源、使用条件和关联公式。 | 24 → 24 | Main/InputGateway/DualSenseAdapter/@adaptive_triggers=24 | Hz<br>1…40 | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-input-dualsense_triggers-pulse_seconds"></a>**PAR-INPUT-DUALSENSE_TRIGGERS-PULSE_SECONDS**<br>扳机振动持续时间<br>配置扳机振动持续时间；适用对象与分支见来源、使用条件和关联公式。 | 0.5 → 0.5 | Main/InputGateway/DualSenseAdapter/@adaptive_triggers=0.5 | s<br>0.05…0.5 | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-input-dualsense_triggers-pulse_start"></a>**PAR-INPUT-DUALSENSE_TRIGGERS-PULSE_START**<br>扳机脉冲起始分区<br>配置扳机脉冲起始分区；适用对象与分支见来源、使用条件和关联公式。 | 1 → 1 | Main/InputGateway/DualSenseAdapter/@adaptive_triggers=1 | UNKNOWN<br>0…9 | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-input-dualsense_triggers-release_gap_seconds"></a>**PAR-INPUT-DUALSENSE_TRIGGERS-RELEASE_GAP_SECONDS**<br>卸力后等待振动时间<br>配置卸力后等待振动时间；适用对象与分支见来源、使用条件和关联公式。 | 0.04 → 0.04 | Main/InputGateway/DualSenseAdapter/@adaptive_triggers=0.04 | s<br>0.02…0.10 | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-input-dualsense_triggers-resistance_force"></a>**PAR-INPUT-DUALSENSE_TRIGGERS-RESISTANCE_FORCE**<br>扳机墙协议强度<br>配置扳机墙协议强度；适用对象与分支见来源、使用条件和关联公式。 | 8 → 8 | Main/InputGateway/DualSenseAdapter/@adaptive_triggers=8 | UNKNOWN<br>1…8 | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-input-dualsense_triggers-resistance_start"></a>**PAR-INPUT-DUALSENSE_TRIGGERS-RESISTANCE_START**<br>扳机墙起始分区<br>配置扳机墙起始分区；适用对象与分支见来源、使用条件和关联公式。 | 1 → 1 | Main/InputGateway/DualSenseAdapter/@adaptive_triggers=1 | UNKNOWN<br>0…9 | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-input-dualsense_triggers-strong_force"></a>**PAR-INPUT-DUALSENSE_TRIGGERS-STRONG_FORCE**<br>强攻击扳机脉冲基础强度<br>配置强攻击扳机脉冲基础强度；适用对象与分支见来源、使用条件和关联公式。 | 8 → 8 | Main/InputGateway/DualSenseAdapter/@adaptive_triggers=8 | UNKNOWN<br>1…8 | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-input-dualsense_triggers-weak_force"></a>**PAR-INPUT-DUALSENSE_TRIGGERS-WEAK_FORCE**<br>弱攻击扳机脉冲基础强度<br>配置弱攻击扳机脉冲基础强度；适用对象与分支见来源、使用条件和关联公式。 | 5 → 5 | Main/InputGateway/DualSenseAdapter/@adaptive_triggers=5 | UNKNOWN<br>1…8 | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-input-dualsense_usb-report_bytes"></a>**PAR-INPUT-DUALSENSE_USB-REPORT_BYTES**<br>USB输出报告长度<br>只接受匹配的USB游戏手柄输出布局 | 48 → 48 | UNVERIFIED | byte<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / IMPLEMENTED |
| <a id="par-input-dualsense_usb-vid_pid"></a>**PAR-INPUT-DUALSENSE_USB-VID_PID**<br>USB目标设备标识<br>限定标准Sony DualSense接口；数值大小不是强度 | VID=0x054c; PID=0x0ce6 → VID=0x054c; PID=0x0ce6 | UNVERIFIED | USB标识<br>UNKNOWN | ↑N/A（编码/选择值，不能按大或小调平衡）<br>↓N/A（编码/选择值，不能按大或小调平衡） | UNKNOWN / IMPLEMENTED |
| <a id="par-input-engine-godot_version"></a>**PAR-INPUT-ENGINE-GODOT_VERSION**<br>目标Godot版本<br>用户固定平台边界；实际运行可执行文件报告4.7.2.stable.official | 4.7.2 Standard → 4.7.2 Standard | 4.7.2.stable.official.ed1daf0bf（--version，退出0） | 版本号<br>UNKNOWN | ↑N/A（编码/选择值，不能按大或小调平衡）<br>↓N/A（编码/选择值，不能按大或小调平衡） | CONFIRMED：4.7.2 Standard / VERIFIED |
| <a id="par-input-face_recovery-max_crop_area"></a>**PAR-INPUT-FACE_RECOVERY-MAX_CROP_AREA**<br>局部重检最大原图面积比<br>裁剪接近整图时不重复几乎相同的检测 | 0.85 → 0.85 | UNVERIFIED | 无量纲<br>UNKNOWN | ↑专用数值须结合使用分支/公式分析，不推断统一效果。<br>↓同上；修改前核对依赖。 | UNKNOWN / IMPLEMENTED |
| <a id="par-input-face_recovery-min_crop_size"></a>**PAR-INPUT-FACE_RECOVERY-MIN_CROP_SIZE**<br>局部重检最小裁剪边长<br>过小裁剪不二次检测 | 32 → 32 | UNVERIFIED | pixel<br>UNKNOWN | ↑专用数值须结合使用分支/公式分析，不推断统一效果。<br>↓同上；修改前核对依赖。 | UNKNOWN / IMPLEMENTED |
| <a id="par-input-head_pose-calibration_angle_std"></a>**PAR-INPUT-HEAD_POSE-CALIBRATION_ANGLE_STD**<br>头中立校准角度标准差上限<br>头校准样本不稳定则清空，不能仅等计时结束 | 2 → 2 | UNVERIFIED | degree<br>UNKNOWN | ↑专用数值须结合使用分支/公式分析，不推断统一效果。<br>↓同上；修改前核对依赖。 | UNKNOWN / IMPLEMENTED |
| <a id="par-input-head_pose-max_face_yaw"></a>**PAR-INPUT-HEAD_POSE-MAX_FACE_YAW**<br>可接受面部偏航绝对角上限<br>头矩阵偏航超限拒绝；与Pitch绝对上限88不同 | 50 → 50 | UNVERIFIED | degree<br>UNKNOWN | ↑专用数值须结合使用分支/公式分析，不推断统一效果。<br>↓同上；修改前核对依赖。 | UNKNOWN / IMPLEMENTED |
| <a id="par-input-head_pose-max_head_frame_jump"></a>**PAR-INPUT-HEAD_POSE-MAX_HEAD_FRAME_JUMP**<br>相邻头角跳变拒绝门槛<br>超过跳变门槛清该头部运动通道 | 30 → 30 | UNVERIFIED | degree/新样本<br>UNKNOWN | ↑专用数值须结合使用分支/公式分析，不推断统一效果。<br>↓同上；修改前核对依赖。 | UNKNOWN / IMPLEMENTED |
| <a id="par-input-head_pose-shoulder_calibration_std"></a>**PAR-INPUT-HEAD_POSE-SHOULDER_CALIBRATION_STD**<br>肩校准中点和宽度抖动上限<br>中心/宽度各自标准差除以中位肩宽，超限重新收集 | [0.08,0.12] → [0.08,0.12] | UNVERIFIED | 校准肩宽比例<br>UNKNOWN | ↑专用数值须结合使用分支/公式分析，不推断统一效果。<br>↓同上；修改前核对依赖。 | UNKNOWN / IMPLEMENTED |
| <a id="par-input-head_pose-shoulder_deadzone_cap"></a>**PAR-INPUT-HEAD_POSE-SHOULDER_DEADZONE_CAP**<br>单侧可用范围的死区上限比例<br>有效死区min(cli_deadzone,limit*.6)；不能只照CLI .12 | 0.6 → 0.6 | UNVERIFIED | 无量纲<br>UNKNOWN | ↑专用数值须结合使用分支/公式分析，不推断统一效果。<br>↓同上；修改前核对依赖。 | UNKNOWN / IMPLEMENTED |
| <a id="par-input-input_gateway-recalibration_timeout_seconds"></a>**PAR-INPUT-INPUT_GATEWAY-RECALIBRATION_TIMEOUT_SECONDS**<br>重新校准最长等待<br>配置重新校准最长等待；适用对象与分支见来源、使用条件和关联公式。 | 8.0 → 8.0 | Main/InputGateway=8.0 | s<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-input-input_gateway-start_live"></a>**PAR-INPUT-INPUT_GATEWAY-START_LIVE**<br>启动真实输入模式<br>配置启动真实输入模式；适用对象与分支见来源、使用条件和关联公式。 | true → true | 完整开场覆写 true，无头启动 live_hardware 且 Pose 开启，F2 可回 keyboard_demo。O01/O02 继承 false，独立守护显式 false；实体设备 UNVERIFIED。 | N/A（开关）<br>N/A…N/A | ↑true启用该分支；是否有生产调用见条件。<br>↓false关闭该分支，不等同删除实现。 | CONFIRMED：完整开场：true（默认摄像头）；其他入口未在本次指定 / VERIFIED |
| <a id="par-input-pitch_flick-cooldown_seconds"></a>**PAR-INPUT-PITCH_FLICK-COOLDOWN_SECONDS**<br>历史甩动冷却<br>配置历史甩动冷却；适用对象与分支见来源、使用条件和关联公式。 | 1.0 → 1.0 | Main/InputGateway/DualSenseAdapter/@flick_detector=1.0 | s<br>UNKNOWN | ↑相应动作/更新更迟或更少；与其他阶段总时长同时约束。<br>↓更早/更频繁；不保证能绕过其他冷却或释放门槛。 | UNKNOWN / VERIFIED |
| <a id="par-input-pitch_flick-maximum_settle_acceleration"></a>**PAR-INPUT-PITCH_FLICK-MAXIMUM_SETTLE_ACCELERATION**<br>历史甩动武装最大线加速度<br>配置历史甩动武装最大线加速度；适用对象与分支见来源、使用条件和关联公式。 | 1.0 → 1.0 | Main/InputGateway/DualSenseAdapter/@flick_detector=1.0 | 无量纲（含比例/权重/门槛，非全部0–1）<br>UNKNOWN | ↑相应速度/变化率/幅度更高；须区分控制输入、角色速度和反馈幅度。<br>↓相应变化更慢/更弱；实际结果还受限幅、状态、碰撞约束。 | UNKNOWN / VERIFIED |
| <a id="par-input-pitch_flick-minimum_acceleration"></a>**PAR-INPUT-PITCH_FLICK-MINIMUM_ACCELERATION**<br>历史甩动线加速度门槛<br>配置历史甩动线加速度门槛；适用对象与分支见来源、使用条件和关联公式。 | 2.5 → 2.5 | Main/InputGateway/DualSenseAdapter/@flick_detector=2.5 | 无量纲（含比例/权重/门槛，非全部0–1）<br>UNKNOWN | ↑相应速度/变化率/幅度更高；须区分控制输入、角色速度和反馈幅度。<br>↓相应变化更慢/更弱；实际结果还受限幅、状态、碰撞约束。 | UNKNOWN / VERIFIED |
| <a id="par-input-pitch_flick-minimum_gyro"></a>**PAR-INPUT-PITCH_FLICK-MINIMUM_GYRO**<br>历史甩动陀螺门槛<br>配置历史甩动陀螺门槛；适用对象与分支见来源、使用条件和关联公式。 | 1.8 → 1.8 | Main/InputGateway/DualSenseAdapter/@flick_detector=1.8 | UNKNOWN<br>UNKNOWN | ↑抬高对应比较门槛；进入/退出和大于/小于判定不能混同。<br>↓降低比较门槛，可能更易触发或更难退出；详见源码条件。 | UNKNOWN / VERIFIED |
| <a id="par-input-pitch_flick-minimum_rate"></a>**PAR-INPUT-PITCH_FLICK-MINIMUM_RATE**<br>历史甩动最低角速度<br>配置历史甩动最低角速度；适用对象与分支见来源、使用条件和关联公式。 | 140.0 → 140.0 | Main/InputGateway/DualSenseAdapter/@flick_detector=140.0 | degree/s<br>UNKNOWN | ↑抬高对应比较门槛；进入/退出和大于/小于判定不能混同。<br>↓降低比较门槛，可能更易触发或更难退出；详见源码条件。 | UNKNOWN / VERIFIED |
| <a id="par-input-pitch_flick-minimum_travel"></a>**PAR-INPUT-PITCH_FLICK-MINIMUM_TRAVEL**<br>历史甩动最低角度<br>配置历史甩动最低角度；适用对象与分支见来源、使用条件和关联公式。 | 18.0 → 18.0 | Main/InputGateway/DualSenseAdapter/@flick_detector=18.0 | degree<br>UNKNOWN | ↑抬高对应比较门槛；进入/退出和大于/小于判定不能混同。<br>↓降低比较门槛，可能更易触发或更难退出；详见源码条件。 | UNKNOWN / VERIFIED |
| <a id="par-input-pitch_flick-release_rate"></a>**PAR-INPUT-PITCH_FLICK-RELEASE_RATE**<br>历史甩动释放角速度<br>配置历史甩动释放角速度；适用对象与分支见来源、使用条件和关联公式。 | 35.0 → 35.0 | Main/InputGateway/DualSenseAdapter/@flick_detector=35.0 | degree/s<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-input-pitch_flick-settle_seconds"></a>**PAR-INPUT-PITCH_FLICK-SETTLE_SECONDS**<br>历史甩动稳定武装时间<br>配置历史甩动稳定武装时间；适用对象与分支见来源、使用条件和关联公式。 | 0.18 → 0.18 | Main/InputGateway/DualSenseAdapter/@flick_detector=0.18 | s<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-input-pitch_flick-window_seconds"></a>**PAR-INPUT-PITCH_FLICK-WINDOW_SECONDS**<br>历史甩动证据窗口<br>配置历史甩动证据窗口；适用对象与分支见来源、使用条件和关联公式。 | 0.10 → 0.10 | Main/InputGateway/DualSenseAdapter/@flick_detector=0.1 | s<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-input-pose_bridge-cli_acceleration"></a>**PAR-INPUT-POSE_BRIDGE-CLI_ACCELERATION**<br>头部意向加速率<br>配置头部意向加速率；适用对象与分支见来源、使用条件和关联公式。 | .8 → .8 | UNVERIFIED | 归一化意向/s<br>UNKNOWN | ↑相应速度/变化率/幅度更高；须区分控制输入、角色速度和反馈幅度。<br>↓相应变化更慢/更弱；实际结果还受限幅、状态、碰撞约束。 | UNKNOWN / IMPLEMENTED |
| <a id="par-input-pose_bridge-cli_braking"></a>**PAR-INPUT-POSE_BRIDGE-CLI_BRAKING**<br>头部意向刹车率<br>配置头部意向刹车率；适用对象与分支见来源、使用条件和关联公式。 | 1.5 → 1.5 | UNVERIFIED | 归一化意向/s<br>UNKNOWN | ↑相应速度/变化率/幅度更高；须区分控制输入、角色速度和反馈幅度。<br>↓相应变化更慢/更弱；实际结果还受限幅、状态、碰撞约束。 | UNKNOWN / IMPLEMENTED |
| <a id="par-input-pose_bridge-cli_calibration_samples"></a>**PAR-INPUT-POSE_BRIDGE-CLI_CALIBRATION_SAMPLES**<br>头部校准最少样本<br>配置头部校准最少样本；适用对象与分支见来源、使用条件和关联公式。 | 12 → 12 | UNVERIFIED | 无量纲（含比例/权重/门槛，非全部0–1）<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / IMPLEMENTED |
| <a id="par-input-pose_bridge-cli_calibration_seconds"></a>**PAR-INPUT-POSE_BRIDGE-CLI_CALIBRATION_SECONDS**<br>头部中立校准时长<br>配置头部中立校准时长；适用对象与分支见来源、使用条件和关联公式。 | 1.0 → 1.0 | UNVERIFIED | s<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / IMPLEMENTED |
| <a id="par-input-pose_bridge-cli_camera"></a>**PAR-INPUT-POSE_BRIDGE-CLI_CAMERA**<br>摄像头设备序号<br>配置摄像头设备序号；适用对象与分支见来源、使用条件和关联公式。 | 0 → 0 | UNVERIFIED | UNKNOWN<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / IMPLEMENTED |
| <a id="par-input-pose_bridge-cli_deadzone"></a>**PAR-INPUT-POSE_BRIDGE-CLI_DEADZONE**<br>肩部中点横移死区<br>配置肩部中点横移死区；适用对象与分支见来源、使用条件和关联公式。 | .12 → .12 | UNVERIFIED | 归一化比例（具体分母见公式）<br>UNKNOWN | ↑抬高对应比较门槛；进入/退出和大于/小于判定不能混同。<br>↓降低比较门槛，可能更易触发或更难退出；详见源码条件。 | UNKNOWN / IMPLEMENTED |
| <a id="par-input-pose_bridge-cli_detection_quality"></a>**PAR-INPUT-POSE_BRIDGE-CLI_DETECTION_QUALITY**<br>模型检测阈值<br>配置模型检测阈值；适用对象与分支见来源、使用条件和关联公式。 | .4 → .4 | UNVERIFIED | 归一化比例（具体分母见公式）<br>UNKNOWN | ↑抬高对应比较门槛；进入/退出和大于/小于判定不能混同。<br>↓降低比较门槛，可能更易触发或更难退出；详见源码条件。 | UNKNOWN / IMPLEMENTED |
| <a id="par-input-pose_bridge-cli_duration"></a>**PAR-INPUT-POSE_BRIDGE-CLI_DURATION**<br>CLI运行时长（0无限）<br>配置CLI运行时长（0无限）；适用对象与分支见来源、使用条件和关联公式。 | 0 → 0 | UNVERIFIED | 无量纲（含比例/权重/门槛，非全部0–1）<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / IMPLEMENTED |
| <a id="par-input-pose_bridge-cli_edge_inset"></a>**PAR-INPUT-POSE_BRIDGE-CLI_EDGE_INSET**<br>边缘内侧识别比例<br>配置边缘内侧识别比例；适用对象与分支见来源、使用条件和关联公式。 | .02 → .02 | UNVERIFIED | 归一化比例（具体分母见公式）<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / IMPLEMENTED |
| <a id="par-input-pose_bridge-cli_edge_margin"></a>**PAR-INPUT-POSE_BRIDGE-CLI_EDGE_MARGIN**<br>允许画面外边缘比例<br>配置允许画面外边缘比例；适用对象与分支见来源、使用条件和关联公式。 | .12 → .12 | UNVERIFIED | 归一化比例（具体分母见公式）<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / IMPLEMENTED |
| <a id="par-input-pose_bridge-cli_face_retry_padding"></a>**PAR-INPUT-POSE_BRIDGE-CLI_FACE_RETRY_PADDING**<br>脸框补救扩展比例<br>配置脸框补救扩展比例；适用对象与分支见来源、使用条件和关联公式。 | .35 → .35 | UNVERIFIED | UNKNOWN<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / IMPLEMENTED |
| <a id="par-input-pose_bridge-cli_face_retry_seconds"></a>**PAR-INPUT-POSE_BRIDGE-CLI_FACE_RETRY_SECONDS**<br>局部脸框补救最大年龄<br>配置局部脸框补救最大年龄；适用对象与分支见来源、使用条件和关联公式。 | .75 → .75 | UNVERIFIED | s<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / IMPLEMENTED |
| <a id="par-input-pose_bridge-cli_face_retry_size"></a>**PAR-INPUT-POSE_BRIDGE-CLI_FACE_RETRY_SIZE**<br>脸框补救输入边长<br>配置脸框补救输入边长；适用对象与分支见来源、使用条件和关联公式。 | 384 → 384 | UNVERIFIED | pixel<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / IMPLEMENTED |
| <a id="par-input-pose_bridge-cli_face_visible_fraction"></a>**PAR-INPUT-POSE_BRIDGE-CLI_FACE_VISIBLE_FRACTION**<br>面部点最小画内比例<br>配置面部点最小画内比例；适用对象与分支见来源、使用条件和关联公式。 | .7 → .7 | UNVERIFIED | 归一化比例（具体分母见公式）<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / IMPLEMENTED |
| <a id="par-input-pose_bridge-cli_head_angle_limit"></a>**PAR-INPUT-POSE_BRIDGE-CLI_HEAD_ANGLE_LIMIT**<br>头部角度绝对上限<br>配置头部角度绝对上限；适用对象与分支见来源、使用条件和关联公式。 | 88 → 88 | UNVERIFIED | degree<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / IMPLEMENTED |
| <a id="par-input-pose_bridge-cli_hz"></a>**PAR-INPUT-POSE_BRIDGE-CLI_HZ**<br>姿态数据发送频率<br>配置姿态数据发送频率；适用对象与分支见来源、使用条件和关联公式。 | 15 → 15 | UNVERIFIED | Hz<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / IMPLEMENTED |
| <a id="par-input-pose_bridge-cli_lost_seconds"></a>**PAR-INPUT-POSE_BRIDGE-CLI_LOST_SECONDS**<br>滤波器丢失识别间隔<br>配置滤波器丢失识别间隔；适用对象与分支见来源、使用条件和关联公式。 | .75 → .75 | UNVERIFIED | s<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / IMPLEMENTED |
| <a id="par-input-pose_bridge-cli_max_age"></a>**PAR-INPUT-POSE_BRIDGE-CLI_MAX_AGE**<br>采集到使用最大年龄<br>配置采集到使用最大年龄；适用对象与分支见来源、使用条件和关联公式。 | .3 → .3 | UNVERIFIED | s<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / IMPLEMENTED |
| <a id="par-input-pose_bridge-cli_mirror"></a>**PAR-INPUT-POSE_BRIDGE-CLI_MIRROR**<br>肩部左右镜像<br>配置肩部左右镜像；适用对象与分支见来源、使用条件和关联公式。 | True → True | UNVERIFIED | N/A（开关）<br>N/A…N/A | ↑true启用该分支；是否有生产调用见条件。<br>↓false关闭该分支，不等同删除实现。 | UNKNOWN / IMPLEMENTED |
| <a id="par-input-pose_bridge-cli_model_tracking_quality"></a>**PAR-INPUT-POSE_BRIDGE-CLI_MODEL_TRACKING_QUALITY**<br>模型追踪阈值<br>配置模型追踪阈值；适用对象与分支见来源、使用条件和关联公式。 | .35 → .35 | UNVERIFIED | 归一化比例（具体分母见公式）<br>UNKNOWN | ↑抬高对应比较门槛；进入/退出和大于/小于判定不能混同。<br>↓降低比较门槛，可能更易触发或更难退出；详见源码条件。 | UNKNOWN / IMPLEMENTED |
| <a id="par-input-pose_bridge-cli_neutral_context_timeout"></a>**PAR-INPUT-POSE_BRIDGE-CLI_NEUTRAL_CONTEXT_TIMEOUT**<br>动态中立上下文租约<br>配置动态中立上下文租约；适用对象与分支见来源、使用条件和关联公式。 | .35 → .35 | UNVERIFIED | s<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / IMPLEMENTED |
| <a id="par-input-pose_bridge-cli_neutral_drift_speed"></a>**PAR-INPUT-POSE_BRIDGE-CLI_NEUTRAL_DRIFT_SPEED**<br>动态中立每秒最大修正<br>配置动态中立每秒最大修正；适用对象与分支见来源、使用条件和关联公式。 | .003 → .003 | UNVERIFIED | 校准肩宽/s<br>UNKNOWN | ↑相应速度/变化率/幅度更高；须区分控制输入、角色速度和反馈幅度。<br>↓相应变化更慢/更弱；实际结果还受限幅、状态、碰撞约束。 | UNKNOWN / IMPLEMENTED |
| <a id="par-input-pose_bridge-cli_neutral_enter"></a>**PAR-INPUT-POSE_BRIDGE-CLI_NEUTRAL_ENTER**<br>动态中立候选进入门槛<br>配置动态中立候选进入门槛；适用对象与分支见来源、使用条件和关联公式。 | .10 → .10 | UNVERIFIED | 归一化比例（具体分母见公式）<br>UNKNOWN | ↑抬高对应比较门槛；进入/退出和大于/小于判定不能混同。<br>↓降低比较门槛，可能更易触发或更难退出；详见源码条件。 | UNKNOWN / IMPLEMENTED |
| <a id="par-input-pose_bridge-cli_neutral_exit"></a>**PAR-INPUT-POSE_BRIDGE-CLI_NEUTRAL_EXIT**<br>动态中立候选退出门槛<br>配置动态中立候选退出门槛；适用对象与分支见来源、使用条件和关联公式。 | .12 → .12 | UNVERIFIED | 归一化比例（具体分母见公式）<br>UNKNOWN | ↑抬高对应比较门槛；进入/退出和大于/小于判定不能混同。<br>↓降低比较门槛，可能更易触发或更难退出；详见源码条件。 | UNKNOWN / IMPLEMENTED |
| <a id="par-input-pose_bridge-cli_neutral_jitter"></a>**PAR-INPUT-POSE_BRIDGE-CLI_NEUTRAL_JITTER**<br>动态中立最大抖动<br>配置动态中立最大抖动；适用对象与分支见来源、使用条件和关联公式。 | .015 → .015 | UNVERIFIED | 归一化比例（具体分母见公式）<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / IMPLEMENTED |
| <a id="par-input-pose_bridge-cli_neutral_quality"></a>**PAR-INPUT-POSE_BRIDGE-CLI_NEUTRAL_QUALITY**<br>动态中立质量门槛<br>配置动态中立质量门槛；适用对象与分支见来源、使用条件和关联公式。 | .65 → .65 | UNVERIFIED | 归一化比例（具体分母见公式）<br>UNKNOWN | ↑抬高对应比较门槛；进入/退出和大于/小于判定不能混同。<br>↓降低比较门槛，可能更易触发或更难退出；详见源码条件。 | UNKNOWN / IMPLEMENTED |
| <a id="par-input-pose_bridge-cli_neutral_stable_seconds"></a>**PAR-INPUT-POSE_BRIDGE-CLI_NEUTRAL_STABLE_SECONDS**<br>动态中立稳定等待<br>配置动态中立稳定等待；适用对象与分支见来源、使用条件和关联公式。 | 1. → 1. | UNVERIFIED | s<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / IMPLEMENTED |
| <a id="par-input-pose_bridge-cli_neutral_width_tolerance"></a>**PAR-INPUT-POSE_BRIDGE-CLI_NEUTRAL_WIDTH_TOLERANCE**<br>动态中立肩宽变化容差<br>配置动态中立肩宽变化容差；适用对象与分支见来源、使用条件和关联公式。 | .15 → .15 | UNVERIFIED | 归一化比例（具体分母见公式）<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / IMPLEMENTED |
| <a id="par-input-pose_bridge-cli_pitch_deadzone"></a>**PAR-INPUT-POSE_BRIDGE-CLI_PITCH_DEADZONE**<br>头部进退死区角<br>配置头部进退死区角；适用对象与分支见来源、使用条件和关联公式。 | 5 → 5 | UNVERIFIED | degree<br>UNKNOWN | ↑抬高对应比较门槛；进入/退出和大于/小于判定不能混同。<br>↓降低比较门槛，可能更易触发或更难退出；详见源码条件。 | UNKNOWN / IMPLEMENTED |
| <a id="par-input-pose_bridge-cli_pitch_range"></a>**PAR-INPUT-POSE_BRIDGE-CLI_PITCH_RANGE**<br>头部前进满幅角<br>配置头部前进满幅角；适用对象与分支见来源、使用条件和关联公式。 | 25 → 25 | UNVERIFIED | degree<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / IMPLEMENTED |
| <a id="par-input-pose_bridge-cli_pitch_sign"></a>**PAR-INPUT-POSE_BRIDGE-CLI_PITCH_SIGN**<br>头部俯仰方向符号<br>配置头部俯仰方向符号；适用对象与分支见来源、使用条件和关联公式。 | 1 → 1 | UNVERIFIED | UNKNOWN<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / IMPLEMENTED |
| <a id="par-input-pose_bridge-cli_presence_quality"></a>**PAR-INPUT-POSE_BRIDGE-CLI_PRESENCE_QUALITY**<br>模型存在阈值<br>配置模型存在阈值；适用对象与分支见来源、使用条件和关联公式。 | .35 → .35 | UNVERIFIED | 归一化比例（具体分母见公式）<br>UNKNOWN | ↑抬高对应比较门槛；进入/退出和大于/小于判定不能混同。<br>↓降低比较门槛，可能更易触发或更难退出；详见源码条件。 | UNKNOWN / IMPLEMENTED |
| <a id="par-input-pose_bridge-cli_preview"></a>**PAR-INPUT-POSE_BRIDGE-CLI_PREVIEW**<br>CLI独立预览开关<br>配置CLI独立预览开关；适用对象与分支见来源、使用条件和关联公式。 | True → True | UNVERIFIED | N/A（开关）<br>N/A…N/A | ↑true启用该分支；是否有生产调用见条件。<br>↓false关闭该分支，不等同删除实现。 | UNKNOWN / IMPLEMENTED |
| <a id="par-input-pose_bridge-cli_preview_hz"></a>**PAR-INPUT-POSE_BRIDGE-CLI_PREVIEW_HZ**<br>识别预览刷新频率<br>配置识别预览刷新频率；适用对象与分支见来源、使用条件和关联公式。 | 5 → 5 | UNVERIFIED | Hz<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / IMPLEMENTED |
| <a id="par-input-pose_bridge-cli_preview_port"></a>**PAR-INPUT-POSE_BRIDGE-CLI_PREVIEW_PORT**<br>CLI预览端口<br>配置CLI预览端口；适用对象与分支见来源、使用条件和关联公式。 | 0 → 0 | UNVERIFIED | 端口号<br>UNKNOWN | ↑N/A（编码/选择值，不能按大或小调平衡）<br>↓N/A（编码/选择值，不能按大或小调平衡） | UNKNOWN / IMPLEMENTED |
| <a id="par-input-pose_bridge-cli_quality"></a>**PAR-INPUT-POSE_BRIDGE-CLI_QUALITY**<br>初始校准质量门槛<br>配置初始校准质量门槛；适用对象与分支见来源、使用条件和关联公式。 | .6 → .6 | UNVERIFIED | 归一化比例（具体分母见公式）<br>UNKNOWN | ↑抬高对应比较门槛；进入/退出和大于/小于判定不能混同。<br>↓降低比较门槛，可能更易触发或更难退出；详见源码条件。 | UNKNOWN / IMPLEMENTED |
| <a id="par-input-pose_bridge-cli_range_units"></a>**PAR-INPUT-POSE_BRIDGE-CLI_RANGE_UNITS**<br>肩部转向满幅距离<br>配置肩部转向满幅距离；适用对象与分支见来源、使用条件和关联公式。 | .25 → .25 | UNVERIFIED | 归一化比例（具体分母见公式）<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / IMPLEMENTED |
| <a id="par-input-pose_bridge-cli_reacquire_quality"></a>**PAR-INPUT-POSE_BRIDGE-CLI_REACQUIRE_QUALITY**<br>重新获见质量门槛<br>配置重新获见质量门槛；适用对象与分支见来源、使用条件和关联公式。 | .55 → .55 | UNVERIFIED | 归一化比例（具体分母见公式）<br>UNKNOWN | ↑抬高对应比较门槛；进入/退出和大于/小于判定不能混同。<br>↓降低比较门槛，可能更易触发或更难退出；详见源码条件。 | UNKNOWN / IMPLEMENTED |
| <a id="par-input-pose_bridge-cli_reverse_delay"></a>**PAR-INPUT-POSE_BRIDGE-CLI_REVERSE_DELAY**<br>头部开始后退等待<br>配置头部开始后退等待；适用对象与分支见来源、使用条件和关联公式。 | .35 → .35 | UNVERIFIED | s<br>UNKNOWN | ↑相应动作/更新更迟或更少；与其他阶段总时长同时约束。<br>↓更早/更频繁；不保证能绕过其他冷却或释放门槛。 | UNKNOWN / IMPLEMENTED |
| <a id="par-input-pose_bridge-cli_reverse_ratio"></a>**PAR-INPUT-POSE_BRIDGE-CLI_REVERSE_RATIO**<br>头部后退倍率<br>配置头部后退倍率；适用对象与分支见来源、使用条件和关联公式。 | .15 → .15 | UNVERIFIED | 归一化比例（具体分母见公式）<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / IMPLEMENTED |
| <a id="par-input-pose_bridge-cli_roll_deadzone"></a>**PAR-INPUT-POSE_BRIDGE-CLI_ROLL_DEADZONE**<br>保留Roll死区角<br>配置保留Roll死区角；适用对象与分支见来源、使用条件和关联公式。 | 4 → 4 | UNVERIFIED | degree<br>UNKNOWN | ↑抬高对应比较门槛；进入/退出和大于/小于判定不能混同。<br>↓降低比较门槛，可能更易触发或更难退出；详见源码条件。 | UNKNOWN / IMPLEMENTED |
| <a id="par-input-pose_bridge-cli_roll_range"></a>**PAR-INPUT-POSE_BRIDGE-CLI_ROLL_RANGE**<br>保留Roll满幅角<br>配置保留Roll满幅角；适用对象与分支见来源、使用条件和关联公式。 | 22 → 22 | UNVERIFIED | degree<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / IMPLEMENTED |
| <a id="par-input-pose_bridge-cli_shoulder_calibration_seconds"></a>**PAR-INPUT-POSE_BRIDGE-CLI_SHOULDER_CALIBRATION_SECONDS**<br>肩部中立校准时长<br>配置肩部中立校准时长；适用对象与分支见来源、使用条件和关联公式。 | 2. → 2. | UNVERIFIED | s<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / IMPLEMENTED |
| <a id="par-input-pose_bridge-cli_shoulder_weight"></a>**PAR-INPUT-POSE_BRIDGE-CLI_SHOULDER_WEIGHT**<br>保留头肩混合权重<br>配置保留头肩混合权重；适用对象与分支见来源、使用条件和关联公式。 | .2 → .2 | UNVERIFIED | 归一化比例（具体分母见公式）<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / IMPLEMENTED |
| <a id="par-input-pose_bridge-cli_smoothing"></a>**PAR-INPUT-POSE_BRIDGE-CLI_SMOOTHING**<br>肩部平滑时间常数<br>配置肩部平滑时间常数；适用对象与分支见来源、使用条件和关联公式。 | .08 → .08 | UNVERIFIED | s<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / IMPLEMENTED |
| <a id="par-input-pose_bridge-cli_tracking_quality"></a>**PAR-INPUT-POSE_BRIDGE-CLI_TRACKING_QUALITY**<br>持续追踪质量门槛<br>配置持续追踪质量门槛；适用对象与分支见来源、使用条件和关联公式。 | .4 → .4 | UNVERIFIED | 归一化比例（具体分母见公式）<br>UNKNOWN | ↑抬高对应比较门槛；进入/退出和大于/小于判定不能混同。<br>↓降低比较门槛，可能更易触发或更难退出；详见源码条件。 | UNKNOWN / IMPLEMENTED |
| <a id="par-input-pose_receiver-future_tolerance_ms"></a>**PAR-INPUT-POSE_RECEIVER-FUTURE_TOLERANCE_MS**<br>未来UTC包容差<br>发送UTC比本机当前时刻超过5ms则保守丢弃 | 5 → 5 | UNVERIFIED | ms<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / IMPLEMENTED |
| <a id="par-input-pose_receiver-minimum_quality"></a>**PAR-INPUT-POSE_RECEIVER-MINIMUM_QUALITY**<br>姿态初始质量门槛<br>配置姿态初始质量门槛；适用对象与分支见来源、使用条件和关联公式。 | 0.6 → 0.6 | Main/InputGateway/PoseReceiver=0.6 | 无量纲（含比例/权重/门槛，非全部0–1）<br>0.0…1.0 | ↑抬高对应比较门槛；进入/退出和大于/小于判定不能混同。<br>↓降低比较门槛，可能更易触发或更难退出；详见源码条件。 | UNKNOWN / VERIFIED |
| <a id="par-input-pose_receiver-minimum_tracking_quality"></a>**PAR-INPUT-POSE_RECEIVER-MINIMUM_TRACKING_QUALITY**<br>姿态持续追踪质量门槛<br>配置姿态持续追踪质量门槛；适用对象与分支见来源、使用条件和关联公式。 | 0.4 → 0.4 | Main/InputGateway/PoseReceiver=0.4 | 无量纲（含比例/权重/门槛，非全部0–1）<br>0.0…1.0 | ↑抬高对应比较门槛；进入/退出和大于/小于判定不能混同。<br>↓降低比较门槛，可能更易触发或更难退出；详见源码条件。 | UNKNOWN / VERIFIED |
| <a id="par-input-pose_receiver-neutral_context_interval_seconds"></a>**PAR-INPUT-POSE_RECEIVER-NEUTRAL_CONTEXT_INTERVAL_SECONDS**<br>动态肩中立上下文发送间隔<br>配置动态肩中立上下文发送间隔；适用对象与分支见来源、使用条件和关联公式。 | 0.1 → 0.1 | Main/InputGateway/PoseReceiver=0.1 | s<br>UNKNOWN | ↑相应动作/更新更迟或更少；与其他阶段总时长同时约束。<br>↓更早/更频繁；不保证能绕过其他冷却或释放门槛。 | UNKNOWN / VERIFIED |
| <a id="par-input-pose_receiver-packet_bytes"></a>**PAR-INPUT-POSE_RECEIVER-PACKET_BYTES**<br>姿态单包字节上限<br>超过上限本包丢弃，限制本机UDP解析工作量 | 1024 → 1024 | UNVERIFIED | byte<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / IMPLEMENTED |
| <a id="par-input-pose_receiver-packets_per_frame"></a>**PAR-INPUT-POSE_RECEIVER-PACKETS_PER_FRAME**<br>每帧最多接收包数<br>单帧处理预算，不能把它当发送频率 | 64 → 64 | UNVERIFIED | 包/帧<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / IMPLEMENTED |
| <a id="par-input-pose_receiver-port"></a>**PAR-INPUT-POSE_RECEIVER-PORT**<br>本机姿态UDP端口<br>配置本机姿态UDP端口；适用对象与分支见来源、使用条件和关联公式。 | 5055 → 5055 | UNVERIFIED | 端口号<br>UNKNOWN | ↑N/A（编码/选择值，不能按大或小调平衡）<br>↓N/A（编码/选择值，不能按大或小调平衡） | CONFIRMED：5055 / IMPLEMENTED |
| <a id="par-input-pose_receiver-preview_enabled"></a>**PAR-INPUT-POSE_RECEIVER-PREVIEW_ENABLED**<br>识别预览开关<br>配置识别预览开关；适用对象与分支见来源、使用条件和关联公式。 | true → true | Main/InputGateway/PoseReceiver=True | N/A（开关）<br>N/A…N/A | ↑true启用该分支；是否有生产调用见条件。<br>↓false关闭该分支，不等同删除实现。 | UNKNOWN / VERIFIED |
| <a id="par-input-pose_receiver-preview_port"></a>**PAR-INPUT-POSE_RECEIVER-PREVIEW_PORT**<br>识别预览HTTP端口<br>配置识别预览HTTP端口；适用对象与分支见来源、使用条件和关联公式。 | 5056 → 5056 | Main/InputGateway/PoseReceiver=5056 | 端口号<br>1024…65535 | ↑N/A（编码/选择值，不能按大或小调平衡）<br>↓N/A（编码/选择值，不能按大或小调平衡） | UNKNOWN / VERIFIED |
| <a id="par-input-pose_receiver-source_max_age_seconds"></a>**PAR-INPUT-POSE_RECEIVER-SOURCE_MAX_AGE_SECONDS**<br>v2/v3源数据总年龄上限<br>配置v2/v3源数据总年龄上限；适用对象与分支见来源、使用条件和关联公式。 | 0.3 → 0.3 | Main/InputGateway/PoseReceiver=0.3 | s<br>UNKNOWN | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-input-pose_receiver-timeout_seconds"></a>**PAR-INPUT-POSE_RECEIVER-TIMEOUT_SECONDS**<br>旧v1接收超时<br>配置旧v1接收超时；适用对象与分支见来源、使用条件和关联公式。 | 0.33 → 0.33 | Main/InputGateway/PoseReceiver=0.33 | s<br>0.05…0.35 | ↑对复合/专用数值不能做统一单调推断；按本行公式和使用分支分析。<br>↓同上，改变前检查关联模块和边界；不猜测未确认的设计效果。 | UNKNOWN / VERIFIED |
| <a id="par-input-tracking_geometry-inferred_agreement"></a>**PAR-INPUT-TRACKING_GEOMETRY-INFERRED_AGREEMENT**<br>边缘肩点估算最大偏差<br>估算点与当前模型边缘投影差不得超过校准肩宽20% | 0.2 → 0.2 | UNVERIFIED | 校准肩宽比例<br>UNKNOWN | ↑专用数值须结合使用分支/公式分析，不推断统一效果。<br>↓同上；修改前核对依赖。 | UNKNOWN / IMPLEMENTED |
| <a id="par-input-tracking_geometry-span_ratio_bounds"></a>**PAR-INPUT-TRACKING_GEOMETRY-SPAN_RATIO_BOUNDS**<br>单肩补救当前肩宽比许可<br>投影双肩跨度必须在该范围，避免画内遮挡续旧速度 | [0.65,1.35] → [0.65,1.35] | UNVERIFIED | 校准肩宽倍率<br>UNKNOWN | ↑专用数值须结合使用分支/公式分析，不推断统一效果。<br>↓同上；修改前核对依赖。 | UNKNOWN / IMPLEMENTED |
| <a id="par-input-tracking_geometry-width_bounds"></a>**PAR-INPUT-TRACKING_GEOMETRY-WIDTH_BOUNDS**<br>边缘补救有效校准肩宽范围<br>严格大于/小于；缺校准宽不允许单肩推算 | (0.06,0.8) → (0.06,0.8) | UNVERIFIED | 归一化画宽<br>UNKNOWN | ↑专用数值须结合使用分支/公式分析，不推断统一效果。<br>↓同上；修改前核对依赖。 | UNKNOWN / IMPLEMENTED |

### 本系统公式与计算案例

下列例子是说明运算步骤，不是新批准的设计值。每个公式的参数依赖由FORMULAS.json中的Parameter ID关联；同一参数修改后必须复核所有引用它的公式。

#### F-INPUT-HEAD-SHAKE-SPLASH — 快速反向摇头产生水花意向

在有效的面部偏航采样中查找依次出现的起点、反转点和当前点。两段方向相反且都达到角差门槛后，网关取得一次水花意向。

计算顺序：end_ns-start_ns <= round(window_s*1e9) and (pivot-max(start,end) >= sweep_deg or min(start,end)-pivot >= sweep_deg)

取整：桥接偏航角发送至千分之一度。时间窗口转为整数纳秒，边界计入。。限制：面部偏航绝对值受现有 50° 上限约束。丢脸、过期、会话或校准变化、输入中断都清除候选。水域和冷却由 J08 另行判定。。条件：聚焦且有效的 live 输入，UDP v3 提供已校准的面部偏航。。

例子：0 ms 的 0°、225 ms 的 18°、450 ms 的 0° 达到门槛，消费一次意向。相同角度拖到 520 ms 则超窗。

输入参数ID：PAR-INPUT-POSE_RECEIVER-HEAD_SHAKE_SWEEP_DEGREES、PAR-INPUT-POSE_RECEIVER-HEAD_SHAKE_WINDOW_SECONDS、PAR-INPUT-HEAD_POSE-MAX_FACE_YAW、PAR-INPUT-POSE_RECEIVER-TIMEOUT_SECONDS、PAR-INPUT-POSE_RECEIVER-SOURCE_MAX_AGE_SECONDS。输出是上述表达式的结果；不是另一个独立维护的配置值。

代码来源：bridge/head_pose.py / bridge/pose_bridge.py / scripts/input/pose_receiver.gd / scripts/core/input_gateway.gd / tests/jaguar_splash_test.gd。公式状态：PROPOSED；Main 合成 UDP 检查通过；摄像头 UNVERIFIED。。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。

#### F-INPUT-TRIGGER — 双扳机单次攻击及强弱档

较轻按下的那只扳机决定档位；必须两只都松回释放门槛才重新武装。

计算顺序：pressed=left>trigger_press AND right>trigger_press; released=left<=trigger_release AND right<=trigger_release; strong=min(left,right)>strong_threshold; 上升沿且armed且冷却到期才发请求

取整：浮点计算；未显式取整。限制：以表达式中的clamp/min/max及使用条件为准。条件：当前源码分支；动态场景结果不据此冒充实测。

例子：一帧采到0.9/0.9可强攻；缓慢越过0.2通常先弱攻，后续按深不会把同次攻击升档。大于号/小于等于号不能混淆。

输入参数ID：PAR-INPUT-INPUT_GATEWAY-TRIGGER_PRESS、PAR-INPUT-INPUT_GATEWAY-TRIGGER_RELEASE、PAR-INPUT-INPUT_GATEWAY-STRONG_THRESHOLD、PAR-INPUT-INPUT_GATEWAY-ATTACK_COOLDOWN。输出是上述表达式的结果；不是另一个独立维护的配置值。

代码来源：scripts/core/input_gateway.gd:_live_intent/_attack。公式状态：UNKNOWN；UNVERIFIED（除另列启动采样值外）。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。

#### F-INPUT-HEAD — 头Pitch目标与渐进进退

先减去中立，越过死区后映射到满幅，再按加减速接近目标；后倾先刹车再等待后退。

计算顺序：a=(pitch-neutral)*pitch_sign; axis=0 if abs(a)<=deadzone else sign(a)*min(1,(abs(a)-deadzone)/(range-deadzone)); 反向先target=0; 后退等待后乘reverse_ratio; dt<=0.1; forward+=clamp(target-forward,-rate*dt,rate*dt)

取整：浮点计算；未显式取整。限制：以表达式中的clamp/min/max及使用条件为准。条件：当前源码分支；动态场景结果不据此冒充实测。

例子：相对中立15°，死区5°、满幅25°时目标0.5；由零以0.8/s接近它理论0.625s；这是输入意向，不是直接0.5m/s。

输入参数ID：PAR-INPUT-POSE_BRIDGE-CLI_PITCH_DEADZONE、PAR-INPUT-POSE_BRIDGE-CLI_PITCH_RANGE、PAR-INPUT-POSE_BRIDGE-CLI_PITCH_SIGN、PAR-INPUT-POSE_BRIDGE-CLI_REVERSE_RATIO、PAR-INPUT-POSE_BRIDGE-CLI_REVERSE_DELAY、PAR-INPUT-POSE_BRIDGE-CLI_ACCELERATION、PAR-INPUT-POSE_BRIDGE-CLI_BRAKING。输出是上述表达式的结果；不是另一个独立维护的配置值。

代码来源：bridge/head_pose.py:IntentFilter.axis/_update_head。公式状态：UNKNOWN；UNVERIFIED（除另列启动采样值外）。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。

#### F-INPUT-SHOULDER — 肩中点转向与非对称可用范围

横移先除校准肩宽，左右边界会限制可用范围，滤波后才输出转向。

计算顺序：u=(center-neutral)/calibrated_width*mirror_sign; 根据左右limits选limit; dz=min(config_deadzone,limit*0.6); target=0 if abs(u)<=dz else sign(u)*min(1,(abs(u)-dz)/max(1e-7,limit-dz)); 平滑alpha=1-exp(-dt/smoothing); 死区立即清零

取整：浮点计算；未显式取整。限制：以表达式中的clamp/min/max及使用条件为准。条件：当前源码分支；动态场景结果不据此冒充实测。

例子：若该方向limit=0.25肩宽，死区min(0.12,0.15)=0.12；位移0.15肩宽时目标约0.23077。近画面边缘limit变小后，死区也随之缩小。

输入参数ID：PAR-INPUT-POSE_BRIDGE-CLI_DEADZONE、PAR-INPUT-POSE_BRIDGE-CLI_RANGE_UNITS、PAR-INPUT-POSE_BRIDGE-CLI_SMOOTHING、PAR-INPUT-POSE_BRIDGE-CLI_MIRROR、PAR-INPUT-POSE_BRIDGE-CLI_QUALITY、PAR-INPUT-POSE_BRIDGE-CLI_TRACKING_QUALITY、PAR-INPUT-POSE_BRIDGE-CLI_REACQUIRE_QUALITY。输出是上述表达式的结果；不是另一个独立维护的配置值。

代码来源：bridge/head_pose.py:ShoulderFilter._refresh_limits/deadzone_for/update。公式状态：UNKNOWN；UNVERIFIED（除另列启动采样值外）。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。

#### F-INPUT-NEUTRAL — 动态中立的稳定与慢修正

只有在小范围内静止且母体不在返航时，才慢慢修正坐姿漂移，不能把转向当新中立。

计算顺序：leave=min(neutral_exit,deadzone_for(limit)); enter=leave*neutral_enter/neutral_exit; 质量/肩宽/上下文/稳定窗口合格后: step=neutral_drift_speed*calibrated_width*min(dt,0.1); neutral+=clamp(median_center-neutral,-step,step)

取整：浮点计算；未显式取整。限制：以表达式中的clamp/min/max及使用条件为准。条件：当前源码分支；动态场景结果不据此冒充实测。

例子：肩宽归一化值0.3，drift_speed=.003/s，合格持续1秒最多移动归一化画宽0.0009；窗口不合格则不修正。

输入参数ID：PAR-INPUT-POSE_BRIDGE-CLI_NEUTRAL_ENTER、PAR-INPUT-POSE_BRIDGE-CLI_NEUTRAL_EXIT、PAR-INPUT-POSE_BRIDGE-CLI_NEUTRAL_STABLE_SECONDS、PAR-INPUT-POSE_BRIDGE-CLI_NEUTRAL_JITTER、PAR-INPUT-POSE_BRIDGE-CLI_NEUTRAL_DRIFT_SPEED、PAR-INPUT-POSE_BRIDGE-CLI_NEUTRAL_QUALITY、PAR-INPUT-POSE_BRIDGE-CLI_NEUTRAL_WIDTH_TOLERANCE、PAR-INPUT-POSE_BRIDGE-CLI_NEUTRAL_CONTEXT_TIMEOUT。输出是上述表达式的结果；不是另一个独立维护的配置值。

代码来源：bridge/head_pose.py:ShoulderFilter._adapt_neutral。公式状态：UNKNOWN；UNVERIFIED（除另列启动采样值外）。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。

#### F-INPUT-AGE — 多进程新鲜度预算

采集延迟、发送传输和接收后的等待会共同消耗预算；重复帧不续命。

计算顺序：transit=UTC_now_ms-sent_unix_ms; age=capture_age_ms+max(0,transit); transit<-5ms拒绝; v2/v3_budget=min(timeout_seconds,source_max_age_seconds)*1000; last_valid=receive_now-ceil(age); timeout when now-last_valid>=budget; v1使用timeout_seconds

取整：age向上取整ceil，毫秒整数时钟。限制：以表达式中的clamp/min/max及使用条件为准。条件：UDP版本和会话/seq/revision/capture_id校验也必须通过。

例子：采集年龄120ms、传输20ms，则300ms总预算只剩160ms等待；不是再额外等300ms。

输入参数ID：PAR-INPUT-POSE_RECEIVER-SOURCE_MAX_AGE_SECONDS、PAR-INPUT-POSE_RECEIVER-TIMEOUT_SECONDS。输出是上述表达式的结果；不是另一个独立维护的配置值。

代码来源：scripts/input/pose_receiver.gd:_accept/_continuous/_check_timeout。公式状态：UNKNOWN；UNVERIFIED（除另列启动采样值外）。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。

#### F-INPUT-LOOK — 陀螺观察的启动确认

较快同向运动须持续足够时间并累计足够角度，才启动上下观察。

计算顺序：abs(rate)>=start_rate; 同方向accumulated_degrees>=activation_degrees AND seconds>=confirm_seconds; 激活后<=stop_rate清零; output=deadzone_normalize(rate,stop_rate,full_rate)

取整：浮点计算；未显式取整。限制：以表达式中的clamp/min/max及使用条件为准。条件：当前源码分支；动态场景结果不据此冒充实测。

例子：30°/s持续0.18s只积累5.4°，不足12°仍不启动；同速需约0.4s。键盘箭头不走这套确认。

输入参数ID：PAR-INPUT-DUALSENSE_ADAPTER-LOOK_PITCH_START_RATE、PAR-INPUT-DUALSENSE_ADAPTER-LOOK_PITCH_ACTIVATION_DEGREES、PAR-INPUT-DUALSENSE_ADAPTER-LOOK_PITCH_CONFIRM_SECONDS、PAR-INPUT-DUALSENSE_ADAPTER-LOOK_PITCH_STOP_RATE、PAR-INPUT-DUALSENSE_ADAPTER-LOOK_FULL_RATE_DEGREES。输出是上述表达式的结果；不是另一个独立维护的配置值。

代码来源：scripts/input/dualsense_adapter.gd:_camera_pitch。公式状态：UNKNOWN；UNVERIFIED（除另列启动采样值外）。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。

### 改数值之前

先从Parameter ID查询注册表的calculation_dependencies、formula_ids、scene_overrides、use_sites和runtime_assignments。后两项含词法候选，必须核对对象身份；确认覆盖链见注册表notes和[覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)。当前所属系统改变不重建Parameter ID；重命名要保留迁移别名。

未确认：绝大多数正式设计值、未采样状态的动态最终值、真实摄像头/USB/音频体感。纯配置直接赋值的公式为N/A；未知上下限或历史为UNKNOWN，不能猜测。
<!-- PARAMETER_REGISTRY_GENERATED_END -->
