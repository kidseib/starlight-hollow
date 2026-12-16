extends "res://tools/qa/qa_base.gd"

## Piece 359 audit: a probe that exits early on purpose, cleanly (default hook).

func _scenario() -> void:
	await _frames(2)
	_check(true, "early_exit probe condition satisfied")
	if true:
		_allow_early_exit()
		return
	_check(false, "unreachable after intentional early return")
