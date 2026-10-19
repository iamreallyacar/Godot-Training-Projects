> Player-facing requirements: [[Features/Cultivation]]

Not started. Depends on the stats in [[Implementation/Characters#Stats]] and on location SP (spirit) and Feng Shui from [[Implementation/World#Maps]].

# Magic and Cultivation

- [ ] `MAG-1` Spells and mystical arts both exist as usable abilities
- [ ] `MAG-2, MAG-3` Both spend SP; Mys sets their strength and damage
- [ ] `MAG-4` Cultivation costs no SP, breakthroughs do

# Tiers

## Tier List

- [ ] `TIR-1` Mortal, SP (spirit) Refining and Foundation tiers

## Tier Bonuses

- [ ] `TIR-2` Each tier permanently raises base attribute potential
- [ ] `TIR-3` Each tier raises Speed

# Breakthrough

## Requirements

- [ ] `BRK-1` Cultivation value, gained from cultivation manuals
- [ ] `BRK-2` Feng Shui value at the breakthrough location
- [ ] `BRK-3` Location SP plus the character's SP
- [ ] `BRK-4` Location element density plus the character's element affinity
- [ ] `BRK-5` A breakthrough manual of the matching element, consumed on use

## Breakthrough Process

- [ ] `BRK-6` Uninterruptible channel of 100 in-game turns after starting (see [[Implementation/World#World Clock]])
- [ ] `BRK-7` Guards (players or friendly NPCs) can protect the channeling character
- [ ] `BRK-8` An enemy reaching the character during the channel fails the breakthrough
- [ ] `BRK-9` An uninterrupted channel advances the character to the next tier

## Failure Penalties

- [ ] `BRK-10` Failure is harsher than death
- [ ] `BRK-11` Failure applies severe negative status effects lasting a few days (see [[Implementation/Characters#Status Effects]])
- [ ] `BRK-12` Failure permanently reduces several stats

# Manuals

- [ ] `MAN-1` One cultivation manual per element, giving cultivation and element affinity
- [ ] `MAN-2` All cultivation manuals raise the same cultivation stat
- [ ] `MAN-3` One breakthrough manual per element, consumed to start a breakthrough
- [ ] `MAN-4` Breakthrough manuals give different stat boosts at each tier
