extends Level
## A guide can share a level with a second, less reliable local.
const Shopkeeper := preload("res://scripts/actors/shopkeeper.gd")
const MarketSign := preload("res://scripts/ui/market_sign.gd")
@export var stage_title: String
@onready var _market := get_node_or_null("Market") as Node2D
@onready var _panel = $Wayside
@onready var _hint: Label = $HUD/Hint
var _sign: MarketSign
var _panda: Panda
var _nearby: TrailGuide
var _speakers: Array[TrailGuide] = []


func _ready() -> void:
	super()
	if _market:
		_sign = MarketSign.new(scene_file_path.get_file())
		_sign.name = "MarketSign"
		_market.add_child(_sign)
	_panel.changed.connect(_refresh)
	_panel.accepted.connect(_pay_guide)
	_panel.dance_requested.connect(_steal_dance)
	for child in get_children():
		if child is Panda:
			_panda = child
			if _panda.offer in _account.panda_deals or (_panda.offer == Panda.Offer.DEBT and _account.outdanced):
				_panda.retire()
		if child is Shopkeeper and _account.hoodie:
			child.put_on_hoodie()
		if child is TrailGuide:
			_speakers.append(child)


func _steal_dance() -> void:
	if _panda and _panda.offer == Panda.Offer.DEBT and not _account.outdanced:
		_account.outdanced = true
		GameProgress.store_account(_account)
		_hint.text = ""
		GameProgress.journal.record("dance")
		await _panda.outdanced(_player)
	_panel.close()


func _pay_guide(actor: TrailGuide) -> void:
	var price := actor.price()
	if price <= 0 or _account.bank < price:
		return
	if actor is Shopkeeper and not _account.hoodie:
		_account.bank -= price
		_account.hoodie = true
		_account.coat_level = scene_file_path
		GameProgress.store_account(_account)
		GameProgress.journal.record("hoodie")
		actor.put_on_hoodie()
		SoundEffects.play(&"Coin")
		_panel.show_outfit()
		return
	if actor != _panda or _panda.offer in _account.panda_deals:
		return
	_panel.close()
	_account.bank -= price
	_account.panda_deals.append(_panda.offer)
	GameProgress.store_account(_account)
	GameProgress.journal.record("fool")
	match _panda.offer:
		Panda.Offer.FERRY:
			GameProgress.journal.record("fare")
		Panda.Offer.DEBT:
			GameProgress.journal.record("debt")
		Panda.Offer.SWIMMING:
			GameProgress.journal.record("swim")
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


func _set_speaker(actor: TrailGuide) -> void:
	if actor == _nearby:
		return
	if _nearby is Shopkeeper:
		_nearby.cue.hide()
	_nearby = actor
	_hint.text = ""
	if actor is Shopkeeper:
		actor.cue.show()
	elif actor:
		_hint.text = "[N] Talk to " + actor.speaker


func _physics_process(delta: float) -> void:
	super(delta)
	if _sign:
		_sign.near = not _finished and not _player.is_dead and _near(_market)
	_set_speaker(null if _finished or _player.is_dead else _speaker())
	if _nearby:
		_nearby.face_player(_player.global_position.x)


func _unhandled_input(event: InputEvent) -> void:
	super(event)
	if _finished or _player.is_dead or not event is InputEventKey or not event.is_pressed() or event.is_echo():
		return
	var actor := _speaker()
	if event.keycode == KEY_N and actor:
		_set_speaker(null)
		_panel.open(_account, actor, _player)
	elif event.keycode == KEY_E and _near(_market):
		_set_speaker(null)
		_panel.open(_account)
	else:
		return
	get_viewport().set_input_as_handled()


func _on_goal_reached() -> void:
	super()
	if next_level.is_empty():
		_hud.show_message("All %d levels clear!" % Campaign.count())
