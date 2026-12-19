extends Level
## A guide can share a level with a second, less reliable local.
@export var stage_title: String
@onready var _market := get_node_or_null("Market") as Node2D
@onready var _panel = $Wayside
@onready var _hint: Label = $HUD/Hint
var _panda: Panda
var _speakers: Array[TrailGuide] = []


func _ready() -> void:
	super()
	_panel.changed.connect(_refresh)
	_panel.accepted.connect(_pay_panda)
	for child in get_children():
		if child is Panda:
			_panda = child
			if _panda.offer in _account.panda_deals:
				_panda.retire()
		if child is TrailGuide:
			_speakers.append(child)


func _pay_panda() -> void:
	if not _panda or _panda.price() == 0 or _panda.offer in _account.panda_deals or _account.bank < _panda.price():
		return
	_account.bank -= _panda.price()
	_account.panda_deals.append(_panda.offer)
	GameProgress.store_account(_account)
	if _panda.offer == Panda.Offer.STARS:
		_player.enable_trail()
	if _panda.offer == Panda.Offer.SWIMMING:
		_watch_dive()
	_panda.perform()


## Lead the camera towards the landing without taking control away from the player.
func _watch_dive() -> void:
	var camera: Camera2D = _player.get_node("Camera2D")
	var home := camera.position
	var focus := _panda.water - Vector2(100, 80)
	var pan := create_tween().set_trans(Tween.TRANS_SINE)
	pan.tween_method(_frame_lesson.bind(camera, home, focus), 0.0, 1.0, 2.0)
	pan.tween_method(_frame_lesson.bind(camera, home, focus), 1.0, 1.0, 2.8)
	pan.tween_method(_frame_lesson.bind(camera, home, focus), 1.0, 0.0, 0.75)


func _frame_lesson(weight: float, camera: Camera2D, home: Vector2, focus: Vector2) -> void:
	var lead := focus - _player.position - home
	camera.position = home + lead.clamp(Vector2(0, 0), Vector2(134, 105)) * weight


func _refresh() -> void:
	_player.wear(_account.suit)
	_hud.get_node("Hearts").display(_account.lives)


func _near(place: Node2D) -> bool:
	return place != null and _player.global_position.distance_to(place.global_position) < 38.0


func _speaker() -> TrailGuide:
	for actor in _speakers:
		if actor.can_talk_to(_player.global_position):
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
		if actor is Panda:
			_panel.open(_account, actor.pitch(_account.panda_deals), actor.speaker, actor.price())
		else:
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
