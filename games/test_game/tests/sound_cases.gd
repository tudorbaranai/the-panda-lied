extends RefCounted
## Sound effects: every sound sits on the Effects bus, each game event plays its
## sound once, menus blip when the player moves the focus (not when a menu opens),
## and a sound keeps playing through the Retry reload.

const LEVEL_01 := "res://scenes/levels/level_01.tscn"

const SOUNDS: Array[StringName] = [&"Jump", &"Coin", &"Stomp", &"Death", &"Goal",
	&"MenuMove", &"MenuConfirm", &"MenuBack", &"Unlock"]


## Opens the level and returns a list that records every sound played from now on.
func _open(t) -> Array[StringName]:
	await t.open(LEVEL_01)
	await t.frames(2)
	var sounds: SoundEffects = SoundEffects._current
	for connection in sounds.played.get_connections():
		sounds.played.disconnect(connection.callable)
	var heard: Array[StringName] = []
	sounds.played.connect(func(sound: StringName) -> void: heard.append(sound))
	return heard


func _count(heard: Array[StringName], sound: StringName) -> int:
	return heard.count(sound)


## True when exactly this one sound played.
func _only(heard: Array[StringName], sound: StringName) -> bool:
	return heard.size() == 1 and heard[0] == sound


func case_sounds_play_on_the_effects_bus(t) -> void:
	await _open(t)
	var sounds: SoundEffects = SoundEffects._current
	t.check(sounds.get_parent() == t.scene.get_tree().root, "the sound player lives under the root, outside the level")
	t.check(sounds.process_mode == Node.PROCESS_MODE_ALWAYS, "sounds play while the game is paused (menus)")
	t.check(AudioServer.get_bus_index(&"Effects") != -1, "the Effects bus exists")
	for sound in SOUNDS:
		var player := SoundEffects.player_of(sound)
		t.check(player != null and player.stream != null, "%s has a sound" % sound)
		if player != null:
			t.check(player.bus == &"Effects", "%s plays on the Effects bus (%s)" % [sound, player.bus])
	t.check(sounds.get_child_count() == SOUNDS.size(), "no sound without a test (%d players)" % sounds.get_child_count())


func case_jumping_plays_the_jump_sound(t) -> void:
	var heard: Array[StringName] = await _open(t)
	var player: CharacterBody2D = t.node("Player")
	t.check(await t.until(func() -> bool: return player.is_on_floor(), 3.0), "player on the ground")
	await t.hold("jump", 0.25)
	await t.seconds(0.8)
	t.check(_count(heard, &"Jump") == 1, "one jump, one jump sound (%s)" % [heard])
	var player_sound := SoundEffects.player_of(&"Jump")
	t.check(player_sound.pitch_scale >= 0.94 and player_sound.pitch_scale <= 1.06, "pitch varies only a little (%.2f)" % player_sound.pitch_scale)


func case_coin_plays_the_coin_sound(t) -> void:
	var heard: Array[StringName] = await _open(t)
	var coin: Node2D = t.node("Coins/Coin01")
	await t.place("Player", coin.global_position, 5)
	t.check(_count(heard, &"Coin") == 1, "collecting a coin plays the coin sound once (%s)" % [heard])


func case_stomp_plays_the_stomp_sound(t) -> void:
	var heard: Array[StringName] = await _open(t)
	var walker: Node2D = t.node("Enemies/EnemyWalker01")
	var player: Player = t.node("Player")
	await t.place("Player", walker.global_position + Vector2(0, -60), 0)
	await t.seconds(1.0)
	t.check(not player.is_dead, "player survived the stomp")
	t.check(_count(heard, &"Stomp") == 1, "stomping plays the stomp sound once (%s)" % [heard])
	t.check(_count(heard, &"Jump") == 0, "the bounce off the enemy is not a jump sound")


func case_death_plays_the_death_sound(t) -> void:
	var heard: Array[StringName] = await _open(t)
	var player: Player = t.node("Player")
	# Only the final heart opens the game-over panel.
	t.scene._account.lives = 1
	var spikes: Node2D = t.node("Hazards/Spikes01")
	await t.place("Player", spikes.global_position + Vector2(0, -40), 0)
	t.check(await t.until(func() -> bool: return t.paused, 3.0), "death screen opened")
	t.check(player.is_dead and _count(heard, &"Death") == 1, "dying plays the death sound once (%s)" % [heard])
	t.check(_count(heard, &"MenuMove") == 0, "the death screen opens without a blip")


