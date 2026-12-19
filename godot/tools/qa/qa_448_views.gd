extends "res://tools/qa/qa_base.gd"

## Piece 448 scratch capture: child close-ups, arrival, mid-zone, first person,
## and the fixed-stand draw/primitives count. Windowed D3D12 1280x720, HUD hidden,
## 12 warm frames. Not guarded and not in the suite; evidence only.

const MEADOW_STAND := [0.0, 28.0]
const MEADOW_AIM := [0.0, 14.0]
const HOLLOW_STAND := [0.0, 14.0]
const HOLLOW_AIM := [0.0, 22.0]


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
	explorer.third_person = true
	_print_stats()
	await _shot_zone("meadow-arrival", "meadow", MEADOW_STAND, MEADOW_AIM, 2.0, true)
	await _close_ups()
	await _first_person_shot()
	await _shot_zone("hollow-mid", "hollow", HOLLOW_STAND, HOLLOW_AIM, 2.5, false)
	print("V448_DONE")
	_complete()


func _print_stats() -> void:
	var player := explorer.body_player
	var skel := explorer.body_skeleton
	var mesh: MeshInstance3D = null
	for node in explorer.body.find_children("*", "MeshInstance3D", true, false):
		mesh = node as MeshInstance3D
		break
	if mesh == null or mesh.mesh == null:
		print("V448_STATS no mesh")
		return
	var surf := mesh.mesh.get_surface_count()
	var tris := 0
	for s in surf:
		var arrays := mesh.mesh.surface_get_arrays(s)
		var idx: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
		if idx.size() > 0:
			tris += idx.size() / 3
		else:
			tris += (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size() / 3
	var mats := []
	var tex_sizes := []
	for s in surf:
		var mat: Material = mesh.mesh.surface_get_material(s)
		mats.append(mat.get_class() if mat != null else "null")
		if mat is BaseMaterial3D and (mat as BaseMaterial3D).albedo_texture != null:
			var img: Texture2D = (mat as BaseMaterial3D).albedo_texture
			tex_sizes.append("%dx%d" % [img.get_width(), img.get_height()])
	var clips := []
	if player != null:
		for anim in player.get_animation_list():
			clips.append(String(anim))
	var bones := []
	if skel != null:
		for i in skel.get_bone_count():
			bones.append(skel.get_bone_name(i))
	var bounds := mesh.mesh.get_aabb()
	print("V448_STATS tris=%d surfaces=%d materials=%s textures=%s bones=%d clips=%d height=%.3f sole_y=%.3f" % [
		tris, surf, str(mats), str(tex_sizes), bones.size(), clips.size(), bounds.end.y, bounds.position.y])
	print("V448_BONES %s" % ",".join(bones))
	print("V448_CLIPS %s" % ",".join(clips))


func _shot_zone(tag: String, zone: String, stand: Array, aim: Array, aim_y: float, count_draws: bool) -> void:
	if not await _go(zone):
		print("V448_FAIL zone=%s" % zone)
		return
	var hour = game.catalog.zones[zone].get("hour_start", "")
	if hour != "":
		game.progress.story["hour"] = hour
	await _seconds(1.4)
	var island = game.island
	var sx: float = float(stand[0])
	var sz: float = float(stand[1])
	var ax: float = float(aim[0])
	var az: float = float(aim[1])
	var ground: float = island._ground_at(sx, sz)
	explorer.set_active(true)
	explorer.global_position = Vector3(sx, ground + 0.12, sz)
	explorer.velocity = Vector3.ZERO
	explorer.third_person = true
	_aim_at(Vector3(ax, island._ground_at(ax, az) + aim_y, az))
	await _seconds(0.7)
	explorer.camera.make_current()
	await _frames(12)
	await _capture(tag)
	var cam: Camera3D = explorer.camera
	print("V448_STILL %s child=(%.2f,%.2f) cam=(%.2f,%.2f,%.2f) draws=%d prims=%d host=[%s]" % [
		tag, sx, sz, cam.global_position.x, cam.global_position.y, cam.global_position.z,
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME),
		host_load_text()])
	if count_draws:
		# Repeat the same stand for a second read, so the number is stable.
		await _frames(12)
		print("V448_FIXED %s draws=%d prims=%d meshes=%d" % [
			tag,
			RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),
			RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME),
			RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_OBJECTS_IN_FRAME)])


func _close_ups() -> void:
	# Freeze the child at the Meadow stand and orbit a plain camera around it.
	var at: Vector3 = explorer.global_position
	explorer.set_active(false)
	# set_active only stops input; stop _process too or the chase camera
	# overwrites our close-up camera transform every frame.
	explorer.set_process(false)
	# set_active(false) hides the body through _apply_view(); a close-up needs it shown.
	explorer.body.visible = true
	var cam: Camera3D = explorer.camera
	cam.fov = 42.0
	var target := at + Vector3(0.0, 0.92, 0.0)
	# The child faces -Z when rotation.y is 0 (toward the arch), so the front is at -Z.
	var views := [
		["closeup-front", Vector3(0.0, 1.05, -2.05)],
		["closeup-three-quarter", Vector3(-1.45, 1.22, -1.45)],
		["closeup-back", Vector3(0.0, 1.05, 2.20)],
	]
	for row: Array in views:
		var tag: String = str(row[0])
		var off: Vector3 = row[1]
		var pos := at + off
		cam.global_transform = Transform3D(Basis.looking_at(target - pos, Vector3.UP), pos)
		cam.make_current()
		await _frames(12)
		await _snap(tag)
		print("V448_STILL %s cam=(%.2f,%.2f,%.2f) draws=%d prims=%d" % [
			tag, pos.x, pos.y, pos.z,
			RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),
			RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)])
	cam.fov = 70.0
	explorer.set_process(true)
	explorer.set_active(true)


func _snap(name: String) -> void:
	# Raw engine grab: qa_base._capture() calls _ensure_playing(), which
	# reactivates the explorer and hands the camera back to the chase rig.
	var png: String = out_dir.path_join(name + ".png")
	for i in 4:
		await RenderingServer.frame_post_draw
	var result := root.get_texture().get_image().save_png(png)
	if result != OK:
		push_error("snap failed: " + png)
		errors += 1


func _first_person_shot() -> void:
	# Same Meadow stand, switched to first person with the tool up.
	explorer.set_active(true)
	explorer.third_person = false
	explorer._apply_view()
	Input.action_press("forward")
	await _seconds(0.6)
	Input.action_release("forward")
	await _seconds(0.35)
	await _frames(12)
	await _capture("first-person")
	var cam: Camera3D = explorer.camera
	print("V448_STILL first-person cam=(%.2f,%.2f,%.2f) draws=%d prims=%d" % [
		cam.global_position.x, cam.global_position.y, cam.global_position.z,
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)])
	explorer.third_person = true
	explorer._apply_view()
	await _seconds(0.3)
