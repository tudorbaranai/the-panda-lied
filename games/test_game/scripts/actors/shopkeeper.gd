extends TrailGuide

const Outfit := preload("res://scripts/actors/hoodie.gd")
const PRICE := 10
@export_multiline var clothes_request: String
const GOLD := "Is that real gold?"
@export_multiline var trail_question: String
@export_multiline var trail_answer: String
var dressed := false
@onready var cue := TalkKey.new()


func _ready() -> void:
	cue.hide()
	cue.z_index = 6
	add_child(cue)


## Match the menu plank, with a small pixel N that clears all four nails.
class TalkKey extends Node2D:
	const THEME := preload("res://assets/themes/ui_theme.tres")

	func _draw() -> void:
		draw_style_box(THEME.get_stylebox("normal", "Button"), Rect2(-7, -41, 15, 14))
		var ink := THEME.get_color("font_outline_color", "Button")
		var white := THEME.get_color("font_color", "Button")
		for color in [ink, white]:
			var edge := 1 if color == ink else 0
			for x in [-2, 2]:
				draw_rect(Rect2(x, -37, 1, 7).grow(edge), color)
			for i in 3:
				draw_rect(Rect2(i - 1, i - 35, 1, 2).grow(edge), color)


func put_on_hoodie() -> void:
	if dressed:
		return
	dressed = true
	add_child(Outfit.new())


func greeting(_account: Dictionary) -> String:
	if price() > 0:
		return advice + "\n" + clothes_request
	return advice


func price() -> int:
	return PRICE if not dressed and not clothes_request.is_empty() else 0


func responses(account: Dictionary) -> Dictionary[String, String]:
	var lines := replies.duplicate()
	if dressed and account.coat_level == get_parent().scene_file_path:
		lines[GOLD] = "Bite it and find out.\nUse your own teeth. Mine come out."
	if not trail_question.is_empty() and get_parent().has_node("Player/StarTrail"):
		lines[trail_question] = trail_answer
	return lines
