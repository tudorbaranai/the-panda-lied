extends CanvasLayer

signal changed
signal accepted
const SUITS := ["Mint", "Frost", "Berry", "Honey"]
const LIFE_COST := 15
const SUIT_COST := 30
var _account: Dictionary
@onready var _rows: VBoxContainer = $Center/Paper/Rows
@onready var _message: Label = _rows.get_node("Wallet/Message")
@onready var _back: Button = _rows.get_node("Back")
@onready var _life: Button = _rows.get_node("Life")
@onready var _pay: Button = _rows.get_node("Pay")
@onready var _balance: Label = _rows.get_node("Balance")
var _price := 0
var _opening := 0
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
	_buttons.append(_pay)
	_pay.pressed.connect(_accept)
	_buttons.append(_back)
	MenuButtons.setup(_buttons)


func open(account: Dictionary, advice: String, speaker: String = "", price: int = 0) -> void:
	_opening += 1
	var opening := _opening
	_price = price
	_account = account
	var shop := speaker.is_empty()
	for button in _buttons:
		button.visible = shop or button == _back
	_pay.visible = price > 0
	_balance.visible = price > 0
	_pay.disabled = account.bank < price
	_pay.text = "Pay %d coins" % price
	_back.text = "No thanks" if price > 0 else "Back"
	if price > 0:
		_balance.text = "You have %d coins" % account.bank
		if _pay.disabled:
			_balance.text += "   ·   Need %d more" % (price - account.bank)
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
	if visible and opening == _opening:
		MenuButtons.set_enabled(_buttons, true)
		MenuButtons.focus_quietly(_life if shop else _back)


func _accept() -> void:
	if not visible or _price <= 0 or _account.bank < _price:
		return
	_close()
	accepted.emit()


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
	_price = 0
	hide()
	get_tree().paused = false
