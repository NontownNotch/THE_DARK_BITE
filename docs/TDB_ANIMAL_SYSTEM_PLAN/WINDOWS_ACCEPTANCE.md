# P15 Windows 交付与验收

## 当前证据（2026-11-20）

Windows 工作机版本 26H2 / 26300.9974，Core i9-13900HX，GeForce RTX 4060 Laptop GPU，NVIDIA 610.88，Godot 4.7.2 Standard `ed1daf0bf`，OpenGL Compatibility。开发运行，实际 viewport 1920×1080，关闭 VSync。压力场 1 母鳄、1 美洲豹、4 泰加蜥。六只均按同一物理调度实际移动。先热身 2 秒，再采集 10 个模拟秒，固定平地往返，使用目前实验场的实际骨架与姿态路径。

| 运行样本 | 平均 ms | P95 ms | 峰值 ms |
|---|---:|---:|---:|
| 每个渲染循环帧间隔 | 1.219 | 5.538 | 8.962 |
| 实验场物理回调墙钟耗时 | 4.396 | 5.005 | 7.135 |
| 上述回调中的 P13 姿态采样 | 0.314 | 0.432 | 0.837 |
| Viewport 渲染 CPU | 0.229 | 0.364 | 1.080 |
| Viewport 渲染 GPU | 0.900 | 1.446 | 1.848 |

物理与姿态各 600 样本，帧与 Viewport 计时各 8192 样本。姿态采样是物理回调的子项，骨架求值和动画开销尚未逐函数拆分。此采样中 1080p 帧间隔 P95 低于 60 fps 对应的 16.67 ms。计时包含调度波动，采样时另有自动测试进程，独立发布包与主地图的持续 60 fps 仍 **UNVERIFIED**。本轮保留计时，未据此选择优化热点。

P15.1 已有缓存的 headless 工程导入 11.57 s，Main、压力场分别运行 12 帧均退出 0。Windows 压力进程从启动至退出约 17.60 s，含载入、热身和采样。P15.2 用无 `.godot` 的独立副本冷导入 61.17 s，退出 0。首次出画耗时未拆分。Godot 有环境证书和退出资源告警。

P15.2 生成 Windows x86_64 预设的数据包 `logs/agent_workflow/p15_2/package/TheDarkBite.pck`，随附署名与清单。在只有交付数据的目录用 Godot Standard 加载，OpenGL 和 headless 各运行 Main 12 帧。首包将文本资源转为二进制后三种攻击的轨迹数组为空。关闭此导出转换后，包内三个 AttackProfile 校验有效，启动出现的 P06/P09/P10 回退随之消失。打包排除 Blender 制作源及脚本依赖的 Python 桥接目录，键盘启动只依赖 Godot 运行时。机器缺匹配正式导出模板，正式 EXE 启动 **UNVERIFIED**。

## 自动证据矩阵

| 对象/行为 | 本次结果 |
|---|---|
| 鳄、豹、蜥实例、移动和逐 tick 推进 | 压力场三档验证，Main 12 帧启动。每只蜥在同一程序意向下 Heavy/Baseline/Agile 分别走约 2.79/6.14/8.80 m。 |
| 主场景母鳄实水、陆上支撑、伏击、命中和返回 | Main 组合场 30/30，含豹坡面运动、真实回巢与合法绕过。 |
| 主场景泰加蜥水面巡游、短扑、受压撤退、死亡、重置 | Main 泰加蜥 20/20。当前设计范围以水面为主。 |
| 主场景贴嘴、松口、近身碰撞和脱离 | Main 近身 9/9，事件一次性及防穿越墙体。当前抓捕范围为短时贴嘴和松口。 |
| 实验场坡面、死亡、水陆、陆上及水面咬合 | P13 82/82（Windows 渲染录制），P07 77/77，P11 陆上 72/72、水面 40/40。含重置、事件去重及失水、死亡和松口。 |
| 旧关卡结果与返航合同 | J09 41/41、J11 47/47，J10 32/32。J10 明确配置兼容母鳄并同步豹的实验伏击位置。Main 组合仍通过合法绕过分支。 |
| 主场景旧岸线夹具 | 21/22，正向仍为 `bank_head_blocked`，倒退通过。沿用用户取消后续 Main 岸线制作与验收的裁定。 |
| K 画面与实机 | 坡面、浮游、受击及重置已有自动录像。三物种逐镜头视觉验收、摄像头、手柄与触觉 **UNVERIFIED / WAITING_MANUAL**。 |

