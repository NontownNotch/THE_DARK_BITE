# MediaPipe 双肩识别与横向移动：移植指南

日期：2026-11-04。依据 Umbrella 0.6.12 源码（基线提交 `29676b2113fc92522e0faf22f307f35edfeac479`）整理。本文描述**当前实际实现**，不把早期设计目标当成已实现功能。适用于将身体左右移动输入接入另一个 Godot、Unity、Unreal 或自定义程序。

核心接口只有一个连续量：`x ∈ [-1, 1]`。双肩中点决定左右位置；手柄角度与扳机是其他独立输入。**这是摄像头图像中的横向偏移映射，不是人体三维位置重建，也不是识别手势后发出左右按键。**

## 1. 最小结构与应复制的文件

```text
摄像头 → 最新帧槽（容量 1）→ MediaPipe Pose Landmarker
       → 双肩中点 / 肩宽 / 置信度 / 捕获时间
       → 中立校准 → 肩宽归一化 → 死区 / 限幅 / 平滑
       → JSONL input → 主程序有效期与状态检查
       → x × 场景移动半宽 → 显示模型和碰撞模型
```

Python 只负责身体输入；主程序拥有体验状态、场景与暂停策略。移植这一部分**不需要 Swift、DualSense 或雨滴系统**。如果保留本项目手柄体验，继续使用现有单一 Swift 输出进程，不让姿态模块控制触觉。

| 文件（相对项目根目录） | 用途 | 移植选择 |
|---|---|---|
| `implementation/pose/__init__.py` | Python 包入口 | 复制 |
| `implementation/pose/camera.py` | OpenCV 采集、最新帧、MediaPipe 推理、可选预览 | 复制；其他系统改摄像头后端 |
| `implementation/pose/calibration.py` | 纯逻辑：数据检查、校准、映射、平滑、漏检保持 | 复制，建议先原样保留 |
| `implementation/pose/protocol.py` | 有界 JSONL、序号与会话验证 | 使用子进程时复制 |
| `implementation/pose/worker.py` | 姿态子进程、命令、心跳和输入输出 | 使用子进程时复制 |
| `implementation/assets/models/pose_landmarker_lite.task` | 本地模型 | 保留路径关系 |
| `implementation/assets/models/README.md` | 模型来源、哈希与条款提醒 | 一并保留 |
| `implementation/pyproject.toml`、`requirements.lock.txt` | 当前环境依赖 | 锁定复现；跨平台重新验证 |
| `implementation/godot/scripts/bridge_process.gd` | Godot 子进程管道和时钟估计 | Godot 可复用 |
| `implementation/godot/scripts/input_state.gd` | 输入新鲜度、运行 / 暂停门控 | 提取 pose 规则；整份还依赖手柄 |
| `implementation/godot/scripts/p3.gd` | 启停、消息分发、校准与恢复流程 | 参考集成，不必整份复制 |
| `implementation/godot/scripts/p4.gd` | 物理循环输入门控、暂停清反馈 | 有物理 / 输出时参考 |
| `implementation/godot/scripts/satin_stage.gd`、`satin_canopy.gd` | 实际显示与碰撞模型的移动 | 替换为目标项目对象 |

推荐目录仍为 `目标工程/pose/` 与 `目标工程/assets/models/`：`camera.py` 通过自身文件位置的上一级查找 `assets/models/pose_landmarker_lite.task`，`worker.py` 同样以上一级作为 Python 导入根目录。修改布局时需同步修改这两个位置。

## 2. 环境与启动

当前工程锁定 Python `>=3.13,<3.14`、`mediapipe==1.1.1`、`opencv-contrib-python==5.0.0.93`、`numpy==2.5.4`。这是本工程使用的版本，**不是对所有系统的兼容承诺**。此文依据本地代码，不涉及在线 API 或云端推理。

在已有项目根目录，可直接用现成环境启动姿态进程：

```sh
implementation/.venv/bin/python -B -u implementation/pose/worker.py \
  --backend camera --session shoulder-demo --generation 1 --camera 0
```

该命令是**主程序需管理的子进程接口**，不是独立交互演示：父程序必须持续发送心跳、发送校准命令并排空输出，否则约 1.5 秒后退出。默认后端是 `simulated`，必须显式指定 `camera` 才开摄像头。`--preview` 可额外开启内存预览。

