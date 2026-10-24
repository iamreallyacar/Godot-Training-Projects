# Saving

Only the host can save and load (see `HST-1`).

| ID    | Requirements                                                                                   | Priority    |
| ----- | ---------------------------------------------------------------------------------------------- | ----------- |
| SAV-1 | Each save file records a timestamp of when it was saved                                        | Implemented |
| SAV-2 | Save files are named sequentially (`save_1`, `save_2`, etc.), each new game gets the next free number | Implemented |
| SAV-3 | Saving from the pause menu overwrites the current game's save file                             | Implemented |
| SAV-4 | The host can save at any time on any map, including in dungeons and combat                     | Implemented |
| SAV-5 | The pause menu Save button is the only save command (no quicksave)                             | Implemented |
| SAV-6 | Both manual saves and autosaves write to the current game's save file                          | Implemented |
| SAV-7 | Save files cannot be duplicated or copied from in-game                                         | Implemented |

## Autosave

| ID     | Requirements                                                      | Priority    |
| ------ | ----------------------------------------------------------------- | ----------- |
| SAV-8  | The game autosaves when the host changes maps                     | Implemented |
| SAV-9  | The game autosaves when the host sleeps                           | Low         |
| SAV-10 | Client actions and client map changes never trigger an autosave          | Implemented |

## Leaving

| ID     | Requirements                                                                                                   | Priority    |
| ------ | -------------------------------------------------------------------------------------------------------------- | ----------- |
| SAV-11 | Exiting (Load, Return to Title, Quit, or closing the window) warns only if there are unsaved changes           | Implemented |
| SAV-12 | Any change, including 0-turn actions, counts as an unsaved change                                              | Implemented |
| SAV-13 | The unsaved changes confirmation has a "Don't ask again" option                                                | Implemented |

# What a Save Stores

| ID    | Requirements                                                                                         | Priority    |
| ----- | ---------------------------------------------------------------------------------------------------- | ----------- |
| SDT-1 | A save file stores the entire game world                                                             | Implemented |
| SDT-2 | The save stores the world clock time                                                                 | Implemented |
| SDT-3 | The save stores all characters, NPCs, items, positions, stats, inventories, and turn energy          | Implemented |

# Loading

| ID    | Requirements                                                                                    | Priority    |
| ----- | ----------------------------------------------------------------------------------------------- | ----------- |
| LOD-1 | The Load Game menu lets the host pick any save from the save list (Resume is `TTL-6`)           | Implemented |
| LOD-2 | Loading a save clears all movement paths and queued actions for all characters                  | Implemented |
| LOD-3 | Incompatible save versions cannot be loaded                                                     | Implemented |
| LOD-4 | Loading a save disconnects all clients to the Title Screen                                      | Implemented |
| LOD-5 | Clients disconnected by loading can reconnect and choose a slot                                 | Implemented |
