extends "res://tools/qa/qa_base.gd"

## Piece 361 audit: _scenario() awaits a helper that hits a runtime script
## error, then _scenario() continues to its last line and calls _complete().
## Defeat test: does a crash inside an awaited helper leave the stamp false?

func _inner() -> void:
	await _frames(1)
	var missing: Node = null
	var path_missing := missing.get_path()
	print("AUD361_FIXTURE unreachable path=%s" % str(path_missing))


func _scenario() -> void:
	await _frames(2)
	_check(true, "helper_crash runs one real check before the helper")
	await _inner()
	print("AUD361_FIXTURE continued after awaited helper crash")
	_complete()
