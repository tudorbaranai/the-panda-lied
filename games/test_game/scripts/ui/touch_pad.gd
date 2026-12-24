extends Control
## Layout A. The planks are translucent, but the pixel glyphs remain legible.
const UI := preload("res://assets/themes/ui_theme.tres")
const INK := Color("3e4155")
const GLYPHS := {
	"left": ["...#...", "..##...", ".###...", "#######", "#######", "#######", ".###...", "..##...", "...#..."],
	"right": ["...#...", "...##..", "...###.", "#######", "#######", "#######", "...###.", "...##..", "...#..."],
	"jump": ["....#....", "...###...", "..#####..", ".#######.", "#########", "...###...", "...###...", "...###..."],
	"pause": ["##..##", "##..##", "##..##", "##..##", "##..##", "##..##", "##..##"],
}
const REST_ALPHA := 0.68
const ACTIVE_ALPHA := 0.84
var keys: Dictionary[String, Rect2] = {}
var caption := ""
var rotating := false
var _held: Array = []
var _wood: StyleBoxTexture
var _gold: StyleBoxTexture


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	texture_filter = TEXTURE_FILTER_NEAREST
	_wood = UI.get_stylebox("normal", "Button").duplicate()
	_gold = UI.get_stylebox("focus", "Button").duplicate()
	_wood.modulate_color = Color(1, 1, 1, REST_ALPHA)
	_gold.modulate_color = Color(1, 1, 1, ACTIVE_ALPHA)


func layout(view: Vector2, safe: Rect2) -> void:
	size = view
	var left := maxf(24, safe.position.x + 4)
	var right := minf(view.x - 28, safe.end.x - 8)
	var bottom := minf(view.y - 12, safe.end.y - 3)
	keys["left"] = Rect2(left, bottom - 38, 51, 38)
	keys["right"] = Rect2(left + 60, bottom - 38, 51, 38)
	keys["jump"] = Rect2(right - 62, bottom - 53, 62, 51)
	keys["action"] = Rect2(right - 67, bottom - 98, 72, 38)
	keys["pause"] = Rect2(floorf(view.x / 2) - 21, maxf(8, safe.position.y + 2), 42, 34)
	queue_redraw()


func hit(point: Vector2) -> String:
	for key: String in keys:
		if key == "action" and caption.is_empty():
			continue
		# Extend the hit area into unused margins without sharing pixels.
		var area := keys[key].grow(3)
		if key == "pause":
			area = area.grow_individual(0, 2, 0, 2)
		if area.has_point(point):
			return key
	return ""


func show_keys(label: String, held: Array) -> void:
	if label != caption or _held != held:
		caption = label
		_held = held
		queue_redraw()


func _draw() -> void:
	if rotating:
		draw_rect(Rect2(Vector2.ZERO, size), Color("292542ed"))
		# On a portrait display the whole game may scale to half its width.
		# Magnify both text and wood in whole pixels inside the game view.
		var panel := Rect2(Vector2.ZERO, Vector2(108, 50))
		var zoom := maxf(1, floorf((size.x - 20) / panel.size.x))
		draw_set_transform(((size - panel.size * zoom) * 0.5).floor(), 0, Vector2.ONE * zoom)
		UI.get_stylebox("normal", "Button").draw(get_canvas_item(), panel)
		_label(Rect2(0, 6, 108, 20), "Rotate to", false)
		_label(Rect2(0, 24, 108, 20), "landscape", false)
		return
	for key: String in keys:
		if key == "action" and caption.is_empty():
			continue
		var active := key in _held
		var box := _gold if active else _wood
		box.draw(get_canvas_item(), keys[key])
		if key == "action":
			_label(keys[key], caption, active)
		else:
			_glyph(keys[key].get_center(), GLYPHS[key], active)


func _label(rect: Rect2, text: String, active: bool) -> void:
	var font := UI.default_font
	var baseline := (font.get_ascent(16) - font.get_descent(16)) / 2
	var at := Vector2(rect.position.x, roundf(rect.get_center().y + baseline))
	if not active:
		draw_string_outline(font, at, text, HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, 16, 2, INK)
	draw_string(font, at, text, HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, 16, INK if active else Color.WHITE)


func _glyph(center: Vector2, shape: Array, active: bool) -> void:
	var start := (center - Vector2(shape[0].length(), shape.size())).round()
	for outline in [true, false]:
		if active and outline:
			continue
		for y in shape.size():
			for x in shape[y].length():
				if shape[y][x] == "#":
					var pixel := Rect2(start + Vector2(x, y) * 2, Vector2(2, 2))
					draw_rect(pixel.grow(2) if outline else pixel, INK if outline or active else Color.WHITE)
