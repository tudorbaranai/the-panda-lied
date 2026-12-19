extends TrailGuide

const Outfit := preload("res://scripts/actors/hoodie.gd")
const PRICE := 10
@export_multiline var clothes_request: String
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


func responses() -> Dictionary[String, String]:
	if not dressed:
		return replies
	var lines := replies.duplicate()
	lines["Is that real gold?"] = "Bite it and find out.\nUse your own teeth. Mine come out."
	return lines
