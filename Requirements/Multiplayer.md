# Multiplayer

## Joining

- A player can host a game session for others to join
- A client joins by entering the host's IP address
- A blank IP address connects to localhost
- A game session has up to 4 players
- A game session has 1 host and up to 3 clients
- Single-player is a host session with no clients
- A joining client receives the game world state
- [Provisional] A game session uses UDP port 7777
- [Provisional] A client joins by telling the host its game version and a hash of its content data; the host refuses a mismatch, the client stays on the Title Screen and sees why
- [Provisional] A client that joins a full session is told so and stays on the Title Screen

## Character Slots

- Each save has 4 character slots
- Each slot holds at most one player character
- The host always plays the slot 1 character
- New Game opens character creation for slot 1 (see [[Requirements/User Interface#Title Screen]])
- Loading a game puts the host in slot 1
- A joining client picks one of slots 2 to 4
- A client can pick any slot that no online player has picked
- Picking a slot with a character plays that character
- Picking an empty slot opens character creation
- A character is not tied to the player who created it
- If two clients pick the same slot at once, the first one processed gets it
- The other client must pick again
- A character whose slot is not picked by an online player does not appear on the map
- When a player disconnects, their character leaves the map
- A disconnected player's character stays in its slot
- [Provisional] A character that comes back stands on the tile and map it left, however long it was gone, and still owes the Next Turn it had
- Slot characters are kept through saving and loading
- Inventory, relationships, progression and quests belong to the character, not the player
- [Provisional] Until joining clients can pick a slot, a joining client takes the lowest slot no online player has
- [Provisional] Until character creation exists, an empty slot gets a new character from the `player_character` content entry, standing beside the map center, one tile to the right for each slot after the first

### Example

- The host H1 plays P1 in slot 1
- Client H2 creates P2
- Client H3 creates P3
- In a later session, H2 joins first and picks P3
- When H3 joins, H3 can pick P2 or create P4 in an empty slot

## Shared World

- Turn rules are in [[Requirements/Turn Rules]]
- The world clock is in [[Requirements/Time#World Clock]]
- A player controls exactly one character (see [[Requirements/Characters]])
- A player commands only their own party (see [[Requirements/Teams]])
- Entity movement and actions are shown to all connected clients
- Players can be on different maps at the same time

## Host Controls

- Only the host can save and load (see [[Requirements/Save and Load]])
- Only the host can change gameplay settings (see [[Requirements/User Interface#Settings]])
- [Provisional] The host checks the shape of everything a client sends; anything of the wrong shape is logged and ignored, and the client stays connected
- When the host leaves, all clients are returned to the Title Screen
- Those clients see a message saying the host left
- The host sees a warning before quitting while clients are connected
- The host sees a warning before returning to the title while clients are connected
- The host sees a warning before loading a save while clients are connected
- The warning says that clients will be disconnected
- When the unsaved-changes warning also applies, both are shown in one dialog (see [[Requirements/Save and Load#Leaving]])
