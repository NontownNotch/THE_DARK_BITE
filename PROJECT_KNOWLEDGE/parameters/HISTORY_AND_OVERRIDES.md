# 数值来源、覆盖与历史

- Document ID: PK-PARAMETER-HISTORY；版本1.0；整理2026-11-16
- 基线296df9b；设计来源UNKNOWN与实现证据分开

## 生效顺序

一般路径是：脚本默认 → 场景实例或内嵌Resource覆盖 → _init/_ready/其他调用者赋值 → 状态/输入修正 → 公式与限幅 → 物理碰撞/设备输出。引擎属性没有在场景显式保存时，还需当前引擎默认与运行读取。不是后出现的数字无条件覆盖所有对象。

例如Perception默认视距12只是一类组件的默认值：旧Jaguar创建自己的组件后改18，Tegu仍12。这不是全项目视距变18。注册表中的runtime_assignments/use_sites只是同名词法候选，`result.left`不能因此当成HapticComposer.left的覆盖。

| 已确认的对象关系 | 参数ID | 来源与当前事实 |
|---|---|---|
| 旧Jaguar组件视距 | PAR-ENCOUNTERS-PERCEPTION_COMPONENT-SIGHT_DISTANCE | 默认12；jaguar.gd:51改18；隔离采样分别读到Tegu12/Jaguar18 |
| 旧Jaguar遮挡层 | PAR-ENCOUNTERS-PERCEPTION_COMPONENT-OCCLUDER_MASK | 默认4；Jaguar改5；不能改写GameplayZones同名参数 |
| 攻击噪声间隔 | PAR-ENCOUNTERS-NOISE_EMITTER-ATTACK_INTERVAL | 默认0.8；GameLoop:63改0；sample内部仍以max(0.01,interval)处理 |
| 视觉模型缩放 | PAR-PRESENTATION-ANIMAL_VISUAL-MODEL_SCALE | 默认1；Main母体.4/蜥蜴.002；碰撞另取Placeholder网格 |
| 环境纹理gain | PAR-FEEDBACK-HAPTIC_TEXTURE-GAIN | 默认.5；WaterFeedback创建water=.45/roots=.65；HapticLab四资源各自覆盖 |
| 实验台静音 | PAR-FEEDBACK-FEEDBACK_MANAGER-AUDIO_GAIN | Main默认.18，HapticLab设0；不是主体验静音 |
| 感知夹具速度 | PAR-MOTHER-MOTHER-MOVE_SPEED | Main默认3；独立夹具Z/X/C改1/3/6，不是难度模式 |
| J01夹具输入隔离 | PAR-INPUT-INPUT_GATEWAY-START_LIVE、PAR-INPUT-POSE_RECEIVER-PORT | 夹具false/0，不替代Main默认true/5055 |

本表是注册表证据关系的解释，不是另一份可维护的参数配置；当前值以ID条目及对象上下文为准。

## 历史变化怎么读

declaration_history记录变量声明的逐条增加/删除表达式；scene_parameter_history从完整历史场景恢复相同文件/节点/属性的值，避免把其他节点的同名gain或scale串到一起。首次发现不是创建时间的绝对证明；节点改名后的连续性UNKNOWN。基线commit不是所有值的引入commit。

关键例子（具体commit/前后值在相应ID.history）：

- PAR-ENCOUNTERS-JAGUAR-ATTACK_WINDUP：1045727为0.45，36416f9改0.7；同轮escape_seconds从1.2改1.8，是已有遭遇恢复空间平衡，不是完整结算验收。
- PAR-MOTHER-MOTHER-FORWARD_SPEED_MULTIPLIER：额外向前倍率使基础3与理论4.5不同；须一起检查移动噪声fast_speed=4与实际反馈速度分母。
- PAR-FLOW-GAME_LOOP-PURSUIT_RETURN_ENABLED：4925fa5新增false门控。当前用户保留返回意图；旧临时关闭不视为永久废弃，数值是否恢复未批准。
- 头Pitch v3替换历史手柄俯仰进退；Adapter的8°/45°和惯性速率仍存在，但当前网关不消费该移动输出。它们不能替代当前头部5°/25°参数。
- 观察按键由旧JLIK改方向键；这属于映射/调试冲突修正，不是转速设计被正式批准。
- 场景蜥蜴scale=.002与旧测试期望.000955不一致；本轮不改场景或测试，不把Bug修复/人工视觉调参推成新正式值。

## 历史tree的另一版J01

763ecdea树的固定六点PATROL有patrol_speed=1.6、pause=.6、retry=2及人工浅水多边形；当前HEAD和48个可达commit没有该测试路径。3个历史参数以PAR-HISTORICAL-JAGUAR_MOTION-*单列：当前实现N/A、NOT_IMPLEMENTED，历史值留history，不恢复代码。

该快照29项0失败/17圈是历史自述，不能混入当前J01的56项结果；当前J01为数据/许可夹具而非固定巡逻。未保留原因UNKNOWN，不标负责人否决/DEPRECATED。原patch和测试文本见上级evidence。

## 公式版本与缺失机制

当前公式见各系统Design与FORMULAS.json。历史手柄两档/滑停/甩动公式、新头Pitch/肩转向、旧Jaguar状态与未来Utility评分分别保留，不合并为一个“最终公式”。J01权重未参与新评分，因此不存在可恢复的当前Utility总分公式。无血量/伤害公式、装备、BUFF、难度叠乘、存档属性修正的实现证据，不虚构这些层。

老文档11_BALANCE_PARAMETERS和Jaguar08参数表自称建议初值；数值相同也不证明正式批准。原PDF/负责人原始对话不可达，当前正式设计值大多UNKNOWN。原文数字行保存在document_numbers，历史代码数字diff保存在numeric_history；这些证据不能直接当运行值。
