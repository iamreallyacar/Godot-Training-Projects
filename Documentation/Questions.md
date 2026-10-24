# Questions

Undecided design questions.
- **Immediate Review Questions** (the remaining High-Priority questions from the latest code review) are placed at the top for upcoming review.
- The remaining **Backlog Questions** (including all missing systems and lower-priority items flagged in the code review) are prioritized below into **Critical**, **High**, **Medium**, **Low**, and **Unnecessary / Answered**.
- Once answered, write the confirmed answer into the matching `Requirements/` file and remove or archive the question here.

---

# Immediate Review Questions (High-Priority Items)

These are the 16 open questions from the latest code review to be addressed next:

### Progression & Skills
1. **Associated Attributes for Non-Combat Skills (`SKL-2`):**
   - Every skill requires an associated attribute (`SKL-2`). What are the governing attributes for:
     - Magic skills: `Casting`, `Mystical Arts` (e.g. `Mys` or `Res`)?
     - Production skills: `Crafting`, `Carpentry`, `Stonework`, `Blacksmithing`, `Cooking`?
     - Collection skills: `Foraging`, `Chopping`, `Mining`, `Digging`?
2. **Starting Attribute Levels & Base Stats (`PRG-16`, `CHR-4`):**
   - Do attributes start at Level 1 by default?
   - Do starting attribute levels modify starting base stats, or are base stats solely derived from Species + Class (`CHR-4`), with attribute levels adding +1 stat (+10 HP) only when progressing in-game?
3. **Skill Level Benefits & Wielding Style Bonuses (`EQP-8`, `EQP-12`):**
   - What mechanical benefit do weapon or wielding skill levels provide (e.g. bonus damage, accuracy, unlockable abilities)?
   - `EQP-12` mentions "combat bonuses" for dual wielding, and `EQP-8` mentions two-handed style. What specific combat bonuses do these styles grant?
4. **Dual-Wield Attribute Exp Gain (`SKL-24`, `SKL-22`):**
   - Dual-wielding awards 10 raw exp to Main Hand, Off Hand, and Dual Wield skills simultaneously. Since all three feed `Atk` (`SKL-22`), a single attack yields 3 raw Atk exp (vs. 1 for 1H or 2 for 2H). Is this 3x attribute exp intentional?
5. **Death Penalty Stats & Stat Level Reduction (`DTH-9`, `DTH-10`):**
   - Which stats are eligible to decrease upon death ("stats that increase from food")?
   - When `DTH-10` says the penalty "permanently reduces that stat's level", does it reduce the attribute's level or the base stat directly?
6. **Day 90 Grace Period Scope (`DTH-6`, `DTH-7`):**
   - Is Day 90 measured by the global world calendar (`World.day >= 90`), or by each individual character's in-game survival days?

### Combat Rules
7. **Damage Formulas in Requirements:**
   - Physical attack damage is implemented in code as `max(1, Atk - Def)`. Should this be formally documented as a requirement under `Combat.md`?
   - How is magic / mystical art damage calculated (e.g. `Mys` vs `Res`)?
8. **Ranged Combat, Reach & Ammo:**
   - What is the max tile range for bow attacks?
   - Do bow attacks consume ammunition items (arrows), or are bow shots unlimited?
   - In `ACB-5` (Adaptive/Spellsword combat preference), what tile distance defines "close" vs. "far"?
   - Do spears have a reach of 2 tiles, or are they strictly adjacent-only (1 tile)?
9. **Hostile & Friendly AI Perception / Leash Radius:**
   - What is the detection/aggro range (tile radius) for Hostiles and Friendlies (`TEM-10`)?
   - Does a hostile pursue indefinitely, or does it stop/leash if the player flees past a certain distance?
10. **Combat Preferences UI & Defaults (`ACB-5`–`ACB-7`):**
    - Where does the player configure character and companion combat preferences (Character Sheet, HUD popup, or Settings)?
    - What are the default combat preferences for newly created characters and companions?

