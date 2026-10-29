# NPC Design Principle

- Features are modular properties, not fixed by an NPC's kind
- No feature is hard-coded to be missing from an NPC
- Every NPC has Affinity towards each player
- Every NPC belongs to a group (see [[Requirements/Teams]])
- Any NPC can be recruited (see [[Requirements/Humiliation#Challenge Duels]] and [[Requirements/Companions#NPC Master]])

# Death and Replacement

Party member and resident respawn is in [[Requirements/Death#Resident and Party Member Death]].

- An NPC can be Consistent
- A Consistent NPC is the same character in every playthrough
- An NPC can Respawn
- A Respawning NPC returns 7 days after death
- An NPC can be Replaced
- A Replaced NPC leaves a role that is refilled by a new NPC on the weekly cycle (see [[Requirements/Time#Weekly Cycle]])
- The new NPC is not the dead NPC
- A recruited NPC respawns 7 days after death, whatever its kind
- A resident, livestock and party member counts as recruited
- A Healer revives a dead party member or resident immediately (see [[Requirements/Settlement#NPC Roles]])

## NPC Kinds

| Kind | Consistent | Respawns | Replaced |
| :--- | :---: | :---: | :---: |
| Unique NPC | Yes | Yes | No |
| Persistent generated NPC | No | Yes | No |
| Fixed-role NPC | No | No | Yes |
| Random NPC | No | No | No |
| Boss monster | Yes | No | No |
| Named monster | No | No | No |
| Ordinary enemy | No | No | No |

- Unique NPCs are the same in every playthrough
- Fixed-role NPCs are the NPCs of the roles in [[Requirements/Settlement#NPC Roles]]
- Boss monsters are the same in every playthrough
- Named monsters are strong monsters that spawn randomly, for example in random dungeons

## Default Groups

- Fixed-role NPCs start in the Default Friendly group
- Random NPCs start in the Default Neutral group

# Behavior

## Sight

- Every character has a sight range
- Sight range is a circle of 7 tiles radius
- A character sees an enemy that is inside its sight range

## Enemy Behavior

- A character next to an Enemy attacks it
- A character chases an Enemy it sees
- A character that loses sight of the Enemy walks to the last tile where it saw it
- A character that reaches that tile and does not see the Enemy stops chasing

## Wandering

- Random Friendly and Neutral NPCs wander across the map

## Party Member Behavior

- Party members follow the player instead of wandering
- Party members fight automatically without waiting for the player (see [[Requirements/Teams#Fighting]])
- Each party member has AI settings
- AI settings decide whether the party member stays close to the player or wanders far from the player
- AI settings decide whether the party member fights enemies on its own
- Each party member has its own combat preference

## Selfish AI

- A master that is not yet a resident fights using Selfish AI (see [[Requirements/Companions#NPC Master]])
- Selfish AI does not help the player
- Selfish AI only defends the master itself

# Levelling

- NPCs eat food to gain attribute exp (see [[Requirements/Progression]])
- NPCs level up on their own when they have enough exp
- Levelling up awards +1 trait point (see [[Requirements/Traits#Trait Points]])
- NPCs hold their trait points until they are given trait fruits
