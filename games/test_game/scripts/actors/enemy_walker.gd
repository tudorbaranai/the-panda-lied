class_name EnemyWalker
extends CharacterBody2D
## Walks back and forth, turning at walls (and ledges, unless turned off).
## Landing on its head squashes it; touching its body kills the player.

@export var spiked: bool = false
@export var speed: float = 30.0
@export var gravity: float = 900.0
## -1 starts walking left, 1 starts walking right.
@export_enum("Left:-1", "Right:1") var start_direction: int = -1
## Untick to let this enemy walk off ledges and fall.
@export var turns_at_ledges: bool = true
## Player falling faster than this (px/s, negative = still rising slowly) can stomp.
@export var stomp_min_fall_speed: float = -30.0
## The player's feet must be at least this many px above this enemy's feet to stomp.
@export var stomp_height: float = 6.0

var _direction: float = -1.0
var _is_squashed: bool = false

@onready var _sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var _ledge_check: RayCast2D = $LedgeCheck
@onready var _stomp_area: Area2D = $StompArea
@onready var _hurt_area: Area2D = $HurtArea


func _ready() -> void:
	_direction = float(start_direction)
	_point_ledge_check()


func _physics_process(delta: float) -> void:
	if _is_squashed:
		return
	if not is_on_floor():
		velocity.y += gravity * delta
	velocity.x = _direction * speed
	move_and_slide()

	if is_on_wall() or (turns_at_ledges and is_on_floor() and not _ledge_check.is_colliding()):
		_direction = -_direction
		_point_ledge_check()
	_sprite.flip_h = _direction > 0.0

	_check_player_contact()


## Moves the ledge ray to the side the enemy now walks towards and re-casts it at once,
## so the next check does not read the old side's result and turn back.
func _point_ledge_check() -> void:
	_ledge_check.position.x = absf(_ledge_check.position.x) * _direction
	_ledge_check.force_raycast_update()


## Checked every physics frame (not only on first touch). The stomp zone wins over the
## hurt zone, so landing on the head counts even if the body is touched in the same frame.
func _check_player_contact() -> void:
	for body in _stomp_area.get_overlapping_bodies():
		var player := body as Player
		if player == null or player.is_dead:
			continue
		if spiked:
			player.die()
			return
		# Area overlap arrives after movement. At max fall speed the feet
		# can cross the whole six-pixel margin in one physics step.
		var step := player.get_position_delta()
		var previous_feet := player.global_position.y - maxf(step.y, 0.0)
		var feet_above_head := previous_feet <= global_position.y - stomp_height
		if feet_above_head and player.velocity.y >= stomp_min_fall_speed:
			player.bounce(self)
			_squash()
			return
	for body in _hurt_area.get_overlapping_bodies():
		var player := body as Player
		if player and not player.is_dead:
			player.die()
			return


func _squash() -> void:
	_is_squashed = true
	_stomp_area.set_deferred("monitoring", false)
	_hurt_area.set_deferred("monitoring", false)
	collision_layer = 0
	var tween := create_tween()
	tween.tween_property(_sprite, "scale", Vector2(1.3, 0.3), 0.08)
	tween.tween_property(_sprite, "modulate:a", 0.0, 0.25)
	tween.tween_callback(queue_free)
