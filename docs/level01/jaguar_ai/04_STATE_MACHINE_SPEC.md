# 04 — 状态机规格

## Routine
进入条件：没有更高优先级目标。
行为：由 TerritoryDirector 选择区域与动作。
退出：收到有效线索、确认母体或进入特殊控制状态。

## Investigate
进入：收到未确认的 NoiseEvent / 环境异常。
目标：事件位置。
行为：接近、减速、观察、嗅闻、检查附近。
退出：确认母体→Combat；发现新线索→更新目标；计时结束→Routine。
禁止：把事件位置直接当作母体当前位置。

## Detect Confirm
进入：视觉候选目标满足距离、角度和遮挡条件。
行为：累计连续有效可见时间；短暂视线中断可按容错计时处理。
退出：达到确认阈值→Stalk/Chase；超时未确认→Routine/Investigate。

## Stalk Mother
进入：已确认母体，但距离或路径不适合立即攻击。
行为：沿可达路径接近，使用环境遮挡和目标可见性。
退出：进入追击距离→Chase；失去视觉→Search。

## Chase / Attack
Chase：只追当前真实可见目标；若视觉中断，使用 last_known_position 并进入 LostSight/Search。
Attack Windup：显示明确前摇，攻击只结算一次。
Attack Recovery：执行冷却，不能每帧重复伤害。
攻击参数均可导出。

## Lost Sight / Search
失去视觉后冻结 last_known_position；不得继续追踪玩家实时 transform。
先前往最后已知位置，再访问有限搜索点。
搜索期间新视觉确认→Chase；新声音→Investigate/Search 目标更新，但不直接确认玩家。
计时结束且无新线索→降低警觉并返回 Routine。

## Disoriented / Recovering
有效水花命中→Disoriented。
Disoriented：短暂视觉干扰和惊扰动作；不更新母体实时位置。
结束→Recovering。
Recovering：重新观察，连续满足视觉条件才可确认母体；可先调查水花声源。
不允许恢复瞬间获得玩家坐标。

## Dead
第二次有效潜行命中后进入 DEAD。停止移动、感知和攻击；向关卡发送一次 `jaguar_killed`。
死亡事件必须去重，重试时恢复初始状态。
