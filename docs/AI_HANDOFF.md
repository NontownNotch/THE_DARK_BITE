# AI_HANDOFF

**给设计者**　V06 开场扩光，白木滤镜半径 10.94→19.69 米、浅滩 14.48→26.06 米，常规切段时灯与滤镜同用三秒淡出。F6 完整开场按 Shift+2、Shift+3 复看白木、浅滩，再走自然解警。双入口启动通过，实窗 79/79；开场事件改前改后均 39/42。逐区观感及设备 UNVERIFIED。[本轮验证](../logs/agent_workflow/environment_art/v06_opening_spread/verification.txt) · [守护 V06 验证](../logs/agent_workflow/environment_art/v06_wider_soft_light/verification.txt)　按 V05 恢复地区天色。开场和 A 为橙色夕阳，沿东岸至 C 渐成橙色余晖，B/D/E/F/G、支路及外围为初夜。守护 F6 从巢前沿东岸到 C，再折返复看。[试玩单](environment_art/ACCEPTANCE.md)

## 给 Agent

- G03 幼体描边加入 CRT 扫描线、细颗粒和外侧余光。守护与完整开场无头启动通过，守护接线 11/11，描边遮挡实窗 10/10。F6 守护、M、J 后按 C 近看，再隔岸复看描边并按 L 解警。编辑器观感及设备 UNVERIFIED。[描边验证](../logs/agent_workflow/juvenile_alarm_outline_crt/verification.txt) · [出画光晕验证](../logs/agent_workflow/juvenile_alarm_edge_glow_fade/verification.txt)
- 完整开场血条由第一次有效豹咬解锁，教学暗幕与场景一起压暗血条。已显示时解警、等待团聚、回血连续呈现。F6 完整开场走到第一次受击，再继续到 Q 甩水教学复看。编辑器人工全流程及设备 UNVERIFIED。[解锁与变暗验证](../logs/agent_workflow/opening_health_unlock_dim/verification.txt)
- F6 首条校准字幕现在也淡入 0.25 秒、停留 4 秒、淡出 0.25 秒。字幕消失后仍可按 Enter 开始，提前校准完成会随推镜淡出。无头开场 189/189，实窗 9 项通过。F6 后等待约 4.5 秒、按 Enter，再按 R 复看。实体设备 UNVERIFIED。[校准字幕验证](../logs/agent_workflow/opening_calibration_subtitle_timeout/verification.txt) · [游玩字幕计时](../logs/agent_workflow/opening_timed_subtitles/verification.txt)
- 守护泰加蜥退避中再遇母鳄。`guard_tegu.gd` 让确认前路被拦等紧急情况当帧换藏身处。种子 37 第 2 帧确认并改路，实游再拉开半米。拦截、再发现和背面回归 21/21；旧晚段露面夹具视野断言修前修后均 7/9。F6、M、N 让蜥先退避，再从其逃路前方露面复看。实窗与设备 UNVERIFIED。[本轮验证](../logs/agent_workflow/guard_tegu_refuge_reencounter/verification.txt) · [上轮正背向验证](../logs/agent_workflow/guard_tegu_front_sight/verification.txt)
- 母鳄咬击机位再后移 0.40 米，完整近景位于母体原点前方约 1.20 米。三入口无头 31/31，咬合期间吻尖拟合点仍入画。F6 守护于开阔水面按 Space 复看前背构图，实窗 UNVERIFIED。[机位](../logs/agent_workflow/mother_bite_view_rear/verification.txt) · [宽镜头](../logs/agent_workflow/mother_bite_view_wider/verification.txt)
- `valley_daylight.gd` 恢复原三套配色和合流采样，`shoal_water.gdshader` 恢复 A 的暖反光。双入口启动通过，无头地域 71/71，实窗 78/78，开场键盘 48/48。本机原生 1080p 短测 C 和白木通过。按试玩单复看 A→C→A 与河口，真人观感、全图帧耗及设备本轮 UNVERIFIED。[取帧与命令](../logs/agent_workflow/environment_art/restore_v05_regions/verification.txt)
