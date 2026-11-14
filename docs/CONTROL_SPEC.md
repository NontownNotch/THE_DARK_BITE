# CONTROL_SPEC — 输入 / 感官合同（头肩 UDP v3，兼容 v1/v2）

以下阈值是**初始可调值**，并非实测结果；Agent 应暴露至 Inspector。

## 输入优先级与校准
1. `keyboard_demo`：启动后的首次F2切入纯键盘，停止自有摄像头进程并清除手柄选择；W/S进退、A/D转向、Space攻击、方向键←/→/↑/↓观察始终可演示。Shift/Q仍禁用，R重置，F1调试、V预览开关、F3/F4保留。再次F2恢复摄像头＋手柄模式。
2. `live_hardware`：现在是启动默认模式；InputGateway就绪后调用原有set_live流程，自动启动Python桥接/预览、选择手柄并校准，Inspector的start_live可配置启动选择。Face Pitch进退＋Pose肩中点转向＋DualSense双扳机攻击。头部中立≥1秒/12帧、肩部自然坐姿约2秒、手柄中立2秒。硬件缺失仍允许WASD/Space接管，不假报能力；T独立重校准、R重置并重校准，外部桥接仍用C/R。
3. 某个硬件断开时单独标记故障，允许键盘接管；禁止自动使用过期传感器数据继续加速。
4. **T=独立重校准**：同时请求手柄与自有MediaPipe桥接重新采集中立；立即清零母体角速度，校准/回中期间意向`motion_paused=true`阻止全部转向和位移（包括自主RETURN）。保留母体位置/朝向/返回路径、关卡阶段、敌人、进度和攻击冷却，关卡计时与敌人继续运行。采集完成后须松开W/S/A/D/Space、摇杆和扳机并让身体回中，避免旧输入立刻恢复运动；扳机重新武装。采集等待默认最多8秒（`InputGateway.recalibration_timeout_seconds`），超时/设备缺失明确提示，无效通道仍可键盘接管；F2可退出校准切回键盘。T不启动关闭的摄像头、不切模式；外部桥接无法通过父管道校准时明确提示其终端C/R。R仍为整关重置并校准。

