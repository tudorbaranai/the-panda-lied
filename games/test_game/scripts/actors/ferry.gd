extends "res://scripts/actors/transport.gd"
## Keep the open-eyed shell still. Only the feet alternate below the waterline.
@export_range(0.5, 4.0, 0.1) var stroke_seconds := 1.6
const FEET := [-14, -6, 8, 16]
var _stroke := 0


func _physics_process(delta: float) -> void:
	super(delta)
	var step := roundi(sin(_time * TAU / stroke_seconds))
	if step != _stroke:
		_stroke = step
		queue_redraw()


func _draw() -> void:
	for leg in FEET.size():
		var reach := _stroke if leg % 2 == 0 else -_stroke
		var x: int = FEET[leg]
		draw_rect(Rect2(x - 2, 39, 4, 5 + reach), Color("46425e"))
		draw_rect(Rect2(x - 3 + reach * 2, 42 + reach, 6, 3), Color("46425e"))
