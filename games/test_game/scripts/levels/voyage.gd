extends Level
## Guides and markets in the second part of the campaign.

@export var stage_title: String
@export_multiline var advice: String
@onready var _market := get_node_or_null("Market") as Node2D
@onready var _guide := get_node_or_null("Guide") as Sprite2D
@onready var _panel = $Wayside
@onready var _hint: Label = $HUD/Hint


func _ready() -> void:
	super()
	_panel.changed.connect(_refresh)


func _refresh() -> void:
	_player.wear(_account.suit)
	_hud.get_node("Hearts").display(_account.lives)


func _near(place: Node2D) -> bool:
	return place != null and _player.global_position.distance_to(place.global_position) < 38.0


func _physics_process(delta: float) -> void:
	super(delta)
	if _guide:
		_guide.offset.y = 3.0 * cos(_time_seconds * 4.0)
		_guide.frame = 13 + int(_time_seconds * 2.0) % 2
		_guide.flip_h = _player.position.x > _guide.position.x
	_hint.text = ""
	if _finished or _player.is_dead:
		return
	if _near(_guide):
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


func _on_goal_reached() -> void:
	super()
	if next_level.is_empty():
		_hud.show_message("All 10 levels clear!")
