# Description

A Stardew Valley styled game with Cultivation aspects, but with more freedom to build like Elin.

# Tasks

1. Assets needs to be reorganized more neatly and less hard coded
2. Layers may need to be resorted

## Idea for Layers (Highest to Lowest)

- Maximum 3 floor buildings
- Requirements for building next floor: Completely walled off, 

Elevation 2 Objects
Elevation 2 Flooring Layer
Elevation 2 Layer

Elevation 1 Objects
Elevation 1 Flooring Layer
Elevation 1 Layer

Ground Objects
Ground Flooring Layer
Ground Layer

Concerns: Curtains? On object layer but no collision. Different collision hitboxes? Create a few generic objects with different collision hitboxes and apply those? how does it work?

## Item Properties

1. id
2. name
3. description
4. max_stack
5. is_placeable
6. has_collision
7. tile_source_id
8. atlas_x
9. atlas_y
