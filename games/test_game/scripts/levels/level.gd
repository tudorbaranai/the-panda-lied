class_name Level
extends Node2D
## Wires a level together: coin count, goal, death screen, pause menu, camera limits.

const DEATH_SCREEN_SCENE: PackedScene = preload("res://scenes/ui/death_screen.tscn")
const PAUSE_MENU_SCENE: PackedScene = preload("res://scenes/ui/pause_menu.tscn")

## Deaths across all levels in this play session. Static, so it survives
## retries and moving to the next level (coins and distance are per level).
static var total_deaths: int = 0

## Name shown at the top of the pause menu.
@export var level_name: String = "Level 1"
## Lowest y (in pixels) the camera shows. Falling well below it kills the player.
@export var camera_limit_bottom: int = 288
## Seconds of the death animation before the death screen appears.
@export var death_screen_delay: float = 0.7

var _coins_collected: int = 0
var _coins_total: int = 0
var _start_x: float = 0.0
var _furthest_x: float = 0.0
var _time_seconds: float = 0.0
var _finished: bool = false
var _death_screen: DeathScreen
var _pause_menu: PauseMenu

@onready var _player: Player = $Player
@onready var _hud: Hud = $HUD
@onready var _terrain: TileMapLayer = $Terrain
@onready var _goal: GoalFlag = $GoalFlag


func _ready() -> void:
	for node in get_tree().get_nodes_in_group("coins"):
		var coin := node as Coin
		coin.collected.connect(_on_coin_collected)
		_coins_total += 1
	_hud.set_coins(_coins_collected, _coins_total)
	_goal.reached.connect(_on_goal_reached)
	_player.died.connect(_on_player_died)
	_setup_camera_limits()
	_start_x = _player.global_position.x
	_furthest_x = _start_x
	_death_screen = DEATH_SCREEN_SCENE.instantiate()
	add_child(_death_screen)
	_death_screen.retry_pressed.connect(_on_retry_pressed)
	_pause_menu = PAUSE_MENU_SCENE.instantiate()
	add_child(_pause_menu)
	_pause_menu.continue_pressed.connect(_on_continue_pressed)
	_pause_menu.retry_pressed.connect(_on_retry_pressed)


func _physics_process(delta: float) -> void:
	if _player.is_dead or _finished:
		return
	_time_seconds += delta
	_furthest_x = maxf(_furthest_x, _player.global_position.x)
	if _player.global_position.y > camera_limit_bottom + 48:
		_player.die()


# The level is pausable, so this never runs while paused: the pause menu handles Esc then.
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and not _player.is_dead and not _finished:
		get_viewport().set_input_as_handled()
		get_tree().paused = true
		_pause_menu.open(level_name, get_progress())


## Everything the menus show about this level so far.
func get_progress() -> LevelProgress:
	var progress := LevelProgress.new()
	progress.coins = _coins_collected
	progress.coins_total = _coins_total
	progress.distance_percent = get_distance_percent()
	progress.deaths = total_deaths
	progress.time_seconds = _time_seconds
	return progress


## How far toward the goal flag the player got, 0 to 100.
func get_distance_percent() -> int:
	var length := _goal.global_position.x - _start_x
	if length <= 0.0:
		return 0
	return clampi(roundi((_furthest_x - _start_x) / length * 100.0), 0, 100)


func _setup_camera_limits() -> void:
	var camera := _player.get_node("Camera2D") as Camera2D
	var used := _terrain.get_used_rect()
	var tile_size := _terrain.tile_set.tile_size
	camera.limit_left = used.position.x * tile_size.x
	camera.limit_right = used.end.x * tile_size.x
	camera.limit_bottom = camera_limit_bottom
	camera.reset_smoothing()


func _on_coin_collected() -> void:
	_coins_collected += 1
	_hud.set_coins(_coins_collected, _coins_total)


func _on_goal_reached() -> void:
	_finished = true
	_player.freeze()
	_hud.show_message("Level complete!\n%d / %d coins" % [_coins_collected, _coins_total])


func _on_player_died() -> void:
	total_deaths += 1
	await get_tree().create_timer(death_screen_delay).timeout
	get_tree().paused = true
	_death_screen.open(get_progress())


func _on_continue_pressed() -> void:
	_pause_menu.close()
	get_tree().paused = false


func _on_retry_pressed() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()
