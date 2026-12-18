extends "res://scripts/actors/transport.gd"
## Only the wings change. The back stays aligned with the edited deck in both poses.
func _physics_process(delta: float) -> void:
	super(delta)
	var pose := int(_time * 6) % 2
	_sprite.frame = 24 + pose
