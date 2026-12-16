extends "res://tools/qa/qa_base.gd"

## Piece 368: close-look 1152x648 windowed stills for the Falls fix. Fixed close
## cameras aimed at the right pool / east trail edge and the wheel right base,
## run on the clean 8583895 extract and the 368 tree with the same shots:
##   368-pool-east       high-three-quarter view of the right pool and east trail edge
##   368-pool-east-low   low eye-level look along the east trail into the right pool
##   368-pool-west       high-three-quarter view of the left pool and west trail edge
##   368-wheel-base      close view of the wheel right base, right foam and frame gap
## Read-only; calls _complete() on its last line, not in run_suite.sh.

const SHOTS := [
	["368-pool-east", 9.0, 3.6, 16.6, 5.0, 0.45, 11.7, 47.0],
	["368-pool-east-low", 8.6, 1.35, 15.9, 5.2, 0.55, 11.8, 50.0],
	["368-pool-west", -9.2, 3.4, 16.4, -4.9, 0.45, 12.9, 47.0],
	["368-wheel-base", 5.4, 1.7, 15.5, 2.6, 0.42, 12.9, 42.0],
]
const WIDTH := 1152
const HEIGHT := 648


func _scenario() -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	root.size = Vector2i(WIDTH, HEIGHT)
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
	if not await _go("falls"):
		_check(false, "the probe reaches Falls")
		return
	var hour = game.catalog.zones["falls"].get("hour_start", "")
	if hour != "":
		game.progress.story["hour"] = hour
	await _seconds(1.4)
	var cam := Camera3D.new()
	cam.near = 0.05
	cam.far = 420.0
	game.add_child(cam)
	for shot: Array in SHOTS:
		var tag: String = str(shot[0])
		cam.fov = float(shot[7])
		cam.global_position = Vector3(float(shot[1]), float(shot[2]), float(shot[3]))
		cam.look_at(Vector3(float(shot[4]), float(shot[5]), float(shot[6])), Vector3.UP)
		cam.make_current()
		await _frames(10)
		await _capture(tag)
		print("AUD368_DETAIL %s cam=%s look=%s fov=%.0f draws=%d prims=%d" % [
			tag, str(cam.global_position.snapped(Vector3.ONE * 0.01)),
			str(Vector3(float(shot[4]), float(shot[5]), float(shot[6])).snapped(Vector3.ONE * 0.01)), cam.fov,
			RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),
			RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME),
		])
		var png := out_dir.path_join(tag + ".png")
		_check(FileAccess.file_exists(png), tag + " still was written")
		var img := Image.load_from_file(png)
		_check(img != null and img.get_width() == WIDTH and img.get_height() == HEIGHT,
			tag + " is %dx%d (%s)" % [WIDTH, HEIGHT, "missing" if img == null else "%dx%d" % [img.get_width(), img.get_height()]])
	cam.queue_free()
	explorer.camera.make_current()
	await _frames(4)
	print("AUD368_DETAIL_DONE stills=%d" % SHOTS.size())
	_complete()
