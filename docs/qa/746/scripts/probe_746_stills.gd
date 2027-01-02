extends "qa_base.gd"

## Piece 746 build stills FROM INSIDE THE EXPORTED PACK (engine --main-pack on
## the sealed StarlightHollow.exe): 3 PNG at 1280x720, low-tide day, HUD hidden.
##   746-grove-hoop-east.png    : third person on the east approach (+x), looking
##                                west at the Grove hoop stand (hoop, 2 posts, base
##                                ring, trough, nook)
##   746-stand-ring.png         : third person close three-quarter on the stand ring
##   746-hollow-observatory.png : one Hollow view (moon orb and observatory)
## Env: STARLIGHT_QA_746_STILLS. Prints lines tagged QA746.

var stills_dir := ""


func _scenario() -> void:
	stills_dir = OS.get_environment("STARLIGHT_QA_746_STILLS")
	var args := OS.get_cmdline_user_args()
	if stills_dir.is_empty() and args.size() > 0:
		stills_dir = args[0]
	var vs: String = str(ProjectSettings.get_setting("application/config/version", "?"))
	var packed := FileAccess.file_exists("res://project.binary") and not FileAccess.file_exists("res://project.godot")
	print("QA746 stills dir=%s packed=%s version=%s display=%s" % [stills_dir, str(packed), vs, DisplayServer.get_name()])
	_check(packed, "746 stills run from the packed project (project.binary present, no project.godot)")
	_check(vs == "godot-alpha.11.130", "746 stills pack version is godot-alpha.11.130 (%s)" % vs)
	_check(not stills_dir.is_empty() and DirAccess.dir_exists_absolute(stills_dir), "746 stills folder exists (%s)" % stills_dir)
	await _skip_cinematic()
	for i in 300:
		if explorer.active:
			break
		_force_play()
		await _frames(2)
	_force_play()
	await _seconds(0.5)
	# --- Grove stand views ---
	game._load_island("grove")
	await _wait_island("grove")
	_force_play()
	game.hud.visible = false
	await _frames(6)
	if not explorer.third_person:
		explorer.toggle_view()
	var island = game.island
	_check(is_instance_valid(island) and island.id == "grove", "746 stills loaded grove")
	if island.get("hour") != null:
		island.hour.apply_hour("low-tide", false)
		await _frames(4)
	var stand: Node = get_first_node_in_group("roll_stands")
	if stand == null and island.get("roll_stands") != null and (island.roll_stands as Array).size() > 0:
		stand = (island.roll_stands as Array)[0]
	_check(stand != null, "746 stills grove roll stand present")
	if stand == null:
		_complete()
		return
	var R: Vector3 = stand.ring_at
	var gy_r: float = float(island._ground_at(R.x, R.z))
	print("QA746 stills ring_at=(%.2f,%.2f,%.2f) ground_at_ring=%.2f" % [R.x, R.y, R.z, gy_r])
	var gviews := [
		{"tag": "grove-hoop-east", "sx": R.x + 5.2, "sz": R.z, "look": Vector3(R.x, gy_r + 1.0, R.z)},
		{"tag": "stand-ring", "sx": R.x + 0.8, "sz": R.z + 3.2, "look": Vector3(R.x, gy_r + 0.85, R.z)},
	]
	for spec: Dictionary in gviews:
		var tag: String = str(spec.tag)
		var sx: float = float(spec.sx)
		var sz: float = float(spec.sz)
		var look: Vector3 = spec.look
		await _place_third(island, sx, sz, look)
		var cam: Vector3 = explorer.camera.global_position
		var head: Vector3 = explorer.global_position + Vector3(0, 1.45, 0)
		print("QA746 pose view=%s child=(%.2f,%.2f,%.2f) cam=(%.2f,%.2f,%.2f) cam_to_head=%.2f look=(%.2f,%.2f,%.2f)" % [
			tag, explorer.global_position.x, explorer.global_position.y, explorer.global_position.z,
			cam.x, cam.y, cam.z, cam.distance_to(head), look.x, look.y, look.z])
		var nm := "746-%s.png" % tag
		await _save_still(nm)
		var exists := FileAccess.file_exists(stills_dir.path_join(nm))
		var kb := 0
		if exists:
			kb = int(FileAccess.get_file_as_bytes(stills_dir.path_join(nm)).size() / 1024)
		print("QA746 still %s bytes_kb=%d" % [nm, kb])
		_check(exists and kb > 10, "Still saved %s (%d KB)" % [nm, kb])
	# --- One Hollow view ---
	game._load_island("hollow")
	await _wait_island("hollow")
	_force_play()
	game.hud.visible = false
	await _frames(6)
	if not explorer.third_person:
		explorer.toggle_view()
	island = game.island
	_check(is_instance_valid(island) and island.id == "hollow", "746 stills loaded hollow")
	if island.get("hour") != null:
		island.hour.apply_hour("low-tide", false)
		await _frames(4)
	var hx := 5.4
	var hz := 26.2
	var hlook := Vector3(10.0, float(island._ground_at(10.0, 23.0)) + 1.2, 23.0)
	await _place_third(island, hx, hz, hlook)
	var cam2: Vector3 = explorer.camera.global_position
	var head2: Vector3 = explorer.global_position + Vector3(0, 1.45, 0)
	print("QA746 pose view=hollow-observatory child=(%.2f,%.2f,%.2f) cam=(%.2f,%.2f,%.2f) cam_to_head=%.2f look=(%.2f,%.2f,%.2f)" % [
		explorer.global_position.x, explorer.global_position.y, explorer.global_position.z,
		cam2.x, cam2.y, cam2.z, cam2.distance_to(head2), hlook.x, hlook.y, hlook.z])
	var nm2 := "746-hollow-observatory.png"
	await _save_still(nm2)
	var ex2 := FileAccess.file_exists(stills_dir.path_join(nm2))
	var kb2 := 0
	if ex2:
		kb2 = int(FileAccess.get_file_as_bytes(stills_dir.path_join(nm2)).size() / 1024)
	print("QA746 still %s bytes_kb=%d" % [nm2, kb2])
	_check(ex2 and kb2 > 10, "Still saved %s (%d KB)" % [nm2, kb2])
	print("QA746 stills done")
	_complete()


