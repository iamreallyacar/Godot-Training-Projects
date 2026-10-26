# Elin Map Dimensions & World Navigation System Breakdown

Reference notes decompiled from Elin source code (`MapBounds.cs`, `Chara.cs`, `Map.cs`, `MapGenRegion.cs`, `MapGenDungen.cs`, `AM_Region.cs`, `Zone.cs`, `Room.cs`, `EloMap.cs`, `Weather.cs`) located in `/home/amia/Dissect/elin/src/Elin/`.

For related systems, see:
- [Turn & Time Progression Breakdown](file:///home/amia/Godot-Training-Projects/Dissect/elin/Elin-Research/Turn%20&%20Time.md) — The accumulator model, speed ratios, and autopause engine.
- [Attributes, Derived Stats & Skills Breakdown](file:///home/amia/Godot-Training-Projects/Dissect/elin/Elin-Research/Skills%20&%20Attributes.md) — Travel skill (240), Fast Journey (407), and weather resistance (408).

---

## 1. Local Map Sizing & Architectural Constraints

All local maps in Elin are 2D tile-grid matrices with vertical elevation layers, bounded by `MapBounds` inside `EClass._map`.

| Map Type | Typical Grid Dimensions | Usable Area | Generation / Structural Details |
| :--- | :---: | :---: | :--- |
| **Player Base (Starting)** | **$31 \times 31$ tiles** | $\sim 961\text{ tiles}$ | Initial usable perimeter (e.g. Meadow starting base), centered on the local map matrix. |
| **Player Base (Max Expanded)** | **$98 \times 98$ tiles** | $\sim 9{,}604\text{ tiles}$ | Expanded in increments via Home Ledger / Maid. Capped at $\text{Size} - 2$ (`MapBounds.Expand`). |
| **Nefia (Procedural Dungeons)**| **$40 \times 40$ to $60 \times 60$** | $\sim 1{,}600\text{–}3{,}600$ | Generated dynamically via `DunGen` (`MapGenDungen.cs`). Boss arenas are $\sim 25\times 25$ to $35\times 35$. |
| **Random Wilderness Encounters**| **$50 \times 50$ to $60 \times 60$** | $\sim 2{,}500\text{–}3{,}600$ | Generated on demand when entering unmapped overworld wilderness tiles (plains, forest, snow). |
| **Small / Medium Towns** | **$50 \times 50$ to $65 \times 65$** | $\sim 2{,}500\text{–}4{,}225$ | Fixed handcrafted layouts (e.g., Vernis, Port Kapul, Derphy). |
| **Large Cities (Palmia, Lumiest)**| **$75 \times 75$ to $90 \times 90$** | $\sim 5{,}625\text{–}8{,}100$ | Large urban centers housing royal palaces, government plazas, and multiple commercial districts. |

> [!NOTE]
> **Enclosed Room Size Ceiling**:
> Rooms recognized by the engine for resident assignments, warmth, and interior amenities cannot exceed **$2{,}000$ enclosed tiles** in area. Exceeding this boundary breaks room recognition unless partitioned by walls and doors.

---

## 2. World Map (Overworld) Dimensions

- **World Map Matrix (`EloMap`):** Fixed grid of approximately **$184 \times 184$ tiles** ($\sim 33{,}856$ total global overworld tiles).
- **Geographic Scope:** Encompasses the entire continent of North Tyris, fixed storyline landmarks, faction cities, player base plots, and dynamic procedural dungeons (Nefia) that periodically spawn, expire, and regenerate.

---

## 3. World Map Movement & Time Progression

When traveling across the overworld (`currentZone.IsRegion`), movement is governed by `Chara.cs:3010-3080`:

```csharp
// Chara.cs:3018
int num2 = 30; // Base transit factor
if (!EClass.pc.HasElement(408)) // Weather immunity check
{
    switch (EClass.world.weather.CurrentCondition)
    {
    case Weather.Condition.Rain:       num2 += 5; break;
    case Weather.Condition.RainHeavy:  num2 += 10; num *= 1.5f; break;
    case Weather.Condition.Snow:       num2 += 10; break;
    case Weather.Condition.SnowHeavy:  num2 += 15; num *= 1.5f; break;
    }
}
if (newPoint.matFloor.id == 48) // Deep Snow / Tundra
{
    num2 += 20;
    num *= 1.8f;
}

// Travel Skill (240) and Fast Journey (407) mitigation
num2 = num2 * 100 / (100 + EClass.sqrt(EvalueMax(240, -20) * 10) + EvalueMax(407, -5) * 5);

// Advance world clock: num2 * 6 minutes
EClass.world.date.AdvanceMin(num2 * 6);

// Tick party conditions: num2 * 4 condition ticks
for (int i = 0; i < num2 * 4; i++)
{
    EClass.pc.party.members.ForeachReverse((Chara m) => { if (!m.isDead) m.TickConditions(); });
}
```

---

### World Map Transit Time & Turn Formulas

$$\text{Transit Factor } (\text{num}_2) = \left\lfloor \frac{(\text{Base } [30] + \text{WeatherPenalty} + \text{TerrainPenalty}) \times 100}{100 + \lfloor\sqrt{\text{TravelSkill}(240) \times 10}\rfloor + \text{FastJourney}(407) \times 5} \right\rfloor$$

$$\text{In-Game Minutes Elapsed} = \text{num}_2 \times 6$$
$$\text{Party Condition Ticks} = \text{num}_2 \times 4$$

### Baseline Transit Metrics (Clear Weather, Plains, No Skills)

| Metric | Calculation | In-Game Value |
| :--- | :--- | :---: |
| **Base Transit Factor ($\text{num}_2$)** | Default baseline | **$30$** |
| **In-Game Time per Tile** | $30 \times 6\text{ minutes}$ | **$180\text{ minutes}$ ($3.0\text{ hours}$)** |
| **Condition Ticks per Tile** | $30 \times 4\text{ ticks}$ | **$120\text{ condition ticks}$** |
| **Equivalent Tactical Turns (at 100 Speed)**| $\sim 96\text{ turns/hour} \times 3\text{ hours}$ | **$\sim 288\text{ turns}$** |

> [!WARNING]
> **Rapid Hunger & Torch Burnout**:
> Stepping onto a single world map tile instantly runs **120 condition ticks** (`m.TickConditions()`). This explains why food spoils rapidly, torches burn out quickly, and hunger depletes precipitously during long-distance overworld treks.

---

## 4. Travel Modifiers & Terrain Penalties Table

| Environmental Factor | Condition / Property | $\text{num}_2$ Penalty | Additional Travel Minutes | Mitigation Method |
| :--- | :--- | :---: | :---: | :--- |
| **Rain** | `Weather.Condition.Rain` | **$+5$** | $+30\text{ minutes}$ | Weather Immunity trait (Element `408`). |
| **Heavy Rain** | `Weather.Condition.RainHeavy` | **$+10$** | $+60\text{ minutes}$ ($\times 1.5$ pace) | Weather Immunity trait (Element `408`). |
| **Snow** | `Weather.Condition.Snow` | **$+10$** | $+60\text{ minutes}$ | Weather Immunity trait (Element `408`). |
| **Heavy Snow (Blizzard)** | `Weather.Condition.SnowHeavy` | **$+15$** | $+90\text{ minutes}$ ($\times 1.5$ pace) | Weather Immunity trait (Element `408`). |
| **Deep Snow / Tundra** | `matFloor.id == 48` | **$+20$** | $+120\text{ minutes}$ ($\times 1.8$ pace) | Travel skill (240) and Fast Journey (407). |
| **Severe Encumbrance** | Burden Phase 3 / 4 | — | Multiplies animation pace $\times 1.5$ to $\times 2.0$ | Lighten inventory below weight limit. |

---

## 5. Overworld Travel Speed Reduction Table

Travel time can be compressed from $180\text{ minutes}$ down to under $35\text{ minutes}$ per tile through Travel skill and Fast Journey enchantments:

| Travel Skill (240) | Fast Journey (407) | Divisor Term ($100 + \dots$) | Transit Factor ($\text{num}_2$) | Minutes Elapsed per Tile | Speed Boost vs Baseline |
| :---: | :---: | :---: | :---: | :---: | :---: |
| **0** | **0** | $100$ | $30$ | **$180\text{ min}$ ($3.0\text{ hrs}$)** | $1.0\times$ (Baseline) |
| **10** | **0** | $110$ | $27$ | **$162\text{ min}$ ($2.7\text{ hrs}$)** | $1.11\times$ |
| **25** | **0** | $115$ | $26$ | **$156\text{ min}$ ($2.6\text{ hrs}$)** | $1.15\times$ |
| **50** | **0** | $122$ | $24$ | **$144\text{ min}$ ($2.4\text{ hrs}$)** | $1.25\times$ |
| **100** | **0** | $131$ | $22$ | **$132\text{ min}$ ($2.2\text{ hrs}$)** | $1.36\times$ |
| **0** | **5** | $125$ | $24$ | **$144\text{ min}$ ($2.4\text{ hrs}$)** | $1.25\times$ |
| **0** | **15** | $175$ | $17$ | **$102\text{ min}$ ($1.7\text{ hrs}$)** | $1.76\times$ |
| **50** | **15** | $197$ | $15$ | **$90\text{ min}$ ($1.5\text{ hrs}$)** | $2.00\times$ |
| **100** | **30** | $281$ | **$10$** | **$60\text{ min}$ ($1.0\text{ hr}$)** | **$3.00\times$** |
| **150** | **50** | $388$ | **$7$** | **$42\text{ min}$ ($0.7\text{ hrs}$)** | **$4.28\times$** |
| **200** | **70** | $494$ | **$6$** | **$36\text{ min}$ ($0.6\text{ hrs}$)** | **$5.00\times$** |

### Factors with Zero Effect on Overworld Transit Time
The following statistics apply strictly to local tactical maps and have **zero effect** on world map transit time:
- The character's tactical **Speed stat (79)**.
- **Riding Skill (226)** and mount speed.
- Mount weight, saddle tier, or combat haste spells.

---

## 6. Overworld Safety Abort Mechanism

In `Chara.cs:3060`, Elin implements an automated safety valve:
- If player HP drops below $20\%$ (`hp < MaxHP / 5`) and continues falling during transit ticks:
  - The movement sequence is immediately canceled (`regionAbortMove`).
  - Action goal resets to `NoGoal`, stopping further time advancement and saving the player from dying of starvation or bleeding on the world map.
