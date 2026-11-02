# THE DARK BITE — 3 天 MVP 起步包

这是一个 **可用 Godot 打开的静态 3D 灰盒起点 + 可直接交给 Coding Agent 的执行文档**，不是已经完成的 MVP。当前初始场景没有移动/姿态/触觉功能，必须按 `prompts/` 任务逐项实现和实机验收。

## 第一次使用：按顺序操作（Windows）

1. 安装 **Godot 4.7.2 Standard**、VS Code + 一个 Coding Agent、GitHub Desktop、Python 3.11（64-bit）。
2. 解压整个文件夹到 `C:\Projects\the-dark-bite`，避免中文/空格路径。**不要把 ZIP 里面的文件散放到其他 Godot 项目。**
3. Godot Project Manager → **Import** → 选此文件夹内的 `project.godot` → 编辑器打开 → 按 **F5**。应看见深色平面、蓝色母体方块、两个幼体方块、橙色敌人方块。若失败，先修好再继续。此场景尚不能操作。
4. GitHub Desktop → Add existing repository（如尚不是 Git 仓库，选择创建 repository）→ 首次提交 `chore: baseline starter` → 建议推送**私有**仓库。每个任务完成且 F5 正常后各提交一次。
5. VS Code 打开该文件夹；让 Coding Agent 读取 `AGENTS.md`、`docs/PROJECT_BRIEF.md`、`docs/TASKS.md`；按 `prompts/01_baseline.md` 开始，**不要一次发送所有任务**。
6. 手柄先以支持数据的 **USB-C 线**连接 Windows，关闭 Steam Input/DS4Windows 等可能抢占输入的软件。
7. 用 Python 虚拟环境安装 MediaPipe（第 2 天再做，避免第 1 天被依赖卡住）：

   ```powershell
   py -3.11 -m venv .venv
   .\.venv\Scripts\python.exe -m pip install --upgrade pip
   .\.venv\Scripts\python.exe -m pip install -r bridge/requirements.txt
   ```

8. 姿态识别还需要 **Pose Landmarker `.task` 模型文件**，由任务 `04_pose_bridge.md` 根据 Google 官方指南准备；**只安装 pip 包不能运行该任务**。

## 验收目标

- Windows 桌面上，使用键盘可以完成完整的“守护 → 威胁 → 接近 → 威慑/攻击 → 敌人逃离 → 母体返回”循环。
- MediaPipe 上身左右偏移产生方向意向；USB DualSense 俯仰控制前进/后退（**仅在实机测试通过后标记完成**）。
- L2+R2 联合触发单次攻击；至少有实际测试通过的基础震动。自适应扳机 / 精细触觉分别报告测试状态，不能用基础震动冒充精细触觉。
- 摄像头/手柄失联时仍可使用键盘演示；母体自主返回不依赖硬件。
- `docs/TEST_PLAN.md` 中 P0 测试通过；报告未完成的硬件高级功能。

## 关键文件

- `docs/DAY_PLAN.md`：三天逐步日程、止损与降级条件
- `docs/PROJECT_BRIEF.md`：设计意图、MVP 范围
- `docs/CONTROL_SPEC.md`：输入/触觉协议与阈值
- `docs/ARCHITECTURE.md`：模块边界和预期目录
- `AGENTS.md`：AI 长期协作规则
- `docs/TASKS.md`：分阶段任务和验收标准
- `docs/MANUAL_EDITING.md`：在 Godot 里亲手修改、添加节点、调试和回滚
- `docs/TOKEN_PLAYBOOK.md`：控制上下文大小与修复轮次
- `prompts/`：按顺序复制给 Agent 的指令
- `docs/BUG_REPORT.md`、`prompts/BUG_FIX.md`：出现问题时使用
- `docs/AI_HANDOFF.md`：每次任务结束更新，下一轮少读上下文

## 快速检查

安装并配置好 Godot 后，在 PowerShell 项目根目录执行：

```powershell
.\tools\smoke_windows.ps1 -GodotExe 'C:\Path\To\Godot_v4.7.2-stable_win64.exe'
```

可执行文件路径需要改成实际路径；它只检查导入和少量启动阶段的错误，不能代替手柄、摄像头和可视化测试。

## 参考（已核对）

- Godot 4.7.2：https://godotengine.org/download/archive/4.7.2-stable/
- Godot Input：https://docs.godotengine.org/en/stable/classes/class_input.html
- Godot CLI：https://docs.godotengine.org/en/stable/tutorials/editor/command_line_tutorial.html
- MediaPipe Pose：https://developers.google.com/edge/mediapipe/solutions/vision/pose_landmarker/python
- PlayStation DualSense PC 支持：https://www.playstation.com/en-us/support/hardware/pair-dualsense-controller-bluetooth/
- 社区候选扩展（未验证）：https://github.com/Lelisvaldo/godot-dualsense-native