## 头肩移动（2026-11-15 当前方案）
- 取景以头部与双肩为主；Face Landmarker VIDEO单人、`output_facial_transformation_matrixes=True`，从canonical→camera矩阵提取Rz*Ry*Rx的Pitch/Roll，归一化旋转列消除缩放，不积分角速度。Yaw超过50°、面部缺失/几何不合格或非有限角度停止进退；头角上限80°放宽至88°，实际深低头效果须实机确认。
- 转向仍用原肩部算法：Pose只读取11/12双肩，取双肩中点x和水平肩宽；`u=(中点x-中立中点)/校准肩宽×镜像符号`。头部Roll和肩线倾角均不参与转向，不读取髋部。双肩完整入镜才能校准，肩宽(0.06,0.8)；中立质量≥0.60、近期追踪≥0.40、重获≥0.55。追踪期间边界容错见下段。
- 边缘识别：不再要求全部面部点入镜；默认至少70%在画面内、所有点在[-0.12,1.12]且中心仍在画面内才放行。Pose单肩略出边缘（最多12%画幅，含边缘2%内的低质点）时，仅在已有双肩校准、另一肩质量≥0.60、当前投影肩宽为校准宽65%–135%且与固定宽推算偏差≤20%时，使用当前可见肩点+固定校准肩宽推算中点。画面内遮挡、两肩出界、深度出界或无新模型结果均不推算、不延续旧速度。
- 模型检测阈值0.45→0.40，存在/跟踪阈值分别0.35；外部肩点质量门槛及300ms有效期不变。[官方阈值接口](https://developers.google.com/edge/api/mediapipe/python/mp/tasks/vision/FaceLandmarkerOptions)。CLI可调`--detection-quality/--presence-quality/--model-tracking-quality/--edge-margin/--edge-inset/--face-visible-fraction/--head-angle-limit`；这是未实测初值，不承诺识别成功率。
- 深低头NO FACE补救：全画面VIDEO无面部结果时，每帧最多追加一次独立IMAGE实例局部重检；复用同一本机模型、不改阈值、不读新摄像头。只使用最近0.75s内已通过几何/矩阵门控的脸框定位当前帧，四周扩大35%，最长边目标384px、最多放大2倍；脸框覆盖整帧≥85%或裁切小于32px则跳过。过期捕获不重检，整条链路仍受300ms源年龄保护。
- 局部结果坐标还原到原画面，再经过既有面部几何、角度上限和30°跳变保护；只使用新推理矩阵，绝不补旧姿态/速度。重检不成功不刷新脸框年龄。局部/全图角度可能有偏差，切换手感与附加推理耗时须实测；深低头导致模型无可用五官时仍可能失败。
- 重检成功预览显示RETRY OK；已尝试但无结果显示NO FACE / RETRY FAIL。`--face-retry-seconds 0`可关闭；另可调`--face-retry-padding/--face-retry-size`。独立IMAGE实例退出时关闭，不污染VIDEO状态；控制/协议/肩部识别/手柄映射保持。
- 肩部初始中立≥2秒/12新帧，以自然坐姿的中点/肩宽中位数建立参考；中点标准差/肩宽≤0.08，肩宽标准差/中位数≤0.12。参考肩宽之后固定，中立中点可按下述保守状态机慢修正。默认单侧范围0.25肩宽、死区0.12肩宽；边缘缩短范围/死区，区外连续映射x至[-1,1]、80ms平滑，回死区清输入残留，母体按原惯性卸力。跳变确认保持。
- 动态中立三状态：ACTIVE_TURN冻结中立（亦用于不具备修正条件）；靠近中立≤0.10参考肩宽且质量合格进入NEUTRAL_CANDIDATE；连续稳定≥1秒后NEUTRAL_STABLE。已进入候选/稳定态，偏移超过0.12肩宽才退出；两阈值受实际边缘死区限制，始终不在实际转向区修正，保留滞回。
- 稳定判定不再用容易被坏点打断的峰峰值：使用中点对窗口中位数的中位绝对偏差(MAD)≤0.015参考肩宽，容忍小幅来回噪声/少数离群点。另将样本限幅到中位数±0.015肩宽，至少6帧后比较窗口前/后各1/3均值，趋势位移>0.015肩宽仍重启计时，避免将持续真实侧移视为稳定；MAD过大显示JITTER，趋势过大显示MOTION。
- 质量≥0.65、当前肩宽偏离参考≤15%；按窗口中位数为目标，每秒最多移动中立0.003参考肩宽（原0.002，提速50%），参考肩宽/运动灵敏度固定。候选1秒与进出滞回不变；持续明显偏转、失踪/低质/异常宽/单肩推算/采集断档/RETURN冻结规则保持，恢复后重收稳定窗口，重复帧不计时。
- RETURN门控：PoseReceiver只读`mother_context_path`（默认../../MotherPlaceholder）的returning布尔值，不改母体或状态机。经自有stdin每100ms及状态改变时发`neutral_context`，含allowed和sent_unix_ms；Python只在明确允许且同机UTC年龄<350ms时修正，RETURN/未知节点/外部无管道/旧或未来状态均冻结。此门控只影响自动中立，不阻断现有运动/手动T或R校准。通信有异步采样延迟，过期采取冻结策略。
- CLI配置：`--shoulder-calibration-seconds 2`、`--neutral-enter .10`、`--neutral-exit .12`、`--neutral-stable-seconds 1`、`--neutral-jitter .015`、`--neutral-drift-speed .003`、`--neutral-quality .65`、`--neutral-width-tolerance .15`、`--neutral-context-timeout .35`；原`--deadzone/--range-units/--smoothing`仍调死区/灵敏度/平滑。drift-speed=0可停修正。较大的换坐姿/换人仍须T，无法仅靠肩点区分“偏坐”和“有意持续转向”。
- 预览显示上述状态与移动的中立线，UDP诊断增加neutral_state/shoulder_neutral（不影响v3运动协议）。手工验收：F2后自然坐姿2秒→中立附近小幅偏移保持10–20秒观察慢修正；明显偏向左右持续转弯，中立线应固定；遮肩、异常肩宽与自主RETURN时固定，恢复后重新稳定；大幅改坐姿用T。
- 校准可见性修复：青色实线=当前动态中立，灰色虚线=本轮初始中立，绿色框=实际左右死区，蓝色框=当前完整转向范围。范围随中立修正重算，数字按镜像后的左右显示；不会用默认死区冒充边缘缩短后的实际值。
- 预览底部增加INITIAL/三状态、冻结/等待原因、肩部质量/0.65门槛、初始2秒或稳定1秒计时/进度条、5位小数中立坐标与相对初始的累计shift（%参考肩宽），并放大预览区域。ADJUSTING=正在微调，CENTERED=稳定但已无须微调；LOW QUALITY/WIDTH CHANGED/JITTER/TURN说明对应门控；NO GAME CONTEXT/GAME RETURN / UNKNOWN/CONTEXT EXPIRED/PARTIAL SHOULDER说明上下文或单肩推算冻结。UDP仅增加neutral_reason/neutral_progress诊断。
- 绿色死区不等于自动修正候选区：自动进入默认≤0.10肩宽，退出0.12（默认死区边缘）；取景边缘死区缩小时，候选进入范围按退出范围的5/6同比缩小。验证时只需非常小幅偏坐；若进度反复清零，查看原因行，不以放宽安全门控制造“正在校准”。实机布局和触发频率仍需用户确认。
- 中立≥1秒、≥12个独立新帧，Pitch/Roll标准差各≤2°；中断350ms重收。T游戏内独立重校准；R重置并校准；外部桥接C/R；M切换镜像并重校准。校准期间两轴为零，T保留原有暂停/回中门控。
- Pitch相对中立：低头超过5°连续前进，25°满幅；抬头先按1.5/s刹车，到零后继续抬头350ms才缓慢后退（最大15%）。加速0.8/s，回中减速到0；方向反转先归零。允许低头前进与肩部横移转向同时发生。
- 未镜像图推理；默认`--mirror`将肩中点向画面左移动映射为本人右转，预览水平翻转。方向相反设PoseReceiver.bridge_arguments=`["--no-mirror"]`，F2重启后T；俯仰反向用`["--pitch-sign","-1"]`。肩部可调`--deadzone/--range-units/--smoothing`；原roll-deadzone/roll-range/shoulder-weight参数仅为CLI兼容保留，不再影响转向。
- 两轴独立校准与失踪保护：丢脸仅清进退缓存，丢肩仅清转向；均失效或整帧过期清两轴。UDP valid/calibrated表示至少一通道已校准且可用，失效通道数值必须为0；quality取有效通道门控值最大值，面部1只是几何有效门控，绝非置信概率。单帧头角跳变>30°先拒绝头通道。新鲜重获从零恢复；换人/移动相机须T重新校准。
- 启动默认开启相机（F2关/开重试），WASD逐轴优先、Space备用攻击。相机缺失不能用手柄俯仰继续移动；手柄拔线保留相机移动。双扳机攻击/触觉路径不变。Shift/Q和手柄甩动突进/快速转身统一被网关屏蔽，两个模式都不触发。
- 原有母体局部导航、角加速度、碰撞、自主RETURN优先保持。失踪零玩家意向不禁止母体自主返回。
- 2026-11-15提高玩家左右转向：stationary_turn_scale=0.80（原0.55）、moving_turn_scale=1.00（原0.75）；满幅原地0.80rad/s、移动1.00rad/s，分别约提升45%/33%。导航turn_speed=1.0、起转/卸力参数、自主RETURN保持；实际观感待实机验收。
- 预览384px/5Hz显示双肩及P/R、turn(x)、forward(f)；V开关预览、F1调试，F3/F4保留。图像仅Python采集/内存标注，经127.0.0.1:5056供本地UI，不保存不上传。
- 预览保留面部点/姿态轴作识别诊断，恢复肩中点中立线/死区框；显示头/肩各自状态、肩宽死区、镜像、进退/转向输出、年龄与推理耗时。文字区置于画面下方，UI最小384×384；头部Roll只作诊断，不控制转向。
- 边缘放行显示FACE EDGE；单肩推算显示SHOULDER EST、推算点用空心圈（点在画外时只显示连线/状态）。完全失踪仍为LOST并清相应轴；不能把推算点称为真实可见识别。

### UDP v3（兼容v1/v2）
- 固定127.0.0.1:5055、15Hz、≤1024字节JSON；v3新增必填有限`forward∈[-1,1]`，`x`仍为转向，`side=sign(x)`。旧v1/v2仅转向、forward=0。
- 沿用v2的session/revision/calibrated/paused/capture_id/capture_age_ms/sent_unix_ms门控；源年龄+同机UTC传输+接收后等待总预算300ms。乱序、重复采集、旧revision、未来包均不能延长有效期。失效、校准、超时均将两轴归零。
- 采集线程仅保留最新帧；父stdin接受calibrate/mirror/quit，EOF退出；预览独立于输入新鲜度。Godot只管自有进程，外部桥接用终端重校准。

## DualSense 进退（历史实现，当前网关不采用）
- 手柄中立采集容许自然轻抖：`maximum_still_gyro`由0.15放宽到0.35（沿用现有API单位），`calibration_dropout_seconds=0.35`内异常帧只跳过，不计入有效时长也不清空进度；持续失效则重收。相对本轮首个有效重力方向超过`calibration_pose_tolerance_degrees=6`度时重新采集，防止把持续转动平均成中立。累计至少`calibration_seconds=2`秒有效数据且≥`minimum_calibration_samples=20`帧，用单位重力均值确定俯仰中立，采集时进退输出仍为零。游戏重力中立成功独立于原生陀螺校准标志，原生状态单独提示；不积分陀螺，不声称原生陀螺/实体设备实测完成。参数均在DualSenseAdapter Inspector，T重试、F2键盘回退保留。
- 原生手柄输入测试：Godot `Input` 能读取按键、模拟扳机；若支持运动传感器，先 `set_joy_motion_sensors_enabled` 并实机观察轴值。
- 陀螺仪提供角速度，不直接等于绝对俯仰角。**不要通过简单积分无限累计漂移**；使用加速度重力方向辅助稳定相对俯仰，记录实际正负方向。
- **前进仅两档，不按倾角连续映射速度**：相对中立向下超过`pitch_deadzone_degrees=8°`进入慢走档（约20°为慢走），固定`walk_speed_ratio=0.25`；达到`pitch_fast_degrees=45°`选择快速档，固定100%。快速档回落到42°以下切回慢档（`gait_hysteresis_degrees=3°`防边界抖档）。倾角只选档，不能瞬间改变移动速度；角度与俯仰方向仍由重力中立确定，无角速度积分。
- 模拟催动/勒停的渐进体验：`drive_acceleration=0.35/s`逐步接近档位速度，慢档起步约0.71s、慢→快约2.14s、静止直接催至快档约2.86s；由0.20/s调快，保留渐进提速。快档回到慢档倾角时，按`drive_deceleration=0.55/s`约1.36s滑行降至25%，不会瞬停。回中立按`coast_deceleration=0.35/s`滑行至0，不自动倒退。
- 向上超过死区优先勒停，`rein_braking=1.4/s`按上倾强度使用40–100%刹车力度；到0的当帧禁止倒退。停稳持续上倾`reverse_delay_seconds=0.35s`后，逐渐进入固定`reverse_speed_ratio=0.10`的极慢后退；松回中立滑停，改下倾也先刹至0再前进。这里只模仿马匹的加减速感，不宣称复现原游戏参数。原暂缓转身现按用户要求以快速上甩实现；普通后倾仍是勒停/缓慢后退。
- 进退状态仅在DualSenseAdapter内归一化为`intent.forward`，Mother不读取硬件，既有避障/自主RETURN优先。无效采样/断线/校准/模式切换/失焦/R/键盘W/S接管立即清掉缓存速度；T回中门控检查原始姿态是否回死区，避免“速度为0但仍倾斜”误放行。实际位移速度决定`water_ripple`声音/基础震动强度，慢走约为全速25%，撞停无移动波纹；声音仍为原有占位音，听感和USB手柄均UNVERIFIED。上述参数均在DualSenseAdapter导出可调，键盘W/S及无姿态左摇杆保持原先直接映射。
- 姿态不支持则以左摇杆 Y 或 W/S 做**明确标注的降级**，不算陀螺已实现。

### 甩动短动作（历史实现，当前所有入口禁用）
- 按用户要求恢复**单向甩动直接触发**：下甩发一次`dash_pressed`，上甩发一次`quick_turn_pressed`，达到条件当帧触发，不要求回弹/回到起始姿态或额外稳定确认。Shift/Q键盘路径保留。
- 检测参数在DualSenseAdapter的`flick_detector`资源内：`minimum_rate=140°/s`、gyro幅度`minimum_gyro=1.8`原生单位、同向累计`minimum_travel=18°`，再要求线性加速度峰值≥`minimum_acceleration=2.5m/s²`。适配器将`accelerometer - gravity`传入检测器，减去静态重力；加速度证据有效期与`window_seconds=0.10s`相同，允许峰值稍早于角速度达标，但不能使用更早的晃动。角速度/位移/加速度必须共同满足；仅旋转无足够线加速度、仅平移无旋转都不触发。单位/重力向量方向与实机阈值仍UNVERIFIED。
- 必须在0.10s内达到18°，超时直接作废；例如160°/s持续倾斜即使线加速度够也超时，240°/s甩动加足够线加速度可直接触发。武装需低角速度且线加速度≤`maximum_settle_acceleration=1.0m/s²`稳定`settle_seconds=0.18s`，冷却仍1s且须重新稳定，回弹不连发。无效数据/校准清候选及加速度证据，无姿态降级不发硬件动作；瞬态线加速度超普通移动范围可暂停普通进退，但有效重力/gyro/线加速度仍可联合确认甩动。真实USB识别率/误触率UNVERIFIED。
- Mother默认`dash_distance=5m`（由3m延长）、`dash_seconds=0.35s`；沿当前朝向扫掠，碰障缩短并结束，不穿墙/瞬移。`quick_turn_seconds=0.45s`内原地转180°，按A/D或Pose方向选转向，无方向时默认左转；每≤0.05rad检查中间朝向，受阻即停。`burst_cooldown=1s`，动作中不接受重叠新动作，同时下/上请求时转身优先。参数在Mother Inspector导出。
- 突进期间L2+R2/Space缓存一次攻击档位，突进结束或撞停后立即经现有CombatResolver请求攻击；不自动攻击，不绕过攻击前摇/冷却/范围，突进后正常按攻击也可衔接。RETURN优先，T/R/F2/失焦/手柄断线或运动通道失效取消短动作及缓存；T回中也必须释放Shift/Q。键盘、硬件识别与母体行为分层，主场景不修改。

## 快速转身（当前L1＋R1入口）
- F2真实输入模式下，L1/R1分别读取Godot左右肩键；两键同时处于按下状态时发一次quick_turn_pressed。进入模式/校准/失焦/重置/断线后必须先双键释放；单键不触发，按住不连发，仅释放一键不能重武装。不要求两个按钮在同一物理帧落下。
- 数字肩键不依赖相机或IMU有效性；手柄校准中及T回中门控期间禁止。T须释放肩键才能恢复；F2/T/R/失焦/手柄断线清武装，断线经motion_interrupted取消正在进行的转身。母体现有RETURN、碰撞/冷却优先规则保持。
- 沿用180°原地转身、0.45s、1s冷却与分段碰撞检查；当前左右意向选择方向，无方向默认左转。冷却内按下不缓存，须释放再按。Shift突进、Q转身及甩动入口继续禁用；L2+R2攻击与反馈保持。
- 手动验收：USB接入→F5进入→等待默认模式校准→双肩键释放→L1+R1，应原地转180°；持续按住不连转、单放一键再按无效、双放后等待冷却再按可重触发；测试T/Alt-Tab/拔线取消与重新释放，RETURN/墙边保持优先；实体USB映射和手感UNVERIFIED。

## 跟随镜头全向观察（左右 / 上下，保持水平）
- 键盘观察使用方向键←/→/↑/↓；J/K/L保留原调试功能（重置启动/跳过学习/幼体危险），I不再绑定镜头，避免与调试快捷键重叠。
- F2完成手柄中立后，水平左右旋转和抬头/低头式俯仰分别调整观察方向，可同时输入形成斜向观察；不控制母体，不滚转画面。按Godot原生gyro（rad/s）沿当前重力轴投影左右，沿去除重力分量的手柄右轴投影上下；左右仍3°/s死区、90°/s满幅。上下需同方向速度≥30°/s连续≥0.18秒且累计转过≥12°才激活，确认前不补发位移；激活后以15°/s为停止死区、90°/s满幅，速度≤15°/s立即停手动观察，反向须重新确认。短促震动、反复抖动和低于启动速度的轻移不积累；校准/无效/断线或采样间隔>100ms清确认。阈值导出为Adapter.look_pitch_start_rate/stop_rate/activation_degrees/confirm_seconds，可实机调整。右轴与重力平行时上下轴安全为0。`look_sign/look_pitch_sign`分别反向。无运动传感器不冒充姿态输入；键盘←/→左右、↑/↓上下可组合备用演示，键盘不要求陀螺确认。
- `CameraRig`默认左右24°、70°/s，上下18°、12°/s（由25°/s再次降低）；上下偏移叠加在原自动构图上。最终俯仰仅在显示帧写入，以look_pitch_response=4平滑、look_pitch_display_speed=12°/s限速；每帧最多计算50ms，卡顿后不追补跳变。输入失效立即清手动目标，但保留显示角度平滑回中；视域安全边界仍为硬限制。水平160°/垂直140°为可调游戏镜头视域，非动物学实测；扣除实际镜头角宽后限幅，实际可用偏角可能小于导出上限。视域须大于镜头自身画面角宽；不改变镜头FOV、距离配置、母体方向或敌人感知。
- 两轴各自优先响应主动观察，前进中同样可上下左右观察；每轴停止观察后统一等待`look_idle_seconds=1.8s`（原静止0.6s、前进立即），再回中。上下以`look_pitch_center_speed_degrees=3°/s`慢回中；左右保持静止20°/s、实际向前速度>0.1m/s时6°/s。某轴重新观察仅重置该轴等待，不锁定向前。100ms无新意向按失效路径处理，不延长故障等待；T/R/F2/失焦/断线/无效采样仍立即清输入目标、显示平滑回中。参数均在现有Adapter/CameraRig Inspector。
- 人工验收：F5跳过教学，方向键←/→/↑/↓及斜向组合观察；W前进同时上下左右观察，松开观察继续W应慢回中。默认模式完成校准后先轻移/短抖/触发震动，应不新增上下观察；再同向明显俯仰超过12°并保持足够速度，应缓慢启动，停下及反向应重新确认。旧问题复现：抬视角到较大角度→短暂运动数据失效/断线；回归：应连续回中且无单帧跳回，再恢复有效输入检查缓慢启动。检查窄水道/RETURN及T/Alt-Tab；实体USB误触率、跳变改善和手感仍UNVERIFIED。
- 原生传感器单位依据[Godot Input文档](https://docs.godotengine.org/en/latest/classes/class_input.html#class-input-method-get-joy-gyroscope)；本次无新增依赖、驱动或硬件完成声明。

## L2 + R2 攻击
- 两扳机都超过 0.20 视为一次 `attack_pressed` 的上升沿（由0.30前移），必须都释放到0.10或以下才能再次触发（由0.20同步下调，保留10%回差）；建议 0.8 秒冷却。网关另发`attack_released`布尔值让反馈层判断何时重建墙。
- 两者的较小值 >0.20且≤0.85 为弱攻击，>0.85 为强攻击。视觉/触觉强度对应区分；档位可调。
- 自适应扳机代码接入（USB实体手感 **UNVERIFIED**）：可攻击阶段且F2真实输入/校准完成、双扳机已释放时，以feedback模式在第1区建立8/8满强度阻力墙（10分区，8已为协议上限）；替代旧weapon的2→3区段落效果，实际墙位/峰值须实测。CombatResolver接受攻击进入前摇时（包括最终挥空），先立即发off卸力，`release_gap_seconds=0.04s`后才发24Hz、0.50s增强振动，弱/强振幅默认5/8、8/8并乘`FeedbackManager.rumble_gain`（默认0.7，输出量化为4/8、6/8，由1/8、2/8增强）；保留先卸力再振动的落差，实际振感须实测。
- 振动到期保持off，不会在持续按住时重建硬墙/重播；只有双扳机释放≤10%后才重建墙。提前释放会取消待发振动；警报优先可抑制振动，但不能阻止已接受触发的卸力。冷却/阶段/松开重武装规则保留。
- Inspector：运行时`InputGateway/DualSenseAdapter.adaptive_triggers`资源可调`enabled/resistance_start/resistance_force/release_gap_seconds/pulse_hz/pulse_start/weak_force/strong_force/pulse_seconds/python_executable`；不再使用weapon的`resistance_end`。频率1–40Hz、振动最长0.5s、卸力间隔20–100ms；F2切回/失焦/T/R/断线/退出清除并取消待发振动，Python心跳失联0.7s或stdin EOF独立清除并退出。普通水纹/命中反馈到期不会误取消正在进行的扳机振动。
- 本机Godot 4.7.2无原生扳机输出API，使用现有`.venv/Scripts/python.exe`执行`bridge/trigger_bridge.py`，经Windows自带SetupAPI/hid/kernel32输出，不增加依赖/驱动。只接受唯一可写的Sony 054c:0ce6 USB游戏手柄接口（48字节输出）；蓝牙、Edge、其他手柄、多设备歧义或Python故障均降级，F1显示原因，F2重选可重试。不把桥接成功当实机通过，始终显示`adaptive_trigger=UNVERIFIED`，与HD Haptics分开。
- 协议资料：[SDL USB布局](https://github.com/libsdl-org/SDL/blob/main/src/joystick/hidapi/SDL_hidapi_ps5.c)、[Nielk1效果字段](https://gist.github.com/Nielk1/6d54cc2c00d2201ccb8c2720ad7538db)。仅参考协议字段独立实现，无下载/导入第三方代码或二进制。
- 人工验收：USB接入单只标准DualSense→F5→Enter两次跳过教学→完成默认模式中立校准→松开L2/R2→缓慢双按，体验第1区硬墙与20%触发后的快速卸力/增强振动，并比较弱/强档；持续按住超过0.5s确认不恢复硬墙、不连发，双释放≤10%才重新出现墙。分别测试挥空、命中、警报期间卸力、触发后40ms内T/Alt-Tab/F2取消迟到振动、拔线及退出清除；键盘Space演示保留。实体墙感/响应时间/设备兼容性均UNVERIFIED。

## 反馈优先级
- 优先级：硬件安全/关闭 > 幼体警报 > 攻击冲击 > 移动波纹 > 平静底噪；不要无限叠加震动。
- `offspring_warning`: 1–2 次短脉冲 + 幼体声音；`water_ripple`: 移动时柔和短脉冲；`attack`: 明确短冲击；`threat_fade`: 逐步削弱敌方反馈；`return_home`: 轻微稳定提示。
- **基础 rumble ≠ DualSense HD Haptics**。适配器应将它们分成不同能力标志，先完成基础震动，再单独验证精细触觉与自适应扳机。
