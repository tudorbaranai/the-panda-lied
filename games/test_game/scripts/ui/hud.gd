class_name Hud
extends CanvasLayer
## Coin counter and centered messages.

@onready var _coin_label: Label = %CoinLabel
@onready var _message_label: Label = %MessageLabel


func _ready() -> void:
	_message_label.hide()


func set_coins(collected: int, total: int) -> void:
	_coin_label.text = "%d / %d" % [collected, total]


func show_message(text: String) -> void:
	_message_label.text = text
	_message_label.show()
