extends PanelContainer
## Each question is a player line. Keep the remaining choices open after
## the answer so asking a question never spends money or dismisses a guide.
signal leave
signal pay
signal dance

const Panda := preload("res://scripts/actors/panda.gd")
const Shopkeeper := preload("res://scripts/actors/shopkeeper.gd")
const Outfit := preload("res://scripts/actors/hoodie.gd")
@onready var _portrait: AnimatedSprite2D = $Rows/Speaker/Portrait/Sprite
@onready var _speech: VBoxContainer = $Rows/Speaker/Speech
@onready var _questions: VBoxContainer = $Rows/Questions
@onready var _pay: Button = $Rows/Pay
@onready var _dance: Button = $Rows/Dance
@onready var _back: Button = $Rows/Back
var _choices: Array[Button] = []
var _follow_up: Button


func _ready() -> void:
	_back.pressed.connect(leave.emit)
	_pay.pressed.connect(pay.emit)
	_dance.pressed.connect(dance.emit)
	MenuButtons.setup([_pay, _dance, _back])


func begin(actor: TrailGuide, account: Dictionary, player: Player) -> void:
	$Rows/PlayerLine.hide()
	$Rows/PlayerLine/Face.texture = player.get_node("AnimatedSprite2D").sprite_frames.get_frame_texture("idle", 0)
	_portrait.sprite_frames = actor.sprite_frames
	_portrait.material = actor.material
	_portrait.offset = actor.offset
	_portrait.play("idle")
	for item in _portrait.get_children():
		_portrait.remove_child(item)
		item.queue_free()
	if actor is Shopkeeper and actor.dressed:
		_portrait.add_child(Outfit.new())
	_speech.get_node("Header/Title").text = actor.speaker
	_speech.get_node("Message").text = actor.greeting(account)
	var price := actor.price()
	var balance: Label = _speech.get_node("Header/Balance")
	balance.visible = price > 0
	balance.text = "%d coins" % account.bank
	if account.bank < price:
		balance.text = "Need %d more" % (price - account.bank)
	_pay.visible = price > 0
	_pay.disabled = account.bank < price
	_pay.text = ("Pay %d coins" if actor is Panda else "Get a coat.  (%d coins)") % price
	_dance.visible = actor is Panda and actor.offer == Panda.Offer.DEBT
	_back.text = "No thanks." if price else "See you."
	for button in _questions.get_children():
		_questions.remove_child(button)
		button.queue_free()
	_choices.clear()
	_follow_up = null
	var replies := actor.responses()
	for line in replies:
		var button := Button.new()
		button.text = line
		if actor.follow_up and _choices.size() == 1:
			_follow_up = button
			button.hide()
		button.pressed.connect(_answer.bind(button, replies[line]))
		_questions.add_child(button)
		_choices.append(button)
	MenuButtons.setup(_choices)
	_questions.visible = not _choices.is_empty()
	_choices.append_array([_dance, _pay, _back])


func enable_choices(enabled: bool) -> void:
	MenuButtons.set_enabled(_choices, enabled)
	if enabled:
		MenuButtons.focus_quietly(_back if _pay.visible else _first_question())


func _first_question() -> Button:
	for button in _questions.get_children():
		if button.visible:
			return button
	return _back


func _answer(button: Button, answer: String) -> void:
	button.hide()
	if button.get_index() == 0 and _follow_up:
		_follow_up.show()
	_questions.visible = _first_question() != _back
	_reply(button.text, answer)
	MenuButtons.focus_quietly(_first_question())


func show_outfit() -> void:
	_portrait.add_child(Outfit.new())
	_pay.hide()
	_questions.hide()
	_speech.get_node("Header/Balance").hide()
	_reply("I said a coat. What's with the chain?", "The coat was on sale.\nNow quit staring at my shoes.")
	_back.text = "Looking good, Gramps."
	MenuButtons.focus_quietly(_back)


func _reply(line: String, answer: String) -> void:
	$Rows/PlayerLine/Line.text = "You    " + line
	$Rows/PlayerLine.show()
	_speech.get_node("Message").text = answer
