# Open


- `BUG-6` Client screen turns grey with the HUD stuck at 5 HP, while the client auto-attacks the NPC at home and the host walks on the world map - High
	- Error: `World.spawn_entity: Cannot call method 'is_server' on a null value` (world.gd, from `_client_spawn_entity`): the client's map had already left the scene tree when the host's spawn arrived
	- 5 HP is one NPC hit from 0, so the client was most likely defeated and sent home; home was unloaded and loaded again because no player was left on it
	- Ruled out: a map replaced under the same name in the same frame still receives RPCs correctly (tested in a separate project)
	- Added: a clear `[Sync]` error naming the map and entity instead of the crash, to narrow it down on the next repro
	- The error appears on the host, while the grey screen is on the client. `_client_spawn_entity` can only run on a client (the host never sends it to itself), so the error most likely came from the client and showed in the editor's Debugger. Next time, check which Debugger session tab shows it
	- Second try (same setup, client defeated): respawned correctly, so it doesn't happen on every defeat. Left open until it shows up again with the `[Sync]` error
