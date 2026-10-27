# Magic and Cultivation

Magic and mystical arts (cultivation techniques) coexist.

| ID    | Requirements                                                                                          | Priority |
| ----- | ----------------------------------------------------------------------------------------------------- | -------- |
| MAG-1 | Magic spells and mystical arts both exist in the game                                                 | Medium   |
| MAG-2 | Spells and mystical arts cost SP to cast                                                              | Medium   |
| MAG-3 | SP is spent when casting spells or using mystical arts, with damage scaling with the Mys stat (see `STA-7`) | Medium   |
| MAG-4 | Cultivating passively and reading manuals does not cost SP                                            | Medium   |
| MAG-5 | Starting a breakthrough costs SP (see `BRK-3`)                                                        | Medium   |

# Tiers

## Tier List

| ID    | Requirements                                    | Priority |
| ----- | ----------------------------------------------- | -------- |
| TIR-1 | Cultivation tiers: Mortal, Refining, Foundation | Medium   |

## Tier Bonuses

| ID    | Requirements                                                                                                   | Priority |
| ----- | -------------------------------------------------------------------------------------------------------------- | -------- |
| TIR-2 | Reaching a higher tier permanently increases Potential across all stats, raising future levelling speed (see `PRG-4`) | Medium   |
| TIR-3 | Reaching a higher tier permanently increases Spd                                                               | Medium   |

### Cultivation Tier Catalog

| Tier Name      | Rank   | Base SP Threshold | Permanent Potential Bonus                 | Permanent Speed Bonus | Breakthrough Requirements                                          | Status |
| :------------- | :----- | :---------------- | :---------------------------------------- | :-------------------- | :----------------------------------------------------------------- | :----- |
| **Mortal**     | Tier 0 | 0 SP              | Base (100)                                | Base Speed (100)      | Starting baseline tier for mortal characters                       | Medium |
| ** Refining**  | Tier 1 | 500 SP            | +25% Potential across all stats (`TIR-2`) | +10 Speed (`TIR-3`)   | Manual study (`MAN-2`), Feng Shui room, Elemental Manual (`MAN-4`) | Medium |
| **Foundation** | Tier 2 | 2,000 SP          | +50% Potential across all stats (`TIR-2`) | +20 Speed (`TIR-3`)   | Advanced manual study, High Feng Shui node, Foundation Pill        | Medium |

# Breakthrough

A breakthrough advances a character to the next tier.

## Requirements

| ID    | Requirements                                                                                             | Priority |
| ----- | -------------------------------------------------------------------------------------------------------- | -------- |
| BRK-1 | Advancing to the next tier requires reaching the required cultivation exp from manuals (see [[#Manuals]]) | Medium   |
| BRK-2 | The breakthrough location must meet a minimum Feng Shui rating                                           | Medium   |
| BRK-3 | Combined SP of the location and the character must meet the tier's SP threshold                           | Medium   |
| BRK-4 | Combined element of the location and the character must meet the tier's element threshold               | Medium   |
| BRK-5 | A breakthrough requires an elemental breakthrough manual matching the target element                     | Medium   |

## Breakthrough Process

| ID    | Requirements                                                                                     | Priority |
| ----- | ------------------------------------------------------------------------------------------------ | -------- |
| BRK-6 | A breakthrough takes 100 turns (1 in-game hour) where the character cannot move or act           | Medium   |
| BRK-7 | Allies can defend the character during the breakthrough                                          | Medium   |
| BRK-8 | If an enemy hits the character during the 100 turns, the breakthrough fails                      | Medium   |
| BRK-9 | Completing the 100 turns without interruption succeeds and advances the character to the next tier | Medium   |

## Failure Penalties

| ID     | Requirements                                                                      | Priority |
| ------ | --------------------------------------------------------------------------------- | -------- |
| BRK-10 | A failed breakthrough inflicts negative status effects lasting multiple days      | Medium   |
| BRK-11 | A failed breakthrough permanently reduces stats                                   | Medium   |

# Manuals

| ID    | Requirements                                                                                | Priority |
| ----- | ------------------------------------------------------------------------------------------- | -------- |
| MAN-1 | One cultivation manual for each element: Fire, Water, Earth, Metal, Wood                    | Medium   |
| MAN-2 | Reading a manual gives cultivation exp and element affinity (see `BRK-1`)                   | Medium   |
| MAN-3 | Manuals give the same amount of cultivation exp regardless of element                       | Medium   |
| MAN-4 | One breakthrough manual for each element, consumed to start a breakthrough (see `BRK-5`)     | Medium   |
| MAN-5 | Each elemental breakthrough manual gives a different stat bonus on success                  | Medium   |
