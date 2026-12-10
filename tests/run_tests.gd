extends SceneTree
## Headless regression tests.
##   godot --headless --path . --script res://tests/run_tests.gd
## or with Godot MCP Pro: run_headless_script("res://tests/run_tests.gd").
## Prints one PASS/FAIL line per test and exits with code 1 if anything failed.

const TEST_DIR := "res://tests"


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	await process_frame
	_ensure_autoloads()
	var total := 0
	var failed := 0
	var files: Array[String] = []
	for f in DirAccess.get_files_at(TEST_DIR):
		if f.begins_with("test_") and f.ends_with(".gd") and f != "test_case.gd":
			files.append(f)
	files.sort()
	for f in files:
		var script: GDScript = load(TEST_DIR.path_join(f))
		for m in script.get_script_method_list():
			var method: String = m["name"]
			if not method.begins_with("test_"):
				continue
			var t: RefCounted = script.new()
			t.set("tree", self)
			await t.call(method)
			total += 1
			var fails: PackedStringArray = t.get("failures")
			if fails.is_empty():
				print("PASS  %s :: %s" % [f, method])
			else:
				failed += 1
				print("FAIL  %s :: %s" % [f, method])
				for msg in fails:
					print("      - " + msg)
			await _clear_scenes()
	print("\n%d tests, %d failed" % [total, failed])
	quit(1 if failed > 0 else 0)


## In some Godot versions `--script` runs do not add autoloads; add them the same way the game does.
func _ensure_autoloads() -> void:
	for n in ["Catalog", "GameState"]:
		if root.get_node_or_null(n) != null:
			continue
		var path: String = String(ProjectSettings.get_setting("autoload/" + n)).trim_prefix("*")
		var node: Node = load(path).new()
		node.name = n
		root.add_child(node)
	await process_frame


func _clear_scenes() -> void:
	Engine.time_scale = 1.0
	for c in root.get_children():
		if c.name != "Catalog" and c.name != "GameState":
			c.queue_free()
	await process_frame
