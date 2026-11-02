# NPC Design Principle

- NPCs follow the object model: what an NPC has and does comes from its tags (see [[Requirements/Objects]])
- Any NPC can be recruited (see [[Requirements/Humiliation#Challenge Duels]] and [[Requirements/Companions#NPC Master]])

# Death and Replacement

Party member and resident respawn is in [[Requirements/Death#Resident and Party Member Death]].

- Consistent, Respawns and Replaced are tags
- A Consistent NPC is the same character in every playthrough
- A Respawning NPC returns 7 days after death
- A Replaced NPC leaves a place in its NPC settlement that is refilled by a new NPC of the same class on the weekly cycle (see [[Requirements/Time#Weekly Cycle]])
- The new NPC is not the dead NPC
- A recruited NPC respawns 7 days after death, whatever its tags
- A resident, livestock and party member counts as recruited
- A Healer revives a dead party member or resident immediately (see [[Requirements/Settlement#NPC Classes]])

## NPC Presets

- The NPC kinds are content presets: named bundles of the Consistent, Respawns, Replaced and Wanders tags and a starting group
- This table is content, to be moved to content data

| Preset | Consistent | Respawns | Replaced | Wanders | Starting Group |
| :--- | :---: | :---: | :---: | :---: | :--- |
| Unique NPC | Yes | Yes | No | [?] | [?] |
| Persistent generated NPC | No | Yes | No | [?] | [?] |
| Fixed-class NPC | No | No | Yes | [?] | Default Friendly |
| Random NPC | No | No | No | Yes | Default Neutral |
| Boss monster | Yes | No | No | [?] | [?] |
| Named monster | No | No | No | [?] | [?] |
| Ordinary enemy | No | No | No | [?] | [?] |

- Unique NPCs are the same in every playthrough
- Fixed-class NPCs are the NPCs of the classes in [[Requirements/Settlement#NPC Classes]]
- Boss monsters are the same in every playthrough
- Named monsters are strong monsters that spawn randomly, for example in random dungeons

# Behavior

- AI behaviours are tags on computer-controlled Actors: Wanders, Party Follower and Selfish

## Sight

- Every character has a sight range
- Sight range is a circle; its radius in tiles is set per species in content
- [Provisional] Sight range: Human 8, Slime 6, Troll 7
- Raises to the sight range from other mechanics add to the species sight range
- A character sees an enemy that is inside its sight range

## Enemy Behavior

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

## Wandering

- An NPC with the Wanders tag wanders across the map
- The Random NPC preset has the Wanders tag

## Party Member Behavior

- Party members have the Party Follower tag
- Party members follow the player instead of wandering
- Party members fight automatically without waiting for the player (see [[Requirements/Teams#Fighting]])
- Each party member has AI settings
- AI settings decide whether the party member stays close to the player or wanders far from the player
- AI settings decide whether the party member fights enemies on its own
- Each party member has its own combat preference

## Selfish AI

- A master that is not yet a resident has the Selfish tag and fights using Selfish AI (see [[Requirements/Companions#NPC Master]])
- Selfish AI does not help the player
- Selfish AI only defends the master itself

# Levelling

- NPCs eat food to gain attribute exp (see [[Requirements/Progression]])
- NPCs level up on their own when they have enough exp
- [Provisional] An NPC that spawns at level L adds `L - 1` to STR, END, DEX, PER, LER, WIL, CHA and MAG
- [Provisional] An NPC that spawns at level L adds `2 × (L - 1)` to every skill its species and class start with
- Levelling up awards +1 trait point (see [[Requirements/Traits#Trait Points]])
- NPCs hold their trait points until they are given trait fruits
