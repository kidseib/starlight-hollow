extends "res://tools/qa/qa_base.gd"

## Piece 176 stills: the black cover, the star over it, the first controllable
## frame, and one lantern dark next to the same lantern lit. The opening shots
## are saved directly, without `_capture`, because `_capture` calls
## `_ensure_playing` and that is exactly the cover this probe must photograph.

var dark_fog := 0.0


func _snap(name: String) -> void:
	var png := out_dir.path_join(name + ".png")
	DirAccess.remove_absolute(png)
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	var result := image.save_png(png)
	_check(result == OK, "Saved %s.png" % name)


func _scenario() -> void:
	# A shared settings file from earlier QA runs can hold captions off; the
	# stills are of the opening's text, so they are shot with captions on.
	game.hud.captions_enabled = true
	await _frames(24)
	_check(is_instance_valid(game.cinematic) and game.cinematic.playing,
		"The cover is up on the opening frames")
	print("STORY stills cover caption=%s shown=%s layer=%d" % [
		game.hud.caption.text.left(40), str(game.hud.caption_card.visible), int(game.cinematic.cover.layer) if is_instance_valid(game.cinematic.cover) else -1,
	])
	print("STORY stills held=%s enabled=%s time=%.2f" % [
		str(game.hud.captions_held()), str(game.hud.captions_enabled), game.hud.caption_time,
	])
	await _snap("176-01-black-cover")
	await _seconds(1.4)
	await _snap("176-02-star-over-cover")
	var waited := 0
	while waited < 1200 and not (is_instance_valid(explorer) and explorer.active):
		await physics_frame
		waited += 1
	_check(is_instance_valid(explorer) and explorer.active, "Control arrives")
	print("STORY stills control_ms=%d" % int(game.time_to_control_ms))
	await _frames(10)
	await _snap("176-03-first-control")

	var lantern = game.island.zone_lantern
	if not is_instance_valid(lantern):
		_check(false, "The Meadow lantern exists")
		return
	var at: Vector3 = lantern.global_position
	var eye := at + Vector3(0.0, 1.35, 3.4)
	explorer.global_position = at + Vector3(0.6, 0.0, 2.4)
	explorer.camera.global_position = eye
	explorer.camera.look_at(at + Vector3(0.0, 1.55, 0.0), Vector3.UP)
	explorer.camera.make_current()
	await _frames(12)
	dark_fog = game.get_node("Air").environment.fog_density
	_check(not lantern.is_lantern_lit(), "The lantern is dark before the shot")
	await _snap("176-04-lantern-dark")
	lantern._pay()
	await _seconds(1.4)
	var lit_fog: float = game.get_node("Air").environment.fog_density
	_check(lantern.is_lantern_lit(), "The lantern is lit for the second shot")
	_check(lit_fog < dark_fog, "Fog thins between the two shots (%.6f -> %.6f)" % [dark_fog, lit_fog])
	await _snap("176-05-lantern-lit")
	print("STORY stills fog_dark=%.6f fog_lit=%.6f ambient=%.3f" % [
		dark_fog, lit_fog, game.get_node("Air").environment.ambient_light_energy,
	])
