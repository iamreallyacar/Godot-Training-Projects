# Species

- A species is a tag (see [[Requirements/Objects]])
- Species tags are an exclusive group: an object has at most one species tag (see [[Requirements/Objects#Tags]])
- A species tag gives base stats, starting skills, starting traits and equipment slot counts
- The species' starting attribute levels, starting skill levels and flat values of the derived maxima add to the class's values (see [[Requirements/Class]])
- Gaining a species tag during play is an error; no mechanic changes an object's species
- Whether a species can be picked in character creation is set in its content entry
- A species belongs to a species group
- Species groups are Humanoid, Animal, Bird, Insect, Arachnid and Cephalopod
- The species decides the appearance options

## Equipment Slots

- Equipment slots belong to the Body tag; the species tag gives the slot counts
- Equipment slots are hands, ranged, head, body, legs and feet
- Hand slots are all identical
- Hand slots are numbered Hand 1, Hand 2 and so on
- A species group has any number of hand slots
- This table is content, to be moved to content data

| Members | Hands | Ranged | Head | Body | Legs | Feet |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: |
| Human, Elf, Dwarf | 2 | 1 | 1 | 1 | 1 | 1 |
| Dog, Cat, Bear | 2 | 1 | 1 | 1 | 0 | 1 |
| Chicken, Pigeon | 2 | 1 | 1 | 0 | 0 | 1 |
| Ant, Cockroach | 2 | 1 | 0 | 0 | 0 | 0 |
| Spider, Scorpion | 6 | 1 | 0 | 0 | 0 | 0 |
| Octopus | 8 | 1 | 1 | 0 | 0 | 0 |

## Base Stats

This table is being filled in. It is content, to be moved to content data.

- Every empty cell in this table: [?]

- The STR, END, DEX, PER, LER, WIL, CHA, MAG, SPD and LUK values are the species' starting attribute levels
- There is no default starting attribute level; every species states its own
- Each species gives the flat values of the derived maxima (Max HP, Max Stamina, Max Carry Weight); the table has no columns for them yet (see [[Requirements/Stats#Attributes]])
- [Provisional] Human has a Max HP flat value of 10, CHA 0 and MAG 0
- [Provisional] Troll is the placeholder enemy that can kill a player, about as likely to win as to lose against a new character: Max HP flat value 0, STR 3, END 1, DEX 8, PER 6, LER 1, WIL 24, CHA 0, MAG 0, LUK 0, SPD 100
- [Provisional] Slime is the placeholder enemy: Max HP flat value 0, STR 2, END 1, DEX 3, PER 6, LER 1, WIL 2, CHA 0, MAG 0, LUK 0, SPD 100

| Species | MAX SP | MAX HGR | MAX SLP | STR | END | DEX | PER | LER | WIL | CHA | MAG | LUK | SPD |
| --------- | ------ | ------- | ------- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Human |  |  |  | 7 | 8 | 8 | 8 | 12 | 7 |  |  | 0 | 100 |
| Elf |  |  |  | 7 | 7 | 7 | 8 | 7 | 10 |  |  | 0 | 100 |
| Dwarf |  |  |  | 12 | 11 | 8 | 6 | 6 | 8 |  |  | 0 | 100 |
| Dog |  |  |  | 7 | 8 | 7 | 7 | 8 | 7 |  |  | 0 | 100 |
| Cat |  |  |  | 6 | 7 | 7 | 7 | 4 | 4 |  |  | 0 | 100 |
| Bear |  |  |  | 10 | 10 | 5 | 6 | 6 | 6 |  |  | 0 | 100 |
| Chicken |  |  |  | 8 | 6 | 7 | 7 | 4 | 4 |  |  | 0 | 100 |
| Pigeon |  |  |  |  |  |  |  |  |  |  |  |  |  |
| Ant |  |  |  |  |  |  |  |  |  |  |  |  |  |
| Cockroach |  |  |  |  |  |  |  |  |  |  |  |  |  |
| Spider |  |  |  |  |  |  |  |  |  |  |  |  |  |
| Scorpion |  |  |  |  |  |  |  |  |  |  |  |  |  |
