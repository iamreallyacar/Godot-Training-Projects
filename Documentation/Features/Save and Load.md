> How this is built: [[Implementation/Save and Load]]

# Saving

- `SAV-1` Each save records the time it was made
- `SAV-2` Save files are named save_1, save_2, ... and a new game always takes the next free number
- `SAV-3` Saving from the pause menu overwrites the save file the current game belongs to
- `SAV-4` Only the host can save (see [[Features/Multiplayer]])

- Should there be autosave, quick save, or only manual saves? Can the player save anywhere, or are there places where saving is blocked (dungeons, fights)?
- Does the game want to discourage save scumming (Elin's arcade note mentions it), given that death is meant to be a mild penalty (see [[Features/Characters#Death]])?

# What a Save Stores

- `SDT-1` A save is completely self-contained and stores the entire world state
- `SDT-2` It records how much time has passed in the world
- `SDT-3` It records everything in the world, including all players' characters, NPCs and items, with their positions, stats, inventories and turn progress

# Loading

- `LOD-1` Load Game picks any save from the [[Features/User Interface#Save List|save list]]; Resume loads the most recent one
- `LOD-2` Loading cancels anything the players had queued or were walking towards
- `LOD-3` Saves in an older format are refused instead of loading broken data
- `LOD-4` Only the host can load (see [[Features/Multiplayer]])

- While the game is in development, is it okay that old saves break after an update? After release, should old saves always keep working?