移入新目录后，创建 Python 3.13 虚拟环境，再执行该环境的 `python -m pip install -r requirements.lock.txt`。模型 SHA-256 应为 `59929e1d1ee95287735ddd833b19cf4ac46d29bc7afddbbf6753c459690d574a`。模型来源以模型 README 为准，分发时核实相应条款。

Mac 使用 `cv2.VideoCapture(index, cv2.CAP_AVFOUNDATION)`，需要授予实际运行宿主摄像头权限。Windows / Linux 需替换为对应可用后端，例如在确认设备行为后选用 `CAP_MSMF`、`CAP_V4L2` 或 `CAP_ANY`；索引、权限、打包依赖和性能都要在目标机验证。当前代码不负责摄像头热插拔自动恢复，打开或读取失败会报错并退出，宿主需提供重启入口。

## 3. 从摄像头提取双肩

实现入口：`CameraSource.capture()`、`CameraSource.infer()`。

1. 采集线程持续读取画面；时间戳取 `cv2.read()` **完成后**的 `time.monotonic_ns()`，不是传感器曝光时刻。
2. 只保留一个最新帧槽。新帧覆盖未处理旧帧，不排长队；推理开始前已超过 300 ms 的帧直接丢弃。
3. 画面宽度超过 640 时等比缩到 640；不强制更改摄像头启动分辨率或 FPS。BGR 转 RGB 后包装为 `mp.Image(SRGB)`。
4. 使用 Pose Landmarker Lite、CPU、`RunningMode.VIDEO`、`num_poses=1`；检测、存在与追踪门槛均为 `0.45`。
5. 调用 `detect_for_video(image, timestamp_ms)`。传入时间戳取 `max(last_ms + 1, capture_ns // 1_000_000)`，保证严格递增。
6. 取第一个人的 landmarks `11`、`12`（左肩、右肩）。原始推理图像不做水平镜像。

提取公式（`x/y` 为图像归一化坐标，通常左上角为原点）：

```python
left, right = result.pose_landmarks[0][11:13]
midpoint = (left.x + right.x) / 2
width = abs(left.x - right.x)  # 水平投影肩宽，不是两点欧氏距离
confidence = min(left.visibility, right.visibility,
                 left.presence, right.presence)
```

原始候选要求两肩各自 `0.005 < x,y < 0.995`，且整幅输入图像像素标准差 `frame.std() >= 5`。后者用来排除遮住镜头后的空白图，不保证能识别所有遮挡或暗光。下游 `ShoulderSample.usable()` 还检查：

| 条件 | 当前要求 |
|---|---|
| 年龄 | `0 <= now_ns - capture_ns <= 300_000_000` |
| 中点 | 有限数，`0.005 < midpoint < 0.995` |
| 肩宽 | 有限数，`0.06 < width < 0.8` |
| 两肩 Y | 有限数，位于 `[0, 1]` |
| 置信度 | 校准 ≥0.60；重新获取 ≥0.55；近期追踪 ≥0.40 |

置信度的 0.45 是 MediaPipe 内部门槛，0.60 / 0.55 / 0.40 是本项目下游门槛，两者用途不同。近期追踪指最近有效双肩距当前不超过 750 ms；超过该时间重新要求 0.55。

当前 `num_poses=1` 不等于人物身份锁定；多人抢入画面或明显转身仍可能跳人、缩小肩宽或失去双肩。移植到多人场景需另加身份选择，不应把此方案当成多人稳定追踪。

## 4. 一次中立校准与自动移动范围

实现入口：`PoseCalibration.command("quick")`、`_neutral()`。当前体验默认只做一次中立，**不需要用户左右探边**。

中立窗口至少跨度 1.0 秒且至少 12 个新有效样本；重复捕获时间不计数。样本间隔超过 350 ms 清空窗口，孤立漏检可保留部分窗口。缓冲上限 180 个样本。完成前还要求：

```text
std(双肩中点) / median(肩宽) <= 0.08
std(肩宽) / median(肩宽)     <= 0.12
```

