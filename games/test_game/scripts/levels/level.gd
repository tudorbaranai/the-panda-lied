class_name Level
extends Node2D
## Wires a level together: coin count, goal, death screen, camera limits.

const DEATH_SCREEN_SCENE: PackedScene = preload("res://scenes/ui/death_screen.tscn")

## Deaths across all levels in this play session. Static, so it survives
## retries and moving to the next level (coins and distance are per level).
static var total_deaths: int = 0

## Lowest y (in pixels) the camera shows. Falling well below it kills the player.
@export var camera_limit_bottom: int = 288
## Seconds of the death animation before the death screen appears.
@export var death_screen_delay: float = 0.7

var _coins_collected: int = 0
var _coins_total: int = 0
var _start_x: float = 0.0
var _furthest_x: float = 0.0
var _death_screen: DeathScreen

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


func _physics_process(_delta: float) -> void:
	if _player.is_dead:
		return
	_furthest_x = maxf(_furthest_x, _player.global_position.x)
	if _player.global_position.y > camera_limit_bottom + 48:
		_player.die()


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
	_player.freeze()
	_hud.show_message("Level complete!\n%d / %d coins" % [_coins_collected, _coins_total])


func _on_player_died() -> void:
	total_deaths += 1
	await get_tree().create_timer(death_screen_delay).timeout
	get_tree().paused = true
	_death_screen.open(_coins_collected, _coins_total, get_distance_percent(), total_deaths)


func _on_retry_pressed() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()
