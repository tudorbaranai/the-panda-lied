class_name Level
extends Node2D
## Wires a level together: coin count, goal, death and restart, camera limits.

## Lowest y (in pixels) the camera shows. Falling well below it kills the player.
@export var camera_limit_bottom: int = 288
@export var restart_delay: float = 1.0

var _coins_collected: int = 0
var _coins_total: int = 0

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


func _physics_process(_delta: float) -> void:
	if _player.global_position.y > camera_limit_bottom + 48:
		_player.die()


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
	await get_tree().create_timer(restart_delay).timeout
	get_tree().reload_current_scene()
