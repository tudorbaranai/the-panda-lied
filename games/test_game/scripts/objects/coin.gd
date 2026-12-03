class_name Coin
extends Area2D
## Collectible coin. The level counts coins through the "coins" group and the collected signal.

signal collected


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if not body is Player:
		return
	set_deferred("monitoring", false)
	collected.emit()
	var tween := create_tween().set_parallel()
	tween.tween_property(self, "position:y", position.y - 12.0, 0.2)
	tween.tween_property(self, "modulate:a", 0.0, 0.2)
	tween.chain().tween_callback(queue_free)
