extends Node
## Round-local life. The same contact gate serves debug and live attackers.

signal failed(animal: Node3D, display_name: String)

const Resolver = preload("res://scripts/level01/combat_resolver.gd")

@export var mother_max_hp: int = 9
@export var juvenile_group_max_hp: int = 3
@export var jaguar_damage: int = 3
@export var tegu_damage: int = 1

var healing_blocked := false
var active: bool:
	get:
		return not _failed

var _failed := false
var _mother: Node3D
var _mother_health: Health
var _juvenile_group_health: Health
var _receivers: Dictionary[Node3D, Receiver] = {}
var _attackers: Dictionary = {}
var _last_attack: Dictionary[int, int] = {}


class Health extends RefCounted:
	var display_name: String
	var max_hp: int
	var hp: int

	func _init(label: String, capacity: int) -> void:
		display_name = label
		max_hp = maxi(1, capacity)
		hp = max_hp

	func health_text() -> String:
		return "%s %d/%d" % [display_name, hp, max_hp]


class Receiver extends Node3D:
	var active_in_level: bool:
		get:
			return life.active and not get_parent().is_queued_for_deletion()
	var life
	var health: Health

	func receive_attack(data: Dictionary) -> bool:
		return life._receive(self, data)


func bind(mother: Node3D, juveniles: Array[Node3D]) -> void:
	_mother = mother
	_mother_health = Health.new("母鳄", mother_max_hp)
	_juvenile_group_health = Health.new("幼体群", juvenile_group_max_hp)
	_add_receiver(mother, _mother_health)
	for juvenile in juveniles:
		_add_receiver(juvenile, _juvenile_group_health)


func receiver_for(animal: Node3D) -> Receiver:
	return _receivers.get(animal)


func register_attacker(actor: Node3D, resolver: Resolver, species: StringName) -> bool:
	if not active or actor == null or resolver == null or species not in [&"jaguar", &"tegu"]:
		return false
	var id := actor.get_instance_id()
	if _attackers.has(id):
		return false
	_attackers[id] = {"resolver": weakref(resolver), "species": species}
	actor.tree_exiting.connect(func():
		_attackers.erase(id), CONNECT_ONE_SHOT)
	return true


func heal(animal: Node3D, amount: int) -> bool:
	var receiver := receiver_for(animal)
	if not active or healing_blocked or receiver == null or amount <= 0:
		return false
	var health := receiver.health
	if health.hp == health.max_hp:
		return false
	health.hp += mini(amount, health.max_hp - health.hp)
	return true


func restore_for_reunion() -> bool:
	if not active or healing_blocked:
		return false
	_mother_health.hp = _mother_health.max_hp
	_juvenile_group_health.hp = _juvenile_group_health.max_hp
	return true


func health_text() -> String:
	return "%s · %s" % [_mother_health.health_text(), juvenile_group_health_text()]


func juvenile_group_health_text() -> String:
	return _juvenile_group_health.health_text()


func juvenile_group_health() -> Health:
	return _juvenile_group_health


func _add_receiver(animal: Node3D, health: Health) -> void:
	var receiver := Receiver.new()
	receiver.name = "GuardLifeReceiver"
	receiver.life = self
	receiver.health = health
	animal.add_child(receiver)
	_receivers[animal] = receiver


func _receive(receiver: Receiver, data: Dictionary, commit_target: Node3D = null) -> bool:
	if not receiver.active_in_level:
		return false
	var attacker_id := int(data.get("attacker_id", -1))
	var attack_id := int(data.get("attack_id", -1))
	var source: Dictionary = _attackers.get(attacker_id, {})
	if source.is_empty() or attack_id <= _last_attack.get(attacker_id, -1):
		return false
	var actor := instance_from_id(attacker_id) as Node3D
	var resolver := source.resolver.get_ref() as Resolver
	if resolver == null or not resolver.is_committing_contact(commit_target if commit_target != null else receiver, actor, data):
		return false
	var animal := receiver.get_parent() as Node3D
	if source.species == &"tegu" and animal == _mother:
		return false
	_last_attack[attacker_id] = attack_id
	var damage := jaguar_damage if source.species == &"jaguar" else tegu_damage
	var health := receiver.health
	health.hp = clampi(health.hp - maxi(0, damage), 0, health.max_hp)
	if health.hp == 0:
		_failed = true
		failed.emit(animal, health.display_name)
	return true
