# NPC AI

## NPC Design Principle

- NPCs follow the object model: what an NPC has and does comes from its tags (see [[Requirements/Objects]])
- Any NPC can be recruited (see [[Requirements/Humiliation#Challenge Duels]] and [[Requirements/Companions#NPC Master]])

## Death and Replacement

Party member and resident respawn is in [[Requirements/Death#Resident and Party Member Death]].

- Consistent, Respawns and Replaced are tags
- A Consistent NPC is the same character in every playthrough
- A Respawning NPC returns 7 days after death
- A Replaced NPC who is dead leaves a place in its NPC settlement that is refilled by a new NPC of the same class on the weekly cycle (see [[Requirements/Time#Weekly Cycle]])
- The new NPC is not the dead NPC
- A recruited NPC respawns 7 days after death, whatever its tags
- A resident and livestocks counts as recruited
- A Healer revives a dead party member or resident immediately (see [[Requirements/Settlement#NPC Classes]])

### NPC Presets

- The NPC kinds are content presets: named bundles of the Consistent, Respawns, and Replaced tags and a starting group
- This table is content, to be moved to content data

| Preset              | Consistent | Respawns | Replaced | Default Relation |
| :------------------ | :--------: | :------: | :------: | :--------------- |
| Story Unique NPC    |    Yes     |   Yes    |    No    | Friendly         |
| Town Profession NPC |     No     |    No    |   Yes    | Friendly         |
| Named NPC           |     No     |    No    |    No    | Neutral          |
| Random NPC          |     No     |    No    |    No    | Neutral          |
| Story boss monster  |    Yes     |    No    |    No    | Hostile          |
| Random boss monster |     No     |    No    |    No    | Hostile          |
| Ordinary monster    |     No     |    No    |    No    | Hostile          |

- Story Unique NPCs and Story Boss Monsters are the same in every playthrough
- Town Profession NPCs are the NPCs of the classes in [[Requirements/Settlement#NPC Classes]]
- Named NPCs are neutral strong NPCs that spawn randomly
- Random NPCs are regular neutral NPCs that spawn randomly

## Behavior

- AI behaviours are tags on computer-controlled actors
- AI behaviours affect the character's choice of objectives
- Behaviour: stray, party member, resident, livestock, unrecruited master

## Objectives

- Idle is triggered when none of the other objectives are triggered
- Combat is triggered when party member or the character is attacked, or when another npc who is hostile to the character is within sight.
- Escape is triggered in place of combat if character is an unrecruited master.
- Sleep is triggered when resident or livestock, and sleep is 0.
- Eat is triggered when resident or livestock, and hunger is 0.

### Sight

- Every character's sight range is 8
- Sight range is a circle; its radius in tiles is set per species in content

### Enemy Behavior

- A character next to an Enemy attacks it
- [Provisional] Of several Enemies next to it, a character attacks the one with the lowest id
- [Provisional] A player's character does none of this on its own; its player decides
- [Provisional] An Actor that is not a character does not fight
- [Provisional] An Enemy with no Health is not attacked
- A character chases an Enemy it sees
- [Provisional] Of several Enemies it sees, a character goes for the one fewest steps away, then the lowest id
- [Provisional] A chase is one ordinary step on each of the character's turns
- [Provisional] A chase never takes a map exit; a character chasing towards one stops beside it
- [Provisional] A character with no way to get nearer stops where it is; its search on one turn looks at up to 12 tiles plus 6 for each step away, so a detour wider than that also counts as no way
- A character that loses sight of the Enemy walks to the last tile where it saw it
- A character that reaches that tile and does not see the Enemy stops chasing
- [Provisional] Loading a save ends every chase, as it clears movement paths

### Party Member Behavior

- Party members have the Party Follower tag
- Party members follow the player instead of wandering
- Party members fight automatically without waiting for the player (see [[Requirements/Teams#Fighting]])
- Each party member has AI settings
- AI settings decide whether the party member stays close to the player or wanders far from the player
- AI settings decide whether the party member fights enemies on its own
- Each party member has its own combat preference

### Selfish AI

- A master that is not yet a resident has the Selfish tag and fights using Selfish AI (see [[Requirements/Companions#NPC Master]])
- Selfish AI does not help the player
- Selfish AI only defends the master itself

## Levelling

- NPCs eat food to gain attribute exp (see [[Requirements/Progression]])
- NPCs level up on their own when they have enough exp
- [Provisional] An NPC that spawns at level L adds `L - 1` to STR, END, DEX, PER, LER, WIL, CHA and MAG
- [Provisional] An NPC that spawns at level L adds `2 × (L - 1)` to every skill its species and class start with
- Levelling up awards +1 trait point (see [[Requirements/Traits#Trait Points]])
- NPCs hold their trait points until they are given trait fruits
