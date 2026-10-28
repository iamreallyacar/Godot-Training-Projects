# Questions

Undecided design questions.
- **Immediate Review Questions** (the remaining High-Priority questions from the latest code review) are placed at the top for upcoming review.
- The remaining **Backlog Questions** (including all missing systems and lower-priority items flagged in the code review) are prioritized below into **Critical**, **High**, **Medium**, **Low**, and **Unnecessary / Answered**.
- Once answered, write the confirmed answer into the matching `Requirements/` file and remove or archive the question here.

---

# Immediate Review Questions (High-Priority Items)

These are the 9 open questions from the latest code review to be addressed next:

### Progression & Skills
1. **Starting Attribute Levels & Base Stats (`PRG-12`, `CHR-4`):**
   - Do attributes start at Level 1 by default?
   - Do starting attribute levels modify starting base stats, or are base stats solely derived from Species + Class (`CHR-4`), with attribute levels adding +1 stat (+10 HP) only when progressing in-game?
2. **Skill Level Benefits & Wielding Style Bonuses (`EQP-8`, `EQP-12`):**
   - What mechanical benefit do weapon or wielding skill levels provide (e.g. bonus damage, accuracy, unlockable abilities)?
   - `EQP-12` mentions "combat bonuses" for dual wielding, and `EQP-8` mentions two-handed style. What specific combat bonuses do these styles grant?
3. **Dual-Wield Attribute Exp Gain (`SKL-24`, `SKL-22`):**
   - Dual-wielding awards 10 raw exp to Main Hand, Off Hand, and Dual Wield skills simultaneously. Since all three feed `Atk` (`SKL-22`), a single attack yields 3 raw Atk exp (vs. 1 for 1H or 2 for 2H). Is this 3x attribute exp intentional?
4. **Death Penalty Stats & Stat Level Reduction (`DTH-9`, `DTH-10`):**
   - Which stats are eligible to decrease upon death ("stats that increase from food")?
   - When `DTH-10` says the penalty "permanently reduces that stat's level", does it reduce the attribute's level or the base stat directly?
5. **Day 90 Grace Period Scope (`DTH-6`, `DTH-7`):**
   - Is Day 90 measured by the global world calendar (`World.day >= 90`), or by each individual character's in-game survival days?

### Combat Rules
6. **Damage Formulas in Requirements:**
   - Physical attack damage is implemented in code as `max(1, Atk - Def)`. Should this be formally documented as a requirement under `Combat.md`?
   - How is magic / mystical art damage calculated (e.g. `Mys` vs `Res`)?
7. **Ranged Combat, Reach & Ammo:**
   - What is the max tile range for bow attacks?
   - Do bow attacks consume ammunition items (arrows), or are bow shots unlimited?
   - In `ACB-5` (Adaptive/Spellsword combat preference), what tile distance defines "close" vs. "far"?
   - Do spears have a reach of 2 tiles, or are they strictly adjacent-only (1 tile)?
8. **Hostile & Friendly AI Perception / Leash Radius:**
   - What is the detection/aggro range (tile radius) for Hostiles and Friendlies (`TEM-10`)?
   - Does a hostile pursue indefinitely, or does it stop/leash if the player flees past a certain distance?
9. **Combat Preferences UI & Defaults (`ACB-5`–`ACB-7`):**
   - Where does the player configure character and companion combat preferences (Character Sheet, HUD popup, or Settings)?
   - What are the default combat preferences for newly created characters and companions?

---

# Backlog Questions Sorted by Priority

## Critical Priority (Blocks Immediate Phases & Core Loops)

*(None — all critical priority questions resolved)*

---

---

## High Priority (Core Systems, Survival, Economy & AI)

### World and Time (from the World.md decomposition)
- How is a dungeon's depth counted (fixed layer count, random, Danger rising per layer)?
- What size are the hand-designed NPC settlements?
- What time of day does a new world start at?
- Are there named months or a year count on the calendar?
- Do roads also connect dungeons or player settlements, or only NPC settlements?
- What does the minimap show, now that the world map has no fog?
- Are world map markers per player or shared by all players?
- How should the 0.2s action animation pace scale with differing Speeds?
### Settlements (from the Settlement.md decomposition)
- What maximum population does a settlement have, and what raises it?
- Where does the starting player settlement sit on the world map, and is it also the NPC "starting town"?
- Where can a Relocation Deed move a settlement (any wild tile)? What happens to the old tile?
- Can Land Deeds claim dungeons, or only wild maps?
- How much does a Healer charge per companion level?

