> Player-facing requirements: [[Features/Save and Load]]

Files: `scripts/autoload/save_manager.gd` (autoload `SaveManager`), `scripts/game/game_scene.gd` ("Save & Load" section), `scripts/entities/entity.gd`, `scripts/characters/character.gd` and `scripts/items/ground_item.gd` (`save`, `load_data`), `scripts/ui/save_load_menu.gd` (see [[Implementation/User Interface#Save List]])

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
  "entities": { "<entity id as text>": <Entity.save()>, ... }
}
```

Every entity's data starts with `"kind"` (`"character"` or `"ground_item"`), `"grid_x"` and `"grid_y"`. Characters add species, class, team, player ID, energy and inventory; ground items add item and count.

- [x] Entities are keyed by entity ID, so nothing depends on node order or hardcoded names like `"player"`
- [x] `"kind"` picks the scene to rebuild from `ENTITY_SCENES` in `game_scene.gd`
- [x] JSON keys are always text and numbers come back as floats, so IDs go through `str()` and `int()` and other numbers through `int()` or `float()`
- [x] `SAVE_VERSION` (in `game_scene.gd`, currently 5) goes up only when old saves can't be read correctly anymore. Adding a field with a sensible default, like the inventory, doesn't need it
- [x] Inventories are saved with their character
- [ ] Save more of the world as it appears (maps, relationships)

# Loading

- [x] `SaveManager.load_game(file_name)` returns the parsed Dictionary, or an empty one on failure
- [x] The title screen puts the data in `SaveManager.pending_save_data` before changing scene. The Game Scene applies it in `_start_as_host` and clears it
- [x] From the pause menu, `load_requested` makes the Game Scene load and apply the file, then `_match_characters_to_joined_players`
- [x] `_apply_save_data` returns false for saves older than `SAVE_VERSION`, with a warning
- [x] `_apply_save_data` despawns every entity, resets `next_entity_id`, then respawns entities in entity ID order. This also cancels queued actions and paths
- [x] `next_entity_id` only ever goes up, so IDs are never reused
- [x] A save refused at startup starts a new world with `current_save_file` cleared, so the refused file is never overwritten
- [x] A save refused from the pause menu keeps the current world and puts `current_save_file` back to the file that world came from
- [ ] Convert old saves to the current format instead of refusing them
- Known issue: saved players keep their `player_id`. Clients get a different one on every connection (see [[Implementation/Multiplayer#Player IDs]]), so their saved characters don't come back.
