# Species

- A species is a tag (see [[Requirements/Objects]])
- An object can have several species tags
- Each species tag adds its values: base stats, starting skills, starting traits and equipment slot counts (for example, 2 hands and 8 hands give 10 hands)
- A species tag added during the game also adds its values
- Whether a species can be picked in character creation is set in its content entry
- A species belongs to a species group
- Species groups are Humanoid, Animal, Bird, Insect, Arachnid and Cephalopod
- The species decides the appearance options

## Equipment Slots

- Equipment slots belong to the Body tag; species tags give the slot counts
- Equipment slots are hands, ranged, head, body, legs and feet
- Hand slots are all identical
- Hand slots are numbered Hand 1, Hand 2 and so on
- A species group has any number of hand slots
- Which species have a ranged slot is not defined yet
- This table is content, to be moved to content data

| Members | Hands | Head | Body | Legs | Feet |
| :--- | :---: | :---: | :---: | :---: | :---: |
| Human, Elf, Dwarf | 2 | 1 | 1 | 1 | 1 |
| Dog, Cat, Bear | 2 | 1 | 1 | 0 | 1 |
| Chicken, Pigeon | 2 | 1 | 0 | 0 | 1 |
| Ant, Cockroach | 2 | 0 | 0 | 0 | 0 |
| Spider, Scorpion | 6 | 0 | 0 | 0 | 0 |
| Octopus | 8 | 1 | 0 | 0 | 0 |

## Base Stats

This table is being filled in. It is content, to be moved to content data.

- The STR, END, DEX, PER, LER, WIL, CHA, SPD and LUK values are the species' starting attribute levels
- There is no default starting attribute level; every species states its own
- Each species gives the flat values of the derived maxima (Max HP, Max Stamina, Max Carry Weight); the table has no columns for them yet (see [[Requirements/Stats#Attributes]])

| Species | MAX SP | MAX HGR | MAX SLP | STR | END | DEX | PER | LER | WIL | CHA | LUK | SPD |
| --------- | ------ | ------- | ------- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Human |  |  |  | 7 | 8 | 8 | 8 | 12 | 7 |  | 0 | 100 |
| Elf |  |  |  | 7 | 7 | 7 | 8 | 7 | 10 |  | 0 | 100 |
| Dwarf |  |  |  | 12 | 11 | 8 | 6 | 6 | 8 |  | 0 | 100 |
| Dog |  |  |  | 7 | 8 | 7 | 7 | 8 | 7 |  | 0 | 100 |
| Cat |  |  |  | 6 | 7 | 7 | 7 | 4 | 4 |  | 0 | 100 |
| Bear |  |  |  | 10 | 10 | 5 | 6 | 6 | 6 |  | 0 | 100 |
| Chicken |  |  |  | 8 | 6 | 7 | 7 | 4 | 4 |  | 0 | 100 |
| Pigeon |  |  |  |  |  |  |  |  |  |  |  |  |
| Ant |  |  |  |  |  |  |  |  |  |  |  |  |
| Cockroach |  |  |  |  |  |  |  |  |  |  |  |  |
| Spider |  |  |  |  |  |  |  |  |  |  |  |  |
| Scorpion |  |  |  |  |  |  |  |  |  |  |  |  |
