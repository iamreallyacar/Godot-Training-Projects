> Player-facing requirements: [[Features/Save and Load]]

Files: `scripts/autoload/save_manager.gd` (autoload `SaveManager`), `scripts/game/game_scene.gd` ("Save & Load" section), `scripts/entities/entity.gd`, `scripts/characters/character.gd` and `scripts/items/ground_item.gd` (`save`, `load_data`), `scripts/ui/save_load_menu.gd` (see [[Implementation/User Interface#Save List]])

# Saving

- [x] `SAV-1` Saves record a Unix time (to find the latest save) and a readable one. Older saves fall back to the file's modified time
- [x] `SAV-2` New saves are `save_N.json`, using the highest existing number plus one
- [x] `SAV-3` The current game remembers its save file; saving writes to it, or to a new name if there is none
- [x] `SAV-4` Only the host saves (see [[Implementation/Multiplayer#Host Controls]])
- Notes: JSON files in `user://saves/`

# What a Save Stores

- [x] `SDT-1` `_build_save_data()` returns the self-contained structure below
- [x] `SDT-2` `total_ticks`
- [x] `SDT-3` Every entity, with its inventory saved with its character
- [x] `SDT-3` `away_players`: the characters of players who weren't in the game, by player ID (see [[Implementation/Multiplayer#Player IDs]])
- [ ] Save more of the world as it appears (maps, relationships)
- [ ] `SDT-3` Save each character's stats once they can change permanently (levelling, `DTH-7`). Today `_calculate_stats` rebuilds them from species and class on load, so changed stats would be lost

```
{
  "version": SAVE_VERSION,
  "total_ticks": ...,
  "next_entity_id": ...,
  "entities": { "<entity id as text>": <Entity.save()>, ... },
  "away_players": { "<player id>": <Character.save()>, ... }
}
```

Every entity's data starts with `"kind"` (`"character"` or `"ground_item"`), `"grid_x"` and `"grid_y"`. Characters add species, class, team, player ID, energy and inventory; ground items add item and count.

- Notes:
  - Entities are keyed by entity ID, so nothing depends on node order or hardcoded names. `"kind"` picks the scene to rebuild
  - JSON keys are always text and numbers come back as floats, so IDs and numbers are converted on load
  - `SAVE_VERSION` goes up only when old saves can't be read correctly. Adding a field with a sensible default doesn't need it

# Loading

- [x] `LOD-1` The title screen hands the data to the Game Scene before changing scene; from the pause menu, the Game Scene loads and applies the file directly
- [x] `LOD-2` Loading despawns every entity and respawns them in entity ID order, which also cancels queued actions and paths
- [x] `LOD-3` Saves older than `SAVE_VERSION` are refused with a warning
- [x] `LOD-4` Only the host loads
- [x] A refused save never overwrites the file: at startup a new world starts with no current file; from the pause menu the current file is kept
- [ ] Convert old saves to the current format instead of refusing them
- Notes: loading spawns every saved character, then moves the ones whose players haven't joined into `away_players`. Version 6 refuses older saves, whose player IDs were `"host"` and `"peer_<id>"` and would never match a name
