extends RefCounted
## Music: each level plays its song on the Music bus, looping; the song keeps
## going through the pause menu, the death screen and Retry (no restart); the
## main menu switches to its own song (silence while it has none), each song at its
## own volume (Music.song_volumes evens out songs mixed louder or quieter).
## The runner plays faster than real time and headless audio moves in real time,
## so these check that the song keeps playing and never restarts (no song_started),
## not its playback position.

const LEVEL_01 := "res://scenes/levels/level_01.tscn"


## Opens the level and waits for its song to be playing at full music volume.
func _open_level(t) -> void:
	await t.open(LEVEL_01)
	t.check(await t.until(func() -> bool:
		var player := Music.player()
		return player != null and player.playing and player.stream == (t.scene as Level).music, 3.0),
		"the level's song is playing")


## Starts recording every song change (dropping listeners from earlier cases); returns the list.
func _listen() -> Array:
	var started: Array = []
	for connection in Music._current.song_started.get_connections():
		Music._current.song_started.disconnect(connection.callable)
	Music._current.song_started.connect(func(song: AudioStream) -> void: started.append(song))
	return started


func case_level_plays_its_song_on_the_music_bus(t) -> void:
	await _open_level(t)
	var level := t.scene as Level
	var player := Music.player()
	t.check(Music._current.get_parent() == t.scene.get_tree().root, "the music player lives under the root, outside the level")
	t.check(Music._current.process_mode == Node.PROCESS_MODE_ALWAYS, "music runs while the game is paused")
	t.check(AudioServer.get_bus_index(&"Music") != -1 and player.bus == &"Music", "songs play on the Music bus (%s)" % player.bus)
	t.check(level.music is AudioStreamOggVorbis and (level.music as AudioStreamOggVorbis).loop, "the level's song is an OGG with Loop on")
	var fade: float = Music._current.fade_out_time + Music._current.fade_in_time + 0.3
	t.check(await t.until(func() -> bool: return is_equal_approx(player.volume_db, Music.volume_of(level.music)), fade),
		"the song fades in to its volume (%.1f dB)" % player.volume_db)
	var started := _listen()
	await t.seconds(1.0)
	t.check(player.playing and not player.stream_paused and started.is_empty(), "the song keeps playing (%s)" % [started])


func case_every_level_has_a_song(t) -> void:
	for path: String in Level.Campaign.paths():
		var level := (load(path) as PackedScene).instantiate() as Level
		t.check(level.music != null, "%s has a song" % path.get_file())
		level.free()


func case_song_plays_on_while_paused(t) -> void:
	await _open_level(t)
	var player := Music.player()
	var started := _listen()
	await t.tap_key(KEY_ESCAPE)
	await t.seconds(0.3)
	t.check(t.paused, "Esc pauses")
	await t.seconds(0.5)
	t.check(player.playing and not player.stream_paused and started.is_empty(), "the song goes on in the pause menu (%s)" % [started])
	await t.tap_key(KEY_ESCAPE)


func case_retry_keeps_the_song_going(t) -> void:
	await _open_level(t)
	var player := Music.player()
	var song := player.stream
	var started := _listen()
	# Only the final heart opens the game-over panel.
	t.scene._account.lives = 1
	var spikes: Node2D = t.node("Hazards/Spikes01")
	await t.place("Player", spikes.global_position + Vector2(0, -40), 0)
	t.check(await t.until(func() -> bool: return t.paused, 3.0), "death screen opened")
	t.check(player.playing, "the song goes on on the death screen")
	await t.seconds(0.5)
	var old_scene: Node = t.scene
	await t.tap_key(KEY_ENTER)
	await t.frames(3)
	t.check(t.current_scene != old_scene, "Retry reloaded the level")
	await t.seconds(0.3)
	t.check(player.playing and player.stream == song, "the same song still plays after Retry")
	t.check(started.is_empty(), "it didn't restart: no song change on Retry (%s)" % [started])


func case_main_menu_switches_to_its_song(t) -> void:
	await _open_level(t)
	var player := Music.player()
	await t.open()
	var menu := t.scene as MainMenu
	t.check(menu != null, "the main menu opened")
	t.check(Music.current_song() == menu.music, "the main menu asked for its own song")
	var fade: float = Music._current.fade_out_time + Music._current.fade_in_time + 0.3
	if menu.music == null:
		t.check(await t.until(func() -> bool: return not player.playing, fade), "the level's song faded out on the menu (it has no song yet)")
	else:
		t.check(menu.music is AudioStreamOggVorbis and (menu.music as AudioStreamOggVorbis).loop, "the menu's song is an OGG with Loop on")
		var menu_song_on := func() -> bool:
			return player.playing and player.stream == menu.music and is_equal_approx(player.volume_db, Music.volume_of(menu.music))
		t.check(await t.until(menu_song_on, fade + 0.5),
			"the menu's song plays at its own volume (%.1f dB, wanted %.1f)" % [player.volume_db, Music.volume_of(menu.music)])
	await t.open(LEVEL_01)
	t.check(await t.until(func() -> bool: return player.playing and player.stream == (t.scene as Level).music, fade),
		"Play from the menu brings the level's song back")


## Main menu and straight back to the level, while the song is still fading out:
## it fades back in instead of starting over.
func case_quick_return_does_not_restart_the_song(t) -> void:
	await _open_level(t)
	var player := Music.player()
	var song := player.stream
	var started := _listen()
	await t.open()
	await t.open(LEVEL_01)
	t.check(player.playing and player.stream == song, "the level's song is still on")
	await t.seconds(Music._current.fade_in_time + 0.2)
	t.check(is_equal_approx(player.volume_db, Music.volume_of(song)), "it faded back in (%.1f dB)" % player.volume_db)
	t.check(not started.has(song), "it didn't start over (%s)" % [started])


func case_menu_fades_during_the_web_slide(t) -> void:
	await t.open()
	var player := Music.player()
	var slide_time := preload("res://scripts/ui/scene_slide.gd").DURATION
	var theme: AudioStream = t.scene.music
	t.check(await t.until(func() -> bool:
		return player.playing and player.stream == theme and is_equal_approx(player.volume_db, Music.volume_of(theme))
	, 2.0), "menu music has finished fading in")
	Music.fade_for_transition(slide_time)
	await t.seconds(slide_time + 0.05)
	t.check(not player.playing, "the menu fade finishes by the time the slide covers the map")
	var started := _listen()
	await t.open(LEVEL_01)
	await t.frames(3)
	t.check(player.playing and player.stream == Level.DEFAULT_MUSIC, "level audio starts without another fade-out")
	t.check(started == [Level.DEFAULT_MUSIC], "only one level playback starts")


func case_web_slide_cancels_pending_menu_music_on_quick_continue(t) -> void:
	await _open_level(t)
	var started := _listen()
	await t.open()
	var slide_time := preload("res://scripts/ui/scene_slide.gd").DURATION
	Music.fade_for_transition(slide_time)
	await t.seconds(slide_time + 0.05)
	await t.open(LEVEL_01)
	await t.seconds(1.0)
	t.check(Music.player().playing and started.is_empty(), "quick Continue keeps the level song without a restart")
