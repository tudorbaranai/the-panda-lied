extends RefCounted
## Numbered maps form one continuous route. Test scenes are outside the route.
const MAP := "res://scenes/levels/level_%02d.tscn"
const FIRST := MAP % 1
## Suit IDs are saved indexes into the sprite sheet. Append new suits in atlas order.
const SUITS := ["Mint", "Frost", "Berry", "Honey"]


static func count() -> int:
	var last := 0
	while ResourceLoader.exists(MAP % (last + 1)):
		last += 1
	return last


static func number(path: String) -> int:
	var stage := path.get_file().get_basename().trim_prefix("level_").to_int()
	return stage if stage > 0 and path == MAP % stage else 0


static func paths(first: int = 1) -> Array[String]:
	var result: Array[String] = []
	for n in range(first, count() + 1):
		result.append(MAP % n)
	return result
