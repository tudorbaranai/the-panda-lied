class_name Player
extends CharacterBody2D
## Platformer player: run, jump with coyote time, jump buffering and variable height.

signal died
## Emitted when the player lands on an enemy and bounces off it.
signal stomped(walker: EnemyWalker)
signal landed(contact: KinematicCollision2D)
## Emitted when a jump starts (not for stomp bounces).
signal jumped

@export_group("Running")
@export var run_speed: float = 120.0
@export var acceleration: float = 900.0
@export var friction: float = 1200.0

@export_group("Jumping")
@export var jump_velocity: float = -340.0
@export var gravity: float = 900.0
## Extra gravity while falling, for a snappier arc.
@export var fall_gravity_multiplier: float = 1.6
## Upward speed kept when jump is released early (lower = shorter tap jumps).
@export var jump_cut_multiplier: float = 0.45
@export var max_fall_speed: float = 400.0
## Seconds after walking off a ledge during which a jump still works.
@export var coyote_time: float = 0.1
## Seconds a jump press is remembered before landing.
@export var jump_buffer_time: float = 0.12
@export var stomp_bounce_velocity: float = -240.0

# Touch edges are latched until the physics tick. Keeping these separate
# from Input prevents a touch release from canceling a held keyboard key.
var touch_direction := 0
var _touch_held := false
var _touch_pressed := false
var _touch_released := false
var _touch_buffer := false
var _sinking := false
var _sink_time := 0.0
var is_dead: bool = false

var _coyote_timer: float = 0.0
var _jump_buffer_timer: float = 0.0
var _controls_enabled: bool = true
## True after freeze(): the level is over, so nothing can kill the player.
var _frozen: bool = false

@onready var _sprite: AnimatedSprite2D = $AnimatedSprite2D


func touch_jump(held: bool) -> void:
	if held and not _touch_held:
		_touch_pressed = true
	if _touch_held and not held:
		_touch_released = true
	_touch_held = held


func clear_touch() -> void:
	touch_direction = 0
	cancel_touch_jump()


func cancel_touch_jump() -> void:
	_touch_held = false
	_touch_pressed = false
	_touch_released = false
	if _touch_buffer:
		_jump_buffer_timer = 0.0
		_touch_buffer = false


func _physics_process(delta: float) -> void:
	if _sinking:
		_sink_time += delta
		velocity = Vector2(44.0 * cos(_sink_time * 15.0), 34.0 + 65.0 * _sink_time)
		_sprite.flip_h = velocity.x > 0
		_sprite.rotation = 0.25 * sin(_sink_time * 15.0)
		_sprite.modulate.a = clampf(1.3 - _sink_time * 1.8, 0.0, 1.0)
		move_and_slide()
		return
	var on_floor := is_on_floor()
	_coyote_timer = coyote_time if on_floor else maxf(_coyote_timer - delta, 0.0)
	_jump_buffer_timer = maxf(_jump_buffer_timer - delta, 0.0)

	var keyboard_press := Input.is_action_just_pressed("jump")
	if _controls_enabled and (keyboard_press or _touch_pressed):
		_jump_buffer_timer = jump_buffer_time
		_touch_buffer = not keyboard_press

	if not on_floor:
		var applied_gravity := gravity * (fall_gravity_multiplier if velocity.y > 0.0 else 1.0)
		velocity.y = minf(velocity.y + applied_gravity * delta, max_fall_speed)

	# Controls off (frozen at the flag, or dead): a jump buffered just before can't fire.
	if _controls_enabled and _jump_buffer_timer > 0.0 and _coyote_timer > 0.0:
		velocity.y = jump_velocity
		_jump_buffer_timer = 0.0
		_coyote_timer = 0.0
		jumped.emit()

	var released := Input.is_action_just_released("jump") and not _touch_held
	if _touch_released and not _touch_held and not Input.is_action_pressed("jump"):
		released = true
	_touch_pressed = false
	_touch_released = false
	if _controls_enabled and released and velocity.y < 0.0:
		velocity.y *= jump_cut_multiplier

	var direction := Input.get_axis("move_left", "move_right") if _controls_enabled else 0.0
	if _controls_enabled and touch_direction != 0:
		direction = clampf(direction + touch_direction, -1.0, 1.0)
	if direction != 0.0:
		velocity.x = move_toward(velocity.x, direction * run_speed, acceleration * delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, friction * delta)

	move_and_slide()
	# Floor recovery leaves a fraction of a pixel between feet and tiles.
	# Let the camera round both together without changing the collision body.
	_sprite.offset.y = 0.0
	if is_on_floor() and get_platform_velocity().is_zero_approx():
		var gap := roundf(global_position.y) - global_position.y
		if absf(gap) <= safe_margin:
			_sprite.offset.y = gap
	if not on_floor and is_on_floor() and _controls_enabled:
		for index in get_slide_collision_count():
			var contact := get_slide_collision(index)
			if contact.get_normal().dot(Vector2.UP) > 0.7:
				landed.emit(contact)
				break
	_update_animation(direction)


