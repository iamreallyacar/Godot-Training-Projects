# Code Review

I reviewed everything with unimplemented work in mind, starting with the High items, since those are likely next. I did not have Turn Rules.md, Architecture.md or the code, so some gaps may already be settled there. Where a requirement cites something I can't see, I flag it.

## 1. Contradictions and inconsistencies (resolve before any work)

- **Right-click vs. "left mouse only":** `ACB-2` uses right-click to choose a target, but `MOV-1` says only the left button is used. Both are Implemented. Which one wins?
	- Left mouse click on hostile target triggers attack once
	- Right mouse click on hostile target triggers auto attack
- **Duels vs. `TEM-11`:** Duels are fought against Friendly NPCs (`Relationships.md`, Challenge Duels), but `TEM-11` says Players and Friendlies cannot attack each other. Does a duel override this, and how is it initiated?
	- Left clicking players and friendlies does not attack them
	- Right clicking players and friendlies does not auto attack them
	- Duels can be fought with certain NPC who are classified as adventurers, left click to talk, then select challenge to a duel option
- **Progression intro vs. `SKL-19`:** The intro says Potential is "not applied to skill exp gains", but `SKL-19` applies Potential to skill exp. `PRG-14` applies it to attribute exp. Which is intended?
	- Each attribute and skills have their own potential that apply to each
- **Potential scope:** `STA-10` says Potential is per stat, `PRG-4` says it defaults to 100 "for all characters", and `PRG-14` uses a single value. Is it one value per character or one per stat?
	- 
- **Party size:** `CHR-7` says up to 8 NPCs, but `ROL-1`/`ROL-2` allow more than 8 with a speed penalty. Is 8 a hard cap?
- **"One role" vs. residents in the party:** Roles says an NPC gets one role, but `ROL-6` lets a resident also be a party member while keeping the resident slot.
- **Party members and population:** `HOM-2` says all party members count toward Home Settlement population, while `ROL-6` only mentions residents. Does a world-recruited party member consume population? Can you recruit when population is full?
- **Production vs. resident jobs:** `PQU-2` assigns residents to production stations, but the resident jobs in `ROL-19` have no crafting job.
- **Duplicated respawn rules:** `NPT-2` and `DTH-11` both state the 7-day respawn, which breaks the "write once, link by id" rule.
- **Duplicated party placement:** `WLM-5` and `WLM-25` both cover placing the party on map transitions.
- **Autosave on map change:** `SAV-8` says the host changing maps triggers an autosave, while `SAV-10` says "map changes never trigger an autosave". Presumably `SAV-10` means client map changes, but it should say so.
- **Humiliation on winning:** `PER-1` and `PER-2` modify humiliation "when winning", but no requirement says winning gives humiliation (`HUM-3` covers only losing).
- **Party on defeat:** `DTH-5` returns party members home with a defeated player. Are they also considered dead for `DTH-11`?
- **Neutral enemies:** `TEM-3` says Neutrals are nobody's enemy. `SKL-18` grants exp only for hitting an "enemy". Does hitting a Neutral grant exp? How can the player attack one at all, given `ACB-2`/`ACB-3` say "enemy"?
- **Missing id:** `WLM-3` cites `TR-15`, which isn't in these files. I assume it's in Turn Rules.md.

## 2. High-priority items that can't be implemented yet

**Progression and skills**

