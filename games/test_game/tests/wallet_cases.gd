extends RefCounted
## The HUD counts locations. Wallet funds are the saved balance plus live pickups.
const ORCHARD := "res://scenes/levels/level_04.tscn"
const SHOP := "Wayside/Center/Paper/Rows/"
const TALK := "Wayside/Center/Conversation/Rows/"


func _start(t, bank: int, lives: int = 2) -> void:
	GameProgress.save_level(ORCHARD, bank)
	var account := GameProgress.account()
	account.lives = lives
	GameProgress.store_account(account)
	await t.open(ORCHARD)


func _shop(t) -> void:
	await t.place("Player", t.node("Market").position, 5)
	await t.tap_key(KEY_E)
	await t.frames(17)
	t.check(t.paused and t.node(SHOP + "Life").has_focus(), "market open")


func _retry(t) -> void:
	await t.tap_key(KEY_ESCAPE)
	await t.frames(18)
	await t.tap_key(KEY_DOWN)
	await t.tap_key(KEY_ENTER)
	await t.frames(8)
	t.scene = t.current_scene
	t.check(not t.paused and t.scene.scene_file_path == ORCHARD, "retried Orchard Gate")


func case_heart_with_last_coin(t) -> void:
	await _start(t, 14)
	await _shop(t)
	await t.tap_key(KEY_ENTER)
	t.check(t.node(SHOP + "Wallet/Message").text == "Need 1 more coin", "one short")
	await t.tap_key(KEY_ESCAPE)
	await t.place("Player", t.node("Coins/Coin02").position, 4)
	await t.tap_key(KEY_ESCAPE)
	await t.frames(18)
	t.check(t.node("PauseMenu/%LevelStats/%CoinsValue").text == "15", "Pause includes the pickup")
	await t.tap_key(KEY_ESCAPE)
	await _shop(t)
	t.check(t.node(SHOP + "Wallet/Message").text == "15 coins", "14 saved plus one found")
	await t.tap_key(KEY_ENTER)
	t.check(t.node(SHOP + "Wallet/Message").text == "0 coins", "the market shows the deduction")
	t.check(GameProgress.account().lives == 3 and GameProgress.journal.earned("heart"), "heart purchased")
	await t.tap_key(KEY_ESCAPE)
	await t.place("Player", t.node("Coins/Coin03").position, 4)
	t.check(t.scene.get_progress().wallet == 1 and t.scene.get_progress().coins == 2, "spending keeps HUD credit")
	await _retry(t)
	t.check(t.node("Coins/Coin02") == null and t.node("Coins/Coin03") != null, "only the unspent coin returns")
	t.check(t.node("HUD/CoinCounter/CoinLabel").text == "1 / 7", "spent coin counts on retry")
	t.check(t.scene.get_progress().wallet == 0 and GameProgress.account().lives == 3, "no refund")
	for coin in t.node("Coins").get_children():
		await t.place("Player", coin.position, 3)
	t.check(t.scene.get_progress().coins == 7 and t.scene.get_progress().wallet == 6, "seven found, six spendable")
	await t.place("Player", t.node("GoalFlag").position, 6)
	t.check(GameProgress.journal.earned("coins") and GameProgress.journal.progress("heist") == 1, "both badges count spent coins")
	t.check(GameProgress.account().bank == 6 and GameProgress.account().spent.is_empty(), "flag deposits only six")
	t.node("GoalFlag").reached.emit()
	t.check(GameProgress.account().bank == 6, "no second deposit")


func case_suit_then_death(t) -> void:
	await _start(t, 29)
	for name in ["Coin03", "Coin02"]:
		await t.place("Player", t.node("Coins/" + name).position, 4)
	await _shop(t)
	await t.tap_key(KEY_DOWN)
	await t.tap_key(KEY_DOWN)
	await t.tap_key(KEY_ENTER)
	await t.tap_key(KEY_ENTER)
	t.check(t.scene.get_progress().wallet == 1 and GameProgress.account().suit == 1, "Frost charged once")
	await t.tap_key(KEY_ESCAPE)
	t.node("Player").die()
	await t.seconds(1.4)
	t.scene = t.current_scene
	t.check(t.node("Coins/Coin03") == null and t.node("Coins/Coin02") != null, "spend in pickup order")
	t.check(t.scene.get_progress().wallet == 0 and GameProgress.account().lives == 1, "death drops only unspent pickups")
	GameProgress.reset_run()
	await t.open(ORCHARD)
	t.check(GameProgress.account().lives == 1 and t.scene.get_progress().coins == 1, "disk retains hearts and spent credit")
	t.node("Player").die()
	await t.seconds(1.4)
	t.check(GameProgress.account().spent.is_empty() and GameProgress.account().lives == 3, "Game Over clears checkpoint")
	t.check(GameProgress.account().suit == 1, "suit survives Game Over")


