> How this is built: [[Implementation/Settlement]]

# Terminology

- `TRM-1` Map: any area of the world (see [[Features/World#Maps]])
- `TRM-2` Settlement: a map claimed by a faction, including the player's own
- `TRM-3` Base Building: the construction part of a settlement

# Claiming a Settlement

- `CLM-1` The player starts every playthrough with one fixed settlement
- `CLM-2` Additional maps are claimed by obtaining a land deed, traveling to the desired tile on the world map, entering it, and claiming it
- `CLM-3` Claiming land allows the player to assign residents, queue production, and protect the map from weekly resets
- `CLM-4` The player can have more than one settlement, and sets one of them as their home

# Home Settlement

- `HOM-1` The starting settlement is the default home settlement
- `HOM-3` A new game starts with the player in their own settlement
- `HOM-2` Party members, slaves and pets count as NPCs of the home settlement (see [[Features/Characters#Companion Defeat]])

Defeated players wake up at their home settlement (see [[Features/Characters#Player Defeat]]).

# Settlement Attributes

- `SAT-1` Faction: who owns the settlement
- `SAT-2` Fertility / Max Fertility: how many crops can grow
- `SAT-3` Population / Max Population: how many people can live there
- `SAT-4` Slaves can be assigned as residents, and party members drawn from residents still count towards the population

# Building

Building parts are listed in [[Features/Objects#Building Parts]].

- `BLD-1` Building and breaking is allowed on any map, but unclaimed wild maps reset at the weekly cycle (see [[Features/World#Weekly Cycle]])
- `BLD-2` Building permanent facilities, production stations, and housing requires claimed settlement land so structures are not erased
- `BLD-3` Action permissions are the same on most land

# Ladders

Elin buildings only have one floor. Ladders add more.

- `LAD-1` Ladders can be bought
- `LAD-2` A ladder placed against an indoor wall creates an identical floor above
- `LAD-3` The walls of a building with a ladder can't be mined
- `LAD-4` A ladder can't be mined until the floor above is completely empty

# Production Queue

- `PQU-1` Queue production at any production station
- `PQU-2` Assign residents to production stations from the Settlement Management Board
- `PQU-3` Production and work are calculated abstractly each day without physical pathfinding AI; outputs are automatically deposited into storage containers

# Storage

- `SST-1` Share: whether residents can use the container
- `SST-2` Filter: which items can go in
- `SST-3` Priority: which container items go into first

# Residents and Livestock

Covered in [[Features/NPC AI#Roles]].
