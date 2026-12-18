extends "res://tools/qa/qa_base.gd"

## Piece 401: proves the completion guard now fails a crash inside an awaited
## helper. `_inner()` hits a runtime script error, GDScript resumes `_scenario()`,
## and the probe still reaches `_complete()`. Under the old stamp-only guard this
## read as a pass (exit 0, 0 failures); with the ScriptErrorLogger in qa_base.gd
## the run must report a failure and exit 1.
##
## The fast boot override keeps the test short: the guard is in `_run()`, not in
## the scene. The fixture is not a suite entry (the suite still requires the
## unguarded `guard_fixture` crash to fail loud).

func _boot(_with_play_click := true) -> void:
	await _frames(1)


func _inner() -> void:
	await _frames(1)
	var missing: Node = null
	var path_missing := missing.get_path()
	print("QA401 unreachable path=%s" % str(path_missing))


func _scenario() -> void:
	await _frames(2)
	_check(true, "helper crash fixture runs one real check before the helper")
	await _inner()
	print("QA401 continued after awaited helper crash")
	_complete()
