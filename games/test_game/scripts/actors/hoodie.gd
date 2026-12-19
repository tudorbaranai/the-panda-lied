extends Node2D
## Wearable pixel layer. The face, blink and beard come from the original idle frames.
const PALETTE := {
	"#": Color("36364f"), "p": Color("513684"), "v": Color("8952ce"),
	"h": Color("c794ff"), "b": Color("252a48"), "d": Color("47619b"),
	"+": Color("ba641e"), "g": Color("ffbd28"), "*": Color("fff498"),
	"w": Color("fff6df"), "s": Color("89ebf0")
}
# The first row sits three pixels above the original 16 x 18 sprite.
const HOOD := [
	"     #######    ",
	"    #vhhhhh##   ",
	"   #vhvvvvvvv#  ",
	"  #hvvpp#####v# ",
	"  #vvp#     #p# ",
	" #hvvp#      ## ",
	" #vvp#       #  ",
	" #vpp#          ",
	" #pvp#          ",
	" #pppv#         ",
	"  #pvv*         ",
	"  #vvv+g     *# ",
	" #vhvp#*    g+# ",
	" #vvvp#+gg*g+v# ",
	" #vvp#pv+*+vvp# ",
	" #ppp#vv*g*ppp# ",
	"  #p#ppp+g+pp#  ",
	"  ##ddddbbddd#  "
]
const SHOES := ["  #bssb##bssb#  ", "  #wwww##wwwww# ", "  ###### ###### "]
@onready var _actor: AnimatedSprite2D = get_parent()
var _time := 0.0


func _process(delta: float) -> void:
	_time = fmod(_time + delta, 2.4)
	queue_redraw()


func _draw() -> void:
	var bob := 2 if _actor.frame % 2 else 0
	draw_set_transform(Vector2.ZERO, 0, Vector2(-1 if _actor.flip_h else 1, 1))
	for y in HOOD.size() - bob:
		_row(HOOD[y], y - 21 + bob)
	for y in SHOES.size():
		_row(SHOES[y], y - 3)
	if _time < 0.18:
		var glint := Vector2(1, -6 + bob)
		draw_rect(Rect2(glint, Vector2.ONE), Color.WHITE)
		if _time > 0.06 and _time < 0.13:
			draw_rect(Rect2(glint + Vector2.UP, Vector2(1, 3)), Color("fff9b4"))
			draw_rect(Rect2(glint + Vector2.LEFT, Vector2(3, 1)), Color.WHITE)


func _row(pixels: String, y: int) -> void:
	for x in pixels.length():
		if pixels[x] != " ":
			draw_rect(Rect2(x - 8, y, 1, 1), PALETTE[pixels[x]])
