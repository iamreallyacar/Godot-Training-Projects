> Player-facing requirements: [[Features/Save and Load]]

Files: `scripts/autoload/save_manager.gd` (autoload `SaveManager`), `scripts/game/game_scene.gd` ("Save & Load" section), `scripts/characters/character.gd` (`save`, `load_data`), `scripts/ui/save_load_menu.gd` (see [[Implementation/User Interface#Save List]])

# Saving

## Save files

- [x] JSON files in `user://saves/`, written with tab indentation
- [x] `get_next_save_file_name()` returns `save_N.json` using the highest existing number plus one
- [x] `save_game` adds `last_saved_time` (Unix time, used to find the latest save) and `last_saved_display` (readable)
- [x] `get_save_time` falls back to the file's modified time for saves that predate `last_saved_time`
- [x] `current_save_file` remembers which file the current game belongs to. New Game sets it to a new name; saving and loading set it to the file used
- [x] Saving from the pause menu writes to `current_save_file`, or a new name if empty

## Save data

`_build_save_data()` returns:

```
{
  "version": SAVE_VERSION,
  "total_ticks": ...,
  "next_entity_id": ...,
  "characters": { "<entity id as text>": <Character.save()>, ... }
}
```

- [x] Characters are keyed by entity ID, so nothing depends on node order or hardcoded names like `"player"`
- [x] JSON keys are always text and numbers come back as floats, so IDs go through `str()` and `int()` and other numbers through `int()` or `float()`
- [x] `SAVE_VERSION` (in `game_scene.gd`, currently 4) goes up whenever the format changes
- [ ] Save more of the world as it appears (inventory, maps, relationships)

# Loading

- [x] `SaveManager.load_game(file_name)` returns the parsed Dictionary, or an empty one on failure
- [x] The title screen puts the data in `SaveManager.pending_save_data` before changing scene. The Game Scene applies it in `_start_as_host` and clears it
- [x] From the pause menu, `load_requested` makes the Game Scene load and apply the file, then `_match_characters_to_joined_players`
- [x] `_apply_save_data` returns false for saves older than `SAVE_VERSION`, with a warning
- [x] `_apply_save_data` despawns every character, resets `next_entity_id`, then respawns characters in entity ID order. This also cancels queued actions and paths
- [x] `next_entity_id` only ever goes up, so IDs are never reused
- [ ] Convert old saves to the current format instead of refusing them
- Known issue: if a save is refused, the game starts a new world but `current_save_file` still points at the refused file, so saving would overwrite it.
- Known issue: saved players keep their `player_id`. Clients get a different one on every connection (see [[Implementation/Multiplayer#Player IDs]]), so their saved characters don't come back.
