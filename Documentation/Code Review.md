# Code Review

Audit findings comparing requirements marked `[Implemented]` in `Documentation/Requirements/` against the project codebase (`godot-final-project/`).

## High

- **`WKC-2` Wild/random maps do not regenerate enemies or items on reset** — Resolved: split into `WKC-2` (terrain reset on weekly cycle, [Implemented]), `WKC-4` (enemy regeneration on weekly reset, [High]), and `WKC-5` (item regeneration on weekly reset, [Medium]).
- **`GRD-6` Ground item stack limits are not enforced when merging dropped items** — Resolved: `World.drop_items_at` enforces `item.max_stack` when merging onto existing matching ground stacks and spawns excess items into new stacks.

## Medium

- **`TEM-7` Character overhead names do not exist in world** — Resolved: split into `TEM-7` (UI labels colored by team, [Implemented]) and `TEM-13` (overhead names in world, [Medium]).
- **`SPC-2` Species resources do not define survival stats** — Resolved: split into `SPC-2` (species base combat stats, [Implemented]) and `SPC-7` (species base survival stats, [Medium]).
- **`GSC-10` & `GSC-12` Inventory slot selection model is obsolete / superseded by cursor-held item model** — Resolved: `GSC-10` updated to link to cursor pickup (`GSC-20`), and `GSC-12` updated to drop items from cursor-held stack.
- **`WMS-2` Faction settlements are not displayed on world map** — Resolved: split into `WMS-2` (displays world map tiles, [Implemented]) and `WMS-4` (displays settlements on world map, [Medium]).
- **`WMS-3` Pause menu Settings button is non-functional** — Resolved: split into `WMS-3` (pause menu save and load options, [Implemented]) and `WMS-5` (pause menu settings access, [Medium]).
- **`GSC-6` Item tooltips do not include item descriptions** — Resolved: split into `GSC-6` (tooltip name, type, and stats, [Implemented]) and `GSC-25` (tooltip item description, [Medium]).
- **`GSC-7` Message log does not display dialogue or world announcements** — Resolved: split into `GSC-7` (combat events, [Implemented]), `GSC-26` (dialogue, [Medium]), and `GSC-27` (world announcements, [Medium]).

## Low

- **`HOS-2` Hostile NPC wandering is a fixed 1-tile oscillation** — `scripts/characters/controllers/npc_controller.gd:20`. `HOS-2` states: *"A hostile character with no enemies in range maintains autonomous wandering movement"*. In `NPCController.choose_action()`, wandering simply alternates one step left and one step right between two adjacent tiles (`moving_left = not moving_left`). There is no autonomous roaming across the map or randomized movement.
- **`EQP-9` Dual wield style mechanic is not implemented** — `scripts/characters/character.gd:104`. `EQP-9` states: *"Dual wield style applies when a melee weapon is equipped in each hand"*. Dual-wielding weapons in both hands is supported and additively combines stat modifiers, but the dedicated "Dual wield style" system (referenced in `SKL-14`) does not exist in the code because skill proficiencies and combat styles have not yet been implemented.
- **`TTL-1` Save file creation on New Game is deferred to first save** — `scripts/ui/title_screen.gd:56` and `scripts/game/session.gd:87`. `TTL-1` states: *"Selecting New Game creates a new dedicated save file with the next available index"*. `TitleScreen._start_new_game()` determines and assigns the next save file name (`SaveManager.current_save_file`), but the actual file is not written to disk until the player saves manually or triggers an autosave via map transition.

---

# Audit For Consistency and Accuracy

I skipped most `[Implemented]` items and focused on those not yet built. Items are grouped by how much they block.

## 1. Foundational gaps (block many requirements)

- **Attribute vs stat vs skill terminology.** `PRG-2`, `PRG-3`, `SKL-2`, `STA-10`, `DTH-9` and `TIR-2` use "attribute", "stat", "primary stat" and "common attribute" interchangeably.
    - Is an attribute the same thing as a stat?
    - What is a "primary stat" versus a "common attribute"?
    - How does attribute level turn into stat value? This is not defined anywhere, and `CHR-4` only covers the starting stats.
    - Which attribute governs each skill (`SKL-2`)?
