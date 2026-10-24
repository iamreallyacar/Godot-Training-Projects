# Joining

| ID    | Requirements                                                                               | Priority    |
| ----- | ------------------------------------------------------------------------------------------ | ----------- |
| JON-1 | A player can host a game session for others to join                                        | Implemented |
| JON-2 | A client connects by entering the host's IP address (blank connects to localhost)          | Implemented |
| JON-3 | Multiplayer supports up to 4 players: 1 host and up to 3 clients                           | Implemented |
| JON-4 | Single-player is a local host session with no connected clients                            | Implemented |
| JON-5 | Joining clients sync the game world state upon connecting                                  | Implemented |

## Character Slots

| ID     | Requirements                                                                                                   | Priority    |
| ------ | -------------------------------------------------------------------------------------------------------------- | ----------- |
| JON-6  | Each save has 4 character slots: slot 1 for the host, slots 2 to 4 for joining players                         | Implemented |
| JON-7  | The host always controls the character in slot 1                                                               | Implemented |
| JON-8  | Loading a game loads the host into slot 1; New Game opens character creation for slot 1 (see `TTL-2`)           | Implemented |
| JON-9  | Clients choose from available slots (slots 2 to 4) when joining                                                | Implemented |
| JON-10 | Choosing an existing character loads that character                                                           | Implemented |
| JON-11 | Choosing an empty slot opens character creation                                                                | Implemented |
| JON-12 | Slots occupied by active players cannot be selected                                                           | Implemented |
| JON-13 | Any client can select any open slot, allowing character swapping between sessions                             | Implemented |
| JON-14 | If two clients pick the same slot at once, the first one processed gets it and the other must pick again       | Implemented |
| JON-15 | When a player disconnects, their character leaves the map and is saved in its slot                             | Implemented |
| JON-16 | Characters in slots are preserved through saving and loading                                                   | Implemented |
| JON-17 | Inventory, relationships, progression, and quests belong to the character, not the player's connection         | Implemented |

# Shared World

Turn system rules are in [[Requirements/World#Turn System|Turn System]] and [[Requirements/World#World Clock|World Clock]]. Each player commands only their own party (see `CHR-7`, `WLM-6`), and players cannot attack each other (see `TEM-11`).

| ID    | Requirements                                                        | Priority    |
| ----- | ------------------------------------------------------------------- | ----------- |
| SHW-1 | Entity movement and actions sync to all connected clients           | Implemented |
| SHW-2 | Players can be on different maps at the same time                   | Implemented |
| SHW-3 | A player can only control their own character                       | Implemented |

# Host Controls

| ID    | Requirements                                                                                                              | Priority    |
| ----- | ------------------------------------------------------------------------------------------------------------------------- | ----------- |
| HST-1 | Only the host can save and load games (see [[Requirements/Save and Load]])                                                | Implemented |
| HST-2 | Only the host can change gameplay settings (see `STN-1`)                                                                  | Medium      |
| HST-3 | When the host leaves, all clients are disconnected to the Title Screen                                                    | Implemented |
| HST-4 | Disconnected clients receive a message explaining the host left                                                           | Implemented |
| HST-5 | The host receives a confirmation warning that clients will be disconnected before quitting, returning to title, or loading | Implemented |
| HST-6 | The warning applies to quitting, returning to title, and loading a save                                                   | Implemented |
