# MediaPipe bridge

第 2 天 `prompts/04_pose_bridge.md` 才生成 `pose_bridge.py`，不要提前让 Agent 写复杂摄像头框架。

依赖：`mediapipe`、`opencv-python`，模型：`bridge/models/pose_landmarker.task`（未附带，需从官方模型下载）。实际安装成功后将测试过的 `pip freeze` 存为 `requirements.lock.txt`，下一台机器用锁定文件安装；目前 `requirements.txt` 只是最简依赖列表。

数据仅发 `127.0.0.1:5055` UDP；不发送图像、不上传视频。关闭 Python 进程应让 Godot 在 350ms 内标记 tracking_lost。摄像头访问权限及数据保留遵循本机隐私要求。
