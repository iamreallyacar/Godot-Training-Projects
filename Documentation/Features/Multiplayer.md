> How this is built: [[Implementation/Multiplayer]]

# Joining

- A player can host a game that others join over the network
- A player joins by typing the host's address; leaving it empty joins a host on the same computer
- Up to 4 players: the host and 3 others
- Playing alone is just hosting a game that nobody joins
- A joining player gets their own character and sees the same world as everyone else

- Who is the intended audience: friends over the internet, a local network, or both? Is typing an address enough, or do you want invite codes or a friends list so nobody needs port forwarding?
- Does a joining player create a new character, bring one from another game, or pick one already in the save? How does the game recognise a returning player: name, account, a list?
- What happens to a player's character when they leave: it stays in the world (and what controls it), is removed, or is saved?
- Can players join in the middle of anything, such as a fight, a dungeon or a minigame?

# Shared World

- Everyone sees every character move
- Time only moves when a player acts; idle players wait while others act (see [[Features/World#Turn System|Turn System]])
- A player can only control their own character
- Each player can bring their own party (see [[Features/Characters#Player & NPC]])
- Players are on the same team, so there is no plan for them to attack each other (see [[Features/Characters#Teams]])

- Can players be on different maps at the same time? If so, how does time work for them, and can the party split up on the world map?
- If one player walks 30 tiles or a fight takes 50 turns, the others wait through all of it. Is that acceptable, or should there be a turn timer or a way to avoid it?
- Do players share a settlement, inventory, money and storage, or does each have their own?
- Main quest progress is shared by all players (see [[Features/Quests#Main Quests]]). Is side quest progress shared too?
- Can players trade items with each other? Is there chat, pings or emotes?
- Is there no PvP at all, or could duels be allowed by choice?
- When a player is defeated, where do they respawn and what do the others do meanwhile (see [[Features/Characters#Death]])?
- Does difficulty or enemy strength scale with the number of players?

# Host Controls

- Only the host can save and load (see [[Features/Save and Load]])
- Only the host can change the Game tab of settings (see [[Features/User Interface#Settings|Settings]])
- If the host leaves, everyone else returns to the title screen

- Does opening the pause menu pause the game for everyone, or only for that player?
- If the host leaves, should the world be lost, or should another player be able to take over?
- Can the host kick players or lock the game?
