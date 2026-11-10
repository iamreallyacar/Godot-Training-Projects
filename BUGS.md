# BUGS

## Open

- `BUG-9` `save_load_host_test.gd` `test_two_clients_on_two_maps_defeat_an_enemy_save_reload_and_see_the_same_state` fails now and then - Medium
	- Symptoms: `_defeat` asserts "The enemy outlasted 2000 blows", then the save comparisons fail. Seen once in five full runs; the rerun passed
	- Cause: unknown. The fight is not seeded, so some roll sequence keeps the enemy alive for 2000 turns: endless misses, or healing that outpaces the damage
	- Status: not reproduced
- `BUG-8` A combat text from just before a client is sent to the Title Screen shows again when it rejoins - Low
	- Symptoms: after a load sent the client away within 0.8 seconds of its last attack, a faded "1" stood over the empty tile once it joined again
	- Cause: read from the code, not proved. `scripts/main.gd` disables `MapView` on the Title Screen, which stops the tween of a text under `CombatText`, so the text finishes after the next join
	- Status: seen only in a scripted run. No state is wrong, and it goes by itself
- `BUG-7` `ERROR: platform/linuxbsd/x11/display_server_x11.cpp:1335 - Unhandled XServer error: BadWindow (invalid Window parameter)` logged after saving and returning to title - Low
	- Symptoms: Major opcode 20 (`X_GetProperty`), serial 0, logged to the Godot console immediately after saving and returning to title screen. The window did not abruptly close
	- Cause: Asynchronous X11 protocol race condition in Godot's Linux/X11 display server (`default_window_error_handler`). An `XGetWindowProperty` request was processed by the X server for a window state that was being altered or invalidated by the window manager during focus change or scene unload. The engine handler returns 0 and does not terminate execution
	- Status: Engine/platform level race condition (tracked upstream in Godot issues #102633 and #103978). Logged for tracking. It was seen with the old save and title screens; whether it still happens with the rebuilt Title Screen and Pause Menu has not been checked