### World & Settlements
11. **Weekly Reset on Unclaimed Wild Maps (`WKC-2`, `BLD-2`):**
    - When an unclaimed wild map resets at the end of the week, are player-dropped items and player-built walls/structures completely deleted?
12. **Blocked Edge Entry Tiles (`WLM-7`):**
    - If the middle tile of an arrival edge is blocked by a solid obstacle (rock, tree, or character), should the game place the character on the closest walkable tile along that same edge?
13. **Starting Settlement Ownership in Multiplayer (`CLM-1`, `CLM-8`):**
    - In multiplayer, is the starting Home Settlement owned jointly by all players, or owned exclusively by the host?
    - When defeated, do all players wake up at the host's designated Home Settlement, or can each player bind to a different home settlement?
14. **Construction Permissions (`BLD-3`):**
    - How do construction permissions work in multiplayer: can all connected players build freely on player-owned land, or does the host configure permissions?

### Objects, Tools & Building Parts
15. **Walls and Doors Interaction (`BLP-1`, `BLP-2`):**
    - How does a player open and close a door (left-click adjacent door, walk directly into it, or middle-click context menu)?
    - Does "walls and doors block vision" mean they cast line-of-sight shadows in the fog of war?
16. **Tool Mechanics (`TLS-1`–`TLS-3`):**
    - How are axes, pickaxes, and shovels used (equipped in the main hand and clicked on an adjacent target, or used from inventory)?
    - What resources are yielded (e.g. Wood from trees, Stone from rocks), and does harvesting replace the tile with an empty/stump tile?

---

# Backlog Questions Sorted by Priority

## Critical Priority (Blocks Immediate Phases & Core Loops)

- **Building Construction Mechanics (`BLD-1`, `BLD-2` - Phase 5):** How does the player build structures: place a blueprint and builders do the work, or place it instantly using inventory materials? Are materials refunded when dismantled?
- **Resource Depletion & Regrowth (`TLS-1`, `TLS-2` - Phase 5):** When trees and rocks are chopped/mined, do they disappear, leave stumps/depleted tiles, and do they regenerate over time or only on weekly reset?
- **Object Interaction Commands (`MOV-1`, `MOV-13`):** How does a player initiate interactions with stationary objects (chests `STG-1`, crafting stations `PST-1`, settlement management board `SMB-1`) — adjacent left-click, right-click, or middle-click context menu?

---

## High Priority (Core Systems, Survival, Economy & AI)

- **Daily Calculations on Frozen Maps (`WRK-1`, `CLK-5`):** Since empty maps are frozen by `CLK-5`, how and when are daily resident outputs, exploration team gathering, and livestock production calculated (e.g. globally triggered at midnight 00:00 by the world clock)?
- **HP & SP Natural Regeneration:** Do HP and SP regenerate naturally per turn/tick, per clock hour, or strictly through sleep, food, and healing items?
- **Sleeping Mechanics (`SAV-9`):** How does sleeping function in-game (bed interaction, duration in hours, survival stat restoration, passing turns)?
- **Survival Penalties (`STA-11`–`STA-13`):** What happens when hunger or sleep reaches zero: gradual HP loss, stat penalties, or fainting?
- **Stamina Drain & Recovery (`STA-11`):** What specific actions consume stamina (walking, fighting, harvesting, crafting), and how does it recover?
- **Food & Attribute Association (`PRG-3`, `ITM-1`):** How are food items tied to attributes (e.g. one specific attribute per food item)? What prevents infinite eating (hunger cap, digestion cooldown)?
- **Trait Points Spending (`PRG-5`–`PRG-8`):** What can trait points buy: permanent passive perks, stat boosts, or skill masteries?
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
- **Settlement Jobs Passive Output (`ROL-17`, `ROL-18`):** How much resource output does each resident job produce per day (Farming, Lumber, Mining, Fishing)?
- **Exploration Teams Gathering & Risk (`ROL-9`–`ROL-16`):** How does the player direct exploration teams on the world map, what do they gather per biome, and do they face danger or combat?
- **Dungeon Progression & Reset (`DNG-1`, `DNG-2`):** How many floors do dungeons have, do they contain unique bosses/chests, and do they reset on the weekly cycle?
- **Karma Effects (`KRM-1`):** What actions raise or lower Karma (e.g. stealing, attacking neutrals, completing quests), and what does Karma influence (shop prices, NPC reactions)?
- **Settlement Factions & Territory (`SAT-1`, `CLM-4`):** Can players conquer other settlements, and can NPC factions ever attack player-owned settlements?
- **Settlement Fertility (`SAT-2`):** How does current/max fertility change (farming crops, applying fertilizer, weather)?
- **Multi-floor Building Ladders (`LAD-2`):** How many vertical floors can a building have, and how does the player switch viewing layers?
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

