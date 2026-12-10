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
