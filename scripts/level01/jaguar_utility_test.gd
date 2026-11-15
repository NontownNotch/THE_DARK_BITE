extends Node3D
## J02 decision-only fixture; V simulates arrival, never moves/teleports an actor.

@onready var fixture = $Fixture
@onready var director = $TerritoryDirector
var decision_ready := false
var virtual_position := Vector3.ZERO
var route: Array[String] = []
var _target := Label3D.new()


func _ready() -> void:
	while not fixture.ready_for_input:
		await get_tree().physics_frame
	fixture.set_physics_process(false)
	fixture.set_process_unhandled_key_input(false)
	fixture.get_node("UI").hide()
	_target.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_target.no_depth_test = true
	add_child(_target)
	reset_decisions()
	decision_ready = true
	_update_status()


func reset_decisions() -> void:
	virtual_position = fixture.territory.home
	route = ["F"]
	director.setup(fixture.territory, "F")
	director.evaluate(virtual_position)


func simulate_arrival() -> void:
	if director.goal_id.is_empty():
		return
	var id: String = director.goal_id
	virtual_position = fixture.territory.ground(fixture.territory.get_zone(id).travel_anchor)
	route.append(id)
	director.record_visit(id)
	director.advance(0.0, virtual_position, true)


func _physics_process(delta: float) -> void:
	if not decision_ready:
		return
	director.advance(delta, virtual_position)
	_update_status()


func _update_status() -> void:
	var selection: Dictionary = director.selection()
	var lines: PackedStringArray = ["J02 DECISION ONLY | V: virtual arrival (NO actor movement) | R: new run",
		"I: C interest | 0: C blocker | F4: zones",
		"virtual route: " + " → ".join(route), "goal: " + director.goal_id + " / " + selection.action + " / " + selection.reason,
		"ID score | H S I O -P -R -N (weighted terms) | stale / exclusion"]
	for row in director.candidates:
		var parts: Dictionary = row.parts
		var terms: PackedStringArray = []
		for key in ["habitat", "staleness", "interest", "observation", "path_cost", "recent", "nest"]:
			terms.append("%.2f" % parts.get(key, 0.0))
		lines.append("%s  %.3f | %s | %.2f / %s" % [row.id, row.score, " ".join(terms), row.inputs.staleness, row.reason])
	$UtilityUI/Panel/Status.text = "\n".join(lines)
	_target.text = selection.action + ": " + director.goal_id
	_target.global_position = selection.position + Vector3.UP * fixture.debug.label_height


func _unhandled_key_input(event: InputEvent) -> void:
	if not decision_ready or not event is InputEventKey or not event.pressed or event.echo:
		return
	match event.keycode:
		KEY_V:
			simulate_arrival()
		KEY_R:
			reset_decisions()
		KEY_I:
			director.memory.add_interest("C", 1.0)
			director.evaluate(virtual_position)
		KEY_0:
			await fixture._toggle_wall()
			fixture.territory.validate()
			fixture.debug.refresh(fixture.territory)
			director.evaluate(virtual_position)
		_:
			return
	_update_status()
	get_viewport().set_input_as_handled()
