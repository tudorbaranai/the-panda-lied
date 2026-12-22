extends RefCounted
## IDs are permanent save keys. Each entry gives the name, goal, counter and target.
const Campaign := preload("res://scripts/campaign.gd")
const COLLECTOR := "collector"
const ENTRIES := {
	"fool": ["The Fool", "Pay the panda for the first time.", "fool", 1],
	"stomp": ["Stomp Fiction", "Stomp 5 blue walkers.", "walkers", 5],
	"dance": ["Footloose", "Dance your way out of the debt.", "dance", 1],
	"terminator": ["Terminator 2", "Stomp 15 blue walkers.", "walkers", 15],
	"debt": ["My Friend the Gambler", "Pay the panda's card debt.", "debt", 1],
	"hoodie": ["Fresh Prints", "Buy Grandpa his new outfit.", "hoodie", 1],
	"stars": ["A Star Is Born", "Take your stars to the final flag.", "stars", 1],
	"perfect": ["One Take", "Finish without losing a heart.", "perfect", 1],
	"sweep": ["The Stompinator", "Stomp 30 blue walkers.", "walkers", 30],
	"sky": ["Skywalker", "Land on clouds 50 times.", "clouds", 50],
	"closet": ["The Devil Wears Mint", "Own every player suit.", "suits", 0],
	"heart": ["Second Wind", "Buy a heart at the market.", "heart", 1],
	"ferry": ["All Aboard", "Land on a swimming ferry.", "ferry", 1],
	"bat": ["Bat to the Future", "Land on a transport bat.", "bat", 1],
	"finish": ["Roll Credits", "Reach the last flag.", "finish", 1],
	"coins": ["Ocean's One", "Collect every coin in one level.", "full_maps", 1],
	"heist": ["The Italian Job", "Collect every coin in one run.", "full_maps", 0],
	"fare": ["Rush Hour", "Buy the panda's faster ferry.", "fare", 1],
	"swim": ["Finding Panda", "Pay for a swimming lesson.", "swim", 1],
	"cards": ["Four of a Kind", "Ask how the pigeon holds cards.", "cards", 1],
	COLLECTOR: ["The Collector", "Earn every other achievement.", COLLECTOR, 0],
}

var _stage_count: int
var path: String
var pending: Array[String] = []
var _counts: Dictionary = {}
# Stable IDs keep a badge earned even when a later release adds a map or suit.
var _awards: Dictionary = {}
var _full_maps: Array[int] = []
var _stomped: Dictionary = {}
var _clean_flags := 0


func _init(profile_path: String, stage_count: int = Campaign.count()) -> void:
	_stage_count = stage_count
	path = profile_path
	var file := ConfigFile.new()
	file.load(path)
	_counts = file.get_value("journal", "counts", {})
	# Honour suits bought before the journal existed.
	var owned: Array = file.get_value("shop", "owned", [0])
	_counts.suits = owned.size()
	_awards = file.get_value("journal", "awards", {})
	# Migrate counter-only profiles without replaying old notices.
	# Old profiles accumulated complete maps across runs. Keep earned IDs,
	# including Ocean's One, but never start a run with partial map credit.
	var migrated := _check_awards(true)
	var legacy_maps := _counts.has("full_maps") or file.has_section_key("journal", "maps")
	_counts.erase("full_maps")
	if migrated or legacy_maps:
		_save()


func reset_run() -> void:
	_full_maps.clear()
	_counts.erase("full_maps")
	_stomped.clear()
	_clean_flags = 0


func target(id: String) -> int:
	match id:
		COLLECTOR:
			return ENTRIES.size() - 1
		"closet":
			return Campaign.SUITS.size()
		"heist":
			return _stage_count
	return ENTRIES[id][3]


func progress(id: String) -> int:
	if earned(id):
		return target(id)
	if id == COLLECTOR:
		return total()
	return mini(_counts.get(ENTRIES[id][2], 0), target(id))


func earned(id: String) -> bool:
	return _awards.has(id)


func total() -> int:
	var result := 0
	for id in ENTRIES:
		if earned(id):
			result += 1
	return result


func _check_awards(loading: bool = false) -> bool:
	var before := _awards.size()
	for id in ENTRIES:
		if id == COLLECTOR or earned(id) or progress(id) < target(id):
			continue
		_awards[id] = true
		if not loading:
			pending.append(id)
	if not earned(COLLECTOR) and total() == target(COLLECTOR):
		_awards[COLLECTOR] = true
		pending.append(COLLECTOR)
	return before != _awards.size()


func record(counter: String, value: int = 1) -> void:
	var previous: int = _counts.get(counter, 0)
	if counter == COLLECTOR or value <= previous:
		return
	var maximum := 0
	for id in ENTRIES:
		var entry: Array = ENTRIES[id]
		if entry[2] != counter:
			continue
		maximum = maxi(maximum, target(id))
	if maximum <= previous:
		return
	_counts[counter] = mini(maximum, value)
	_check_awards()
	_save()


func _save() -> void:
	# Reload before writing so a purchase or checkpoint saved this frame survives.
	var file := ConfigFile.new()
	file.load(path)
	var permanent := _counts.duplicate()
	permanent.erase("full_maps")
	file.set_value("journal", "counts", permanent)
	file.set_value("journal", "awards", _awards)
	if file.has_section_key("journal", "maps"):
		file.erase_section_key("journal", "maps")
	if file.save(path) != OK:
		push_error("Could not save achievements")


func stomp(walker_path: String) -> void:
	if not _stomped.has(walker_path):
		_stomped[walker_path] = true
		record("walkers", _counts.get("walkers", 0) + 1)


func land_on_cloud() -> void:
	record("clouds", _counts.get("clouds", 0) + 1)


func lose_heart() -> void:
	_clean_flags = -1


func flag(stage: int, all_coins: bool, trail: bool) -> void:
	if stage < 1 or stage > _stage_count:
		return
	if all_coins and stage not in _full_maps:
		_full_maps.append(stage)
		record("full_maps", _full_maps.size())
	if stage == _clean_flags + 1:
		_clean_flags = stage
	else:
		_clean_flags = -1
	if stage == _stage_count:
		record("finish")
		if trail:
			record("stars")
		if _clean_flags == _stage_count:
			record("perfect")
