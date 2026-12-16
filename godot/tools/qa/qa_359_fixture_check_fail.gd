extends "res://tools/qa/qa_base.gd"

## Piece 359 audit: a probe that runs to its end and records one failed check,
## to see how qa.ps1 counts FAIL lines versus the failure count and exit code.

func _scenario() -> void:
	await _frames(2)
	_check(true, "check_fail probe runs")
	_check(false, "deliberate failed check for runner accounting")
