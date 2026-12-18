extends CanvasLayer

signal changed
const SUITS := ["Mint", "Frost", "Berry", "Honey"]
const LIFE_COST := 10
const SUIT_COST := 20
var _account: Dictionary
@onready var _rows: VBoxContainer = $Center/Paper/Rows
@onready var _message: Label = _rows.get_node("Wallet/Message")
@onready var _back: Button = _rows.get_node("Back")
@onready var _life: Button = _rows.get_node("Life")
var _buttons: Array[Button] = []


func _ready() -> void:
	hide()
	_buttons.append(_life)
	_life.pressed.connect(_buy_life)
	for i in SUITS.size():
		var button := _rows.get_node("Suit%d" % i) as Button
		var portrait := AtlasTexture.new()
		portrait.atlas = preload("res://assets/sprites/kenney_pixel_platformer/characters_packed.png")
		portrait.region = Rect2(i * 48 + 4, 4, 16, 16)
		button.icon = portrait
		button.pressed.connect(_choose.bind(i))
		_buttons.append(button)
	_back.pressed.connect(_close)
	_buttons.append(_back)
	MenuButtons.setup(_buttons)


func open(account: Dictionary, advice: String, speaker: String = "") -> void:
	_account = account
	var shop := speaker.is_empty()
	for button in _buttons:
		button.visible = shop or button == _back
	_rows.get_node("Title").text = "Market" if shop else speaker
	_refresh()
	_rows.get_node("Wallet/Hearts").visible = shop
	if not shop:
		_message.text = advice
	get_tree().paused = true
	show()
	SoundEffects.play(&"MenuConfirm")
	MenuButtons.set_enabled(_buttons, false)
	await get_tree().create_timer(0.18).timeout
	if visible:
		MenuButtons.set_enabled(_buttons, true)
		MenuButtons.focus_quietly(_life if shop else _back)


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


func _choose(index: int) -> void:
	if index not in _account.owned:
		if _account.bank < SUIT_COST:
			_message.text = "Need %d more coins" % (SUIT_COST - _account.bank)
			return
		_account.bank -= SUIT_COST
		_account.owned.append(index)
	_account.suit = index
	_save()


func _save() -> void:
	GameProgress.store_account(_account)
	_refresh()
	changed.emit()


func _input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		SoundEffects.play(&"MenuBack")
		_close()


func _close() -> void:
	hide()
	get_tree().paused = false
