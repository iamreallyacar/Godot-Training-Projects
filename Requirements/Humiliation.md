# Humiliation

- Deferred: the Humiliation value and its subsections (Humiliation Debuff, Personality, Therapy) are not in the first version (see [[README#First-Version Scope]]); Challenge Duels and Memory of Defeat are in the first version
- The Humiliation tag holds an object's Humiliation; every character has it (see [[Requirements/Characters]])
- Humiliation ranges from 0 to 100
- Humiliation starts at 0
- Humiliation drops by 1 at the start of each week (see [[Requirements/Time#Weekly Cycle]])
- Losing a challenge duel adds 20 Humiliation
- Dying adds Humiliation (see [[Requirements/Death#Death Penalties]])

## Humiliation Debuff

- Humiliation lowers STR, END, DEX, PER, LER, WIL, CHA and MAG by a percentage
- The percentage is half of the Humiliation value
- Humiliation 0 gives no penalty
- Humiliation 20 lowers STR, END, DEX, PER, LER, WIL, CHA and MAG by 10%
- Humiliation 100 lowers STR, END, DEX, PER, LER, WIL, CHA and MAG by 50%
- The debuff lasts until the Humiliation is lowered or cured
- The debuff lowers the attribute levels only temporarily
- The debuff is a percentage modifier, so it adds with other percentage modifiers such as Starvation and Fatigue (see [[Requirements/Arithmetic#Percentage Modifiers]] and [[Requirements/Status Effects#Starvation and Fatigue]])
- Every formula uses the lowered attribute level, including the formulas that derive Max HP, Max SP and Max Stamina

## Personality

- Humble and Brat are trait tags (see [[Requirements/Traits]])
- A Humble character takes 50% less Humiliation
- A Brat character takes 50% more Humiliation

## Therapy

- The Therapist class requires the Dialogue tag and adds the Humiliation Treatment option to it (see [[Requirements/Class]])
- A Therapist treats only player characters
- Talking to a Therapist opens its dialogue; which click does this is decided by click resolution (see [[Requirements/Objects#Click Resolution]])
- The Humiliation Treatment option is disabled when Humiliation is 0
- Selecting the option rolls the cost immediately
- The cost is `Humiliation × a random whole number from 100 to 500` Moni
- Every whole number from 100 to 500 is equally likely
- If the player has enough Moni in their inventory, the cost is deducted and Humiliation is set to 0
- If the player does not have enough Moni, nothing is deducted and Humiliation is set to 100

## Challenge Duels

- Challenge duels can be fought against any NPC
- Only objects with the Character tag offer a challenge
- Talking to an NPC opens its dialogue; which click does this is decided by click resolution (see [[Requirements/Objects#Click Resolution]])
- The dialogue has a challenge option when the NPC's Affinity towards the player is Friendly or higher
- A challenge duel is fought on a temporary duel map
- A challenge duel is one against one
- During a challenge duel, the NPC is an Enemy of the player's group
- A challenge duel ends when either fighter reaches 0 HP
- Losing a challenge duel is not a death
- Losing a challenge duel applies no death penalties
- Losing a challenge duel adds 20 Humiliation to the loser (deferred with the Humiliation value, see [[README#First-Version Scope]])
- A player who loses a challenge duel adds 1 stack of Memory of Defeat against that NPC
- When a challenge duel ends, both fighters return to where they were
- When a challenge duel ends, the NPC is Friendly to the player's group again
- A challenge duel does not change Affinity
- High enough Affinity enables the challenge option, which is the way to recruit an NPC as a pet
- An NPC must be defeated in a challenge duel by the player before it can be recruited as a pet
- An NPC can also be gained through the master route (see [[Requirements/Companions#NPC Master]])
- A recruited NPC becomes the player's pet (see [[Requirements/Companions#Pets]])
- A recruited NPC becomes a resident

## Memory of Defeat

- Memory of Defeat applies only to players
- Memory of Defeat applies only in challenge duels
- Memory of Defeat is tracked separately for each NPC
- Memory of Defeat has up to 5 stacks
- Each stack lowers the damage the player deals to that NPC by 20%
- 5 stacks lowers the damage dealt to 0
- Each stack raises the damage the player takes from that NPC by 20%
- 5 stacks raises the damage taken by 100%
- Reaching 5 stacks makes the player the slave of that NPC when the duel ends (see [[Requirements/Companions#NPC Master]])
