extends TrailGuide

const Outfit := preload("res://scripts/actors/hoodie.gd")
const PRICE := 10
@export_multiline var clothes_request: String
const GOLD := "Is that real gold?"
@export_multiline var trail_question: String
@export_multiline var trail_answer: String
var dressed := false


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
