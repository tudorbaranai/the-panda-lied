extends AnimatableBody2D
## The collision surface stays level while the wings flap. Dwell at
## both docks so a late jumper can still board on the return trip.
@export var travel: Vector2
@export var speed: float = 58.0
@export var dock_time: float = 1.1
@export var flying: bool = false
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
	$Sprite.flip_h = outbound
	var frame := int(_time * 6) % 2
	$Sprite.frame = (24 if flying else 21) + frame
	# Align the back with the deck, even when the wings fold.
	$Sprite.position.y = (16 if frame == 0 else 8) if flying else 18
