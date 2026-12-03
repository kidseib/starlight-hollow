# Graphical visual tour: captures the title card, opening cinematic, hub and
# every island from a normal player-eye viewpoint. Intended for visual review.
#
#   xvfb-run -a -s '-screen 0 1280x720x24' Godot_v4.7.2-stable_linux.x86_64 \
#     --path godot --resolution 1280x720 \
#     --script res://tools/qa/qa_visual_tour.gd -- <output-dir>
extends "res://tools/qa/qa_base.gd"


func boot_with_play() -> bool:
	return false


func _scenario() -> void:
	# Title screen before Play is pressed.
	await _frames(8)
	await _capture("00-title")

	# Opening cinematic.
	await _press_play()
	await _frames(20)
	await _capture("01-cinematic")
	await _skip_cinematic()
	await _frames(10)
	await _capture("02-first-playable")

	# Walk forward a little to prove real movement, then capture.
	await _hold(KEY_W, 0.9)
	await _frames(4)
	await _capture("03-meadow-walk")

	_unlock_all()
	game.progress.wishes = 1
	game.island.unlock_hollow()
	await _frames(6)

	var islands := ["meadow", "grove", "falls", "peaks", "words", "cove", "hollow"]
	for id: String in islands:
		if id != game.island.id:
			_cross_arch(id)
			await _frames(28)
			_check(game.island.id == id, "Travelled to " + id)
		await _capture("10-" + id + "-arrival")
		var lesson: LessonStation = game.island.lessons[0] if not game.island.lessons.is_empty() else null
		if is_instance_valid(lesson):
			explorer.position = lesson.to_global(Vector3(-0.8, 0.3, 7.0))
			_aim_at(lesson.global_position + Vector3.UP * 2.0)
			await _frames(8)
			await _capture("11-" + id + "-lesson")
		# A look back toward the arch for composition.
		explorer.rotation.y += PI * 0.75
		await _frames(6)
		await _capture("12-" + id + "-lookaround")
		if game.island.id != "meadow":
			_cross_arch("meadow")
			await _frames(16)
