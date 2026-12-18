extends HBoxContainer
## Keep all three slots in place as lives change. Kenney frames 44 and 46.
const SHEET := preload("res://assets/sprites/kenney_pixel_platformer/tiles_packed.png")


func display(lives: int) -> void:
	for slot in GameProgress.MAX_LIVES:
		if slot >= get_child_count():
			var icon := TextureRect.new()
			var frame := AtlasTexture.new()
			frame.atlas = SHEET
			icon.texture = frame
			add_child(icon)
		var heart := get_child(slot) as TextureRect
		var texture := heart.texture as AtlasTexture
		texture.region = Rect2(72 if slot < lives else 108, 36, 18, 18)
