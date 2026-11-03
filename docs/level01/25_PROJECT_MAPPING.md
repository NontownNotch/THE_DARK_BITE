# 当前 Godot 项目路径映射（T00 自动补全，用户确认）

**注意：当前没有提供现有 Godot 工程文件；此模板不能假装已经审计成功。**

| 设计职责 | 现有节点 / 代码路径 | 现状（REUSE / MODIFY / NEW / UNKNOWN） | 变更限制 |
|---|---|---|---|
| F5 主场景 | 待填 | UNKNOWN | 用户镜头/构图保留 |
| 母体场景/控制 | 待填 | UNKNOWN | 保留 InputGateway 语义 |
| 幼体组 | 待填 | UNKNOWN | 可新增安全区域 |
| 弱敌 | 待填 | UNKNOWN | 可新增 AI |
| 强敌 | 待填 | UNKNOWN | 可新增 AI |
| 相机 | 待填 | UNKNOWN | 不任意覆盖变换 |
| 现有地形/障碍 | 待填 | UNKNOWN | 优先加碰撞而非重做 |
| Area3D/区域标记 | 待填 | UNKNOWN | 可新增子节点 |
| 路径点/Navigation | 待填 | UNKNOWN | 先观察现状 |
| InputGateway / MediaPipe | 待填 | UNKNOWN | 当前任务保持不变 |
| DualSense 输入 | 待填 | UNKNOWN | 当前任务保持不变 |
| FeedbackManager / Audio | 待填 | UNKNOWN | 语义事件可扩充 |
| UI / Debug Overlay | 待填 | UNKNOWN | 可独立扩充 |

## T00 审计产出
1. 只列**相关文件**与场景树，不贴全仓库文件清单。
2. 列出现有可运行功能 + 在 Godot 中怎么实测复核。
3. 将 docs 逻辑名称映射到真实文件；如存在同功能脚本，明确 REUSE 并修改后续任务提示词中的路径。
4. 报告潜在冲突（例如 main.tscn 重名、多个 autoload、已有 input handlers）。
5. 给出按本包任务增量实现的最小变更建议，不进行未授权重构。
