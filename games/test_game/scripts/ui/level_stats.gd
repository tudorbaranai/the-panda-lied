class_name LevelStats
extends VBoxContainer
## Pause shows spendable coins. Game Over still reports the final level's pickups.
const ICONS := preload("res://assets/sprites/ui/pause_icons.png")
const ICON_SIZE := 18

@export var pause_summary := false

@onready var _coins_value: Label = %CoinsValue
@onready var _distance_value: Label = %DistanceValue
@onready var _distance_bar: ProgressBar = %DistanceBar
@onready var _deaths_value: Label = %DeathsValue
@onready var _time_value: Label = %TimeValue


func _ready() -> void:
	if not pause_summary:
		return
	$CoinsRow/Name.text = "Wallet"
	_distance_bar.hide()
	var icons: Array[TextureRect] = [$CoinsRow/Icon, $DistanceRow/Icon, $DeathsRow/Icon, $TimeRow/Icon]
	for i in icons.size():
		var icon := AtlasTexture.new()
		icon.atlas = ICONS
		icon.region = Rect2(i * ICON_SIZE, 0, ICON_SIZE, ICON_SIZE)
		icons[i].custom_minimum_size = icon.get_size()
		icons[i].texture = icon


func show_progress(progress: LevelProgress) -> void:
	_coins_value.text = str(progress.wallet) if pause_summary else "%d / %d" % [progress.coins, progress.coins_total]
	_distance_value.text = "%d%%" % progress.distance_percent
	_distance_bar.value = progress.distance_percent
	_deaths_value.text = str(progress.deaths)
	_time_value.text = progress.time_text()