- **All experience numbers.** Nothing defines exp per skill use, the character level threshold curve (`PRG-1`), exp per food (`PRG-3`), exp from an attribute level-up to the character (`PRG-2`), or the attribute-level thresholds. `CHR-5` is High, but its "formulas" don't exist yet.
- **Damage formula.** `STA-3`/`STA-4` say Atk raises and Def reduces damage, but there is no formula, minimum damage, weapon base damage, or turn cost per attack. Ranged range, line of sight (`BLP-1`) and whether bows use ammo are also undefined.
- **Magic content.** There are no spells or mystical arts, no SP costs, ranges or targeting, no source of Max SP (`STA-2`), and no way to learn them. `GSC-3` also puts "abilities" on the hotbar without saying what they are.
- **Elements.** `STA-14` doesn't say how elemental damage works, which attacks have an element, or what the numbers are.
- **Factions.** `SAT-1`, `TRM-2`, `WLM-12` and `MQS-7` reference factions and "faction standings", but no faction requirements exist.
- **Multiplayer ownership of settlements and homes.** `CLM-1` says "one starting settlement owned by _the_ player", but sessions have up to 4 players.
    - Is there one shared settlement or one per player?
    - Is the Home Settlement (`CLM-8`, `DTH-1`, `HOM-3`) per character or per save?
    - Who may build or assign residents (`BLD-3`)?
    - Where does a newly created client character spawn?
- **Survival stats consequences.** `STA-11` to `STA-13` don't say decay rates, what happens at 0, what restores sleep (beds?), or which actions cost stamina. It's also unclear whether they apply to NPCs, and `WRK-5` implies food comes from somewhere undefined.

## 2. Contradictions and conflicts

- **Party size.** `CHR-7` and the inline note say a hard cap of 8 total. `ROL-1`/`ROL-2` allow more than 8 with a speed penalty.
- **"Exactly one active role"** (Roles intro) conflicts with `ROL-6`, where a party member keeps their resident slot.
- **Resident jobs.** `ROL-19` has no Crafting job, yet `PQU-2` assigns residents to production stations. Fishing is a job, but there is no fishing skill (`SKL-10`). The effect of the Training job and the "passive bonus" (`ROL-18`) are undefined.
- **Duels vs friendly fire.** `TEM-11` forbids attacking Friendly NPCs, but `DUL-*` are duels against friendly NPCs.
- **Memory of Defeat.**
    - `MOD-1` only applies to unique named NPCs, but `DUL-3` applies it to any duel opponent.
    - `MOD-2`/`MOD-3` define effects at 5 stacks, but `MOD-4` enslaves immediately at 5, so those effects never apply.
    - There is no decay, and no reset after buying freedom (`COM-6`).
- **Breakthrough timing.** `BRK-6` says 100 "turns" equals one clock hour, but `CLK-2` says a Speed 200 character gets 200 turns per hour, and `TIR-3` raises Speed. It is unclear whether the 100 is clock turns or the character's own turns. "Uninterruptible" (`BRK-6`) also sits oddly with "interrupted" (`BRK-8`).
- **SP at breakthrough.** `MAG-5` says it consumes SP, while `BRK-3` says SP must meet a threshold. It is unclear whether SP is spent, checked, or both.
- **Potential formula.** `PRG-4` is `level_up_exp * potential / 100`. If that's the exp _required_, higher Potential slows leveling, which contradicts `STA-10` and `TIR-2`. It probably should scale exp _gained_.
- **Quest classification.** `SQS-1` says side quests exist independently of the main narrative, but `SQS-2` lists Story Quests (main narrative) as a side quest class. Story quests have no requirements of their own.
- **Taiko in multiplayer.** `TKO-4` lets the world advance in real time while one player plays. The character's vulnerability during that time is not covered.

## 3. Undefined values or behaviors by area

**Teams and AI**

- "Detection range" (`TEM-10`) and "in range" (`HOS-1`/`HOS-2`) have no definition.
- It is unclear whether hostiles chase, whether they use ranged or magic attacks, and how Neutral NPCs behave.
- `TEM-2` only states Hostile's enemies. Is Player to Hostile symmetric?
- Neutral and Neutral tile sharing is not covered.
- `TEM-12` doesn't say if the Hostile change is permanent, or whether it spreads to a faction or witnesses.
- `TEM-9` is garbled: "subordinate and master NPCs (pets, slaves, master)".
- Combat preferences (`ACB-5` to `ACB-7`) don't say whether they are per party member or global, or where they are configured. "At distance" and "out of range" need a numeric definition, and there is no fallback when the preferred mode is unavailable.

**Death and humiliation**

- "Day 90" is ambiguous: per world or per character, and how it applies to late-joining clients.
- `DTH-8` doesn't say how much the increment is.
- `DTH-9` doesn't define "common attribute".
- `DTH-11` doesn't say where companions respawn.
- Dying inside quest instances and duels isn't covered.
- Humiliation, Karma and Affinity have no effects at any level. `KRM-1` and `AFF-*` have no gain sources, and the recruitment threshold (`RCT-2`) is unspecified.
- It is unclear whether NPCs have a Humiliation meter (`PER-1` says humiliation is "inflicted").

**Recruitment and slavery**

- The Submission and Devotion meters (`RCT-4`) are never defined.
- It isn't stated how recruitment is performed, or what the benefit of recruiting is. The Ideas note covers this, but it is not a requirement.
- Pets have no acquisition mechanism (`COM-1`).
- `COM-5` and `COM-6` don't say what an enslaved player can do, how confiscation happens, or how the ransom is set.

