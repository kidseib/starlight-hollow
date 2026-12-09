extends "res://tools/qa/qa_base.gd"

## Frames the Meadow return beat for its before/after stills at 1600x900.
## Walking is proved in qa_meadow_return.gd and qa_returns_walk.gd; this probe
## only puts the eye where a child stands, so a reviewer can see the objects.

const BELL := Vector3(11.0, -0.07, 20.9)
const BELL_VIEW := Vector3(9.0, 0.0, 22.4)
const LAMP := Vector3(-9.0, -2.0, 11.0)
const LAMP_VIEW := Vector3(-6.0, 0.0, 10.5)


func _scenario() -> void:
	var waited := 0
	while not game.explorer.active and waited < 3600:
		await physics_frame
		waited += 1
	# The bell, still in the world, from the market approach.
	await _walk_to(BELL_VIEW, 0.8, 15.0)
	await _turn_to(BELL, 0.03)
	await _pitch_to(BELL)
	await _seconds(0.4)
	print("STILLS bell on_screen=%s gap=%.1f" % [str(_on_screen(BELL)), game.explorer.global_position.distance_to(BELL)])
	await _capture("meadow-01-secret-before")

	# The lantern, dark then lit, from the path bend.
	await _walk_to(LAMP_VIEW, 0.6, 15.0)
	await _turn_to(LAMP, 0.03)
	await _pitch_to(LAMP)
	await _seconds(0.3)
	print("STILLS lamp_dark on_screen=%s gap=%.1f" % [str(_on_screen(LAMP)), game.explorer.global_position.distance_to(LAMP)])
	await _capture("meadow-03-lamp-before")
	game.progress.story["star-lantern-lit"] = true
	game.progress.write()
	await _seconds(0.6)
	await _capture("meadow-04-lamp-after")
	print("STILLS lamp_lit=%s" % str(game.island.opening_lamp.is_lit()))


func _on_screen(point: Vector3) -> bool:
	var camera := explorer.camera
	return camera.get_viewport().get_visible_rect().has_point(camera.unproject_position(point)) and not camera.is_position_behind(point)
