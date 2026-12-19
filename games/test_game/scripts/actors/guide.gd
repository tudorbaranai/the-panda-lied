class_name TrailGuide
extends AnimatedSprite2D
## The scene origin is the point where the feet meet the ground.
## Point on the path from which the player can talk to a perched guide.
@export var talk_offset := Vector2.ZERO
@export var speaker: String
@export_multiline var advice: String


func face_player(player_x: float) -> void:
	flip_h = player_x < global_position.x


func can_talk_to(point: Vector2) -> bool:
	return global_position.distance_to(point) < 38.0 or (
		talk_offset != Vector2.ZERO and to_global(talk_offset).distance_to(point) < 38.0)
