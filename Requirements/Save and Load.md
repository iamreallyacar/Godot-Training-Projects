# Save and Load

## Saving

- Only the host can save and load (see [[Requirements/Multiplayer#Host Controls]])
- Each save file records when it was saved
- Save files are named in sequence: save_1, save_2 and so on
- Each new game gets the highest existing save number plus one
- Deleted save numbers are not reused
- [Conflict] Highest-plus-one reuses a deleted number when the deleted save was the highest, which contradicts "not reused": which wins? Nothing deletes a save yet, so highest-plus-one is built
- The Pause Menu Save Game Button is the only save command (see [[Requirements/User Interface#Pause Menu]])
- There is no quicksave
- Saving overwrites the current game's save file
- The host can save at any time on any map
- The host can save in dungeons
- The host can save during combat
- Save files cannot be duplicated or copied in-game
- [Provisional] Until Character Creation exists, a game takes its save number the first time it is saved

### Autosave

- Autosaves write to the current game's save file
- The game autosaves when the host changes maps
- The game autosaves when the host sleeps
- Client actions never trigger an autosave
- Client map changes never trigger an autosave

### Leaving

- Loading, returning to the title, quitting or closing the window warns if there are unsaved changes
- There is no warning when there are no unsaved changes
- Any change counts as an unsaved change, including 0-turn actions
- The unsaved-changes warning has a "Don't ask again" option
- The multiplayer host warning is in [[Requirements/Multiplayer#Host Controls]]

## Save Contents

- A save stores the entire game world
- [Provisional] A save stores the world seed, apart from the random numbers of play, and the next map id, so a map's id is never used again
- A save stores the world clock time
- [Provisional] A save stores everything scheduled and not yet due
- A save stores all characters
- A save stores all items
- A save stores all positions
- A save stores all stats
- A save stores all inventories
- A save stores every Actor's Next Turn
- A save stores every object with its tags and each tag's own values
- [Provisional] A save stores the relations that differ from their defaults, so a default that changes in the rules reaches existing saves
- Totals (such as species plus class values, or stat bonuses from several tags) are calculated, not saved
- [Provisional] An object that exists in no location is stored as nowhere, with where it comes back to if anything says, so a character whose player has left is stored with the map and tile it left
- [Provisional] Of a tag's properties, a save stores only those its own copy has on top of what the tag declares, so a change to content data reaches objects in existing saves

## Loading

- The Save List lets the host pick any save (see [[Requirements/User Interface#Save List]])
- The Title Screen Resume Button loads the most recent save (see [[Requirements/User Interface#Title Screen]])
- Loading a save clears all movement paths
- Loading a save clears all queued actions
- A save from an incompatible version cannot be loaded
- [Provisional] A save carries a version number, and only a game with exactly that number can load it
- [Provisional] A save that cannot be loaded leaves the current game as it is, and the Save List says why
- Loading a save returns all clients to the Title Screen
- Those clients can reconnect and pick a slot
- [Provisional] Those clients see a message saying the host loaded a save
- Characters whose slot no online player has picked are off the map after a load, including every character but the host's