- **Attributes vs. stats:** Attributes are never enumerated. `SKL-22`/`SKL-23` suggest attributes are Atk and Def, but can HP, Spd, Acc or Eva be attributes? `PRG-15` adds +1 to the base stat, which is meaningless for Max HP. Which stats level this way?
- **Associated attributes:** Skills outside `SKL-22`/`SKL-23` (Casting, Mystical Arts, production, collection) have no associated attribute, but `SKL-2` says each skill has one.
- **Starting levels:** `PRG-16` gives no values. Do attributes start at level 0 or 1? Does a starting attribute level also add to base stats, or would that double-count with `CHR-4`?
- **What skill levels do:** Nothing says what a skill level does (damage, accuracy, or nothing). `EQP-12` and Combat.md mention wielding-style "bonuses", but none are specified.
- **Wielding-style exp:** `SKL-3` says a melee hit trains the weapon skill and the wielding style, but `SKL-18` grants exp only to the weapon skill. Does Two-handed get 10, or does `SKL-25` mean the weapon skill gets 20? Does one-handed with a shield train Shield on attacks?
- **Raw vs. final exp:** Does `PRG-2` (1 level exp per skill exp) use raw or Potential-adjusted exp?
- **Shield exp on misses:** `SKL-27` says "hit by an enemy attack", while `SKL-28` says misses grant 0. Does a shield train when the enemy misses?
- **Dual-wield attribute exp:** Dual wield produces three skill exp grants (main, off hand, Dual wield). Each gives 10% attribute exp, so Atk gets 3 instead of 1. Is that intended?
- **Death penalty stats:** `DTH-9` picks from "stats that increase from food", which isn't defined (see `PRG-3`/`ITM-1`). What are they, and what does "level" of a stat mean?
- **Day 90 and multiplayer:** Is "day 90" `DTH-6`/`DTH-7` measured from world start or per character? This matters for characters who join later.

**Combat**

- **Damage formula:** Atk, Def and weapon stats have no damage calculation. No formula exists for Atk vs. Def, for weapon damage values, or for Mys and Res. Is it in code only?
- **Hit chance scale:** `HIT-1` says "Acc minus Eva" clamped to 0–100, but no base values or scale are given.
- **Ranged rules:** Bow range, line of sight, ammo, and "close" vs. "far" for `ACB-5` are all undefined, as are spear reach and unarmed attacks.
- **Hostile and Friendly AI:**
    - `HOS-1` and `HOS-2` say "in range" without defining the range. Does a hostile chase, and does it have an aggro or leash radius?
    - `HOS-2` says it "steps between adjacent tiles", which doesn't say whether the step is random.
    - `TEM-10` doesn't say how far a Friendly perceives enemies.
- **Combat preferences:** `ACB-5` to `ACB-7` have no stated defaults, and nothing says where the player sets them. `ACB-7` doesn't say when "chase" applies (target flees vs. target out of reach).

**World, maps and weeks**

- **Danger rating:** `MAP-3` doesn't say the scale, how it maps to enemy level, or how tile ratings are assigned.
- **Map generation:** Nothing says how biome maps are generated, which enemies and items spawn, or whether a visited map persists within a week.
- **`WKC-4`/`WKC-5`:** Both say maps regenerate enemies and items on reset, which `WKC-2` already says ("reset completely"). What do they add?
- **Weekly reset and edge cases:** Does reset happen when the day ticks over or when the map is next entered? What happens to dropped items and structures on non-claimed maps?
- **Global clock vs. per-map:** `CLK-5` says only maps with players advance time, while `SHW-2` allows players on different maps. Is the clock global or per map? How are weekly and daily events triggered when players are on different maps?
- **Edge entry:** `WLM-7` doesn't say where along the edge the character is placed, or what happens if the tile is occupied.

**Settlement**

- **Starting settlement ownership:** `CLM-1`/`HOM-1` say "one fixed starting settlement owned by the player". In multiplayer, who owns it? Does each player have a Home Settlement (`CLM-8`)?
- **Unclaimed building:** `BLD-1` allows building anywhere, but `BLD-2` doesn't say what counts as a "permanent" facility vs. a temporary one.
- **`BLD-3`:** "Construction permissions" aren't defined, and nothing says who has them in multiplayer.

**Objects**

- **Building parts and tools:** Nothing says how walls and doors are placed, removed or opened. `BLP-1` mentions blocking vision, but there is no vision or line-of-sight system.
- **Tool use:** `TLS-1` to `TLS-3` don't say what chopping or mining does (resource yield, tile changes, tool tiers).

