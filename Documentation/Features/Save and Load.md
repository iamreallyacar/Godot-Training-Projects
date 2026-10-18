> How this is built: [[Implementation/Save and Load]]

# Saving

- [x] Each save records the time it was made
- [x] Save files are named save_1, save_2, ... and a new game always takes the next free number
- [x] Saving from the pause menu overwrites the save file the current game belongs to
- [ ] Only the host can save (see [[Features/Multiplayer]])

# What a Save Stores

- [x] How much time has passed in the world
- [x] Every character's position and how ready it is to act

# Loading

- [x] Load Game picks any save from the [[Features/User Interface#Save List|save list]]; Resume loads the most recent one
- [x] Loading cancels anything the players had queued or were walking towards
- [x] Saves in an older format are refused instead of loading broken data
- [ ] Only the host can load (see [[Features/Multiplayer]])
