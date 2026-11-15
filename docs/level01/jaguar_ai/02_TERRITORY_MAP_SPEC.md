# 02 — 领地地图与活动区域规格

## 区域数据字段

每个活动区应以可编辑 Resource 或场景节点数据配置：
- `zone_id`
- `zone_role`（CORE / CORRIDOR / OBSERVATION / REST / SCENT / WATER_EDGE / LOW_INTEREST）
- `habitat_suitability`（0–1）
- `observation_value`（0–1）
- `nest_avoidance`（0–1）
- `allowed_movement_modes`（LAND / SHALLOW_WATER / SWIM）
- `navigation_region_or_waypoints`
- `rest_anchor`（可选）
- `observation_anchors`（可选）
- `scent_anchors`（可选）
- `search_anchors`（可选）

## 当前 A–G 语义映射（待 J00 核实）

| 区域 | 名称 | 美洲豹用途 |
|---|---|---|
| A | 巢穴 | 低兴趣，避免日常深入 |
| B | 暗渠 | 次要通道，检查宽度和可达性 |
| C | 开阔水道 | 重要水边观察区 |
| D | 沉木 | 遮挡检查、观察和搜索锚点 |
| E | 泥岸 | 主要移动走廊 |
| F | 岩岸 | 核心活动区、休息和观察 |
| G | 庇护区 | 低兴趣/母体避难关联区，避免无故深入 |

这是语义初稿，不代表每个区域都必须放置一个巡逻点。J00 必须检查真实地图；如果灰盒结构与此不符，更新映射并让用户确认。

## 连通性

- 领地目标必须在导航上可达。
- 允许岸线连接、可通行浅水和配置为可游泳的水域路径。
- 不允许穿越不可达根系、封闭边界、过窄通道或未配置的深水障碍。
- 不要把所有深水一律设为不可达：美洲豹具备游泳能力，游戏中应根据具体水道可达性决定。
- 若某个区域不可达，目标选择必须排除它并显示 debug 原因。
- 不允许瞬移修复路径失败。

## 锚点不是巡逻循环

锚点表达“可以在哪里休息/观察/检查”，不是固定顺序。AI 应由 Utility Goal Selector 选择活动区，再选择区内合适锚点。
