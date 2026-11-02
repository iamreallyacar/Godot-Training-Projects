# Auto Combat

Relations (Enemy, Neutral, Friendly) are in [[Requirements/Teams]].

- Auto Combat starts when the player right-clicks an Enemy
- The clicked character becomes the target
- The character chases the target and attacks it on its own
- Auto Combat follows the Auto Combat Preferences
- Auto Combat stops when the target is defeated
- Auto Combat stops when the character is defeated
- [Provisional] Until preferences exist, every character fights as Adaptive, Closest and Chase do
- [Provisional] Auto Combat's chase never takes a map exit, as an NPC's does not (see [[Requirements/NPC AI#Enemy Behavior]])
- Attacking a Neutral NPC makes it an Enemy of the attacker's group (see [[Requirements/Teams#Attacking]])

## Single Attacks

- Left-clicking an Enemy in range for the character's attack preference attacks it once, as that preference decides (see Auto Combat Preferences)
- Left-clicking an Enemy out of range for the character's attack preference walks towards it and does not attack
- Left-clicking a tile further away walks to that tile
- Walking this way does not chase an Enemy that moves
- [Provisional] Until attack preferences exist, an attack reaches the 8 tiles around the attacker
- [Provisional] Each attack shows above its target for 0.8 seconds: its damage, 0 included, or "miss"
- Every object with the Health tag that is not an Enemy offers Attack in its middle-click menu, including objects with no group (such as a training dummy or a crate)

## Auto Combat Preferences

- The Actor tag holds the object's Auto Combat Preferences
- A new character, including every companion, starts with Adaptive, Closest and Chase
- A player sets their own preferences in the Auto Attack Settings section of the Game Settings Tab (see [[Requirements/User Interface#Settings]])
- A party member's preferences are set in its AI settings (see [[Requirements/NPC AI#Party Member Behavior]])
- With the Ranged attack preference and no ranged weapon equipped, Auto Combat does not start and a message is shown
- A party member with the Ranged attack preference and no ranged weapon equipped attacks as with Melee
- With the Adaptive attack preference and no ranged weapon equipped, the character attacks as with Melee
- When the target is out of sight, the character walks to the last tile where it saw the target, then stops
- The attack preference is one of: Melee, Ranged, Adaptive
- The targeting preference is one of: Lowest HP, Lowest HP percentage, Closest
- The targeting preference is used only when a new target is picked
- The chase preference is one of: Chase, Switch Target, Stop
- A chase stops once the character cannot get any closer to the target
- That stop spends no turn

| Category | Option | Behavior |
| :--- | :--- | :--- |
| **Attack** | Melee | Always engages adjacent targets using equipped melee weapons |
| **Attack** | Ranged | Attacks targets from a distance using the ranged slot weapon |
| **Attack** | Adaptive | Uses melee when the target is adjacent, ranged when far |
| **Targeting** | Closest | Selects the Enemy with the smallest tile distance |
| **Targeting** | Lowest HP | Selects the Enemy with the lowest absolute HP |
| **Targeting** | Lowest HP percentage | Selects the Enemy with the lowest percentage of max HP |
| **Chase** | Chase | Keeps walking towards the target until adjacent or in range |
| **Chase** | Switch Target | Retargets to the next priority Enemy if the current one runs away |
| **Chase** | Stop | Cancels Auto Combat if the target moves out of immediate engagement |
