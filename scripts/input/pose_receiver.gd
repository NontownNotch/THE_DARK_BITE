extends Node
## Standalone UDP v1 observation only; no game state or hardware dependencies.

signal pose_changed(side: int, tracking_lost: bool, quality: float)

@export var port: int = 5055
# 20ms scheduling margin for the 350ms acceptance deadline at >=50 FPS.
@export_range(0.05, 0.35, 0.01) var timeout_seconds: float = 0.33
@export_range(0.0, 1.0, 0.01) var minimum_quality: float = 0.6

var side: int = 0
var tracking_lost: bool = true
var quality: float = 0.0
var seq: int = -1
var bind_error: Error = OK
var _udp := PacketPeerUDP.new()
var _last_packet_ms: int = -1
var _last_valid_ms: int = -1


func _ready() -> void:
	bind_error = _udp.bind(port, "127.0.0.1")
	if bind_error != OK:
		push_error("Pose UDP bind failed on 127.0.0.1:%d: %s" % [port, error_string(bind_error)])
		set_process(false)


func _process(_delta: float) -> void:
	# Bound per-frame work, including malformed local datagrams.
	for _index in range(mini(_udp.get_available_packet_count(), 64)):
		var bytes := _udp.get_packet()
		if _udp.get_packet_ip() != "127.0.0.1" or bytes.size() > 1024:
			continue
		var json := JSON.new()
		if json.parse(bytes.get_string_from_utf8()) == OK:
			_accept(json.data, Time.get_ticks_msec())
	_check_timeout(Time.get_ticks_msec())


func _accept(data: Variant, now: int) -> void:
	if not data is Dictionary:
		return
	for field in ["v", "seq", "side", "quality"]:
		if not data.has(field) or not _number(data[field]):
			return
	if data.v != 1 or not data.get("valid") is bool:
		return
	if data.seq < 0 or data.seq > 9007199254740991 or floor(data.seq) != data.seq:
		return
	if abs(data.side) > 1 or floor(data.side) != data.side or data.quality < 0.0 or data.quality > 1.0:
		return
	# A new sequence baseline is accepted only after a full quiet timeout.
	if _last_packet_ms >= 0 and now - _last_packet_ms < timeout_seconds * 1000 and data.seq <= seq:
		return
	seq = int(data.seq)
	_last_packet_ms = now
	if not data.valid or data.quality < minimum_quality:
		_publish(0, true, 0.0)
		return
	_last_valid_ms = now
	_publish(int(data.side), false, float(data.quality))


func _number(value: Variant) -> bool:
	return (value is int or value is float) and is_finite(float(value))


func _check_timeout(now: int) -> void:
	if _last_valid_ms < 0 or now - _last_valid_ms >= timeout_seconds * 1000:
		_publish(0, true, 0.0)


func _publish(next_side: int, lost: bool, next_quality: float) -> void:
	var changed := side != next_side or tracking_lost != lost or quality != next_quality
	side = next_side
	tracking_lost = lost
	quality = next_quality
	if changed:
		pose_changed.emit(side, tracking_lost, quality)


func _exit_tree() -> void:
	_udp.close()
