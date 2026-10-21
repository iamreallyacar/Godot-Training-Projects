# Joining

- `JON-1` A player can host a game that others join over the network - [Implemented]
- `JON-2` A player joins by typing the host's address; leaving it empty joins a host on the same computer - [Implemented]
- `JON-3` Up to 4 players: the host and 3 others - [Implemented]
- `JON-4` Playing alone is just hosting a game that nobody joins - [Implemented]
- `JON-5` A joining player sees the current state of the whole world - [Implemented]

## Character Slots

- `JON-6` Each save has 4 character slots: one for the host and three for joining players - [Implemented]
- `JON-7` The host always plays the host's character. New Game creates it through [[Features/User Interface#Character Creation|Character Creation]]; Load Game and Resume go straight in as it - [Implemented]
- `JON-8` After connecting, a joining player picks one of the three other slots: - [Implemented]
	- An existing character that nobody is playing right now
	- An empty slot, which opens Character Creation to make a new character
	- Characters being played by someone else are shown but can't be picked
- `JON-9` Any joining player can pick any character nobody is playing, so a new friend can take over an old friend's character, and players can swap characters between sessions - [Implemented]
- `JON-10` If two players pick the same slot at the same moment, the first one gets it and the other picks again - [Implemented]
- `JON-11` When a player leaves, their character leaves the world and waits in its slot, as it was, until someone plays it again. This holds across saving and loading - [Implemented]
- `JON-12` Everything tied to a character (inventory, relationships, quest progress) belongs to the character, not to the person playing it - [Implemented]

# Shared World

Time rules are in [[Features/World#Turn System|Turn System]] and [[Features/World#World Clock|World Clock]].

- `SHW-1` Everyone sees every character move - [Implemented]
- `SHW-2` Players can be on different maps at the same time without halting time for each other
- `SHW-3` A player can only control their own character, never another player's - [Implemented]
- `SHW-4` Each player can bring their own party (see [[Features/Characters#Character Control]])
- `SHW-5` Players are on the same team, so there is no plan for them to attack each other (see [[Features/Characters#Teams]])

# Host Controls

- `HST-1` Only the host can save and load (see [[Features/Save and Load]]) - [Implemented]
- `HST-2` Only the host can change the Game tab of settings (see [[Features/User Interface#Settings|Settings]])
- `HST-3` If the host leaves, everyone else returns to the title screen - [Implemented]
- `HST-4` Players sent back to the title screen are told the host has closed the current save. The same message covers the host returning to title, quitting and loading another save - [Implemented]
- `HST-5` Before the host loads, returns to title or quits while at least one other player is connected, the host is warned that everyone else will be disconnected - [Implemented]
