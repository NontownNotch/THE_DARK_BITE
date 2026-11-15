# 文件盘点证据

排除.git/.godot/.venv/__pycache__/node_modules/builds/PROJECT_KNOWLEDGE；保留ignored logs与models。tracked由git -c core.quotepath=false ls-files匹配，避免中文路径被Git引号转义而误判。

| 路径 | Git | 字节 | 行 | 解释 |
|---|---|---:|---:|---|
| .gitattributes | tracked | 125 | 10 | configuration/data/tool or placeholder; inspect content |
| .gitignore | tracked | 88 | 11 | configuration/data/tool or placeholder; inspect content |
| AGENTS.md | tracked | 4954 | 88 | document/prompt/rule; individually audited |
| assets/audio/.gitkeep | tracked | 0 | 0 | configuration/data/tool or placeholder; inspect content |
| assets/haptics/BAKE.json | tracked | 2956 | 116 | configuration/data/tool or placeholder; inspect content |
| assets/haptics/predator_disturbance.wav | tracked | 387020 | 0 | source asset; metadata and references |
| assets/haptics/predator_disturbance.wav.import | tracked | 533 | 25 | Godot source import descriptor |
| assets/haptics/root_friction.wav | tracked | 643196 | 0 | source asset; metadata and references |
| assets/haptics/root_friction.wav.import | tracked | 512 | 25 | Godot source import descriptor |
| assets/haptics/SOURCES.json | tracked | 2815 | 58 | configuration/data/tool or placeholder; inspect content |
| assets/haptics/sources/splash_07.ogg | tracked | 62804 | 0 | source asset; metadata and references |
| assets/haptics/sources/splash_07.ogg.import | tracked | 406 | 20 | Godot source import descriptor |
| assets/haptics/sources/stream1.ogg | tracked | 624142 | 0 | source asset; metadata and references |
| assets/haptics/sources/stream1.ogg.import | tracked | 400 | 20 | Godot source import descriptor |
| assets/haptics/sources/waterfall1.ogg | tracked | 782682 | 0 | source asset; metadata and references |
| assets/haptics/sources/waterfall1.ogg.import | tracked | 408 | 20 | Godot source import descriptor |
| assets/haptics/sources/wood_rubbing_preview.mp3 | tracked | 81504 | 0 | source asset; metadata and references |
| assets/haptics/sources/wood_rubbing_preview.mp3.import | tracked | 412 | 20 | Godot source import descriptor |
| assets/haptics/water_before_fidelity/BAKE.json | tracked | 2720 | 113 | configuration/data/tool or placeholder; inspect content |
| assets/haptics/water_before_fidelity/water_flow.wav | tracked | 1056044 | 0 | source asset; metadata and references |
| assets/haptics/water_before_fidelity/water_flow.wav.import | tracked | 525 | 25 | Godot source import descriptor |
| assets/haptics/water_before_fidelity/water_splash.wav | tracked | 241904 | 0 | source asset; metadata and references |
| assets/haptics/water_before_fidelity/water_splash.wav.import | tracked | 531 | 25 | Godot source import descriptor |
| assets/haptics/water_before_fidelity/water_turbulence.wav | tracked | 1056044 | 0 | source asset; metadata and references |
| assets/haptics/water_before_fidelity/water_turbulence.wav.import | tracked | 543 | 25 | Godot source import descriptor |
| assets/haptics/water_flow.wav | tracked | 1056044 | 0 | source asset; metadata and references |
| assets/haptics/water_flow.wav.import | tracked | 503 | 25 | Godot source import descriptor |
| assets/haptics/water_splash.wav | tracked | 241904 | 0 | source asset; metadata and references |
| assets/haptics/water_splash.wav.import | tracked | 509 | 25 | Godot source import descriptor |
| assets/haptics/water_turbulence.wav | tracked | 1056044 | 0 | source asset; metadata and references |
| assets/haptics/water_turbulence.wav.import | tracked | 521 | 25 | Godot source import descriptor |
| assets/models/.gitkeep | tracked | 0 | 0 | configuration/data/tool or placeholder; inspect content |
| assets/models/animals/black_caiman/black_caiman_placeholder.glb | tracked | 1508904 | 0 | source asset; metadata and references |
| assets/models/animals/black_caiman/black_caiman_placeholder.glb.import | tracked | 1222 | 46 | Godot source import descriptor |
| assets/models/animals/black_caiman/black_caiman_placeholder_0.png | tracked | 1345866 | 0 | source asset; metadata and references |
| assets/models/animals/black_caiman/black_caiman_placeholder_0.png.import | tracked | 1132 | 45 | Godot source import descriptor |
| assets/models/animals/tegu/tegu_placeholder.glb | tracked | 15090672 | 0 | source asset; metadata and references |
| assets/models/animals/tegu/tegu_placeholder.glb.import | tracked | 1190 | 46 | Godot source import descriptor |
| assets/models/animals/tegu/tegu_placeholder_0.png | tracked | 5409694 | 0 | source asset; metadata and references |
| assets/models/animals/tegu/tegu_placeholder_0.png.import | tracked | 1099 | 45 | Godot source import descriptor |
| assets/models/animals/tegu/tegu_placeholder_1.png | tracked | 3374667 | 0 | source asset; metadata and references |
| assets/models/animals/tegu/tegu_placeholder_1.png.import | tracked | 1100 | 45 | Godot source import descriptor |
| assets/models/animals/tegu/tegu_placeholder_2.png | tracked | 5259389 | 0 | source asset; metadata and references |
| assets/models/animals/tegu/tegu_placeholder_2.png.import | tracked | 1155 | 45 | Godot source import descriptor |
| assets/textures/.gitkeep | tracked | 0 | 0 | configuration/data/tool or placeholder; inspect content |
| bridge/dualsense_usb.py | tracked | 7641 | 157 | Python; signatures parsed below |
| bridge/face_recovery.py | tracked | 3228 | 68 | Python; signatures parsed below |
| bridge/haptic_audio.py | tracked | 6247 | 147 | Python; signatures parsed below |
| bridge/haptic_bridge.py | tracked | 4923 | 121 | Python; signatures parsed below |
| bridge/haptic_environment.py | tracked | 2544 | 64 | Python; signatures parsed below |
| bridge/haptic_materials.py | tracked | 6190 | 127 | Python; signatures parsed below |
| bridge/haptic_pcm.py | tracked | 9275 | 186 | Python; signatures parsed below |
| bridge/haptic_wasapi.py | tracked | 3581 | 100 | Python; signatures parsed below |
| bridge/head_pose.py | tracked | 14785 | 271 | Python; signatures parsed below |
| bridge/models/.gitkeep | ignored/untracked | 0 | 0 | ignored model binary; metadata only |
| bridge/models/face_landmarker.task | ignored/untracked | 3758596 | 0 | ignored model binary; metadata only |
| bridge/models/pose_landmarker.task | ignored/untracked | 5777746 | 0 | ignored model binary; metadata only |
| bridge/pose_bridge.py | tracked | 27629 | 484 | Python; signatures parsed below |
| bridge/README.md | tracked | 15224 | 120 | document/prompt/rule; individually audited |
| bridge/requirements.lock.txt | tracked | 366 | 21 | configuration/data/tool or placeholder; inspect content |
| bridge/requirements.txt | tracked | 24 | 3 | configuration/data/tool or placeholder; inspect content |
| bridge/tracking_geometry.py | tracked | 2665 | 47 | Python; signatures parsed below |
| bridge/trigger_bridge.py | tracked | 5557 | 162 | Python; signatures parsed below |
| config/.gitkeep | tracked | 0 | 0 | configuration/data/tool or placeholder; inspect content |
| docs/AI_HANDOFF.md | tracked | 1852 | 13 | document/prompt/rule; individually audited |
| docs/ARCHITECTURE.md | tracked | 9442 | 62 | document/prompt/rule; individually audited |
| docs/BUG_REPORT.md | tracked | 1233 | 31 | document/prompt/rule; individually audited |
| docs/CONTROL_SPEC.md | tracked | 25919 | 90 | document/prompt/rule; individually audited |
| docs/DAY_PLAN.md | tracked | 4014 | 44 | document/prompt/rule; individually audited |
| docs/DECISIONS.md | tracked | 9262 | 49 | document/prompt/rule; individually audited |
| docs/HAPTIC_LAB.md | tracked | 33081 | 259 | document/prompt/rule; individually audited |
| docs/HARDWARE_MATRIX.md | tracked | 13395 | 104 | document/prompt/rule; individually audited |
| docs/level01/00_INDEX.md | tracked | 3152 | 42 | document/prompt/rule; individually audited |
| docs/level01/01_SOURCE_AND_SCOPE.md | tracked | 2600 | 34 | document/prompt/rule; individually audited |
| docs/level01/02_LEVEL_GDD.md | tracked | 3664 | 50 | document/prompt/rule; individually audited |
| docs/level01/03_SPACE_BLUEPRINT.md | tracked | 14132 | 124 | document/prompt/rule; individually audited |
| docs/level01/03A_TERRAIN_BUILD.md | tracked | 18876 | 165 | document/prompt/rule; individually audited |
| docs/level01/04_LEVEL_FLOW.md | tracked | 4596 | 55 | document/prompt/rule; individually audited |
| docs/level01/05_PERCEPTION.md | tracked | 3690 | 39 | document/prompt/rule; individually audited |
| docs/level01/06_ENEMY_DESIGN.md | tracked | 4111 | 52 | document/prompt/rule; individually audited |
| docs/level01/07_ATTACK_AND_STEALTH.md | tracked | 2862 | 37 | document/prompt/rule; individually audited |
| docs/level01/08_GUARDIANSHIP.md | tracked | 4953 | 55 | document/prompt/rule; individually audited |
| docs/level01/09_DIRECTOR_AND_OUTCOMES.md | tracked | 3326 | 47 | document/prompt/rule; individually audited |
| docs/level01/10_TECH_ARCHITECTURE.md | tracked | 5295 | 92 | document/prompt/rule; individually audited |
| docs/level01/11_BALANCE_PARAMETERS.md | tracked | 2889 | 62 | document/prompt/rule; individually audited |
| docs/level01/12_ACCEPTANCE_TESTS.md | tracked | 4489 | 67 | document/prompt/rule; individually audited |
| docs/level01/13_REGRESSION.md | tracked | 1536 | 29 | document/prompt/rule; individually audited |
| docs/level01/14_TASK_TRACKER.md | tracked | 183636 | 1354 | document/prompt/rule; individually audited |
| docs/level01/15_BUG_REPORT.md | tracked | 1059 | 29 | document/prompt/rule; individually audited |
| docs/level01/16_AGENT_WORKFLOW.md | tracked | 2727 | 33 | document/prompt/rule; individually audited |
| docs/level01/17_EXPANSION_BACKLOG.md | tracked | 1785 | 31 | document/prompt/rule; individually audited |
| docs/level01/18_PLAYTEST.md | tracked | 1729 | 27 | document/prompt/rule; individually audited |
| docs/level01/19_DECISION_LOG.md | tracked | 954 | 12 | document/prompt/rule; individually audited |
| docs/level01/20_TECH_REFERENCES.md | tracked | 2529 | 28 | document/prompt/rule; individually audited |
| docs/level01/21_GAMEPLAY_DEBUG_SPEC.md | tracked | 1603 | 23 | document/prompt/rule; individually audited |
| docs/level01/22_SCENE_OWNERSHIP.md | tracked | 1830 | 23 | document/prompt/rule; individually audited |
| docs/level01/23_MILESTONE_GATES.md | tracked | 1911 | 33 | document/prompt/rule; individually audited |
| docs/level01/24_HANDOFF.md | tracked | 1529 | 15 | document/prompt/rule; individually audited |
| docs/level01/25_PROJECT_MAPPING.md | tracked | 23901 | 202 | document/prompt/rule; individually audited |
| docs/level01/26_EXECUTION_GUIDE.md | tracked | 3691 | 38 | document/prompt/rule; individually audited |
| docs/level01/jaguar_ai/00_SOURCE_AND_DESIGN_BOUNDARIES.md | tracked | 2885 | 40 | document/prompt/rule; individually audited |
| docs/level01/jaguar_ai/01_JAGUAR_AI_GDD.md | tracked | 10263 | 225 | document/prompt/rule; individually audited |
| docs/level01/jaguar_ai/02_TERRITORY_MAP_SPEC.md | tracked | 1864 | 44 | document/prompt/rule; individually audited |
| docs/level01/jaguar_ai/03_AI_ARCHITECTURE.md | tracked | 2530 | 63 | document/prompt/rule; individually audited |
| docs/level01/jaguar_ai/04_STATE_MACHINE_SPEC.md | tracked | 2132 | 47 | document/prompt/rule; individually audited |
| docs/level01/jaguar_ai/05_PERCEPTION_AND_EVENTS.md | tracked | 1770 | 54 | document/prompt/rule; individually audited |
| docs/level01/jaguar_ai/06_STEALTH_AND_COMBAT_SPEC.md | tracked | 1516 | 29 | document/prompt/rule; individually audited |
| docs/level01/jaguar_ai/07_INTEGRATION_CONTRACTS.md | tracked | 1756 | 39 | document/prompt/rule; individually audited |
| docs/level01/jaguar_ai/08_BALANCE_PARAMETERS.md | tracked | 1358 | 31 | document/prompt/rule; individually audited |
| docs/level01/jaguar_ai/09_DEBUG_SPEC.md | tracked | 1159 | 41 | document/prompt/rule; individually audited |
| docs/level01/jaguar_ai/10_ACCEPTANCE_TESTS.md | tracked | 2755 | 79 | document/prompt/rule; individually audited |
| docs/level01/jaguar_ai/11_REGRESSION_TESTS.md | tracked | 854 | 17 | document/prompt/rule; individually audited |
| docs/level01/jaguar_ai/12_TASK_TRACKER.md | tracked | 1732 | 24 | document/prompt/rule; individually audited |
| docs/level01/jaguar_ai/13_HANDOFF_TEMPLATE.md | tracked | 6294 | 37 | document/prompt/rule; individually audited |
| docs/level01/jaguar_ai/14_IMPLEMENTATION_GUIDE.md | tracked | 1300 | 23 | document/prompt/rule; individually audited |
| docs/level01/jaguar_ai/15_BUGFIX_GUIDE.md | tracked | 655 | 20 | document/prompt/rule; individually audited |
| docs/level01/jaguar_ai/16_PROJECT_MAPPING_TEMPLATE.md | tracked | 20948 | 101 | document/prompt/rule; individually audited |
| docs/level01/jaguar_ai/17_BUG_REPORT_TEMPLATE.md | tracked | 452 | 19 | document/prompt/rule; individually audited |
| docs/level01/jaguar_ai/18_PLAYTEST_LOG_TEMPLATE.md | tracked | 651 | 25 | document/prompt/rule; individually audited |
| docs/MANUAL_EDITING.md | tracked | 3575 | 32 | document/prompt/rule; individually audited |
| docs/PROJECT_BRIEF.md | tracked | 2917 | 30 | document/prompt/rule; individually audited |
| docs/SETUP_WINDOWS.md | tracked | 2518 | 36 | document/prompt/rule; individually audited |
| docs/TASKS.md | tracked | 1771 | 22 | document/prompt/rule; individually audited |
| docs/TEST_PLAN.md | tracked | 2398 | 35 | document/prompt/rule; individually audited |
| docs/TOKEN_PLAYBOOK.md | tracked | 2250 | 30 | document/prompt/rule; individually audited |
| docs/Umbrella_MediaPipe肩部识别与移动_移植指南.md | tracked | 22857 | 323 | document/prompt/rule; individually audited |
| experiments/.gitkeep | tracked | 0 | 0 | configuration/data/tool or placeholder; inspect content |
| experiments/dualsense_test.gd | tracked | 9099 | 217 | GDScript; signatures and references parsed below |
| experiments/dualsense_test.gd.uid | tracked | 20 | 2 | Godot stable script UID |
| experiments/dualsense_test.tscn | tracked | 306 | 13 | Godot text scene; parsed below |
| logs/pose_camera_exit.log | ignored/untracked | 34888 | 384 | ignored historical runtime evidence; not production source |
| logs/pose_camera_godot.log | ignored/untracked | 162025 | 1766 | ignored historical runtime evidence; not production source |
| logs/pose_camera_hotkeys.log | ignored/untracked | 41027 | 456 | ignored historical runtime evidence; not production source |
| logs/pose_camera_preview.err.log | ignored/untracked | 689 | 6 | ignored historical runtime evidence; not production source |
| logs/pose_camera_preview.out.log | ignored/untracked | 43041 | 577 | ignored historical runtime evidence; not production source |
| logs/pose_camera_preview.py | ignored/untracked | 3710 | 94 | ignored historical runtime evidence; not production source |
| logs/pose_camera_probe.gd | ignored/untracked | 960 | 26 | ignored historical runtime evidence; not production source |
| logs/pose_camera_probe.gd.uid | ignored/untracked | 20 | 2 | ignored historical runtime evidence; not production source |
| logs/pose_camera_python.err.log | ignored/untracked | 2076 | 15 | ignored historical runtime evidence; not production source |
| logs/pose_camera_python.log | ignored/untracked | 412732 | 2725 | ignored historical runtime evidence; not production source |
| logs/pose_external.err.log | ignored/untracked | 0 | 0 | ignored historical runtime evidence; not production source |
| logs/pose_external.out.log | ignored/untracked | 506 | 13 | ignored historical runtime evidence; not production source |
| logs/pose_simulator.log | ignored/untracked | 13354 | 108 | ignored historical runtime evidence; not production source |
| project.godot | tracked | 503 | 21 | configuration/data/tool or placeholder; inspect content |
| prompts/01_baseline.md | tracked | 871 | 10 | document/prompt/rule; individually audited |
| prompts/02_dualsense_spike.md | tracked | 996 | 10 | document/prompt/rule; individually audited |
| prompts/03_core_loop.md | tracked | 1095 | 10 | document/prompt/rule; individually audited |
| prompts/04_pose_bridge.md | tracked | 1081 | 10 | document/prompt/rule; individually audited |
| prompts/05_input_unification.md | tracked | 989 | 10 | document/prompt/rule; individually audited |
| prompts/06_haptic.md | tracked | 940 | 10 | document/prompt/rule; individually audited |
| prompts/07_autonomy.md | tracked | 965 | 10 | document/prompt/rule; individually audited |
| prompts/08_export.md | tracked | 914 | 8 | document/prompt/rule; individually audited |
| prompts/BUG_FIX.md | tracked | 947 | 11 | document/prompt/rule; individually audited |
| prompts/CHANGE_REQUEST.md | tracked | 641 | 13 | document/prompt/rule; individually audited |
| prompts/level01/BUGFIX.md | tracked | 1330 | 13 | document/prompt/rule; individually audited |
| prompts/level01/CHANGE_REQUEST.md | tracked | 612 | 11 | document/prompt/rule; individually audited |
| prompts/level01/E01_PERCEPTION.md | tracked | 2659 | 33 | document/prompt/rule; individually audited |
| prompts/level01/E02_TEGU.md | tracked | 2596 | 33 | document/prompt/rule; individually audited |
| prompts/level01/E03_ATTACK.md | tracked | 2626 | 33 | document/prompt/rule; individually audited |
| prompts/level01/E04_JAGUAR.md | tracked | 2733 | 33 | document/prompt/rule; individually audited |
| prompts/level01/F01_DIRECTOR.md | tracked | 2592 | 33 | document/prompt/rule; individually audited |
| prompts/level01/F02_WARNING.md | tracked | 2717 | 33 | document/prompt/rule; individually audited |
| prompts/level01/F03_RESOLVE.md | tracked | 2591 | 33 | document/prompt/rule; individually audited |
| prompts/level01/G01_SAFETY.md | tracked | 2671 | 33 | document/prompt/rule; individually audited |
| prompts/level01/G02_PURSUIT.md | tracked | 2675 | 33 | document/prompt/rule; individually audited |
| prompts/level01/G03_ATTENTION.md | tracked | 2650 | 33 | document/prompt/rule; individually audited |
| prompts/level01/G04_RETURN.md | tracked | 2764 | 33 | document/prompt/rule; individually audited |
| prompts/level01/I01_CHECKPOINT.md | tracked | 2807 | 33 | document/prompt/rule; individually audited |
| prompts/level01/I02_BALANCE.md | tracked | 2681 | 33 | document/prompt/rule; individually audited |
| prompts/level01/jaguar_ai/00_PROMPT_INDEX.md | tracked | 1130 | 22 | document/prompt/rule; individually audited |
| prompts/level01/jaguar_ai/BUGFIX.md | tracked | 857 | 13 | document/prompt/rule; individually audited |
| prompts/level01/jaguar_ai/CHANGE_REQUEST.md | tracked | 489 | 11 | document/prompt/rule; individually audited |
| prompts/level01/jaguar_ai/J00_AUDIT.md | tracked | 3183 | 51 | document/prompt/rule; individually audited |
| prompts/level01/jaguar_ai/J01_TERRITORY_MAP.md | tracked | 3255 | 49 | document/prompt/rule; individually audited |
| prompts/level01/jaguar_ai/J02_TERRITORY_MEMORY_UTILITY.md | tracked | 3204 | 56 | document/prompt/rule; individually audited |
| prompts/level01/jaguar_ai/J03_ECOLOGICAL_ROUTINE.md | tracked | 2997 | 50 | document/prompt/rule; individually audited |
| prompts/level01/jaguar_ai/J04_PERCEPTION_EVENTS.md | tracked | 3169 | 57 | document/prompt/rule; individually audited |
| prompts/level01/jaguar_ai/J05_INVESTIGATE.md | tracked | 2925 | 50 | document/prompt/rule; individually audited |
| prompts/level01/jaguar_ai/J06_DETECT_STALK_CHASE_ATTACK.md | tracked | 3155 | 52 | document/prompt/rule; individually audited |
| prompts/level01/jaguar_ai/J07_SEARCH_RECOVERY.md | tracked | 3086 | 52 | document/prompt/rule; individually audited |
| prompts/level01/jaguar_ai/J08_SPLASH_ESCAPE.md | tracked | 3610 | 62 | document/prompt/rule; individually audited |
| prompts/level01/jaguar_ai/J09_STEALTH_AMBUSH.md | tracked | 3230 | 51 | document/prompt/rule; individually audited |
| prompts/level01/jaguar_ai/J10_STEALTH_BYPASS.md | tracked | 3014 | 50 | document/prompt/rule; individually audited |
| prompts/level01/jaguar_ai/J11_GAMEPLAY_INTEGRATION.md | tracked | 3480 | 64 | document/prompt/rule; individually audited |
| prompts/level01/jaguar_ai/J12_DEBUG_QA_BALANCE.md | tracked | 3406 | 58 | document/prompt/rule; individually audited |
| prompts/level01/jaguar_ai/REGRESSION_RUN.md | tracked | 703 | 17 | document/prompt/rule; individually audited |
| prompts/level01/jaguar_ai/START.md | tracked | 877 | 10 | document/prompt/rule; individually audited |
| prompts/level01/Q01_TEST_AUTOMATION.md | tracked | 2709 | 33 | document/prompt/rule; individually audited |
| prompts/level01/Q02_FINAL_PLAYTEST.md | tracked | 2666 | 33 | document/prompt/rule; individually audited |
| prompts/level01/REGRESSION_RUN.md | tracked | 604 | 6 | document/prompt/rule; individually audited |
| prompts/level01/S00A_TERRAIN.md | tracked | 1489 | 12 | document/prompt/rule; individually audited |
| prompts/level01/S00B_CHANNELS.md | tracked | 1104 | 10 | document/prompt/rule; individually audited |
| prompts/level01/S00C_LANDMARKS.md | tracked | 1109 | 10 | document/prompt/rule; individually audited |
| prompts/level01/S01_ZONES.md | tracked | 2702 | 33 | document/prompt/rule; individually audited |
| prompts/level01/S02_TRAVERSAL.md | tracked | 2612 | 33 | document/prompt/rule; individually audited |
| prompts/level01/S03_COVER.md | tracked | 2658 | 33 | document/prompt/rule; individually audited |
| prompts/level01/S04_WAYPOINTS.md | tracked | 2643 | 33 | document/prompt/rule; individually audited |
| prompts/level01/START.md | tracked | 876 | 11 | document/prompt/rule; individually audited |
| prompts/level01/T00_AUDIT.md | tracked | 2812 | 33 | document/prompt/rule; individually audited |
| README.md | tracked | 4171 | 63 | document/prompt/rule; individually audited |
| scenes/HapticLab.tscn | tracked | 1547 | 54 | Godot text scene; parsed below |
| scenes/level01/cover_dressing.tscn | tracked | 118397 | 2094 | Godot text scene; parsed below |
| scenes/level01/gameplay_zones.tscn | tracked | 4148 | 157 | Godot text scene; parsed below |
| scenes/level01/jaguar_territory.tscn | tracked | 3068 | 92 | Godot text scene; parsed below |
| scenes/level01/terrain.tscn | tracked | 2195823 | 33709 | Godot text scene; parsed below |
| scenes/main.tscn | tracked | 5689 | 127 | Godot text scene; parsed below |
| scenes/tests/jaguar_territory_test.tscn | tracked | 919 | 28 | Godot text scene; parsed below |
| scenes/tests/perception_test.tscn | tracked | 2940 | 90 | Godot text scene; parsed below |
| scripts/.gitkeep | tracked | 0 | 0 | configuration/data/tool or placeholder; inspect content |
| scripts/behavior/animal_visual.gd | tracked | 2459 | 72 | GDScript; signatures and references parsed below |
| scripts/behavior/animal_visual.gd.uid | tracked | 20 | 2 | Godot stable script UID |
| scripts/behavior/enemy.gd | tracked | 23307 | 598 | GDScript; signatures and references parsed below |
| scripts/behavior/enemy.gd.uid | tracked | 19 | 2 | Godot stable script UID |
| scripts/behavior/jaguar.gd | tracked | 7977 | 242 | GDScript; signatures and references parsed below |
| scripts/behavior/jaguar.gd.uid | tracked | 20 | 2 | Godot stable script UID |
| scripts/behavior/mother.gd | tracked | 16751 | 411 | GDScript; signatures and references parsed below |
| scripts/behavior/mother.gd.uid | tracked | 19 | 2 | Godot stable script UID |
| scripts/behavior/mother_burst.gd | tracked | 2430 | 78 | GDScript; signatures and references parsed below |
| scripts/behavior/mother_burst.gd.uid | tracked | 20 | 2 | Godot stable script UID |
| scripts/behavior/tegu_approach.gd | tracked | 6400 | 148 | GDScript; signatures and references parsed below |
| scripts/behavior/tegu_approach.gd.uid | tracked | 20 | 2 | Godot stable script UID |
| scripts/core/game_loop.gd | tracked | 15617 | 356 | GDScript; signatures and references parsed below |
| scripts/core/game_loop.gd.uid | tracked | 19 | 2 | Godot stable script UID |
| scripts/core/input_gateway.gd | tracked | 10791 | 282 | GDScript; signatures and references parsed below |
| scripts/core/input_gateway.gd.uid | tracked | 20 | 2 | Godot stable script UID |
| scripts/feedback/feedback_manager.gd | tracked | 5754 | 181 | GDScript; signatures and references parsed below |
| scripts/feedback/feedback_manager.gd.uid | tracked | 20 | 2 | Godot stable script UID |
| scripts/feedback/haptic_composer.gd | tracked | 1075 | 28 | GDScript; signatures and references parsed below |
| scripts/feedback/haptic_composer.gd.uid | tracked | 19 | 2 | Godot stable script UID |
| scripts/feedback/haptic_texture.gd | tracked | 634 | 15 | GDScript; signatures and references parsed below |
| scripts/feedback/haptic_texture.gd.uid | tracked | 20 | 2 | Godot stable script UID |
| scripts/feedback/water_feedback.gd | tracked | 2239 | 70 | GDScript; signatures and references parsed below |
| scripts/feedback/water_feedback.gd.uid | tracked | 19 | 2 | Godot stable script UID |
| scripts/input/dualsense_adapter.gd | tracked | 15788 | 399 | GDScript; signatures and references parsed below |
| scripts/input/dualsense_adapter.gd.uid | tracked | 20 | 2 | Godot stable script UID |
| scripts/input/dualsense_pcm.gd | tracked | 3019 | 97 | GDScript; signatures and references parsed below |
| scripts/input/dualsense_pcm.gd.uid | tracked | 20 | 2 | Godot stable script UID |
| scripts/input/dualsense_triggers.gd | tracked | 4083 | 134 | GDScript; signatures and references parsed below |
| scripts/input/dualsense_triggers.gd.uid | tracked | 20 | 2 | Godot stable script UID |
| scripts/input/pitch_flick.gd | tracked | 2381 | 75 | GDScript; signatures and references parsed below |
| scripts/input/pitch_flick.gd.uid | tracked | 20 | 2 | Godot stable script UID |
| scripts/input/pose_receiver.gd | tracked | 10017 | 256 | GDScript; signatures and references parsed below |
| scripts/input/pose_receiver.gd.uid | tracked | 20 | 2 | Godot stable script UID |
| scripts/level01/camera_rig.gd | tracked | 15240 | 333 | GDScript; signatures and references parsed below |
| scripts/level01/camera_rig.gd.uid | tracked | 20 | 2 | Godot stable script UID |
| scripts/level01/combat_resolver.gd | tracked | 4227 | 126 | GDScript; signatures and references parsed below |
| scripts/level01/combat_resolver.gd.uid | tracked | 19 | 2 | Godot stable script UID |
| scripts/level01/gameplay_zones.gd | tracked | 5645 | 148 | GDScript; signatures and references parsed below |
| scripts/level01/gameplay_zones.gd.uid | tracked | 19 | 2 | Godot stable script UID |
| scripts/level01/jaguar_motion.gd | tracked | 3677 | 112 | GDScript; signatures and references parsed below |
| scripts/level01/jaguar_motion.gd.uid | tracked | 20 | 2 | Godot stable script UID |
| scripts/level01/jaguar_territory_debug.gd | tracked | 3066 | 79 | GDScript; signatures and references parsed below |
| scripts/level01/jaguar_territory_debug.gd.uid | tracked | 20 | 2 | Godot stable script UID |
| scripts/level01/jaguar_territory_map.gd | tracked | 5224 | 134 | GDScript; signatures and references parsed below |
| scripts/level01/jaguar_territory_map.gd.uid | tracked | 20 | 2 | Godot stable script UID |
| scripts/level01/jaguar_territory_test.gd | tracked | 7133 | 182 | GDScript; signatures and references parsed below |
| scripts/level01/jaguar_territory_test.gd.uid | tracked | 20 | 2 | Godot stable script UID |
| scripts/level01/jaguar_territory_zone.gd | tracked | 1567 | 33 | GDScript; signatures and references parsed below |
| scripts/level01/jaguar_territory_zone.gd.uid | tracked | 20 | 2 | Godot stable script UID |
| scripts/level01/level_director.gd | tracked | 7748 | 206 | GDScript; signatures and references parsed below |
| scripts/level01/level_director.gd.uid | tracked | 19 | 2 | Godot stable script UID |
| scripts/level01/noise_emitter.gd | tracked | 1910 | 54 | GDScript; signatures and references parsed below |
| scripts/level01/noise_emitter.gd.uid | tracked | 20 | 2 | Godot stable script UID |
| scripts/level01/perception_component.gd | tracked | 5491 | 152 | GDScript; signatures and references parsed below |
| scripts/level01/perception_component.gd.uid | tracked | 20 | 2 | Godot stable script UID |
| scripts/level01/perception_test.gd | tracked | 6662 | 159 | GDScript; signatures and references parsed below |
| scripts/level01/perception_test.gd.uid | tracked | 20 | 2 | Godot stable script UID |
| scripts/level01/semantic_zone.gd | tracked | 2167 | 55 | GDScript; signatures and references parsed below |
| scripts/level01/semantic_zone.gd.uid | tracked | 20 | 2 | Godot stable script UID |
| scripts/level01/waypoint_debug.gd | tracked | 3732 | 99 | GDScript; signatures and references parsed below |
| scripts/level01/waypoint_debug.gd.uid | tracked | 20 | 2 | Godot stable script UID |
| scripts/level01/waypoint_routes.gd | tracked | 8053 | 179 | GDScript; signatures and references parsed below |
| scripts/level01/waypoint_routes.gd.uid | tracked | 19 | 2 | Godot stable script UID |
| scripts/ui/debug_overlay.gd | tracked | 5279 | 142 | GDScript; signatures and references parsed below |
| scripts/ui/debug_overlay.gd.uid | tracked | 19 | 2 | Godot stable script UID |
| scripts/ui/haptic_lab.gd | tracked | 7800 | 217 | GDScript; signatures and references parsed below |
| scripts/ui/haptic_lab.gd.uid | tracked | 19 | 2 | Godot stable script UID |
| scripts/ui/objective_ui.gd | tracked | 1230 | 34 | GDScript; signatures and references parsed below |
| scripts/ui/objective_ui.gd.uid | tracked | 20 | 2 | Godot stable script UID |
| tests/.gitkeep | tracked | 0 | 0 | configuration/data/tool or placeholder; inspect content |
| tests/camera_test.gd | tracked | 26374 | 507 | GDScript; signatures and references parsed below |
| tests/camera_test.gd.uid | tracked | 20 | 2 | Godot stable script UID |
| tests/combat_test.gd | tracked | 5625 | 144 | GDScript; signatures and references parsed below |
| tests/combat_test.gd.uid | tracked | 20 | 2 | Godot stable script UID |
| tests/core_loop_test.gd | tracked | 14508 | 364 | GDScript; signatures and references parsed below |
| tests/core_loop_test.gd.uid | tracked | 19 | 2 | Godot stable script UID |
| tests/cover_test.gd | tracked | 5657 | 124 | GDScript; signatures and references parsed below |
| tests/cover_test.gd.uid | tracked | 20 | 2 | Godot stable script UID |
| tests/director_test.gd | tracked | 13925 | 307 | GDScript; signatures and references parsed below |
| tests/director_test.gd.uid | tracked | 20 | 2 | Godot stable script UID |
| tests/enemy_heading_test.gd | tracked | 2449 | 66 | GDScript; signatures and references parsed below |
| tests/enemy_heading_test.gd.uid | tracked | 19 | 2 | Godot stable script UID |
| tests/environment_feedback_test.gd | tracked | 4006 | 87 | GDScript; signatures and references parsed below |
| tests/environment_feedback_test.gd.uid | tracked | 20 | 2 | Godot stable script UID |
| tests/feedback_test.gd | tracked | 11764 | 261 | GDScript; signatures and references parsed below |
| tests/feedback_test.gd.uid | tracked | 19 | 2 | Godot stable script UID |
| tests/flick_burst_test.gd | tracked | 14464 | 319 | GDScript; signatures and references parsed below |
| tests/flick_burst_test.gd.uid | tracked | 20 | 2 | Godot stable script UID |
| tests/haptic_audio_test.py | tracked | 3149 | 74 | Python; signatures parsed below |
| tests/haptic_environment_test.py | tracked | 4105 | 98 | Python; signatures parsed below |
| tests/haptic_lab_test.gd | tracked | 2495 | 70 | GDScript; signatures and references parsed below |
| tests/haptic_lab_test.gd.uid | tracked | 19 | 2 | Godot stable script UID |
| tests/haptic_pcm_test.py | tracked | 7836 | 178 | Python; signatures parsed below |
| tests/haptic_samples_test.py | tracked | 8222 | 153 | Python; signatures parsed below |
| tests/haptic_usb_smoke.py | tracked | 4774 | 121 | Python; signatures parsed below |
| tests/input_gateway_test.gd | tracked | 29911 | 591 | GDScript; signatures and references parsed below |
| tests/input_gateway_test.gd.uid | tracked | 19 | 2 | Godot stable script UID |
| tests/jaguar_test.gd | tracked | 11316 | 215 | GDScript; signatures and references parsed below |
| tests/jaguar_test.gd.uid | tracked | 20 | 2 | Godot stable script UID |
| tests/perception_test.gd | tracked | 7195 | 165 | GDScript; signatures and references parsed below |
| tests/perception_test.gd.uid | tracked | 20 | 2 | Godot stable script UID |
| tests/pose_bridge_test.py | tracked | 24835 | 491 | Python; signatures parsed below |
| tests/pose_receiver_test.gd | tracked | 11574 | 261 | GDScript; signatures and references parsed below |
| tests/pose_receiver_test.gd.uid | tracked | 19 | 2 | Godot stable script UID |
| tests/recalibration_test.gd | tracked | 7755 | 166 | GDScript; signatures and references parsed below |
| tests/recalibration_test.gd.uid | tracked | 19 | 2 | Godot stable script UID |
| tests/s00c_boundary_test.gd | tracked | 9614 | 200 | GDScript; signatures and references parsed below |
| tests/s00c_boundary_test.gd.uid | tracked | 20 | 2 | Godot stable script UID |
| tests/tegu_approach_test.gd | tracked | 13537 | 271 | GDScript; signatures and references parsed below |
| tests/tegu_approach_test.gd.uid | tracked | 19 | 2 | Godot stable script UID |
| tests/tegu_encounter_test.gd | tracked | 8957 | 191 | GDScript; signatures and references parsed below |
| tests/tegu_encounter_test.gd.uid | tracked | 20 | 2 | Godot stable script UID |
| tests/tegu_test.gd | tracked | 18508 | 386 | GDScript; signatures and references parsed below |
| tests/tegu_test.gd.uid | tracked | 20 | 2 | Godot stable script UID |
| tests/terrain_test.gd | tracked | 19761 | 432 | GDScript; signatures and references parsed below |
| tests/terrain_test.gd.uid | tracked | 20 | 2 | Godot stable script UID |
| tests/trigger_bridge_test.py | tracked | 5620 | 136 | Python; signatures parsed below |
| tests/waypoints_test.gd | tracked | 5159 | 124 | GDScript; signatures and references parsed below |
| tests/waypoints_test.gd.uid | tracked | 20 | 2 | Godot stable script UID |
| tests/zones_test.gd | tracked | 6076 | 156 | GDScript; signatures and references parsed below |
| tests/zones_test.gd.uid | tracked | 20 | 2 | Godot stable script UID |
| tools/bake_haptic_samples.py | tracked | 8896 | 161 | Python; signatures parsed below |
| tools/decode_haptic_source.gd | tracked | 1879 | 55 | GDScript; signatures and references parsed below |
| tools/decode_haptic_source.gd.uid | tracked | 20 | 2 | Godot stable script UID |
| tools/smoke_windows.ps1 | tracked | 574 | 14 | configuration/data/tool or placeholder; inspect content |