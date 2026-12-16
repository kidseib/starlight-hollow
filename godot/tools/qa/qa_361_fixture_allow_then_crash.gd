extends "res://tools/qa/qa_base.gd"

## Piece 361 audit: calls _allow_early_exit() at the top and then crashes.
## Defeat test: does an unconditional opt-out hide a crash?

func _scenario() -> void:
	await _frames(2)
	_allow_early_exit()
	_check(true, "allow_then_crash runs one real check")
	var missing: Node = null
	var path_missing := missing.get_path()
	print("AUD361_FIXTURE unreachable path=%s" % str(path_missing))
