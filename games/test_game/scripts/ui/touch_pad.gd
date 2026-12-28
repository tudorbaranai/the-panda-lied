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
const LANDSCAPE := preload("res://assets/sprites/ui/beacon_bay.png")
const WORDMARK := preload("res://assets/sprites/ui/wordmark.png")
const MOVE := Vector2(66, 54)
const MOVE_GAP := 18
const THUMB_PADDING := 14
const INNER_PADDING := 8
const OUTLINE := 2
const REST_ALPHA := 0.68
const PRESSED_TINT := Color(0.76, 0.69, 0.62, 0.93)
const JUMP := Vector2(62, 51)
const ACTION_HEIGHT := 38
const ACTION_GAP := 7
var keys: Dictionary[String, Rect2] = {}
var caption := ""
var rotating := false
var _held: Array = []
var _wood: StyleBoxTexture
var _pressed_wood: StyleBoxTexture


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	texture_filter = TEXTURE_FILTER_NEAREST
	_wood = UI.get_stylebox("normal", "Button").duplicate()
	_pressed_wood = _wood.duplicate()
	_wood.modulate_color = Color(1, 1, 1, REST_ALPHA)
	_pressed_wood.modulate_color = PRESSED_TINT


func protect_player(center: Vector2) -> void:
	if not material:
		var visibility := ShaderMaterial.new()
		visibility.shader = preload("res://assets/shaders/touch_visibility.gdshader")
		material = visibility
	material.set_shader_parameter(&"player_center", center)


func layout(view: Vector2, safe: Rect2) -> void:
	size = view
	# Keep the two thumb groups at the visible corners as browser chrome
	# changes. Coordinates are in the same logical units as every touch.
	var left := safe.position.x + 6
	var right := safe.end.x - 12
	var bottom := safe.end.y - 12
	# A cutout changes the origin once. Both planks scale with the viewport.
	var origin := Vector2(left, bottom - MOVE.y)
	keys["left"] = Rect2(origin, MOVE)
	keys["right"] = Rect2(origin + Vector2(MOVE.x + MOVE_GAP, 0), MOVE)
	var jump := Rect2(Vector2(right, bottom) - JUMP, JUMP)
	keys["jump"] = jump
	keys["action"] = Rect2(jump.position - Vector2(0, ACTION_HEIGHT + ACTION_GAP), Vector2(JUMP.x, ACTION_HEIGHT))
	keys["pause"] = Rect2(floorf(safe.get_center().x) - 21, safe.position.y + 8, 42, 34)
	queue_redraw()


func hit(point: Vector2) -> String:
	for key: String in keys:
		if key == "action" and caption.is_empty():
			continue
		var area := keys[key]
		# Reach the lower edge and forgive high taps. Preserve a narrow
		# neutral strip for reversals and never borrow space from Talk/Shop.
		match key:
			"left":
				area = area.grow_individual(THUMB_PADDING, THUMB_PADDING, INNER_PADDING, size.y - area.end.y)
			"right":
				area = area.grow_individual(INNER_PADDING, THUMB_PADDING, THUMB_PADDING, size.y - area.end.y)
			"jump":
				var above := THUMB_PADDING if caption.is_empty() else 3
				area = area.grow_individual(THUMB_PADDING, above, THUMB_PADDING, size.y - area.end.y)
			"pause":
				area = area.grow_individual(3, 5, 3, 5)
			_:
				area = area.grow(3)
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
		_draw_rotation()
		return
	for key: String in keys:
		if key == "action" and caption.is_empty():
			continue
		var active := key in _held
		var box := _pressed_wood if active else _wood
		box.draw(get_canvas_item(), keys[key])
		if key == "action":
			_label(keys[key], caption, true)
		else:
			_glyph(keys[key].get_center(), GLYPHS[key], 3 if key in ["left", "right"] else 2)


func _draw_rotation() -> void:
	# Use the title art and a pixel phone silhouette even when a run is paused.
	var factor := maxf(size.x / LANDSCAPE.get_width(), size.y / LANDSCAPE.get_height())
	var sky := LANDSCAPE.get_size() * factor
	draw_texture_rect(LANDSCAPE, Rect2((size - sky) * 0.5, sky), false)
	draw_rect(Rect2(Vector2.ZERO, size), Color("25203eb8"))
	var zoom := maxf(1, floorf(minf(size.x / 214, size.y / 244)))
	draw_set_transform((size * 0.5).floor(), 0, Vector2.ONE * zoom)
	draw_texture(WORDMARK, Vector2(-96, -116))
	# Upright phone, curved arrow, landscape phone with a miniature game screen.
	_phone(Rect2(-58, -4, 31, 53))
	_phone(Rect2(7, 28, 59, 33))
	var gold := Color("ffcb43")
	for step in [Rect2(-20, 2, 26, 4), Rect2(6, 5, 6, 5), Rect2(10, 9, 5, 4)]:
		draw_rect(step, gold)
	for i in 5:
		draw_rect(Rect2(5 + i * 2, 12 + i * 2, 18 - 4 * i, 2), gold)
	var plank := Rect2(-88, 76, 176, 30)
	UI.get_stylebox("normal", "Button").draw(get_canvas_item(), plank)
	_label(plank, "Rotate to play")


func _phone(rect: Rect2) -> void:
	draw_rect(rect.grow(2), INK)
	draw_rect(rect, Color("fceaca"))
	draw_texture_rect(LANDSCAPE, rect.grow(-4), false)


func _label(rect: Rect2, text: String, match_arrows := false) -> void:
	var font := UI.default_font
	var baseline := (font.get_ascent(16) - font.get_descent(16)) / 2
	var at := Vector2(rect.position.x, roundf(rect.get_center().y + baseline))
	if match_arrows:
		# Stamp the pixel font like the arrows. A wider font stroke alone
		# leaves holes next to thin stems at this small size.
		for y in range(-OUTLINE, OUTLINE + 1):
			for x in range(-OUTLINE, OUTLINE + 1):
				draw_string(font, at + Vector2(x, y), text, HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, 16, INK)
	else:
		draw_string_outline(font, at, text, HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, 16, 2, INK)
	draw_string(font, at, text, HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, 16, Color.WHITE)


func _glyph(center: Vector2, shape: Array, scale_px: int) -> void:
	var start := (center - Vector2(shape[0].length(), shape.size()) * scale_px * 0.5).round()
	for outline in [true, false]:
		for y in shape.size():
			for x in shape[y].length():
				if shape[y][x] == "#":
					var pixel := Rect2(start + Vector2(x, y) * scale_px, Vector2.ONE * scale_px)
					draw_rect(pixel.grow(OUTLINE) if outline else pixel, INK if outline else Color.WHITE)
