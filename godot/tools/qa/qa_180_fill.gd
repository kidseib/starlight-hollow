extends "res://tools/qa/qa_base.gd"

## Piece 180: the fill-in hunt. 179 moved the ring poses, Label3D atlases, HUD
## glyphs and three preview props to draw after control and only timed the first
## nine frames. This probe times the first 300 frames of play while the child
## walks forward and turns, and prints every frame over 22.2 ms with the camera
## and the caption that were on screen, so a repeatable hitch can be named.

const FPS_BUDGET_MS := 1000.0 / 45.0
const FRAMES := 300


func _caption_now() -> String:
	var text: String = game.hud.caption.text
	return text.left(48) if not text.is_empty() else "-"


func _scenario() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	var waited := 0
	while waited < 1600 and not (is_instance_valid(explorer) and explorer.active):
		await physics_frame
		waited += 1
	_check(is_instance_valid(explorer) and explorer.active, "Control arrives")
	print("FILL180 control_ms=%d" % int(game.time_to_control_ms))

	var frames: Array[float] = []
	var over: Array[String] = []
	var last_draws := 0.0
	var last_objects := 0.0
	var times: Array[int] = []
	var last := Time.get_ticks_usec()
	_key(KEY_W, true)
	for i in FRAMES:
		await process_frame
		var now := Time.get_ticks_usec()
		var ms := float(now - last) / 1000.0
		last = now
		frames.append(ms)
		times.append(i)
		if i % 30 == 29:
			_mouse_move(22.0, 0.0)
		var draws := Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
		var objects := Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME)
		var proc := Performance.get_monitor(Performance.TIME_PROCESS)
		var phys := Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS)
		if ms > FPS_BUDGET_MS:
			var cam: Vector3 = explorer.camera.global_position
			over.append("FILL180_OVER frame=%d ms=%.1f cam=(%.1f,%.1f,%.1f) yaw=%.0f draws=%d obj=%d proc=%.1f phys=%.1f caption=%s" % [
				i, ms, cam.x, cam.y, cam.z, rad_to_deg(explorer.camera.rotation.y), int(draws), int(objects), proc * 1000.0, phys * 1000.0, _caption_now(),
			])
	_key(KEY_W, false)
	var total := 0.0
	var worst := 0.0
	var worst_at := 0
	for i in frames.size():
		total += frames[i]
		if frames[i] > worst:
			worst = frames[i]
			worst_at = i
	print("FILL180_SUMMARY frames=%d fps_mean=%.1f ms_mean=%.2f worst=%.1f at_frame=%d over22=%.1f%% walked_m=%.1f" % [
		frames.size(), 1000.0 / (total / float(frames.size())), total / float(frames.size()),
		worst, worst_at, 100.0 * float(over.size()) / float(frames.size()),
		explorer.global_position.distance_to(Vector3.ZERO),
	])
	for line: String in over:
		print(line)
	_check(frames.size() == FRAMES, "The sample holds %d frames" % FRAMES)
