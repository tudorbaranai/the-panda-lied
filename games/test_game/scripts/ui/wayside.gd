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
	if not visible or not _actor or _actor.price() <= 0 or _account.bank < _actor.price():
		return
	accepted.emit(_actor)


func _dance() -> void:
	if visible and _actor:
		performing = true
		hide()
		dance_requested.emit()


func show_outfit() -> void:
	_talk.show_outfit()


func _refresh() -> void:
	_rows.get_node("Wallet/Hearts").display(_account.lives)
	_message.text = "%d coins" % _account.bank
	_life.text = "Extra life    %d coins" % LIFE_COST
	if _account.lives >= GameProgress.MAX_LIVES:
		_life.text = "Hearts full"
	for i in SUITS.size():
		var price := "Wear" if i in _account.owned else "%d coins" % SUIT_COST
		_buttons[i + 1].text = "%s    %s" % [SUITS[i], "Equipped" if i == _account.suit else price]


func _buy_life() -> void:
	if _account.lives >= GameProgress.MAX_LIVES:
		return
	if _account.bank < LIFE_COST:
		_message.text = "Need %d more coins" % (LIFE_COST - _account.bank)
		return
	_account.bank -= LIFE_COST
	_account.lives += 1
	_save()
	GameProgress.journal.record("heart")


func _choose(index: int) -> void:
	if index not in _account.owned:
		if _account.bank < SUIT_COST:
			_message.text = "Need %d more coins" % (SUIT_COST - _account.bank)
			return
		_account.bank -= SUIT_COST
		_account.owned.append(index)
	_account.suit = index
	_save()
	GameProgress.journal.record("suits", _account.owned.size())


func _save() -> void:
	GameProgress.store_account(_account)
	_refresh()
	changed.emit()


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
