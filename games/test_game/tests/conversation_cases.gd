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


func _choose(t, button: Button) -> void:
	button.grab_focus()
	await t.tap_key(KEY_ENTER)
	await t.frames(4)


func case_all_conversations(t) -> void:
	for n in range(1, 11):
		for name in (["Shopkeeper", "RedPanda"] if n in [2, 5, 7, 9] else ["Shopkeeper"]):
			await _talk(t, n, name)
			var actor: TrailGuide = t.node(name)
			var questions: VBoxContainer = t.node(ROWS + "Questions")
			t.check(questions.get_child_count() > 0, "has player dialogue")
			for button in questions.get_children():
				t.check(button.is_visible_in_tree(), "next line available")
				await _choose(t, button)
				t.check(t.node(ROWS + "PlayerLine/Line").text.ends_with(button.text), "player speaks")
				t.check(t.node(SPEECH + "Message").text == actor.replies[button.text], "reply matches")
				_fits(t)
			await t.tap_key(KEY_ESCAPE)
			t.check(not t.paused and GameProgress.account().bank == 0, "questions cost nothing")


func case_grandpa_outfit(t) -> void:
	GameProgress.save_level(STAGE % 6, 9)
	await _talk(t, 6)
	t.check(t.node(ROWS + "Pay").disabled and t.node(ROWS + "Back").has_focus(), "insufficient funds")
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
	await t.tap_key(KEY_ENTER)
	t.check(not t.paused, "return to play")
	t.node("Player").die()
	await t.seconds(1.35)
	t.check(t.current_scene.get_node("Shopkeeper").dressed, "keeps clothes on respawn")
	GameProgress.save_level("")
	for n in [1, 6, 9, 10]:
		await _talk(t, n)
		t.check(t.node("Shopkeeper").dressed and not t.node(ROWS + "Pay").visible, "keeps clothes in next run")
		t.check("coat" not in t.node(SPEECH + "Message").text, "no repeat begging")
		await _choose(t, t.node(ROWS + "Questions").get_child(-1))
		t.check("teeth" in t.node(SPEECH + "Message").text, "gold chain conversation")
		_fits(t)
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
	var player: Player = t.node("Player")
	var start := player.position
	var sprite: AnimatedSprite2D = t.node("Player/AnimatedSprite2D")
	var pose := sprite.position
	await _choose(t, t.node(ROWS + "Dance"))
	await t.frames(10)
	t.check(t.paused and sprite.position != pose and player.position == start, "feet move without moving hitbox")
	var panda = t.node("RedPanda")
	t.check(await t.until(func(): return panda.get_node("Callout").visible, 1.5), "panda protests")
	t.check(panda.get_node("Callout").text == "That's my line!", "correct line")
	t.check(sprite.position == pose and sprite.rotation == 0, "pose restored")
	await t.seconds(1.6)
	t.check(not t.paused and not panda.visible, "smoke then resume")
	var account := GameProgress.account()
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
