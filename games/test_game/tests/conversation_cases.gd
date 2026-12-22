extends RefCounted

const STAGE := "res://scenes/levels/level_%02d.tscn"
const BOX := "Wayside/Center/Conversation"
const ROWS := BOX + "/Rows/"
const SPEECH := ROWS + "Speaker/Speech/"


func _talk(t, n: int, name: String = "Shopkeeper") -> void:
	await t.open(STAGE % n)
	var actor: TrailGuide = t.node(name)
	await t.place("Player", actor.position + actor.talk_offset + Vector2.LEFT * 16)
	await t.tap_key(KEY_N)
	await t.frames(15)
	t.check(t.paused and t.node(BOX).is_visible_in_tree(), "talk to %s on stage %d" % [name, n])
	_fits(t)


func _fits(t) -> void:
	var box: Control = t.node(BOX)
	t.check(box.get_viewport_rect().encloses(box.get_global_rect()), "choices fit: %s" % box.get_global_rect())
	t.check(t.node(ROWS + "Speaker/Portrait/Sprite").is_playing(), "animated speaker")
	var face: AnimatedSprite2D = t.node(ROWS + "PlayerLine/Portrait/Sprite")
	if face.is_visible_in_tree():
		var npc: Control = t.node(ROWS + "Speaker/Portrait")
		t.check(face.get_parent().global_position.x > npc.global_position.x, "player on right")
		var size := face.sprite_frames.get_frame_texture("idle", 0).get_size()
		var rect := face.transform * Rect2(face.offset - size / 2, size)
		t.check(Rect2(Vector2.ZERO, face.get_parent().size).encloses(rect), "helmet fits inside portrait")


func _choose(t, button: Button) -> void:
	button.grab_focus()
	await t.tap_key(KEY_ENTER)
	await t.frames(4)


func case_all_conversations(t) -> void:
	for n in range(1, Level.Campaign.count() + 1):
		for name in (["Shopkeeper", "RedPanda"] if n in [2, 5, 7, 9] else ["Shopkeeper"]):
			await _talk(t, n, name)
			var actor: TrailGuide = t.node(name)
			var questions: VBoxContainer = t.node(ROWS + "Questions")
			t.check(questions.get_child_count() > 0, "has player dialogue")
			for button in questions.get_children():
				t.check(button.is_visible_in_tree(), "next line available")
				await _choose(t, button)
				t.check(t.node(ROWS + "PlayerLine/Speech/Message").text.ends_with(button.text), "player speaks")
				t.check(t.node(SPEECH + "Message").text == actor.replies[button.text], "reply matches")
				_fits(t)
			await t.tap_key(KEY_ESCAPE)
			t.check(not t.paused and GameProgress.account().bank == 0, "questions cost nothing")


func case_grandpa_outfit(t) -> void:
	GameProgress.save_level(STAGE % 6, 9)
	await _talk(t, 6)
	t.check(not t.node(ROWS + "Pay").disabled and t.node(ROWS + "Back").has_focus(), "insufficient funds")
	await t.tap_key(KEY_ENTER)
	t.check(not GameProgress.account().hoodie and GameProgress.account().bank == 9, "no purchase")
	GameProgress.save_level(STAGE % 6, 1)
	await _talk(t, 6)
	await t.tap_key(KEY_UP)
	await t.tap_key(KEY_ENTER)
	await t.frames(6)
	_fits(t)
	t.check(t.node("Shopkeeper").dressed and t.node(ROWS + "Speaker/Portrait/Sprite").get_child_count() == 1, "changes in world and portrait")
	t.check(GameProgress.account().hoodie and GameProgress.account().bank == 0, "ten coins exactly")
	t.check(not t.node(ROWS + "Pay").visible, "no second purchase")
	t.check(GameProgress.journal.earned("hoodie"), "Fresh Prints")
	t.check(t.paused and t.node("Unlocks/Banner").visible, "Fresh Prints shown in conversation")
	await t.tap_key(KEY_ENTER)
	t.check(not t.paused, "return to play")
	t.node("Player").die()
	await t.seconds(1.35)
	t.check(t.current_scene.get_node("Shopkeeper").dressed, "keeps clothes on respawn")
	await _talk(t, 6)
	var gold: Button = t.node(ROWS + "Questions").get_child(-1)
	t.check(gold.text == "Is that real gold?", "chain at the point of sale")
	await _choose(t, gold)
	t.check("teeth" in t.node(SPEECH + "Message").text, "gold chain conversation")
	_fits(t)
	await t.tap_key(KEY_ESCAPE)
	for n in [6, 9, 10]:
		await _talk(t, n)
		t.check(t.node("Shopkeeper").dressed and not t.node(ROWS + "Pay").visible, "dressed this run")
		for button in t.node(ROWS + "Questions").get_children():
			t.check(button.text != "Is that real gold?", "no repeats")
		await t.tap_key(KEY_ESCAPE)
	GameProgress.save_level("")
	await _talk(t, 6)
	t.check(not t.node("Shopkeeper").dressed and t.node(ROWS + "Pay").visible, "new run clears hoodie")
	await t.tap_key(KEY_ESCAPE)


