extends Node2D
## Six pixels between sparks, independent of speed. Old stars stay in world space.
const TINT := [Color("ffbb3c"), Color("65e9ef"), Color("ff87ac")]
const SPACING := 6.0
const LIFE := 0.38
var _stars: Array[Vector2] = []
var _ages: Array[float] = []
var _serial := 0
var _distance := 0.0
@onready var _player: Player = get_parent()
@onready var _last := _player.global_position


func _ready() -> void:
	top_level = true
	global_position = Vector2.ZERO


func _physics_process(delta: float) -> void:
	for i in range(_ages.size() - 1, -1, -1):
		_ages[i] += delta
		if _ages[i] >= LIFE:
			_stars.remove_at(i)
			_ages.remove_at(i)
	var step := _player.global_position - _last
	_last = _player.global_position
	if _player.is_dead or _player.velocity.length_squared() < 4.0 or step.length() > 14.0:
		_distance = 0.0
	else:
		_distance += step.length()
		while _distance >= SPACING:
			_distance -= SPACING
			var behind := -step.normalized() * (7.0 + _distance)
			var spread := Vector2(-step.y, step.x).normalized() * sin(_serial * 2.4) * 4.0
			_stars.append(_last + Vector2.UP * 8 + behind + spread)
			_ages.append(0.0)
			_serial += 1
	queue_redraw()


func _draw() -> void:
	for i in _stars.size():
		var id := _serial - _stars.size() + i
		var t := _ages[i] / LIFE
		var p := (_stars[i] + Vector2(sin(id * 1.7) * t * 3, -9 * t * t)).round()
		var tint: Color = TINT[id % TINT.size()]
		var r := roundi(sin(PI * pow(t, 0.66)) * (2 if id % 3 else 3))
		if r > 0:
			draw_rect(Rect2(p - Vector2(r, 0), Vector2(2 * r + 1, 1)), tint)
			draw_rect(Rect2(p - Vector2(0, r), Vector2(1, 2 * r + 1)), tint)
		draw_rect(Rect2(p, Vector2.ONE), Color.WHITE if r else tint)
