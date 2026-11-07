# Teams

## Groups

- Every object with the Actor tag may belong to a party or be unaffiliated
- Players belong to their own party by default and is the leader of their own party
- Players' parties include themselves and their party members
- Parties are treated as one in terms of relation, and any change in relation applies to the whole party
- NPCs may spawn in a party
- Parties can have up to 8 members maximum

## Relation

- Each object with the Actor tag has a default relation and a current relation
- Relations can be friendly, neutral, hostile

## Default Relation

- Residents/livestocks/pet/slaves/recruited masters have default relation set to friendly
- NPC with default relation set to friendly will be hostile with NPC with default relation set to hostile
- Player and their parties have default relation set to friendly
- Which NPC presets start with which default relation is in [[Requirements/NPC AI#NPC Presets]].

## Current Relation

- Current relation applies individually
- Current relation is initially set based on the character's default relation compared to the target's default relation

| Character\Target | Default Friendly | Default Neutral | Default Hostile |
| ---------------- | ---------------- | --------------- | --------------- |
| Default Friendly | Friendly         | Neutral         | Hostile         |
| Default Neutral  | Neutral          | Neutral         | Neutral         |
| Default Hostile  | Hostile          | Neutral         | Friendly        |

- Current relation can change:
- If a character is directly attacked by another character that had neutral relation to them, they become hostile to each other
- If a character is directly attacked by another character that had friendly relation to them, they become hostile to each other
- Directly attack means any form of attack intentionally targetted at, whether the attack deals damage, hits, or miss does not matter, and excludes AOE attacks that aren't targetted at
- A player group can attack another player's group which will make them hostile to each other
- A Neutral or Friendly character is attacked directly by middle-clicking it and selecting Attack (see [[Requirements/Auto Combat#Single Attacks]])
- Resetting current relation: [?]

## Display

- Character names are colored by the viewing player's relation to the character
- Names of player characters are blue, the viewer's own and other players'
- Names of Friendly characters are green, including the viewer's party members
- Names of Enemies are red
- Names of Neutral characters are white

## Tiles

- Characters can share tiles with other characters who are not hostile to them

## Fighting

- NPCs automatically fight whoever is hostile to them
