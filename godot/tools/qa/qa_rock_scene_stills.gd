extends "res://tools/qa/qa_base.gd"

## Stills of every place the Rock_1 kit is used, from the normal chase camera so
## the shot cannot end up inside a hill: the meadow pond rim, then the falls foot
## row and steps.
##
## Run: qa.ps1 -Scenario tools/qa/qa_rock_scene_stills.gd

func _scenario() -> void:
	await _skip_cinematic()
	for i in 2400:
		if game.hud.get_node_or_null("FirstViewWarmupVeil") == null:
			break
		await _frames(1)
	if not await _go("meadow", false):
		_check(false, "the probe reaches the meadow")
		return
	await _seconds(1.5)
	var ex = game.explorer
	_check(ex.active, "the world is playing")
	# Stand on the south rim of the pond at (-16, 8) and look across it.
	ex.global_position = Vector3(-16.0, game.island._ground_at(-16.0, 18.5) + 0.05, 18.5)
	ex.velocity = Vector3.ZERO
	ex.rotation.y = PI
	ex.look_pitch = -0.18
	await _frames(30)
	await _capture("pond-rim")

	if not await _go("falls", false):
		_check(false, "the probe reaches the falls")
		return
	await _seconds(1.5)
	# Stand on the path below the steps and look up at the foot row.
	ex.global_position = Vector3(0.0, game.island._ground_at(0.0, 33.0) + 0.05, 33.0)
	ex.velocity = Vector3.ZERO
	ex.rotation.y = 0.0
	ex.look_pitch = -0.02
	await _frames(30)
	await _capture("falls-foot")
	_check(true, "two stills captured from the chase camera")
