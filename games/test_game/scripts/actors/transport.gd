extends AnimatableBody2D
## Two stops with time to board at either end. The deck never follows sprite motion.
@export var travel := Vector2(126, 0)
@export_range(1, 200) var speed: float = 58.0
@export_range(0, 5) var dock_time: float = 1.1
@onready var _origin := position
@onready var _sprite: Sprite2D = $Sprite
var _time := 0.0


func _physics_process(delta: float) -> void:
	_time += delta
	var duration := travel.length() / speed
	if is_zero_approx(duration):
		return
	var half_cycle := duration + dock_time
	var phase := fmod(_time, half_cycle * 2.0)
	var outbound := phase < half_cycle
	var progress := clampf((fmod(phase, half_cycle) - dock_time) / duration, 0, 1)
	position = _origin + travel * (progress if outbound else 1.0 - progress)
	_sprite.flip_h = outbound
