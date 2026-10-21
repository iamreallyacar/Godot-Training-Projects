# Open


- `BUG-5` The error `_push_unhandled_input_internal: Condition "!is_inside_tree()" is true` appeared once more after BUG-1's input fix, about 1.5 minutes into a session - Low
	- Harmless: Godot drops that one input event; nothing in the game changes
	- Not found in the code: clicks on the map are already deferred, and Esc, the inventory key and scene changes don't remove nodes during input
	- Next time: note what was just clicked or pressed (and on host or client), so it can be reproduced
	- Seen again during the `BUG-6` repro (client auto-attacking, then defeated and sent home)
	- Lead: this check fails for a Viewport outside the tree, and dialogs (`AcceptDialog`, `ConfirmationDialog`) are Viewports. No world node is one, so look at which dialogs exist when it happens

- `BUG-6` Client screen turns grey with the HUD stuck at 5 HP, while the client auto-attacks the NPC at home and the host walks on the world map - High
	- Error: `World.spawn_entity: Cannot call method 'is_server' on a null value` (world.gd, from `_client_spawn_entity`): the client's map had already left the scene tree when the host's spawn arrived
	- 5 HP is one NPC hit from 0, so the client was most likely defeated and sent home; home was unloaded and loaded again because no player was left on it
	- Ruled out: a map replaced under the same name in the same frame still receives RPCs correctly (tested in a separate project)
	- Added: a clear `[Sync]` error naming the map and entity instead of the crash, to narrow it down on the next repro
	- Second try (same setup, client defeated): respawned correctly, so it doesn't happen on every defeat. Left open until it shows up again with the `[Sync]` error
