extends RefCounted
## A fresh graph per actor; mutable runtime values live only in parameters/.
var seeks: Dictionary = {}
var errors: PackedStringArray = []
var _set: AnimalAnimationSet
var _settings: AnimalAnimationSettings

func clip(alias: String, prefix: String) -> AnimationNodeBlendTree:
	var branch := AnimationNodeBlendTree.new()
	var animation := AnimationNodeAnimation.new()
	animation.animation = StringName(alias)
	branch.add_node(&"Clip", animation)
	branch.add_node(&"Seek", AnimationNodeTimeSeek.new())
	branch.connect_node(&"Seek", 0, &"Clip")
	branch.connect_node(&"output", 0, &"Seek")
	seeks[prefix + "/Seek/seek_request"] = alias
	if not _set.clips.has(StringName(alias)):
		errors.append("missing alias " + alias)
	return branch

func connect_states(machine: AnimationNodeStateMachine, names: Array, blend_s: float) -> void:
	for from: String in names:
		for to: String in names:
			if from == to:
				continue
			var edge := AnimationNodeStateMachineTransition.new()
			edge.xfade_time = blend_s
			if to == "Starting":
				edge.xfade_time = _settings.start_blend_s
			elif to == "Stop":
				edge.xfade_time = _settings.stop_blend_s
			elif to in ["TurnL", "TurnR", "ArcL", "ArcR"]:
				edge.xfade_time = _settings.turn_blend_s
			elif to in ["Wade", "SurfaceSwim", "Dive", "Dead", "BankTransition"]:
				edge.xfade_time = {"Wade": _settings.wade_blend_s, "SurfaceSwim": _settings.swim_blend_s, "Dive": _settings.dive_blend_s, "Dead": _settings.death_blend_s, "BankTransition": _settings.bank_blend_s}[to]
			machine.add_transition(from, to, edge)

