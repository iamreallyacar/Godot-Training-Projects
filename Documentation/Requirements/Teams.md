# Groups

Which NPC presets start in which default group is in [[Requirements/NPC AI#NPC Presets]].

- Every object with the Actor tag belongs to exactly one group
- [Provisional] Slime and Troll start in the Default Hostile group
- Objects without the Actor tag have no group
- Each player has a group
- A player's group consists of the player and their party members
- A character joins a player's group when it joins that player's party
- A character that leaves a party joins the Default Friendly group
- There are three default groups: Default Friendly, Default Neutral and Default Hostile
- Pets and slaves that are not in a party belong to the Default Friendly group
- A pet or slave is never an enemy of its own player
- [Provisional] The `player_character` content entry is in the Default Friendly group, and taking a character slot moves it to that player's group

# Relations

- Each pair of groups has a relation
- A relation is Friendly, Neutral or Enemy
- An individual NPC can have a different relation towards a group than the NPC's own group has
- Changing one group's relation does not change any other group's relation
- Players in different groups are Friendly to each other by default
- A player group and the Default Friendly group are Friendly by default
- A player group and the Default Neutral group are Neutral by default
- A player group and the Default Hostile group are Enemies by default
- The Default Hostile group and the Default Friendly group are Enemies
- The Default Neutral group is nobody's enemy
- The Default Hostile group is not an enemy of itself
- [Provisional] A group's relation with itself cannot change

## Tiles

- A character cannot share a tile with an enemy
- Characters of the Default Hostile group cannot share a tile with each other
- Player group members and Default Friendly characters can share a tile

## Fighting

- Characters cannot attack members of their own group
- Party members automatically fight their group's enemies without waiting for the player
- Default Friendly characters automatically fight Default Hostile characters
- Characters of other groups can watch a fight
- Characters of other groups can join either side of a fight

# Attacking

- A player group can attack Friendly or Neutral characters
- A player group can attack another player's group
- A Neutral or Friendly character is attacked by middle-clicking it and selecting Attack (see [[Requirements/Auto Combat#Single Attacks]])
- Attacking a Neutral NPC makes that NPC an Enemy of the attacker's group
- A miss counts as an attack
- Attacking a Default Friendly NPC makes every Default Friendly NPC on that map an Enemy of the attacker's group
- Attacking another player's group makes that group an Enemy of the attacker's group
- An attack changes only the attacker's group relation
- Other players' relations are unchanged by an attack

## Resetting Relations

- A relation caused by an attack on a map resets when the attacker leaves that map
- After leaving and re-entering a map, the Default Friendly NPCs on it are Friendly again
- After leaving and re-entering a map, the attacked Neutral NPCs on it are Neutral again
- Relations caused by Affinity or Karma are not reset by leaving a map

## Evil Players

- When an evil player enters a map, Neutral NPCs on it become Enemies of the player's group at once (see [[Requirements/Affinity and Karma#Karma]])
- When an evil player enters a map, NPCs in an NPC settlement become Enemies of the player's group at once
- NPCs in a player settlement do not become Enemies because of Karma

# Display

- Character names are colored by the viewing player's relation to the character
- Names of player characters are blue, the viewer's own and other players'
- Names of Friendly characters are green, including the viewer's party members
- Names of Enemies are red
- Names of Neutral characters are white
- Names of objects with no group are white
- Character names are colored this way in the world
- Character names are colored this way in the UI labels
- [Provisional] The shades are deep sky blue, lime green, tomato red and white
