# UI_TASKS — 任务索引与当前状态

UI00 工程静态审计已完成。后续按 [执行顺序](UI_EXECUTION_ORDER.md) 逐项实施。接口缺口以 [UI_ARCHITECTURE](UI_ARCHITECTURE.md) 为准。

| ID | 提示词与范围 | 工程依赖与风险 | 状态 |
| --- | --- | --- | --- |
| UI00 | [初始化](../../prompts/ui/UI00_INITIALIZATION.md)，审计与接口映射 | 已定位基线、完整开场和独立守护，已确认四张参考图 | 静态验收通过 |
| UI01 | [视觉组件库](../../prompts/ui/UI01_STYLE_LIBRARY.md)，Theme、八类组件、局部 CRT、独立预览 | 系统字体与中文回退已核对，两种分辨率已渲染。预览由用户签收 | 已实现待验收 |
| UI02 | [正式 HUD](../../prompts/ui/UI02_GAMEPLAY_HUD.md)，四类状态与布局 | UI01 视觉签收。合场共享母体和输入，确认唯一 HUD 与 F1 冲突 | 未开始 |
| UI03 | [母幼联系](../../prompts/ui/UI03_MATERNAL_LINK.md)，动态成员和已知信息 | UI02、开场个体危险及守护群体警报。持续逐个感知和个体生命未接入 | 未开始 |
| UI04 | [感知界面](../../prompts/ui/UI04_SENSORY_ANALYSIS.md)，波形、方向、衰减 | UI01/02、SpatialHearing、NoiseEmitter、FeedbackManager。实时包络和豹叫统一事件未接入 | 未开始 |
| UI05 | [威胁警报](../../prompts/ui/UI05_THREAT_ALERTS.md)，危险、去重和攻击反馈 | UI02/04、开场危险票据及守护警报。核对动画咬合和 fallback 命中，受击信号按入口取证 | 未开始 |
| UI06 | [操作教学](../../prompts/ui/UI06_TUTORIAL.md)，当前操作提示 | UI02、OpeningFlow 与现有教学暂停。核对真实意向完成、键位回退、字幕和焦点 | 未开始 |
| UI07 | [菜单校准](../../prompts/ui/UI07_MENU_CALIBRATION.md)，入口、设备状态和恢复 | UI00/01、InputGateway 与现行开场。菜单入口待接线，硬件能力需实机验证 | 未开始 |
| UI08 | [自主回归](../../prompts/ui/UI08_AUTONOMOUS_RETURN.md)，关注转移 | UI03/04/05、`mother.returning` 与团聚接口。回归和失联独立呈现，保持新警报 | 未开始 |
| UI09 | [辅助界面](../../prompts/ui/UI09_SECONDARY_SCREENS.md)，暂停、设置和结算 | UI02/07。重试可复用，玩家暂停、正式设置和守护成功结算缺入口或条件 | 未开始 |
| UI10 | [最终完善](../../prompts/ui/UI10_FINAL_POLISH.md)，视觉、性能和完整流程 | 适用任务接入完成后，按两种分辨率、实机设备和异常路径验收 | 未开始 |

顺序与进入/离开条件见 [UI_EXECUTION_ORDER.md](UI_EXECUTION_ORDER.md)。修复用 [BUGFIX](../../prompts/ui/BUGFIX.md)，需求调整用 [CHANGE_REQUEST](../../prompts/ui/CHANGE_REQUEST.md)；这两个模板是本包整理补充，不是上一轮 UI00–UI10 原文。

## 每项完成记录

只为当前任务填写：实际修改文件、已接入接口、检查结果、Inspector 位置、人工步骤、已知缺口和下一任务。实现状态可用“未开始 / 进行中 / 已实现待验收 / 已验收 / 受接口缺失影响”。未测硬件、模拟波形或独立预览不能作为真实系统接入通过的依据。

验证记录见 [UI00](../../logs/agent_workflow/ui00_initialization/verification.txt) 与 [UI01](../../logs/agent_workflow/ui01_style_library/verification.txt)。UI02 的进入条件是 UI01 视觉签收。