未满足则清空重试，进度归零。校准中点 `m0` 与校准肩宽 `w0` 均取窗口中位数。移动计算始终用**固定校准肩宽**，避免实时转身造成灵敏度不断变化。

自动范围以单侧 `0.25 × 校准肩宽` 为上限；取景接近边缘时进一步缩短。精确公式：

```python
eps = 0.000001
low = min(0.25, 0.75 * max(eps, (m0 - w0 / 2 - 0.005) / w0))
high = min(0.25, 0.75 * max(eps, (1 - 0.005 - m0 - w0 / 2) / w0))
# low/high 分别为图像向左/向右可用余量对应的肩宽单位
left, right = (-high, low) if mirror else (-low, high)
```

默认 `mirror=True`，因此图像向左的偏移变为正向游戏位移。每次 quick / 自动范围 recenter 都重算范围，不能照搬旧校准结果。例：`m0=0.5, w0=0.4`，两侧范围均为 0.25 肩宽；中点移动约 0.1 个画面宽度即可到端点，不需整个人移出摄像头。

`recenter` 在已有自动范围时继续采用 quick；旧式 measured 模式存在有效左右范围时会保留该范围。`neutral → left → right → finish` 是兼容的旧流程，**只发 neutral 不会自动 ready**。移植默认应发 quick。

## 5. 将识别值换算为平滑位置

实现入口：`PoseCalibration.update()`、`map_units()`。

先转换为校准肩宽单位：

```python
u = (midpoint - m0) / w0 * (-1 if mirror else 1)
limit = right if u > 0 else -left
dead = min(0.04, max(0, limit) * 0.16)
if abs(u) <= dead:
    target = 0
else:
    target = math.copysign(min(1, (abs(u) - dead)
                                  / max(0.0000001, limit - dead)), u)
```

两侧可有不同范围与死区。常规范围 0.25 时死区为 0.04 肩宽，越界输出封顶 ±1；保留极小分母保护，**不能增加较大的最小范围或分母下限**，否则偏侧取景又会到不了端点。

然后按新有效样本的时间差做指数平滑：

```python
dt = min(0.1, max(0, (capture_ns - previous_valid_capture_ns) / 1e9))
alpha = 1 - math.exp(-dt / 0.08)
smooth_x += (target - smooth_x) * alpha
```

首次无历史时 `dt=0.1`。时间常数 80 ms，不是固定每帧权重；只有新有效捕获时间才推进位置。漏检保持期间冻结 `smooth_x`，不会按预测继续移动。主程序无需再叠一层重平滑。

另有单帧跳点抑制（仅 ready 阶段）：中点相较上次有效值跳变超过 `max(0.10, w0 × 0.65)` 时，先拒绝。下一新样本若在候选之后不足 300 ms，且距候选小于 `w0 × 0.18`，才视为确认。被拒绝的跳点计入 `rejected_jumps`，可使用短漏检保持；这不是人体身份识别。

## 6. JSONL 子进程协议

完整协议见 [protocol/README.md](implementation/protocol/README.md)。每行 UTF-8 JSON，以 LF 结束，最多 65536 字节；stdout 只发协议，诊断写 stderr。双方都必须排空标准流，不能在画面线程阻塞等待整行。

宿主 → worker，示例（时间 / 序号由宿主实时生成）：

```json
{"v":1,"source":"godot","type":"calibrate","seq":1,"session_id":"shoulder-demo","generation":1,"sent_ns":1000000,"clock":"godot_ticks_us","payload":{"stage":"quick"}}
{"v":1,"source":"godot","type":"heartbeat","seq":2,"session_id":"shoulder-demo","generation":1,"sent_ns":2000000,"clock":"godot_ticks_us","payload":{}}
```

即使新宿主不是 Godot，复用现有 worker 也需使用 `source="godot"`；如要改名，双方校验器必须一起修改。`seq` 每个方向递增，允许间断，拒绝重复 / 倒序；重启换 `session_id` 或代号。

worker → 宿主，以下仅示意 input 的关键字段，实际还包含校准与采集诊断：

