class_name LevelProgress
extends RefCounted
## How far the player got in the current level. Built by Level.get_progress()
## and shared by the Pause and Game Over panels.

## Spendable balance, excluding pickups until the flag.
var wallet: int = 0
var coins: int = 0
var coins_total: int = 0
## How far toward the goal flag the player got, 0 to 100.
var distance_percent: int = 0
## Deaths across all levels in this play session.
var deaths: int = 0
## Seconds played in this level, not counting pauses.
var time_seconds: float = 0.0


## Time as minutes:seconds, e.g. "01:23".
func time_text() -> String:
	var total := int(time_seconds)
	return "%02d:%02d" % [total / 60, total % 60]
