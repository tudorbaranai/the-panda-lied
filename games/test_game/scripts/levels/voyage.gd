extends Level
## A guide can share a level with a second, less reliable local.
@export var stage_title: String
@onready var _market := get_node_or_null("Market") as Node2D
@onready var _panel = $Wayside
@onready var _hint: Label = $HUD/Hint
var _speakers: Array[TrailGuide] = []


func _ready() -> void:
	super()
	_panel.changed.connect(_refresh)
	for child in get_children():
		if child is TrailGuide:
			_speakers.append(child)


func _refresh() -> void:
	_player.wear(_account.suit)
	_hud.get_node("Hearts").display(_account.lives)


func _near(place: Node2D) -> bool:
	return place != null and _player.global_position.distance_to(place.global_position) < 38.0


func _speaker() -> TrailGuide:
	for actor in _speakers:
		if _near(actor):
			return actor
		if actor.talk_offset != Vector2.ZERO and _player.global_position.distance_to(actor.to_global(actor.talk_offset)) < 38.0:
			return actor
	return null


func _physics_process(delta: float) -> void:
	super(delta)
	_hint.text = ""
	if _finished or _player.is_dead:
		return
	var actor := _speaker()
	if actor:
		actor.face_player(_player.global_position.x)
		_hint.text = "[N] Talk to " + actor.speaker
	if _near(_market):
		_hint.text += "   [E] Market" if actor else "[E] Market"


func _unhandled_input(event: InputEvent) -> void:
	super(event)
	if _finished or _player.is_dead or not event is InputEventKey or not event.is_pressed() or event.is_echo():
		return
	var actor := _speaker()
	if event.keycode == KEY_N and actor:
		_panel.open(_account, actor.advice, actor.speaker)
	elif event.keycode == KEY_E and _near(_market):
		_panel.open(_account, "")
	else:
		return
	get_viewport().set_input_as_handled()


func _on_goal_reached() -> void:
	super()
	if next_level.is_empty():
		_hud.show_message("All 10 levels clear!")
