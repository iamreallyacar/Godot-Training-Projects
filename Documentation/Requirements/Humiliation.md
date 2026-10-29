# Humiliation

- Every character has Humiliation
- Humiliation ranges from 0 to 100
- Humiliation starts at 0
- Humiliation drops by 1 at the start of each week (see [[Requirements/Time#Weekly Cycle]])
- Losing a challenge duel adds 20 Humiliation
- Dying adds Humiliation (see [[Requirements/Death#Death Penalties]])

## Humiliation Debuff

- Humiliation lowers STR, END, DEX, PER, LER and WIL by a percentage
- The percentage is half of the Humiliation value
- Humiliation 0 gives no penalty
- Humiliation 20 lowers STR, END, DEX, PER, LER and WIL by 10%
- Humiliation 100 lowers STR, END, DEX, PER, LER and WIL by 50%
- The debuff lasts until the Humiliation is lowered or cured
- The debuff lowers the attribute levels only temporarily
- A lowered attribute level is `level × (200 - Humiliation) / 200`, using integer division (for example Humiliation 40 gives `level × 80 / 100`)
- Every formula uses the lowered attribute level, including the formulas that derive Max HP, Max SP and Max Stamina

## Personality

- A Humble character takes 50% less Humiliation
- A Brat character takes 50% more Humiliation

## Therapy

- A Therapist treats only player characters
- Left-clicking a Therapist NPC opens a dialogue
- The dialogue has a Humiliation Treatment option
- The Humiliation Treatment option is disabled when Humiliation is 0
- Selecting the option rolls the cost immediately
- The cost is `round(100 × Humiliation × Random(1.0 to 5.0))` Moni
- If the player has enough Moni in their inventory, the cost is deducted and Humiliation is set to 0
- If the player does not have enough Moni, nothing is deducted and Humiliation is set to 100

# Challenge Duels

- Challenge duels can be fought against any NPC
- Left-clicking an NPC opens a dialogue
- The dialogue has a challenge option when the NPC's Affinity towards the player is Friendly or higher
- A challenge duel is fought on a temporary duel map
- A challenge duel is one against one
- During a challenge duel, the NPC is an Enemy of the player's group
- A challenge duel ends when either fighter reaches 0 HP
- Losing a challenge duel is not a death
- Losing a challenge duel applies no death penalties
- Losing a challenge duel adds 20 Humiliation to the loser
- A player who loses a challenge duel adds 1 stack of Memory of Defeat against that NPC
- When a challenge duel ends, both fighters return to where they were
- When a challenge duel ends, the NPC is Friendly to the player's group again
- A challenge duel does not change Affinity
- High enough Affinity enables the challenge option, which is the way to recruit an NPC as a pet
- An NPC must be defeated in a challenge duel by the player before it can be recruited as a pet
- An NPC can also be gained through the master route (see [[Requirements/Companions#NPC Master]])
- A recruited NPC becomes the player's pet (see [[Requirements/Companions#Pets]])
- A recruited NPC becomes a resident

# Memory of Defeat

- Memory of Defeat applies only to players
- Memory of Defeat applies only in challenge duels
- Memory of Defeat is tracked separately for each NPC
- Memory of Defeat has up to 5 stacks
- Each stack lowers the damage the player deals to that NPC by 20%
- 5 stacks lowers the damage dealt to 0
- Each stack raises the damage the player takes from that NPC by 20%
- 5 stacks raises the damage taken by 100%
- Reaching 5 stacks makes the player the slave of that NPC when the duel ends (see [[Requirements/Companions#NPC Master]])