精确命令与退出码见 `logs/agent_workflow/p15/`、`logs/agent_workflow/p15_2/`。P15.1 的早期失败保留在原日志。

K 实录在 `logs/agent_workflow/p15_2/`。母鳄侧拍 `k-side-turns.avi` 中固定输入直行 10 秒、7.00 m，随后转 45.45° 起停及转 180.67°。`p13-demo.avi` 录到三物种坡面、浮游及死亡重置。Godot Movie Maker 实际 1152×648、60 fps。录像是可复看证据，脚滑、贴嘴误差和逐镜头目测仍待人工确认。

## 压力、冷导入与打包复现

```powershell
$godot = 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe'
& $godot --path . --resolution 1920x1080 --disable-vsync res://scenes/tests/animal_stress_lab.tscn -- --p15-benchmark
```

关闭其他测试，核对结果行的 viewport、设备、`valid` 和六槽实际路程。只做 CPU 物理回归时可加 `--headless --fixed-fps 60`，图形字段应为空。定位热点时用 Godot Profiler 记录物理脚本、动画与 IK 分项，用 Visual Profiler 或可用的 GPU 计时记录渲染。记录冷跑和热跑、峰值及场景实际角色数。

用独立工程副本（省略 `.godot`、虚拟环境、日志和构建产物）运行 `$godot --headless --path <副本> --import` 并计时。再次运行时保留缓存，分别记录加载至画面和稳态时长；保留原项目缓存。

沿用仓库的 **Windows Desktop** x86_64 预设。只导数据可用 `$godot --headless --path . --export-pack 'Windows Desktop' builds/TheDarkBite.pck`。从包目录执行 `$godot --main-pack TheDarkBite.pck`。要生成正式 EXE，在 Godot **Editor → Manage Export Templates** 安装匹配的 4.7.2 Standard 模板，再从 **Project → Export** 导出到 `builds/`，保留同目录的 PCK。随附 [资产署名](ATTRIBUTION.md)和清单。

## 实机脚本

1. Main 用 F5 或跑导出包。Enter 进入，F2 选键盘，完成教学。依次核 A 区守护及幼体警报、E 区蜥主动接近/短扑/受压撤离，至少一轮用 Space 排除威胁，再走豹伏击与合法绕过分支，沿 B 路真实返回幼体。R 重置、T 重校准，暂停/失焦后松键再检查旧攻击和反馈。
2. F6 `animal_terrain_pose_lab.tscn`，7/8/9 选鳄/豹/蜥，W/S 行进，A/D 转向，B 对照姿态，N 切水面，Y 测死亡，R 重摆。F6 `animal_water_lab.tscn` 单测陆水路，W 上坡、S 倒退回水，Tab 切实例。每种固定拍侧面匀速 10 秒、45° 起停、180° 转向、地形坡面、入水及已支持的上岸。记录脚滑、尾根/网格变形和穿岸，脚支撑漂移参考足长 10%。
3. F6 `animal_bite_damage_lab.tscn`，1–3 陆地、4–6 水面，依次鳄→蜥、鳄→豹、豹→鳄。Space 发招，R 重摆，2/5 用 F 改朝向。正侧面拍闭颌、贴嘴、松口；参考误差为目标体长 5%。同时记录是否实际受理、隔墙拒绝、多区域去重与重置后反馈。
4. 用 USB DualSense 和摄像头测 F2 live，再回键盘验证故障回退。相机/Python 3.11 用工程既有 `bridge/README.md` 配置，发布机把所需 `bridge/` 脚本、模型和可用 Python 环境按项目相对路径放在程序旁。核 L2+R2 上升沿、标定、普通震动、自适应扳机和 HD PCM 各自状态，拔插后再测。记录设备、驱动和实际输出，硬件项逐项保留 **UNVERIFIED** 至实测。