```json
{"v":1,"source":"pose","type":"input","seq":8,"session_id":"shoulder-demo","generation":1,"sent_ns":2000000000,"clock":"monotonic_ns","backend":"camera","payload":{"valid":true,"tracking_held":false,"tracking_age_ms":0,"tracking_hold_ms":750,"x":0.2,"calibrated":true,"capture_ns":1980000000,"capture_age_ms":20,"inference_ms":12,"shoulder_mid_x":0.48,"shoulder_width":0.4,"shoulder_confidence":0.9,"shoulder_y":[0.4,0.4],"raw_shoulder_units":0.05,"rejected_jumps":0,"calibration":{"phase":"ready","mirror":true,"revision":1}}}
```

`x` 已完成归一化、死区与平滑；宿主**不要再次按肩宽缩放**。`valid` 表示当前真实观测是否有效，不代表当前会话允许移动。`tracking_held` 表示可短暂保留最后位置的候选条件，不等于 valid，也不能用于开始 / 恢复 / 中立校准。

worker 约 30 Hz 发布快照，不代表摄像头或 MediaPipe 实际达到 30 FPS；重复快照不会刷新捕获时间。worker 输出最多 64 条待发送消息，尚未发送的旧 input 被最新替代，输入命令队列最多 128 条。父管道 EOF、父 PID 改变或 1.5 秒没有有效控制命令时退出。

### 时间域与传输年龄

Python `monotonic_ns` 与 Godot `ticks_usec` **不能假定零点相同**。Godot 每约 200 ms 发 heartbeat 和 ping；ping 包含本地 `host_us`，pong 回显 `echo_host_us` 与 worker `receive_ns`。当前桥接估计：

```text
offset_us = receive_ns / 1000 - (host_send_us + host_receive_us) / 2
transit_ms = max(0, (local_now_us + offset_us - sent_ns / 1000) / 1000)
```

收到 input 时，将 `transit_ms` 加到 `capture_age_ms` 和 `tracking_age_ms`，保存本地接收时间；每次使用时再加接收后的等待时间。尚无有效 RTT 估计时，当前实现先不加传输估计，只检查源年龄与本地等待。该估计不是曝光到显示的物理延迟测量，也不能保证严格单向延迟精度。

## 7. 漏检、断流与暂停：必须一起移植

有效期检查入口：Python `update()` + Godot `input_state.pose_ready()`。允许继续运行的条件：

| 情况 | 处理 |
|---|---|
| 已校准、真实观测 valid，源年龄 + 传输估计 + 本地等待 ≤300 ms | 使用最新 x |
| 已在 running，当前 valid=false，但 tracking_held=true，当前捕获总年龄 ≤300 ms，最近有效双肩总年龄在 0–750 ms | 保持最后 x；其他独立输入可继续 |
| 双肩持续无效超过 750 ms | 暂停，停止反馈 |
| 相机冻结 / 推理停滞 / 管道积压使捕获总年龄 >300 ms | 立即按过期暂停，不等待 750 ms |
| 校准 / 开始 / 恢复 | 必须真实有效，不能使用 held |
| 暂停后双肩重新出现 | 保持暂停，重新中立并手动开始 |

750 ms 仅宽容**新鲜画面中短暂缺少双肩**。不要靠持续收到 JSON、heartbeat、preview 或 pong 刷新身体输入有效期。图像时间不变但快照不断输出，也仍会在 300 ms 预算耗尽后失效。

原项目曾出现渲染循环允许 held、物理接触循环仍按严格 valid 暂停的问题，导致已经增加容错却仍误暂停。必须让显示、物理、输出调度使用**同一个 ready 判定**，例如运行时均调用 `ready(now_us, true)`，开始 / 恢复使用严格判定。

Umbrella 的暂停会冻结位置、清接触队列并向唯一反馈进程发送 stop；原生输入丢失还清展开与倾角。其他项目应换成自己的停止行为，不能只把画面上的 x 停住而继续输出旧事件。

## 8. 主程序如何真正移动对象

现有调用链：

```text
p3._dispatch_message()
  → 合并传输年龄，保存 inputs.pose 与本地接收时刻
input_state.tick()
  → 仅 running 时 inputs.x = pose.x
p3._process()
  → stage.set_umbrella(inputs.x, pitch, opening, roll)
satin_stage.set_umbrella()
  → 显示模型与倒影 node.position.x = x × 2.3
  → world.canopy.set_state(x, pitch, opening, roll)
p4._physics_process()
  → 再检查同一 ready 规则，world.step(state)
  → 真实碰撞几何同样使用 x × 2.3
```

