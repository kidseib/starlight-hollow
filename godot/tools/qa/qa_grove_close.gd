extends "res://tools/qa/qa_base.gd"

## One chase still from the landing spot and one close still of the new kerb, so
## the grove pass has a before/after pair and a detail frame.

func _scenario() -> void:
	await _skip_cinematic()
	for i in 2400:
		if game.hud.get_node_or_null("FirstViewWarmupVeil") == null:
			break
		await _frames(1)
	if not await _go("grove", true):
		_check(false, "the probe reaches the grove")
		return
	await _seconds(2.0)
	var ex = game.explorer
	var ground: float = game.island._ground_at(0.0, 32.0)
	ex.global_position = Vector3(0.0, ground + 0.05, 32.0)
	ex.velocity = Vector3.ZERO
	ex.rotation.y = 0.0
	ex.look_pitch = -0.10
	await _frames(24)
	_check(ex.active, "the world is playing")
	await _capture("grove-chase-after")

	var close := Camera3D.new()
	game.add_child(close)
	close.fov = 50.0
	close.global_position = Vector3(2.2, game.island._ground_at(2.2, 28.6) + 0.55, 28.6)
	close.look_at(Vector3(3.4, game.island._ground_at(3.4, 26.4) + 0.25, 26.4), Vector3.UP)
	close.current = true
	await _frames(8)
	await _capture("grove-kerb-close")
	close.queue_free()
	ex.camera.current = true
	await _frames(4)
	_check(true, "two stills captured")