- *Should Mys, Res and Spd have Potential too?*
  - **Answered:** Confirmed in `Characters.md` (`PRG-4`, `STA-10`): Every individual stat and skill tracks its own Potential, starting/defaulting to 100.
- *What is the physical damage formula?*
  - **Answered:** Implemented in `combat.gd`: `max(1, Atk - Def)`. (Moved to Immediate Review Questions to formalize in `Combat.md`).
- *Does raw or final exp feed character level exp (`PRG-2`)?*
  - **Answered:** Settled in code and `PRG-2`. Character exp is awarded 1:1 based on final Potential-adjusted skill exp.
- *Does a shield gain exp on misses (`SKL-27`, `SKL-28`)?*
  - **Answered:** Settled in `combat.gd`. Only attacks that land grant shield exp; misses grant 0 exp.
- *Is the world clock global or per-map (`CLK-5`)?*
  - **Answered:** Settled in `Turn Rules.md` (`TR-5`, `TR-24`). All loaded maps share one unified global clock and turn order.
- *Do maps persist within a week?*
  - **Answered:** Settled in `World.md` (`WLM-23`, `WKC-2`). Generated maps persist and reset completely on Sunday 00:00.
- *Does danger scale with player level or reputation?*
  - **Answered:** Settled in `World.md` (`MAP-12`, `MAP-13`, `MAP-16`). Danger scales with player reputation, not character level.
- *Can players attack each other in multiplayer?*
  - **Answered:** Settled in `Characters.md` (`TEM-11`). Players cannot attack each other; duels are strictly fought with Adventurer NPCs (`DUL-4`).
- *With only left-click, how do context interactions work?*
  - **Answered:** Settled in `Controls.md` (`MOV-1`, `MOV-14`). Controls support Left, Right, and Middle click (context menu), plus mouse hover tooltips (`MOV-13`).
- *Can players interrupt auto-combat at any time?*
  - **Answered:** Settled in `Turn Rules.md` (`TR-21`) and `Combat.md` (`ACB-3`, `ACB-4`). Clicking a new destination or enemy replaces the current action on the next turn.
- *Can party members and residents switch roles?*
  - **Answered:** Confirmed by design rules in `NPC AI.md`. Residents can be reassigned between jobs and active party, or demoted to livestock.
- *How are relationships tracked in multiplayer?*
  - **Answered:** Settled in `Multiplayer.md` (`JON-17`). Relationships, inventory, and stats belong to the character, not the network connection.
- *Do dead companions return home immediately upon player defeat?*
  - **Answered:** Settled in `Combat.md` (`DTH-5`, `DTH-14`). Living companions teleport home; dead companions must wait 7 days to respawn (`DTH-11` / `NPT-2`).
- *How do challenge duels initiate and conclude?*
  - **Answered:** Settled in `Relationships.md` (`DUL-4`–`DUL-8`). Left-click Adventurer to talk and challenge, opponent is temporary hostile on duel map, and reverts to friendly without affinity changes.
- *What happens to master NPCs during enslavement?*
  - **Answered:** Settled in `Relationships.md` (`COM-5`–`COM-19`) and `NPC AI.md` (`RCT-4`–`RCT-7`). Master forces party slot until Tier 5 Submission makes them a resident; freedom can be bought for 1,000,000 Moni.
