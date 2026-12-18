extends Area2D

@export var lift := 60.0
@export var period := 3.0
var _time := 0.0
@onready var _bottom := position.y


func _ready() -> void:
	body_entered.connect(func(body: Node2D) -> void:
		if body is Player:
			body.die()
	)


func _physics_process(delta: float) -> void:
	_time += delta
	position.y = _bottom - lift * (1.0 - cos(TAU * _time / period)) * 0.5
	$Wheel.rotation += delta * 4.0
