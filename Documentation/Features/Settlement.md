# Terminology

- `TRM-1` Map: any area of the world (see [[Features/World#Maps]]) - [Medium]
- `TRM-2` Settlement: a map claimed by a faction, including the player's own - [Medium]
- `TRM-3` Base Building: the construction part of a settlement - [Medium]

# Claiming a Settlement

- `CLM-1` The player starts every playthrough with one fixed settlement - [High]
- `CLM-2` Claiming an additional map requires a land deed - [Medium]
- `CLM-5` A map is claimed by travelling to its tile on the world map, entering it, and claiming it - [Medium]
- `CLM-3` Claimed land lets the player assign residents - [Medium]
- `CLM-6` Claimed land lets the player queue production - [Medium]
- `CLM-7` Claimed land is protected from weekly resets (see `WKC-4`) - [Medium]
- `CLM-4` The player can have more than one settlement - [Medium]
- `CLM-8` The player sets one of their settlements as their home - [Medium]

# Home Settlement

- `HOM-1` The starting settlement is the default home settlement - [High]
- `HOM-3` A new game starts with the player in their own settlement - [High]
- `HOM-2` Party members, slaves and pets count as NPCs of the home settlement - [Medium]

Defeated players wake up at their home settlement (see `DTH-1`).

# Settlement Attributes

- `SAT-1` Faction: who owns the settlement - [Medium]
- `SAT-2` Fertility / Max Fertility: how many crops can grow - [Medium]
- `SAT-3` Population / Max Population: how many people can live there (slaves as residents: `ROL-10`; party members drawn from residents: `ROL-15`) - [Medium]

# Building

Building parts are listed in [[Features/Objects#Building Parts]].

- `BLD-1` Building and breaking is allowed on any map (unclaimed wild maps reset weekly, see `WKC-4`) - [High]
- `BLD-2` Building permanent facilities, production stations and housing requires claimed settlement land, so structures are not erased - [High]
- `BLD-3` Action permissions are the same on most land - [Medium]

# Ladders

Elin buildings only have one floor. Ladders add more.

- `LAD-1` Ladders can be bought - [Low]
- `LAD-2` A ladder placed against an indoor wall creates an identical floor above - [Low]
- `LAD-3` The walls of a building with a ladder can't be mined - [Low]
- `LAD-4` A ladder can't be mined until the floor above is completely empty - [Low]

# Production Queue

- `PQU-1` Production can be queued at any production station - [Medium]
- `PQU-2` Residents are assigned to production stations from the Settlement Management Board - [Medium]
- `PQU-3` Production is calculated abstractly each day, like resident work (see `WRK-1`) - [Medium]
- `PQU-4` Production output is automatically deposited into storage containers - [Medium]

# Storage

- `SST-1` Share: whether residents can use the container - [Low]
- `SST-2` Filter: which items can go in - [Low]
- `SST-3` Priority: which container items go into first - [Low]

# Residents and Livestock

Covered in [[Features/NPC AI#Roles]].
