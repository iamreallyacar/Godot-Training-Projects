# Open

- `BUG-7` `ERROR: platform/linuxbsd/x11/display_server_x11.cpp:1335 - Unhandled XServer error: BadWindow (invalid Window parameter)` logged after saving and returning to title - Low
	- Symptoms: Major opcode 20 (`X_GetProperty`), serial 0, logged to the Godot console immediately after saving and returning to title screen. The window did not abruptly close
	- Cause: Asynchronous X11 protocol race condition in Godot's Linux/X11 display server (`default_window_error_handler`). An `XGetWindowProperty` request was processed by the X server for a window state that was being altered or invalidated by the window manager during focus change or scene unload. The engine handler returns 0 and does not terminate execution
	- Status: Engine/platform level race condition (tracked upstream in Godot issues #102633 and #103978). Logged for tracking

- `BUG-8` Pressing Resume when inside a testing map sends the player into the last played save map - Medium
	- Symptoms: While playing inside a debug test map scenario, triggering Resume loads the last saved game playthrough and sends the player to that save's map instead of resuming or remaining in the test scenario
	- Repro: Have an existing save file on disk, launch any test scenario from the Test Maps menu (or F6), and press Resume
	- Cause: Test maps run standalone in an isolated environment without a standard Session instance; pressing Resume falls back to `TTL-6` / `SaveManager.get_latest_save_file()` logic, loading the previous save file into `GameScene` rather than resuming the active test map context
	- Status: Open

- `BUG-9` `INTEGER_DIVISION` warning in `maps.gd:235` when starting a new game - Low
	- Symptoms: Engine outputs `W 0:00:09:287 GDScript::reload: Integer division. Decimal part will be discarded.` (<GDScript Error>INTEGER_DIVISION) at `maps.gd:235 @ GDScript::reload()` upon starting a new game or script reload
	- Repro: Start a new game from the title screen
	- Cause: `Maps.calculate_danger_level_from_reputation` performs `(rep / REPUTATION_PER_DANGER_LEVEL)` where both operands are integers (`int / int`), triggering GDScript's integer division warning
	- Status: Open
