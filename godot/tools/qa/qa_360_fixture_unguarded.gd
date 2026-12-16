extends "res://tools/qa/qa_base.gd"

## Piece 360: proves the universal completion guard in qa_base.gd. This probe
## runs a real check and then hits a runtime script error before its last line.
## It does not call `_complete()` and does not opt out. The suite entry
## `guard_fixture` requires a non-zero exit, a failure count of at least 1, and
## the guard's own FAIL line; if the probe ever reads clean again, the suite
## entry fails instead.

func _scenario() -> void:
	await _frames(2)
	_check(true, "unguarded crash fixture starts and runs one real check")
	var missing: Node = null
	print("GUARD360 unguarded fixture before touching a null value")
	var path_missing := missing.get_path()
	print("GUARD360 unreachable path=%s" % str(path_missing))
