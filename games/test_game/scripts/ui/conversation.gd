extends PanelContainer
## Each question is a player line. Keep the remaining choices open after
## the answer so asking a question never spends money or dismisses a guide.
signal leave
signal pay
signal dance

const Panda := preload("res://scripts/actors/panda.gd")
const Shopkeeper := preload("res://scripts/actors/shopkeeper.gd")
const Outfit := preload("res://scripts/actors/hoodie.gd")
@onready var _face: AnimatedSprite2D = $Rows/PlayerLine/Portrait/Sprite
@onready var _portrait: AnimatedSprite2D = $Rows/Speaker/Portrait/Sprite
@onready var _speech: VBoxContainer = $Rows/Speaker/Speech
@onready var _questions: VBoxContainer = $Rows/Questions
@onready var _pay: Button = $Rows/Pay
@onready var _dance: Button = $Rows/Dance
@onready var _back: Button = $Rows/Back
var _choices: Array[Button] = []
var _follow_up: Button
var _actor: TrailGuide
var _account: Dictionary
var _topic_prefix: String


func _ready() -> void:
	_back.pressed.connect(leave.emit)
	_pay.pressed.connect(_try_payment)
	_dance.pressed.connect(dance.emit)
	MenuButtons.setup([_pay, _dance, _back])
	var player_line: HBoxContainer = $Rows/PlayerLine
	player_line.move_child(_face.get_parent(), 1)
	var title: Label = $Rows/PlayerLine/Speech/Header/Title
	title.text = "You"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	$Rows/PlayerLine/Speech/Message.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_face.scale = Vector2(2, 2)
	_face.position.y = 58
	_face.offset = Vector2(0, -12)
	_face.flip_h = false
	# The suit has one idle frame. Give the helmet a gentle breathing motion.
	var breath := create_tween().set_loops().set_trans(Tween.TRANS_SINE)
	breath.tween_property(_face, "position:y", 56.0, 0.8)
	breath.tween_property(_face, "position:y", 58.0, 0.8)


func begin(actor: TrailGuide, account: Dictionary, player: Player) -> void:
	$Rows/PlayerLine.hide()
	_actor = actor
	_account = account
	_topic_prefix = actor.get_parent().scene_file_path + "/" + str(actor.name) + "/"
	_face.sprite_frames = player.get_node("AnimatedSprite2D").sprite_frames
	_face.play("idle")
	_portrait.sprite_frames = actor.sprite_frames
	_portrait.material = actor.material
	_portrait.position.y = 61
	_portrait.offset = actor.offset
	_portrait.play("idle")
	for item in _portrait.get_children():
		_portrait.remove_child(item)
		item.queue_free()
	if actor is Shopkeeper and actor.dressed:
		_dress_portrait()
	_speech.get_node("Header/Title").text = actor.speaker
	_speech.get_node("Message").text = actor.greeting(account)
	var price := actor.price()
	var balance: Label = _speech.get_node("Header/Balance")
	balance.visible = price > 0
	var available := GameProgress.wallet(account)
	balance.text = "%d coins" % available if available >= price else "Need %d more" % (price - available)
	_pay.visible = price > 0
	_pay.text = ("Pay %d coins" if actor is Panda else "Get a coat.  (%d coins)") % price
	_dance.visible = actor is Panda and actor.offer == Panda.Offer.DEBT
	_back.text = "No thanks." if price else "See you."
	_load_questions()


func _try_payment() -> void:
	if GameProgress.wallet(_account) < _actor.price():
		_reply("Here. Count it.", _actor.shortfall_reply)
		return
	pay.emit()


func payment_failed() -> void:
	_speech.get_node("Message").text = "Couldn't save. No charge."


func _load_questions() -> void:
	for button in _questions.get_children():
		_questions.remove_child(button)
		button.queue_free()
	_choices.clear()
	_follow_up = null
	var replies := _actor.responses(_account)
	var chain := _actor.follow_up and replies.size() >= 2
	var lines := replies.keys()
	var first := str(lines[0]) if chain else ""
	for line in lines:
		if GameProgress.asked(_topic_prefix + line):
			continue
		var button := Button.new()
		button.text = line
		if chain and line == lines[1]:
			_follow_up = button
			button.visible = GameProgress.asked(_topic_prefix + first)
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
	GameProgress.remember(_topic_prefix + button.text)
	if _actor is Panda and _actor.offer == Panda.Offer.DEBT and button == _follow_up:
		GameProgress.journal.record("cards")
	button.hide()
	if button.get_index() == 0 and _follow_up:
		_follow_up.show()
	_questions.visible = _first_question() != _back
	_reply(button.text, answer)
	MenuButtons.focus_quietly(_first_question())


func _dress_portrait() -> void:
	_portrait.position.y = 63
	_portrait.add_child(Outfit.new())


func show_outfit() -> void:
	_dress_portrait()
	_pay.hide()
	_load_questions()
	_speech.get_node("Header/Balance").hide()
	_reply("I said a coat. What's with the chain?", "The coat was on sale.\nNow quit staring at my shoes.")
	_back.text = "Looking good, Gramps."
	MenuButtons.focus_quietly(_back)


func _reply(line: String, answer: String) -> void:
	$Rows/PlayerLine/Speech/Message.text = line
	$Rows/PlayerLine.show()
	_speech.get_node("Message").text = answer
