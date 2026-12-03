# Character review pass: frames Honey from the player's viewpoint in every
# emote state and asserts she stays upright while animating.
#
#   tools/qa/qa_run.sh res://tools/qa/qa_honey_emotes.gd build/qa/honey
extends "res://tools/qa/qa_base.gd"


func _scenario() -> void:
	await _press_play()
	await _frames(14)
	await _skip_cinematic()
	await _frames(10)
	_unlock_all()
	game.island.unlock_hollow()
	_cross_arch("grove")
	await _frames(26)

	var honey: Honey = game.island.honey
	_check(is_instance_valid(honey), "Honey exists on the island")

	# Park her on a fixed anchor 1.9 m in front of the camera. The meadow overrides
	# Honey's follow target every frame, so pause the game's own process first.
	explorer.position = Vector3(0, 0.5, 26)
	await _frames(4)
	game.set_process(false)
	var forward := -explorer.global_basis.z
	var face_point := explorer.camera.global_position + forward * 1.9
	var anchor := Node3D.new()
	game.island.add_child(anchor)
	anchor.global_position = face_point - Vector3(1.45, 1.58, -4.25)
	honey.follow(anchor)
	await _frames(50)
	_aim_at(honey.global_position + Vector3.UP * 0.1)
	await _frames(4)

	for emote: String in ["", "greet", "excited", "curious", "sad", "celebrate"]:
		if not emote.is_empty():
			honey.react(emote, 4.0)
		await _frames(8)
		_aim_at(honey.global_position + Vector3.UP * 0.1)
		await _frames(4)
		await _capture("honey-" + ("idle" if emote.is_empty() else emote))
		var roll := absf(honey.rotation_degrees.z)
		var pitch := absf(honey.rotation_degrees.x)
		_check(roll < 8.0 and pitch < 8.0, "Honey stays upright during '%s' (roll %.1f, pitch %.1f)" % [emote, roll, pitch])
		await _frames(14)
