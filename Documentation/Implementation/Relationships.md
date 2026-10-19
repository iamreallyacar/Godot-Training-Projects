> Player-facing requirements: [[Features/Relationships]]

Not started.

# Affinity

- [ ] `AFF-1` Per-NPC affinity value towards the player with no limits
- [ ] `AFF-2` Players have no affinity

# Karma

- [ ] `KRM-1` Karma value clamped to -100 to 100

# Humiliation

- [ ] `HUM-1` Humiliation value clamped to 0 to 100
- [ ] `HUM-2` Weekly decrease of 1 (see [[Implementation/World#Weekly Cycle]])
- [ ] `HUM-3` +20 on losing a challenge battle against an NPC
- [ ] `HUM-4` Challenge battles run in a temporary duel arena; both combatants return to where they met, with no death penalties
- [ ] `HUM-5` Dying in standard combat adds humiliation (see [[Implementation/Characters#Player Defeat]])

# Personality

- [ ] `PER-1` Humble personality scales humiliation given and received down
- [ ] `PER-2` Brat personality scales humiliation given and received up

# Memory of Defeat

- [ ] `MOD-1` Per-NPC memory of defeat counter on players, capped at 5, raised by losing a challenge duel to a unique NPC
- [ ] `MOD-2` Damage dealt to that NPC is reduced 20% per memory and damage taken from them is raised 20% per memory
- [ ] `MOD-3` Losing a 5th challenge duel makes the player that NPC's slave, but random hostile encounters never do
- [ ] `MOD-4` Duel defeat skips death penalties but still adds a memory and humiliation

# Slaves, Pets and Party Members

- [ ] `COM-1` Slaves and pets can join the party
- [ ] `COM-2` Managing a pet's equipped items needs high affinity
- [ ] `COM-3` The player can always manage a slave's inventory and equipment

## Player Slave, NPC Master

- [ ] `COM-4` The master can take any item from the player's inventory
- [ ] `COM-5` The player can buy their freedom for a price set by the master
- [ ] `COM-6` Normal recruitment is refused for a master; a separate submission or devotion meter unlocks it

## NPC Slave, Player Master

- [ ] `COM-7` Slave traders sell NPC slaves
- [ ] `COM-8` The player can manage an NPC slave's inventory

# Offspring

- [ ] `OFF-1` Mating starts the taiko drum minigame (see [[Implementation/Minigames#Taiko Drum]])
- [ ] `OFF-2` Reaching the target score produces a fertilized egg
- [ ] `OFF-3` The score never changes the child's stats or traits
- [ ] `OFF-4` Mating is limited to once per week per NPC
- [ ] `OFF-5` The child's race is picked from the parents' races
