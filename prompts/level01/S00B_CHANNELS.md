# S00B — 完成两条可玩的路线和实体障碍

**前置**：S00A 人工验收通过。只读 `AGENTS.md`、`24_HANDOFF.md`、`25_PROJECT_MAPPING.md`、`03A_TERRAIN_BUILD.md`、`03_SPACE_BLUEPRINT.md`、实际 TerrainRoot/母体节点。

在已有地形上布置 B 沉根暗渠、C 开阔水道、D 沉木交汇、G 浮叶庇护，构成可走的环路：A→B→D→E；A→C→D→E；D→B→G→A。B 有可绕行根系，C 更宽更直，D 有有效浮木遮挡，G 提供回巢出口。障碍有 `StaticBody3D + CollisionShape3D`，按母体实际宽度/体长预留转弯。所有物体作为可单独选中的节点/可复用子场景，而非不可编辑的整块网格。

不要改已有相机输入或主逻辑；不要加入敌人、潜行探测和关卡阶段。不要为视觉漂亮而牺牲可达路径。

**验收**：我从 A 经 B 到 E 可返回，从 A 经 C 到 E 可返回，并能 D→B→G→A；角色撞到根系/浮木不会穿墙或永久卡死；镜头仍能判断转向。明确记录 3 条路线和潜在卡点。更新 HANDOFF/TASK_TRACKER，不自动 commit。
