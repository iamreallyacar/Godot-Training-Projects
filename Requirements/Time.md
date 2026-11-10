# Time

## World Clock

The turn system itself (Next Turn, who acts first, when time moves) is in [[Requirements/Turn Rules]]. This file covers how the clock and calendar are counted.

- The world has one clock shared by every map and every player
- A tick is the unit time is measured in
- 100 ticks make 1 clock turn
- The clock moves like a Speed 100 character: it gains 1 clock turn every 100 ticks
- 100 clock turns make 1 clock hour
- 24 clock hours make 1 day
- The clock advances only while time is moving, or by a world map step (see [[Requirements/Turn Rules#When Time Moves]])
- A map where time is not moving is frozen and does not simulate (see [[Requirements/Turn Rules#When Time Moves]])
- [Provisional] Something scheduled for a tick happens on exactly that tick, before any Actor ready on it acts; several on one tick happen in the order they were scheduled

## Calendar

- A week has 7 days
- The days of the week are Sunday, Monday, Tuesday, Wednesday, Thursday, Friday and Saturday, in that order
- A week starts on Sunday
- A month has 4 weeks
- A month has 28 days
- A year has 12 months
- Months have no names; they are counted from Month 1 to Month 12
- Years are counted
- A new world starts at 06:00 on Sunday, Day 1 of Month 1, Year 543
- There are no seasons and no weather

## Weekly Cycle

The weekly cycle happens at the start of each week, on Sunday at 00:00.

### Map Reset

- Every map that is not a settlement resets
- A reset map regenerates its terrain
- A reset map regenerates its enemies
- A reset map regenerates its items
- A reset map deletes all player-built structures
- A reset map deletes all player-dropped items
- A reset map clears every player's explored fog of war
- A reset map clears its Danger rating (see [[Requirements/World#Danger]])
- A map due for reset that has a player on it resets once all players have left it
- An object a reset would delete is moved instead when it has the Consistent tag, the Respawns tag or a companion status (see [[Requirements/Companions]])
- A moved party member or resident goes to the settlement it resides in (see [[Requirements/Death#Resident and Party Member Death]])
- A moved object with no settlement goes back to where it spawned
- Settlements do not reset (see [[Requirements/Settlement]])

### Other Weekly Events

- Every character's Humiliation drops by 1 (deferred with the Humiliation value, see [[README#First-Version Scope]])
- Dead Fixed-class NPCs in NPC settlements are replaced by new NPCs
