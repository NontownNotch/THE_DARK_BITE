# AI_HANDOFF
- 2026-11-05 本次转向调参完成/WAITING_USER_TEST：mother.turn_speed 1.4→1.0 rad/s，最大转速降低约29%；steering_response仍4.0，进退速度不变。
- turn_speed也是局部导航/自主返回的共享转速上限；行为优先级与逻辑未改。主场景无覆盖值，本次不改场景。
- 本次修改3文件：scripts/behavior/mother.gd、docs/CONTROL_SPEC.md、本文件；保留此前所有未提交修改，无Git提交/分支/依赖操作。
- 本次准确命令：`& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --editor --import` →0，无ERROR。
- 本次准确命令：`& 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe' --headless --path . --quit-after 12` →0，无ERROR；沙箱外运行，无Python修改。
- `git -c safe.directory=C:/KAIXIN/the-dark-bite diff --check` →0；本次仅参数修改，未新增测试或做全流程回归。
- 上次Pose功能保留：死区单侧0.12肩宽；长丢失后新鲜质量≥0.55自动恢复；F2启动、V预览、F1/F3/F4保留，本机HTTP5056只传内存标注缩小JPEG。
- 上次检查：Python17项、Godot UDP/HTTP预览与按键专项、输入61项均退出0；本次未重复，真实相机/布局/硬件UNVERIFIED。
- 下一步：F5用A/D持续转向及松开，F2校准后左右移动身体，对比速度/回中手感；局部导航/自主返回与真实Pose效果需人工确认（UNVERIFIED）。原I02仍待复验，未补做G01–I01。
