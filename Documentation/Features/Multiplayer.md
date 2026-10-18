> How this is built: [[Implementation/Multiplayer]]

# Joining

- A player can host a game that others join over the network
- A player joins by typing the host's address; leaving it empty joins a host on the same computer
- Up to 4 players: the host and 3 others
- Playing alone is just hosting a game that nobody joins
- A joining player gets their own character and sees the same world as everyone else

- Who is the intended audience: friends over the internet, a local network, or both? How do they connect without port forwarding?
- Why 4 players? Is that a design limit or a technical one?
- Should there be a server list, invite codes or Steam-style friends joining, or is typing an address enough?
- Does a joining player create a new character, bring one from another game, or pick from characters already in the save?
- What happens to a player's character when they leave: stays in the world (and what controls it), is removed, or is saved?
- When a player returns to a saved game, how should the game recognise them: name, account, choosing a character from a list?
- Can players join in the middle of anything, such as a fight, a dungeon or a minigame?

# Shared World

- Everyone sees every character move
- Time only moves when a player acts; idle players wait while others act (see [[Features/World#Turn System|Turn System]])
- A player can only control their own character

- Can players be on different maps at the same time? If so, how does time work for them?
- If one player walks 30 tiles, the others wait through 30 turns. Is that acceptable, or should there be a way to avoid it?
- Can idle players be attacked while they wait? Can they react at all?
- What if a player is slow to act in a fight? Is there a turn timer?
- Do players share a settlement, inventory, money and storage, or does each have their own?
- Main quest progress is shared by all players (see [[Features/Quests#Main Quests]]). Is side quest progress shared too?
- Can players trade items with each other? Is there chat, pings or emotes?
- Can players hurt each other (PvP, friendly fire)?
- What happens when a player is defeated in multiplayer: respawn, spectate, wait for revive?
- Does difficulty or enemy strength scale with the number of players?
- Can the party travel to another map separately, or must everyone go together?

# Host Controls

- Only the host can save and load (see [[Features/Save and Load]])
- Only the host can change the Game tab of settings (see [[Features/User Interface#Settings|Settings]])
- If the host leaves, everyone else returns to the title screen

- Can the host pause the game for everyone? What does opening the pause menu do to other players?
- Can the host kick players or lock the game?
- If the host leaves, should the world be lost, or should another player be able to take over?
- Can the host change the rules (such as permadeath) during the game?
