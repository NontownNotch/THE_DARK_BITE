extends Resource
## Original single-stroke recognition, with a shorter bounded window.

@export var minimum_rate := 140.0 # Degrees/second, gravity pitch change.
@export var minimum_gyro := 1.8 # Native units; hardware UNVERIFIED.
@export var minimum_acceleration := 2.5 # Gravity-compensated acceleration, m/s^2.
@export var maximum_settle_acceleration := 1.0
@export var minimum_travel := 18.0
@export var window_seconds := 0.10 # Original 0.18s narrowed to a short impulse.
@export var settle_seconds := 0.18
@export var release_rate := 35.0
@export var cooldown_seconds := 1.0
var _previous := NAN
var _settled := 0.0
var _armed := false
var _cooldown := 0.0
var _direction := 0.0
var _elapsed := 0.0
var _travel := 0.0
var _acceleration_age := INF


func reset() -> void:
	_previous = NAN
	_settled = 0.0
	_armed = false
	_direction = 0.0
	_elapsed = 0.0
	_travel = 0.0
	_acceleration_age = INF
	# Retain cooldown across sensor dropouts and keyboard takeover.


func sample(pitch: float, gyro: Vector3, delta: float, linear_acceleration: Vector3 = Vector3.ZERO) -> int:
	if not is_finite(pitch) or not gyro.is_finite() or not linear_acceleration.is_finite() or not is_finite(delta) or delta <= 0.0 or delta > 0.1:
		reset()
		return 0
	_cooldown = maxf(0.0, _cooldown - delta)
	var acceleration := linear_acceleration.length()
	_acceleration_age += delta
	if acceleration >= minimum_acceleration:
		_acceleration_age = 0.0
	if is_nan(_previous):
		_previous = pitch
		return 0
	var change := wrapf(pitch - _previous, -180.0, 180.0)
	_previous = pitch
	var rate := change / delta
	if absf(rate) <= release_rate and gyro.length() < minimum_gyro * 0.5 and acceleration <= maximum_settle_acceleration:
		_settled += delta
		if _settled >= settle_seconds and _cooldown <= 0.0:
			_armed = true
	else:
		_settled = 0.0
	if not _armed or absf(rate) < minimum_rate or gyro.length() < minimum_gyro:
		_direction = 0.0
		_travel = 0.0
		_elapsed = 0.0
		return 0
	if _direction != signf(rate):
		_direction = signf(rate)
		_travel = 0.0
		_elapsed = 0.0
	_elapsed += delta
	_travel += absf(change)
	if _elapsed > window_seconds:
		_armed = false
		return 0
	if _travel < minimum_travel or _acceleration_age > window_seconds:
		return 0
	_armed = false
	_acceleration_age = INF
	_cooldown = cooldown_seconds
	return int(_direction) # Down=+1 dash; up=-1 quick turn. No rebound required.