### Teams (groups)
- Does a relation between two players' groups caused by PvP reset when the attacker leaves the map, like other attack relations?
- Does an attacked Neutral NPC reset to Neutral when the attacker leaves the map? (Teams.md assumes yes)
- What control attacks a Friendly character (middle-click menu)?
- Which NPC kinds belong to Default Friendly, Default Neutral and Default Hostile?
- Do Neutral NPCs in a player settlement turn hostile to an evil player? (Teams.md assumes no)

### Relationships split (Affinity and Karma, Humiliation, Companions)
- Every NPC needs a category: which types of NPC exist besides unique NPCs (Adventurers, fixed-role NPCs, random wild NPCs, named monsters, pets, slaves, masters), and which properties (persistence, respawn, recruitability) define each?
- What is the name of the NPCs generated at world creation that cannot be permanently killed (Adventurers are in this group)? A unique NPC is the same in every playthrough. Do fixed-role NPCs such as merchants belong to a third group, since dead ones are replaced weekly?
- How much do the Karma penalties for breaking things, picking things up and failing quests cost?
- Middle-clicking a friendly NPC to attack and turn them hostile has no requirements yet
- How is item value calculated (used for gifts and master confiscation)?
- How much Affinity does a gift give?
- How much do the trade price penalties of Disliked and Distrustful NPCs cost?
- What percentage of eggs are fertilized, and how long does a fertilized egg take to hatch?
- Can Memory of Defeat stacks be removed (by winning a duel, by time, by payment)?
- What happens if a player cannot pay the Moni a master confiscates each day?
- How much does a Healer charge per companion level?

- Is a random Danger offset of -5 to +5 uniform over whole numbers?

- **Daily Calculations on Frozen Maps (`WRK-1`, `CLK-5`):** Since empty maps are frozen by `CLK-5`, how and when are daily resident outputs, exploration team gathering, and livestock production calculated (e.g. globally triggered at midnight 00:00 by the world clock)?
- **HP & SP Natural Regeneration:** Do HP and SP regenerate naturally per turn/tick, per clock hour, or strictly through sleep, food, and healing items?
- **Sleeping Mechanics (`SAV-9`):** How does sleeping function in-game (bed interaction, duration in hours, survival stat restoration, passing turns)?
- **Survival Penalties (`STA-11`–`STA-13`):** What happens when hunger or sleep reaches zero: gradual HP loss, stat penalties, or fainting?
- **Stamina Drain & Recovery (`STA-11`):** What specific actions consume stamina (walking, fighting, harvesting, crafting), and how does it recover?
- **Food & Attribute Association (`PRG-3`, `ITM-1`):** How are food items tied to attributes (e.g. one specific attribute per food item)? What prevents infinite eating (hunger cap, digestion cooldown)?
- **Trait Points Spending (`TRT-3`–`TRT-6`):** What can trait points buy: permanent passive perks, stat boosts, or skill masteries?
- **Magic & Technique System:** How do spells and mystical arts differ from physical attacks? Where are they learned, what are their SP costs, and who can cast them?
- **Multiplayer Sleep Synchronization:** How does sleeping work in multiplayer when players are on different maps: does time fast-forward only when everyone sleeps, or can individuals sleep independently?
- **Settlement Max Population (`SAT-3`):** What determines Max Population in a settlement (number of constructed beds, houses, or food capacity)?
- **Affinity Progression:** What actions increase or decrease NPC Affinity (gifting items, dialogue, completing quests, fighting alongside them)? Does Affinity decay over time?
- **Save State Completeness (`SDT-3`):** Should `SDT-3` explicitly enumerate saving fog of war, active quest states, relationships/affinity, and weekly reset timers?

---

## Medium Priority (Secondary Systems, Progression Balance & Economy)

