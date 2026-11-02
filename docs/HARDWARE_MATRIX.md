# HARDWARE_MATRIX — 禁止凭推测填 PASS

**测试机器**：待填（Windows 版本 / CPU / GPU）  
**手柄**：Godot 图形窗口识别为 DualSense Wireless Controller；VID/PID 1356/3302（十进制）；固件、USB-C 线待人补填，名称中的 Wireless 不用于判断连接方式。
**摄像头**：待填  
**Godot**：4.7.2 Standard  
**附加工具冲突**：Steam Input / DS4Windows / 其他：待填

| 功能 | 原生/候选方案 | 状态 | 证据/备注 |
|---|---|---|---|
| 手柄被识别 | Godot Input | PASS | 2026-11-03 图形窗口识别 ID 0；用户完成扳机、倾斜与震动实测。仅针对本机当前组合。 |
| L2/R2 模拟输入 | Godot Input | PASS | 用户确认「L2R2数值正常」；尚未记录松开/到底的具体数值。 |
| 陀螺仪/加速度计 | Godot joy motion sensors | PASS | 用户确认倾斜正确；窗口显示 motion=true/enabled=true、250Hz、gyro/accel XYZ。单轴正负与完整量程尚未逐轴记录。 |
| 中立校准后相对俯仰 | 原生陀螺校准 + 重力相对角（无无限积分） | PASS | 用户确认「倾斜和校准正确」；长时间漂移、动态加速度影响 UNVERIFIED。 |
| 标准 rumble | Godot `start_joy_vibration` | PASS | 用户确认「有震动,esc能停止」；弱/强马达体感差异、自动到期、失焦停止另待验证。基础 rumble 不代表 HD Haptics。 |
| 触摸板物理按下 | Godot `JOY_BUTTON_TOUCHPAD` | UNVERIFIED | 仅按键状态；轻触/滑动坐标本 Demo 未实现，不以物理按下冒充触摸追踪。 |
| 自适应扳机阻力 | 候选 GDExtension | UNVERIFIED | |
| HD Haptics | 候选 GDExtension USB 音频/硬件接口 | UNVERIFIED | |
| MediaPipe 关键点 | Python Tasks + `.task` 模型 | UNVERIFIED | |
| 姿态 UDP → Godot | 127.0.0.1:5055 | UNVERIFIED | |

## 实施边界
- Godot 内置 Input 提供手柄轴/震动/运动传感器相关 API，但**支持程度因平台/驱动/设备而异**。
- 官方 PlayStation 支持说明：Windows 上兼容游戏的 DualSense 触觉反馈需要 USB；Mac 不提供该项高级触觉。Windows 优先，未来跨平台仅承诺游戏逻辑/场景可移植，不承诺触觉一致。
- 候选第三方项目：https://github.com/Lelisvaldo/godot-dualsense-native 。这是社区库，版本与固件匹配需自行实测；引入前审查依赖与授权，不要让 Agent 自动执行未知预编译文件。
- 基础震动 (`rumble`) 和精细触觉 (`HD Haptics`) 必须在记录中分开。

## Task 02 独立 Demo（2026-11-03）
- 关键文件：`experiments/dualsense_test.tscn`、`experiments/dualsense_test.gd` 及其 `.uid`；未修改主场景、项目输入映射或依赖。
- 在 Godot 打开该场景，按 **F6** 运行当前场景（F5 仍运行主场景）。也可用下面的图形命令。
- 屏幕显示名称、ID、GUID、VID/PID、L2/R2、左摇杆 Y、触摸板按键、gyro/accel XYZ、传感器启用/频率、校准偏置、重力中立相对俯仰与 rumble 状态；多设备可用顶部下拉选择，插拔自动刷新。
- 根节点 Inspector 可调弱/强强度、脉冲时长（默认 0.6 秒）与校准时长（默认 2 秒）。默认只有按按钮/快捷键才请求输出；校准时禁止震动干扰。
- 输出经 Demo 内部 `FeedbackManager → DualSenseAdapter`；只用于硬件诊断，无游戏意向或主场景集成。退出、切换设备、失焦时请求停止，禁用已启用的传感器（退出/切换时）。
- rumble 的 API 强度回读是请求值，计时状态也不是物理测量；实际是否震动需人工确认。Y/N 在输出日志记录本次体感，设备切换或新请求重置确认，不会自动改此矩阵。
- 重力相对俯仰仅为诊断估计，未接入进退；快速平移会影响结果。运动传感器不支持时显示不支持，左摇杆 Y 仅作为明确的降级候选，不记作陀螺通过。

