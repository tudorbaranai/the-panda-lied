extends Level
## Stages beyond the original lake. Checkpoint revives keep collected
## coins and defeated enemies. A normal retry starts the whole stage fresh.

@export var stage_title: String
@export_multiline var advice: String
var _account: Dictionary
var _checkpoint := false
@onready var _market := get_node_or_null("Market") as Node2D
@onready var _guide: Sprite2D = $Guide
@onready var _beacon: Sprite2D = $Beacon
@onready var _panel = $Wayside
@onready var _status: Label = $HUD/Status
@onready var _hint: Label = $HUD/Hint


func _ready() -> void:
	super()
	_account = GameProgress.account()
	_panel.changed.connect(_refresh)
	_refresh()


func _refresh() -> void:
	_player.wear(_account.suit)
	_status.text = "%s    Bank %d    Lives %d" % [stage_title, _account.bank, _account.lives]


func _near(place: Node2D) -> bool:
	return place != null and _player.global_position.distance_to(place.global_position) < 38.0


func _physics_process(delta: float) -> void:
	super(delta)
	_guide.frame = 13 + int(_time_seconds * 2.0) % 2
	_guide.flip_h = _player.position.x > _guide.position.x
	_hint.text = ""
	if _finished or _player.is_dead:
		return
	var feet := _player.position
	# Match the visible wave crest, checking both sides of the player's feet.
	for dx: int in [-5, 5]:
		var cell := $Decorations.local_to_map(feet + Vector2(dx, -2)) as Vector2i
		var tile: Vector2i = $Decorations.get_cell_atlas_coords(cell)
		if tile in [Vector2i(13, 1), Vector2i(13, 3), Vector2i(14, 3)]:
			_player.die()
			return
	if _player.position.x >= _beacon.position.x and not _checkpoint:
		_checkpoint = true
		_beacon.frame = 44
		SoundEffects.play(&"Coin")
	if _near(_beacon):
		_hint.text = "Extra life checkpoint"
	elif _near(_guide):
		_hint.text = "[N] Talk to Pip"
	elif _near(_market):
		_hint.text = "[E] Market"


func _unhandled_input(event: InputEvent) -> void:
	super(event)
	if _finished or _player.is_dead or not event is InputEventKey or not event.is_pressed() or event.is_echo():
		return
	if event.keycode == KEY_N and _near(_guide):
		_panel.open(_account, advice)
	elif event.keycode == KEY_E and _near(_market):
		_panel.open(_account, "")
	else:
		return
	get_viewport().set_input_as_handled()


func _use_extra_life() -> bool:
	if not _checkpoint or _account.lives < 1:
		return false
	_account.lives -= 1
	GameProgress.store_account(_account)
	_player.revive(_beacon.position + Vector2(0, 9))
	_refresh()
	return true


func _on_goal_reached() -> void:
	super()
	if next_level.is_empty():
		_hud.show_message("All 10 levels clear!\n%d coins banked" % GameProgress.account().bank)
