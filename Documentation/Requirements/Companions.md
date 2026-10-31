# Companions

Pets, slaves and masters are NPCs. Party rules are in [[Requirements/Teams]] and [[Requirements/NPC AI]].

- Pets, slaves and masters outside a party belong to the Default Friendly group (see [[Requirements/Teams#Groups]])
- A resident counts towards the Population of the settlement they reside in
- Only residents can be party members
- A master that has not been recruited can be a party member without being a resident
- Pets and slaves do not leave a settlement on their own

## Companion Statuses

- Companion statuses are tags in three exclusive groups; an object has at most one tag from each group
- Ownership: Pet, Slave or Master; it records the player it belongs to
- Settlement status: Resident or Livestock; it records the settlement
- Assignment: Job or Party Member; it records the settlement job or the player's party
- Converting, banishing and paying off a master swap or remove these tags

## Residents and Livestock

- Residents can be recruited as party members
- Livestock cannot be recruited as party members
- A resident can be converted to livestock
- Livestock can be converted to a resident
- Converting costs nothing
- Converting is done through the Settlement Management Board
- A party member must be removed from the party before being converted to livestock
- A master cannot be converted to livestock
- Livestock stop working when converted
- Bought slaves become residents of the player's Home Settlement
- Players can banish residents and livestock through the Settlement Management Board
- Banishing a resident removes their affiliation with the player
- Banishing a party member removes them from the party first
- Banishing an NPC removes it from the map
- A banished unique NPC returns to the town where the player recruited it

## Pets

- Players can buy pets from Pet Merchants (see [[Requirements/Settlement#NPC Classes]])
- An NPC can be recruited as a pet after the player has won a challenge duel against it (see [[Requirements/Humiliation#Challenge Duels]])
- A recruited pet becomes a resident of the player's Home Settlement
- A Trusted pet allows the player to change its equipment

## NPC Slave, Player Master

- Players can buy slaves from Slave Merchants (see [[Requirements/Settlement#NPC Classes]])
- Slaves can be recruited as party members once they are residents
- A player can freely manage an owned slave's inventory
- A player can freely manage an owned slave's equipment

## NPC Master

A master is an NPC that owns a player as a slave.

### Becoming a Slave

- A player becomes a slave when they reach 5 stacks of Memory of Defeat (see [[Requirements/Humiliation#Memory of Defeat]])
- The player becomes the slave of that NPC, who becomes the player's master
- This happens automatically when the challenge duel ends
- This can happen to each player independently
- The master is added to the player's party at once
- A master takes up one party slot
- If the party is full, the last party member is sent back to the settlement they reside in
- A master cannot be recruited through Affinity
- A master fights using Selfish AI (see [[Requirements/NPC AI]])
- A master that is knocked out loses 50 Affinity towards the player

### Confiscation

- A master takes unequipped items from the player's inventory
- Taking an item raises the master's Affinity towards the player
- The Affinity gained is based on the item's value
- A master equips equipment from the player's inventory that has better stats than their own
- Equipment is compared by stats, not by value
- [Provisional] A weapon's stat score is `Dice Count × (Dice Sides + 1) / 2 + Bonus`
- [Provisional] An armor piece's or shield's stat score is `Protection + Dodge`
- [Provisional] Equipment is better only if its stat score is higher
- The player cannot unequip items equipped by the master
- A master's replaced equipment is returned to the player's inventory
- A master takes unequipped food from the player's inventory when the master is hungry
- Food is chosen by its stats
- [Provisional] The master takes the food with the highest Nutrition
- The player can see the master's inventory
- The player cannot change the master's inventory

### Moni Confiscation

- A master takes Moni from the player every day at 12:00
- The higher the master's Affinity, the less Moni the master takes
- Moni taken by a master does not change Affinity
- A Neutral master or lower takes 500 Moni
- A Friendly master takes 375 Moni
- A Trusted master takes 250 Moni
- A Loved master takes 125 Moni
- A Devoted master takes 0 Moni
- [Provisional] A player who cannot pay the full amount pays all the Moni in their inventory; the rest is forgiven

### Becoming a Resident

- A master becomes a resident when their Affinity towards the player reaches Devoted
- The master becomes a resident of the player's Home Settlement
- A master that is a resident can be removed from the party
- A master that is a resident can be paid off for 1,000,000 Moni
- Paying a master off swaps the Master tag for the Pet tag; the Resident tag stays
- Paying a master off does not remove the NPC
- A master cannot be paid off before they are a resident

# Party

Party behavior is in [[Requirements/NPC AI#Party Member Behavior]].

- Each player has a party
- A party has up to 8 party members
- Pets, slaves and masters in the party all count towards the limit
- Party members can be assigned from a settlement's residents

# Offspring

- Deferred: not in the first version (see [[README#First-Version Scope]])
- Talking to a nearby NPC whose Affinity towards the player is Loved or higher offers a mating option in the dialogue
- Mating works regardless of species
- Mating works regardless of gender
- Mating starts the Taiko Drum minigame (see [[Requirements/Minigames#Taiko Drum]])
- Reaching the target score gives an egg item
- The minigame score does not change the offspring's stats
- The minigame score does not change the offspring's traits
- The minigame score does not change the offspring's potential
- A player can mate with each NPC at most once per week
- An egg is either fertilized or unfertilized
- A small percentage of eggs are fertilized
- Eggs have the Food category tag
- An egg is placed as furniture
- A fertilized egg has the Hatches tag
- A fertilized egg hatches automatically after a period of time
- Hatching removes the egg and creates a new object; the egg does not become the creature
- An unfertilized egg never hatches
- Only a player can start mating
- Offspring from mating get the species of the NPC the player mated with
- Offspring hatched from a livestock egg get the species of the livestock that laid it (see [[Requirements/Settlement Jobs#Livestock]])
- Offspring start with the Pet and Livestock tags