func case_used_replies(t) -> void:
	await _talk(t, 3)
	var questions = t.node(ROWS + "Questions")
	var line: String = questions.get_child(0).text
	await _choose(t, questions.get_child(0))
	t.check(t.node(ROWS + "PlayerLine/Portrait/Sprite").is_playing(), "animated player portrait")
	await t.tap_key(KEY_ESCAPE)
	t.node("Player").die()
	await t.seconds(1.35)
	await _talk(t, 3)
	questions = t.node(ROWS + "Questions")
	t.check(questions.get_child_count() == 1 and questions.get_child(0).visible and questions.get_child(0).text != line, "remember setup across respawn")
	await _choose(t, questions.get_child(0))
	await t.tap_key(KEY_ESCAPE)
	await _talk(t, 3)
	t.check(not t.node(ROWS + "Questions").visible and t.node(ROWS + "Back").has_focus(), "farewell only")
	await t.tap_key(KEY_ENTER)
	GameProgress.save_level("")
	await _talk(t, 3)
	t.check(t.node(ROWS + "Questions").get_child(0).text == line, "topics reset")
	await t.tap_key(KEY_ESCAPE)


func case_trail_banter(t) -> void:
	var account := GameProgress.account()
	account.panda_deals = [preload("res://scripts/actors/panda.gd").Offer.STARS]
	GameProgress.store_account(account)
	for n in [3, 10]:
		await _talk(t, n)
		var question: Button = t.node(ROWS + "Questions").get_child(-1)
		t.check("stars" in question.text, "comment only with a trail")
		await _choose(t, question)
		_fits(t)
		await t.tap_key(KEY_ESCAPE)
	t.node("Player").die()
	await t.seconds(1.35)
	await _talk(t, 10)
	t.check(t.node(ROWS + "Questions").get_child_count() == 2, "ordinary topics still there")
	await t.tap_key(KEY_ESCAPE)


func case_later_request(t) -> void:
	GameProgress.save_level(STAGE % 6, 16)
	await _talk(t, 6)
	await t.tap_key(KEY_ENTER)
	await _talk(t, 9)
	await _choose(t, t.node(ROWS + "Pay"))
	t.check(GameProgress.account().bank == 6 and t.node("Shopkeeper").dressed, "later chance at the lighthouse")
	await t.tap_key(KEY_ESCAPE)


func case_steal_the_dance(t) -> void:
	GameProgress.save_level(STAGE % 7, 7)
	await _talk(t, 7, "RedPanda")
	var questions = t.node(ROWS + "Questions")
	t.check(not questions.get_child(1).visible, "hide punch line")
	await _choose(t, questions.get_child(0))
	t.check(questions.get_child(1).visible and "pigeon" in t.node(SPEECH + "Message").text, "follow-up unlocked")
	await t.tap_key(KEY_ESCAPE)
	await _talk(t, 7, "RedPanda")
	await _choose(t, t.node(ROWS + "Questions").get_child(0))
	t.check(GameProgress.journal.earned("cards"), "follow-up on a later visit")
	var player: Player = t.node("Player")
	var start := player.position
	var sprite: AnimatedSprite2D = t.node("Player/AnimatedSprite2D")
	var pose := sprite.position
	await _choose(t, t.node(ROWS + "Dance"))
	await t.frames(10)
	t.check(t.node("Unlocks/Banner").visible and t.node("Unlocks/Banner")._cards.size() == 2, "pigeon and dance stack during performance")
	t.check(t.paused and sprite.position != pose and player.position == start, "feet move without moving hitbox")
	var panda = t.node("RedPanda")
	t.check(await t.until(func(): return panda.get_node("Callout").visible, 1.5), "panda protests")
	t.check(panda.get_node("Callout").text == "That's my line!", "correct line")
	t.check(sprite.position == pose and sprite.rotation == 0, "pose restored")
	await t.seconds(1.6)
	t.check(not t.paused and not panda.visible, "smoke then resume")
	var account := GameProgress.account()
	t.check(GameProgress.journal.earned("dance") and not GameProgress.journal.earned("debt"), "dance award only")
	t.check(account.bank == 7 and account.panda_deals.is_empty() and account.outdanced, "free outcome")
	player.die()
	await t.seconds(1.4)
	t.check(not t.current_scene.get_node("RedPanda").visible, "still gone")
	GameProgress.save_level("")
	await t.open(STAGE % 7)
	t.check(t.node("RedPanda").visible, "back next run")


func case_stars_after_an_earlier_death(t) -> void:
	GameProgress.save_level(STAGE % 2, 2)
	await t.open(STAGE % 2)
	t.node("Player").die()
	await t.seconds(1.4)
	await _talk(t, 2, "RedPanda")
	await _choose(t, t.node(ROWS + "Pay"))
	t.check(t.scene.has_node("Player/StarTrail"), "buy even if already missing a heart")
	t.node("Player").drown()
	await t.frames(3)
	t.check(not t.scene.has_node("Player/StarTrail"), "drowning ends trail immediately")
	await t.seconds(1.4)
	t.check(GameProgress.account().lives == 1 and not t.current_scene.has_node("Player/StarTrail"), "stays off")


