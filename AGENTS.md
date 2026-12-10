# AGENTS.md — AI Survivors Starter Kit

Instructions for AI coding assistants (Claude Code, Codex, Cursor, Cline ...) working on this
Godot 4.6+ project. Humans: see README.md.

## What this project is

A survivors-like ("bullet heaven") core: the player moves, weapons fire on their own, enemies
come in waves, gems give XP, each level-up offers 3 cards. Everything is drawn in code; there
are no image or audio files.

The project is built so that an assistant can **add content without editing code**, **see the
running game through Godot MCP Pro**, and **prove a change works with headless tests**.

## Map

```
project.godot            autoloads: Catalog, GameState. Input actions: move_*, choose_1..3, restart
scenes/main.tscn         Main (main.gd)
  World/Pickups          XpGem nodes (group "pickups")
  World/Enemies          Enemy nodes named <id>_<serial>, e.g. jelly_12 (group "enemies")
  World/Player           Player (group "player"); Player/Weapons/<weapon id> = Weapon nodes
  World/Projectiles      Projectile nodes (group "projectiles"); this node is in group "projectiles_root"
  Spawner                spawner.gd, reads Catalog.waves
  HUD                    hud.gd. HUD/TopBarBg/TopBar/{HpBar,XpBar,StatusLabel},
                         HUD/LevelUpPanel/VBox/{Choice1,Choice2,Choice3}, HUD/EndPanel/VBox/{EndLabel,RestartButton}
scenes/player.tscn, enemy.tscn, xp_gem.tscn
scripts/autoload/catalog.gd     loads every .tres in data/* by folder
scripts/autoload/game_state.gd  run state: state, elapsed, level, xp, kills, hp, multipliers, run_seed, rng
scripts/data/*.gd               Resource classes: WeaponData, EnemyData, WaveEntry, UpgradeData
data/weapons|enemies|waves|upgrades/*.tres   all game content
tests/run_tests.gd       headless test runner; tests/test_*.gd
tools/balance_report.gd  plays a full run automatically and prints stats every 30 s
```

## Rules

1. **Content is data.** A new weapon, enemy, wave or level-up card is a new `.tres` file in the
   matching `data/` folder. Catalog finds it by folder; there is no list to edit. Only touch
   scripts when the *kind* of behaviour is new (for example a weapon kind other than
   PROJECTILE / ORBIT / AURA).
2. **Keep node names and paths stable.** Tests and MCP calls use the paths in the map above. If
   you must move a node, update AGENTS.md, the tests and `hud.gd` in the same change.
3. **State lives in GameState.** Do not keep run state (time, XP, HP, kills) in other nodes.
   New run-wide numbers go into GameState as `@export var` so `get_autoload` can read them.
4. **Randomness that affects gameplay uses `GameState.rng`** so a seed replays the same run.
   Cosmetic randomness (wobble, particles) may use `randf()`.
5. **Every gameplay change comes with a test** in `tests/`, or an extension of an existing one.
6. **Run the tests before you say you are done** (see Verify). Report the PASS/FAIL lines.
7. GDScript style: static types, tabs, `snake_case`, `class_name` for scripts used from other
   scripts, `##` doc comments on exported properties.
8. Do not add image or audio files unless the user asks; the kit is asset-free on purpose.

## Adding content (recipes)

- **Enemy**: copy `data/enemies/jelly.tres` to a new file, change `id` (unique), stats and colour.
  Then add a wave in `data/waves/` that references it (`enemy = ExtResource(...)`), with a file
  name that sorts by time, e.g. `060_bat_swarm.tres`.
- **Weapon**: copy a file in `data/weapons/`, set `kind` (0 PROJECTILE, 1 ORBIT, 2 AURA), numbers
  and colour. Then add `data/upgrades/new_<id>.tres` (kind 1 NEW_WEAPON) and
  `data/upgrades/level_<id>.tres` (kind 0 WEAPON_LEVEL). `test_upgrades_are_wired` fails if a
  weapon cannot be obtained.
- **Stat card**: `data/upgrades/stat_<name>.tres`, kind 2, `stat` = a GameState multiplier
  (`damage_mult`, `cooldown_mult`, `move_speed_mult`, `pickup_mult`) or `max_hp`.
  For a new stat, add the `@export var` to GameState, reset it in `reset_run()`, and use it.
- **New weapon behaviour**: add a value to `WeaponData.Kind`, handle it in `weapon.gd`
  (`_process` and `_draw`), add a test.

With Godot MCP Pro you can create these files with `create_resource` / `edit_resource`, or write
the `.tres` text directly. After adding files outside the editor, call `reload_project`.

## Verify (in this order)

1. Headless tests: `run_headless_script("res://tests/run_tests.gd")` (Godot MCP Pro), or
   `godot --headless --path . --script res://tests/run_tests.gd`. Exit code 0 = all passed.
   The very first run on a fresh checkout needs one import: `godot --headless --path . --import`.
2. Balance numbers, when you changed data: `run_headless_script("res://tools/balance_report.gd")`.
   Compare level / kills / enemies at 30 s steps before and after.
3. In the editor with Godot MCP Pro:
   - `play_scene` → `get_game_scene_tree` (check the new nodes exist) →
     `get_autoload("GameState")` / `get_autoload("Catalog")` (new ids listed?) →
     `get_game_screenshot` or `capture_frames` (does it look right?) → `stop_scene`.
   - Force situations instead of waiting:
     `execute_game_script` with `GameState.add_xp(GameState.xp_to_next)` (level-up now),
     `get_tree().root.get_node("Main").spawn_enemy(&"tank", Vector2(300, 0))`,
     `get_tree().root.get_node("Main/World/Player").god_mode = true`.
     (Do not use `await` inside execute_game_script.)
   - Input: `simulate_key` with `KEY_W/A/S/D`, `KEY_1..3` for cards, `KEY_R` to restart, or
     `click_button_by_text` on a card title.
4. `get_editor_errors` should show no new errors or warnings from `res://scripts/`.

## Useful hooks

| Want | Call |
|---|---|
| Level up now | `GameState.add_xp(GameState.xp_to_next)` |
| See offered cards | `get_tree().root.get_node("Main").current_choices` |
| Pick card 1 | `get_tree().root.get_node("Main").choose_upgrade(0)` |
| Give a weapon | `Main.apply_upgrade(load("res://data/upgrades/new_fizz_aura.tres"))` |
| Same run again | run with `-- --seed=123`, or set `Main.fixed_seed` in the Inspector |
| Watch a full run | `Main.auto_pick_upgrades = true`, `Player.autopilot = true`, `Player.god_mode = true`, `Engine.time_scale = 6` |

## Known limits

- Collision is distance-based (no physics bodies), fine for ~250 enemies.
- There is no title screen, pause menu, save data or audio yet; see NEXT_PROMPTS.md.
