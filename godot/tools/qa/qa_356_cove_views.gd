extends "res://tools/qa/qa_base.gd"

## Piece 356: five fixed 1280x720 third-person stills of Pebblecount Cove,
## before and after the zone-read pass. Same stands both times:
##   356-cove-arrival      on the main walking line at the arrival, looking ahead
##   356-cove-harbour      beside the trail at (4.5, 27.5), looking at the harbour
##                         shapes east of the lighthouse
##   356-cove-shore        north of the memory station at (0, -40), looking at the
##                         north shore and the jetty
##   356-cove-strand-east  on the east green at (30, 14), looking at the strand
##                         line and the sea
##   356-cove-strand-west  on the west green at (-28, 14), looking at the strand
##                         line and the sea
##
##   qa.ps1 -Out build/qa/356-before-cove-views -Scenario tools/qa/qa_356_cove_views.gd
##   qa.ps1 -Out build/qa/356-after-cove-views  -Scenario tools/qa/qa_356_cove_views.gd

const SHOTS := ["356-cove-arrival", "356-cove-harbour", "356-cove-shore", "356-cove-strand-east", "356-cove-strand-west"]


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
	if not await _go("cove"):
		_check(false, "the probe reaches the Cove")
		return
	await _seconds(1.2)
	var island = game.island
	explorer.third_person = true

	var arrival_ground: float = island._ground_at(0.0, 30.0)
	await _play_shot(Vector3(0.0, arrival_ground + 0.12, 30.0),
		Vector3(0.0, float(island._ground_at(0.0, 14.0)) + 2.4, 14.0), "356-cove-arrival")

	var harbour_ground: float = island._ground_at(4.5, 27.5)
	await _play_shot(Vector3(4.5, harbour_ground + 0.12, 27.5),
		Vector3(8.5, float(island._ground_at(8.5, 20.0)) + 1.0, 20.0), "356-cove-harbour")

	var shore_ground: float = island._ground_at(0.0, -40.0)
	await _play_shot(Vector3(0.0, shore_ground + 0.12, -40.0),
		Vector3(4.0, 0.0, -52.0), "356-cove-shore")

	var east_ground: float = island._ground_at(30.0, 14.0)
	await _play_shot(Vector3(30.0, east_ground + 0.12, 14.0),
		Vector3(44.0, -0.5, 18.0), "356-cove-strand-east")

	var west_ground: float = island._ground_at(-28.0, 14.0)
	await _play_shot(Vector3(-28.0, west_ground + 0.12, 14.0),
		Vector3(-44.0, -0.5, 16.0), "356-cove-strand-west")

	for tag: String in SHOTS:
		var png := out_dir.path_join(tag + ".png")
		_check(FileAccess.file_exists(png), tag + " still was written")
		var img := Image.load_from_file(png)
		_check(img != null and img.get_width() == 1280 and img.get_height() == 720,
			tag + " is 1280x720 (%s)" % ("missing" if img == null else "%dx%d" % [img.get_width(), img.get_height()]))
	print("COVE356_VIEWS_DONE stills=%d" % SHOTS.size())
	_complete()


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
	print("COVE356_STILL %s child=%s cam=%s look=%s draws=%d prims=%d" % [
		tag, str(explorer.global_position.round()), str(cam.global_position.round()),
		str(look.round()),
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME),
	])
