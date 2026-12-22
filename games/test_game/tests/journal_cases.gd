extends RefCounted

const STAGE := Level.Campaign.MAP
const ENTRIES := GameProgress.Journal.ENTRIES
const ART := preload("res://scripts/ui/journal_art.gd")


func case_journal_menu(t) -> void:
	await t.open("res://scenes/ui/main_menu.tscn")
	await t.tap_key(KEY_DOWN)
	await t.tap_key(KEY_DOWN)
	await t.tap_key(KEY_ENTER)
	var page = t.node("Journal/Page")
	t.check(page.is_visible_in_tree() and not t.node("UI").visible, "opens below Options")
	t.check(page.get_viewport_rect().encloses(page.get_global_rect()), "journal fits")
	t.check(page.get_node("Back").get_theme_stylebox("normal").texture == t.node("%PlayButton").get_theme_stylebox("normal").texture, "shared wooden button texture")
	t.check(GameProgress.journal.total() == 0 and ENTRIES.has("collector"), "fresh journal")
	var title: Label = page.get_node("Title")
	var options: Label = t.node("OptionsMenu/Center/Panel/Rows/Title")
	t.check(title.theme_type_variation == options.theme_type_variation and title.get_theme_constant("outline_size") == options.get_theme_constant("outline_size"), "shared Options title and outline")
	t.check(page.get_node("Earned").text == "0 / %d earned" % ENTRIES.size(), "journal count")
	var seen := []
	for id in ENTRIES:
		var entry: Array = GameProgress.Journal.ENTRIES[id]
		t.check(ART.ART.has(id) and ART.ART[id] not in seen, "distinct badge " + id)
		seen.append(ART.ART[id])
		t.check(ART.FONT.get_string_size(entry[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x < 288, "goal fits " + id)
		if id != ENTRIES.keys().back():
			await t.tap_key(KEY_DOWN)
	t.check(page._first == ENTRIES.size() - page.PAGE and page._index == ENTRIES.size() - 1, "last achievement reachable")
	await t.tap_key(KEY_DOWN)
	t.check(page.get_node("Back").has_focus(), "wooden Back takes focus")
	await t.tap_key(KEY_W)
	t.check(not page.get_node("Back").has_focus(), "W returns to the list")
	await t.tap_key(KEY_ESCAPE)
	t.check(t.node("%AchievementsButton").has_focus() and not page.visible, "return to menu")


func case_journal_banner(t) -> void:
	await t.open(STAGE % 1)
	var book := GameProgress.journal
	var banner = t.node("Unlocks/Banner")
	await t.tap_key(KEY_ESCAPE)
	book.record("dance")
	book.record("dance")
	book.record("debt")
	await t.frames(22)
	t.check(not banner.visible and book.pending.size() == 2, "queue waits behind pause")
	await t.tap_key(KEY_ESCAPE)
	await t.seconds(0.5)
	t.check(banner.visible and banner._cards.size() == 2 and banner._cards[0].id == "dance" and banner._cards[1].id == "debt", "stack ordered, no duplicate")
	t.check(SoundEffects.player_of(&"Unlock").playing, "unlock chime plays")
	await t.seconds(2.4)
	t.check(banner.visible and banner._cards.size() == 2, "stays on screen")
	await t.seconds(1.0)
	t.check(not banner.visible and book.pending.is_empty(), "clears without duplicates")


func case_journal_wallet(t) -> void:
	GameProgress.save_level(STAGE % Level.Campaign.count(), 29)
	await t.open(STAGE % Level.Campaign.count())
	await t.place("Player", t.node("Coins/Coin01").position, 4)
	t.check(t.scene.get_progress().coins == 1 and GameProgress.account().bank == 29, "one unbanked coin")
	await t.tap_key(KEY_ESCAPE)
	await t.seconds(0.3)
	await t.tap_key(KEY_DOWN)
	await t.tap_key(KEY_ENTER)
	await t.frames(8)
	t.scene = t.current_scene
	t.check(t.scene.get_progress().coins == 0 and GameProgress.account().bank == 29, "retry discards only this level")
	await t.place("Player", t.node("Coins/Coin01").position, 4)
	await t.place("Player", t.node("GoalFlag").position + Vector2(-4, -8), 4)
	t.check(GameProgress.account().bank == 30 and GameProgress.continue_level("start") == "start", "finish keeps surplus")
	t.check(GameProgress.journal.earned("finish") and not GameProgress.journal.earned("perfect"), "skips do not earn One Take")
	GameProgress.game_over()
	GameProgress.journal = null
	t.check(GameProgress.account().bank == 0 and GameProgress.journal.earned("finish"), "game over loses wallet, keeps journal")


func case_journal_counters(t) -> void:
	var book := GameProgress.journal
	for i in 30:
		book.stomp(str(i))
		book.stomp(str(i))
		t.check(book.progress("sweep") == i + 1, "one count per walker per run")
	for i in 49:
		book.land_on_cloud()
	t.check(not book.earned("sky"), "49 is short")
	book.land_on_cloud()
	book.lose_heart()
	for n in range(1, Level.Campaign.count() + 1):
		book.flag(n, true, false)
	t.check(not book.earned("perfect") and not book.earned("stars"), "lost heart disqualifies")
	GameProgress.save_level("")
	for n in range(1, Level.Campaign.count() + 1):
		book.flag(n, true, true)
	GameProgress.journal = null
	for id in ["sweep", "stomp", "terminator", "sky", "coins", "heist", "perfect", "stars"]:
		t.check(GameProgress.journal.earned(id), "earned and saved " + id)


func case_journal_walkers(t) -> void:
	var count := 0
	for n in range(1, Level.Campaign.count() + 1):
		await t.open(STAGE % n)
		for enemy in t.node("Enemies").get_children():
			if enemy is EnemyWalker and not enemy.spiked:
				count += 1
	t.note("blue walkers: %d" % count)
	t.check(count >= 30, "possible in one campaign")
	for attempt in 2:
		await t.open(STAGE % 1)
		await t.place("Player", t.node("Enemies/EnemyWalker01").global_position + Vector2.UP * 60, 35)
		t.check(GameProgress.journal.progress("stomp") == 1, "real stomp, no retry farming")


func case_journal_rides(t) -> void:
	for n in [5, 6]:
		await t.open(STAGE % n)
		var deck: Node2D = t.node("Ferry/Deck" if n == 5 else "TransportBat/Deck")
		await t.place("Player", deck.global_position + Vector2.UP * 24, 23)
		t.check(GameProgress.journal.earned("ferry" if n == 5 else "bat"), "land on ride %d" % n)


func case_journal_markets(t) -> void:
	GameProgress.save_level(STAGE % 4, 105)
	var data := GameProgress.account()
	data.lives = 2
	GameProgress.store_account(data)
	for n in [4, 6, 8, 10]:
		await t.open(STAGE % n)
		var sign = t.node("Market/MarketSign")
		var pos: Vector2 = t.node("Market").position
		await t.place("Player", pos + Vector2.LEFT * 56, 6)
		var hint: Label = t.node("HUD/Hint")
		# On the snowy approach Grandpa is already in talking range.
		var approach := "[N] Talk to Grandpa" if n == 6 else ""
		t.check(sign.is_visible_in_tree() and hint.text == approach, "approach market %d" % n)
		await t.place("Player", pos + Vector2.LEFT * 20, 6)
		t.check(sign.is_visible_in_tree() and hint.text == "[E] Open the market", "one E at market")
		if n == 4:
			await t.tap_key(KEY_E)
			await t.frames(15)
			t.check(hint.text.is_empty(), "prompt hidden while shopping")
			await t.tap_key(KEY_ENTER)
			await t.frames(18)
			t.check(t.paused and t.node("Unlocks/Banner").visible, "heart notice inside market")
			await t.tap_key(KEY_DOWN)
			for i in range(1, Level.Campaign.SUITS.size()):
				await t.tap_key(KEY_DOWN)
				await t.tap_key(KEY_ENTER)
			t.check(GameProgress.journal.earned("heart") and GameProgress.journal.earned("closet"), "market purchases")
			await t.tap_key(KEY_ESCAPE)
			await t.frames(5)
			t.check(hint.text == "[E] Open the market", "prompt returns at the counter")
		await t.place("Player", pos + Vector2.RIGHT * 56, 6)
		t.check(sign.is_visible_in_tree() and hint.text.is_empty(), "leave the counter")


func case_journal_scroll(t) -> void:
	await t.open("res://scenes/ui/main_menu.tscn")
	await t.tap_key(KEY_S)
	await t.tap_key(KEY_S)
	await t.tap_key(KEY_ENTER)
	var page = t.node("Journal/Page")
	for i in 4:
		var pan := InputEventPanGesture.new()
		pan.delta = Vector2(0, 0.5)
		t.root.push_input(pan, true)
	t.check(page._first == 2, "fractional trackpad deltas accumulate")
	for direction in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
		var wheel := InputEventMouseButton.new()
		wheel.button_index = direction
		wheel.pressed = true
		t.root.push_input(wheel, true)
		t.check(page._first == (1 if direction == MOUSE_BUTTON_WHEEL_UP else 2), "wheel scrolls anywhere")
	await t.tap_key(KEY_END)
	t.check(page._index == ENTRIES.size() - 1, "End reaches Collector")
	await t.tap_key(KEY_HOME)
	t.check(page._index == 0, "Home reaches first")
	for key in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE, KEY_Q]:
		await t.tap_key(key)
		t.check(page.visible and page._index == 0, "ordinary rows never activate Back")
	await t.tap_key(KEY_TAB)
	t.check(page.get_node("Back").has_focus(), "Tab jumps directly to Back")
	await t.tap_key(KEY_ENTER)
	t.check(not page.visible and t.node("%AchievementsButton").has_focus(), "Enter activates focused Back once")
	await t.tap_key(KEY_ENTER)
	await t.tap_key(KEY_END)
	await t.tap_key(KEY_ENTER)
	t.check(page.visible, "last achievement is not Back")
	await t.tap_key(KEY_ESCAPE)
	t.check(not page.visible, "Esc exits from the list")


func case_journal_collector(t) -> void:
	var book := GameProgress.journal
	var data := GameProgress.account()
	data.owned = range(Level.Campaign.SUITS.size())
	GameProgress.store_account(data)
	for id in ENTRIES:
		if id not in ["collector", "cards"]:
			book.record(ENTRIES[id][2], book.target(id))
	t.check(not book.earned("collector") and book.progress("collector") == ENTRIES.size() - 2, "one short")
	book.record("cards")
	t.check(book.earned("collector") and book.pending.back() == "collector", "last badge also earns Collector")
	GameProgress.journal = null
	t.check(GameProgress.journal.total() == ENTRIES.size() and GameProgress.journal.pending.is_empty(), "relaunch retains without replay")
	var file := ConfigFile.new()
	file.load(GameProgress.path)
	var extended := GameProgress.Journal.new(GameProgress.path, Level.Campaign.count() + 1)
	t.check(extended.earned("heist") and extended.earned("collector"), "a larger campaign preserves existing awards")
	# Recreate the legacy profile, which kept map counts instead of award IDs.
	file.erase_section_key("journal", "awards")
	var counts: Dictionary = file.get_value("journal", "counts")
	counts.full_maps = Level.Campaign.count()
	file.set_value("journal", "counts", counts)
	file.save(GameProgress.path)
	GameProgress.journal = null
	t.check(GameProgress.journal.pending == ["collector"], "previously complete profile gets Collector")


func case_journal_future_flag(t) -> void:
	var extra := Level.Campaign.count() + 1
	var book := GameProgress.Journal.new(GameProgress.path, extra)
	for stage in range(1, extra):
		book.flag(stage, true, true)
	for id in ["finish", "heist", "stars", "perfect"]:
		t.check(not book.earned(id), "former finale is early for " + id)
	book.flag(extra, true, true)
	for id in ["finish", "heist", "stars", "perfect"]:
		t.check(book.earned(id), "new finale earns " + id)


func case_journal_flag_clears_stack(t) -> void:
	await t.open(STAGE % 1)
	var book := GameProgress.journal
	await t.place("Player", t.node("GoalFlag").position + Vector2(-4, -8), 4)
	for key in ["dance", "fool", "fare", "swim", "stars", "heart", "hoodie", "cards", "bat", "ferry", "debt"]:
		book.record(key)
	await t.frames(18)
	t.note("view %s, stack %d, waiting %d, paused %s" % [t.root.get_visible_rect(), t.node("Unlocks/Banner")._cards.size(), book.pending.size(), t.paused])
	t.check(t.node("Unlocks/Banner").visible and not book.pending.is_empty(), "stack plus overflow before slide")
	await t.seconds(2.4)
	t.check(t.current_scene.scene_file_path == STAGE % 2, "flag changes level")
	t.check(not t.current_scene.get_node("Unlocks/Banner").visible and book.pending.is_empty(), "no notices cross the flag")
	t.check(book.earned("hoodie"), "overflow award saved")


func case_journal_heist_one_run(t) -> void:
	var book := GameProgress.journal
	var last := Level.Campaign.count()
	for stage in range(1, last + 1):
		book.flag(stage, stage != 2, false)
	t.check(book.progress("heist") == last - 1 and not book.earned("heist"), "missed map two")
	GameProgress.save_level("")
	book.flag(1, true, false)
	book.flag(2, true, false)
	t.check(book.progress("heist") == 2 and not book.earned("heist"), "next run cannot fill a previous gap")
	GameProgress.game_over()
	t.check(book.progress("heist") == 0 and book.earned("coins"), "game over resets only unfinished heist")
	book.flag(1, true, false)
	book.lose_heart()
	book.flag(1, true, false)
	t.check(book.progress("heist") == 1, "one heart keeps banked stages and duplicate flags cannot inflate progress")
	for stage in range(2, last + 1):
		book.flag(stage, true, false)
	t.check(book.earned("heist") and book.pending.count("heist") == 1, "full run earns once")
	GameProgress.save_level("")
	GameProgress.game_over()
	GameProgress.journal = null
	t.check(GameProgress.journal.earned("heist"), "earned heist survives resets and restart")


func case_journal_heist_legacy_partial(t) -> void:
	var file := ConfigFile.new()
	file.set_value("journal", "maps", [1, 3])
	file.set_value("journal", "counts", {"full_maps": 2, "walkers": 5})
	file.save(GameProgress.path)
	GameProgress.journal = null
	var book := GameProgress.journal
	t.check(book.progress("heist") == 0 and book.earned("coins") and book.earned("stomp"), "old partial maps do not count")
	book.flag(2, true, false)
	GameProgress.journal = null
	t.check(GameProgress.journal.progress("heist") == 0, "a fresh process starts with no partial heist")
