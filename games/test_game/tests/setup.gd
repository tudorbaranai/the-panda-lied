extends RefCounted
## Runs before every case (the playtest runner calls before_each when given this folder).
## Points the saved Options and progress at test files and starts each case from the
## defaults (no progress: Play starts level 1), so a test run never reads or changes
## the player's own settings or progress.

const TEST_SETTINGS := "user://test_settings.cfg"
const TEST_PROGRESS := "user://test_progress.cfg"


func before_each(_t) -> void:
	GameSettings.path = TEST_SETTINGS
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	GameSettings.reset_values()
	GameSettings.apply_volumes()
	GameProgress.path = TEST_PROGRESS
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_PROGRESS))
