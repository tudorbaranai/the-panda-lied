extends Node2D
const FONT := preload("res://assets/fonts/yukipixels_bold_pixels/BoldPixels.ttf")
const INK := Color("33344e")
const GOLD := Color("ffc340")
const CREAM := Color("fff3cf")
const RED := Color("d75243")
# Clearance above the orchard tree, rooftop snowman, crane and final greenhouse.
const PLACEMENTS := {
	"level_04.tscn": [Vector2(-10, -81), SIDE_RIGHT],
	"level_06.tscn": [Vector2(0, -101), SIDE_LEFT],
	"level_08.tscn": [Vector2(-18, -68), SIDE_LEFT],
	"level_10.tscn": [Vector2(0, -90), SIDE_LEFT],
}
var near := false
var key_on_right := false
var _time := 0.0


func _init(map_name: String) -> void:
	var placement: Array = PLACEMENTS.get(map_name, [Vector2(0, -80), SIDE_LEFT])
	position = placement[0]
	key_on_right = placement[1] == SIDE_RIGHT
	z_index = 6


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(-35, -10, 70, 25), INK)
	draw_rect(Rect2(-33, -9, 66, 21), CREAM)
	draw_string(FONT, Vector2(-33, 10), "MARKET", HORIZONTAL_ALIGNMENT_CENTER, 66, 16, INK)
	for i in 7:
		var x := -35 + i * 10
		var tint := RED if i % 2 == 0 else CREAM
		draw_rect(Rect2(x - 1, -18, 12, 16), INK)
		draw_rect(Rect2(x, -16, 10, 11), tint)
		draw_rect(Rect2(x + 1, -6, 8, 2), tint.darkened(0.15))
	if near:
		# The orchard has a tree to the left of the awning.
		var x := 39 if key_on_right else -61
		draw_rect(Rect2(x, -9, 22, 22), INK)
		draw_rect(Rect2(x + 2, -7, 18, 18), Color("bd7221"))
		draw_rect(Rect2(x + 2, -7, 18, 15), GOLD)
		draw_string(FONT, Vector2(x + 2, 5), "E", HORIZONTAL_ALIGNMENT_CENTER, 18, 16, INK)
	var tip := 16 + roundi(sin(_time * 3.5) * 2)
	for i in 4:
		draw_rect(Rect2(-8 + i * 2, tip + i * 2, 16 - i * 4, 2), INK)
		if i < 3:
			draw_rect(Rect2(-6 + i * 2, tip + i * 2, 12 - i * 4, 2), GOLD)
