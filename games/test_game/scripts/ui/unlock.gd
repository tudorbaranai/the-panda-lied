extends "res://scripts/ui/journal_art.gd"
## Each scene owns its notices. Only earned progress crosses the flag.
const ENTER := 0.26
const HOLD := 3.0
const EXIT := 0.22
const GAP := 5
const TOP := 32
var _book: GameProgress.Journal
var _cards: Array[Notice] = []
var _wayside
var _message: Label


class Notice:
	var id: String
	var age := 0.0
	var width: int

	func _init(key: String) -> void:
		id = key
		var title: String = GameProgress.Journal.ENTRIES[id][0]
		width = maxi(181, ceili(FONT.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x) + 64)

	func slide() -> float:
		if age < ENTER:
			return pow(1 - age / ENTER, 3)
		return pow(maxf(0, age - ENTER - HOLD) / EXIT, 2)


static func install(scene: Node) -> void:
	var overlay := CanvasLayer.new()
	overlay.name = "Unlocks"
	overlay.layer = 32
	overlay.process_mode = Node.PROCESS_MODE_ALWAYS
	scene.add_child(overlay)
	var banner = load("res://scripts/ui/unlock.gd").new()
	banner._wayside = scene.get_node_or_null("Wayside")
	banner._message = scene.get_node_or_null("HUD/MessageLabel")
	overlay.add_child(banner)


func _ready() -> void:
	name = "Banner"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_book = GameProgress.journal
	hide()


func _exit_tree() -> void:
	_book.pending.clear()


func _process(delta: float) -> void:
	if _cards.is_empty() and _book.pending.is_empty():
		return
	if get_tree().paused and not (_wayside and (_wayside.visible or _wayside.performing)):
		hide()
		return
	for card in _cards:
		card.age += delta
	while not _cards.is_empty() and _cards.front().age >= ENTER + HOLD + EXIT:
		_cards.pop_front()
	var capacity := maxi(1, floori((get_viewport_rect().size.y - TOP) / (51 + GAP)))
	if _cards.size() < capacity and not _book.pending.is_empty():
		SoundEffects.play(&"Unlock")
		while _cards.size() < capacity and not _book.pending.is_empty():
			_cards.append(Notice.new(_book.pending.pop_front()))
	visible = not _cards.is_empty()
	queue_redraw()


func _draw() -> void:
	var right := int(get_viewport_rect().size.x)
	var y := TOP
	var room := right
	if _message and _message.visible and _cards.size() > 1:
		# Keep the middle of the screen clear for the flag result.
		var center := int(get_viewport_rect().size.y / 2)
		for card in _cards:
			if y + 21 > center - 34 and y < center + 34:
				y = center + 34
			_draw_ribbon(card, right, y)
			y += 21 + GAP
		return
	if _wayside and _wayside.visible:
		# Protect the text and choices, even at 480 x 270.
		var bounds: Rect2 = _wayside.active_panel_rect()
		room = right - ceili(bounds.end.x)
		if bounds.position.y >= 24 and _cards.size() == 1:
			_draw_ribbon(_cards[0], right, 1)
			return
	for card in _cards:
		var compact := room < card.width + 12
		var width := mini(132, room - 12) if compact else card.width
		if width < 128:
			width = 32
		var margin := mini(10, (room - width) >> 1)
		var x := right - roundi((width + margin) * (1.0 - card.slide()))
		if width == 32:
			panel(x, y, width, width, GOLD)
			badge(card.id, x + 3, y + 3)
			y += width + GAP
		elif compact:
			panel(x, y, width, 54, PAPER)
			badge(card.id, x + 8, y + 5, false, 1)
			text_at(x + 27, y + 16, "Unlocked!", CARAMEL)
			draw_multiline_string(FONT, Vector2(x + 7, y + 32), _book.ENTRIES[card.id][0],
					HORIZONTAL_ALIGNMENT_LEFT, width - 14, 16, 2, INK)
			y += 54 + GAP
		else:
			panel(x, y + 3, width, 48, INK)
			panel(x, y, width, 48, PAPER)
			panel(x + 6, y + 6, 36, 36, GOLD)
			badge(card.id, x + 11, y + 11)
			text_at(x + 51, y + 19, "Unlocked!", CARAMEL)
			text_at(x + 51, y + 38, _book.ENTRIES[card.id][0])
			y += 51 + GAP


func _draw_ribbon(card: Notice, right: int, y: int) -> void:
	var title: String = _book.ENTRIES[card.id][0]
	var width := ceili(FONT.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x) + 106
	var x := right - roundi((width + 6) * (1.0 - card.slide()))
	panel(x, y, width, 21, PAPER)
	badge(card.id, x + 5, y + 4, false, 1)
	text_at(x + 22, y + 14, "Unlocked!", CARAMEL)
	text_at(x + 98, y + 14, title)