`2.3` 是 Umbrella 的场景横向移动半宽，**不是 MediaPipe 参数**。换项目时改为自身的移动范围；2D 可用像素，3D 可用世界单位。保持校准时的对象原点 `origin_x`：

```gdscript
# 接入位置片段：已通过消息校验、年龄检查和运行态门控之后调用。
func apply_body_x(pose_payload: Dictionary) -> void:
    var normalized_x := clampf(float(pose_payload["x"]), -1.0, 1.0)
    var target_x := origin_x + normalized_x * travel_half_width
    umbrella.position.x = target_x
    # 碰撞若不是 umbrella 的子节点，也必须用同一个 target_x 更新。
```

不要直接把 `shoulder_mid_x` 乘屏幕宽度；那样跳过中立、体型适配与稳定处理。也不要用移动后的模型位置再做第二次相对累加；此输入给的是绝对目标位置，不是每帧速度。身体只写位置，手柄只写角度 / 展开，防止覆盖彼此。

### 不经 JSONL 的最小复用示例

以下适用于同一个 Python 进程，要求 `pose/` 与 `assets/models/` 按第 1 节放置。它只打印移动值，**不是完整引擎宿主**；不包含场景暂停 / 恢复交互，也不会控制设备输出：

```python
import time
from pose.camera import CameraSource
from pose.calibration import PoseCalibration

camera = CameraSource(0, preview=False)
mapping = PoseCalibration(mirror=True)
mapping.command("quick")
try:
    while True:
        if camera.error:
            raise RuntimeError(camera.error)
        p = mapping.update(camera.snapshot(), time.monotonic_ns())
        if p["calibrated"] and p["valid"]:
            print(f'x={p["x"]:+.3f}')
        time.sleep(1 / 30)
finally:
    camera.close()
```

生产宿主仍须实现第 7 节的运行状态门控。单进程方案没有管道传输年龄，但仍必须验证捕获时间；不要以这段打印循环替代完整的暂停策略。

## 9. 校准和恢复的宿主流程

1. 启动 worker，确认 capabilities 与真实 camera input 到达；排空 stdout / stderr 并定期 heartbeat。
2. 用户主动校准时发送 `calibrate {stage: quick}`，记录返回的请求 seq。
3. 等待**本轮请求 ack**，观察本轮进入 neutral，再等待 ready / calibrated；不要把上一轮残留 ready 当作本轮完成。
4. 原项目还同时等待手柄校准的本轮完成事件，宿主约 6 秒超时显示重试。肩部模块本身没有 6 秒自动成功或自动退出中立的逻辑。
5. 校准完成后进入等待手动开始。原项目要求真实有效双肩、手柄可用、L2/R2 均 <0.05，且 `abs(raw_shoulder_units) <=0.15`；发送 native resume，待 `stopped=false` 才进入 running。若只移植身体输入，移除手柄门槛，但保留明确开始与真实肩部有效检查。
6. 持续失效暂停后，恢复入镜、重新中立、手动开始。关闭时先关闭输出，再 shutdown 子进程、排空管道，超时清理进程与句柄。

镜像可通过 `calibrate {stage: mirror}` 切换；会重置校准，需要重新中立。原项目预览跟随镜像，但图像只在显示时 flip。若目标宿主已镜像输入图像，必须重新确认符号，避免重复翻转。

## 10. 参数调整与常见故障

