extends Level
## A guide can share a level with a second, less reliable local.
const Shopkeeper := preload("res://scripts/actors/shopkeeper.gd")
const MarketSign := preload("res://scripts/ui/market_sign.gd")
@export var stage_title: String
@onready var _market := get_node_or_null("Market") as Node2D
@onready var _panel = $Wayside
@onready var _hint: Label = $HUD/Hint
var _panda: Panda
var _speakers: Array[TrailGuide] = []


func _ready() -> void:
	super()
	if _market:
		var sign := MarketSign.new(scene_file_path.get_file())
		sign.name = "MarketSign"
		_market.add_child(sign)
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
	preload("res://scripts/ui/touch_controls.gd").install(self, _player)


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
	if price <= 0:
		return
	if actor is Shopkeeper and not _account.hoodie:
		if not GameProgress.purchase(_account, price, {"hoodie": true, "coat_level": scene_file_path}):
			_panel.payment_failed()
			return
		GameProgress.journal.record("hoodie")
		actor.put_on_hoodie()
		SoundEffects.play(&"Coin")
		_panel.show_outfit()
		return
	if actor != _panda or _panda.offer in _account.panda_deals:
		return
	var deals: Array = _account.panda_deals + [_panda.offer]
	if not GameProgress.purchase(_account, price, {"panda_deals": deals}):
		_panel.payment_failed()
		return
	_panel.close()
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


func _physics_process(delta: float) -> void:
	super(delta)
	if _finished or _player.is_dead:
		_hint.text = ""
		return
	var actor := _speaker()
	if actor:
		actor.face_player(_player.global_position.x)
		_hint.text = "[N] Talk to " + actor.speaker
	elif _near(_market):
		_hint.text = "[E] Open the market"
	else:
		_hint.text = ""


func _unhandled_input(event: InputEvent) -> void:
	super(event)
	if _finished or _player.is_dead or not event is InputEventKey or not event.is_pressed() or event.is_echo():
		return
	var target: Node2D = null
	if event.keycode == KEY_N:
		target = _speaker()
	elif event.keycode == KEY_E:
		target = _market
	if interact(target):
		get_viewport().set_input_as_handled()


func interaction_target() -> Node2D:
	var actor := _speaker()
	if actor:
		return actor
	return _market if _near(_market) else null


func interact(target: Node2D) -> bool:
	if not target or _finished or _player.is_dead or get_tree().paused:
		return false
	if target is TrailGuide and target == _speaker():
		_panel.open(_account, target, _player)
	elif target == _market and _near(_market):
		_panel.open(_account)
	else:
		return false
	_hint.text = ""
	return true


func _on_goal_reached() -> void:
	super()
	if next_level.is_empty():
		_hud.show_message("All %d levels clear!" % Campaign.count())
