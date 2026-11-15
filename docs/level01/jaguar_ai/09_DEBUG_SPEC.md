# 09 — F1/F3 调试规格

## F1 只读状态面板
- high_level_state
- sub_state
- current_intent
- current_territory_zone
- selected_goal
- selected_goal_score
- last_visited_zone / last_visited_time
- zone_staleness
- recent_visit_penalty
- current_noise_event / event_position / confidence
- can_see_mother / visual_confidence
- last_seen_position
- last_heard_position
- last_known_position
- search_target / search_timer
- disoriented_timer / recovering_timer
- stealth_hit_count / max_stealth_hits
- encounter_outcome

## F3 世界可视化
- 领地区域边界与 zone_id
- 区域用途与适宜度
- 最近访问时间/陈旧度热度
- 当前选中目标与候选分数
- 实际导航路径与不可达原因
- 视觉视锥与射线遮挡
- NoiseEvent 声源点与传播范围
- LastKnownPosition
- SearchTarget 与搜索点序号
- Splash 命中扇形与距离
- 潜行伏击有效范围/攻击角度

## Debug 规则
- 调试信息只读，不直接改变 AI 决策。
- Debug 快捷操作仅在 debug 模式启用。
- 不允许每帧输出大量日志；事件变化时才记录。
- F1/F3 关闭后不应继续执行昂贵的绘制逻辑。