## Called by an enemy when the player lands on it.
func bounce(walker: EnemyWalker) -> void:
	velocity.y = stomp_bounce_velocity
	stomped.emit(walker)


func drown() -> void:
	if is_dead or _frozen:
		return
	_sinking = true
	_sprite.play("walk", 2.0)
	die()


func die() -> void:
	if is_dead or _frozen:
		return
	is_dead = true
	_controls_enabled = false
	velocity = Vector2.ZERO if _sinking else Vector2(0.0, jump_velocity * 0.8)
	collision_mask = 0
	_sprite.modulate = Color(0.65, 0.9, 1.0) if _sinking else Color(1.0, 0.45, 0.45)
	died.emit()


## Stops player input and makes the player safe, e.g. when the level is complete.
func freeze() -> void:
	_frozen = true
	_controls_enabled = false


func _update_animation(direction: float) -> void:
	# The Kenney character art faces left, so flip it when moving right.
	if direction != 0.0:
		_sprite.flip_h = direction > 0.0
	if not is_on_floor():
		_sprite.play("jump")
	elif absf(velocity.x) > 5.0:
		_sprite.play("walk")
	else:
		_sprite.play("idle")


## Paired idle and walking frames in the first row of the Kenney sheet.
func wear(suit: int) -> void:
	var frames := _sprite.sprite_frames.duplicate() as SpriteFrames
	for anim in frames.get_animation_names():
		for index in frames.get_frame_count(anim):
			var frame := frames.get_frame_texture(anim, index).duplicate() as AtlasTexture
			frame.region.position.x = fmod(frame.region.position.x, 48.0) + suit * 48
			frames.set_frame(anim, index, frame)
	_sprite.sprite_frames = frames


func enable_trail() -> void:
	if not has_node("StarTrail"):
		var trail := preload("res://scripts/actors/star_trail.gd").new()
		trail.name = "StarTrail"
		add_child(trail)


## A heel-toe shuffle and freeze. Animate only the sprite so the
## player's hitbox, airborne velocity and footing survive the conversation.
func dance() -> void:
	var origin := _sprite.position
	var facing := _sprite.flip_h
	var pose := _sprite.animation
	var beat := create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	for side in [-1, 1, -1, 1]:
		beat.tween_callback(_dance_step.bind(side))
		beat.tween_property(_sprite, "rotation", side * 0.26, 0.10)
		beat.parallel().tween_property(_sprite, "position", origin + Vector2(5 * side, -6), 0.10).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		beat.tween_property(_sprite, "position", origin + Vector2(3 * side, 1), 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		beat.parallel().tween_property(_sprite, "rotation", -side * 0.15, 0.12)
	beat.tween_property(_sprite, "position", origin, 0.12)
	beat.parallel().tween_property(_sprite, "rotation", 0.0, 0.12)
	await beat.finished
	_sprite.flip_h = facing
	_sprite.play(pose)


func _dance_step(side: int) -> void:
	_sprite.flip_h = side > 0
	_sprite.play("walk")
	_sprite.frame = 1 if side > 0 else 0
	var note := Label.new()
	note.theme = preload("res://assets/themes/ui_theme.tres")
	note.theme_type_variation = &"HudLabel"
	note.text = "♪"
	note.position = Vector2(side * 12 - 4, -22)
	note.z_index = 3
	add_child(note)
	var rise := note.create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	rise.tween_property(note, "position", note.position + Vector2(8 * side, -18), 0.4)
	rise.parallel().tween_property(note, "modulate:a", 0.0, 0.18).set_delay(0.22)
	rise.tween_callback(note.queue_free)
	SoundEffects.play(&"MenuMove")
