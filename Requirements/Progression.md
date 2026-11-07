# Progression

## Terminology

- An attribute is a stat with its own level, exp and Potential (see [[Requirements/Stats#Attributes]])
- STR, END, DEX, PER, LER, WIL, CHA and MAG can be levelled by skills and food
- SPD, LUK, Max HP, Max SP, Max Stamina, Max Carry Weight and the elements cannot be levelled by skills or food (see [[Requirements/Stats#Stat Catalog]])
- Raw exp is exp before Potential is applied

## Potential

- Each attribute has its own Potential
- Each skill has its own Potential
- Potential starts at 100
- Every attribute's base Potential starts at 100, whatever the species or class
- Potential is raised by cultivation (see [[Requirements/Cultivation#Tiers]])
- Potential cannot drop below 10
- Potential is a base part plus a temporary part
- The temporary part drops every time the stat or skill levels up
- The temporary part can be replenished
- [Provisional] The temporary part starts at 0 and is never above 0
- [Provisional] A level-up lowers the temporary part by `max(1, Potential / 10)`, using the Potential before the level-up
- [Provisional] Each time a character sleeps, every temporary part below 0 rises by `max(1, -Temporary Part / 2)`

## Skill Exp

- Performing an action gives raw skill exp
- Skill exp is `Raw Skill Exp × (max(Potential, 10) / (100 + 25 × Skill Level))`
- A skill levels up at 1,000 skill exp
- A skill level-up deducts 1,000 skill exp
- Excess skill exp carries over
- Each skill level-up gives the character 10 character exp
- There is no skill level cap

## Attribute Exp

- Each skill trains one attribute (see [[Requirements/Skills#Skill Catalog]])
- Raw attribute exp from a skill equals the skill exp gained
- Eating food gives raw attribute exp to the food's related attribute (see [[Requirements/Items]])
- Attribute exp is `Raw Attribute Exp × (max(Potential, 10) / (100 + 25 × Attribute Level))`
- An attribute levels up at 1,000 attribute exp
- An attribute level-up deducts 1,000 attribute exp
- Excess attribute exp carries over
- An attribute level-up raises the attribute by 1
- How attributes scale stats is in [[Requirements/Stats#Attributes]]
- There is no attribute level cap

## Character Exp

- A character levels up when it reaches the character exp for its next level
- Character exp for the next level is `50 + 30 × Character Level`
- A level-up deducts that character exp
- Excess character exp carries over
- A character level-up gives +1 trait point and nothing else
- There is no character level cap

## Starting Levels

- Each species tag adds its starting attribute and skill levels (see [[Requirements/Species]])
- Each class tag then adds its modifiers (see [[Requirements/Class]])
