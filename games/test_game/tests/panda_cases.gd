extends RefCounted

const STAGE := "res://scenes/levels/level_%02d.tscn"
const ROWS := "Wayside/Center/Conversation/Rows/"


func _offer(t, n: int, coins: int) -> void:
	GameProgress.save_level(STAGE % n, coins)
	await t.open(STAGE % n)
	var panda: TrailGuide = t.node("RedPanda")
	await t.place("Player", panda.position + panda.talk_offset + Vector2.LEFT * 14)
	t.check(t.node("Player").is_on_floor(), "safe approach on %d" % n)
	await t.tap_key(KEY_N)
	await t.frames(15)
	t.check(t.paused and t.node(ROWS + "Pay").is_visible_in_tree(), "offer open on %d" % n)
	t.check(not t.node("Wayside/Center/Paper").visible and t.node(ROWS + "Back").has_focus(), "no market, decline by default")
	var paper: Control = t.node("Wayside/Center/Conversation")
	t.check(paper.get_viewport_rect().encloses(paper.get_global_rect()), "decision fits the screen")


func _pay(t) -> void:
	var bank: int = GameProgress.account().bank
	var price: int = t.node("RedPanda").price()
	await t.tap_key(KEY_UP)
	await t.tap_key(KEY_ENTER)
	t.check(not t.paused and GameProgress.account().bank == bank - price, "one debit")
	t.check(GameProgress.journal.earned("fool"), "first payment")
	var badge: String = ["", "fool", "fare", "debt", "swim"][t.node("RedPanda").offer]
	t.check(GameProgress.journal.earned(badge), "badge for " + badge)
	await t.tap_key(KEY_N)
	t.check(not t.paused, "no repeat charge during performance")


func case_offer_area(t) -> void:
	for n in [2, 5, 7, 9]:
		await t.open(STAGE % n)
		var panda: TrailGuide = t.node("RedPanda")
		for shift in [Vector2(-45, 0), Vector2(45, 0), Vector2(-30, -42), Vector2(38, 40), panda.talk_offset]:
			await t.place("Player", panda.position + shift, 0)
			await t.tap_key(KEY_N)
			t.check(t.paused and t.node(ROWS + "Speaker/Speech/Header/Title").text == panda.speaker, "talk on %d from %s" % [n, shift])
			await t.tap_key(KEY_ESCAPE)
		t.check(not panda.can_talk_to(panda.position + Vector2(72, 0)), "out of range")


func case_decline_and_shortfall(t) -> void:
	await _offer(t, 5, 4)
	t.check(t.node("RedPanda").position.x < t.node("Ferry").position.x, "offer precedes first ferry")
	t.check(not t.node(ROWS + "Pay").disabled and "Need 1" in t.node(ROWS + "Speaker/Speech/Header/Balance").text, "shortfall visible")
	await t.tap_key(KEY_ENTER)
	t.check(not t.paused and GameProgress.account().bank == 4, "declining costs nothing")
	t.check(t.node("RedPanda").visible, "panda stays")
	await t.tap_key(KEY_N)
	await t.tap_key(KEY_ESCAPE)
	t.check(not t.paused and GameProgress.account().panda_deals.is_empty(), "escape declines")


func case_stars(t) -> void:
	await _offer(t, 2, 2)
	await _pay(t)
	t.check(GameProgress.account().bank == 0, "two coins")
	var trail = t.node("Player/StarTrail")
	if not t.check(trail != null, "stars enabled"):
		return
	await t.frames(30)
	t.check(trail._stars.is_empty(), "no idle emission")
	await t.hold("move_left", 0.3)
	t.check(trail._stars.size() > 2, "trail follows motion")
	await t.frames(42)
	t.check(trail._stars.is_empty(), "old stars fade")
	await t.open(STAGE % 3)
	t.check(t.node("Player/StarTrail") != null, "stars cross levels")
	t.node("Player").die()
	await t.seconds(1.4)
	t.check(GameProgress.account().lives == 2, "one heart lost")
	t.check(not t.current_scene.has_node("Player/StarTrail"), "first lost heart ends trail")
	await t.open(STAGE % 2)
	t.check(not t.scene.has_node("Player/StarTrail"), "no stars after reloading the save")
	t.check(not t.node("RedPanda").can_talk_to(t.node("RedPanda").position), "purchase stays settled")
	for left in [1, 0]:
		t.current_scene.get_node("Player").die()
		await t.seconds(1.35)
		if left == 1:
			t.check(not t.current_scene.has_node("Player/StarTrail"), "still off on last heart")
	t.check(t.paused and GameProgress.account().panda_deals.is_empty(), "game over resets deals")
	await t.tap_key(KEY_ENTER)
	await t.frames(10)
	t.scene = t.current_scene
	t.check(t.scene.scene_file_path == STAGE % 1, "start over")
	t.check(t.node("Player/StarTrail") == null, "new run clears stars")


