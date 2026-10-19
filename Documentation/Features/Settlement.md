> How this is built: [[Implementation/Settlement]]

# Terminology

- `TRM-1` Map: any area of the world (see [[Features/World#Maps]])
- `TRM-2` Settlement: a map claimed by a faction, including the player's own
- `TRM-3` Base Building: the construction part of a settlement

- Which factions exist, and how do they relate to each other: allies, enemies, trade? Do other settlements trade, hire, or send visitors?
- Can the player take over an NPC settlement, or can NPCs take over the player's? Can a settlement be attacked (raids, monster waves), and how does the player defend it?
- In multiplayer, is the settlement shared by all players or does each player have one?

# Claiming a Settlement

- `CLM-1` The player starts every playthrough with one fixed settlement
- `CLM-2` Additional maps are claimed by obtaining a land deed, traveling to the desired tile on the world map, entering it, and claiming it
- `CLM-3` Claiming land allows the player to assign residents, queue production, and protect the map from weekly resets
- `CLM-4` The player can have more than one settlement, and sets one of them as their home

# Home Settlement

- `HOM-1` The starting settlement is the default home settlement
- `HOM-2` Party members, slaves and pets count as NPCs of the home settlement (see [[Features/Characters#Companion Defeat]])

Defeated players wake up at their home settlement (see [[Features/Characters#Player Defeat]]).

- How many settlements can the player have? Can the home be changed freely, or does it cost something or need a bed or building?
- What else does the home settlement do: where mail or merchants find the player, special facilities?
- What happens to the NPCs of a settlement that is no longer home?

# Settlement Attributes

- `SAT-1` Faction: who owns the settlement
- `SAT-2` Fertility / Max Fertility: how many crops can grow
- `SAT-3` Population / Max Population: how many people can live there
- `SAT-4` Slaves can be assigned as residents, and party members drawn from residents still count towards the population

- How does fertility change: farming, fertiliser, seasons?
- What decides Max Population: beds, buildings, food?
- Where do new residents come from: recruiting only, immigration, births?

# Building

Building parts are listed in [[Features/Objects#Building Parts]].

- `BLD-1` Building and breaking is allowed on any map, but unclaimed wild maps reset at the weekly cycle (see [[Features/World#Weekly Cycle]])
- `BLD-2` Building permanent facilities, production stations, and housing requires claimed settlement land so structures are not erased
- `BLD-3` Action permissions are the same on most land

- Does "everywhere" include other factions' settlements? What are the exceptions to "most land"?
- How does the player build: place a blueprint and builders do the work, or place it instantly using materials? Are materials spent when placing and refunded when breaking, and does it take game time?
- Can the player change the ground (dig, pave, flatten)?

# Ladders

Elin buildings only have one floor. Ladders add more.

- `LAD-1` Ladders can be bought
- `LAD-2` A ladder placed against an indoor wall creates an identical floor above
- `LAD-3` The walls of a building with a ladder can't be mined
- `LAD-4` A ladder can't be mined until the floor above is completely empty

- Who sells ladders and why can't the player craft them?
- What does "identical floor" mean: the upper floor copies the layout of the one below, or just has the same footprint? Can the player change it freely afterwards?
- How many floors can a building have, and how does the player see a floor: one floor at a time, a roof that hides, a floor switch?
- What does "mined" mean here (is mining how the player removes walls and objects?) and what does "empty" mean: no objects, no characters, or both?

# Production Queue

- `PQU-1` Queue production at any production station
- `PQU-2` Assign residents to production stations from the Settlement Management Board
- `PQU-3` Production and work are calculated abstractly each day without physical pathfinding AI; outputs are automatically deposited into storage containers

# Storage

- `SST-1` Share: whether residents can use the container
- `SST-2` Filter: which items can go in
- `SST-3` Priority: which container items go into first

- Are these settings per container or can they be set for all?
- Can food rot? Is there any reason to separate food from other items?

# Residents and Livestock

Covered in [[Features/NPC AI#Roles]].
