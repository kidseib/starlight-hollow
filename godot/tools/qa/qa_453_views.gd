extends "res://tools/qa/qa_base.gd"

## Piece 453 scratch capture: Mossy Puff before/after stills (close front,
## three-quarter, in-zone at the rescue spot, one first-person frame) and the
## fixed-stand draw/primitives read at the rescue spot. Windowed D3D12
## 1280x720, HUD hidden, 12 warm frames. Not guarded and not in the suite;
## evidence only. Run once on the old mossy_alpha10.glb into before/ and once
## on the new one into after/.
##
## Run: godot --path godot --script res://tools/qa/qa_453_views.gd -- <out dir>

const STAND := Vector2(-7.8, 21.3)
const MOSSY := Vector2(-7.8, 18.0)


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
	print("V453_ENV adapter=%s api=%s window=%s" % [
		RenderingServer.get_video_adapter_name(), RenderingServer.get_video_adapter_api_version(), str(root.size)])
	await _rescue_spot()
	await _closeups()
	# Model read from the live Meadow creature.
	var creature = game.get("mossy_creature")
	if creature != null and creature.body != null:
		var mesh: Mesh = creature.body.mesh
		var tris := 0
		var surfaces := mesh.get_surface_count()
		var mats := {}
		var textured := 0
		for s in surfaces:
			var idx: PackedInt32Array = mesh.surface_get_arrays(s)[Mesh.ARRAY_INDEX]
			tris += idx.size() / 3 if idx.size() > 0 else (mesh.surface_get_arrays(s)[Mesh.ARRAY_VERTEX] as PackedVector3Array).size() / 3
			var mat: Material = mesh.surface_get_material(s)
			if mat != null:
				mats[mat.get_instance_id()] = true
				if mat is BaseMaterial3D and (mat as BaseMaterial3D).albedo_texture != null:
					textured += 1
		var aabb: AABB = mesh.get_aabb()
		var nodes := 0
		for node in creature.find_children("*", "MeshInstance3D", true, false):
			if (node as MeshInstance3D).mesh != null and (node as MeshInstance3D).mesh.resource_path.contains("mossy"):
				nodes += 1
		print("V453_MODEL mossy_nodes=%d tris=%d surfaces=%d materials=%d textured_surfaces=%d override=%s aabb=%.3f x %.3f x %.3f at y=%.3f" % [
			nodes, tris, surfaces, mats.size(), textured, str(creature.body.material_override),
			aabb.size.x, aabb.size.y, aabb.size.z, aabb.position.y])
	print("V453_DONE")
	_complete()


func _closeups() -> void:
	# Clean close-ups on the Meadow grass beside the path, same sun and tone
	# mapping as the in-zone frames: a scratch mossy rig with no vines.
	var stage := Node3D.new()
	stage.name = "V453Stage"
	var island = game.island
	var sx := -12.0
	var sz := 24.5
	var gy: float = island._ground_at(sx, sz)
	stage.position = Vector3(sx, gy, sz)
	root.add_child(stage)
	var c := StorybookCreature.new()
	stage.add_child(c)
	c.setup("mossy")
	c.rotation.y = 0.0
	c.set_mood(StorybookCreature.Mood.HAPPY)
	var cam := Camera3D.new()
	stage.add_child(cam)
	cam.fov = 30.0
	cam.current = true
	explorer.set_process(false)
	await _frames(16)
	var focus := stage.position + Vector3(0.0, 0.58, 0.0)
	# Close front.
	cam.look_at_from_position(stage.position + Vector3(0.0, 0.64, 2.55), focus, Vector3.UP)
	await _frames(12)
	await _snap("close-front")
	# Three-quarter.
	cam.look_at_from_position(stage.position + Vector3(1.35, 0.86, 2.15), focus, Vector3.UP)
	await _frames(12)
	await _snap("three-quarter")
	stage.queue_free()
	explorer.set_process(true)
	explorer.camera.make_current()
	explorer.third_person = true
	explorer._apply_view()
	await _frames(4)


func _rescue_spot() -> void:
	if not await _go("meadow"):
		print("V453_FAIL zone=meadow")
		return
	var hour = game.catalog.zones["meadow"].get("hour_start", "")
	if hour != "":
		game.progress.story["hour"] = hour
	await _seconds(1.4)
	var island = game.island
	var sx: float = STAND.x
	var sz: float = STAND.y
	var g: float = island._ground_at(sx, sz)
	var mg: float = island._ground_at(MOSSY.x, MOSSY.y)
	var target := Vector3(MOSSY.x, mg + 0.62, MOSSY.y)
	explorer.set_active(true)
	explorer.global_position = Vector3(sx, g + 0.12, sz)
	explorer.velocity = Vector3.ZERO
	explorer.third_person = true
	explorer._apply_view()
	_aim_at(target)
	await _seconds(0.7)
	_aim_at(target)
	explorer.camera.make_current()
	await _frames(12)
	await _capture("in-zone")
	var cam: Camera3D = explorer.camera
	print("V453_STILL in-zone explorer=(%.2f,%.2f) mossy=(%.2f,%.2f) cam=(%.2f,%.2f,%.2f) draws=%d prims=%d objects=%d" % [
		sx, sz, MOSSY.x, MOSSY.y, cam.global_position.x, cam.global_position.y, cam.global_position.z,
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME),
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_OBJECTS_IN_FRAME)])
	await _frames(12)
	_aim_at(target)
	await _frames(12)
	print("V453_FIXED in-zone draws=%d prims=%d objects=%d" % [
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME),
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_OBJECTS_IN_FRAME)])
	# First-person frame at the same spot.
	explorer.set_active(true)
	explorer.third_person = false
	explorer._apply_view()
	_aim_at(target)
	await _seconds(0.5)
	_aim_at(target)
	await _frames(12)
	await _capture("first-person")
	cam = explorer.camera
	print("V453_STILL first-person cam=(%.2f,%.2f,%.2f) draws=%d prims=%d" % [
		cam.global_position.x, cam.global_position.y, cam.global_position.z,
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)])
	await _frames(12)
	print("V453_FIXED first-person draws=%d prims=%d" % [
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)])
	explorer.third_person = true
	explorer._apply_view()
	await _seconds(0.3)


func _snap(tag: String) -> void:
	var png: String = out_dir.path_join(tag + ".png")
	for i in 4:
		await RenderingServer.frame_post_draw
	var result := root.get_texture().get_image().save_png(png)
	if result != OK:
		push_error("snap failed: " + png)
		errors += 1
