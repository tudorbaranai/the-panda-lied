extends Sprite2D
## Distant wildlife. The large rideable bats are separate physics bodies.
@export var span := 55.0
@export var period := 6.0
var _time := 0.0
@onready var _home := position


func _process(delta: float) -> void:
	_time += delta
	var angle := TAU * _time / period
	position = _home + Vector2(span * sin(angle), 7.0 * sin(2 * angle))
	flip_h = cos(angle) > 0.0
	frame = 24 + int(_time * 7.0) % 2
