# Task 04 — MediaPipe Pose Landmarker Python + UDP

读取 `AGENTS.md`、`docs/AI_HANDOFF.md`、`docs/CONTROL_SPEC.md` 和 `bridge/README.md`。不要修改母体行为或游戏状态机。

**目标**：用 Python 3.11 的 MediaPipe Tasks Pose Landmarker，通过默认摄像头识别肩部中点相对中立姿态的左右意向；有校准快捷键、左右镜像开关、死区/滞回/平滑、检测失效标志；向 `127.0.0.1:5055` 以约 10–20Hz 发送 JSON v1 (`side=-1/0/+1`, `valid`, `quality`, `seq`)。必须明确下载 `.task` 模型的官方来源、运行命令及摄像头权限处理。

先让 Python 在终端显示方向与有效标志，再编写一个最小 Godot UDP 接收器验证 `side`。别引入 Socket.IO、WebSocket 服务、云识别、MCP。不要上传摄像头画面。

**验收**：我左右移动/回中立能看到相应数据，遮挡镜头/退出 Python 后 Godot 350ms 内变为 tracking_lost。可以编写一个不依赖摄像头的模拟数据发送器，用于自动测试。Python 做语法测试；硬件识别待我实测。
