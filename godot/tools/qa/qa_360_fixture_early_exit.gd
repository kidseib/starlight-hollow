extends "res://tools/qa/qa_base.gd"

## Piece 360: an intentional early-exit probe. It calls `_allow_early_exit()`
## in the branch that returns early, so the opt-out is explicit in its own code
## and the run still passes. Not a suite entry; run it directly.

func _scenario() -> void:
	await _frames(2)
	_check(true, "early-exit fixture runs its check before returning early")
	_allow_early_exit()
	return
	_check(false, "unreachable after intentional early return")
