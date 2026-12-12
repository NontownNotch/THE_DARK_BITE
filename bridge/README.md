# MediaPipe 头肩移动 — Windows / UDP v3

**本机导出版**　双击项目内的 `builds/TheDarkBite.exe`，等片头结束后按 Enter。进入开场时会自动启动摄像头，菜单阶段不占用设备。等开场加载完成后，按 F1 查看桥接状态，按 F2 切换键盘和体感。

**USB DualSense**　用数据线连接手柄，保持静止完成校准。需要自适应扳机时请保留手柄输入，或在开场按 F3 使用不带摄像头的 USB 模式。进入允许攻击的阶段后松开双扳机，再按 L2 + R2 体验反馈。F1 可查看扳机和 HD PCM 状态，设备就绪仍需实测手感。

**外部文件**　请保留 `bridge/`（含模型）、可用的 Python 3.11 `.venv/`、`assets/haptics/`（含 raw）和 `assets/audio/Footsteps_Water_Jump_Big_02.wav`。Python 直接读取磁盘文件。优先从 EXE 同级按相对路径查找，位于 `builds/` 时缺失的文件会回到含 `project.godot` 的上一级项目目录查找。只复制 EXE 无法使用这些桥接功能。

当前取景：完整头部+双肩；不依赖胸部/髋部。Face Pitch控制进退，转向恢复原双肩中点横移/固定校准肩宽算法；头部Roll不转向。丢脸仅停进退，丢肩仅停转向。双扳机攻击与反馈保留，手柄俯仰移动、Shift/Q及所有甩动短动作暂时禁用。完整当前合同见[CONTROL_SPEC](../docs/CONTROL_SPEC.md)。

- F5启动即默认摄像头＋手柄模式，自动启动桥接并校准，无需先按F2；Enter进入体验。肩部自然坐姿约2秒、头部≥1秒/12帧、手柄静止校准保留。T重校准、R重置。低头进退、肩中点横移转向可同时进行；回中渐停，WASD/Space可接管。首次F2切纯键盘并关闭自有摄像头，再按F2恢复真实输入；InputGateway.start_live可配置启动选择。
- 动态肩部中立：ACTIVE_TURN冻结→靠近中立且高质量稳定1秒后NEUTRAL_STABLE，途中显示NEUTRAL_CANDIDATE；进入/退出阈值0.10/0.12参考肩宽（扩大至更接近死区边缘，边缘取景按比例缩小），每秒最多慢修正0.003参考肩宽；稳定判定使用MAD与限幅趋势检测，容忍少量识别抖动而不忽略真实持续侧移。失踪/异常宽/单肩推算/RETURN或状态心跳过期均冻结。自有F2桥接接收RETURN门控，独立CLI因无状态默认冻结自动修正；正常移动及C/R/T校准仍可用，完整参数见CONTROL_SPEC。明显转向不自动抵消，大幅换坐姿请T。
- V预览显示x/f和P/R；镜像错误在Remote PoseReceiver.bridge_arguments填`["--no-mirror"]`，俯仰错误填`["--pitch-sign","-1"]`；F2重启并T重校准。CLI：`.\.venv\Scripts\python.exe bridge/pose_bridge.py --preview`，M切换左右并重校准，C/R中立，Q退出；不要和F2同时抢摄像头。
- 肩部默认死区0.12校准肩宽、单侧满幅0.25肩宽、80ms平滑；预览显示中立线/死区框。丢脸清进退、丢肩清转向；整帧超时300ms清两轴；重新入镜从零恢复。单人跟踪无身份锁定，换人/移动相机须重新校准。
- 边缘容错：面部允许少量裁切（至少70%关键点在画内、越界≤12%），头角上限88°；模型检测/存在/跟踪阈值为0.40/0.35/0.35。双肩完整校准后，可用当前清晰单肩+固定校准肩宽推算略出界另一肩，显示SHOULDER EST；不补画内遮挡、不靠旧帧续行。FACE EDGE表示边缘面部仍通过。配置和安全约束见CONTROL_SPEC，实际识别率UNVERIFIED。
- 深低头NO FACE时新增一次当前帧局部放大重检，采用同一模型的独立IMAGE实例；只借最近0.75s脸框定位，不借旧角度/旧速度。成功显示RETRY OK，失败显示NO FACE / RETRY FAIL并停止进退，肩部仍独立可用。CLI `--face-retry-seconds 0`关闭，padding/size调参见CONTROL_SPEC；无新模型/依赖下载。
- 模型需本机`models/face_landmarker.task`和已有`models/pose_landmarker.task`。未改软件依赖/驱动。Face模型来自[Google官方](https://storage.googleapis.com/mediapipe-models/face_landmarker/face_landmarker/float16/latest/face_landmarker.task)，[模型卡](https://storage.googleapis.com/mediapipe-assets/Model%20Card%20MediaPipe%20Face%20Mesh%20V2.pdf)标明Apache-2.0；本次经用户授权下载。SHA256：`64184e229b263107bc2b804c6625db1341ff2bb731874b0bcc2fe6544e0bc9ff`。模型目录沿用gitignore，本机保留，不自动提交。

手动验收（实体设备、方向、观感均UNVERIFIED）：
1. 只露头肩校准；肩膀保持原位仅歪头应不转向；双肩中点左右移越远转向越强，维持低头横移可同时前进转弯。
2. 回中确认渐停；抬头确认先停、持续后极慢退；遮肩时转向归零但头部进退可用，遮脸时进退归零但肩部转向可用。
3. 全部离镜/拔摄像头确认玩家两轴停止；WASD接管，重新入镜恢复；Alt-Tab不继续玩家移动。
4. T校准不重置关卡；Shift/Q/手柄甩动均无短动作；双扳机攻击/触觉及威胁解除后自主返回按原流程验证。
5. 完整头肩T校准后，缓慢向左右/下缘移动并逐渐低头，对比EDGE/SHOULDER EST和LOST；轻微裁切应较少中断。进一步离镜必须LOST并停止相应轴，重新入镜可恢复。完全脸朝下或图像中没有可用特征仍可能无法识别。
6. 本轮针对NO FACE：先正视取得脸框，再逐渐低头，观察是否出现RETRY OK及进退连续；完全遮脸/离镜确认RETRY FAIL、进退立即为0，0.75s后旧框不再用于重检。抬头重新检测恢复，比较`--face-retry-seconds 0`前后效果与延迟。满速只需相对中立低头25°，不用追求低头极限；实机恢复率UNVERIFIED。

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
