extends "res://tools/qa/qa_base.gd"

## Piece 359 audit: a private probe that opts into the 358 completion hook and
## then hits a runtime script error before its last line.

var _completed := false


func _scenario_completed() -> bool:
	return _completed


func _scenario() -> void:
	await _frames(2)
	_check(true, "guarded probe starts and runs one real check")
	var missing: Node = null
	print("CRASH359 guarded probe before touching null value")
	var path := missing.get_path()
	print("CRASH359 unreachable path=%s" % str(path))
	_completed = true
