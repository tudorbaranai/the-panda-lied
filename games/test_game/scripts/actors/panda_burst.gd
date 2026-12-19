extends Node2D
## Short-lived, pixel-snapped particles. Each burst stays at its point of impact.
enum Kind { SMOKE, SNOW, SPLASH, BUBBLES, GOLD }
var kind: Kind
var surface: float
var _age := 0.0
var _life := 0.0


func _ready() -> void:
	z_index = 4
	_life = [0.67, 0.40, 0.55, 0.56, 0.49][kind]


func _physics_process(delta: float) -> void:
	_age += delta
	if _age >= _life:
		queue_free()
	else:
		queue_redraw()


func _draw() -> void:
	var t := _age / _life
	match kind:
		Kind.SMOKE:
			# A dark core, then ragged, rising plumes with a sunlit rim.
			for i in 12:
				var a := i * 2.4
				var spread := Vector2(cos(a), sin(a) * 0.65)
				var p := spread * (2 + 23 * t) + Vector2.UP * (14 + i) * t * t
				var r := roundi((7 + i % 4) * minf(1, t * 9) * (1 - smoothstep(0.32, 1.0, t)))
				if r <= 0:
					continue
				_puff(p.round(), r, i)
		Kind.BUBBLES:
			for i in 4:
				var p := Vector2(sin(t * 7 + i * 4) * 3 - i * 3, -t * (17 + i * 3))
				if position.y + p.y >= surface + 4:
					draw_arc(p.round(), 1 if i % 2 else 2, t, TAU, 8, Color("dbffff"))
		_:
			var splash := kind == Kind.SPLASH
			var gold := kind == Kind.GOLD
			for i in 18:
				var u := clampf((t - (i % 5) * 0.035) * 1.25, 0, 1)
				if u <= 0 or u >= 1:
					continue
				var reach := (6 + i * 7 % 17) * (-1 if i % 2 else 1)
				var height := (4 + i * 3 % 9) * (1.8 if splash else 1.0)
				var p := Vector2(reach * u, -4 * height * u * (1 - u))
				if gold:
					p = Vector2.from_angle(i * 2.4) * (7 + 16 * u)
				var tint := Color("78d5ff") if splash else Color("7cb8e4")
				if gold:
					tint = Color("ffbe37")
				var size := 2 if u < 0.6 and i % 3 else 1
				if not gold and size == 2:
					draw_rect(Rect2(p.round() + Vector2.DOWN, Vector2(2, 2)), Color("5890bd"))
				draw_rect(Rect2(p.round(), Vector2.ONE * size), tint if i % 2 else Color.WHITE)


func _puff(p: Vector2, r: int, i: int) -> void:
	var shade := Color("656080") if i % 2 else Color("9087aa")
	var cut := ceilf(r * 0.55)
	draw_rect(Rect2(p - Vector2(r+1, cut+1), Vector2(2*r+2, 2*cut+2)), Color("473d64"))
	draw_rect(Rect2(p - Vector2(cut+1, r+1), Vector2(2*cut+2, 2*r+2)), Color("473d64"))
	draw_rect(Rect2(p - Vector2(r, cut), Vector2(2*r, 2*cut)), shade)
	draw_rect(Rect2(p - Vector2(cut, r), Vector2(2*cut, 2*r)), shade)
	draw_rect(Rect2(p - Vector2(cut, r), Vector2(2*cut, 1)), Color("e1d7ec"))
	if r >= 4:
		draw_rect(Rect2(p - Vector2(r, cut), Vector2(r - cut, 2)), Color("c2b9d7"))