**Cultivation**

- Feng Shui rating, location SP and elemental density have no definition or values. It is not stated where location values come from or whether they are visible.
- Tier thresholds, Potential and Speed increments, and the "several" attributes and "multiple days" in `BRK-10`/`BRK-11` are unspecified.
- `MAN-5` stat distributions are undefined.
- It is unclear whether the manual is consumed if requirements fail at initiation.
- It is unclear whether Foundation is the final tier.
- "Reaches" the cultivator (`BRK-8`) needs a definition: adjacent, or ranged attack?

**Economy and items**

- Quality tiers (`SKL-6`) and the recipe list are undefined. `SKL-9` doesn't say if unlocked recipes are per player or global in multiplayer.
- There is no merchant requirement (prices, stock, buy/sell), although `LAD-1`, `COM-3`, `CUR-2` depend on one.
- `SQS-9` currencies are unnamed, and Casino Chip spending (`ARC-3`) is undefined.
- Tools: required equipped or just carried, the click mechanic, and the resource node definitions are missing.
- Farming, crops and fertility use (`SAT-2`), livestock acquisition and feeding (`ROL-21`), and building costs and materials have no requirements.
- Wielding styles (`EQP-8` to `EQP-10`) have no stated effects. `SPC-3`/`EQP-3` mean no accessory slots exist. Non-humanoid layouts and weapon use are unspecified.

**Exploration and world**

- Exploration teams: how they are dispatched, destination, yield formula, risk or death, and travel time (`ROL-9`) versus the weekly return (`ROL-16`).
- `CLK-5` (unoccupied maps frozen) versus daily abstract work (`WRK-1`, `WRK-2`, `PQU-3`): what triggers the daily calculation when no player is on that map?
- Fog of war: vision radius, and whether it hides enemies (`MAP-9`/`MAP-10`).
- Danger rating scale and effect on enemy level, and whether claimed maps spawn enemies. `CLM-3` doesn't say if existing enemies must be cleared or what happens to claimed terrain. Expansion from 50 to 100 tiles (`MAP-8`) has no mechanism or cost.
- Ocean and mountain biomes versus fully walkable tiles (`WLM-9`): can maps be swum, and how does fishing work?
- Dungeons (`DNG-*`) have no entry, structure or rewards defined.
- The calendar defines months, but not months per year, month names or seasons (`GSC-11`).

**Quests**

- Item Delivery has no details. The quest board object isn't in `Objects.md`. Countdown length, Karma and Affinity deduction amounts, the difficulty scale, the exit mechanism and failure on death are all undefined.

**Minigames, offspring and character creation**

- Plumber scoring, the Chips conversion, the end condition and the Taiko score thresholds are undefined.
- Offspring: "consenting" has no rule, egg hatching and growth are missing, and the offspring's class and stats are undefined.
- Character creation: what gender and age category do (`CRC-2`/`CRC-3`)? Age categories and mating need an explicit adults-only rule. That should be confirmed as a requirement before the mating system is built.
- Traits: no list, no spend/unlock rules, and no costs (`PRG-5` to `PRG-8`, `TRT-*`). "Starting trait points corresponding to level" (`PRG-7`) is ambiguous. Personality traits aren't classified as Stat or Effect Traits, and the status effect list is needed for `BRK-10`.

## 4. Housekeeping (AGENTS.md violations and dangling references)

- **Inline author notes** in `CHR-6` ("weird, necessary?"), `CHR-7` and Characters' NPC Growth ("don't link ideas") still need resolving. `CHR-6` duplicates `SHW-3`, and the `[[Ideas]]` link should be removed. `CHR-7` is also missing a closing parenthesis.
- **Duplicates** that should be written once and linked by ID:
    - `ITM-1` / `PRG-3`
    - `CHR-7` / `ROL-1` / `ROL-3`
    - `DTH-11` / `NPT-2`
    - `NPT-3` / `WKC-1`
    - `WLM-5` / `WLM-24` / `WLM-25`
    - `HOM-2` / `ROL-6` / `SAT-3`
    - `PQU-3` / `WRK-1`
- **Dangling references.** `TR-15` (`WLM-3`) points to Turn Rules.md, which wasn't included. `DTH-12` links to a Healer in "NPC Types", but that section defines no Healer.
- **Compound requirements** to split: `SKL-12`, `BRK-1`, `TIR-2`/`TIR-3` and `TEM-12` each bundle more than one behavior.
- **Priority tags.** Nothing is tagged Critical, which may be intentional. Several `Low` items, such as the Memory of Defeat and humiliation chain, are deeply coupled to `Medium` ones.

If useful, I can turn this into a prioritized `Questions.md` in your format, with the foundational items (section 1) first so you can answer them before any of the dependent work starts.