# CONTROL_SPEC — 输入 / 感官合同（肩部 UDP v2，兼容 v1）

以下阈值是**初始可调值**，并非实测结果；Agent 应暴露至 Inspector。

## 输入优先级与校准
1. `keyboard_demo`：始终可用，W/S=前进/后退，A/D=左/右意向，空格=攻击，Shift=短突进，Q=快速转身，R=重置并校准中立，F1=显示/隐藏调试，F2=切换真实输入与键盘演示，V=独立开关游戏内预览；保留F3空间调试/F4相机总览。
2. `live_hardware`：F2自动启动现有Python桥接和游戏内预览；Pose连续转向 + DualSense俯仰/扳机相互独立。身体中立至少1秒、12个新有效帧；手柄保持中立2秒。R保留游戏重置/手柄校准，并向自有桥接发送新一轮肩部校准命令；旧revision不得完成新请求。外部桥接用其终端/预览C/R校准。
3. 某个硬件断开时单独标记故障，允许键盘接管；禁止自动使用过期传感器数据继续加速。
4. **T=独立重校准**：同时请求手柄与自有MediaPipe桥接重新采集中立；立即清零母体角速度，校准/回中期间意向`motion_paused=true`阻止全部转向和位移（包括自主RETURN）。保留母体位置/朝向/返回路径、关卡阶段、敌人、进度和攻击冷却，关卡计时与敌人继续运行。采集完成后须松开W/S/A/D/Space、摇杆和扳机并让身体回中，避免旧输入立刻恢复运动；扳机重新武装。采集等待默认最多8秒（`InputGateway.recalibration_timeout_seconds`），超时/设备缺失明确提示，无效通道仍可键盘接管；F2可退出校准切回键盘。T不启动关闭的摄像头、不切模式；外部桥接无法通过父管道校准时明确提示其终端C/R。R仍为整关重置并校准。

## 上身左右（MediaPipe）
- 用双肩中点相对校准中立位置的横向偏差，必要时参考肩线角度；**横向偏移和旋转不能无条件相加**。
- 从landmark 11/12取中点与水平投影肩宽；不镜像推理图，只镜像显示和意向符号。原始双肩x/y须在(0.005,0.995)，肩宽(0.06,0.8)，空白帧像素标准差<5不推理。CPU VIDEO单人模型，内部阈值0.45；中立≥0.60、近期追踪≥0.40、重新获取≥0.55。单人检测不等于身份锁定。
- 中立窗口≥1秒且≥12个独立捕获，间隔>350ms重收；中点标准差/肩宽中位数≤0.08，肩宽标准差/中位数≤0.12。中立中点m0与肩宽w0用中位数固定，之后实时肩宽不改变灵敏度。
- `u=(midpoint-m0)/w0 × mirror_sign`；左右默认单侧范围0.25肩宽，按取景边缘余量缩短，公式沿指南保留1e-7分母保护。死区`min(0.12,limit×0.60)`肩宽：正常取景中立两侧各12%校准肩宽内不转向，进入死区立即清输入平滑残留为0，母体仍按原惯性减速且保留朝向；边缘取景按范围缩短死区，保留端点可达性。区外连续映射到x∈[-1,1]、80ms指数平滑（dt最多100ms）；预览标出死区边界并显示READY: CENTER。可用`--deadzone`调整。
- `intent.turn=x`是渐进转向意向：`turn_speed=1.0rad/s`保留为导航上限，玩家原地/满速转向比例为`stationary_turn_scale=0.55`/`moving_turn_scale=0.75`，按进退强度插值；原地可慢转，满速前进弧线更宽。A/D为±1、优先接管，Pose轻偏移仍对应轻转向。
- 母体`steering_response=1.2rad/s²`逐渐起转、`steering_brake=1.8rad/s²`卸力；反向必须先将旧角速度降至0，下一帧才向新方向加力。中立只刹住转势并保留最终朝向，不追加路线意向。按实际角速度以`turn_slowdown=0.2`适度收进退速度（默认满幅移动转向收速15%）；键盘/摇杆松开进退立即停止位移，手柄俯仰采用下述两档与滑行。参数均在Mother Inspector，局部避障/岔口/RETURN优先及其导航转速保持；不改输入死区、摄像头、模型或相机。
- 单帧中点跳变>max(0.10画幅,0.65w0)先拒绝；300ms内下一独立帧距候选<0.18w0才确认。丢肩立即输出零新转向，不保留非零转速；超过750ms或采集过期标记paused，新鲜且质量≥0.55的肩部自动解除暂停，无需R，沿用中立/肩宽并重新计算当前意向，跳变仍须确认。R/C仍可重新中立。手柄与键盘不因丢肩失效。
- 采集线程容量1最新帧槽，读帧完成时记monotonic捕获时刻，推理图宽度限640；推理前过300ms丢弃。预览384px、5Hz，显示肩点/中点/中立线、x/质量/年龄/校准状态。自动启动时Python在内存生成已标注缩小JPEG，经127.0.0.1:5056 HTTP供Godot UI按需读取，不保存文件、不经UDP发送；V隐藏预览不停止Pose，F1只隐藏调试；1秒无新预览则清图并提示等待。独立CLI默认仍用OpenCV窗口，C/R重校准、M镜像并重校准、Q/关闭窗口退出桥接。
- 游戏内预览不夺取焦点；应用失焦时游戏意向清零，回到游戏以新鲜输入恢复。F2关闭摄像头；预览通道故障不影响意向UDP。

