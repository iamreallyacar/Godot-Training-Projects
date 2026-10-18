> How this is built: [[Implementation/Save and Load]]

# Saving

- Each save records the time it was made
- Save files are named save_1, save_2, ... and a new game always takes the next free number
- Saving from the pause menu overwrites the save file the current game belongs to
- Only the host can save (see [[Features/Multiplayer]])

- Should there be autosave, quick save, or only manual saves?
- Should the player be able to save anywhere, or are there places where saving is blocked (dungeons, fights)?
- Does the game want to discourage save scumming (Elin's arcade note mentions it)? Is there a permadeath or ironman mode with one save?
- Can saves be renamed or deleted from the game?
- Should each save have a limit on count or total size?

# What a Save Stores

- How much time has passed in the world
- Every character's position and how ready it is to act

- Should the save list show more about each save: character name, playtime, day, location, screenshot?
- Is a save the whole world with all players' characters, or one character that can move between worlds?
- In multiplayer, can a joining player's character be kept on their own computer?

# Loading

- Load Game picks any save from the [[Features/User Interface#Save List|save list]]; Resume loads the most recent one
- Loading cancels anything the players had queued or were walking towards
- Saves in an older format are refused instead of loading broken data
- Only the host can load (see [[Features/Multiplayer]])

- While the game is in development, is it okay that old saves break after an update? After release, should old saves always keep working?
- When a save can't be loaded, what should the player see: a message, a list of broken saves, a backup?
- How does a returning player get their character back in a multiplayer save?
