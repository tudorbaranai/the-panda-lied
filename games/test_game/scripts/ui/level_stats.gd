class_name LevelStats
extends VBoxContainer
## The stats block every menu shows: coins, distance with a progress bar,
## deaths and time. One scene, so the death screen and the pause menu can't drift apart.

@onready var _coins_value: Label = %CoinsValue
@onready var _distance_value: Label = %DistanceValue
@onready var _distance_bar: ProgressBar = %DistanceBar
@onready var _deaths_value: Label = %DeathsValue
@onready var _time_value: Label = %TimeValue


func show_progress(progress: LevelProgress) -> void:
	_coins_value.text = "%d / %d" % [progress.coins, progress.coins_total]
	_distance_value.text = "%d%%" % progress.distance_percent
	_distance_bar.value = progress.distance_percent
	_deaths_value.text = str(progress.deaths)
	_time_value.text = progress.time_text()