func case_legacy_profile(t) -> void:
	var file := ConfigFile.new()
	file.set_value("shop", "bank", 13)
	file.set_value("shop", "owned", [0, 3])
	file.set_value("shop", "suit", 3)
	file.set_value("shop", "hoodie", true)
	file.set_value("run", "hearts", 1)
	file.set_value("run", "panda_deals", [0, 2])
	file.set_value("run", "outdanced", true)
	file.set_value("progress", "level", STAGE % 7)
	t.check(file.save(GameProgress.path) == OK, "seed old profile")
	var data := GameProgress.account()
	t.check(data.owned == [0, 3] and data.suit == 3 and data.bank == 13, "keep wardrobe and coins")
	t.check(GameProgress.continue_level("") == STAGE % 7, "keep checkpoint")
	t.check(not data.hoodie and data.lives == 3 and data.panda_deals.is_empty() and not data.outdanced, "ignore old run")
	data.hoodie = true
	data.panda_deals = [0]
	GameProgress.store_account(data)
	file = ConfigFile.new()
	t.check(file.load(GameProgress.path) == OK, "reread profile")
	t.check(not file.has_section("run") and not file.has_section_key("shop", "hoodie"), "no temporary state on disk")


func case_grandpa_farewell(t) -> void:
	await _talk(t, 1)
	var questions = t.node(ROWS + "Questions")
	await _choose(t, questions.get_child(0))
	t.check("hat" in t.node(SPEECH + "Message").text, "panda in a hat")
	await t.tap_key(KEY_ESCAPE)
	await _talk(t, 1)
	questions = t.node(ROWS + "Questions")
	t.check(questions.get_child_count() == 1 and questions.get_child(0).text == "Just passing through.", "only unused topic")
	await _choose(t, questions.get_child(0))
	await t.tap_key(KEY_ENTER)
	await _talk(t, 1)
	t.check(not t.node(ROWS + "Questions").visible and t.node(ROWS + "Back").has_focus(), "farewell on return")
	await t.tap_key(KEY_ENTER)
	t.check(not t.paused, "goodbye resumes play")


func case_broke_banter(t) -> void:
	var heard := []
	for offer in [[2, "RedPanda"], [5, "RedPanda"], [6, "Shopkeeper"], [7, "RedPanda"], [9, "RedPanda"], [9, "Shopkeeper"]]:
		var n: int = offer[0]
		var name: String = offer[1]
		await _talk(t, n, name)
		var actor: TrailGuide = t.node(name)
		var pay: Button = t.node(ROWS + "Pay")
		var before := GameProgress.account()
		var questions = t.node(ROWS + "Questions")
		var first: Button = questions.get_child(0)
		await t.tap_key(KEY_UP)
		t.check(not pay.disabled and pay.has_focus(), "insufficient funds still selectable")
		await t.tap_key(KEY_ENTER)
		await t.frames(5)
		_fits(t)
		t.check(t.paused and pay.has_focus() and first.visible, "shortfall preserves offer and questions")
		t.check(t.node(SPEECH + "Message").text == actor.shortfall_reply and actor.shortfall_reply not in heard, "distinct shortfall reply")
		heard.append(actor.shortfall_reply)
		t.check(GameProgress.account() == before and GameProgress.journal.total() == 0, "no debit, deal or achievement")
		await _choose(t, first)
		t.check(t.node(SPEECH + "Message").text == actor.replies[first.text], "can still ask")
		await t.tap_key(KEY_Q)


func case_grandpa_talk_cue(t) -> void:
	await t.open(STAGE % 1)
	var actor = t.node("Shopkeeper")
	for frame in actor.sprite_frames.get_frame_count("idle"):
		var texture: Texture2D = actor.sprite_frames.get_frame_texture("idle", frame)
		t.check(texture.resource_path.get_file() in ["grandpa_0.png", "grandpa_1.png"], "open-eye frames only")
	for side in [-1, 1]:
		await t.place("Player", actor.position + Vector2(24 * side, 0), 8)
		t.check(t.node("HUD/Hint").text == "[N] Talk to Grandpa", "single N on either side")
		await t.tap_key(KEY_N)
		await t.frames(15)
		t.check(t.node("HUD/Hint").text.is_empty(), "cue hidden in conversation")
		await t.tap_key(KEY_ENTER)
		for row in ["PlayerLine", "Speaker"]:
			var message: Label = t.node(ROWS + row + "/Speech/Message")
			t.check(message.get_theme_color("font_color").is_equal_approx(Color(0.243, 0.255, 0.333)), "inherits gray dialogue ink")
		await t.tap_key(KEY_Q)
	await t.place("Player", actor.position + Vector2.RIGHT * 60, 6)
	t.check(t.node("HUD/Hint").text.is_empty(), "no distant N")