| 现象 | 优先检查 / 调整 |
|---|---|
| 要挪很远才能到两端 | `AUTO_RANGE_SHOULDER_UNITS` 当前 0.25；减小会更灵敏。检查是否误用旧 0.6 范围、实时肩宽或二次归一化 |
| 极端偏侧取景到不了端点 | 是否保留按边缘余量缩短的范围；是否添加了过大的最小范围 / 分母下限 |
| 左右反向 | 原始摄像头是否已 flip；mapping mirror 是否重复翻转 |
| 中立抖动 | 死区与 80 ms 平滑；确认没有每帧积分位移 |
| 短漏检仍立即停 | 物理循环是否还用严格 valid；是否有另一个全局 fresh() 门槛绕过 held |
| 遮住镜头后永不暂停 | 是否把 held 当 valid，或用新消息到达时间覆盖捕获时间 |
| 校准进度满但不开始 | ready 不等于 running；检查本轮 ack / neutral / 完成事件，手柄门槛与手动开始，不要自动放行 |
| 转身或旁人经过跳动 | 单人模型不是身份锁定；检查肩宽门槛、跳点计数，必要时增加身份选择 |
| 延迟逐渐增大 | 是否改成排队处理所有帧；推理帧槽必须最新优先 |

调参顺序建议：先确认方向，再调范围，再调死区和平滑；最后调整识别置信度。不要通过延长 300 ms 断流预算掩盖推理过慢；也不要不断延长 750 ms 保持掩盖持续丢肩。接近画面边缘时原实现可产生很小的范围，目标项目应验证灵敏度与安装位置，避免未经测试直接套用。

## 11. 隐私、诊断与验收

默认不存摄像头图片 / 视频。可选预览约 5 Hz、宽 384 px、JPEG quality 55，编码图像 ≤40000 字节；通过独立 preview 消息传给显示端，在日志分流前剔除，截图时隐藏。预览不参与输入有效期。移植者若记录完整协议流，必须特别过滤 preview，否则会改变本项目的隐私行为。

建议保留不含图像的指标：捕获 / 推理数、覆盖旧帧数、丢弃过期帧数、读取失败数、推理耗时、捕获总年龄、tracking_age、rejected_jumps、校准 revision / profile、暂停原因。不要把 inference_ms 单独称为端到端延迟。

已有自动化可重复执行（在本项目根目录）：

```sh
implementation/.venv/bin/python -B -m unittest discover \
  -s implementation/tests -p test_p3_pose.py -v
godot --headless --path implementation/godot \
  --script res://tests/test_p3_inputs.gd
godot --headless --path implementation/godot \
  --script res://tests/test_recovery.gd
```

这些测试不打开摄像头，覆盖校准、固定肩宽映射、边缘可达性、镜像 / 限位、帧覆盖、空白图过滤、跳点、置信度滞回、短漏检保持、旧时间戳过期、输入独立性与恢复门控。它们证明逻辑，不证明目标摄像头性能或手感。本文整理时的重跑日志见 [文档核对记录](implementation/records/shoulder-porting/README.md)。

移植后最少做一次人工检查：

- 约 1 秒中立后，较小身体偏移能到两端并自然回中；不同距离与偏侧取景分别检查。
- 左右方向自然，轻微转身不频繁误暂停；手柄角度 / 开合与身体位置独立。
- 半秒左右短遮挡可保持位置；完全遮挡约 2 秒应已暂停并停止输出。
- 相机 / 姿态进程断流不能被 heartbeat 或连续旧快照掩盖；重新出现不能自行开始。
- 检查目标系统权限、重启与退出清理；确认日志没有摄像头图像。

原项目人工反馈：0.6.4 修正版用户确认误暂停与遮挡处理“现在一切都正常了”；0.6.5 第二版校准“目前的校准可以接受了”；0.6.7 小幅移动范围“目前可以接受”。对应证据在 `records/pose-stability/`、`records/fast-calibration/`、`records/body-range/`。这些结论属于原 Mac 短测，**不能转记为移植后的新设备验收，也不证明长期稳定性**。

## 12. 移植完成检查表

- [ ] 模型与依赖可在目标机加载，摄像头后端 / 权限正确。
- [ ] 肩部索引、坐标方向、固定校准肩宽与一次 quick 校准正确。
- [ ] x 已归一化；显示与碰撞共用同一位置，不重复累加或缩放。
- [ ] 最新帧容量 1，输入 / 输出有界，主画面线程不阻塞。
- [ ] 捕获年龄与最近有效肩部年龄分开计算，所有循环共用门控。
- [ ] 暂停 / 恢复 / 重启 / 退出行为完整，旧会话与旧校准不误用。
- [ ] 自动化结果与目标机人工结果分别保存，图像默认不记录。
