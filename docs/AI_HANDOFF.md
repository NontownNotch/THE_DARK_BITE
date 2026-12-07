# AI_HANDOFF

## 给设计者

守护 F6 到 C 主潭按 Space。出手劈水和攻击回落的宽环都从嘴边扩散。开场 Shift+0 后可复看合场。实机观感待签收。[V07 试玩行](environment_art/ACCEPTANCE.md)

## 给 Agent

`river_action_splash.gd` 用攻击当帧嘴部的有效水点统一短浪、起溅和波纹，实际躯干入水仍负责触发。Godot 4.7.2 导入及双入口退出 0，实窗 45/45、余波 6/6、参数校验 0 错误。1080p60、实体设备 UNVERIFIED。下一轮 V05 暮色。[验证与取帧](../logs/agent_workflow/environment_art/v07_bite_waterline/verification.txt)
