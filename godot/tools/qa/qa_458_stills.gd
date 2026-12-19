extends "res://tools/qa/qa_base.gd"

## Piece 458 scratch capture: before/after stills of the two worst spots the
## z-fight scan found and this piece fixed, at one fixed stand each, plus the
## frame draw / primitive counts at those stands. Windowed D3D12 1280x720, HUD
## hidden, 12 warm frames per read. Evidence only; not guarded, not in suite.
##   falls-findledge : on top of the glide ledge (cap top was flush with the
##                     body top: 0.00 mm, 45 m2 overlapped).
##   cove-lighthouse : on the ground south of the lighthouse, aimed at the
##                     gallery where the procedural disc top was flush with the
##                     whitewashed gallery floor of the GLB (0.00 mm, 3.5 m2).
## Run: godot --path godot --audio-driver Dummy --resolution 1280x720 \
##   --script res://tools/qa/qa_458_stills.gd -- <out dir>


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
	print("V458_ENV adapter=%s api=%s window=%s warm=12 renderer=%s" % [
		RenderingServer.get_video_adapter_name(), RenderingServer.get_video_adapter_api_version(), str(root.size),
		str(ProjectSettings.get_setting("rendering/renderer/rendering_method", ""))])

	# --- falls: FindLedge top -------------------------------------------------
	if await _go("falls"):
		await _seconds(1.4)
		var island = game.island
		var ledge: Node3D = island.find_ledge
		if ledge != null:
			var lp: Vector3 = ledge.global_position
			var top: float = float(ledge.get_meta("top", lp.y + 8.0))
			explorer.set_active(true)
			explorer.third_person = true
			explorer._apply_view()
			var stand := Vector3(lp.x - 0.6, top + 0.14, lp.z + 1.8)
			explorer.global_position = stand
			explorer.velocity = Vector3.ZERO
			var target := Vector3(lp.x + 0.4, top, lp.z - 0.4)
			_aim_at(target)
			await _seconds(0.35)
			explorer.global_position = stand
			explorer.velocity = Vector3.ZERO
			_aim_at(target)
			explorer.camera.make_current()
			await _frames(12)
			_aim_at(target)
			await _frames(12)
			await _capture("falls-findledge")
			_print_stand("falls-findledge", stand, target)
		else:
			print("V458_FAIL falls FindLedge missing")

	# --- cove: lighthouse gallery --------------------------------------------
	if await _go("cove"):
		await _seconds(1.4)
		var island = game.island
		var landmark: Node3D = island.landmark
		var model: Node3D = landmark.find_child("CoveLighthouse", true, false) as Node3D if landmark != null else null
		if model != null:
			var lp: Vector3 = landmark.global_position
			var stand := Vector3(lp.x + 0.3, 0.0, lp.z + 5.0)
			stand.y = island._ground_at(stand.x, stand.z) + 0.12
			explorer.set_active(true)
			explorer.third_person = true
			explorer._apply_view()
			explorer.global_position = stand
			explorer.velocity = Vector3.ZERO
			var target := Vector3(lp.x, lp.y + 4.7, lp.z)
			_aim_at(target)
			await _seconds(0.5)
			explorer.global_position = stand
			explorer.velocity = Vector3.ZERO
			_aim_at(target)
			explorer.camera.make_current()
			await _frames(12)
			_aim_at(target)
			await _frames(12)
			await _capture("cove-lighthouse")
			_print_stand("cove-lighthouse", stand, target)
		else:
			print("V458_FAIL cove lighthouse missing")
	print("V458_DONE")
	_complete()


func _print_stand(tag: String, stand: Vector3, target: Vector3) -> void:
	var cam: Camera3D = explorer.camera
	var draws := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
	var prims := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)
	var objs := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_OBJECTS_IN_FRAME)
	print("V458_STILL %s stand=(%.2f,%.2f,%.2f) target=(%.2f,%.2f,%.2f) cam=(%.2f,%.2f,%.2f) draws=%d prims=%d objects=%d" % [
		tag, stand.x, stand.y, stand.z, target.x, target.y, target.z,
		cam.global_position.x, cam.global_position.y, cam.global_position.z, draws, prims, objs])
