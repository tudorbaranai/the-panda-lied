extends TrailGuide
## The actor origin is at the feet. The route points are in level coordinates.
# IDs are also used in saved runs and scene instances.
enum Offer { NONE = 0, STARS = 1, FERRY = 2, DEBT = 3, SWIMMING = 4 }
const Burst := preload("res://scripts/actors/panda_burst.gd")
@export var offer := Offer.NONE
@export_multiline var advice_without_fare: String
@export_group("Swimming lesson")
@export var landing: Vector2
@export var shore: Vector2
@export var water: Vector2
var _busy := false


func price() -> int:
	if offer == Offer.NONE:
		return 0
	return 2 if offer == Offer.STARS else 5


func greeting(account: Dictionary) -> String:
	if offer == Offer.DEBT and Offer.FERRY not in account.panda_deals and not advice_without_fare.is_empty():
		return advice_without_fare
	return advice


func can_talk_to(point: Vector2) -> bool:
	# A continuous area around the branch and down to the path, including clouds.
	var p := point - global_position
	return not _busy and visible and absf(p.x) <= 52 and p.y >= -54 and p.y <= talk_offset.y + 24


func retire() -> void:
	_busy = true
	if offer != Offer.STARS:
		hide()


## The level stays paused while the player steals the act.
func outdanced(player: Player) -> void:
	_busy = true
	await player.dance()
	$Callout.text = "That's my line!"
	var bubble := StyleBoxFlat.new()
	bubble.bg_color = Color("37344e")
	bubble.content_margin_left = 5
	bubble.content_margin_right = 5
	$Callout.add_theme_stylebox_override("normal", bubble)
	$Callout.position = Vector2(-$Callout.get_combined_minimum_size().x / 2, -40).round()
	$Callout.show()
	await get_tree().create_timer(1.25).timeout
	$Callout.hide()
	_vanish()


func perform() -> void:
	_busy = true
	match offer:
		Offer.STARS:
			_burst(Burst.Kind.GOLD, Vector2.UP * 8)
			SoundEffects.play(&"Coin")
			await _hop(position, 7, 0.3)
			play(&"idle")
		Offer.FERRY:
			_vanish()
		Offer.DEBT:
			for i in 4:
				flip_h = not flip_h
				play(&"rear")
				_burst(Burst.Kind.GOLD, Vector2.UP * 10)
				var step := Vector2(4 if i % 2 == 0 else -4, 0)
				var beat := create_tween()
				beat.tween_property(self, "rotation", -0.32 if flip_h else 0.32, 0.13)
				beat.tween_property(self, "rotation", 0.0, 0.14)
				await _hop(position + step, 6 if i % 2 else 11, 0.29)
				await _pose(&"crouch", 0.06)
			_vanish()
		Offer.SWIMMING:
			_lesson()


func _burst(kind: Burst.Kind, shift := Vector2.ZERO) -> void:
	var effect := Burst.new()
	effect.kind = kind
	effect.surface = water.y
	effect.position = (position + shift).round()
	get_parent().add_child(effect)


func _vanish() -> void:
	_burst(Burst.Kind.SMOKE, Vector2.UP * 7)
	await get_tree().create_timer(0.10, false).timeout
	hide()


func _pose(anim: StringName, duration: float) -> void:
	play(anim)
	await get_tree().create_timer(duration, false).timeout


func _hop(target: Vector2, height: float, duration: float) -> void:
	var tween := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tween.tween_method(_arc.bind(position, target, height), 0.0, 1.0, duration)
	await tween.finished


func _arc(t: float, start: Vector2, target: Vector2, height: float) -> void:
	# Constant gravity with the apex early on a downhill jump.
	position = start.lerp(target, t) + Vector2.UP * (4 * height * t * (1 - t))


func _lesson() -> void:
	flip_h = false
	z_index = 2
	await _pose(&"crouch", 0.18)
	play(&"leap")
	await _hop(landing, 34, 0.61)
	_burst(Burst.Kind.SNOW)
	await _pose(&"land", 0.15)
	play(&"run")
	var run := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	run.tween_property(self, "position", shore, landing.distance_to(shore) / 96.0)
	await run.finished
	flip_h = true
	play(&"idle")
	$Callout.show()
	await get_tree().create_timer(1.05, false).timeout
	$Callout.hide()
	flip_h = false
	await _pose(&"crouch", 0.14)
	play(&"leap")
	await _hop(water, 39, 0.66)
	_burst(Burst.Kind.SPLASH)
	play(&"paddle")
	var swim := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	swim.tween_method(_swim, 0.0, 1.0, 1.45)
	for i in 5:
		await get_tree().create_timer(0.23, false).timeout
		_burst(Burst.Kind.BUBBLES, Vector2(5, -4))
	await swim.finished
	hide()


func _swim(t: float) -> void:
	var depth := 15 * (1 - exp(-12 * t)) + 41 * t * t * t
	position = water + Vector2(67 * t, depth + sin(t * TAU * 3) * 1.6)
	rotation = 0.12 + 0.72 * t * t + 0.1 * sin(t * TAU * 3)
	modulate = Color.WHITE.lerp(Color("65cbe8"), minf(1, t * 5))
	modulate.a = 1 - smoothstep(0.58, 1.0, t)
