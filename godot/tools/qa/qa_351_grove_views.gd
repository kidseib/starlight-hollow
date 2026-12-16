extends "res://tools/qa/qa_base.gd"

## Piece 351: three fixed 1280x720 third-person stills of the Grove, before and
## after the zone-read pass. Same stands both times:
##   351-grove-main     on the main walking line at the arrival, looking ahead
##   351-grove-mid      on the centre path at (2.8, 11), looking at the shrine spot
##   351-grove-shrine   close grass stand at (-8.8, 6.6), looking at the shrine
##
##   qa.ps1 -Out build/qa/351-before-grove-views -Scenario tools/qa/qa_351_grove_views.gd
##   qa.ps1 -Out build/qa/351-after-grove-views  -Scenario tools/qa/qa_351_grove_views.gd

const SHOTS := ["351-grove-main", "351-grove-mid", "351-grove-shrine"]


func _scenario() -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	root.size = Vector2i(1280, 720)
	await _skip_cinematic()
	await _wait_control()
	for i in 2400:
		if not is_instance_valid(game.hud) or game.hud.get_node_or_null("FirstViewWarmupVeil") == null:
			break
		await _frames(1)
	await _seconds(0.6)
	_ensure_playing()
	if is_instance_valid(game.hud):
		game.hud.visible = false
	if not await _go("grove"):
		_check(false, "the probe reaches the Grove")
		return
	await _seconds(1.2)
	var island = game.island
	explorer.third_person = true

	var main_ground: float = island._ground_at(0.0, 30.0)
	await _play_shot(Vector3(0.0, main_ground + 0.12, 30.0),
		Vector3(0.0, float(island._ground_at(0.0, 0.0)) + 2.4, 0.0), "351-grove-main")

	var mid_ground: float = island._ground_at(2.8, 11.0)
	await _play_shot(Vector3(2.8, mid_ground + 0.12, 11.0),
		Vector3(-5.0, float(island._ground_at(-5.0, 1.0)) + 3.4, 1.0), "351-grove-mid")

	var close_ground: float = island._ground_at(-8.8, 6.6)
	await _play_shot(Vector3(-8.8, close_ground + 0.12, 6.6),
		Vector3(-5.0, float(island._ground_at(-5.0, 1.0)) + 3.0, 1.0), "351-grove-shrine")

	for tag: String in SHOTS:
		var png := out_dir.path_join(tag + ".png")
		_check(FileAccess.file_exists(png), tag + " still was written")
		var img := Image.load_from_file(png)
		_check(img != null and img.get_width() == 1280 and img.get_height() == 720,
			tag + " is 1280x720 (%s)" % ("missing" if img == null else "%dx%d" % [img.get_width(), img.get_height()]))
	print("GROVE351_VIEWS_DONE stills=%d" % SHOTS.size())


func _play_shot(at: Vector3, look: Vector3, tag: String) -> void:
	explorer.set_active(true)
	explorer.global_position = at
	explorer.velocity = Vector3.ZERO
	explorer.third_person = true
	_aim_at(look)
	await _seconds(0.7)
	explorer.camera.make_current()
	await _frames(12)
	await _capture(tag)
	var cam: Camera3D = explorer.camera
	print("GROVE351_STILL %s child=%s cam=%s look=%s draws=%d prims=%d" % [
		tag, str(explorer.global_position.round()), str(cam.global_position.round()),
		str(look.round()),
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME),
	])
