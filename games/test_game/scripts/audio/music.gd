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
## Quitting stops the song and the sound effects a few frames first: Godot reports
## audio still playing at the moment the game closes as leaked memory (Quit on the
## main menu, and closing the window below).

## Emitted when a new song starts, or with null when the music stops (tests listen to it).
signal song_started(song: AudioStream)

## Loaded in start(), not preloaded: the scene uses this script, and a preload would loop.
const SCENE_PATH := "res://scenes/audio/music.tscn"
## Volume a fade starts from and ends at.
const SILENT_DB := -40.0

## Volume of every song in dB, set so a song mastered like the level song (about
## -12 LUFS) plays at -23 LUFS with the sliders at 100 %. The Music slider works on top.
@export var volume_db: float = -11.0
## Songs mastered louder or quieter than that, with the dB to add (+6 makes a song
## mastered at -18 LUFS play at -23 too), so every song is as loud wherever it is used.
@export var song_volumes: Dictionary[AudioStream, float] = {}
## Seconds the old song takes to fade out when the song changes.
@export var fade_out_time: float = 0.8
## Seconds a new song takes to fade in.
@export var fade_in_time: float = 0.5

static var _current: Music

## The song asked for last (null: silence).
var _song: AudioStream
var _fade: Tween
var _hidden := false
var _paused_by_page := false
var _was_muted := false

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


## Decode the long Web sample during startup. The menu and levels share the
## same resource, so returning Home does not allocate another copy.
static func prepare_web_sample(song: AudioStream) -> void:
	if OS.has_feature("web") and not AudioServer.is_stream_registered_as_sample(song):
		AudioServer.register_stream_as_sample(song)


## Fade during the closing slide so there is no second fade over gameplay.
static func fade_for_transition(seconds: float) -> void:
	var active := player()
	if not active:
		return
	# A quick Home → Continue can beat the menu song. Cancel its pending
	# start and let the existing level track continue without another copy.
	if active.playing and active.stream != _current._song:
		_current._switch_to(active.stream)
		return
	_current._song = null
	_current._fade_to_song(seconds)


## The song asked for last, or null (for tests).
static func current_song() -> AudioStream:
	if not is_instance_valid(_current):
		return null
	return _current._song


## Stops the song at once, with no fade (Quit calls it a moment before the game closes).
static func stop_now() -> void:
	if not is_instance_valid(_current) or not _current.is_node_ready():
		return
	var was_on := _current._song != null
	_current._song = null
	if _current._fade != null:
		_current._fade.kill()
	_current._paused_by_page = false
	_current._player.stop()
	if was_on:
		_current.song_started.emit(null)


## The volume a song plays at once faded in: volume_db plus its entry in song_volumes.
static func volume_of(song: AudioStream) -> float:
	if not is_instance_valid(_current):
		return 0.0
	return _current.volume_db + _current.song_volumes.get(song, 0.0)


## The AudioStreamPlayer the songs play on (for tests), or null.
static func player() -> AudioStreamPlayer:
	if not is_instance_valid(_current) or not _current.is_node_ready():
		return null
	return _current._player


func _ready() -> void:
	# Closing the window (Cmd+Q, the red button) goes through _notification below.
	get_tree().auto_accept_quit = false
	# play() may have been called before this node entered the tree.
	if _song != null:
		_fade_to_song()


## Closing the window: stop the song and the sound effects, give the audio engine a
## few frames to let go of them, then quit.
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		stop_now()
		SoundEffects.stop_all()
		for i in 3:
			await get_tree().process_frame
		get_tree().quit()


## A visible pause menu keeps its soundtrack. A hidden browser must silence
## the sample mixer immediately, even if the next frame never runs.
static func set_page_hidden(hidden: bool) -> void:
	if player():
		_current._set_page_hidden(hidden)


func _set_page_hidden(hidden: bool) -> void:
	if _hidden == hidden:
		return
	_hidden = hidden
	var master := AudioServer.get_bus_index("Master")
	if hidden:
		_was_muted = AudioServer.is_bus_mute(master)
		AudioServer.set_bus_mute(master, true)
		_paused_by_page = _player.playing and not _player.stream_paused
		if _paused_by_page:
			_player.stream_paused = true
	else:
		if _paused_by_page:
			_player.stream_paused = false
		_paused_by_page = false
		AudioServer.set_bus_mute(master, _was_muted)


func _switch_to(song: AudioStream) -> void:
	if song == _song:
		return
	_song = song
	if is_node_ready():
		_fade_to_song()


## Fades out what is playing (if anything), then starts _song and fades it in.
## If _song is still on (fading out after a quick menu-and-back), it fades back in instead.
func _fade_to_song(fade_seconds: float = fade_out_time) -> void:
	if _fade != null:
		_fade.kill()
	_fade = create_tween()
	if _song != null and _player.playing and _player.stream == _song:
		_fade.tween_property(_player, "volume_db", volume_of(_song), fade_in_time)
		return
	if _player.playing:
		_fade.tween_property(_player, "volume_db", SILENT_DB, fade_seconds)
	_fade.tween_callback(_start_song)
	if _song != null:
		_fade.tween_property(_player, "volume_db", volume_of(_song), fade_in_time)


func _start_song() -> void:
	_player.stop()
	_paused_by_page = false
	_player.stream = _song
	if _song != null:
		_player.volume_db = SILENT_DB
		_player.play()
		if _hidden:
			_player.stream_paused = true
			_paused_by_page = true
	song_started.emit(_song)
