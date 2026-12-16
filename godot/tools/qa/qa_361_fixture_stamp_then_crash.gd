extends "res://tools/qa/qa_base.gd"

## Piece 361 audit: calls _complete() and then hits a runtime script error on a
## later line. Defeat test of the universal guard: does the run still pass?

func _scenario() -> void:
	await _frames(2)
	_check(true, "stamp_then_crash runs one real check")
	_complete()
	var missing: Node = null
	print("AUD361_FIXTURE stamp_then_crash before touching null")
	var path_missing := missing.get_path()
	print("AUD361_FIXTURE unreachable path=%s" % str(path_missing))
