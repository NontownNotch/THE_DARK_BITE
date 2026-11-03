# 任务看板（一次仅执行一个 ID）

状态：`TODO / IN_PROGRESS / WAITING_TEST / PASS / BLOCKED / DEFERRED`；**默认全部 TODO，不能因为灰盒已经搭好就认为空间测试全过**。

| ID | 类别 | 交付目标 | 依赖 | 人工闸门测试 | 状态 |
|---|---|---|---|---|---|
| T00 | 审计 | 把已有灰盒/脚本映射到新关卡，不改场景 | 无 | MAPPING 被人确认 | PASS |
| S00A | 地形 | 扩大水域/高差/三泥洲两泥脊/闭合外围 | T00 | 03A §4 人工闸门 | PASS |
| S00B | 地形 | 细窄B/水系回环/主要根木掩体 | S00A | 03A §5 | TODO |
| S00C | 地形 | 地貌层次/全周边与镜头验收 | S00B | 03A §6 | TODO |
| S01 | 空间 | 7区语义锚点/Area/区域进入事件 | S00C | S06 | TODO |
| S02 | 空间 | 现有路线连通性、碰撞/卡死修复 | S01 | S01–S03 | TODO |
| S03 | 空间 | 藏身、遮挡、暴露区差异 | S02 | S04–S05、P01 | TODO |
| S04 | 空间 | 返航/敌人可达航点、导航 debug | S02 | S07、X03 | TODO |
| F01 | 流程 | LevelDirector 基础状态、目标 UI 与事件 | S01 | F01、F02 | TODO |
| F02 | 流程 | 巢穴教学/幼体警报/路线目标 | F01,S03 | F01–F03 | TODO |
| F03 | 流程 | 驱离/绕行都可推进、阶段抗卡死 | F02,E02 | F04–F05 | TODO |
| E01 | 敌人 | 共用视觉/水声/记忆感知 | S03 | P01–P06 | TODO |
| E02 | 敌人 | 泰加蜥巡游→接近幼体→逃离 | E01,F02 | E01–E02 | TODO |
| E03 | 敌人 | 短距离攻击/威慑与受击判定 | E02 | E03–E04 | TODO |
| E04 | 敌人 | 美洲豹调查→搜索→追击→脱离 | E01,S04,F03 | E05–E07 | TODO |
| G01 | 守护 | 幼体安全与直接威胁/压力 | F03,E04 | G01–G02 | TODO |
| G02 | 守护 | 过度追杀识别与有限威胁升级 | G01 | G03–G04 | TODO |
| G03 | 守护 | 感知关注/语义音效和触觉接口 | G01 | G05 | TODO |
| G04 | 守护 | 安全条件、自主返回、可理解动作 | G01,S04,G03 | G06–G10 | TODO |
| I01 | 整合 | 完整关卡阶段/检查点/结算/重试 | F03,E04,G04 | F06–F09、X01–X05 | TODO |
| I02 | 整合 | 三条路径+节奏+数值调整 | I01,G02 | 全部主流程 3 次 | TODO |
| Q01 | 验收 | 自动冒烟/日志与手动回归 | 各阶段持续 | `12`, `13` | TODO |
| Q02 | 验收 | 无讲解试玩、Bug 归档与冻结 | I02,Q01 | 无 P0 阻断/能从头玩到结算 | TODO |

## 分块里程碑

T00 已由用户验收（2026-11-04）。S00A 新增原生 terrain 子场景，保留原对象/镜头/外设接口；最终import、主场景12帧、地形288项及核心循环退出0且无错误。首次5055占用已自行解除后复跑通过，未关闭用户进程。F5/八方向实机边界与可编辑性仍待人测，S00A 为 WAITING_TEST；准确命令、坐标和五步验收见 `25_PROJECT_MAPPING.md` 顶部增量。未执行 S00B/S00C/S01；下一任务待用户验收S00A后为S00B。

- `M1 SPACE`：S01–S04 通过；现有灰盒得到真实的连通和潜行空间，保留用户视觉。
- `M2 FIRST ENCOUNTER`：F01/F02/E01/E02/E03/F03 通过；第一场弱敌遭遇完整且可重玩。
- `M3 SEARCH`：E04 通过；强敌能搜、能失去线索，玩家能脱离。
- `M4 GUARDIANSHIP`：G01–G04 通过；真实守护边界和自主返回。
- `M5 PLAYABLE`：I01/I02/Q01/Q02 通过；完整关卡与结算可玩。

## 关键依赖提示
- 在 T00 前不做任何大场景重构。
- S01–S04 可以逐项执行，不要求同一天完成。
- F03 需等 E02 实现，若顺序导致等待可以先做 F01/F02，再做 E01/E02/E03，最后做 F03。
- Q01 贯穿全程，不要等最后一天才补自动检查。

## 精确的 Agent 任务提示词文件

- `T00`：`prompts/level01/T00_AUDIT.md`
- `S00A`：`prompts/level01/S00A_TERRAIN.md`（后续B/C按用户指定提示执行）
- `S01`：`prompts/level01/S01_ZONES.md`
- `S02`：`prompts/level01/S02_TRAVERSAL.md`
- `S03`：`prompts/level01/S03_COVER.md`
- `S04`：`prompts/level01/S04_WAYPOINTS.md`
- `F01`：`prompts/level01/F01_DIRECTOR.md`
- `F02`：`prompts/level01/F02_WARNING.md`
- `E01`：`prompts/level01/E01_PERCEPTION.md`
- `E02`：`prompts/level01/E02_TEGU.md`
- `E03`：`prompts/level01/E03_ATTACK.md`
- `F03`：`prompts/level01/F03_RESOLVE.md`
- `E04`：`prompts/level01/E04_JAGUAR.md`
- `G01`：`prompts/level01/G01_SAFETY.md`
- `G02`：`prompts/level01/G02_PURSUIT.md`
- `G03`：`prompts/level01/G03_ATTENTION.md`
- `G04`：`prompts/level01/G04_RETURN.md`
- `I01`：`prompts/level01/I01_CHECKPOINT.md`
- `I02`：`prompts/level01/I02_BALANCE.md`
- `Q01`：`prompts/level01/Q01_TEST_AUTOMATION.md`
- `Q02`：`prompts/level01/Q02_FINAL_PLAYTEST.md`
