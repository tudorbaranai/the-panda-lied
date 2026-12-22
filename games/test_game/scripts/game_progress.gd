class_name GameProgress
extends RefCounted
## Profile and checkpoint data live on disk. A run lives in this process only.
const MAX_LIVES := 3
const Journal := preload("res://scripts/achievements.gd")
static var path: String = "user://progress.cfg"
static var journal: Journal:
	get:
		if journal == null or journal.path != path:
			journal = Journal.new(path)
		return journal

static var _run: Dictionary = {}
static var _asked: Dictionary = {}


static func reset_run() -> void:
	_run.clear()
	_asked.clear()
	journal.reset_run()


static func remember(topic: String) -> void:
	_asked[topic] = true


static func asked(topic: String) -> bool:
	return _asked.has(topic)


static func _load() -> ConfigFile:
	var file := ConfigFile.new()
	file.load(path)
	# Discard legacy run data on the next save, preserving owned suits and bank.
	if file.has_section("run"):
		file.erase_section("run")
	if file.has_section_key("shop", "hoodie"):
		file.erase_section_key("shop", "hoodie")
	return file


static func continue_level(first_level: String) -> String:
	var level: String = _load().get_value("progress", "level", "")
	if level.is_empty() or not ResourceLoader.exists(level):
		return first_level
	return level


## The last heart and a confirmed New Run share this reset. Keep the profile.
static func clear_checkpoint_and_wallet() -> Error:
	var file := ConfigFile.new()
	var result := file.load(path)
	if result != OK and result != ERR_FILE_NOT_FOUND:
		return result
	file.set_value("shop", "bank", 0)
	file.set_value("progress", "level", "")
	result = file.save(path)
	if result == OK:
		reset_run()
	return result


static func game_over() -> void:
	if clear_checkpoint_and_wallet() != OK:
		reset_run()
		push_error("Could not save the game-over reset.")


## Deposit only at a flag. The last flag keeps the surplus for the next run.
static func save_level(level: String, coins: int = 0) -> void:
	var file := _load()
	file.set_value("shop", "bank", file.get_value("shop", "bank", 0) + coins)
	file.set_value("progress", "level", level)
	if level.is_empty():
		reset_run()
	file.save(path)


static func account() -> Dictionary:
	var file := _load()
	return {
		"bank": file.get_value("shop", "bank", 0),
		"owned": file.get_value("shop", "owned", [0]),
		"suit": file.get_value("shop", "suit", 0),
		"lives": _run.get("lives", MAX_LIVES),
		"hoodie": _run.get("hoodie", false),
		"coat_level": _run.get("coat_level", ""),
		"outdanced": _run.get("outdanced", false),
		"trail_spent": _run.get("trail_spent", false),
		"panda_deals": _run.get("panda_deals", []).duplicate(),
	}


static func store_account(data: Dictionary) -> void:
	var file := _load()
	for key in ["bank", "owned", "suit"]:
		file.set_value("shop", key, data[key])
	for key in ["hoodie", "coat_level", "outdanced", "trail_spent"]:
		if data.has(key):
			_run[key] = data[key]
	_run.lives = clampi(data.lives, 1, MAX_LIVES)
	_run.panda_deals = data.get("panda_deals", []).duplicate()
	file.save(path)