### UDP v2 与有效期
- 本机127.0.0.1:5055、≤1024字节JSON，15Hz；`v/seq/side/quality/valid`保留，v1仍兼容。
- v2必填：`x`有限且[-1,1]、`side=sign(x)`、非空`session`≤64字符、非负整数`revision`与`capture_id`、布尔`calibrated/paused`、非负有限`capture_age_ms`、有限`sent_unix_ms`。只有valid且calibrated且未paused才可用；无效/过期x一律归零。
- 源年龄 + `max(0,本机UTC接收时刻-sent_unix_ms)` + Godot接收后等待≤300ms；不同进程单调时钟零点不比较。明显未来发送时刻拒绝，UTC跳变保守停转；这是读帧完成到消费的预算，不是曝光到显示的物理测量。
- capture_id重复/乱序、seq重复/乱序、旧session/旧revision不能刷新有效期；新session仅完整静默后或自有进程重启清理后接受。R等待更大revision，校准未完成不放行。诊断`preview_shown/inference_ms/overwritten/discarded/rejected_jumps`不刷新身体有效期。
- 自有子进程stdin接收有界JSON行`{"command":"calibrate"}`；父管道EOF退出。Godot持续非阻塞排空stdout/stderr。v1仍按原330ms本地超时（目标≤350ms）；v2同时受300ms源数据总预算约束。

