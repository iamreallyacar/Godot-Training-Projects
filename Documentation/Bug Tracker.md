# Open

- `BUG-1` Loading a save while clients are connected puts each client straight into the loaded world, skipping the slot picker and Character Creation (breaks [[Features/Multiplayer#Character Slots|JON-8]])
	- Repro: host a game, a client joins, host loads a different save from the pause menu
	- If the loaded save has no character in the client's slot, the client gets a default "Player" character with the starting inventory
	- If the loaded save has a character in that slot, the client silently takes it over, even if it belongs to someone else
	- Cause: loading keeps every connected client registered in the slot they picked in the old world. `_on_pause_menu_load_requested` then calls `_match_characters_to_joined_slots`, which spawns a character for every registered slot, and `_spawn_player_character` falls back to `_build_new_character(slot, {})` when the slot is empty
	- Fix (awaiting test): loading now disconnects every client back to the title screen (`LOD-5`)
