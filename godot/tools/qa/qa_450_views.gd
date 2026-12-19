extends "res://tools/qa/qa_base.gd"

## Piece 450 scratch capture: hero prop stills (close-ups in the work folder,
## in hand in third person, in hand in first person, arrival frames for both
## tools) and the fixed-stand draw/primitives read. Windowed D3D12 1280x720,
## HUD hidden, 12 warm frames. Not guarded and not in the suite; evidence only.

const MEADOW_STAND := [0.0, 28.0]
const MEADOW_AIM := [0.0, 14.0]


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
	await _stand("arrival-blaster", false)
	await _stand("arrival-whisk", true)
	await _in_hand_3p("in-hand-3p-blaster", false)
	await _in_hand_3p("in-hand-3p-whisk", true)
	await _first_person("first-person-blaster", false)
	await _first_person("first-person-whisk", true)
	print("V450_DONE")
	_complete()


func _set_tool(want_whisk: bool) -> void:
	if explorer.using_whisk != want_whisk:
		explorer._switch_tool()
	explorer._apply_view()


func _print_stats() -> void:
	for pair in [["blaster", explorer.held_blaster], ["whisk", explorer.held_whisk]]:
		var label: String = pair[0]
		var root: Node3D = pair[1]
		if root == null:
			print("V450_STATS %s missing" % label)
			continue
		var tris := 0
		var surfaces := 0
		var meshes := 0
		var mats := {}
		var texs := {}
		var bounds := AABB()
		var first := true
		for node in root.find_children("*", "MeshInstance3D", true, false):
			var mi := node as MeshInstance3D
			meshes += 1
			var mesh: Mesh = mi.mesh
			surfaces += mesh.get_surface_count()
			for s in mesh.get_surface_count():
				var arrays: Array = mesh.surface_get_arrays(s)
				var idx: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
				tris += idx.size() / 3 if idx.size() > 0 else (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size() / 3
				var mat: Material = mesh.surface_get_material(s)
				if mat != null:
					mats[mat.get_instance_id()] = true
					if mat is BaseMaterial3D and (mat as BaseMaterial3D).albedo_texture != null:
						var tex: Texture2D = (mat as BaseMaterial3D).albedo_texture
						texs["%dx%d" % [tex.get_width(), tex.get_height()]] = true
			bounds = mesh.get_aabb() if first else bounds.merge(mesh.get_aabb())
			first = false
		var size := bounds.size
		print("V450_STATS %s meshes=%d tris=%d surfaces=%d materials=%d atlases=%d textures=%s bounds=[%.3f..%.3f, %.3f..%.3f, %.3f..%.3f]" % [
			label, meshes, tris, surfaces, mats.size(), texs.size(), str(texs.keys()),
			bounds.position.x, bounds.end.x, bounds.position.y, bounds.end.y, bounds.position.z, bounds.end.z])


func _stand(tag: String, want_whisk: bool) -> void:
	if not await _go("meadow"):
		print("V450_FAIL zone=meadow")
		return
	var hour = game.catalog.zones["meadow"].get("hour_start", "")
	if hour != "":
		game.progress.story["hour"] = hour
	await _seconds(1.4)
	var island = game.island
	var sx: float = float(MEADOW_STAND[0])
	var sz: float = float(MEADOW_STAND[1])
	var ax: float = float(MEADOW_AIM[0])
	var az: float = float(MEADOW_AIM[1])
	var ground: float = island._ground_at(sx, sz)
	explorer.set_active(true)
	explorer.global_position = Vector3(sx, ground + 0.12, sz)
	explorer.velocity = Vector3.ZERO
	explorer.third_person = true
	_set_tool(want_whisk)
	_aim_at(Vector3(ax, island._ground_at(ax, az) + 2.0, az))
	await _seconds(0.7)
	_set_tool(want_whisk)
	explorer.camera.make_current()
	await _frames(12)
	await _capture(tag)
	var cam: Camera3D = explorer.camera
	print("V450_STILL %s child=(%.2f,%.2f) cam=(%.2f,%.2f,%.2f) draws=%d prims=%d objects=%d" % [
		tag, sx, sz, cam.global_position.x, cam.global_position.y, cam.global_position.z,
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME),
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_OBJECTS_IN_FRAME)])
	await _frames(12)
	print("V450_FIXED %s draws=%d prims=%d objects=%d" % [
		tag,
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME),
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_OBJECTS_IN_FRAME)])


func _snap(name: String) -> void:
	var png: String = out_dir.path_join(name + ".png")
	for i in 4:
		await RenderingServer.frame_post_draw
	var result := root.get_texture().get_image().save_png(png)
	if result != OK:
		push_error("snap failed: " + png)
		errors += 1


func _in_hand_3p(tag: String, want_whisk: bool) -> void:
	# Freeze the child where it stands and put the eye camera close to the right hand.
	explorer.set_process(false)
	explorer.set_active(false)
	explorer.body.visible = true
	explorer.held_blaster.visible = not want_whisk
	explorer.held_whisk.visible = want_whisk
	var skel: Skeleton3D = explorer.body_skeleton
	var hand_bone := skel.find_bone("hand.R")
	var hand_pos: Vector3 = skel.global_transform * skel.get_bone_global_pose(hand_bone).origin
	var target := hand_pos + Vector3(0.0, -0.06, -0.16)
	var cam: Camera3D = explorer.camera
	cam.fov = 38.0
	cam.global_transform = Transform3D(Basis.looking_at(target - (hand_pos + Vector3(0.40, 0.22, -0.72)), Vector3.UP),
		hand_pos + Vector3(0.40, 0.22, -0.72))
	cam.make_current()
	await _frames(12)
	await _snap(tag)
	print("V450_STILL %s hand=(%.2f,%.2f,%.2f) cam=(%.2f,%.2f,%.2f)" % [
		tag, hand_pos.x, hand_pos.y, hand_pos.z, cam.global_position.x, cam.global_position.y, cam.global_position.z])
	cam.fov = 70.0
	explorer.set_process(true)
	explorer.set_active(true)
	explorer.third_person = true
	_set_tool(want_whisk)
	await _frames(6)


func _first_person(tag: String, want_whisk: bool) -> void:
	explorer.set_active(true)
	explorer.third_person = false
	explorer._apply_view()
	_set_tool(want_whisk)
	await _seconds(0.5)
	await _frames(12)
	await _capture(tag)
	var cam: Camera3D = explorer.camera
	print("V450_STILL %s cam=(%.2f,%.2f,%.2f) draws=%d prims=%d" % [
		tag, cam.global_position.x, cam.global_position.y, cam.global_position.z,
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)])
	explorer.third_person = true
	explorer._apply_view()
	await _seconds(0.3)
