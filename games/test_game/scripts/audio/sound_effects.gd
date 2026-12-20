class_name SoundEffects
extends Node
## Plays the game's sound effects, all on the Effects bus (its Options slider).
## Each sound is a child AudioStreamPlayer of scenes/audio/sound_effects.tscn,
## named for its event (Jump, Coin, ...): change a sound or its volume there.
## One instance lives under the tree's root, outside the level, so a sound keeps
## playing when the level reloads (Retry). The main menu and the level call start(); only the first call adds it; anything
## can then call SoundEffects.play(&"Coin"). Runs while the game is paused, for menus.

## Emitted each time a sound starts (tests listen to it).
signal played(sound: StringName)

## Loaded in start(), not preloaded: the scene uses this script, and a preload would loop.
const SCENE_PATH := "res://scenes/audio/sound_effects.tscn"

## Most random pitch change, as a fraction (0.05 = up to 5 % higher or lower), for
## sounds that repeat often, so they don't sound identical every time.
@export var pitch_variation: float = 0.05
## Sounds that get the random pitch.
@export var varied_sounds: Array[StringName] = [&"Jump", &"Coin", &"Stomp"]

static var _current: SoundEffects


## Adds the one sound player to the tree if it isn't there yet.
static func start(tree: SceneTree) -> void:
	if is_instance_valid(_current):
		return
	_current = (load(SCENE_PATH) as PackedScene).instantiate()
	var chime := AudioStreamPlayer.new()
	chime.name = "Unlock"
	chime.bus = &"Effects"
	chime.stream = _unlock_notes()
	_current.add_child(chime)
	# The root may be busy adding the level right now, so add it at the end of the frame.
	tree.root.add_child.call_deferred(_current)


## Plays one sound by its node name. Does nothing before start() or for an unknown name.
static func play(sound: StringName) -> void:
	if not is_instance_valid(_current) or not _current.is_inside_tree():
		return
	var player := _current.get_node_or_null(NodePath(sound)) as AudioStreamPlayer
	if player == null:
		push_error("No sound effect named %s" % sound)
		return
	if sound in _current.varied_sounds:
		player.pitch_scale = 1.0 + randf_range(-_current.pitch_variation, _current.pitch_variation)
	player.play()
	_current.played.emit(sound)


## Stops every sound at once (before the game quits: Godot reports a sound still
## playing at the moment the game closes as leaked memory).
static func stop_all() -> void:
	if not is_instance_valid(_current):
		return
	for player in _current.get_children():
		(player as AudioStreamPlayer).stop()


## True while any sound effect is playing (for tests).
static func any_playing() -> bool:
	if not is_instance_valid(_current):
		return false
	return _current.get_children().any(func(player: Node) -> bool: return (player as AudioStreamPlayer).playing)


## The player of one sound (for tests), or null.
static func player_of(sound: StringName) -> AudioStreamPlayer:
	if not is_instance_valid(_current):
		return null
	return _current.get_node_or_null(NodePath(sound)) as AudioStreamPlayer


## Four rising notes as the preview, routed through the Effects slider.
static func _unlock_notes() -> AudioStreamWAV:
	const RATE := 22050
	var samples := PackedByteArray()
	samples.resize(roundi(0.6 * RATE) * 2)
	for i in 4:
		var hz: float = [659.26, 830.61, 987.77, 1318.51][i]
		var duration := 0.35 if i == 3 else 0.14
		for j in roundi(duration * RATE):
			var t := float(j) / RATE
			var envelope := minf(1, t / 0.008) * pow(1 - t / duration, 3)
			var wave := asin(sin(TAU * hz * t)) * 0.63662
			var offset := 2 * (roundi(i * RATE * 0.075) + j)
			samples.encode_s16(offset, samples.decode_s16(offset) + roundi(wave * envelope * 3800))
	var stream := AudioStreamWAV.new()
	stream.mix_rate = RATE
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.data = samples
	return stream