func case_debt_after_declining(t) -> void:
	await _offer(t, 5, 5)
	await t.tap_key(KEY_ENTER)
	await _offer(t, 7, 0)
	t.check(t.node(ROWS + "Speaker/Speech/Message").text == t.node("RedPanda").advice_without_fare, "no invented ferry payment")
	await t.tap_key(KEY_ENTER)
	t.check(GameProgress.account().bank == 5, "both offers optional")


func case_disappearing_acts(t) -> void:
	for n in [5, 7]:
		await _offer(t, n, 5)
		var panda: TrailGuide = t.node("RedPanda")
		if n == 7:
			t.check(t.node(ROWS + "Speaker/Speech/Message").text == panda.advice, "remembers the ferry fare")
		var perch := panda.position
		var speed: float = t.node("Ferry").speed if n == 5 else 0.0
		await _pay(t)
		await t.frames(9)
		if n == 7:
			t.check(panda.visible and panda.position.y < perch.y, "dances on the lollipop")
			await t.frames(97)
		else:
			t.check(is_equal_approx(t.node("Ferry").speed, speed), "the cousin never speeds up the ferry")
		t.check(not panda.visible and GameProgress.account().bank == 0, "smoke clears and five coins gone")
		t.node("Player").die()
		await t.seconds(1.35)
		t.check(not t.current_scene.get_node("RedPanda").visible, "still gone after reload")
	GameProgress.save_level("")
	await t.open(STAGE % 5)
	t.check(t.node("RedPanda").visible, "returns on next run")


func case_swimming_lesson(t) -> void:
	await _offer(t, 9, 5)
	var panda = t.node("RedPanda")
	var ground: TileMapLayer = t.node("Terrain")
	var lake: TileMapLayer = t.node("Decorations")
	for pos in [panda.landing, panda.shore]:
		var tile := ground.local_to_map(pos)
		t.check(ground.get_cell_source_id(tile) >= 0 and ground.get_cell_source_id(tile + Vector2i.UP) == -1, "snow under feet")
	t.check(lake.get_cell_atlas_coords(lake.local_to_map(panda.water)) == Vector2i(13, 1), "dive hits waves")
	await _pay(t)
	t.check(await t.until(func(): return panda.animation == &"land", 1.2), "lands")
	t.check(panda.position == panda.landing, "hits the snow")
	t.check(await t.until(func(): return panda.get_node("Callout").visible, 2), "calls without another interaction")
	t.check(panda.position == panda.shore, "stops at edge")
	t.check(await t.until(func(): return panda.animation == &"paddle", 2.5), "paddles")
	await t.frames(20)
	t.check(panda.position.y > panda.water.y and panda.visible, "underwater")
	await t.seconds(1.4)
	t.check(not panda.visible and GameProgress.account().bank == 0, "gone")
	t.check(not t.node("Player").is_dead, "no forced follow")


func case_shared_lighthouse(t) -> void:
	for path in ["res://scenes/levels/design_studio.tscn", STAGE % 9]:
		await t.open(path)
		t.check(t.node("Lighthouse").scene_file_path == "res://scenes/scenery/lighthouse.tscn", "shared tower")
		t.check(not t.node("Lighthouse/Tower").collision_enabled, "decorative only")