## DualSense 进退
- 手柄中立采集容许自然轻抖：`maximum_still_gyro`由0.15放宽到0.35（沿用现有API单位），`calibration_dropout_seconds=0.35`内异常帧只跳过，不计入有效时长也不清空进度；持续失效则重收。相对本轮首个有效重力方向超过`calibration_pose_tolerance_degrees=6`度时重新采集，防止把持续转动平均成中立。累计至少`calibration_seconds=2`秒有效数据且≥`minimum_calibration_samples=20`帧，用单位重力均值确定俯仰中立，采集时进退输出仍为零。游戏重力中立成功独立于原生陀螺校准标志，原生状态单独提示；不积分陀螺，不声称原生陀螺/实体设备实测完成。参数均在DualSenseAdapter Inspector，T重试、F2键盘回退保留。
- 原生手柄输入测试：Godot `Input` 能读取按键、模拟扳机；若支持运动传感器，先 `set_joy_motion_sensors_enabled` 并实机观察轴值。
- 陀螺仪提供角速度，不直接等于绝对俯仰角。**不要通过简单积分无限累计漂移**；使用加速度重力方向辅助稳定相对俯仰，记录实际正负方向。
- **前进仅两档，不按倾角连续映射速度**：相对中立向下超过`pitch_deadzone_degrees=8°`进入慢走档（约20°为慢走），固定`walk_speed_ratio=0.25`；达到`pitch_fast_degrees=45°`选择快速档，固定100%。快速档回落到42°以下切回慢档（`gait_hysteresis_degrees=3°`防边界抖档）。倾角只选档，不能瞬间改变移动速度；角度与俯仰方向仍由重力中立确定，无角速度积分。
- 模拟催动/勒停的渐进体验：`drive_acceleration=0.35/s`逐步接近档位速度，慢档起步约0.71s、慢→快约2.14s、静止直接催至快档约2.86s；由0.20/s调快，保留渐进提速。快档回到慢档倾角时，按`drive_deceleration=0.55/s`约1.36s滑行降至25%，不会瞬停。回中立按`coast_deceleration=0.35/s`滑行至0，不自动倒退。
- 向上超过死区优先勒停，`rein_braking=1.4/s`按上倾强度使用40–100%刹车力度；到0的当帧禁止倒退。停稳持续上倾`reverse_delay_seconds=0.35s`后，逐渐进入固定`reverse_speed_ratio=0.10`的极慢后退；松回中立滑停，改下倾也先刹至0再前进。这里只模仿马匹的加减速感，不宣称复现原游戏参数。原暂缓转身现按用户要求以快速上甩实现；普通后倾仍是勒停/缓慢后退。
- 进退状态仅在DualSenseAdapter内归一化为`intent.forward`，Mother不读取硬件，既有避障/自主RETURN优先。无效采样/断线/校准/模式切换/失焦/R/键盘W/S接管立即清掉缓存速度；T回中门控检查原始姿态是否回死区，避免“速度为0但仍倾斜”误放行。实际位移速度决定`water_ripple`声音/基础震动强度，慢走约为全速25%，撞停无移动波纹；声音仍为原有占位音，听感和USB手柄均UNVERIFIED。上述参数均在DualSenseAdapter导出可调，键盘W/S及无姿态左摇杆保持原先直接映射。
- 姿态不支持则以左摇杆 Y 或 W/S 做**明确标注的降级**，不算陀螺已实现。

### 甩动短动作（阈值为初值，USB手感UNVERIFIED）
- 按用户要求恢复**单向甩动直接触发**：下甩发一次`dash_pressed`，上甩发一次`quick_turn_pressed`，达到条件当帧触发，不要求回弹/回到起始姿态或额外稳定确认。Shift/Q键盘路径保留。
- 检测参数在DualSenseAdapter的`flick_detector`资源内：`minimum_rate=140°/s`、gyro幅度`minimum_gyro=1.8`原生单位、同向累计`minimum_travel=18°`，再要求线性加速度峰值≥`minimum_acceleration=2.5m/s²`。适配器将`accelerometer - gravity`传入检测器，减去静态重力；加速度证据有效期与`window_seconds=0.10s`相同，允许峰值稍早于角速度达标，但不能使用更早的晃动。角速度/位移/加速度必须共同满足；仅旋转无足够线加速度、仅平移无旋转都不触发。单位/重力向量方向与实机阈值仍UNVERIFIED。
- 必须在0.10s内达到18°，超时直接作废；例如160°/s持续倾斜即使线加速度够也超时，240°/s甩动加足够线加速度可直接触发。武装需低角速度且线加速度≤`maximum_settle_acceleration=1.0m/s²`稳定`settle_seconds=0.18s`，冷却仍1s且须重新稳定，回弹不连发。无效数据/校准清候选及加速度证据，无姿态降级不发硬件动作；瞬态线加速度超普通移动范围可暂停普通进退，但有效重力/gyro/线加速度仍可联合确认甩动。真实USB识别率/误触率UNVERIFIED。
- Mother默认`dash_distance=5m`（由3m延长）、`dash_seconds=0.35s`；沿当前朝向扫掠，碰障缩短并结束，不穿墙/瞬移。`quick_turn_seconds=0.45s`内原地转180°，按A/D或Pose方向选转向，无方向时默认左转；每≤0.05rad检查中间朝向，受阻即停。`burst_cooldown=1s`，动作中不接受重叠新动作，同时下/上请求时转身优先。参数在Mother Inspector导出。
- 突进期间L2+R2/Space缓存一次攻击档位，突进结束或撞停后立即经现有CombatResolver请求攻击；不自动攻击，不绕过攻击前摇/冷却/范围，突进后正常按攻击也可衔接。RETURN优先，T/R/F2/失焦/手柄断线或运动通道失效取消短动作及缓存；T回中也必须释放Shift/Q。键盘、硬件识别与母体行为分层，主场景不修改。

