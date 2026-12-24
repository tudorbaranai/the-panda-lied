class_name Level
extends Node2D
## Wires a level together: coin count, goal, death screen, pause menu, options,
## the way back to the main menu, camera limits, screen shake, music and sound effects.

const Campaign := preload("res://scripts/campaign.gd")
const Slide := preload("res://scripts/ui/scene_slide.gd")
const Panda := preload("res://scripts/actors/panda.gd")
const WATER_TILES := [Vector2i(13, 1), Vector2i(13, 3), Vector2i(14, 3)]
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
## Optional override. Numbered maps advance in sequence, then return to the menu.
@export_file("*.tscn") var next_level: String = ""
## Seconds "Level complete!" stays on screen before the next level starts.
@export var next_level_delay: float = 2.0
## Stop above the highest landing, inside the last painted row of pipes and ropes.
@export var camera_limit_top: int = -234
## Lowest y (in pixels) the camera shows. Falling well below it kills the player.
@export var camera_limit_bottom: int = 288
## Delay before respawning or showing the end of the run.
@export var death_screen_delay: float = 0.7

@export_group("Screen shake")
## Largest camera jump in pixels when the player stomps an enemy (if Screen shake is on).
@export var stomp_shake_strength: float = 3.0
## Seconds the stomp shake lasts, fading out.
@export var stomp_shake_duration: float = 0.25

var _water_layers: Array[TileMapLayer] = []
var _account: Dictionary
var _game_over := false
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
	var stage := Campaign.number(scene_file_path)
	if stage > 0 and next_level.is_empty() and stage < Campaign.count():
		next_level = Campaign.MAP % (stage + 1)
	_account = GameProgress.account()
	# Relaunching before the first flag must not turn a lost heart into a clean run.
	if _account.lives < GameProgress.MAX_LIVES:
		GameProgress.journal.lose_heart()
	_hud.get_node("Hearts").display(_account.lives)
	_player.wear(_account.suit)
	if Panda.Offer.STARS in _account.panda_deals and not _account.trail_spent:
		_player.enable_trail()
	GameSettings.load_once()
	PixelScreen.watch(get_window())
	SoundEffects.start(get_tree())
	Music.start(get_tree())
	Music.play(music)
	for node in get_tree().get_nodes_in_group("coins"):
		var coin := node as Coin
		_coins_total += 1
		# Keep the same total on retry. A pickup that paid for something
		# stays collected on this map, even if the player quit and returned.
		var id := scene_file_path + "/" + str(get_path_to(coin))
		if id in _account.spent:
			_coins_collected += 1
			coin.queue_free()
		else:
			coin.collected.connect(_on_coin_collected.bind(id), CONNECT_ONE_SHOT)
	_hud.set_coins(_coins_collected, _coins_total)
	_goal.reached.connect(_on_goal_reached)
	_player.died.connect(_on_player_died)
	_player.stomped.connect(_on_player_stomped)
	_player.landed.connect(_on_landing)
	preload("res://scripts/ui/unlock.gd").install(self)
	_player.jumped.connect(SoundEffects.play.bind(&"Jump"))
	# Lakes can be painted across several layers, including Terrain at the quay.
	for layer in get_children():
		if layer is TileMapLayer and layer.is_visible_in_tree() and layer.tile_set == _terrain.tile_set:
			for tile in WATER_TILES:
				if not layer.get_used_cells_by_id(0, tile).is_empty():
					_water_layers.append(layer)
					break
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
	elif _touches_water():
		_player.drown()


func _touches_water() -> bool:
	for layer in _water_layers:
		for dx in [-5, 5]:
			var foot := _player.global_position + Vector2(dx, -2)
			var cell := layer.local_to_map(layer.to_local(foot))
			if layer.get_cell_source_id(cell) == 0 and layer.get_cell_atlas_coords(cell) in WATER_TILES:
				return true
	return false


# The level is pausable, so this never runs while paused: the pause menu handles Esc then.
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and try_pause():
		get_viewport().set_input_as_handled()


func try_pause() -> bool:
	if get_tree().paused or _player.is_dead or _finished:
		return false
	get_tree().paused = true
	_pause_menu.open(get_progress())
	return true


