extends "res://tools/qa/qa_base.gd"

## Captures the meadow viewpoints used for art review: arrival, pond and the
## Star Tree approach. Run through tools/qa/qa_run.sh like any other scenario.


func _scenario() -> void:
	await _skip_cinematic()
	await _frames(40)
	await _capture("meadow-spawn")
	explorer.position = Vector3(-6.0, 0.4, 22.0)
	_aim_at(Vector3(0, 1.2, 8))
	await _frames(10)
	await _capture("meadow-pond")
	explorer.position = Vector3(2.0, 0.4, 12.0)
	_aim_at(Vector3(0, 1.4, -6))
	await _frames(10)
	await _capture("meadow-star")
