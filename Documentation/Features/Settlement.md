> How this is built: [[Implementation/Settlement]]

# Terminology

- **Map**: any area of the world (see [[Features/World#Maps]])
- **Settlement**: a map claimed by a faction, including the player's own
- **Base Building**: the construction part of a settlement

- Which factions exist, and how do they relate to each other: allies, enemies, trade? Do other settlements trade, hire, or send visitors?
- How does a map become a settlement: the player claims it by an action, with requirements?
- Can the player take over an NPC settlement, or can NPCs take over the player's? Can a settlement be attacked (raids, monster waves), and how does the player defend it?
- In multiplayer, is the settlement shared by all players or does each player have one?

# Home Settlement

- The player can have more than one settlement, and sets one of them as their home
- Party members, slaves and pets count as NPCs of the home settlement (see [[Features/Characters#Death]])

- How many settlements can the player have? Can the home be changed freely, or does it cost something or need a bed or building?
- What does the home do besides respawning companions: where a defeated player returns, where mail or merchants find them?
- What happens to the NPCs of a settlement that is no longer home?

# Settlement Attributes

- Faction: who owns the settlement
- Fertility / Max Fertility: how many crops can grow
- Population / Max Population: how many people can live there

- How does fertility change: farming, fertiliser, seasons?
- What decides Max Population: beds, buildings, food?
- Where do new residents come from: recruiting only, immigration, births?

# Building

Building parts are listed in [[Features/Objects#Building Parts]].

- Building and breaking is allowed everywhere
- Action permissions are the same on most land

- Does "everywhere" include other factions' settlements? What are the exceptions to "most land"?
- How does the player build: place a blueprint and builders do the work, or place it instantly using materials? Are materials spent when placing and refunded when breaking, and does it take game time?
- Can the player change the ground (dig, pave, flatten)?

## Ladders

Elin buildings only have one floor. Ladders add more.

- Ladders can be bought
- A ladder placed against an indoor wall creates an identical floor above
- The walls of a building with a ladder can't be mined
- A ladder can't be mined until the floor above is completely empty

- Who sells ladders and why can't the player craft them?
- What does "identical floor" mean: the upper floor copies the layout of the one below, or just has the same footprint? Can the player change it freely afterwards?
- How many floors can a building have, and how does the player see a floor: one floor at a time, a roof that hides, a floor switch?
- What does "mined" mean here (is mining how the player removes walls and objects?) and what does "empty" mean: no objects, no characters, or both?

# Production Queue

- Queue production at any production station
- Assign residents to production stations from the Settlement Management Board
- Assigned residents spend stamina to work through the queue

- Is the queue per station or one for the whole settlement? Can queue items be reordered, repeated or set to "keep X in stock"?
- Where do materials come from and what happens when they run out? Where do outputs go: into storage or onto the floor?
- Does the player have to be present for production to happen, given that time only moves when a player acts (see [[Features/World#World Clock]])?

# Storage

- Share: whether residents can use the container
- Filter: which items can go in
- Priority: which container items go into first

- Are these settings per container or can they be set for all?
- Can food rot? Is there any reason to separate food from other items?

# Residents and Livestock

Covered in [[Features/NPC AI#Roles]].
