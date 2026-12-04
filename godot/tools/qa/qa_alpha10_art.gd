# Alpha 10 presentation evidence: the Falls rim, ground stone and horizon after
# the stage-dressing and terrain-shader pass, plus the Meadow entry frame.
#
#   Godot_v4.7.2-stable_win64_console.exe --path godot --resolution 1280x720 \
#     --script res://tools/qa/qa_alpha10_art.gd -- build/qa/alpha10
extends "res://tools/qa/qa_base.gd"


func _scenario() -> void:
	await _press_play()
	await _frames(14)
	await _skip_cinematic()
	await _frames(8)
	_unlock_all()
	game.island.unlock_hollow()
	_cross_arch("falls")
	await _frames(30)

	# The counting wheel, from the landing path a child walks in on.
	explorer.global_position = Vector3(0, 2.0, 26)
	_aim_at(Vector3(0, 2.6, 8))
	await _frames(10)
	await _capture("falls-wheel")

	# Across the island toward the rim where the flat plates used to float.
	explorer.global_position = Vector3(-24, 2.0, -18)
	_aim_at(Vector3(30, 1.0, -34))
	await _frames(10)
	await _capture("falls-rim")

	# Ground stone and the trail at a child's eye height.
	explorer.global_position = Vector3(4, 1.6, 16)
	_aim_at(Vector3(-6, 0.2, 2))
	await _frames(10)
	await _capture("falls-ground")

	# Horizon: the band that used to read as washed grey.
	explorer.global_position = Vector3(0, 6.0, 40)
	_aim_at(Vector3(0, 2.0, -60))
	await _frames(10)
	await _capture("falls-horizon")

	_check(true, "captures written to " + out_dir)
