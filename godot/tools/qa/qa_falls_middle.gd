extends "res://tools/qa/qa_base.gd"

## Three stills of the falls middle: the chase view from the landing spot, a
## ground-level view of the steps, and a low silhouette of the bank and steps
## against the sky.

func _scenario() -> void:
	await _skip_cinematic()
	for i in 2400:
		if game.hud.get_node_or_null("FirstViewWarmupVeil") == null:
			break
		await _frames(1)
	if not await _go("falls", true):
		_check(false, "the probe reaches the falls")
		return
	await _seconds(2.0)
	var ex = game.explorer
	var ground: float = game.island._ground_at(0.0, 32.0)
	ex.global_position = Vector3(0.0, ground + 0.05, 32.0)
	ex.velocity = Vector3.ZERO
	ex.rotation.y = 0.0
	ex.look_pitch = -0.12
	await _frames(24)
	_check(ex.active, "the world is playing")
	await _capture("middle-chase")

	# Ground level, close to the steps.
	ex.global_position = Vector3(1.6, game.island._ground_at(1.6, 27.6) + 0.05, 27.6)
	ex.rotation.y = 0.28
	ex.look_pitch = -0.05
	await _frames(20)
	await _capture("middle-steps-close")

	# Low silhouette: from the side, so the bank and the steps stand against the
	# sky instead of being read from above.
	var close := Camera3D.new()
	game.add_child(close)
	close.fov = 46.0
	close.global_position = Vector3(-7.4, game.island._ground_at(-7.4, 30.0) + 0.55, 30.0)
	close.look_at(Vector3(0.0, game.island._ground_at(0.0, 22.0) + 0.9, 22.0), Vector3.UP)
	close.current = true
	await _frames(8)
	await _capture("middle-silhouette")
	close.queue_free()
	ex.camera.current = true
	await _frames(4)
	_check(true, "three stills captured")
