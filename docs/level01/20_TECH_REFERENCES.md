# Godot 技术实现参考与防错提示

**最少参考这些官方资料**，执行任务时通过网页或本机 Godot 帮助验证项目当前版本 API；不要基于不匹配的 Godot 4.x 新版本示例硬改代码。

1. `CharacterBody3D` / `move_and_slide`：https://docs.godotengine.org/en/stable/classes/class_characterbody3d.html
   - `velocity` 应以单位/秒指定；`move_and_slide()` 在物理帧调用，不要把 velocity 再乘 `delta`。
2. `Area3D` / `body_entered`：https://docs.godotengine.org/en/stable/classes/class_area3d.html
   - 需要正确的 monitoring、collision layer/mask 和 CollisionShape3D；在进入/退出时触发一次事件。
3. `PhysicsRayQueryParameters3D` 与 `direct_space_state.intersect_ray`：https://docs.godotengine.org/en/stable/classes/class_physicsrayqueryparameters3d.html
   - 视线遮挡必须正确设置 mask 和排除敌人自身，防止“透墙看见”。
4. `NavigationAgent3D`：https://docs.godotengine.org/en/stable/classes/class_navigationagent3d.html
   - 计算下一个路径点不等于移动角色；需要物理移动代码；注意导航网格与实际碰撞地形一致性。
5. Godot Pause / process mode：https://docs.godotengine.org/en/stable/tutorials/scripting/pausing_games.html
   - `SceneTree.paused` 会暂停物理处理，失败与成功 UI 要能继续接收操作。
6. Godot SceneTree：https://docs.godotengine.org/en/stable/classes/class_scenetree.html
   - 场景切换、节点分组、重试、生命周期管理。
7. Godot CLI：https://docs.godotengine.org/en/stable/tutorials/editor/command_line_tutorial.html
   - 推荐 headless 导入和启动检查，但**不能替代 F5 游戏体验测试**。

## Arkham 设计参照（借原则，不复制内容）
- Prima Games，《Arkham Knight》Clock Tower Predator 遭遇：观察点、地板通道、转角、敌人的雷区部署：https://primagames.com/eguides/batman-arkham-knight-eguide/story-mode/chapter-3-it-is-dangerous-out-there
- GamePressure，《Arkham Knight》Predator challenge 介绍：https://www.gamepressure.com/batmanarkhamknight/challenges-predator/zd7a4a

## 测试注意
- Godot CLI 的成功只能证明场景/脚本的某些静态或启动问题不存在，不证明路线/视线/状态机行为正确。
- 本包只发语义化音效/触觉事件，不直接写 Windows HID 或 MediaPipe Python 脚本。
- 如某 API 在现有 Godot 版本不存在，应先核对版本，再设计等价兼容方式；不要未经同意升级整个引擎。
