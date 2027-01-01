extends "res://tools/qa/qa_base.gd"

## Piece 739 build proof stills FROM INSIDE THE EXPORTED PACK (engine --main-pack
## on the exported StarlightHollow.exe, mode=main-pack): 3 views x 2 hours
## (low-tide = day, green-noon = noon) written as 739-<view>-<day|noon>.png.
##  - moon-aim-inside: first person inside the 6.21 m moon target box, stand
##    (10.0, 26.4), eye aimed at the visible moon lower rim (737 1a fix).
##  - moon-stones: third person around the north moon stones, stand (7.35, 30.7)
##    toward (7.35, ground + 1.15, 27.45); the 737 stone solids and foot rings.
##  - west-past-hourglass: third person pulled back on the west side, stand
##    (2.0, 22.0) aimed at the moon centre; the Hourglass at (5.8, 22.5) stands
##    between the child and the moon in the view.
## Env: STARLIGHT_QA_739_STILLS = stills folder. Prints lines tagged QA739.
## Args: <stills_dir> (used when the env var is empty).

var stills_dir := ""


func _scenario() -> void:
	stills_dir = OS.get_environment("STARLIGHT_QA_739_STILLS")
	var args := OS.get_cmdline_user_args()
	if stills_dir.is_empty() and args.size() > 0:
		stills_dir = args[0]
	var vs: String = str(ProjectSettings.get_setting("application/config/version", "?"))
	var packed := FileAccess.file_exists("res://project.binary") and not FileAccess.file_exists("res://project.godot")
	print("QA739 stills dir=%s packed=%s version=%s display=%s" % [stills_dir, str(packed), vs, DisplayServer.get_name()])
	_check(packed, "Stills probe runs from the packed project (project.binary present, no project.godot)")
	_check(vs == "godot-alpha.11.129", "Pack project version string is godot-alpha.11.129 (%s)" % vs)
	_check(not stills_dir.is_empty() and DirAccess.dir_exists_absolute(stills_dir), "Stills folder exists (%s)" % stills_dir)
	await _skip_cinematic()
	for i in 300:
		if explorer.active:
			break
		_force_play()
		await _frames(2)
	_force_play()
	await _seconds(0.5)
	game._load_island("hollow")
	await _wait_island("hollow")
	_force_play()
	if not explorer.third_person:
		explorer.toggle_view()
		await _frames(6)
	var island = game.island
	_check(is_instance_valid(island) and island.id == "hollow", "739 stills loaded hollow")
	var lm: Node3D = island.get("landmark") as Node3D
	var centre_local := Vector3(0, 2.30, 0)
	var face_local := 1.26
	if lm.has_meta("wonder_face_centre"):
		centre_local = lm.get_meta("wonder_face_centre") as Vector3
	if lm.has_meta("wonder_face_radius"):
		face_local = float(lm.get_meta("wonder_face_radius"))
	var moon_centre: Vector3 = lm.global_transform * centre_local
	var moon_bottom: Vector3 = lm.global_transform * (centre_local - Vector3(0, face_local, 0))
	var hour: Node3D = island.find_child("Hourglass", true, false) as Node3D
	print("QA739 stills moon_centre=(%.2f,%.2f,%.2f) moon_bottom=(%.2f,%.2f,%.2f) hourglass=%s" % [
		moon_centre.x, moon_centre.y, moon_centre.z, moon_bottom.x, moon_bottom.y, moon_bottom.z,
		"none" if hour == null else "(%.2f,%.2f)" % [hour.global_position.x, hour.global_position.z]])
	var views := [
		{"tag": "moon-aim-inside", "view": "first", "sx": 10.0, "sz": 26.4, "look": moon_bottom},
		{"tag": "moon-stones", "view": "third", "sx": 7.35, "sz": 30.7,
			"look": Vector3(7.35, float(island._ground_at(7.35, 27.45)) + 1.15, 27.45)},
		{"tag": "west-past-hourglass", "view": "third", "sx": 2.0, "sz": 22.0, "look": moon_centre},
	]
	for hour_name: String in ["low-tide", "green-noon"]:
		island.hour.apply_hour(hour_name, false)
		for spec: Dictionary in views:
			var tag: String = str(spec.tag)
			var sx: float = float(spec.sx)
			var sz: float = float(spec.sz)
			var look: Vector3 = spec.look
			if String(spec.view) == "first":
				await _place_fp(island, sx, sz, look)
			else:
				await _place_third(island, sx, sz, look)
			var cam: Vector3 = explorer.camera.global_position
			var head: Vector3 = explorer.global_position + Vector3(0, 1.45, 0)
			var hd := 999.0
			if hour != null:
				hd = Vector2(explorer.global_position.x - hour.global_position.x, explorer.global_position.z - hour.global_position.z).length()
			print("QA739 pose view=%s hour=%s third=%s child=(%.2f,%.2f,%.2f) cam=(%.2f,%.2f,%.2f) cam_to_head=%.2f hourglass_to_child=%.2f" % [
				tag, hour_name, str(explorer.third_person), explorer.global_position.x, explorer.global_position.y, explorer.global_position.z,
				cam.x, cam.y, cam.z, cam.distance_to(head), hd])
			var nm := "739-%s-%s.png" % [tag, "day" if hour_name == "low-tide" else "noon"]
			await _save_still(nm)
			var exists := FileAccess.file_exists(stills_dir.path_join(nm))
			var sz_kb := 0
			if exists:
				sz_kb = int(FileAccess.get_file_as_bytes(stills_dir.path_join(nm)).size() / 1024)
			print("QA739 still %s bytes=%d" % [nm, sz_kb])
			_check(exists and sz_kb > 10, "Still saved %s (%d KB)" % [nm, sz_kb])
	print("QA739 stills done")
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


func _place_fp(island, sx: float, sz: float, look: Vector3) -> void:
	_force_play()
	if explorer.third_person:
		explorer.toggle_view()
	explorer.velocity = Vector3.ZERO
	explorer.global_position = Vector3(sx, float(island._ground_at(sx, sz)) + 0.10, sz)
	await _frames(3)
	_aim_at(look)
	await _seconds(0.6)
	explorer.camera.rotation.x = explorer.look_pitch
	explorer.camera.make_current()
	await _frames(12)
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
