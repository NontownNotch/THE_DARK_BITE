# HARDWARE_MATRIX — 禁止凭推测填 PASS

**测试机器**：待填（Windows 版本 / CPU / GPU）  
**手柄**：待填（DualSense/Edge、固件、USB-C 线）  
**摄像头**：待填  
**Godot**：4.7.2 Standard  
**附加工具冲突**：Steam Input / DS4Windows / 其他：待填

| 功能 | 原生/候选方案 | 状态（初始） | 证据/备注 |
|---|---|---|---|
| 手柄被识别 | Godot Input | UNVERIFIED | |
| L2/R2 模拟输入 | Godot Input | UNVERIFIED | |
| 陀螺仪/加速度计 | Godot joy motion sensors | UNVERIFIED | |
| 中立校准后相对俯仰 | 自己实现重力/角速度估计 | UNVERIFIED | |
| 标准 rumble | Godot `start_joy_vibration` | UNVERIFIED | |
| 自适应扳机阻力 | 候选 GDExtension | UNVERIFIED | |
| HD Haptics | 候选 GDExtension USB 音频/硬件接口 | UNVERIFIED | |
| MediaPipe 关键点 | Python Tasks + `.task` 模型 | UNVERIFIED | |
| 姿态 UDP → Godot | 127.0.0.1:5055 | UNVERIFIED | |

## 实施边界
- Godot 内置 Input 提供手柄轴/震动/运动传感器相关 API，但**支持程度因平台/驱动/设备而异**。
- 官方 PlayStation 支持说明：Windows 上兼容游戏的 DualSense 触觉反馈需要 USB；Mac 不提供该项高级触觉。Windows 优先，未来跨平台仅承诺游戏逻辑/场景可移植，不承诺触觉一致。
- 候选第三方项目：https://github.com/Lelisvaldo/godot-dualsense-native 。这是社区库，版本与固件匹配需自行实测；引入前审查依赖与授权，不要让 Agent 自动执行未知预编译文件。
- 基础震动 (`rumble`) 和精细触觉 (`HD Haptics`) 必须在记录中分开。
