extends "res://tools/qa/qa_base.gd"

## 11.18 visual check for the fun pass. It does not solve anything; it stands
## back from each new prop on the opening route and photographs what a child
## actually sees. The headless density test proves the verbs answer; this
## scenario proves the shapes and colours read on the real renderer.


func _scenario() -> void:
	await _frames(8)
	if is_instance_valid(game.cinematic) and game.cinematic.playing:
		game.cinematic.finish()
	var waited := 0
	while not game.warmup_done and waited < 1200:
		await physics_frame
		waited += 1
	# Let the loading veil finish fading before the first still; otherwise the
	# pickup photograph is a black frame even though the later prop shots look
	# fine. The QA grab reads the real window, not a headless texture.
	await _frames(90)
	await create_timer(2.0).timeout
	explorer.set_active(true)
	var fun = game.island.fun_pass
	if fun == null:
		_check(false, "Meadow has a fun layer")
		return
	await _photograph("fun-pickup", fun.pickups[0].node, 3.2, 0.9)
	await _photograph("fun-pop-pad", fun.pads[0].node, 3.4, 0.4)
	await _photograph("fun-break-pot", fun.pots[0].node, 3.0, 0.5)
	await _photograph("fun-squeak-puff", fun.puffs[0].node, 2.8, 0.6)
	await _photograph("fun-clatter", fun._clatter, 3.2, 0.5)
	await _photograph("fun-bonk-buddy", fun._bonk, 3.4, 0.7)
	_check(fun.pickups.size() >= 6 and fun.puffs.size() == 2 and fun.pots.size() == 3,
		"The opening fun layer has all of its readable props")
	await _skip_cinematic()


func _photograph(name: String, target: Node3D, distance: float, look_height: float) -> void:
	if not is_instance_valid(target):
		_check(false, "%s exists for its still" % name)
		return
	explorer.set_active(true)
	explorer.velocity = Vector3.ZERO
	var flat := Vector3(target.global_position.x, 0, target.global_position.z + distance)
	flat.y = game.world.height_at(flat.x, flat.z) + 0.06
	explorer.global_position = flat
	explorer.rotation.y = 0.0
	await _frames(8)
	var point := target.global_position + Vector3.UP * look_height
	var eye := explorer.camera.global_position
	explorer.camera.rotation.x = atan2(point.y - eye.y, Vector2(point.x - eye.x, point.z - eye.z).length())
	await _frames(14)
	await _capture(name)
