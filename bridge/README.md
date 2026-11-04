# MediaPipe 肩部桥接 — Windows / UDP v2

当前功能在本项目已有Python 3.11、MediaPipe/OpenCV及模型上原位实现，未复制Umbrella目录、未升级依赖。F5→F2自动开启摄像头与游戏右下角预览，V独立开关；肩部连续偏移控制母体转向速度，俯仰/扳机保持独立。母体只读意向，不读取图像；目录和主场景不变。

## 当前运行与调参

- 保持身体中立约1秒且至少12个新有效帧；手柄静止2秒。Python在内存生成已标注缩小JPEG，经127.0.0.1:5056 HTTP在游戏显示双肩、中点/中立线、x、质量与捕获年龄；图像不保存、不上传、不经UDP发送，Godot不接触原始摄像头帧。
- 游戏内V独立开关预览，隐藏后Pose继续；F1调试、F3空间调试、F4相机总览保留。在游戏按R重置并重新校准手柄/自有肩部桥接。独立CLI预览中C/R只重新校准身体；M切换镜像并重校准；Q或关闭窗口结束桥接。F2切回键盘并关闭自有摄像头。
- 游戏内预览不夺取焦点；应用失焦期间游戏意向为零，回到游戏仅采用新鲜输入。丢肩超过750ms或采集超过300ms先清零暂停，重新入镜且新鲜质量≥0.55自动恢复，沿用中立并按当前位置计算意向；摄像头移动后仍应R/C重校准。手柄进退/攻击和键盘接管始终独立。
- 默认范围为单侧0.25校准肩宽；中立两侧各0.12肩宽内不新增转向，进入死区立即清输入残留，区外80ms平滑。预览框标出死区，区内显示READY: CENTER；可用`--deadzone 0.12`调节。偏侧取景死区最多占单侧可用范围60%，保持端点可达。超过死区后偏移越大转向越快；母体原有角加速度/惯性及自主RETURN保留。
- CLI：`.\.venv\Scripts\python.exe bridge/pose_bridge.py --preview`；不要与F2重复开启。独立CLI无预览用`--no-preview`，`--preview-port 5056`可提供内存JPEG且不弹窗口；调范围`--range-units 0.25`、平滑`--smoothing 0.08`、相机`--camera 1`。Godot Remote中PoseReceiver的preview_enabled配置初始显示，preview_port配置本机端口，bridge_arguments配置识别参数。
- 协议和全部默认值见`docs/CONTROL_SPEC.md`及`--help`。v2扩展连续x/捕获年龄/session/revision，接收器仍支持旧v1。重复帧、推理停滞、积压数据、预览诊断都不能刷新身体有效期。
- 本次检查：Python语法/17项单元测试；Godot导入、12帧启动、UDP/自动恢复/HTTP预览及V/F1/F3/F4专项、输入网关61项。准确命令及退出码见`docs/AI_HANDOFF.md`；真实相机、布局与手感本次UNVERIFIED，须人工确认。

## 以下为 Task04 历史记录（旧 v1 参数/手动启动，不覆盖上述当前规则）

Python 3.11 在本机读取默认摄像头，以 MediaPipe Tasks Pose Landmarker 的 VIDEO 模式同步推理；终端先显示 JSON，再用独立 Godot 接收器观察。不会创建服务、上传/保存图像或视频；只有意向数值通过 UDP 发到固定 `127.0.0.1:5055`。本任务未接入 InputGateway/F2，不改母体、状态机或主场景，键盘 Demo 仍可运行。

## 安装与官方模型

