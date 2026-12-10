extends SceneTree
## Plays a whole run automatically (god mode, autopilot, first card each level-up) and prints
## a line every 30 s of game time. Use it before and after balance changes.
##   godot --headless --path . --script res://tools/balance_report.gd -- --seed=42
## With Godot MCP Pro: run_headless_script("res://tools/balance_report.gd", args=["--seed=42"]).
## Note: this file is compiled before autoloads exist, so it looks them up at runtime
## (root.get_node("GameState")) instead of using the global names.


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	await process_frame
	for n in ["Catalog", "GameState"]:
		if root.get_node_or_null(n) == null:
			var node: Node = load(String(ProjectSettings.get_setting("autoload/" + n)).trim_prefix("*")).new()
			node.name = n
			root.add_child(node)
	var gs: Node = root.get_node("GameState")
	var m: Node = load("res://scenes/main.tscn").instantiate()
	m.set("fixed_seed", 42)
	root.add_child(m)
	await process_frame
	var player: Node = m.get("player")
	player.set("god_mode", true)
	player.set("autopilot", true)
	m.set("auto_pick_upgrades", true)
	Engine.time_scale = 10.0
	var next_report := 30.0
	var run_length: float = m.get("run_length")
	print("time  level  kills  enemies  hp   weapons")
	while gs.get("elapsed") < run_length and gs.get("state") <= 1:
		await process_frame
		if gs.get("elapsed") >= next_report:
			next_report += 30.0
			print("%4ds  %5d  %5d  %7d  %3d  %s" % [int(gs.get("elapsed")), gs.get("level"), gs.get("kills"),
				m.get("enemies_root").get_child_count(), int(gs.get("player_hp")), _weapon_summary(player)])
	print("seed %d, picks: %s" % [gs.get("run_seed"), m.get("upgrade_picks")])
	quit(0)


func _weapon_summary(player: Node) -> String:
	var parts: PackedStringArray = []
	for w in player.get("weapons_root").get_children():
		parts.append("%s L%d" % [w.name, w.get("level")])
	return ", ".join(parts)
