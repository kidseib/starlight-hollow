extends "res://tools/qa/qa_base.gd"

## Piece 359 audit: an ordinary probe that does NOT override the completion hook
## and hits the same runtime script error before its last line.

func _scenario() -> void:
	await _frames(2)
	_check(true, "unguarded probe starts and runs one real check")
	var missing: Node = null
	print("CRASH359 unguarded probe before touching null value")
	var path := missing.get_path()
	print("CRASH359 unreachable path=%s" % str(path))