## L2 + R2 攻击
- 两扳机都超过 0.20 视为一次 `attack_pressed` 的上升沿（由0.30前移），必须都释放到0.10或以下才能再次触发（由0.20同步下调，保留10%回差）；建议 0.8 秒冷却。网关另发`attack_released`布尔值让反馈层判断何时重建墙。
- 两者的较小值 >0.20且≤0.85 为弱攻击，>0.85 为强攻击。视觉/触觉强度对应区分；档位可调。
- 自适应扳机代码接入（USB实体手感 **UNVERIFIED**）：可攻击阶段且F2真实输入/校准完成、双扳机已释放时，以feedback模式在第1区建立8/8满强度阻力墙（10分区，8已为协议上限）；替代旧weapon的2→3区段落效果，实际墙位/峰值须实测。CombatResolver接受攻击进入前摇时（包括最终挥空），先立即发off卸力，`release_gap_seconds=0.04s`后才发24Hz、0.50s增强振动，弱/强振幅默认5/8、8/8并乘`FeedbackManager.rumble_gain`（默认0.7，输出量化为4/8、6/8，由1/8、2/8增强）；保留先卸力再振动的落差，实际振感须实测。
- 振动到期保持off，不会在持续按住时重建硬墙/重播；只有双扳机释放≤10%后才重建墙。提前释放会取消待发振动；警报优先可抑制振动，但不能阻止已接受触发的卸力。冷却/阶段/松开重武装规则保留。
- Inspector：运行时`InputGateway/DualSenseAdapter.adaptive_triggers`资源可调`enabled/resistance_start/resistance_force/release_gap_seconds/pulse_hz/pulse_start/weak_force/strong_force/pulse_seconds/python_executable`；不再使用weapon的`resistance_end`。频率1–40Hz、振动最长0.5s、卸力间隔20–100ms；F2切回/失焦/T/R/断线/退出清除并取消待发振动，Python心跳失联0.7s或stdin EOF独立清除并退出。普通水纹/命中反馈到期不会误取消正在进行的扳机振动。
- 本机Godot 4.7.2无原生扳机输出API，使用现有`.venv/Scripts/python.exe`执行`bridge/trigger_bridge.py`，经Windows自带SetupAPI/hid/kernel32输出，不增加依赖/驱动。只接受唯一可写的Sony 054c:0ce6 USB游戏手柄接口（48字节输出）；蓝牙、Edge、其他手柄、多设备歧义或Python故障均降级，F1显示原因，F2重选可重试。不把桥接成功当实机通过，始终显示`adaptive_trigger=UNVERIFIED`，与HD Haptics分开。
- 协议资料：[SDL USB布局](https://github.com/libsdl-org/SDL/blob/main/src/joystick/hidapi/SDL_hidapi_ps5.c)、[Nielk1效果字段](https://gist.github.com/Nielk1/6d54cc2c00d2201ccb8c2720ad7538db)。仅参考协议字段独立实现，无下载/导入第三方代码或二进制。
- 人工验收：USB接入单只标准DualSense→F5→Enter两次跳过教学→F2→完成中立校准→松开L2/R2→缓慢双按，体验第1区硬墙与20%触发后的快速卸力/增强振动，并比较弱/强档；持续按住超过0.5s确认不恢复硬墙、不连发，双释放≤10%才重新出现墙。分别测试挥空、命中、警报期间卸力、触发后40ms内T/Alt-Tab/F2取消迟到振动、拔线及退出清除；键盘Space演示保留。实体墙感/响应时间/设备兼容性均UNVERIFIED。

## 反馈优先级
- 优先级：硬件安全/关闭 > 幼体警报 > 攻击冲击 > 移动波纹 > 平静底噪；不要无限叠加震动。
- `offspring_warning`: 1–2 次短脉冲 + 幼体声音；`water_ripple`: 移动时柔和短脉冲；`attack`: 明确短冲击；`threat_fade`: 逐步削弱敌方反馈；`return_home`: 轻微稳定提示。
- **基础 rumble ≠ DualSense HD Haptics**。适配器应将它们分成不同能力标志，先完成基础震动，再单独验证精细触觉与自适应扳机。
