# Changelog

## 1.0.0 — 2026-12-10

First release.

- Survivors-like core: movement, 3 auto weapons (projectile, orbit, aura), 3 enemies,
  5 spawn rules, 11 level-up cards, 5-minute run, game over and restart.
- Content as data: `data/<kind>/*.tres`, loaded by folder (Catalog autoload).
- `AGENTS.md`, `CLAUDE.md`, `NEXT_PROMPTS.md` for AI assistants.
- 13 headless regression tests (`tests/run_tests.gd`) and a balance report
  (`tools/balance_report.gd`).
- Tested on Godot 4.6.2 with Godot MCP Pro 1.20.2.
