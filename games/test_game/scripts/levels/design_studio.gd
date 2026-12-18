extends Node2D
## Show the complete workbench at native pixel scale in its own preview.
func _ready() -> void:
	get_window().content_scale_size = Vector2i(720, 405)
