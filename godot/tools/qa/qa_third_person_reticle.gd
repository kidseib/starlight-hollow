# Still probe for the reticle fix: in third person the screen centre is the
# child's own back, so no reticle draw may sit on the body. The same two aims
# are shot in first person, where the centre reticle belongs.
#
#   ... --script res://tools/qa/qa_third_person_reticle.gd -- <out-dir>
extends "res://tools/qa/qa_base.gd"


func _scenario() -> void:
	await _skip_cinematic()
	for i in 2400:
		if game.hud.get_node_or_null("FirstViewWarmupVeil") == null:
			break
		await _frames(1)
	await _frames(6)
	game.hud.set_quality("medium")
	root.size = Vector2i(1280, 720)
	var ex = game.explorer
	await _frames(30)
	_check(ex.third_person, "the stills start in third person")
	_check(ex.body.visible, "the body is on screen in third person")

	# Open ground: stand still and look level.
	ex.look_pitch = 0.0
	ex.camera.rotation.x = 0.0
	await _frames(4)
	await _capture("01-open-tp")
	_check(FileAccess.file_exists(out_dir.path_join("01-open-tp.png")), "01-open-tp.png is written")

	# Close: the ground about 1.4 m ahead, where the body fills the centre.
	ex.look_pitch = -0.75
	ex.camera.rotation.x = -0.75
	await _frames(4)
	await _capture("02-close-tp")
	_check(FileAccess.file_exists(out_dir.path_join("02-close-tp.png")), "02-close-tp.png is written")

	# The same two aims from the first-person eye.
	_key(KEY_V, true)
	await _frames(2)
	_key(KEY_V, false)
	await _frames(4)
	_check(not ex.third_person, "V switches to first person")
	ex.look_pitch = 0.0
	ex.camera.rotation.x = 0.0
	await _frames(4)
	await _capture("03-open-fp")
	_check(FileAccess.file_exists(out_dir.path_join("03-open-fp.png")), "03-open-fp.png is written")
	ex.look_pitch = -0.75
	ex.camera.rotation.x = -0.75
	await _frames(4)
	await _capture("04-close-fp")
	_check(FileAccess.file_exists(out_dir.path_join("04-close-fp.png")), "04-close-fp.png is written")
