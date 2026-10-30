# Saving

- Only the host can save and load (see [[Requirements/Multiplayer#Host Controls]])
- Each save file records when it was saved
- Save files are named in sequence: save_1, save_2 and so on
- Each new game gets the highest existing save number plus one
- Deleted save numbers are not reused
- The Pause Menu Save Game Button is the only save command (see [[Requirements/User Interface#Pause Menu]])
- There is no quicksave
- Saving overwrites the current game's save file
- The host can save at any time on any map
- The host can save in dungeons
- The host can save during combat
- Save files cannot be duplicated or copied in-game

## Autosave

- Autosaves write to the current game's save file
- The game autosaves when the host changes maps
- The game autosaves when the host sleeps
- Client actions never trigger an autosave
- Client map changes never trigger an autosave

## Leaving

- Loading, returning to the title, quitting or closing the window warns if there are unsaved changes
- There is no warning when there are no unsaved changes
- Any change counts as an unsaved change, including 0-turn actions
- The unsaved-changes warning has a "Don't ask again" option
- The multiplayer host warning is in [[Requirements/Multiplayer#Host Controls]]

# Save Contents

- A save stores the entire game world
- A save stores the world clock time
- A save stores all characters
- A save stores all items
- A save stores all positions
- A save stores all stats
- A save stores all inventories
- A save stores every Actor's Next Turn
- A save stores every object with its tags and each tag's own values
- Totals (such as species plus class values, or stat bonuses from several tags) are calculated, not saved

# Loading

- The Save List lets the host pick any save (see [[Requirements/User Interface#Save List]])
- The Title Screen Resume Button loads the most recent save (see [[Requirements/User Interface#Title Screen]])
- Loading a save clears all movement paths
- Loading a save clears all queued actions
- A save from an incompatible version cannot be loaded
- Loading a save returns all clients to the Title Screen
- Those clients can reconnect and pick a slot