func build(set_resource: AnimalAnimationSet, settings: AnimalAnimationSettings, skeleton: Skeleton3D, model: Node3D, player: AnimationPlayer, rig: AnimalRigMap = null, adaptive_turn := false) -> AnimationNodeBlendTree:
	_set = set_resource
	_settings = settings
	var root := AnimationNodeBlendTree.new()
	var base := AnimationNodeStateMachine.new()
	var ground := AnimationNodeStateMachine.new()
	var native := set_resource.gait_metadata.has("native_clips")
	var ground_clips := [["Idle", "idle_breathe"], ["Starting", "start"], ["Stop", "stop"]]
	var ground_states := ["Idle", "Starting", "Move", "Stop", "Low"]
	if not adaptive_turn:
		ground_clips.append_array([["TurnL", "turn_L"], ["TurnR", "turn_R"]])
		ground_states.append_array(["TurnL", "TurnR"])
	for pair in ground_clips:
		ground.add_node(pair[0], clip(pair[1], "parameters/Base/Ground/" + pair[0]))
	var move := AnimationNodeBlendSpace1D.new()
	move.min_space = -1.0
	move.max_space = 2.0
	for index in range(4):
		var alias: String = ["reverse", "low_walk", "high_walk", "burst"][index]
		move.add_blend_point(clip(alias, "parameters/Base/Ground/Move/" + alias), float(index - 1), -1, StringName(alias))
	ground.add_node(&"Move", move)
	var low := AnimationNodeStateMachine.new()
	low.add_node(&"Idle", clip("crawl", "parameters/Base/Ground/Low/Idle"))
	low.add_node(&"Move", clip("crawl", "parameters/Base/Ground/Low/Move"))
	connect_states(low, ["Idle", "Move"], settings.gait_blend_s)
	ground.add_node(&"Low", low)
	if native and set_resource.clips.has(&"turn_walk_L") and set_resource.clips.has(&"turn_walk_R"):
		for pair in [["ArcL", "turn_walk_L"], ["ArcR", "turn_walk_R"]]:
			ground.add_node(pair[0], clip(pair[1], "parameters/Base/Ground/" + pair[0]))
			ground_states.append(pair[0])
	connect_states(ground, ground_states, settings.gait_blend_s)
	base.add_node(&"Ground", ground)
	var base_names := ["Ground"]
	for pair in [["Wade", "wade" if native else "low_walk"], ["Airborne", "idle_breathe" if native else "float_idle"], ["Dead", "death"]]:
		base.add_node(pair[0], clip(pair[1], "parameters/Base/" + pair[0]))
		base_names.append(pair[0])
	for branch: String in ["Dive", "BankTransition"]:
		var machine := AnimationNodeStateMachine.new()
		var mapping := {"Enter": "dive_enter", "Loop": "dive_loop", "Surface": "surface"} if branch == "Dive" else {"Enter": "bank_enter", "Exit": "bank_exit"}
		for state: String in mapping:
			machine.add_node(StringName(state), clip(mapping[state], "parameters/Base/" + branch + "/" + state))
		connect_states(machine, mapping.keys(), settings.dive_blend_s if branch == "Dive" else settings.bank_blend_s)
		base.add_node(StringName(branch), machine)
		base_names.append(branch)
	var swim := AnimationNodeBlendTree.new()
	var speed := AnimationNodeBlendSpace1D.new()
	var speed_aliases := ["float_idle", "swim_fast"] if native else ["float_idle", "swim_slow", "swim_fast"]
	for alias: String in speed_aliases:
		var point := float(speed_aliases.find(alias)) / (speed_aliases.size() - 1)
		speed.add_blend_point(clip(alias, "parameters/Base/SurfaceSwim/Speed/" + alias), point, -1, StringName(alias))
	var turn := AnimationNodeBlendSpace1D.new()
	turn.min_space = -1.0
	for alias: String in ["swim_turn_L", "swim_slow", "swim_turn_R"]:
		var index: int = ["swim_turn_L", "swim_slow", "swim_turn_R"].find(alias)
		turn.add_blend_point(clip(alias, "parameters/Base/SurfaceSwim/Turn/" + alias), index - 1.0, -1, StringName(alias))
	swim.add_node(&"Speed", speed)
	swim.add_node(&"Turn", turn)
	swim.add_node(&"TurnWeight", AnimationNodeBlend2.new())
	swim.connect_node(&"TurnWeight", 0, &"Speed")
	swim.connect_node(&"TurnWeight", 1, &"Turn")
	swim.connect_node(&"output", 0, &"TurnWeight")
	base.add_node(&"SurfaceSwim", swim)
	base_names.append("SurfaceSwim")
	connect_states(base, base_names, settings.wade_blend_s)
	root.add_node(&"Base", base)
	var locomotion := &"Base"
	if adaptive_turn:
		var pivot := AnimationNodeBlendSpace1D.new()
		pivot.min_space = -1.0
		pivot.add_blend_point(clip("turn_L", "parameters/GroundTurnPose/turn_L"), -1.0, -1, &"turn_L")
		pivot.add_blend_point(clip("turn_R", "parameters/GroundTurnPose/turn_R"), 1.0, -1, &"turn_R")
		root.add_node(&"GroundTurnPose", pivot)
		root.add_node(&"GroundTurn", AnimationNodeBlend2.new())
		root.connect_node(&"GroundTurn", 0, locomotion)
		root.connect_node(&"GroundTurn", 1, &"GroundTurnPose")
		locomotion = &"GroundTurn"
	var actions := AnimationNodeStateMachine.new()
	var action_names: Array = []
	for alias in set_resource.clips:
		actions.add_node(alias, clip(str(alias), "parameters/Actions/" + str(alias)))
		action_names.append(str(alias))
	connect_states(actions, action_names, settings.action_blend_s)
	root.add_node(&"Actions", actions)
	root.add_node(&"Action", AnimationNodeBlend2.new())
	root.connect_node(&"Action", 0, locomotion)
	root.connect_node(&"Action", 1, &"Actions")
	var previous := &"Action"
	var masks := {"Hurt": ["chest", "neck_01", "scapula.L"], "HurtRight": ["chest", "neck_01", "scapula.R"], "Look": ["neck_01"], "Jaw": ["jaw"]}
	if native and set_resource.clips.has(&"bite"):
		# Retain the base of the neck so a bite cannot undo the swimming lift.
		masks["EncounterBite"] = ["chest", "neck_02", "neck_03", "head", "jaw"]
		masks["EncounterLandBite"] = []
		if set_resource.clips.has(&"swim_bite"):
			masks["EncounterSwimBite"] = masks["EncounterBite"] + ["scapula.L", "scapula.R",
				"upperarm.L", "upperarm.R", "forearm.L", "forearm.R", "hand.L", "hand.R"]
	var local_poses = preload("res://scripts/animal/local_pose_graph.gd").new()
	var look_pose := local_poses.build(player, skeleton, model, settings, rig)
	for layer: String in masks:
		var blend := AnimationNodeBlend2.new()
		blend.filter_enabled = not masks[layer].is_empty()
		for bone: String in masks[layer]:
			bone = str(rig.bones.get(StringName(bone), StringName(bone))) if rig != null else bone
			if skeleton.find_bone(bone) < 0:
				errors.append("missing mask bone " + layer + ":" + bone)
			blend.set_filter_path(NodePath(str(model.get_path_to(skeleton)) + ":" + bone), true)
		var pose: AnimationNode
		if layer == "Look":
			pose = look_pose
		elif layer == "Jaw":
			var jaw := AnimationNodeAnimation.new()
			jaw.animation = &"P06Local/Jaw"
			pose = jaw
		elif layer in ["EncounterBite", "EncounterLandBite"]:
			pose = clip("bite", "parameters/" + layer + "Pose")
		elif layer == "EncounterSwimBite":
			pose = clip("swim_bite", "parameters/EncounterSwimBitePose")
		else:
			pose = clip("hurt_L" if layer == "Hurt" else "hurt_R", "parameters/" + layer + "Pose")
		root.add_node(StringName(layer + "Pose"), pose)
		root.add_node(StringName(layer), blend)
		root.connect_node(StringName(layer), 0, previous)
		root.connect_node(StringName(layer), 1, StringName(layer + "Pose"))
		previous = StringName(layer)
	root.connect_node(&"output", 0, previous)
	return root