已有 `requirements.txt` 不变。依赖来自 PyPI：[mediapipe](https://pypi.org/project/mediapipe/)（Google，Apache-2.0）、[opencv-python](https://pypi.org/project/opencv-python/)（打包代码 MIT，含 OpenCV 及第三方许可）。[模型卡](https://storage.googleapis.com/mediapipe-assets/Model%20Card%20BlazePose%20GHUM%203D.pdf) 标明模型 Apache-2.0。安装会执行第三方原生代码，并启用本机摄像头访问；须由操作者同意后执行，不安装驱动/GDExtension。

在项目根目录 PowerShell 执行：

```powershell
py -3.11 -m venv .venv
.\.venv\Scripts\python.exe -m pip install -r bridge/requirements.txt
New-Item -ItemType Directory -Force bridge/models
Invoke-WebRequest -Uri 'https://storage.googleapis.com/mediapipe-models/pose_landmarker/pose_landmarker_lite/float16/latest/pose_landmarker_lite.task' -OutFile bridge/models/pose_landmarker.task
.\.venv\Scripts\python.exe bridge/pose_bridge.py
```

`.task` 直链来自 Google [Pose Landmarker 官方 Models 列表](https://developers.google.com/edge/mediapipe/solutions/vision/pose_landmarker#models)，推荐 Lite，保存名须为 `pose_landmarker.task`。实现参照 [官方 Python 指南](https://developers.google.com/edge/mediapipe/solutions/vision/pose_landmarker/python)。`latest` 可能更新，实际验收后记录模型 SHA256、版本及下载日期。

2026-11-03 已完成默认摄像头实测：Python 3.11.5、MediaPipe 1.2.0、OpenCV 5.0.0（包版本见 `requirements.lock.txt`）。模型大小 5,777,746 字节，SHA256 为 `59929E1D1EE95287735DDD833B19CF4AC46D29BC7AFDDBBF6753C459690D574A`；文件本机写入时间 2026-11-03，下载操作由用户先前执行，未独立确认其下载时间。本轮未安装或升级任何依赖，已导出实际测试环境的锁定文件：

```powershell
.\.venv\Scripts\python.exe -m pip freeze | Set-Content -Encoding utf8 bridge/requirements.lock.txt
Get-FileHash bridge/models/pose_landmarker.task -Algorithm SHA256
```

下一台机器使用锁定文件安装。`.venv/`、模型和缓存已被 Git 忽略。

## 校准、方向与失效

- Windows 终端保持焦点。启动时保持中立，双肩稳定 0.5s 后自动校准；此前 `valid=false`。C/R 重新校准；M 切换左右镜像并重新校准；Q 或 Ctrl+C 退出。Godot 中的 R 不会跨进程校准 Python。
- M 反转**发送意向的正负号**，不要求预览画面翻转。C/R 只重新采集中立，不改变画面。标准桥接无预览，本次临时 Python 预览固定镜像，仅用于本机取景与显示状态；画面未保存或上传。快捷键须在对应终端/预览窗口有焦点时使用。
- 只使用肩点 11/12 的中点 X，减中立 X；单位为**画幅宽度比例**，0.08 即画宽 8%，不加肩线旋转。默认镜像反转原始 X 方向（面向摄像头）；`--no-mirror` 关闭，现场必须确认身体左移得到 -1。
- 默认进入阈值 0.08、释放阈值 0.05；指数平滑时间常数 0.12s，候选方向持续 0.15s 才确认（含回中立）。中立 side=0 只表示无新左右意向。
- 校准容许 X 波动范围 0.02，超出重新累计。quality 为双肩 visibility/presence 的最小值，默认至少 0.6；不代表物理精度。肩点越界、无检测、低质量或单次读帧/推理耗时超过 250ms 均发送无效，side 清零。短失效保留中立，恢复方向重新确认；摄像头移动后按 C。
- 发送目标 15Hz，可调 10–20Hz；同步推理较慢时实际频率会下降，终端逐包显示，性能与遮挡识别延迟需实机测量。采集卡住时停止发包，Godot 仍会超时；遮挡到 MediaPipe 判无效的延迟 **UNVERIFIED**。
- 所有阈值通过 `--help` 所列 CLI 参数调节；Godot 端 port、minimum_quality、timeout_seconds 暴露到 Inspector，两侧 quality 应保持一致。

数据例：`{"v":1,"seq":17,"side":-1,"valid":true,"quality":0.9}`。每次 Python 启动 seq 从 0 单调增加。Godot 严格检查版本、字段、有限数值及范围，忽略畸形/重复/乱序包；仅在完整静默超时后允许新序列基线（用于重启，v1 无会话 ID，不能区分超时后的旧包）。无效或低质量包立即 lost 并清零。默认静默阈值 **330ms**，留 20ms 帧调度余量，以满足正常 ≥50 FPS 时的 350ms 验收；主线程卡顿不具备硬实时保证。重放包不延长有效期。

## 无摄像头演示与自动检查

先运行 Python，确认终端有 side/valid；模拟模式只用标准库，不打开摄像头：

```powershell
py -3.11 bridge/pose_bridge.py --simulate --duration 7
```

序列：稳定中立校准 → 左 → 中 → 右 → 中 → 无效 → 中；省略 duration 可循环。然后启动 Godot 独立监听（无需修改任何场景），另一个终端重跑 Python：

```powershell
& 'C:\Godot\Godot_v4.7.2-stable_win64_console.exe' --headless --path . --script res://tests/pose_receiver_test.gd -- --listen
```

输出包含 side、tracking_lost、quality、seq。两端 Ctrl+C 退出。端口占用会明确报错，不要同时启动多个接收器。编辑器验证可新建**未保存** Node，挂载 `scripts/input/pose_receiver.gd`，在 Inspector 查看参数；终端监听用于看实时数据，不覆盖主场景。

自动检查命令（项目根目录；退出码须为 0）：

```powershell
py -3.11 -m py_compile bridge/pose_bridge.py tests/pose_bridge_test.py
py -3.11 tests/pose_bridge_test.py
& 'C:\Godot\Godot_v4.7.2-stable_win64_console.exe' --headless --path . --editor --import
& 'C:\Godot\Godot_v4.7.2-stable_win64_console.exe' --headless --path . --quit-after 12
& 'C:\Godot\Godot_v4.7.2-stable_win64_console.exe' --headless --path . --script res://tests/pose_receiver_test.gd
```

Python 4 项测试覆盖校准、左右/镜像、死区/滞回/短抖动、失效/恢复/重校准；Godot 测试覆盖字段校验、序号、重启、低质量、实际 UDP 三方向和停包超时。跨进程自动验收：终端 A 运行下列命令（监听 10s），看到 READY 后终端 B 运行上述 7s Python 模拟；应输出 `POSE_EXTERNAL_TEST: PASS`，退出码 0。

```powershell
& 'C:\Godot\Godot_v4.7.2-stable_win64_console.exe' --headless --path . --script res://tests/pose_receiver_test.gd -- --external
```

## Windows 摄像头人工验收

设置 → 隐私和安全性 → 摄像头：开启“摄像头访问”和“允许桌面应用访问摄像头”；关闭占用设备的会议/相机程序。拒绝授权时不尝试绕过，仍可使用 `--simulate` 和键盘。设备不对用 `--camera 1`，读取失败发送 invalid；打不开设备报错退出。终端不显示图像，可先用 Windows 相机确认取景，然后关闭相机再运行桥接。

确认单人在画面内、双肩与脸可见、光线充分；中立校准后左右平移及回中立，看 Python 与 Godot 一致；按 M 验证镜像、C/R 验证重校准。遮挡双肩/镜头应 valid=false 且 Godot lost；Ctrl+C 退出后 Godot 应在最后有效包后 350ms 内 lost。记录实际识别延迟、发送频率、断摄像头及退出延迟。硬件故障时继续用主场景键盘演示。

2026-11-03 验证记录：上述 `py_compile`、4 项 Python 测试、Godot import、12 帧冒烟、UDP 回归均退出 0；UDP 回归停包实测 339ms。`--external` 与 `--simulate --duration 7` 两个直接进程均退出 0，三方向/无效/退出 PASS，退出失联实测 332ms。均在获准沙箱外运行；首次沙箱导入虽退出 0 但有设置写入权限错误，已在沙箱外重跑无错误。MediaPipe/OpenCV 未安装（只读 `pip show` 退出 1），无模型、无摄像头实测，不生成锁定文件。

同日后续真实摄像头验收已通过（覆盖上段“未安装/未实测”状态）：用户配合完成左 -1→中 0→右 +1→中 0；遮挡后 Python invalid、Godot 同包 lost，移开恢复有效。遮挡事件对应最后有效包至 lost 76ms，但物理遮挡开始时刻未打点，不能把该值当成完整识别延迟。C 在首轮终端测试触发重校准；最终预览日志记录 R 重校准、M 多次切换，用户确认状态显示与方向反转正常并按 Q 退出。稳定段 Godot 序号/接收时间差测得 14.84Hz；正常质量约 0.92–0.99。两次真实退出均测得 lost=331ms。

本轮准确运行命令及结果（项目根目录，沙箱外获准执行）：

```powershell
.\.venv\Scripts\python.exe bridge/pose_bridge.py --duration 120
# 按 C/Q 操作，退出 0。
.\.venv\Scripts\python.exe logs/pose_camera_preview.py --logged --duration 55
# 临时本机可视诊断；子进程 CAMERA_PREVIEW_EXIT=0，宿主退出 0。
& 'C:\Godot\Godot_v4.7.2-stable_win64_console.exe' --headless --path . --log-file logs/pose_camera_hotkeys.log --script res://logs/pose_camera_probe.gd
# 临时接收监测，60 秒后退出 0；日志含真实失联 331ms。
.\.venv\Scripts\python.exe -m pip freeze | Set-Content -Encoding utf8 bridge/requirements.lock.txt
.\.venv\Scripts\python.exe -m py_compile bridge/pose_bridge.py tests/pose_bridge_test.py logs/pose_camera_preview.py
.\.venv\Scripts\python.exe tests/pose_bridge_test.py
# freeze、语法、4 项测试均退出 0。
```

临时脚本与数值日志位于 Git 忽略的 `logs/`，不作为运行桥接的依赖。首轮直接 PowerShell 重定向预览宿主退出 1，stderr 为 MediaPipe 原生诊断日志；最终通过子进程直接记录真实退出码 0，未出现 Python traceback。本轮还重跑了上述 Godot `--headless --path . --editor --import` 和 `--headless --path . --quit-after 12`，均退出 0。未验证部分：物理遮挡起点到识别失效的精确延迟、真实摄像头拔插、编辑器 Inspector 操作；它们未被伪报为通过。F2/游戏输入整合与 DualSense 不属于此任务。
