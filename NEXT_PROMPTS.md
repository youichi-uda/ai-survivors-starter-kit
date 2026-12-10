# What to ask your AI next / 次に AI に頼むこと

Copy a prompt into Claude Code (or another MCP client) with Godot MCP Pro connected.
Each one is sized for one session and says how to check the result.
プロンプトをそのまま AI に貼ってください。1 回の会話で終わる大きさにしてあり、確かめ方も書いてあります。

## Content (no code) / 中身を増やす（コード不要）

1. **New enemy** — "Add a fast, fragile enemy called `bat` (dark grey, 6 HP, speed 160) that
   appears in groups of 5 from 0:30. Follow AGENTS.md. Run the tests and show me a screenshot
   with bats on screen."
   「速くて弱い敵 `bat` を足して。0:30 から 5 匹ずつ出す。テストを回して、画面写真も見せて」
2. **New weapon** — "Add a PROJECTILE weapon `spread_pop` that fires 3 slow bullets in a fan and
   pierces 1 enemy, plus its NEW and LEVEL cards. Tests must pass."
   (Fan spread needs a small change in `weapon.gd`; the assistant should add a test for it.)
3. **Boss at 4:00** — "Add a boss enemy (big, 1500 HP, slow) that spawns once at 4:00 and a test
   that forces it with `spawn_enemy`."
4. **Balance pass** — "Run tools/balance_report.gd, tell me where the run feels flat (level stops
   rising, enemy cap reached), change only data files to fix it, and show before/after numbers."

## Game feel / 手触り

5. **Damage numbers and hit sparks** — floating numbers on hit, a small burst on kill. Keep it
   in code (no assets). Check with `capture_frames`.
6. **Screen shake** when the player is hurt, with an option to turn it off.
7. **Sound** — synthesized blips with `AudioStreamGenerator`, or ask the user for files.

## Structure / 仕組み

8. **Title screen and pause menu** — new `scenes/title.tscn`, Esc pauses, add tests for both.
9. **Save meta progress** — coins earned per run, saved to `user://save.cfg`, a shop with 3
   permanent upgrades. Test save/load with a temporary file.
10. **Weapon evolution** — when a weapon is max level and the player has a given stat card,
    the next level-up offers an "evolved" weapon. Data-driven: an `evolves_into` field.
11. **Characters** — `CharacterData` resources (starting weapon, base stats) and a select screen.
12. **Gamepad and touch** — add joypad events to the input actions; for mobile, Godot MCP Pro's
    `add_virtual_joystick`.

## Shipping / 出す

13. **Export for Web** — add a Web preset, export, check it in a browser.
14. **Replace the art** — swap `_draw()` shapes for sprites you made in Aseprite
    (Aseprite MCP Pro can export Godot SpriteFrames directly).
15. **Store page assets** — use `capture_frames` with autopilot to make GIF frames for itch.

## How to check any change / どの変更でも

- `run_headless_script("res://tests/run_tests.gd")` → all PASS.
- `play_scene` → `get_game_screenshot` → `stop_scene`.
- `get_editor_errors` → nothing new.
