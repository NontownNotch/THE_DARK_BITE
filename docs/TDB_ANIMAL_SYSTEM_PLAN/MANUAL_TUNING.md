# P15 人工调参与第四物种

## Inspector 入口

| 参数族 | 唯一编辑入口 |
|---|---|
| 实验体型、陆地运动、转向、能力 | `resources/animal/lab_config.tres` → Profiles → 对应 `AnimalProfile`，向量为米，加速和制动为 m/s²，角速度为 rad/s。P07 鳄体尺寸由实验水陆布局覆盖。 |
| 水面运动与滞回 | 实验场根节点 `water_settings` → `p07_water_settings.tres`。Main 读取其已接入的生产适配器及场景覆盖。 |
| 实验三物种拟合与贴嘴 | 根节点 `collision_fit` → `p11_collision_fit.tres`，`reaction_settings` → `p11_bite_reaction.tres`。 |
| 骨架、动作、程序姿态 | 各物种 RigMap 与 AnimationSet。坡面、脚、尾及死亡物理由 `pose_settings` → `p13_terrain_pose.tres` 调整。 |
| 攻击 | 物种 AnimationSet 引用的 AttackProfile 定义动作阶段和轨迹，BiteSettings 定义采样与遮挡。查看各实际入口的覆盖后再调。 |
| 生产展示、碰撞与镜头 | Main 的母鳄与蜥展示倍率、生产 Motor/避障和路线许可、CameraRig 各自按现有入口。查看实际场景覆盖和运行派生，模型倍率只控制展示。 |

通用实验 Motor 用 `body_size_m`、`head_extent_m` 和 `tail_length_m` 构造身体查询。P11 拟合盒会覆盖实验碰撞，P15.2 让地面支撑与贴地吸附读取已安装躯干盒的尺寸和偏移，咬合目标 Area 沿用同一头身形状。浮力继续读取已独立校准的吃水尺寸。Main 母体的 Motor 与 WaypointRoutes 共用躯干形状，镜头用母体稳定代理边界，命中距离和嘴轨迹独立取现有资源。P15 的三档只改变陆地惯性。全局可变体型仍需逐入口验证，`navigation_clearance_m`、`camera_offset_m` 和 `feet_max_reach_m` 目前是预留字段。

## 本次预设

打开 `scenes/tests/animal_stress_lab.tscn`，根节点 **Tegu land inertia** 选档再 F6。W/S 让母鳄前后，A/D 转向，R 重摆六只。豹与蜥按固定节拍往返。命令行可在 `--` 后加 `--p15-heavy` 或 `--p15-agile`。Main 无此覆盖。

| 预设 | 蜥陆地加速 / 制动（m/s²） | 变更原因 |
|---|---|---|
| Baseline | 4.0 / 6.0 | 直接读取原泰加蜥实验值 |
| Heavy | 4.0 / 6.0 → 1.8 / 2.8 | 借现有鳄实验值，比较较慢起停 |
| Agile | 4.0 / 6.0 → 6.0 / 8.0 | 借现有豹实验值，比较较快起停 |

对应 `PAR-WORLD-ANIMAL_LAB-PROFILE-ACCELERATION_MPS2` 与 `PAR-WORLD-ANIMAL_LAB-PROFILE-BRAKING_MPS2`。预设在实验实例派生，所有源值和正式设计批准状态保留。体长、镜头、碰撞、命中窗口和水面参数在本次 A/B 保持原配置。

每次只改一族。记录场景、Parameter ID、原值→新值、原因、批准状态、录像时间和失败位置。若后续调整体型，先按新朝向扫掠验证躯干、头和尾，再对照 B 主渠及支渠净空、豹路径许可、镜头缩臂、脚可达与闭颌锚点。攻击距离独立评估，隔墙遮挡与每口一次必须继续成立。记录模型与逻辑代理的偏差，按源头修正尺寸或锚点。

## 接入第四物种

1. 制作独立 AnimalProfile，填写米制数据、能力和碰撞拟合。离线输出根朝 -Z 的 GLB，诊断源保留在制作目录。
2. 制作 RigMap，验证语义骨与嘴、脚、相机锚点在导入姿态的位置。制作 AnimationSet 和各动作元数据，声明速度、循环、阶段、根运动与轨迹。
3. 按能力配置 AttackProfile、命中采样设置和 InteractionProfile。接入实验生成适配器与允许的攻击配对，复用 AnimalMotor、Resolver 和交互协调器。Intent 只发意向，Motor 独占根位姿。同 tick 用实际运动或已证明同步的样本结算。
4. 先在实验入口检查出生、站走停转、坡水、遮挡、低帧跨窗、命中一次性、被咬释放、重置及旧事件失效。承担水面或攻击能力时跑相应实验，保存固定镜头证据。完成后再在 Main 单独接入。
5. 导出选择必要场景和资源，并检查字符串路径动态加载的模型、动画、元数据。用没有 Blender 的机器启动运行包确认，下发仅含 Godot 运行资源与必要可选桥接文件。
