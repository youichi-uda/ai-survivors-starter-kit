# CLAUDE.md

@AGENTS.md

## Claude Code specifics

- This project is meant to be driven through **Godot MCP Pro** (the `godot-mcp-pro` MCP server).
  If its tools are not available, tell the user; you can still edit files and run the headless
  tests with the Godot binary.
- Start a session with `get_project_info` and `get_editor_errors` to see the editor state.
- Prefer `run_headless_script("res://tests/run_tests.gd")` over asking the user to press F5.
- When the user asks for a feature, check NEXT_PROMPTS.md: many common requests are already
  written there with the files they touch and the test to add.
- Keep changes small and commit-sized: one feature, its data, its test.
