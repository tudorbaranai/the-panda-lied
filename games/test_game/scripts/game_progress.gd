class_name GameProgress
extends RefCounted
## Which level Play continues from. Saved to a small file in the user folder when
## the player finishes a level: the next level, or nothing after the last one (so
## the next Play starts again from the first level). Static, like GameSettings.

## Where progress is saved. Tests point it at their own file.
const MAX_LIVES := 3
static var path: String = "user://progress.cfg"


## The level Play should start: the saved one if it still exists, else first_level.
static func continue_level(first_level: String) -> String:
	var file := ConfigFile.new()
	if file.load(path) != OK:
		return first_level
	var level: String = file.get_value("progress", "level", "")
	if level.is_empty() or not ResourceLoader.exists(level):
		return first_level
	return level


## Saves the level Play continues from; an empty path means start from the first level.
static func save_level(level: String, coins: int = 0) -> void:
	var file := ConfigFile.new()
	file.load(path)
	file.set_value("shop", "bank", file.get_value("shop", "bank", 0) + coins)
	file.set_value("progress", "level", level)
	if level.is_empty() and file.has_section("run"):
		file.erase_section("run")
	file.save(path)


## Bank only at flags. Retry therefore can't duplicate a pickup. Purchases
## persist immediately, independently of whether this stage is finished.
static func account() -> Dictionary:
	var file := ConfigFile.new()
	file.load(path)
	return {
		"bank": file.get_value("shop", "bank", 0),
		"lives": clampi(file.get_value("run", "hearts", MAX_LIVES), 1, MAX_LIVES),
		"owned": file.get_value("shop", "owned", [0]),
		"hoodie": file.get_value("shop", "hoodie", false),
		"outdanced": file.get_value("run", "outdanced", false),
		"trail_spent": file.get_value("run", "trail_spent", false),
		"panda_deals": file.get_value("run", "panda_deals", []),
		"suit": file.get_value("shop", "suit", 0),
	}


static func store_account(data: Dictionary) -> void:
	var file := ConfigFile.new()
	file.load(path)
	for key in ["bank", "owned", "suit"]:
		file.set_value("shop", key, data[key])
	file.set_value("run", "panda_deals", data.get("panda_deals", []))
	file.set_value("run", "outdanced", data.get("outdanced", false))
	file.set_value("run", "trail_spent", data.get("trail_spent", false))
	file.set_value("shop", "hoodie", data.get("hoodie", false))
	file.set_value("run", "hearts", clampi(data.lives, 1, MAX_LIVES))
	file.save(path)
