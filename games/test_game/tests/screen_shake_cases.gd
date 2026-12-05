extends RefCounted
## Screen shake: stomping an enemy shakes the camera (whole pixels, then still again),
## unless Screen shake is off in Options.


func _stomp_first_walker(t) -> Dictionary:
	var player: CharacterBody2D = t.node("Player")
	var walker: Node2D = t.node("Enemies/EnemyWalker01")
	var camera: Camera2D = t.node("Player/Camera2D")
	var shake: CameraShake = camera.get_child(0) as CameraShake
	await t.place("Player", walker.global_position + Vector2(0, -60), 0)
	var largest := 0.0
	var whole_pixels := true
	var shook := false
	for i in 90:
		await t.process_frame
		if shake.is_shaking():
			shook = true
		largest = maxf(largest, maxf(absf(camera.offset.x), absf(camera.offset.y)))
		whole_pixels = whole_pixels and camera.offset == camera.offset.round()
	return {"shook": shook, "largest": largest, "whole_pixels": whole_pixels,
		"rest": camera.offset, "alive": not player.is_dead}


func case_stomp_shakes_the_camera(t) -> void:
	GameSettings.screen_shake = true
	await t.open()
	var level: Level = t.scene as Level
	var result: Dictionary = await _stomp_first_walker(t)
	t.note("largest offset %.0f px" % result.largest)
	t.check(result.alive, "player survived the stomp")
	t.check(result.shook, "stomping shakes the camera")
	t.check(result.largest > 0.0 and result.largest <= level.stomp_shake_strength, "shake stays within its strength")
	t.check(result.whole_pixels, "the camera moves in whole pixels")
	t.check(result.rest == Vector2.ZERO, "the camera is still again afterwards")


func case_no_shake_when_turned_off(t) -> void:
	GameSettings.screen_shake = false
	await t.open()
	var result: Dictionary = await _stomp_first_walker(t)
	t.check(not result.shook and result.largest == 0.0, "no shake with Screen shake off")
	GameSettings.screen_shake = GameSettings.DEFAULT_SCREEN_SHAKE
