class_name CameraShake
extends Node
## Shakes its parent Camera2D for a moment by jittering the camera offset in
## whole pixels (pixel art stays sharp), fading out over the duration.
## The level adds one under the player's camera.

var _strength: float = 0.0
var _duration: float = 0.0
var _time_left: float = 0.0

@onready var _camera: Camera2D = get_parent() as Camera2D


## strength: the largest jump in pixels; duration: seconds until still again.
func shake(strength: float, duration: float) -> void:
	if duration <= 0.0 or strength <= 0.0:
		return
	_strength = strength
	_duration = duration
	_time_left = duration


func is_shaking() -> bool:
	return _time_left > 0.0


func _process(delta: float) -> void:
	if _time_left <= 0.0:
		return
	_time_left = maxf(_time_left - delta, 0.0)
	var reach := roundi(_strength * _time_left / _duration)
	_camera.offset = Vector2(randi_range(-reach, reach), randi_range(-reach, reach))
