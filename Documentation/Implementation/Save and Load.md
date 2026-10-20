> Player-facing requirements: [[Features/Save and Load]]

Files: `scripts/autoload/save_manager.gd` (autoload `SaveManager`), `scripts/game/session.gd` ("Save & Load" and "Leaving the Game" sections), `scripts/game/maps.gd`, `scripts/game/world/world.gd`, `scripts/game/world_clock.gd` and `scripts/game/slots.gd` (`save`, `load_data`: each saves its own section), `scripts/entities/entity.gd`, `scripts/characters/character.gd` and `scripts/items/ground_item.gd` (`save`, `load_data`), `scripts/ui/save_load_menu.gd` (see [[Implementation/User Interface#Save List]]), `scripts/ui/leave_dialog.gd`, `scripts/autoload/settings.gd` (autoload `Settings`)

# Saving

- [x] `SAV-1` Saves record a Unix time (to find the latest save) and a readable one. Older saves fall back to the file's modified time
- [x] `SAV-2` New saves are `save_N.json`, using the highest existing number plus one
- [x] `SAV-3` The current game remembers its save file; saving writes to it, or to a new name if there is none
- [x] `SAV-4` Only the host saves (see [[Implementation/Multiplayer#Host Controls]])
- [x] `SAV-5` Autosave when the host's character leaves or enters a map (`Maps.host_changed_map`)
  - Notes: the connection is deferred, so the save happens after the turn step that moved the host. Saving inside the step left `has_unsaved_changes` set, because the step's `world_changed` came after the save
- [ ] `SAV-5` Autosave when the host sleeps (needs sleeping, and how it works in multiplayer, first)
- [x] `SAV-6` Autosave goes through the same save path as the pause menu's Save, so it writes to `SaveManager.current_save_file`. No "save as" is offered
- [x] `SAV-7` `has_unsaved_changes` is set by every step of the turn cycle (`ActionSystem.world_changed`) and by a new joining character, and cleared by saving, loading and starting from a save. Every way out goes through `_request_leave`, including the window's close button (`set_auto_accept_quit(false)` while in the Game Scene). Clients are never prompted, since they can't save. The Leave Dialog offers Save and Leave, Leave Without Saving and Cancel, and shows the `HST-5` warning in the same dialog
  - Notes: counted per step, not per accepted action. One move can keep walking after a save, and those steps must still count. A refused action takes no step, so it changes nothing
- [x] `SAV-8` "Don't ask again" sets `Settings.confirm_unsaved_leave`, saved in `user://settings.cfg`. Until the Settings screen exists (see [[Implementation/User Interface#Settings]]), deleting that file turns the prompt back on
- [x] `SAV-9` Save has no conditions besides being the host
- Notes: JSON files in `user://saves/`

# What a Save Stores

- [x] `SDT-1` `_build_save_data()` returns the self-contained structure below
- [x] `SDT-2` `total_ticks`
- [x] `SDT-3` Every map that has been entered, loaded or not, with every entity on it except player characters
- [x] `SDT-3` `away_characters`: every player character by slot, with the map it is on, whether its player is in the game or not (see [[Implementation/Multiplayer#Character Slots]])
- [ ] Save more of the world as it appears (relationships)
- [ ] `SDT-3` Save each character's stats once they can change permanently (levelling, `DTH-7`). Today `_calculate_stats` rebuilds them from species and class on load, so changed stats would be lost

```
{
  "version": SAVE_VERSION,
  "total_ticks": ...,
  "maps": {
    "<map id>": {
      "scene": ..., "type": ..., "world_tile_x": ..., "world_tile_y": ...,
      "next_entity_id": ...,
      "entities": { "<entity id as text>": <Entity.save()>, ... }
    }, ...
  },
  "away_characters": { "<slot as text>": <Character.save()> plus "map", ... }
}
```

Every entity's data starts with `"kind"` (`"character"` or `"ground_item"`), `"grid_x"` and `"grid_y"`. Characters add name, species, class, team, slot, energy, entry side and inventory; ground items add item and count.

- Notes:
  - Entities are keyed by entity ID, so nothing depends on node order or hardcoded names. `"kind"` picks the scene to rebuild
  - JSON keys are always text and numbers come back as floats, so IDs and numbers are converted on load
  - `SAVE_VERSION` goes up only when old saves can't be read correctly. Adding a field with a sensible default doesn't need it

# Loading

- [x] `LOD-1` The title screen hands the data to the Game Scene before changing scene; from the pause menu, the Game Scene loads and applies the file directly
  - Notes: on the host, `Network.local_slot` must be set before the save is applied. Characters get this computer's controls and camera as they spawn, and the host's saved character spawns from the save, not from `match_characters_to_joined_slots`. Setting it afterwards left a resumed host with no controls and no camera
- [x] `LOD-2` Loading despawns every entity and respawns them in entity ID order, which also cancels queued actions and paths
- [x] `LOD-3` Saves older than `SaveManager.SAVE_VERSION` are refused with a warning
- [x] `LOD-4` Only the host loads
- [x] `LOD-5` After a successful load from the pause menu, `Network.disconnect_all_clients()` unregisters and disconnects every client before slots are matched, so no client keeps a slot from the old world. A refused save keeps everyone connected
- [x] A refused save never overwrites the file: at startup a new world starts with no current file; from the pause menu the current file is kept
- [ ] Convert old saves to the current format instead of refusing them (not needed before release: until then old saves may break freely)
- Notes: loading puts every player character in `away_characters`, and only the joined slots' characters are spawned, loading their maps as they go. Version 9 refuses older saves, which had no maps