func case_flag_plays_the_goal_sound(t) -> void:
	var heard: Array[StringName] = await _open(t)
	var level: Level = t.scene as Level
	var flag: Node2D = t.node("GoalFlag")
	await t.place("Player", flag.global_position + Vector2(-4, -8), 0)
	t.check(await t.until(func() -> bool: return level._finished, 2.0), "flag reached")
	await t.seconds(0.5)
	t.check(_count(heard, &"Goal") == 1, "reaching the flag plays the goal sound once (%s)" % [heard])


func case_pause_menu_sounds(t) -> void:
	var heard: Array[StringName] = await _open(t)
	await t.tap_key(KEY_ESCAPE)
	await t.seconds(0.4)
	t.check(t.paused, "Esc pauses")
	t.check(_count(heard, &"MenuMove") == 0, "opening the menu makes no blip (%s)" % [heard])
	await t.tap_key(KEY_DOWN)
	t.check(_count(heard, &"MenuMove") == 1, "moving the focus blips once (%s)" % [heard])
	await t.tap_key(KEY_ESCAPE)
	await t.frames(2)
	t.check(not t.paused, "Esc resumes")
	t.check(_count(heard, &"MenuBack") == 1, "Esc out of the menu plays the back sound (%s)" % [heard])


func case_options_sounds(t) -> void:
	var heard: Array[StringName] = await _open(t)
	await t.tap_key(KEY_ESCAPE)
	await t.seconds(0.4)
	await t.tap_key(KEY_DOWN)
	await t.tap_key(KEY_DOWN)
	await t.tap_key(KEY_DOWN)
	heard.clear()
	await t.tap_key(KEY_ENTER)
	await t.seconds(0.4)
	var options: OptionsMenu = t.node("OptionsMenu")
	t.check(options.visible, "Options opened")
	t.check(_only(heard, &"MenuConfirm"), "pressing Options plays the confirm sound only, no blip on opening (%s)" % [heard])
	heard.clear()
	await t.tap_key(KEY_DOWN)
	t.check(_count(heard, &"MenuMove") == 1, "moving to the Volume row blips (%s)" % [heard])
	await t.tap_key(KEY_LEFT)
	t.check(_count(heard, &"MenuMove") == 2, "changing a slider blips, at the new volume (%s)" % [heard])
	await t.tap_key(KEY_UP)
	heard.clear()
	await t.tap_key(KEY_ENTER)
	t.check(_count(heard, &"MenuConfirm") == 1, "ticking a checkbox plays the confirm sound (%s)" % [heard])
	await t.tap_key(KEY_ENTER)
	heard.clear()
	await t.tap_key(KEY_ESCAPE)
	await t.frames(2)
	t.check(not options.visible, "Esc closes Options")
	t.check(_only(heard, &"MenuBack"), "closing Options plays the back sound once (%s)" % [heard])


func case_retry_sound_survives_the_reload(t) -> void:
	var heard: Array[StringName] = await _open(t)
	var sounds: SoundEffects = SoundEffects._current
	# Only the final heart opens the game-over panel.
	t.scene._account.lives = 1
	var spikes: Node2D = t.node("Hazards/Spikes01")
	await t.place("Player", spikes.global_position + Vector2(0, -40), 0)
	t.check(await t.until(func() -> bool: return t.paused, 3.0), "death screen opened")
	await t.seconds(0.5)
	var old_scene: Node = t.scene
	await t.tap_key(KEY_ENTER)
	await t.frames(3)
	t.check(t.current_scene != old_scene, "Retry reloaded the level")
	t.check(_count(heard, &"MenuConfirm") == 1, "Retry plays the confirm sound (%s)" % [heard])
	t.check(SoundEffects._current == sounds and is_instance_valid(sounds), "the same sound player survives the reload")
	t.check(SoundEffects.player_of(&"MenuConfirm").playing, "the Retry sound is still playing after the reload")
	t.check(t.current_scene.get_tree().root.get_children().filter(func(n: Node) -> bool: return n is SoundEffects).size() == 1,
		"only one sound player after the reload")
