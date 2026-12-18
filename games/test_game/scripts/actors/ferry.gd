extends AnimatableBody2D
## The collision surface stays level while the wings flap. Dwell at
## both docks so a late jumper can still board on the return trip.
@export var travel: Vector2
@export var speed: float = 58.0
@export var dock_time: float = 1.1
@export var flying: bool = false
const SWIM_FRAMES := [21, 22, 21, 23]
@onready var _sprite: Sprite2D = $Sprite
@onready var _origin := position
var _time := 0.0


func _physics_process(delta: float) -> void:
	_time += delta
	var duration := travel.length() / speed
	var half_cycle := duration + dock_time
	var phase := fmod(_time, half_cycle * 2.0)
	var outbound := phase < half_cycle
	var progress := clampf((fmod(phase, half_cycle) - dock_time) / duration, 0, 1)
	position = _origin + travel * (progress if outbound else 1.0 - progress)
	_sprite.flip_h = outbound
	if flying:
		var frame := int(_time * 6) % 2
		_sprite.frame = 24 + frame
		_sprite.position.y = 16 if frame == 0 else 8
	else:
		var pose: int = SWIM_FRAMES[int(_time * 8) % SWIM_FRAMES.size()]
		_sprite.frame = pose
		# Each pose has a different top margin. Keep the shell at deck height.
		_sprite.position.y = 20 if pose == 22 else (16 if pose == 23 else 18)
		queue_redraw()


func _draw() -> void:
	if flying:
		return
	# Draw behind the shell. Alternate the two pairs of paddles, making
	# a small crest on the recovery stroke without moving the collider.
	for leg in 4:
		var angle := _time * TAU * 2.0 + leg * PI
		var reach := roundi(cos(angle) * 3.0)
		var dip := roundi(sin(angle) * 2.0)
		var x := [-14, -6, 8, 16][leg] as int
		draw_rect(Rect2(x - 2, 35, 4, 9 + dip), Color("46425e"))
		draw_rect(Rect2(x + reach - 4, 41 + dip, 8, 5), Color("46425e"))
		draw_rect(Rect2(x + reach - 2, 42 + dip, 4, 2), Color("a6b0ce"))
		if dip < 0:
			draw_rect(Rect2(x + reach - 3, 37, 6, 2), Color("c9f8ff"))
