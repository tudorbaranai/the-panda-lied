class_name GameProgress
extends RefCounted
## The checkpoint includes hearts, deaths and spent pickups. Dialogue and perks live in memory.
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
	if file.has_section("progress"):
		file.erase_section("progress")
	result = file.save(path)
	if result == OK:
		reset_run()
	return result


static func game_over() -> void:
	if clear_checkpoint_and_wallet() != OK:
		reset_run()
		push_error("Could not save the game-over reset.")


## Secure the unspent pickups at the flag. Each map starts with fresh coin locations.
static func save_level(level: String, coins: int = 0) -> void:
	var file := _load()
	file.set_value("shop", "bank", file.get_value("shop", "bank", 0) + coins)
	file.set_value("progress", "level", level)
	file.set_value("progress", "spent", [])
	if level.is_empty():
		file.set_value("progress", "lives", MAX_LIVES)
		file.set_value("progress", "deaths", 0)
	if file.save(path) != OK:
		push_error("Could not save the checkpoint.")
	elif level.is_empty():
		reset_run()


static func account() -> Dictionary:
	var file := _load()
	var lives := clampi(file.get_value("progress", "lives", MAX_LIVES), 1, MAX_LIVES)
	return {
		"bank": file.get_value("shop", "bank", 0),
		"owned": file.get_value("shop", "owned", [0]),
		"suit": file.get_value("shop", "suit", 0),
		"lives": lives,
		# Older checkpoints only tell us how many hearts are missing.
		"deaths": maxi(0, file.get_value("progress", "deaths", MAX_LIVES - lives)),
		"spent": file.get_value("progress", "spent", []),
		"pickups": [],
		"hoodie": _run.get("hoodie", false),
		"coat_level": _run.get("coat_level", ""),
		"outdanced": _run.get("outdanced", false),
		"trail_spent": _run.get("trail_spent", false),
		"panda_deals": _run.get("panda_deals", []).duplicate(),
	}


static func wallet(data: Dictionary) -> int:
	return data.bank + data.pickups.size()


## Charge saved coins first, then consume pickups in collection order.
## Publish the new balance and reward together only after the save succeeds.
static func purchase(data: Dictionary, price: int, reward: Dictionary) -> bool:
	if price < 0 or price > wallet(data):
		return false
	var updated := data.duplicate(true)
	updated.merge(reward, true)
	var from_bank := mini(data.bank, price)
	updated.bank -= from_bank
	for i in range(price - from_bank):
		updated.spent.append(updated.pickups.pop_front())
	if store_account(updated) != OK:
		return false
	data.merge(updated, true)
	return true


static func store_account(data: Dictionary) -> Error:
	var file := _load()
	for key in ["bank", "owned", "suit"]:
		file.set_value("shop", key, data[key])
	file.set_value("progress", "lives", clampi(data.lives, 1, MAX_LIVES))
	file.set_value("progress", "deaths", data.deaths)
	file.set_value("progress", "spent", data.spent)
	var result := file.save(path)
	if result != OK:
		return result
	for key in ["hoodie", "coat_level", "outdanced", "trail_spent"]:
		if data.has(key):
			_run[key] = data[key]
	_run.panda_deals = data.get("panda_deals", []).duplicate()
	return OK
