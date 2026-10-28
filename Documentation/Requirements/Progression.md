# Terminology

- An attribute is a stat that can be levelled by skills and food
- The attributes are HP, SP, Stamina, Atk, Def, Mys, Res and Cha
- Acc, Eva, Spd, Luk and the elements cannot be levelled by skills or food (see [[Requirements/Stats]])
- Raw exp is exp before Potential is applied

# Potential

- Each attribute has its own Potential
- Each skill has its own Potential
- Potential starts at 100
- Potential is raised by cultivation (see [[Requirements/Cultivation#Tiers]])
- Potential cannot drop below 10
- Potential is a base part plus a temporary part
- The temporary part drops every time the stat or skill levels up
- The temporary part can be replenished

# Skill Exp

- Performing an action gives raw skill exp
- Skill exp is `Raw Skill Exp × (max(Potential, 10) / (100 + 25 × Skill Level))`
- A skill levels up at 1,000 skill exp
- A skill level-up deducts 1,000 skill exp
- Excess skill exp carries over
- Each skill level-up gives the character 10 character exp
- There is no skill level cap

# Attribute Exp

- Each skill has attributes linked to it
- Each linked attribute has a percentage
- Raw attribute exp from a skill is `Skill Exp × (Percentage / 100)`
- Eating food gives raw attribute exp to the food's related attribute (see [[Requirements/Items]])
- Attribute exp is `Raw Attribute Exp × (max(Potential, 10) / (100 + 25 × Attribute Level))`
- An attribute levels up at 1,000 attribute exp
- An attribute level-up deducts 1,000 attribute exp
- Excess attribute exp carries over
- An attribute level-up raises the character's base stat by 1
- A Max HP level-up raises the character's base Max HP by 10
- There is no attribute level cap

# Character Exp

- A character levels up when it reaches the character exp for its next level
- Character exp for the next level is `50 + 30 × Character Level`
- A level-up deducts that character exp
- Excess character exp carries over
- A character level-up gives +1 trait point and nothing else
- There is no character level cap

# Starting Levels

- Starting attribute levels are decided by the character's species and class
- Starting skill levels are decided by the character's species and class
