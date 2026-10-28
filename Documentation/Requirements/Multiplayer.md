# Joining

- A player can host a game session for others to join
- A client connects by entering the host's IP address (blank connects to localhost)
- Multiplayer supports up to 4 players: 1 host and up to 3 clients
- Single-player is a local host session with no connected clients
- Joining clients sync the game world state upon connecting

## Character Slots

- Each save has 4 character slots: slot 1 for the host, slots 2 to 4 for joining players
- The host always controls the character in slot 1
- Loading a game loads the host into slot 1; New Game opens character creation for slot 1 (see `TTL-2`)
- Clients choose from available slots (slots 2 to 4) when joining
- Choosing an existing character loads that character
- Choosing an empty slot opens character creation
- Slots occupied by active players cannot be selected
- Any client can select any open slot, allowing character swapping between sessions
- If two clients pick the same slot at once, the first one processed gets it and the other must pick again
- When a player disconnects, their character leaves the map and is saved in its slot
- Characters in slots are preserved through saving and loading
- Inventory, relationships, progression, and quests belong to the character, not the player's connection

# Shared World

Turn system rules are in [[Requirements/World#Turn System|Turn System]] and [[Requirements/World#World Clock|World Clock]]. Each player commands only their own party (see `CHR-7`, `WLM-6`), and players cannot attack each other (see `TEM-11`).

- Entity movement and actions sync to all connected clients
- Players can be on different maps at the same time
- A player can only control their own character

# Host Controls

- Only the host can save and load games (see [[Requirements/Save and Load]])
- Only the host can change gameplay settings (see `STN-1`)
- When the host leaves, all clients are disconnected to the Title Screen
- Disconnected clients receive a message explaining the host left
- The host receives a confirmation warning that clients will be disconnected before quitting, returning to title, or loading
- The warning applies to quitting, returning to title, and loading a save
