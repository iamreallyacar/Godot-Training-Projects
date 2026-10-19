> How this is built: [[Implementation/Save and Load]]

# Saving

- Each save records the time it was made
- Save files are named save_1, save_2, ... and a new game always takes the next free number
- Saving from the pause menu overwrites the save file the current game belongs to
- Only the host can save (see [[Features/Multiplayer]])

- Should there be autosave, quick save, or only manual saves? Can the player save anywhere, or are there places where saving is blocked (dungeons, fights)?
- Does the game want to discourage save scumming (Elin's arcade note mentions it), given that death is meant to be a mild penalty (see [[Features/Characters#Death]])?

# What a Save Stores

The save structure is completely self-contained, storing the entire world state.

- Total time and simulation ticks passed in the world
- Next entity ID counter
- All entities in the world, including all players' characters, NPCs, items, and their positions, stats, inventories, and energy

# Loading

- Load Game picks any save from the [[Features/User Interface#Save List|save list]]; Resume loads the most recent one
- Loading cancels anything the players had queued or were walking towards
- Saves in an older format are refused instead of loading broken data
- Only the host can load (see [[Features/Multiplayer]])

- While the game is in development, is it okay that old saves break after an update? After release, should old saves always keep working?
