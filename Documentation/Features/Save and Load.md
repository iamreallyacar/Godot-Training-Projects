Only the host can save and load, see `HST-1`.

# Saving

Mistakes are meant to be recoverable in the game itself, so save scumming is never needed.

- `SAV-1` Each save records the time it was made - [Implemented]
- `SAV-2` Save files are named save_1, save_2, ... and a new game always takes the next free number - [Implemented]
- `SAV-3` Saving from the pause menu overwrites the save file the current game belongs to - [Implemented]
- `SAV-9` The host can save anywhere, at any time. Saving is never blocked, not even in dungeons or fights - [Implemented]
- `SAV-14` The pause menu's Save is the quick save; there is no separate one - [Implemented]
- `SAV-6` Manual saves and autosaves both write to the current game's own save file - [Implemented]
- `SAV-12` There is no way to copy a save or save into another file - [Implemented]

## Autosave

- `SAV-5` The game saves automatically whenever the host leaves or enters a map - [Implemented]
- `SAV-10` The game saves automatically when the host sleeps - [Low]
- `SAV-11` Other players never trigger an autosave - [Implemented]

## Leaving

- `SAV-7` Leaving the game (Load, Return to Title, Quit or closing the window) asks the host to confirm only if anything has changed since the last save, manual or automatic - [Implemented]
- `SAV-13` Any change counts, even one that takes no turn - [Implemented]
- `SAV-8` The leave prompt has a "Don't ask again" option for players who save often - [Implemented]

# What a Save Stores

- `SDT-1` A save is completely self-contained and stores the entire world state - [Implemented]
- `SDT-2` It records how much time has passed in the world - [Implemented]
- `SDT-3` It records everything in the world, including all players' characters, NPCs and items, with their positions, stats, inventories and turn progress - [Implemented]

# Loading

- `LOD-1` Load Game picks any save from the [[Features/User Interface#Save List|save list]] (Resume is `TTL-6`) - [Implemented]
- `LOD-2` Loading cancels anything the players had queued or were walking towards - [Implemented]
- `LOD-3` Saves in an older format are refused instead of loading broken data - [Implemented]
- `LOD-5` Loading sends every other player back to the title screen - [Implemented]
- `LOD-6` Players sent back by a load can join the loaded world again and pick a slot from it - [Implemented]
