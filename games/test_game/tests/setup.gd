extends RefCounted
## Runs before every case (the playtest runner calls before_each when given this folder).
## Points the saved Options at a test file and starts each case from the defaults,
## so a test run never reads or changes the player's own settings.

const TEST_SETTINGS := "user://test_settings.cfg"


func before_each(_t) -> void:
	GameSettings.path = TEST_SETTINGS
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	GameSettings.reset_values()
	GameSettings.apply_volumes()
