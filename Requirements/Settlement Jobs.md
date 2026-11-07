# Settlement Jobs

## Residents

Resident status, livestock status and conversion are in [[Requirements/Companions#Residents and Livestock]]. Storage is in [[Requirements/Settlement#Storage]].

- A resident's assignment is a Job tag or a Party Member tag (see [[Requirements/Companions#Companion Statuses]])
- Resident jobs are Farming, Lumber, Mining, Fishing, Training and Crafting
- A job's output is the resident's settlement bonus
- The party bonus of a party member is separate from the settlement bonus
- A resident assigned to the party keeps their resident status
- A resident assigned to the party counts towards Population

## Work

- Work output is calculated once a day at 12:00
- Work is abstract
- Residents do not walk to stations to work
- Residents work while the player is away
- Work output is deposited into settlement storage
- Working trains the NPC's assigned job skill each day
- [Provisional] Working gives 100 raw skill exp to the job skill each day
- [Provisional] The Farming job trains the Farming skill, the Lumber job trains the Carpentry skill and the Mining job trains the Mining skill
- [Provisional] Work Output is `1 + curve(Job Skill, 20, 10) / 5`
- [Provisional] The Farming, Lumber, Mining and Fishing jobs deposit Work Output items each day; each is picked at random from the job's output list, which is content
- [Provisional] The Crafting job completes up to Work Output queued orders each day, and skips orders whose materials are missing
- [Provisional] The Training job deposits no items
- The Crafting job trains the Crafting skill
- The Fishing job trains the Fishing skill
- Training job trains [?]

## Food

- Storage objects can be shared or private (see [[Requirements/Settlement#Storage]])
- Residents and livestock can use shared containers
- Residents eat from shared containers automatically
- Residents take food from a shared container where they find it
- A resident that cannot find food does not die of starvation

## Livestock

- Deferred: not in the first version (see [[README#First-Version Scope]])
- Livestock as a companion status is in the first version (see [[Requirements/Companions#Residents and Livestock]]); their production below is deferred
- Livestock attempt to produce once a day at 12:00
- A production attempt produces nothing 50% of the time
- A production attempt produces milk 25% of the time
- A production attempt produces an egg 25% of the time
- An egg from livestock is fertilized with the same chance as an egg from mating (see [[Requirements/Companions#Offspring]])
- Produced items are deposited into settlement storage automatically
- Livestock only attempt to produce when pasture is available in the settlement
- Each livestock consumes a fixed amount of pasture per day
- Pasture per livestock per day: [?]
- Livestock take pasture from any container they can access
- Livestock can access shared containers
- Pasture is a plant that can be planted and harvested on wild maps
- The Livestock tag requires the Character tag
- Any NPC can be livestock, whatever its species, class or gender
- Livestock do not work a job
- Livestock cannot be assigned to the party
- Livestock do not count towards Population
- Producing milk or eggs trains the Lactation or Egg Laying skill
- Each successful production trains the associated skill
- A higher skill raises the daily success rate up to 50% milk and 50% egg
- Success rate gained per skill level: [?]
- Lactation and Egg Laying train END when used (see [[Requirements/Skills]])
- An NPC keeps its Lactation and Egg Laying skill levels when it becomes a resident
- Player characters can have Lactation and Egg Laying skills
