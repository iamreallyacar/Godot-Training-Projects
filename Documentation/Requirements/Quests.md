# Quests

- The game is open-ended, and players can set their own goals
- Quest types are main quests and town quests
- Completing or failing a quest changes Karma (see [[Requirements/Affinity and Karma#Karma]])

# Main Quests

- All players share main quest progress
- Players can ignore the main quest
- Players who join later get no catch-up mechanics
- There is no forced tutorial
- Game mechanics are explained in an in-game Help menu
- Early main quests teach core mechanics through dialogue and tasks
- Main quest progress does not lock cultivation tiers
- Main quest progress does not lock factions
- Main quest progress does not lock settlement growth
- Main quests reward items and equipment

# Town Quests

- Town quests are side quests
- Town quests are independent of the main quest
- Town quests can be finished quickly
- Town quests are repeatable
- Town quests are posted on settlement boards
- Players can accept town quests in any settlement
- An accepted town quest belongs to the accepting player's party
- Each party's town quests progress separately from other players
- Party members join the player inside quest areas
- Town quests have a time limit
- A town quest's time limit is counted in in-game hours
- A town quest can have a time limit of less than 24 hours
- Expiring or abandoning a town quest lowers Karma
- [Provisional] This is the same Karma loss as failing a quest
- Expiring or abandoning a town quest lowers Affinity with the quest giver (see [[Requirements/Affinity and Karma]])
- [Provisional] The Affinity loss is 25
- [Provisional] A town quest's time limit is `12 + rnd(37)` in-game hours
- [Provisional] A town quest's Quest Level is the overall danger level plus a random whole number from -3 to +3, and is never below 1 (see [[Requirements/World#Danger]])
- The town quest types are Monster Extermination and Item Delivery
- An Item Delivery quest is turned in by giving the item to the quest giver NPC or at the quest board directly

## Monster Extermination

- An extermination quest moves the party to an instanced map with target monsters
- Defeating all monsters on the map wins the quest
- The quest's difficulty is shown on the board before it is accepted
- [Provisional] The difficulty shown is the Quest Level
- [Provisional] The quest map spawns `min(20, 3 + Quest Level / 5)` target monsters at the Quest Level
- Stepping off the edge of the quest map retreats and fails the quest

## Rewards

- Every town quest's base pay is Moni plus one other currency (see [[Requirements/Items#Currency]])
- Which currency the base pay includes besides Moni is not defined yet
- [Provisional] The base pay is `5 × (50 + 30 × Quest Level)` Moni
- [Provisional] The base pay also gives `1 + Quest Level / 10` of the other currency
- A town quest can also reward other currencies, depending on the quest
- Each quest currency is an item with the Currency tag; which ones exist is content
- Completing a town quest gives 10 Reputation

# Reputation

- Reputation is tracked for each player character
- NPCs do not have Reputation
- Reputation sets the world's overall danger level (see [[Requirements/World#Danger]])
