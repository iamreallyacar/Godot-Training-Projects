# Open

- `BUG-7` `ERROR: platform/linuxbsd/x11/display_server_x11.cpp:1335 - Unhandled XServer error: BadWindow (invalid Window parameter)` logged after saving and returning to title - Low
	- Symptoms: Major opcode 20 (`X_GetProperty`), serial 0, logged to the Godot console immediately after saving and returning to title screen. The window did not abruptly close
	- Cause: Asynchronous X11 protocol race condition in Godot's Linux/X11 display server (`default_window_error_handler`). An `XGetWindowProperty` request was processed by the X server for a window state that was being altered or invalidated by the window manager during focus change or scene unload. The engine handler returns 0 and does not terminate execution
	- Status: Engine/platform level race condition (tracked upstream in Godot issues #102633 and #103978). Logged for tracking. The save and title screens it appeared on were removed with the old code, so it cannot be reproduced until they are rebuilt
