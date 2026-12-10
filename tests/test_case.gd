extends RefCounted
## Base class for tests. Every method whose name starts with "test_" runs once.
## Use check()/check_eq(); a test may `await` (e.g. await frames(10)).

var tree: SceneTree
var failures: PackedStringArray = []


func check(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)


func check_eq(actual: Variant, expected: Variant, message: String) -> void:
	if actual != expected:
		failures.append("%s (got %s, expected %s)" % [message, actual, expected])


func frames(n: int) -> void:
	for i in n:
		await tree.process_frame
