class_name GoalFlag
extends Area2D
## End of the level. Emits reached once when the player touches it.

signal reached

var _is_reached: bool = false


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if _is_reached or not body is Player or (body as Player).is_dead:
		return
	_is_reached = true
	reached.emit()
