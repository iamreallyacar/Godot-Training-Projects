# Progression

Progression happens in several ways across cultivation, skills, attributes and character levels:

skill use → skill exp (`SKL-1`) + level exp (`PRG-2`). Raw skill exp feeds raw attribute exp (`PRG-7`). Attribute level-up raises base stat (`PRG-11`). Food (`PRG-3`) and cultivation (`TIR-2`) feed into attributes too. Potential applies to both skill exp gains (`SKL-19`) and attribute exp gains (`PRG-10`). Attribute potential is primarily gained by eating food (`PRG-3`); skill potential defaults to 100.

- Gaining enough character exp levels up the character
- Each point of skill exp gained also grants 1 character level exp
- Eating food grants exp to the food's related attribute (see `ITM-1`)
- Each stat and skill has its own individual Potential value, starting and defaulting to 100
- Attributes require 1,000 attribute exp to level up
- When an attribute levels up, 1,000 attribute exp is deducted and excess exp carries over
- Gaining raw skill exp grants 10% of that raw amount distributed to the skill's associated attributes according to their defined percentage weights
- Character exp required to reach the next character level is `500 + 300 × Character Level`
- When a character reaches the required character exp, they level up, the required exp is deducted, and excess exp carries over
- Gain in attribute exp equals raw attribute exp multiplied by potential divided by 100 plus 25 times current attribute level: `Raw Attribute Exp × (Potential / (100 + 25 × Attribute Level))`
- Levelling up an attribute increases the character's base stat by 1, except Max HP which increases by 10
- Starting attribute and skill levels are determined by the character's species and class

## PC Progression

## NPC Progression
