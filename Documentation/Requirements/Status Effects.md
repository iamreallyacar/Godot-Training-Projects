# Status Effects

- A status effect is a temporary or removable tag (see [[Requirements/Objects#Lifetime]])
- Any object can have status effects
- All status effects are listed in this catalog

## Catalog

- Humiliated (see [[Requirements/Humiliation]]); a removable tag; deferred with the Humiliation value
- Memory of Defeat (see [[Requirements/Humiliation#Memory of Defeat]])
- Breaking Through (see [[Requirements/Cultivation]])
- Breakthrough failure effects (see [[Requirements/Cultivation#Failure Penalties]])
- Starvation (see Starvation and Fatigue)
- Fatigue (see Starvation and Fatigue)
- Overweight (see Overweight)

## Starvation and Fatigue

- A character whose Hunger reaches 0 gets the Starvation status effect (see [[Requirements/Stats#Stat Catalog]])
- A character whose Sleep reaches 0 gets the Fatigue status effect
- Starvation and Fatigue apply to every character, NPCs included
- Starvation lowers STR, END, DEX, PER, LER, WIL, CHA and MAG by 50%
- Fatigue lowers STR, END, DEX, PER, LER, WIL, CHA and MAG by 50%
- Both are percentage modifiers and add with each other and with the Humiliation debuff (see [[Requirements/Arithmetic#Percentage Modifiers]])
- Neither Starvation nor Fatigue kills
- Starvation and Fatigue are removable tags
- Starvation is removed when the character's Hunger rises above 0
- Fatigue is removed when the character's Sleep rises above 0

## Overweight

- A character whose inventory weight is over its Max Carry Weight gets the Overweight status effect (see [[Requirements/Inventory]])
- Overweight is a removable tag
- Overweight is removed when the inventory weight is no longer over Max Carry Weight
- A character with Overweight takes damage each turn it takes
- [Provisional] Overweight Damage is `1 + (Inventory Weight - Max Carry Weight) × 10 / Max Carry Weight`
- [Provisional] Overweight does not kill: it never lowers HP below 1
