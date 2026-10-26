W 0:00:39:762   GDScript::reload: The variable "free_tile" is declared below in the parent block.
  <GDScript Error>CONFUSABLE_LOCAL_DECLARATION
  <GDScript Source>maps.gd:410 @ GDScript::reload()

Comment: Don't remember when this appeared, too focus to notice.
*Resolution: Hoisted `free_tile` declaration before `if old_world == target_world:`, eliminating duplicate inner declaration.*

---

Comment:
- The name the test map shows in the test map selection screen should be consistent with the name used in test instruction
*Resolution: Added standard `SCENARIO_TITLES` dictionary to `TestMapMenu` matching Test Instructions 1:1, and updated scene `test_title` strings.*

Combat
Comment:
- When attacking villager, name turns hostile. Villager doesn't attack back. Unsure if this is intentional or accidental for testing.
- Everything else works as expected
*Resolution: Clarified Test Instructions step 3 ("Neutral Hostility Shift (TEM-12)"); noted that the neutral villager uses `StandController` intentionally as a stationary testing dummy and will not counter-attack.*

range combat works as expected

dual wield comment:
- there's 3 item on the ground on the map, walking over them gives
W 0:11:46:491   inventory.gd:216 @ get_max_stack(): [Items] Unknown item , so it doesn't stack
  <C++ Source>  core/variant/variant_utility.cpp:1033 @ push_warning()
  <Stack Trace> inventory.gd:216 @ get_max_stack()
                inventory.gd:29 @ add_item()
                world_item_manager.gd:29 @ pick_up_items_at()
                world.gd:640 @ pick_up_items_at()
                move_action.gd:72 @ perform()
                action_system.gd:318 @ _perform_turn()
                action_system.gd:277 @ _take_turn()
                action_system.gd:196 @ run_step()
                action_system.gd:136 @ _start_turn_cycle()
nothing new is added to the inventory. not sure what those are since the instructions didnt mention them, i guess they didn't need to be there either
*Resolution: Fixed `base_test_map.gd:spawn_item()` which incorrectly passed dictionary key `"item_id"` instead of `"item"` (causing empty string item ID on ground items). Also removed the redundant ground items in `test_dual_wield_and_equipment.gd` since starting equipment is already provided directly in player inventory slots 0-4.*

---

So far human has only tested 3/12 test instructions, more to come.