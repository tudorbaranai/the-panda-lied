extends RefCounted

const ORCHARD := "res://scenes/levels/level_04.tscn"
const QUAY := "res://scenes/levels/level_05.tscn"


func case_campaign_links(t) -> void:
	for n in range(1, 10):
		await t.open("res://scenes/levels/level_%02d.tscn" % n)
		t.check(t.scene.next_level == "res://scenes/levels/level_%02d.tscn" % (n + 1), "stage %d links forward" % n)
		if n >= 4:
			t.check(t.scene.has_node("Market") == (n % 2 == 0), "markets on even stages")


func case_guide_and_market(t) -> void:
	GameProgress.save_level(ORCHARD, 9)
	await t.open(ORCHARD)
	await t.tap_key(KEY_E)
	t.check(not t.paused, "can't buy from the guide")
	await t.tap_key(KEY_N)
	t.check(t.paused and t.node("Wayside").visible, "talk pauses the level")
	await t.tap_key(KEY_ESCAPE)
	await t.hold("move_right", 0.72)
	await t.tap_key(KEY_N)
	t.check(not t.paused, "can't talk from the shop")
	await t.tap_key(KEY_E)
	await t.frames(18)
	t.check(t.paused and t.node("Wayside").visible, "shop open")
	await t.tap_key(KEY_ENTER)
	t.check(GameProgress.account().lives == 1 and GameProgress.account().bank == 6, "paid once for one life")
	await t.tap_key(KEY_DOWN)
	await t.tap_key(KEY_DOWN)
	await t.tap_key(KEY_ENTER)
	t.check(GameProgress.account().suit == 1 and GameProgress.account().bank == 0, "Frost purchased")
	await t.tap_key(KEY_DOWN)
	await t.tap_key(KEY_ENTER)
	t.check(GameProgress.account().suit == 1 and GameProgress.account().owned.size() == 2, "can't overspend")
	await t.tap_key(KEY_ESCAPE)
	t.check(not t.paused and GameProgress.continue_level("") == ORCHARD, "close without losing progress")
	await t.open(QUAY)
	var sprite: AnimatedSprite2D = t.node("Player/AnimatedSprite2D")
	var frame := sprite.sprite_frames.get_frame_texture("idle", 0) as AtlasTexture
	t.check(frame.region.position.x == 48, "equipped suit carried into next level")


func case_water_revive_then_retry(t) -> void:
	GameProgress.save_level(QUAY)
	var data := GameProgress.account()
	data.lives = 1
	GameProgress.store_account(data)
	await t.open(QUAY)
	var player: Player = t.node("Player")
	await t.place("Player", Vector2(76.5 * 18, 11 * 18))
	t.check(t.scene._checkpoint, "heart active")
	await t.place("Player", Vector2(101 * 18, 14 * 18 - 8), 0)
	t.check(await t.until(func(): return player.is_dead, 0.4), "water kills on contact")
	t.check(player.position.y < 270, "hit at wave height before falling below screen")
	await t.seconds(0.9)
	t.check(not player.is_dead and player.position.distance_to(Vector2(76.5 * 18, 198)) < 2, "back at the heart")
	t.check(GameProgress.account().lives == 0, "revive costs one life")
	await t.place("Player", Vector2(101 * 18, 14 * 18 - 8), 0)
	await t.seconds(1.4)
	t.check(t.paused and t.node("DeathScreen").visible, "ordinary death with no spare lives")
	await t.tap_key(KEY_ENTER)
	await t.frames(10)
	t.check(not t.paused and t.current_scene != t.scene and t.current_scene.scene_file_path == QUAY, "retry same level")
	t.check(t.current_scene.get_node("Player").position.x == 81, "back at the start")


func case_drill_from_above(t) -> void:
	await t.open(ORCHARD)
	var drill: Node2D = t.node("Enemies/Drill")
	await t.place("Player", drill.position + Vector2(-7, -46), 0)
	await t.frames(24)
	t.check(t.node("Player").is_dead and is_instance_valid(drill), "red spike beats a stomp")


func case_bank_at_flag(t) -> void:
	await t.open(ORCHARD)
	var coin: Node2D = t.node("Coins/Coin01")
	await t.place("Player", coin.position, 4)
	t.check(t.scene.get_progress().coins == 1 and GameProgress.account().bank == 0, "unbanked until flag")
	await t.place("Player", t.node("GoalFlag").position, 6)
	t.check(GameProgress.account().bank == 1 and GameProgress.continue_level("") == QUAY, "flag saves stage and deposit")


func case_saw_contact(t) -> void:
	await t.open("res://scenes/levels/level_08.tscn")
	await t.place("Player", t.node("Saw").position + Vector2(0, 7), 3)
	t.check(t.node("Player").is_dead, "a low wheel hits the player")


func case_last_light_message(t) -> void:
	await t.open("res://scenes/levels/level_10.tscn")
	await t.place("Player", t.node("GoalFlag").position, 6)
	t.check(t.node("HUD/MessageLabel").text.begins_with("All 10 levels clear!"), "campaign clear message")


func case_safe_checkpoints(t) -> void:
	for n in range(4, 11):
		await t.open("res://scenes/levels/level_%02d.tscn" % n)
		var feet: Vector2 = t.node("Beacon").position + Vector2(0, 9)
		await t.place("Player", feet)
		var player: Player = t.node("Player")
		t.check(not player.is_dead and player.is_on_floor() and player.position.distance_to(feet) < 1, "stage %d respawn" % n)


func _ride_back(t, path: String, shore: Vector2, run_up: int) -> void:
	await t.open(path)
	var ferry: AnimatableBody2D = t.node("Ferry")
	var far: float = ferry.position.x + ferry.travel.x
	var start := ferry.position.x
	await t.place("Player", (shore + Vector2(run_up, 0)) * 18)
	var player: Player = t.node("Player")
	t.check(await t.until(func(): return ferry.position.x > far - 1, 7.0), "reaches far shore")
	t.press("move_left")
	await t.until(func(): return player.position.x <= shore.x * 18 + 8, 1.0)
	t.press("jump")
	await t.until(func(): return player.position.x <= far + 5, 1.0)
	t.release("move_left")
	t.release("jump")
	await t.frames(33)
	t.check(player.is_on_floor() and absf(player.position.x - ferry.position.x) < 18, "board from right with %d tiles" % run_up)
	await t.until(func(): return ferry.position.x < start + 1, 7.0)
	t.check(not player.is_dead and absf(player.position.x - start) < 18, "ride to left bank")
	t.press("move_left")
	await t.hold("jump", 0.41)
	t.release("move_left")
	await t.frames(35)
	t.check(player.is_on_floor() and player.position.x < start - 28, "jump back onto land")


func case_blue_return_run_up_1(t) -> void:
	await _ride_back(t, QUAY, Vector2(38, 11), 1)


func case_blue_return_run_up_2(t) -> void:
	await _ride_back(t, QUAY, Vector2(38, 11), 2)


func case_bat_return_run_up_1(t) -> void:
	await _ride_back(t, "res://scenes/levels/level_06.tscn", Vector2(49, 9), 1)


func case_bat_return_run_up_2(t) -> void:
	await _ride_back(t, "res://scenes/levels/level_06.tscn", Vector2(49, 9), 2)
