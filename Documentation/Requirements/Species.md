# Species

- Species group determines starting equipment slots
- Species determines starting skills, stats, appearance options, and traits

| ID    | Requirements                                                                             | Priority |
| ----- | ---------------------------------------------------------------------------------------- | -------- |
| SPC-1 | Species groups: Humanoid (Human, Elf, Dwarf), Animal, Bird, Insect, and Arachnid         | Medium   |
| SPC-2 | Species sets base combat stats                                                           | Medium   |
| SPC-3 | Species sets base survival stats (stamina, hunger, sleep)                                | Medium   |
| SPC-4 | Species groups sets equipment slots: main hand, off hand, ranged, head, body, legs, feet | Medium   |
| SPC-5 | Species sets starting skills                                                             | Medium   |
| SPC-6 | Species decide appearance options                                                        | Medium   |
| SPC-7 | Species sets starting traits                                                             | Medium   |

| Species Group | Baseline Species  | Base Stat Profile             | Status |
| :------------ | :---------------- | :---------------------------- | :----- |
| **Humanoid**  | Human, Elf, Dwarf | Balanced all-round attributes | Medium |
| **Animal**    | Dog, Cat, Bear    | High Spd, high Atk, low Mys   | Medium |
| **Bird**      | Chicken, Pigeon   | High Eva, high Spd, low Def   | Medium |
| **Insect**    | Ant, Cockroach    | High Def, low HP              | Medium |
| **Arachnid**  | Spider, Scorpion  | High Acc, poison affinity     | Medium |

| Species Group | Members           | Hand | Ranged | Head | Body | Legs | Feet | Status |
| ------------- | ----------------- | ---- | ------ | ---- | ---- | ---- | ---- | ------ |
| Humanoid      | Human, Elf, Dwarf | 2    | 1      | 1    | 1    | 1    | 1    | Medium |
| Animal        | Dog, Cat, Bear    | 2    | 1      | 1    | 1    | 0    | 1    | Medium |
| Bird          | Chicken, Pigeon   | 2    | 1      | 1    | 0    | 0    | 1    | Medium |
| Insect        | Ant, Cockroach    | 2    | 1      | 0    | 0    | 0    | 0    | Medium |
| Arachnid      | Spider, Scorpion  | 6    | 1      | 0    | 0    | 0    | 0    | Medium |
| Octopus       | Octopus           | 8    | 1      | 1    | 0    | 0    | 0    | Medium |

| Species   | MAX HP     | MAX SP     | MAX STA | MAX HGR | MAX SLP | ATK     | DEF     | CHA     | MYS     | RES     | ACC | EVA | LUK | SPD |
| --------- | ---------- | ---------- | ------- | ------- | ------- | ------- | ------- | ------- | ------- | ------- | --- | --- | --- | --- |
| Human     | 100(80+20) | 100(80+20) | 100     | 100     | 100     | (80+20) | (80+20) | (80+20) | (80+20) | (80+20) |     |     |     | 100 |
| Elf       | 80(80+20)  | 120(100)   |         |         |         |         |         |         |         |         |     |     |     | 100 |
| Dwarf     | 120(100)   | 80(80+20)  |         |         |         |         |         |         |         |         |     |     |     | 100 |
| Dog       | 40         |            |         |         |         |         |         |         |         |         |     |     |     |     |
| Cat       | 40         |            |         |         |         |         |         |         |         |         |     |     |     |     |
| Bear      | 200        |            |         |         |         |         |         |         |         |         |     |     |     |     |
| Chicken   | 20         |            |         |         |         |         |         |         |         |         |     |     |     |     |
| Pigeon    | 20         |            |         |         |         |         |         |         |         |         |     |     |     |     |
| Ant       | 1          | 1          | 100     | 100     | 100     | 1       | 1       | 1       | 1       | 1       | 1   | 1   | 1   | 10  |
| Cockroach | 500        |            |         |         |         |         |         |         |         |         |     |     |     |     |
| Spider    | 50         |            |         |         |         |         |         |         |         |         |     |     |     |     |
| Scorpion  | 150        |            |         |         |         |         |         |         |         |         |     |     |     |     |