func _force_play() -> void:
	if is_instance_valid(game.cinematic) and game.cinematic.playing:
		game.cinematic.finish()
	if is_instance_valid(game.hud):
		game.hud.hide_menu()
		game.hud.visible = false
	paused = false
	explorer.set_active(true)


func _wait_island(id: String) -> void:
	var until := Time.get_ticks_msec() + 30000
	while Time.get_ticks_msec() < until:
		if is_instance_valid(game.island) and game.island.id == id and explorer.active \
				and not bool(game.warmup_running) and not bool(game.travel_queued) \
				and (DisplayServer.get_name() == "headless" or bool(game.get("warmup_done"))) \
				and game.find_child("LoadingSplash", true, false) == null:
			break
		await process_frame
	await _seconds(1.0)
	_force_play()
	game.hud.visible = false


func _place_third(island, sx: float, sz: float, look: Vector3) -> void:
	_force_play()
	if not explorer.third_person:
		explorer.toggle_view()
	explorer.velocity = Vector3.ZERO
	explorer.global_position = Vector3(sx, float(island._ground_at(sx, sz)) + 0.10, sz)
	_aim_shot_at(look)
	await _seconds(0.8)
	explorer.camera.make_current()
	await _frames(16)
	game.hud.visible = false


func _save_still(name_text: String) -> void:
	if stills_dir.is_empty() or DisplayServer.get_name() == "headless":
		return
	game.hud.visible = false
	for i in 3:
		await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	img.convert(Image.FORMAT_RGB8)
	img.save_png(stills_dir.path_join(name_text))