func case_bank_first_and_resets(t) -> void:
	await _start(t, 16)
	await t.place("Player", t.node("Coins/Coin02").position, 4)
	await _shop(t)
	await t.tap_key(KEY_ENTER)
	await t.tap_key(KEY_ESCAPE)
	t.check(t.scene.get_progress().wallet == 2, "one saved and one local left")
	await _retry(t)
	t.check(t.scene.get_progress().wallet == 1 and t.scene.get_progress().coins == 0, "saved coins pay first")
	for finish in [true, false]:
		var data := GameProgress.account()
		data.lives = 1
		data.bank = 0
		data.pickups = ["a", "b", "c", "d"]
		t.check(GameProgress.purchase(data, 2, {}) and GameProgress.purchase(data, 1, {}), "multiple debits")
		t.check(data.spent == ["a", "b", "c"] and GameProgress.wallet(data) == 1, "no repeated location")
		if finish:
			GameProgress.save_level("", data.pickups.size())
			t.check(GameProgress.account().bank == 1, "surplus retained")
		else:
			GameProgress.clear_checkpoint_and_wallet()
			t.check(GameProgress.account().bank == 0, "New Run clears funds")
		t.check(GameProgress.account().spent.is_empty() and GameProgress.account().lives == 3, "fresh run")


func case_guide_payments(t) -> void:
	for stage in [2, 6]:
		var path := Level.Campaign.MAP % stage
		var cost := 2 if stage == 2 else 10
		GameProgress.save_level(path, cost - 1)
		await t.open(path)
		var coin: Node2D = t.node("Coins").get_child(0)
		await t.place("Player", coin.position, 4)
		var guide: TrailGuide = t.node("RedPanda" if stage == 2 else "Shopkeeper")
		await t.place("Player", guide.position + guide.talk_offset + Vector2.LEFT * 14)
		await t.tap_key(KEY_N)
		await t.frames(16)
		t.check(t.node(TALK + "Speaker/Speech/Header/Balance").text == "%d coins" % cost, "offer sees live wallet")
		await t.tap_key(KEY_UP)
		await t.tap_key(KEY_ENTER)
		t.check(GameProgress.account().spent.size() == 1 and t.scene.get_progress().wallet == 0, "paid at stage %d" % stage)
		t.check(GameProgress.journal.earned("fool" if stage == 2 else "hoodie"), "deal applied")
		if t.paused:
			await t.tap_key(KEY_ESCAPE)
		await t.open(path)
		t.check(t.scene.get_progress().coins == 1 and t.scene.get_progress().wallet == 0, "spent credit survives reload")


func case_failed_purchase(t) -> void:
	var data := GameProgress.account()
	data.bank = 14
	data.pickups = ["coin"]
	var before := data.duplicate(true)
	t.check(not GameProgress.purchase(data, 30, {"suit": 1}), "cannot overspend")
	var original := GameProgress.path
	GameProgress.path = original + "/missing/profile.cfg"
	var ok := GameProgress.purchase(data, 15, {"hoodie": true})
	GameProgress.path = original
	t.check(not ok and data == before and not GameProgress.account().hoodie, "failed save changes nothing")


func case_first_map_relaunch(t) -> void:
	await t.open(Level.Campaign.FIRST)
	t.node("Player").die()
	await t.seconds(1.4)
	GameProgress.reset_run()
	GameProgress.journal = null
	await t.open(Level.Campaign.FIRST)
	t.check(t.scene._account.lives == 2, "lost heart saved before the first flag")
	t.check(t.scene.get_progress().deaths == 1, "first-map death survives relaunch")
	for stage in range(1, Level.Campaign.count() + 1):
		GameProgress.journal.flag(stage, false, false)
	t.check(not GameProgress.journal.earned("perfect"), "relaunch cannot buy back One Take")


## Before v1.1.0 there was no counter on disk. A heart purchase must never
## subtract the inferred death or a later death from the same run.
func case_legacy_hearts_and_retry(t) -> void:
	var legacy := ConfigFile.new()
	legacy.set_value("progress", "level", ORCHARD)
	legacy.set_value("progress", "lives", 2)
	legacy.set_value("shop", "bank", 15)
	t.check(legacy.save(GameProgress.path) == OK, "wrote an old checkpoint")
	await t.open(ORCHARD)
	t.check(t.scene.get_progress().deaths == 1, "infer one missing heart")
	await _shop(t)
	await t.tap_key(KEY_ENTER)
	await t.tap_key(KEY_ESCAPE)
	await _retry(t)
	t.check(t.scene._account.lives == 3 and t.scene.get_progress().deaths == 1, "healing and Retry keep the death")
	t.node("Player").die()
	await t.seconds(1.4)
	t.check(t.current_scene.get_progress().deaths == 2, "subsequent losses still count")