- **Equipment Stats & Affixes:** What do equipment pieces provide beyond base Atk/Def (e.g. bonus traits, stat modifiers, durability)? Do monsters drop loot tables?
- **Currency & Economy Sources:** Where does Moni come from besides selling items: daily settlement taxes, dungeon chests, bounties? What merchant types exist in NPC settlements?
- **Town Healers & Revivals (`DTH-12`):** What does a town healer charge to instantly revive dead party members, and where are healers found in NPC settlements?
- **Quest Time Limits & Delivery Rules (`SQS-10`, `SQS-12`):** What units are quest time limits measured in (hours, days), and how are item delivery quests turned in when accepted from a bulletin board with no physical quest giver?
- **Cultivation Tiers & Bonuses (`TIR-1`–`TIR-3`):** How many cultivation tiers exist, what are their breakthrough conditions, and what bonuses do higher tiers grant beyond Potential?
- **Feng Shui & Location SP (`BRK-2`–`BRK-4`):** Is Feng Shui a property of a tile, a room, or an entire settlement? How do players raise room Feng Shui?
- **Cultivation Manuals Acquisition & Usage:** Where are cultivation manuals acquired (dungeon chests, shops, quest rewards), and can companions/residents also read manuals?
- **Production Recipes & Quality:** How are crafting recipes unlocked (skill level, blueprints, experimentation), and how is item quality decided?
- **Settlement Jobs Passive Output (`ROL-16`, `ROL-17`):** How much resource output does each resident job produce per day (Farming, Lumber, Mining, Fishing)?
- **Exploration Teams Gathering & Risk (`ROL-8`–`ROL-15`):** How does the player direct exploration teams on the world map, what do they gather per biome, and do they face danger or combat?
- **Dungeon Progression & Reset (`DNG-1`, `DNG-2`):** How many floors do dungeons have, do they contain unique bosses/chests, and do they reset on the weekly cycle?
- **Karma Effects (`KRM-1`):** What actions raise or lower Karma (e.g. stealing, attacking neutrals, completing quests), and what does Karma influence (shop prices, NPC reactions)?
- **Settlement Factions & Territory (`SAT-1`, `CLM-4`):** Can players conquer other settlements, and can NPC factions ever attack player-owned settlements?
- **Settlement Fertility (`SAT-2`):** How does current/max fertility change (farming crops, applying fertilizer, weather)?
- **Memory of Defeat Removal (`MOD-1`):** Can Memory of Defeat stacks ever decay or be removed (revenge victory, time, special items)?

---

## Low Priority (Flavor, Polish, Minigames & Edge Cases)

- **Humiliation Death Scaling Curve (`DTH-8`):** What is the exact formula for the "slight" increase in humiliation per death after day 90?
- **Arcade & Minigame Details:** What are the exact scoring rules and song counts for the Taiko Drum minigame? Is gambling/blackjack included?
- **Character Appearance Customization:** Does equipped armor change character sprites or portrait artwork? Where are portraits displayed?
- **Species Flavor & Non-Humanoid Mechanics:** Do animal/bird/insect species have distinct abilities (flight, venom, diet) or purely stat differences?
- **Dialogue System Presentation:** Is NPC dialogue presented as branching dialogue trees, popup speech bubbles, or simple text prompts?
- **Personality Flavor:** What other personalities exist beyond Humble and Brat, and do they alter idle chatter or daily job output?
- **Calendar & Weather Flavor:** Do seasons exist, and do weather events (rain, storms) affect crop growth or visibility?
- **Offspring Growth:** How long does an offspring egg take to hatch, and can grown offspring become full settlement residents or party members?
- **Hotbar Keyboard Shortcuts:** Can hotbar slots be triggered via keys `1`–`0` in addition to mouse clicks?
- **Language & Accessibility Options:** Are colorblind options or text-scaling settings planned?
- **Save File Naming Sequential Logic (`SAV-2`):** Does "next free number" mean lowest unused number or highest number plus one?
- **Terminology Alignment Audit:** Standardizing "turn/tick", "companion/party member", and "enemy/hostile" throughout older documentation text.

---

## Unnecessary / Answered (Settled by Requirements, Turn Rules, or Code)

- *Associated Attributes for Skills (`SKL-2`, `PRG-7`):*
  - **Answered:** Confirmed in `Characters.md` (`SKL-2`, `PRG-7`, `STA-17`): Each skill distributes its 10% raw exp across 1 to 5 associated attributes using defined percentage weights. Trainable via skills and food: HP, SP, STA, Atk, Def, Mys, Res, Cha. Exclusive (cannot be leveled via skills or food): Luk, Spd, Acc, Eva, Elements.
- *Should Mys, Res and Spd have Potential too?*
  - **Answered:** Confirmed in `Characters.md` (`PRG-4`, `STA-10`): Every individual stat and skill tracks its own Potential, starting/defaulting to 100.
- *What is the physical damage formula?*
  - **Answered:** Implemented in `combat.gd`: `max(1, Atk - Def)`. (Moved to Immediate Review Questions to formalize in `Combat.md`).
- *Does raw or final exp feed character level exp (`PRG-2`)?*
  - **Answered:** Settled in code and `PRG-2`. Character exp is awarded 1:1 based on final Potential-adjusted skill exp.
- *Does a shield gain exp on misses (`SKL-27`, `SKL-28`)?*
  - **Answered:** Settled in `combat.gd`. Only attacks that land grant shield exp; misses grant 0 exp.
