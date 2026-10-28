# Magic and Cultivation

Magic and mystical arts (cultivation techniques) coexist.

- Magic spells and mystical arts both exist in the game
- Spells and mystical arts cost SP to cast
- SP is spent when casting spells or using mystical arts, with damage scaling with the Mys stat (see `STA-7`)
- Cultivating passively and reading manuals does not cost SP
- Starting a breakthrough costs SP (see `BRK-3`)

# Tiers

## Tier List

- Cultivation tiers: Mortal, Refining, Foundation

## Tier Bonuses

- Reaching a higher tier permanently increases Potential across all stats, raising future levelling speed (see `PRG-4`)
- Reaching a higher tier permanently increases Spd

### Cultivation Tier Catalog

| Tier Name      | Rank   | Base SP Threshold | Permanent Potential Bonus                 | Permanent Speed Bonus | Breakthrough Requirements                                          | Status |
| :------------- | :----- | :---------------- | :---------------------------------------- | :-------------------- | :----------------------------------------------------------------- | :----- |
| **Mortal**     | Tier 0 | 0 SP              | Base (100)                                | Base Speed (100)      | Starting baseline tier for mortal characters                       | Medium |
| ** Refining**  | Tier 1 | 500 SP            | +25% Potential across all stats (`TIR-2`) | +10 Speed (`TIR-3`)   | Manual study (`MAN-2`), Feng Shui room, Elemental Manual (`MAN-4`) | Medium |
| **Foundation** | Tier 2 | 2,000 SP          | +50% Potential across all stats (`TIR-2`) | +20 Speed (`TIR-3`)   | Advanced manual study, High Feng Shui node, Foundation Pill        | Medium |

# Breakthrough

A breakthrough advances a character to the next tier.

## Requirements

- Advancing to the next tier requires reaching the required cultivation exp from manuals (see [[#Manuals]])
- The breakthrough location must meet a minimum Feng Shui rating
- Combined SP of the location and the character must meet the tier's SP threshold
- Combined element of the location and the character must meet the tier's element threshold
- A breakthrough requires an elemental breakthrough manual matching the target element

## Breakthrough Process

- A breakthrough takes 100 turns (1 in-game hour) where the character cannot move or act
- Allies can defend the character during the breakthrough
- If an enemy hits the character during the 100 turns, the breakthrough fails
- Completing the 100 turns without interruption succeeds and advances the character to the next tier

## Failure Penalties

- A failed breakthrough inflicts negative status effects lasting multiple days
- A failed breakthrough permanently reduces stats

# Manuals

- One cultivation manual for each element: Fire, Water, Earth, Metal, Wood
- Reading a manual gives cultivation exp and element affinity (see `BRK-1`)
- Manuals give the same amount of cultivation exp regardless of element
- One breakthrough manual for each element, consumed to start a breakthrough (see `BRK-5`)
- Each elemental breakthrough manual gives a different stat bonus on success
