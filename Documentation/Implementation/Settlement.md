> Player-facing requirements: [[Features/Settlement]]

Not started.

# Terminology

- [ ] `TRM-1` A map is any area of the world (see [[Implementation/World#Maps]])
- [ ] `TRM-2` A settlement is a map claimed by a faction
- [ ] `TRM-3` Base building as part of a settlement

# Claiming a Settlement

- [ ] `CLM-1` Every new game creates one fixed starting settlement
- [ ] `CLM-2` Claiming another map needs a land deed, traveling to its tile on the world map, entering and claiming
- [ ] `CLM-3` A claimed map allows assigning residents and queuing production, and is skipped by the weekly reset
- [ ] `CLM-4` Multiple settlements per player, with one marked as home

# Home Settlement

- [ ] `HOM-1` The starting settlement is the default home
- [ ] `HOM-3` A new game starts in the player's settlement
- [ ] `HOM-2` Party members, slaves and pets belong to the home settlement's NPCs

# Settlement Attributes

- [ ] `SAT-1` Faction
- [ ] `SAT-2` Fertility / Max Fertility
- [ ] `SAT-3` Population / Max Population
- [ ] `SAT-4` Slaves can be assigned as residents, and party members drawn from residents still count towards the population

# Building

- [ ] `BLD-1` Building and breaking works on any map, and unclaimed wild maps reset at the weekly cycle
- [ ] `BLD-2` Permanent facilities, production stations and housing can only be placed on claimed land
- [ ] `BLD-3` Same action permissions on most land

# Ladders

- [ ] `LAD-1` Ladders can be bought
- [ ] `LAD-2` A ladder placed against an indoor wall creates an identical floor above
- [ ] `LAD-3` Walls of a building with a ladder can't be mined
- [ ] `LAD-4` A ladder can't be mined until the floor above is completely empty

# Production Queue

- [ ] `PQU-1` Queue production at any production station
- [ ] `PQU-2` Assign residents to stations from the Settlement Management Board
- [ ] `PQU-3` Abstract daily production with outputs deposited in storage containers

# Storage

- [ ] `SST-1` Share setting: whether residents can use a container
- [ ] `SST-2` Filter setting: which items can go in
- [ ] `SST-3` Priority setting: which container receives items first

# Residents and Livestock

Covered in [[Implementation/NPC AI#Roles]].
