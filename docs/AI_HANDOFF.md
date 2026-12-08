# AI_HANDOFF

## 给设计者

按 V05 恢复地区天色。开场和 A 为橙色夕阳，沿东岸至 C 渐成橙色余晖，B/D/E/F/G、支路及外围为初夜。守护 F6 从巢前沿东岸到 C，再折返复看。[试玩单](environment_art/ACCEPTANCE.md)
## 给 Agent

- 守护泰加蜥退避中再遇母鳄。`guard_tegu.gd` 让确认前路被拦等紧急情况当帧换藏身处。种子 37 第 2 帧确认并改路，实游再拉开半米。拦截、再发现和背面回归 21/21；旧晚段露面夹具视野断言修前修后均 7/9。F6、M、N 让蜥先退避，再从其逃路前方露面复看。实窗与设备 UNVERIFIED。[本轮验证](../logs/agent_workflow/guard_tegu_refuge_reencounter/verification.txt) · [上轮正背向验证](../logs/agent_workflow/guard_tegu_front_sight/verification.txt)
- 母鳄咬击机位再后移 0.40 米，完整近景位于母体原点前方约 1.20 米。三入口无头 31/31，咬合期间吻尖拟合点仍入画。F6 守护于开阔水面按 Space 复看前背构图，实窗 UNVERIFIED。[机位](../logs/agent_workflow/mother_bite_view_rear/verification.txt) · [宽镜头](../logs/agent_workflow/mother_bite_view_wider/verification.txt)
- `valley_daylight.gd` 恢复原三套配色和合流采样，`shoal_water.gdshader` 恢复 A 的暖反光。双入口启动通过，无头地域 71/71，实窗 78/78，开场键盘 48/48。本机原生 1080p 短测 C 和白木通过。按试玩单复看 A→C→A 与河口，真人观感、全图帧耗及设备本轮 UNVERIFIED。[取帧与命令](../logs/agent_workflow/environment_art/restore_v05_regions/verification.txt)
- 守护断木卡死修复。`main_mother_motor.gd` 接纳受限的向下脱困步，保留水域和接触检查。西侧和北侧断木进岸采样 79 条，完全锁死从 2 降到 0，3 条前进停住均可倒退。真实物理帧按 W、S、D 回归 5/5，实图岸边 9/9、开场控制 63/63。下一项在 Godot F6 复玩 D 区两根断木及 G 浅湾。实窗与设备 UNVERIFIED。[点位与命令](../logs/agent_workflow/guard_log_lock/verification.txt)
- 守护美洲豹模型已和开场对齐，1.42 米→3.54 米。`guard_jaguar.gd` 缓存母鳄初始参考长度，独立与接续入口无头读数均为 2.500786 倍，警戒范围回归 13/13。实窗观感 UNVERIFIED。Godot F6 守护，按 M、Y 生成后复看水线与上岸脚底。[命令与结果](../logs/agent_workflow/guard_jaguar_size_match/verification.txt)