## Everything the menus show about this level so far.
func get_progress() -> LevelProgress:
	var progress := LevelProgress.new()
	progress.coins = _coins_collected
	progress.wallet = GameProgress.wallet(_account)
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
	camera.limit_top = camera_limit_top
	camera.limit_bottom = camera_limit_bottom
	# Extend repeating strips when a painted margin moves the left limit
	# past the original sky. Keep the texture aligned in world space.
	var background := $Background as Parallax2D
	for child in background.get_children():
		var strip := child as Sprite2D
		if strip == null or not strip.region_enabled or strip.centered or strip.texture_repeat != CanvasItem.TEXTURE_REPEAT_ENABLED:
			continue
		var left := floorf(camera.limit_left * background.scroll_scale.x)
		if strip.position.x > left:
			var pad := (strip.position.x - left) / strip.scale.x
			strip.position.x = left
			strip.region_rect = strip.region_rect.grow_side(SIDE_LEFT, pad)
	camera.reset_smoothing()


func _on_coin_collected(id: String) -> void:
	if _finished or _player.is_dead:
		return
	_account.pickups.append(id)
	_coins_collected += 1
	SoundEffects.play(&"Coin")
	_hud.set_coins(_coins_collected, _coins_total)


func _on_goal_reached() -> void:
	if _finished or _player.is_dead:
		return
	_finished = true
	SoundEffects.play(&"Goal")
	_player.freeze()
	_hud.show_message("Level complete!\n%d / %d coins" % [_coins_collected, _coins_total])
	var stage := Campaign.number(scene_file_path)
	GameProgress.journal.flag(stage, _coins_total > 0 and _coins_collected == _coins_total, _player.has_node("StarTrail"))
	GameProgress.save_level(next_level, _account.pickups.size())  # Only the unspent portion reaches the next map.
	# Connected, not awaited: the connection goes away with the level if it is freed first.
	get_tree().create_timer(maxf(0, next_level_delay - Slide.DURATION)).timeout.connect(_advance)


func _advance() -> void:
	Slide.new().start(get_tree(), true, _go_to_next_level, true)


## The next level, or the main menu after the last one.
func _go_to_next_level() -> void:
	get_tree().change_scene_to_file(MAIN_MENU_PATH if next_level.is_empty() else next_level)


func _on_player_died() -> void:
	total_deaths += 1
	SoundEffects.play(&"Death")
	GameProgress.journal.lose_heart()
	_account.lives -= 1
	if _player.has_node("StarTrail"):
		_player.get_node("StarTrail").queue_free()
		_account.trail_spent = true
	_hud.get_node("Hearts").display(_account.lives)
	_game_over = _account.lives == 0
	if _game_over:
		GameProgress.game_over()
	elif GameProgress.store_account(_account) != OK:
		push_error("Could not save remaining hearts.")
	await get_tree().create_timer(maxf(0, death_screen_delay - Slide.DURATION), false).timeout
	Slide.new().start(get_tree(), false, _respawn, not _game_over)


func _respawn() -> void:
	if not _game_over:
		get_tree().reload_current_scene()
		return
	get_tree().paused = true
	_death_screen.open(get_progress())


func _on_landing(contact: KinematicCollision2D) -> void:
	var floor_node := contact.get_collider()
	if floor_node is TileMapLayer:
		var tiles := floor_node as TileMapLayer
		# A merged physics body can represent many cells. Sample inside
		# the actual surface, including landings on the lip of a cloud.
		var point := contact.get_position() - contact.get_normal() * 2.0
		var cell := tiles.local_to_map(tiles.to_local(point))
		var uv := tiles.get_cell_atlas_coords(cell)
		match tiles.get_cell_source_id(cell):
			0:
				if uv.y == 7 and uv.x in [13, 14, 15, 16]:
					GameProgress.journal.land_on_cloud()
			2:
				if uv.y == 4 and uv.x in [8, 9, 10]:
					GameProgress.journal.land_on_cloud()
	elif floor_node is AnimatableBody2D:
		match floor_node.scene_file_path.get_file():
			"ferry.tscn":
				GameProgress.journal.record("ferry")
			"transport_bat.tscn":
				GameProgress.journal.record("bat")


func _on_player_stomped(walker: EnemyWalker) -> void:
	GameProgress.journal.stomp(scene_file_path + "/" + str(get_path_to(walker)))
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
	if _game_over:
		get_tree().change_scene_to_file(Campaign.FIRST)
	else:
		get_tree().reload_current_scene()


func _on_menu_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(MAIN_MENU_PATH)
