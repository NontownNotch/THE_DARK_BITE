# AI_HANDOFF
- 2026-11-18用户要求记录P08完成，现为COMPLETE / USER_CONFIRMED，覆盖P08/.1–.4，当前实现基线P08.4。此为任务级确认，不新增逐设备/画面实测或数值批准。
- 前距2.2→1.9m、总角110→90°（左右45°）、嘴域半径.55→.4m，高度容差±.4m；新增嘴后.25m限幅，扇区与球域共同检查目标中心相对采样嘴位的后向投影。
- 3旧ID调值+1新稳定嘴后ID，数值PROPOSED/正式UNKNOWN，Inspector仍CombatAdapter.settings。原靶.16m、统一normal档、遮挡/单目标/一次结果保持，Main未改。
- 86/86定向，导入/12帧exit0；9参数validate0错误/19告警。新增后缘内外边界，40°/1.7m区内点；低帧水面弧线仍命中而首尾直线无候选。
- F6 scenes/tests/animal_bite_lab.tscn：Space/SurfaceSwim/WASD/TAB/R沿用；人工核前/侧更紧、嘴后仅少量容差。视觉/范围手感/硬件UNVERIFIED。
- 关键bite_settings.gd、mouth_sweep.gd、animal_bite_test.gd；完整清单与命令logs/agent_workflow/p08_4/summary.json、commands.log。
- 后续攻击及其他动作动画必须在同任务同步已接入消费者、最新资源/映射、时钟/位移/命中/取消/反馈，不能只更新预览或回接旧动画；规则见01_AGENT_CONTRACT第14条，受边界限制的入口列明待同步任务。
- STATUS/TASK_HISTORY与presentation接口交接已同步。本轮纯文档检查，不启动游戏/新编号；停止，P09待另行授权，旧失败和设备UNVERIFIED边界保留。
