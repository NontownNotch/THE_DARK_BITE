# 12 — Jaguar AI 任务追踪

| ID | 任务 | 前置 | 状态 |
|---|---|---|---|
| J00 | 现有项目审计与路径映射 | 无 | PASS |
| J01 | 领地数据、功能区与导航锚点 | J00 | PASS |
| J02 | Territory Memory 与 Utility Goal Selector | J01 | PASS |
| J03 | 日常生态行为与移动表现 | J02 | WAITING_TEST |
| J04 | 视觉、听觉、NoiseEvent 与记忆 | J00,J01 | TODO |
| J05 | Investigate 调查系统 | J04,J02 | TODO |
| J06 | 母体确认、潜伏、追击与攻击 | J04,J05 | TODO |
| J07 | Lost Sight、Search 与恢复巡逻 | J06 | TODO |
| J08 | Splash Escape 水花干扰与脱离 | J04,J07 | TODO |
| J09 | 两次潜行伏击击杀 | J06,J07 | TODO |
| J10 | 潜行绕过与遭遇完成 | J07,J09 | TODO |
| J11 | LevelDirector、Guardianship、反馈整合 | J08,J09,J10 | TODO |
| J12 | 调试、平衡、回归与完整验收 | 全部 | TODO |

规则：任何任务未通过人工验收，不进入依赖它的下一任务。J04 可在 J01/J02 开发期间并行，但对初学者建议按表顺序逐项做。

2026-11-15 J00：真实路径、A–G边界/路线、旧Jaguar占位、接口及缺口已写入 `16_PROJECT_MAPPING_TEMPLATE.md`；仅文档变更。Godot import与主场景12帧启动均退出0，环境权限/证书错误已记录。原F5、地图通行人工验收仍WAITING_TEST；J01及后续保持TODO。

2026-11-15 J01：执行时J00已由用户将上表标为PASS，前段为J00历史记录。A–G Resource、五类行为锚点、配置水道许可、现有waypoint适配与F6调试/测试已完成；56项/0失败，import、测试场景与原主场景启动均退出0。人工视觉/遍历仍WAITING_TEST；未挂接Main、未做巡逻决策，J02保持TODO。

2026-11-16 J02：执行时用户已将J01标PASS。记忆、归一化效用、Top候选加权抽选、目标保持/滞回、排除与原地意向、隔离分数面板已实现；119项0失败，import/新场景/原Main短启动退出0。新增数值注册与公式保持PROPOSED，未改旧玩法或推进J03；三组不同的是逻辑选点序列，真实巡逻/动作尚未接入，人工验收WAITING_TEST。

2026-11-16 J03：执行时用户tracker已将J02标PASS。隔离Routine完成真实路径移动/转向收速、四类锚点动作与计时、完成重选、无目标/受阻限时观察及显式线索STALK；52项0失败。Main不变，人工五项验收均WAITING_TEST；视觉/自然节奏/硬件UNVERIFIED。14新参数ID及1公式为PROPOSED；J04未实施。