### 逐动作检查表
1. 用可传数据的 USB 线连接；记录固件、Windows 版本、线材，以及 Steam Input/DS4Windows 状态。场景用 F6 启动，确认下拉设备名称/ID 与目标手柄相符。**用户已确认识别；环境记录待补。**
2. 松开 L2/R2，再分别慢按至到底、同时按下、释放；观察两个值独立且连续变化（通常约 0→1），记录实际端点。**用户已确认数值正常；具体端点待补。**
3. 轻触/滑动触摸板，再物理按下/松开；本 Demo 仅后两步应改变触摸板按键布尔值，轻触/坐标未接入。**UNVERIFIED。**
4. 分别前后倾、左右倾、水平旋转；观察 gyro/accel XYZ 随动作变化，静止时 gyro 接近零、加速度含重力，记录每轴正负。**用户确认倾斜正确；逐轴记录待补。**
5. 将手柄保持平稳中立，按 C，静止等 2 秒；查看 API 校准标志/偏置与日志前后 gyro，再倾斜并回到原中立，角度应回近 0°；持续观察 30 秒。**用户确认校准正确；30 秒漂移 UNVERIFIED。**
6. 按 1，感受短弱马达脉冲；按 2，感受短强马达脉冲；分别在结束后按 Y（感觉到）或 N（未感觉到），观察日志。**用户确认有震动；两马达差异及自动到期 UNVERIFIED。**
7. 按 2 后立即按 Esc；确认震动立即停止。**用户确认 PASS。** 默认 0.6 秒太短时，可在 Inspector 暂将 pulse_seconds 调至 3 秒测试；结束后恢复。
8. 输出期间切换窗口/设备、拔线，确认无报错、停止请求、断开时不保留旧数值；重插后需重新校准，不能自动恢复旧输出。**UNVERIFIED。**
9. 断开手柄运行，点击 1/2/C/Esc；应显示无设备，不产生硬件请求；再运行主场景确认原有 F1 面板。**无设备启动和主场景 headless 已检查；按键、实机插拔与 F1 仍 UNVERIFIED。**
10. 自适应扳机轻/重阻力、HD Haptics 独立音频触觉 **UNVERIFIED**；本次原生 Demo 不提供这些输出，需用户另行同意扩展实验后验证。

### 高级反馈候选（仅调研，未下载/安装/执行）
| 候选 | 范围与依赖 | 授权与风险 |
|---|---|---|
| 首选：[godot-dualsense-native](https://github.com/Lelisvaldo/godot-dualsense-native) | 社区 GDExtension：自适应扳机与 USB HD Haptics；README 称依赖 godot-cpp 10.0.0、hidapi 0.15.0、libopus 1.6.1，以 Docker + GCC/MinGW 构建；USB 触觉经 WASAPI 四声道设备的 3/4 通道。 | 项目 MIT；传递依赖许可证仍需审阅其 THIRD_PARTY.md（本次获取失败，未审计）。作者报告 Win11/固件 06.30；本机固件、Edge、其他驱动均不能据此记 PASS。原生 DLL 的构建来源/哈希、4.7.2 ABI、HID 与 Steam/DS4Windows 竞争、音频端点映射需验证；rumble 与音频触觉模式可能互相覆盖。 |
| HD 触觉备选：[godot-audio-haptics](https://github.com/timoschwarzer/godot-audio-haptics) | GDExtension 音频总线效果；仓库指向 miniaudio，完整构建依赖/兼容 Godot 版本待审。单独提供 HD 触觉，不解决扳机阻力。 | 项目 MIT；README 明确 Windows untested、Edge untested；Windows 优先级低于首选。需核对依赖授权、音频路由及避免把触觉音频直接送主扬声器。 |

用户若另行同意：先固定源码版本、审查依赖/许可证与构建方式，再在独立 Demo 用 45–60 分钟验证扳机轻/重阻力、恢复零阻力、HD 左右短脉冲及退出清理；到时限仍不稳定就保留原生 rumble 降级。此次没有引入 GDExtension、驱动或第三方二进制。

原生 API 依据：[Godot 4.7 Input](https://docs.godotengine.org/en/4.7/classes/class_input.html)。使用每手柄 `get_joy_*`，不是手机传感器 API；功能声明/校准标志不替代用户实测。

### 命令与软件检查
在项目根目录用 PowerShell 执行；实际引擎版本 `4.7.2.stable.official.ed1daf0bf`。
```powershell
& 'C:\Godot\Godot_v4.7.2-stable_win64_console.exe' --headless --path . --editor --import
& 'C:\Godot\Godot_v4.7.2-stable_win64_console.exe' --headless --path . res://experiments/dualsense_test.tscn --quit-after 12
& 'C:\Godot\Godot_v4.7.2-stable_win64_console.exe' --headless --path . --quit-after 8
& 'C:\Godot\Godot_v4.7.2-stable_win64_console.exe' --path . res://experiments/dualsense_test.tscn --resolution 1120x700 --max-fps 30
```
- 上述前三条命令最终均退出码 **0**，无报错（沙箱外获准执行）。Python 未修改，无语法检查项。
- 首次沙箱导入退出码 0 但有系统证书/编辑器设置权限错误；获准在沙箱外复跑后无报错、退出码 0。
- 第一次图形运行发现 VID/PID 是非数值类型导致 `%04X` 格式错误，已改为兼容字符串显示；修正后窗口读数正常，未凭旧错误运行填通过。
- headless 下未枚举到设备；图形窗口检测到 ID 0，不能将 headless 无设备结果解释为实体手柄缺失。窗口布局已检查，硬件 PASS 仅来自上面的用户实测反馈。
- 图形命令打开的窗口未取最终退出码；用户按 Esc 停止了 Computer Use，已停止窗口操作。此后验收提示/到期停止封装调整仅完成 headless 回归，最终图形复验 **UNVERIFIED**；可用 F6 重新运行并按上表补测。
