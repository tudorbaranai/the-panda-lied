class_name Level
extends Node2D
## Wires a level together: coin count, goal, death screen, pause menu, options,
## the way back to the main menu, camera limits, screen shake, music and sound effects.

const DEATH_SCREEN_SCENE: PackedScene = preload("res://scenes/ui/death_screen.tscn")
const PAUSE_MENU_SCENE: PackedScene = preload("res://scenes/ui/pause_menu.tscn")
const OPTIONS_MENU_SCENE: PackedScene = preload("res://scenes/ui/options_menu.tscn")
## Loaded by path only when Main menu is pressed, so levels don't carry the menu scene in memory.
const MAIN_MENU_PATH := "res://scenes/ui/main_menu.tscn"

## Deaths across all levels in this play session. Static, so it survives
## retries and moving to the next level (coins and distance are per level).
static var total_deaths: int = 0

## The song this level plays. Normal levels keep this default; a special level
## picks its own in the Inspector. Moving between levels with the same song doesn't restart it.
@export var music: AudioStream = preload("res://assets/audio/music/congusbongus_napping_on_a_cloud/napping_on_a_cloud.ogg")
## The level that starts after this one's flag. Empty for the last level: then the
## game goes back to the main menu, and the next Play starts from the first level.
@export_file("*.tscn") var next_level: String = ""
## Seconds "Level complete!" stays on screen before the next level starts.
@export var next_level_delay: float = 2.0
## Lowest y (in pixels) the camera shows. Falling well below it kills the player.
@export var camera_limit_bottom: int = 288
## Seconds of the death animation before the death screen appears.
@export var death_screen_delay: float = 0.7

@export_group("Screen shake")
## Largest camera jump in pixels when the player stomps an enemy (if Screen shake is on).
@export var stomp_shake_strength: float = 3.0
## Seconds the stomp shake lasts, fading out.
@export var stomp_shake_duration: float = 0.25

var _coins_collected: int = 0
var _coins_total: int = 0
var _start_x: float = 0.0
var _time_seconds: float = 0.0
var _finished: bool = false
var _death_screen: DeathScreen
var _pause_menu: PauseMenu
var _options_menu: OptionsMenu
## The menu that opened Options, shown again when Options closes.
var _options_caller: OverlayMenu
var _camera_shake: CameraShake

@onready var _player: Player = $Player
@onready var _hud: Hud = $HUD
@onready var _terrain: TileMapLayer = $Terrain
@onready var _goal: GoalFlag = $GoalFlag


func _ready() -> void:
	# Keep the hand-painted original scene intact.
	if scene_file_path == "res://scenes/levels/level_03.tscn" and next_level.is_empty():
		next_level = "res://scenes/levels/level_04.tscn"
	GameSettings.load_once()
	PixelScreen.watch(get_window())
	SoundEffects.start(get_tree())
	Music.start(get_tree())
	Music.play(music)
	for node in get_tree().get_nodes_in_group("coins"):
		var coin := node as Coin
		coin.collected.connect(_on_coin_collected)
		_coins_total += 1
	_hud.set_coins(_coins_collected, _coins_total)
	_goal.reached.connect(_on_goal_reached)
	_player.died.connect(_on_player_died)
	_player.stomped.connect(_on_player_stomped)
	_player.jumped.connect(SoundEffects.play.bind(&"Jump"))
	_setup_camera()
	_start_x = _player.global_position.x
	_death_screen = DEATH_SCREEN_SCENE.instantiate()
	add_child(_death_screen)
	_death_screen.retry_pressed.connect(_on_retry_pressed)
	_pause_menu = PAUSE_MENU_SCENE.instantiate()
	add_child(_pause_menu)
	_pause_menu.continue_pressed.connect(_on_continue_pressed)
	_pause_menu.retry_pressed.connect(_on_retry_pressed)
	_options_menu = OPTIONS_MENU_SCENE.instantiate()
	add_child(_options_menu)
	_options_menu.closed.connect(_on_options_closed)
	for menu: OverlayMenu in [_death_screen, _pause_menu]:
		menu.options_pressed.connect(_on_options_pressed.bind(menu))
		menu.menu_pressed.connect(_on_menu_pressed)


func _physics_process(delta: float) -> void:
	if _player.is_dead or _finished:
		return
	_time_seconds += delta
	if _player.global_position.y > camera_limit_bottom + 48:
		_player.die()


# The level is pausable, so this never runs while paused: the pause menu handles Esc then.
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and not _player.is_dead and not _finished:
		get_viewport().set_input_as_handled()
		get_tree().paused = true
		_pause_menu.open(get_progress())


## Everything the menus show about this level so far.
func get_progress() -> LevelProgress:
	var progress := LevelProgress.new()
	progress.coins = _coins_collected
	progress.coins_total = _coins_total
	progress.distance_percent = get_distance_percent()
	progress.deaths = total_deaths
	progress.time_seconds = _time_seconds
	return progress


## Where the player is now between the start and the goal flag, 0 to 100
## (100 once the flag is reached). Walking back lowers it.
func get_distance_percent() -> int:
	if _finished:
		return 100
	var length := _goal.global_position.x - _start_x
	if length <= 0.0:
		return 0
	return clampi(roundi((_player.global_position.x - _start_x) / length * 100.0), 0, 100)


func _setup_camera() -> void:
	var camera := _player.get_node("Camera2D") as Camera2D
	_camera_shake = CameraShake.new()
	camera.add_child(_camera_shake)
	var used := _terrain.get_used_rect()
	var tile_size := _terrain.tile_set.tile_size
	camera.limit_left = used.position.x * tile_size.x
	camera.limit_right = used.end.x * tile_size.x
	camera.limit_bottom = camera_limit_bottom
	camera.reset_smoothing()


func _on_coin_collected() -> void:
	_coins_collected += 1
	SoundEffects.play(&"Coin")
	_hud.set_coins(_coins_collected, _coins_total)


func _on_goal_reached() -> void:
	_finished = true
	SoundEffects.play(&"Goal")
	_player.freeze()
	_hud.show_message("Level complete!\n%d / %d coins" % [_coins_collected, _coins_total])
	GameProgress.save_level(next_level, _coins_collected)  # saved now, so quitting during the wait still counts
	# Connected, not awaited: the connection goes away with the level if it is freed first.
	get_tree().create_timer(next_level_delay).timeout.connect(_go_to_next_level)


## The next level, or the main menu after the last one.
func _go_to_next_level() -> void:
	get_tree().change_scene_to_file(MAIN_MENU_PATH if next_level.is_empty() else next_level)


func _on_player_died() -> void:
	total_deaths += 1
	SoundEffects.play(&"Death")
	await get_tree().create_timer(death_screen_delay).timeout
	if _use_extra_life():
		return
	get_tree().paused = true
	_death_screen.open(get_progress())


func _on_player_stomped() -> void:
	SoundEffects.play(&"Stomp")
	if GameSettings.screen_shake:
		_camera_shake.shake(stomp_shake_strength, stomp_shake_duration)


func _on_options_pressed(menu: OverlayMenu) -> void:
	_options_caller = menu
	menu.close()
	_options_menu.open()


func _on_options_closed() -> void:
	_options_caller.return_from_options()


func _on_continue_pressed() -> void:
	_pause_menu.close()
	get_tree().paused = false


func _on_retry_pressed() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()


func _on_menu_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(MAIN_MENU_PATH)


func _use_extra_life() -> bool:
	return false
