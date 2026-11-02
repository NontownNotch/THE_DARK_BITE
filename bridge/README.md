# MediaPipe bridge — Task 04

Python 3.11 在本机读取默认摄像头，以 MediaPipe Tasks Pose Landmarker 的 VIDEO 模式同步推理；终端先显示 JSON，再用独立 Godot 接收器观察。不会创建服务、上传/保存图像或视频；只有意向数值通过 UDP 发到固定 `127.0.0.1:5055`。本任务未接入 InputGateway/F2，不改母体、状态机或主场景，键盘 Demo 仍可运行。

## 安装与官方模型（本次未执行）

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

本机目前未安装 MediaPipe/OpenCV，模型未下载；摄像头路径 **UNVERIFIED**。成功安装并通过实测后，才生成锁定文件（不要把未测试的包版本当成验证结果）：

```powershell
.\.venv\Scripts\python.exe -m pip freeze | Set-Content -Encoding utf8 bridge/requirements.lock.txt
Get-FileHash bridge/models/pose_landmarker.task -Algorithm SHA256
```

下一台机器使用锁定文件安装。`.venv/`、模型和缓存已被 Git 忽略。

## 校准、方向与失效

- Windows 终端保持焦点。启动时保持中立，双肩稳定 0.5s 后自动校准；此前 `valid=false`。C/R 重新校准；M 切换左右镜像并重新校准；Q 或 Ctrl+C 退出。Godot 中的 R 不会跨进程校准 Python。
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

## Windows 摄像头人工验收（UNVERIFIED）

设置 → 隐私和安全性 → 摄像头：开启“摄像头访问”和“允许桌面应用访问摄像头”；关闭占用设备的会议/相机程序。拒绝授权时不尝试绕过，仍可使用 `--simulate` 和键盘。设备不对用 `--camera 1`，读取失败发送 invalid；打不开设备报错退出。终端不显示图像，可先用 Windows 相机确认取景，然后关闭相机再运行桥接。

确认单人在画面内、双肩与脸可见、光线充分；中立校准后左右平移及回中立，看 Python 与 Godot 一致；按 M 验证镜像、C/R 验证重校准。遮挡双肩/镜头应 valid=false 且 Godot lost；Ctrl+C 退出后 Godot 应在最后有效包后 350ms 内 lost。记录实际识别延迟、发送频率、断摄像头及退出延迟。硬件故障时继续用主场景键盘演示。

2026-11-03 验证记录：上述 `py_compile`、4 项 Python 测试、Godot import、12 帧冒烟、UDP 回归均退出 0；UDP 回归停包实测 339ms。`--external` 与 `--simulate --duration 7` 两个直接进程均退出 0，三方向/无效/退出 PASS，退出失联实测 332ms。均在获准沙箱外运行；首次沙箱导入虽退出 0 但有设置写入权限错误，已在沙箱外重跑无错误。MediaPipe/OpenCV 未安装（只读 `pip show` 退出 1），无模型、无摄像头实测，不生成锁定文件。
