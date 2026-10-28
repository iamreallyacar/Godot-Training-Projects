# Saving

Only the host can save and load (see `HST-1`).

- Each save file records a timestamp of when it was saved
- Save files are named sequentially (`save_1`, `save_2`, etc.), each new game gets the next free number
- Saving from the pause menu overwrites the current game's save file
- The host can save at any time on any map, including in dungeons and combat
- The pause menu Save button is the only save command (no quicksave)
- Both manual saves and autosaves write to the current game's save file
- Save files cannot be duplicated or copied from in-game

## Autosave

- The game autosaves when the host changes maps
- The game autosaves when the host sleeps
- Client actions and client map changes never trigger an autosave

## Leaving

- Exiting (Load, Return to Title, Quit, or closing the window) warns only if there are unsaved changes
- Any change, including 0-turn actions, counts as an unsaved change
- The unsaved changes confirmation has a "Don't ask again" option

# What a Save Stores

- A save file stores the entire game world
- The save stores the world clock time
- The save stores all characters, NPCs, items, positions, stats, inventories, and turn energy

# Loading

- The Load Game menu lets the host pick any save from the save list (Resume is `TTL-6`)
- Loading a save clears all movement paths and queued actions for all characters
- Incompatible save versions cannot be loaded
- Loading a save disconnects all clients to the Title Screen
- Clients disconnected by loading can reconnect and choose a slot
