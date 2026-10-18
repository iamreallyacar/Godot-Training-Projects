> How this is built: [[Implementation/Settlement]]

# Terminology

- **Map**: any area of the world (see [[Features/World#Maps]])
- **Settlement**: a map claimed by a faction, including the player's own
- **Base Building**: the construction part of a settlement

- Which factions exist, and how do they relate to each other: allies, enemies, trade?
- How does a map become a settlement: the player claims it by an action, with requirements?
- Can the player take over an NPC settlement, or can NPCs take over the player's?
- Is the player's settlement one map, or can it spread over several?
- Does the settlement keep running while the player is away, such as crops growing and residents working?
- In multiplayer, is the settlement shared by all players or does each player have one?
- Can the settlement be attacked (raids, monster waves)? If so, how does the player defend it?
- Do other settlements trade, hire, or send visitors?

# Settlement Attributes

- Faction: who owns the settlement
- Fertility / Max Fertility: how many crops can grow
- Population / Max Population: how many people can live there

- How does fertility change: farming, fertiliser, seasons?
- What decides Max Population: beds, buildings, food?
- Where do new residents come from: recruiting only, immigration, births?
- Are there other attributes like happiness, security, wealth or prosperity?

# Building

Building parts are listed in [[Features/Objects#Building Parts]].

- Building and breaking is allowed everywhere
- Action permissions are the same on most land

- Does "everywhere" include other factions' settlements? What are the exceptions to "most land"?
- How does the player build: place a blueprint and builders do the work, or place it instantly using materials?
- Do materials get spent when placing, and are they refunded when breaking?
- Does building take game time or turns?
- Is there any limit on building such as size, count or height?
- Can the player change the ground (dig, pave, flatten)?

## Ladders

Elin buildings only have one floor. Ladders add more.

- Ladders can be bought
- A ladder placed against an indoor wall creates an identical floor above
- The walls of a building with a ladder can't be mined
- A ladder can't be mined until the floor above is completely empty

- Who sells ladders and why can't the player craft them?
- What does "identical floor" mean: the upper floor copies the layout of the one below, or just has the same footprint?
- After the upper floor exists, can the player build and change it freely?
- How many floors can a building have?
- How does the player see a floor: one floor at a time, a roof that hides, a floor switch?
- Can NPCs and enemies use ladders?
- What does "mined" mean here? Is mining the way the player removes walls and objects?
- What does "empty" mean for the floor above: no objects, no characters, or both?

# Production Queue

- Queue production at any production station
- Assign residents to production stations from the Settlement Management Board
- Assigned residents spend stamina to work through the queue

- Is the queue per station or one for the whole settlement?
- Can queue items be reordered, repeated or set to "keep X in stock"?
- Where do outputs go: into storage or onto the floor?
- Where do materials come from and what happens when they run out?
- What happens when a resident runs out of stamina: rest, switch job, stop?
- Does the player have to be present for production to happen?

# Storage

- Share: whether residents can use the container
- Filter: which items can go in
- Priority: which container items go into first

- Do residents move items between containers on their own?
- Can food rot? Is there any reason to separate food from other items?
- Are these settings per container or can they be set for all?

# Residents and Livestock

Covered in [[Features/NPC AI#Roles]].
