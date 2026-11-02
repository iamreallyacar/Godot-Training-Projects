# Affinity

- Affinity is a tag; the Character tag includes it (see [[Requirements/Characters]])
- Only objects with the Affinity tag can be gifted and have Affinity tiers
- Affinity is a number
- Affinity has no minimum
- Affinity has no maximum
- An object with the Affinity tag tracks a separate Affinity towards each player character, up to 4 (one per character slot, see [[Requirements/Multiplayer#Character Slots]])
- A character does not track Affinity while it is controlled by a player
- Affinity is divided into 9 tiers
- Each NPC's tier towards a player is decided by its Affinity towards that player

## Tiers

- Nemesis: Affinity of -500 or below
- Hated: Affinity from -499 to -250
- Disliked: Affinity from -249 to -100
- Distrustful: Affinity from -99 to -1
- Neutral: Affinity from 0 to 99
- Friendly: Affinity from 100 to 249
- Trusted: Affinity from 250 to 499
- Loved: Affinity from 500 to 749
- Devoted: Affinity of 750 or above

## Tier Effects

- A Nemesis NPC has every Hated tier effect
- A Nemesis NPC chases the player while both are on the same map
- A Nemesis NPC chases the player even when it cannot see the player
- A Hated NPC is an Enemy of the player's group
- A Disliked NPC refuses dialogue with the player
- A Disliked NPC applies a severe trade price penalty to the player
- [Conflict] A Disliked NPC refuses dialogue, but Store is a dialogue option and the penalty applies to trade: does refusal leave Store open, or does the penalty never apply?
- A Distrustful NPC is reluctant in dialogue with the player
- A Distrustful NPC applies a minor trade price penalty to the player
- [Provisional] The severe penalty is 50 and the minor penalty is 15 (see [[Requirements/Settlement#Trade Prices]])
- A Neutral NPC offers standard dialogue and basic commerce to the player
- A Friendly NPC offers the player a challenge duel (see [[Requirements/Humiliation#Challenge Duels]])
- A Trusted pet allows the player to change its equipment
- A Loved NPC offers intimate dialogue to the player
- A Devoted master becomes a resident (see [[Requirements/Companions#NPC Master]])
- Negative tier effects do not apply to the player's slaves
- Negative tier effects do not apply to the player's pets
- A hostile tier effect applies only to the group of the player whose Affinity caused it

## Changing Affinity

- Gifting an item to an NPC raises its Affinity towards the player
- The Affinity gained from a gift is based on the item's value
- Enemy NPCs cannot be gifted
- A master's Affinity changes are in [[Requirements/Companions#NPC Master]]

# Karma

- Karma is a property of the Character tag
- Karma changes only while the character is controlled by a player
- Each character has its own Karma
- Karma ranges from -100 to +100
- Karma starts at 0
- Completing a quest raises Karma
- Failing a quest lowers Karma
- Breaking things in an NPC settlement lowers Karma
- Picking things up in an NPC settlement lowers Karma
- [Provisional] Completing a quest raises Karma by 2
- [Provisional] Failing a quest lowers Karma by 2
- [Provisional] Breaking an object in an NPC settlement lowers Karma by 1
- [Provisional] Picking up an object or stack in an NPC settlement lowers Karma by 1, so with Karma starting at 0 a new player's first pick-up there makes them evil
- Killing a Neutral NPC does not change Karma
- A player with Karma below 0 is evil
- Neutral NPCs are Enemies of an evil player's group
- Every NPC in an NPC settlement is an Enemy of an evil player's group
- NPCs in a player settlement do not become Enemies because of Karma
