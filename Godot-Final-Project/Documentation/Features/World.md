# Turn Handling and Speed

Example:
Speed: 100 - player 1
Energy Generation: 1.00 energy per tick
Speed: 200 - player 2
Energy Generation: 2.00 energy per tick
Speed: 200 - computer 1
Energy Generation: 2.00 energy per tick
Threshold: 100 energy for action
Loop:
	- Game ticks
	- List of all entities in scene with 100 or above energy
	- Organize entities from high energy to low energy, further sort by player 1 > player 2 > random computer sequence
	- Pass turn in order to all entities in the list

Game ticks to 50, player 2 and computer are on the list. Player 2 and computer are tied in terms of energy. Player 2 takes precedence and acts first. Player 2's energy is reduced to 0. Computer acts. Computer energy is reduced to 0.

Game ticks to 100, player 1, player 2, and computer are all tied. Player 1 takes precedence, acts, and reset energy to 0. Player 2 acts and reset energy to 0. Computer acts and reset energy to 0.

# World and Time

In Elin, the world time is always scaled to the player so having more speed won't let you do more things in a day but I want to change that. In Elin roughly 100 player turns makes up 1 hour. 24 hours takes 2,400 player turns.

turns per hour is proportional to speed
Since 100 speed is 100 turns per hour, 200 speed should be 200 turns per hour.

Set a separate global clock that accumulates energy at 100 speed. An hour passes every time it consumes 100 turns.

# Dungeons

- Static Dungeons
- Randomly Generated Dungeons
- Dungeon reset mechanics: ?