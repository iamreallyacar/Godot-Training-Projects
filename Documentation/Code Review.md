# Code Review

Open findings from the review of commits since `d209c54` (HIT-1, GSC-7, TEM-10, DTH-3, EQP-1/6/7). Paths are relative to `godot-final-project/`.

## High

- **Message log renders bbcode from character names** — `scenes/ui/message_log.tscn` has `bbcode_enabled = true`, and `AttackAction.perform` puts names into log text as-is. A name such as `[color=red]` or `[url]` is rendered as markup, and player names come from other players. Fix: turn off bbcode, or escape names before logging.

## Medium

- **`Combat.resolve_attack` is unused in the game** — `scripts/game/combat.gd`. `AttackAction.perform` repeats the roll-then-damage logic instead of calling it, so the two can drift apart. Fix: use it in `perform`, or remove it and its test.
- **No test for click target selection** — `scripts/characters/controllers/player_controller.gd` `_find_attackable_at` (prefers enemies over neutrals, skips self and defeated) has no test. Needs a player controller test setup with a map and character.
- **No test for host-to-client team and log sync** — `World._client_set_team` and `World._client_log_message`, including the unknown-entity path, are untested.
- **No test for the deferred map unload guard** — `scripts/game/maps.gd` `unload_map` returns early if a player came back before the deferred call ran. Untested.

## Low

- **A roll of 0 always hits** — `Combat.roll_hit(..., roll = 0)` returns true even at 0% hit chance (`0 <= 0`). The game never passes 0, but a caller passing a fixed roll could.
- **Two places decide who counts as the player side** — `AttackAction._is_valid_target` checks PLAYER or FRIENDLY, and `PlayerController._find_attackable_at` has its own similar rule. Could be one helper on `Character`.
- **Team value from the host isn't checked** — `World._client_set_team` turns any number into `Character.Team` without checking it's valid. The message only comes from the host, so the risk is low.
- **Equipment loading depends on GameData being ready** — `Equipment.load_data` checks items through `can_equip` and GameData. If GameData isn't loaded yet, every equipped item is dropped with a warning.
- **Equipping doesn't use the inventory** — Resolved: equipping via the inventory window cursor moves the item from the inventory slot onto the cursor and into the equipment slot.
