class_name EnemyWalker
extends CharacterBody2D
## Walks back and forth, turning at walls and ledges. Dies when stomped; hurts the player otherwise.

@export var speed: float = 30.0
@export var gravity: float = 900.0
## -1 starts walking left, 1 starts walking right.
@export_enum("Left:-1", "Right:1") var start_direction: int = -1

var _direction: float = -1.0
var _is_squashed: bool = false

@onready var _sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var _ledge_check: RayCast2D = $LedgeCheck
@onready var _hit_area: Area2D = $HitArea


func _ready() -> void:
	_direction = float(start_direction)
	_hit_area.body_entered.connect(_on_hit_area_body_entered)


func _physics_process(delta: float) -> void:
	if _is_squashed:
		return
	if not is_on_floor():
		velocity.y += gravity * delta
	velocity.x = _direction * speed
	_ledge_check.position.x = absf(_ledge_check.position.x) * _direction
	move_and_slide()

	if is_on_wall() or (is_on_floor() and not _ledge_check.is_colliding()):
		_direction = -_direction
	_sprite.flip_h = _direction > 0.0


func _on_hit_area_body_entered(body: Node2D) -> void:
	if _is_squashed or not body is Player:
		return
	var player := body as Player
	if player.is_dead:
		return
	var is_stomp := player.velocity.y > 0.0 and player.global_position.y < global_position.y - 4.0
	if is_stomp:
		player.bounce()
		_squash()
	else:
		player.die()


func _squash() -> void:
	_is_squashed = true
	_hit_area.set_deferred("monitoring", false)
	collision_layer = 0
	var tween := create_tween()
	tween.tween_property(_sprite, "scale", Vector2(1.3, 0.3), 0.08)
	tween.tween_property(_sprite, "modulate:a", 0.0, 0.25)
	tween.tween_callback(queue_free)
