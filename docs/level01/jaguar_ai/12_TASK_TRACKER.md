# 12 — Jaguar AI 任务追踪

| ID | 任务 | 前置 | 状态 |
|---|---|---|---|
| J00 | 现有项目审计与路径映射 | 无 | PASS |
| J01 | 领地数据、功能区与导航锚点 | J00 | PASS |
| J02 | Territory Memory 与 Utility Goal Selector | J01 | PASS |
| J03 | 日常生态行为与移动表现 | J02 | PASS |
| J04 | 视觉、听觉、NoiseEvent 与记忆 | J00,J01 | PASS |
| J05 | Investigate 调查系统 | J04,J02 | PASS |
| J06 | 母体确认、潜伏、追击与攻击 | J04,J05 | PASS |
| J07 | Lost Sight、Search 与恢复巡逻 | J06 | PASS |
| J08 | Splash Escape 水花干扰与脱离 | J04,J07 | TODO |
| J09 | 两次潜行伏击击杀 | J06,J07 | TODO |
| J10 | 潜行绕过与遭遇完成 | J07,J09 | TODO |
| J11 | LevelDirector、Guardianship、反馈整合 | J08,J09,J10 | TODO |
| J12 | 调试、平衡、回归与完整验收 | 全部 | TODO |

规则：任何任务未通过人工验收，不进入依赖它的下一任务。J04 可在 J01/J02 开发期间并行，但对初学者建议按表顺序逐项做。

2026-11-16 用户单独要求“将目前已完成的美洲豹部分加入到关卡中”：生产JaguarActor子场景组合J01–J07，经GameLoop现有动态入口替换旧AI，Main场景/灰盒/母体移动未改；真实母体姿态、NoiseEmitter时钟/声音总线、受击语义反馈、R清状态已接通。Main集成33项、J07回归27项、母体Combat25项及显式旧版Jaguar44项全部0失败，最终import/Main120帧退出0。J07仍WAITING_TEST；本次接入不等于J11完成，不提前实现J08–J10、不发搜索失败即遭遇完成；F5人工视觉/遍历/反馈WAITING_TEST，硬件UNVERIFIED。93旧ID新增绑定与46个实际Main导出值采样，5个专属攻击覆盖复用J06，未改旧默认/正式设计批准。准确清单与命令见logs/agent_workflow/jaguar-main-summary.json。

2026-11-16 J07：执行时用户tracker的J06已PASS。失视立即停追，连续0.6s后冻结真实视觉位置/时间；沿许可路径前往快照，再优先观察/搜索锚点及可达邻点，最多3点，停顿转向检查，总时限14s。重新连续确认恢复追击；新有效声音转调查，不更新视觉快照；超时降警觉并重新Utility选目标。记录TIMEOUT/NEW_TARGET/KILLED/ENCOUNTER_BYPASSED，后两项仅生命周期记录接口，无J09/J10实现。27项0失败，J06回归32项、Routine52项0失败；最终import/实验场景/Main12帧均退出0。人工1前往最后视觉点、2不追实时位置、3有限合理点、4重确认追击、5恢复日常全部WAITING_TEST。3新ID/1公式PROPOSED、28旧ID只增消费关联；Main不改；J08保持TODO。

2026-11-15 J00：真实路径、A–G边界/路线、旧Jaguar占位、接口及缺口已写入 `16_PROJECT_MAPPING_TEMPLATE.md`；仅文档变更。Godot import与主场景12帧启动均退出0，环境权限/证书错误已记录。原F5、地图通行人工验收仍WAITING_TEST；J01及后续保持TODO。

2026-11-15 J01：执行时J00已由用户将上表标为PASS，前段为J00历史记录。A–G Resource、五类行为锚点、配置水道许可、现有waypoint适配与F6调试/测试已完成；56项/0失败，import、测试场景与原主场景启动均退出0。人工视觉/遍历仍WAITING_TEST；未挂接Main、未做巡逻决策，J02保持TODO。

2026-11-16 J02：执行时用户已将J01标PASS。记忆、归一化效用、Top候选加权抽选、目标保持/滞回、排除与原地意向、隔离分数面板已实现；119项0失败，import/新场景/原Main短启动退出0。新增数值注册与公式保持PROPOSED，未改旧玩法或推进J03；三组不同的是逻辑选点序列，真实巡逻/动作尚未接入，人工验收WAITING_TEST。

2026-11-16 J03：执行时用户tracker已将J02标PASS。隔离Routine完成真实路径移动/转向收速、四类锚点动作与计时、完成重选、无目标/受阻限时观察及显式线索STALK；52项0失败。Main不变，人工五项验收均WAITING_TEST；视觉/自然节奏/硬件UNVERIFIED。14新参数ID及1公式为PROPOSED；J04未实施。

2026-11-16 J04：用户已将J03标PASS。复用共享感知射线与NoiseEmitter，完成18/120°/连续0.7s确认、兼容NoiseEvent、声音距离/遮挡/环境衰减与分源空间记忆、有效范围/方向/遮挡内视觉干扰接口；43项0失败，共享47项0失败。只提供独立键盘实验场景，不改Main/原地形/弱敌；六项人工验收全部WAITING_TEST，完整Splash/J05未实施。数值9新ID为PROPOSED，12旧ID仅关联。

2026-11-16 J05：执行时用户tracker已将J02/J04标PASS。独立INVESTIGATE保存已听事件快照，按有效置信度/强度/年龄评分；复用J03慢速接近/减速/碰撞扫掠，到达停留并检查2–3个可达邻点；新强线索更新，结束/超时/受阻重新规划Routine，真实连续视觉确认中断至DETECT并发请求（J06战斗未实现）。32项0失败；人工验收1–5均WAITING_TEST；Main未接。4新参数/1公式PROPOSED，9旧ID仅消费关联。

2026-11-16 J06：执行时J04/J05已由用户标PASS。独立遭遇完成连续确认→潜伏/追击→前摇→单次攻击→恢复；复用CombatResolver和Map/Motion，MotherReceiver提供去重/保护/受击事件，无HP系统。失视清路径、冻结快照供J07，搜索未实现。32项0失败；import/实验场景/Main短启动退出0；人工1确认追击、2根系断视、3前摇、4单次命中、5保护、6不可达/巢穴排除均WAITING_TEST。3新ID/1公式PROPOSED，20旧ID仅消费及5项专属覆盖，旧默认/Main不变。J07仍TODO。
