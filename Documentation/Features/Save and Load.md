> How this is built: [[Implementation/Save and Load]]

# Saving

- Each save records the time it was made
- Save files are named save_1, save_2, ... and a new game always takes the next free number
- Saving from the pause menu overwrites the save file the current game belongs to
- Only the host can save (see [[Features/Multiplayer]])

- Should there be autosave, quick save, or only manual saves? Can the player save anywhere, or are there places where saving is blocked (dungeons, fights)?
- Does the game want to discourage save scumming (Elin's arcade note mentions it), given that death is meant to be a mild penalty (see [[Features/Characters#Death]])?

# What a Save Stores

- How much time has passed in the world
- Every character's position and how ready it is to act

- Is a save the whole world with all players' characters, or one character that can move between worlds? (This decides how multiplayer saves work, see [[Features/Multiplayer#Joining]].)

# Loading

- Load Game picks any save from the [[Features/User Interface#Save List|save list]]; Resume loads the most recent one
- Loading cancels anything the players had queued or were walking towards
- Saves in an older format are refused instead of loading broken data
- Only the host can load (see [[Features/Multiplayer]])

- While the game is in development, is it okay that old saves break after an update? After release, should old saves always keep working?
