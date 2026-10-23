# Code Review

Open findings from the review of commits since `d209c54` (HIT-1, GSC-7, TEM-10, DTH-3, EQP-1/6/7). Paths are relative to `godot-final-project/`.

## High

- **Message log renders bbcode from character names** — Resolved: `MessageLog.escape_bbcode` escapes opening brackets in character display names before logging.

## Medium

- **`Combat.resolve_attack` is unused in the game** — Resolved: `AttackAction.perform` calls `Combat.resolve_attack` to resolve rolls and damage calculations.
- **No test for click target selection** — `scripts/characters/controllers/player_controller.gd` `_find_attackable_at` (prefers enemies over neutrals, skips self and defeated) has no test. Needs a player controller test setup with a map and character.
- **No test for host-to-client team and log sync** — `World._client_set_team` and `World._client_log_message`, including the unknown-entity path, are untested.
- **No test for the deferred map unload guard** — `scripts/game/maps.gd` `unload_map` returns early if a player came back before the deferred call ran. Untested.

## Low

- **A roll of 0 always hits** — Resolved: `Combat.roll_hit` checks `chance <= MIN_HIT_CHANCE` first and always returns false at 0% hit chance.
- **Two places decide who counts as the player side** — Resolved: `Character.is_player_side()` helper added and shared by `AttackAction` and `PlayerController`.
- **Team value from the host isn't checked** — Resolved: `World._client_set_team` validates `new_team` against `Character.Team.values()` before casting.
- **Equipment loading depends on GameData being ready** — `Equipment.load_data` checks items through `can_equip` and GameData. If GameData isn't loaded yet, every equipped item is dropped with a warning.
- **Equipping doesn't use the inventory** — Resolved: equipping via the inventory window cursor moves the item from the inventory slot onto the cursor and into the equipment slot.
