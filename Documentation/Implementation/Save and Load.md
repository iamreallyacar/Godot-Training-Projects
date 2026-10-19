> Player-facing requirements: [[Features/Save and Load]]

Files: `scripts/autoload/save_manager.gd` (autoload `SaveManager`), `scripts/game/game_scene.gd` ("Save & Load" section), `scripts/entities/entity.gd`, `scripts/characters/character.gd` and `scripts/items/ground_item.gd` (`save`, `load_data`), `scripts/ui/save_load_menu.gd` (see [[Implementation/User Interface#Save List]])

# Saving

- [x] `SAV-1` `save_game` adds `last_saved_time` (Unix time, used to find the latest save) and `last_saved_display` (readable). `get_save_time` falls back to the file's modified time for saves that predate `last_saved_time`
- [x] `SAV-2` `get_next_save_file_name()` returns `save_N.json` using the highest existing number plus one
- [x] `SAV-3` `current_save_file` remembers which file the current game belongs to. New Game sets it to a new name; saving and loading set it to the file used. Saving from the pause menu writes to `current_save_file`, or a new name if empty
- [x] `SAV-4` The save handler returns early if not the host (see [[Implementation/Multiplayer#Host Controls]])
- [x] JSON files in `user://saves/`, written with tab indentation

# What a Save Stores

- [x] `SDT-1` `_build_save_data()` returns the self-contained structure below
- [x] `SDT-2` `total_ticks`
- [x] `SDT-3` Every entity, with its inventory saved with its character
- [ ] Save more of the world as it appears (maps, relationships)
- [ ] `SDT-3` Save each character's stats once they can change permanently (levelling, `DTH-7`). Today `_calculate_stats` rebuilds them from species and class on load, so changed stats would be lost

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

# Loading

- [x] `LOD-1` `SaveManager.load_game(file_name)` returns the parsed Dictionary, or an empty one on failure. The title screen puts the data in `SaveManager.pending_save_data` before changing scene, and the Game Scene applies it in `_start_as_host` and clears it. From the pause menu, `load_requested` makes the Game Scene load and apply the file, then `_match_characters_to_joined_players`
- [x] `LOD-2` `_apply_save_data` despawns every entity, resets `next_entity_id`, then respawns entities in entity ID order. This also cancels queued actions and paths
- [x] `LOD-3` `_apply_save_data` returns false for saves older than `SAVE_VERSION`, with a warning
- [x] `LOD-4` The load handler returns early if not the host
- [x] `next_entity_id` only ever goes up, so IDs are never reused
- [x] A save refused at startup starts a new world with `current_save_file` cleared, so the refused file is never overwritten
- [x] A save refused from the pause menu keeps the current world and puts `current_save_file` back to the file that world came from
- [ ] Convert old saves to the current format instead of refusing them
- Known issue: saved players keep their `player_id`. Clients get a different one on every connection (see [[Implementation/Multiplayer#Player IDs]]), so their saved characters don't come back.