- *Is the world clock global or per-map (`CLK-5`)?*
  - **Answered:** Settled in `Requirements/Turn Rules.md` (`TR-5`, `TR-24`). All loaded maps share one unified global clock and turn order.
- *Do maps persist within a week?*
  - **Answered:** Settled in `World.md` (`WLM-23`, `WKC-2`). Generated maps persist and reset completely on Sunday 00:00.
- *Does danger scale with player level or reputation?*
  - **Answered:** Settled in `World.md` (`MAP-12`, `MAP-13`, `MAP-16`). Danger scales with player reputation, not character level.
- *Can players attack each other in multiplayer?*
  - **Answered:** Settled in `Characters.md` (`TEM-11`). Players cannot attack each other; duels are strictly fought with Adventurer NPCs (`DUL-4`).
- *With only left-click, how do context interactions work?*
  - **Answered:** Settled in `Controls.md` (`MOV-1`, `MOV-14`). Controls support Left, Right, and Middle click (context menu), plus mouse hover tooltips (`MOV-13`).
- *Can players interrupt auto-combat at any time?*
  - **Answered:** Settled in `Requirements/Turn Rules.md` (`TR-21`) and `Combat.md` (`ACB-3`, `ACB-4`). Clicking a new destination or enemy replaces the current action on the next turn.
- *Can party members and residents switch roles?*
  - **Answered:** Confirmed by design rules in `NPC AI.md`. Residents can be reassigned between jobs and active party, or demoted to livestock.
- *How are relationships tracked in multiplayer?*
  - **Answered:** Settled in `Multiplayer.md` (`JON-17`). Relationships, inventory, and stats belong to the character, not the network connection.
- *Do dead companions return home immediately upon player defeat?*
  - **Answered:** Settled in `Combat.md` (`DTH-5`, `DTH-14`). Living companions teleport home; dead companions must wait 7 days to respawn (`DTH-11` / `NPT-2`).
- *How do challenge duels initiate and conclude?*
  - **Answered:** Settled in `Relationships.md` (`DUL-4`–`DUL-8`). Left-click Adventurer to talk and challenge, opponent is temporary hostile on duel map, and reverts to friendly without affinity changes.
- *What happens to master NPCs during enslavement?*
  - **Answered:** Settled in `Relationships.md` (`COM-10`–`COM-16`) and `NPC AI.md` (`RCT-4`–`RCT-6`). Master forces party slot until reaching Devoted (+4) Affinity makes them a resident; freedom can be bought for 1,000,000 Moni.


## NPC AI and Settlement Jobs
- *What is "settlement storage" now that chests are individual?*
  - **Open:** Crafting, work output and the Settlement Management Board refer to settlement storage. Assumed to be all shared chests.
- *What range does a chest priority slider have, and what breaks a tie between equal priorities?*
- *Which default group do Unique NPCs, Persistent generated NPCs and monsters (ordinary, named, boss) start in?*
- *What does each resident job produce, and how much? (deferred)*
- *How much pasture does one livestock consume per day?*
- *NPC Humiliation: assumed an NPC loser of a challenge duel gains 20 Humiliation, and every character's Humiliation drops by 1 weekly. Do NPCs get Memory of Defeat? Can NPCs be treated by a Therapist?*
- *Do pets and slaves that are bought (not duelled) skip the duel requirement? Assumed yes.*
- *Does the duel requirement apply to persistent generated NPCs, bosses and monsters the same way?*
- *Does Memory of Defeat 5 stacks apply against any NPC, including monsters?*

## Characters, Progression and Hit Rules
- *Hit Rules: what do `curve(a, 50, 25)` and `rnd(n)` do exactly? What are the default Acc and Eva?*
- *Progression: the old rule gave 10% of raw skill exp to attributes and 1 character exp per skill exp. Now attribute exp is `Skill Exp × Percentage / 100` and 10 character exp per skill level-up. Is the 10% factor gone? Does it use skill exp (after skill Potential), as written?*
- *How much attribute exp does food give?*
- *Cultivation tiers: is the Potential bonus (+25, +50...) cumulative or per-tier absolute?*
- *Code (`progression.gd`) still uses 500 + 300 × level, 1 character exp per skill exp and 10% attribute exp.*
- *Status Effects: what is each effect's duration, stacking and penalty (Starvation, Fatigue, breakthrough failure)?*
- *Is there a party list in the UI?*
- *Trait fruits: can a character eat one without enough trait points? Assumed no.*
- *Characters: does an NPC use its tool belt?*

