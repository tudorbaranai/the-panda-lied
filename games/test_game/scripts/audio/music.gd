class_name Music
extends Node
## Plays the background music on the Music bus (its Options slider).
## Each level picks its song with Level.music (normal levels keep the default,
## special levels set their own) and the main menu with MainMenu.music; they call
## Music.play(song). A new song fades the old one out and fades in; the song that
## is already playing just keeps going, so Retry and the next normal level don't
## restart it. One instance lives under the tree's root, outside the level, like
## SoundEffects; the main menu and the level call start(). Runs while the game is
## paused, so the music goes on in the pause menu and the death screen.
## Songs loop through their import setting (Loop on, in the Import dock).

## Emitted when a new song starts, or with null when the music stops (tests listen to it).
signal song_started(song: AudioStream)

## Loaded in start(), not preloaded: the scene uses this script, and a preload would loop.
const SCENE_PATH := "res://scenes/audio/music.tscn"
## Volume a fade starts from and ends at.
const SILENT_DB := -40.0

## Loudness of every song in dB, set under the sound effects. The Music slider works on top.
@export var volume_db: float = -10.0
## Seconds the old song takes to fade out when the song changes.
@export var fade_out_time: float = 0.8
## Seconds a new song takes to fade in.
@export var fade_in_time: float = 0.5

static var _current: Music

## The song asked for last (null: silence).
var _song: AudioStream
var _fade: Tween

@onready var _player: AudioStreamPlayer = $Player


## Adds the one music player to the tree if it isn't there yet.
static func start(tree: SceneTree) -> void:
	if is_instance_valid(_current):
		return
	_current = (load(SCENE_PATH) as PackedScene).instantiate()
	# The root may be busy adding the scene right now, so add it at the end of the frame.
	tree.root.add_child.call_deferred(_current)


## Switches to this song (null fades the music out). Does nothing before start()
## or when the song is already the one playing.
static func play(song: AudioStream) -> void:
	if not is_instance_valid(_current):
		return
	_current._switch_to(song)


## The song asked for last, or null (for tests).
static func current_song() -> AudioStream:
	if not is_instance_valid(_current):
		return null
	return _current._song


## The AudioStreamPlayer the songs play on (for tests), or null.
static func player() -> AudioStreamPlayer:
	if not is_instance_valid(_current) or not _current.is_node_ready():
		return null
	return _current._player


func _ready() -> void:
	# play() may have been called before this node entered the tree.
	if _song != null:
		_fade_to_song()


func _switch_to(song: AudioStream) -> void:
	if song == _song:
		return
	_song = song
	if is_node_ready():
		_fade_to_song()


## Fades out what is playing (if anything), then starts _song and fades it in.
## If _song is still on (fading out after a quick menu-and-back), it fades back in instead.
func _fade_to_song() -> void:
	if _fade != null:
		_fade.kill()
	_fade = create_tween()
	if _song != null and _player.playing and _player.stream == _song:
		_fade.tween_property(_player, "volume_db", volume_db, fade_in_time)
		return
	if _player.playing:
		_fade.tween_property(_player, "volume_db", SILENT_DB, fade_out_time)
	_fade.tween_callback(_start_song)
	if _song != null:
		_fade.tween_property(_player, "volume_db", volume_db, fade_in_time)


func _start_song() -> void:
	_player.stop()
	_player.stream = _song
	if _song != null:
		_player.volume_db = SILENT_DB
		_player.play()
	song_started.emit(_song)
