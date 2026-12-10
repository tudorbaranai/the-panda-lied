class_name GameProgress
extends RefCounted
## Which level Play continues from. Saved to a small file in the user folder when
## the player finishes a level: the next level, or nothing after the last one (so
## the next Play starts again from the first level). Static, like GameSettings.

## Where progress is saved. Tests point it at their own file.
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
static func save_level(level: String) -> void:
	var file := ConfigFile.new()
	file.set_value("progress", "level", level)
	file.save(path)