## 3. Missing systems that Medium and High items assume

- **Interaction:** There is no general interaction command (doors, chests, boards, stations, NPC dialogue), and `MOV-1` limits input to left-click. This blocks many items.
- **Regeneration and survival:** HP and SP regeneration, hunger and sleep effects at 0, and what stamina is spent on are all missing. `SAV-9` mentions sleeping, but no sleeping mechanic exists.
- **Items:** There are no item definitions (food, weapons, armour values), loot drops or quality scale (`SKL-6`), and `SKL-7` has no recipe or unlock rules.
- **Economy:** There is nothing on how Moni is earned or spent, which merchants exist, or what other currencies exist (`SQS-9`).
- **Cultivation:**
    - Tier thresholds, cultivation exp amounts, and the Spd and Potential gains for `TIR-2`/`TIR-3` are all unspecified.
    - "Feng Shui" and location SP/element (`BRK-2` to `BRK-4`) are not defined anywhere. "Passive cultivation" (`MAG-4`) has no requirement.
    - It isn't stated whether "100 turns" (`BRK-6`) is per character turn or per clock turn, nor what counts as a "hit" in `BRK-8`.
- **Magic:** There is no spell or mystical art list, and nothing about learning them, costs, range, areas, or who trains them.
- **Factions:** `SAT-1` and `WLM-12` mention factions, but they are never defined.
- **Housing and population:** `CLM-5` and `SAT-3` mention housing and max population, but nothing says how they work. Resident output amounts (`ROL-17`), passive bonuses (`ROL-18`), Fishing and Training jobs, and farming/fertility are all unspecified.
- **Exploration teams:** `ROL-9` to `ROL-16` don't say how teams are directed on the world map, how long travel takes, what they gather per biome, or whether teams face risk.
- **Daily jobs vs. a frozen map:** `WRK-1` and `WRK-2` say work happens while the player is away, but `CLK-5` freezes empty maps. Which clock triggers the daily calculation? `WRK-5` doesn't say where NPCs get food or what happens if there is none.
- **Quests:** Item Delivery has no rules. Time limits (`SQS-10`) don't say the unit or how they run while time is frozen. Karma and Affinity penalty amounts are missing. `SQS-12` assumes a quest giver, but a board has none.
- **Affinity:** Nothing says how Affinity rises or falls, or what the recruitment threshold is.
- **UI:** The hotbar holds "abilities", which don't exist yet. Settings options are unlisted, and name rules for character creation are missing.

## 4. Lower priority, but worth settling

- **Terminology:** "turn", "tick", "step" and "clock turn" are used interchangeably across World.md. "Stat" and "attribute" are mixed, as are "party member" and "companion", and "enemy" and "hostile".
- **Save naming:** `SAV-2` says "next free number". Is that the lowest unused number or highest plus one?
- **Save contents:** `SDT-3` doesn't list fog of war, quest state, generated maps, relationships or week state. Should it?
- **Healers and merchants:** `DTH-12` refers to NPC Types, but no healer or merchant type exists there. What does healing cost?
- **Arcade:** Plumber's score, end condition and recovery after a knock-off, the Casino Chip exchange, and Taiko scoring are undefined.
- **Humiliation, Karma and Memory of Defeat:** Their effects beyond Memory of Defeat are undefined. Also unspecified: the "slightly" in `DTH-8`, whether the `DTH-9` penalty is uniform, whether stacks decay, how a duel starts, and what being an enslaved player does.
- **Offspring:** Initiation conditions, what the egg becomes, the target score and time to hatch are all unspecified.

Since AGENTS.md says to ask and not assume, the section 1 contradictions are the first thing I'd settle with you, followed by the section 2 damage formula, attribute list and hostile AI. These block most of the Medium work behind them.