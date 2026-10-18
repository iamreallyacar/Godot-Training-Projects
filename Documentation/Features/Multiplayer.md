> How this is built: [[Implementation/Multiplayer]]

# Joining

- [ ] A player can host a game that others join over the network
- [ ] A player joins by typing the host's address; leaving it empty joins a host on the same computer
- [ ] Up to 4 players: the host and 3 others
- [ ] Playing alone is just hosting a game that nobody joins
- [ ] A joining player gets their own character and sees the same world as everyone else
- What should happen to a player's character when they leave? Currently it is removed.

# Shared World

- [ ] Everyone sees every character move
- [ ] Time only moves when a player acts; idle players wait while others act (see [[Features/World#Turn System|Turn System]])
- [ ] A player can only control their own character

# Host Controls

- [ ] Only the host can save and load (see [[Features/Save and Load]])
- [ ] Only the host can change the Game tab of settings (see [[Features/User Interface#Settings|Settings]])
- [ ] If the host leaves, everyone else returns to the title screen
