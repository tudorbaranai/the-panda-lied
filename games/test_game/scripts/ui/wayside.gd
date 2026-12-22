extends CanvasLayer

signal changed
signal accepted(actor: TrailGuide)
signal dance_requested
const SUITS := preload("res://scripts/campaign.gd").SUITS
const LIFE_COST := 15
const SUIT_COST := 30
var _account: Dictionary
@onready var _rows: VBoxContainer = $Center/Paper/Rows
@onready var _message: Label = _rows.get_node("Wallet/Message")
@onready var _back: Button = _rows.get_node("Back")
@onready var _life: Button = _rows.get_node("Life")
@onready var _talk = $Center/Conversation
var _actor: TrailGuide
var performing := false
var _opening := 0
var _buttons: Array[Button] = []


func _ready() -> void:
	hide()
	_buttons.append(_life)
	_life.pressed.connect(_buy_life)
	for i in SUITS.size():
		var button := Button.new()
		button.name = "Suit%d" % i
		_rows.add_child(button)
		_rows.move_child(button, _back.get_index())
		var portrait := AtlasTexture.new()
		portrait.atlas = preload("res://assets/sprites/kenney_pixel_platformer/characters_packed.png")
		portrait.region = Rect2(i * 48 + 4, 4, 16, 16)
		button.icon = portrait
		button.pressed.connect(_choose.bind(i))
		_buttons.append(button)
	_back.pressed.connect(close)
	_talk.leave.connect(close)
	_talk.pay.connect(_accept)
	_talk.dance.connect(_dance)
	_buttons.append(_back)
	MenuButtons.setup(_buttons)


func open(account: Dictionary, actor: TrailGuide = null, player: Player = null) -> void:
	_opening += 1
	var opening := _opening
	_actor = actor
	_account = account
	$Center/Paper.visible = actor == null
	_talk.visible = actor != null
	if actor:
		_talk.begin(actor, account, player)
		_talk.enable_choices(false)
	else:
		_rows.get_node("Title").text = "Market"
		_refresh()
		MenuButtons.set_enabled(_buttons, false)
	get_tree().paused = true
	show()
	SoundEffects.play(&"MenuConfirm")
	await get_tree().create_timer(0.18).timeout
	if not visible or opening != _opening:
		return
	if actor:
		_talk.enable_choices(true)
	else:
		MenuButtons.set_enabled(_buttons, true)
		MenuButtons.focus_quietly(_life)


func _accept() -> void:
	if not visible or not _actor or _actor.price() <= 0:
		return
	accepted.emit(_actor)


func _dance() -> void:
	if visible and _actor:
		performing = true
		hide()
		dance_requested.emit()


func payment_failed() -> void:
	_talk.payment_failed()


func show_outfit() -> void:
	_talk.show_outfit()


func _refresh() -> void:
	_rows.get_node("Wallet/Hearts").display(_account.lives)
	var available := GameProgress.wallet(_account)
	_message.text = "1 coin" if available == 1 else "%d coins" % available
	_life.text = "Extra life    %d coins" % LIFE_COST
	if _account.lives >= GameProgress.MAX_LIVES:
		_life.text = "Hearts full"
	for i in SUITS.size():
		var price := "Wear" if i in _account.owned else "%d coins" % SUIT_COST
		_buttons[i + 1].text = "%s    %s" % [SUITS[i], "Equipped" if i == _account.suit else price]


func _buy_life() -> void:
	if _account.lives >= GameProgress.MAX_LIVES:
		return
	if _buy(LIFE_COST, {"lives": _account.lives + 1}):
		GameProgress.journal.record("heart")


func _choose(index: int) -> void:
	var reward := {"suit": index}
	var price := 0
	if index not in _account.owned:
		price = SUIT_COST
		reward.owned = _account.owned + [index]
	if _buy(price, reward):
		GameProgress.journal.record("suits", _account.owned.size())


func _buy(price: int, reward: Dictionary) -> bool:
	var missing := price - GameProgress.wallet(_account)
	if missing > 0:
		_message.text = "Need 1 more coin" if missing == 1 else "Need %d more coins" % missing
		return false
	if not GameProgress.purchase(_account, price, reward):
		_message.text = "Couldn't save. No charge."
		return false
	_refresh()
	changed.emit()
	return true


func _input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		SoundEffects.play(&"MenuBack")
		close()


func close() -> void:
	performing = false
	_actor = null
	hide()
	get_tree().paused = false


func active_panel_rect() -> Rect2:
	return _talk.get_global_rect() if _talk.visible else $Center/Paper.get_global_rect()
