# SETUP_WINDOWS — 零基础操作速查

## 下载
1. Godot **4.7.2 Standard Windows**（不要选择 .NET）：https://godotengine.org/download/archive/4.7.2-stable/
2. VS Code：https://code.visualstudio.com/
3. GitHub Desktop：https://desktop.github.com/
4. Python 3.11 64-bit：https://www.python.org/downloads/

## 首次打开项目
- ZIP 解压到 `C:\Projects\the-dark-bite`，确保该目录直接包含 `project.godot`、`AGENTS.md`。
- Godot Project Manager > Import > 选择 `project.godot` > Edit > F5。
- 看不到静态水域/方块时，先复制 Godot Debugger 错误按 `BUG_REPORT.md` 让 Agent 修复；不要立即安装硬件扩展。
- Agent 任务只发送一个编号提示词。切勿执行含大量未知二进制的命令。

## Python（PowerShell，在项目根目录）
```powershell
py -3.11 -m venv .venv
.\.venv\Scripts\python.exe -m pip install --upgrade pip
.\.venv\Scripts\python.exe -m pip install -r bridge\requirements.txt
```
- **注意**：MediaPipe Pose Landmarker 要模型 `.task` 文件；根据官方文档下载 Lite 模型到 `bridge/models/pose_landmarker.task`（候选名称，不要假设该文件已经存在）。Agent 应在 task 04 明确写出来源与许可。
- 遇到 Python 安装错误，复制最后 20–30 行日志给 Agent，而不是发一张模糊截图。

## 导出（Day 3）
1. Godot Editor > Editor > Manage Export Templates（若尚未安装，按提示安装匹配版本）。
2. Project > Export > Add > Windows Desktop；设置目标为 `builds/windows/THE_DARK_BITE.exe`。
3. **先验证编辑器内体验**，再导出；导出完成**亲自双击 exe**。
4. Python 桥接程序是独立进程，Godot 的 exe 不会自动把 Python/MediaPipe 打包进去。三天 MVP 先使用两个程序的启动说明；不要临时引入复杂打包器。
5. 如果高级触觉依赖 GDExtension，检查导出程序是否一并加载对应 DLL；如果未加载，记录失败并暂用基础 rumble。

## 常见故障
- F5 无反应：确认 `Project > Project Settings > Application > Run > Main Scene`，或在编辑器点击当前场景的播放按钮。
- USB 手柄不响应：换支持数据传输的线，关闭 Steam/DS4Windows，使用硬件测试独立场景排查。
- 摄像头不能开启：Windows 隐私设置允许桌面应用访问摄像头，检查是否被 Zoom 等程序占用。
- UDP 有数据但 Godot 不动：先看 `pose_receiver` 调试字段，再排查 `InputGateway` / `Mother`，不要反复改 MediaPipe。
