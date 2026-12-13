extends "res://tools/qa/qa_base.gd"

## Piece 182: per-material first-draw cost. The turn the fill probe makes (22 px
## of mouse motion, at the live look gain the shipped tree uses) is measured
## against a second camera at the child's eye, so the set of meshes the turn
## newly draws can be worked out without turning anything. Each of those
## materials is then drawn once, alone, in front of the child, with a control
## frame either side, and the frame delta is that material's first-draw cost.

const TURN_PX := 22.0
const MAX_CANDIDATES := 60


func _mat_of(mesh_instance: MeshInstance3D) -> Material:
	var material: Material = mesh_instance.material_override
	if material == null and mesh_instance.mesh != null and mesh_instance.mesh.get_surface_count() > 0:
		material = mesh_instance.mesh.surface_get_material(0)
	return material


func _in_view(camera: Camera3D, item: MeshInstance3D) -> bool:
	# A mesh's AABB is in its own local space; the frustum test needs the world
	# point. Reading the raw centre tested a spot near the world origin instead of
	# the mesh, which is why this probe found no candidates at all (piece 250).
	return camera.is_position_in_frustum(item.global_transform * item.get_aabb().get_center())


func _candidates() -> Array[Dictionary]:
	## Meshes the turned view draws that the control view does not.
	var look_camera := Camera3D.new()
	look_camera.fov = explorer.camera.fov
	look_camera.near = explorer.camera.near
	look_camera.far = explorer.camera.far
	look_camera.cull_mask = explorer.camera.cull_mask
	root.add_child(look_camera)
	var eye: Vector3 = explorer.camera.global_position
	look_camera.global_position = eye
	# The angle 22 injected WINDOW pixels really turn: the canvas gain divided by
	# the window's stretch scale, because Godot scales an injected pixel before
	# `Explorer._input` sees it (piece 250).
	var scale := look_window_scale()
	var gain: float = explorer.look_gain_per_pixel() / scale
	var angle: float = TURN_PX * gain
	# The explorer looks down -Z at yaw 0, so the turned view is this way, not
	# the `+sin/+cos` that faced the camera backwards over the child's shoulder.
	look_camera.look_at(eye + Vector3(-sin(angle), 0.0, -cos(angle)), Vector3.UP)
	print("MATS182 TURN px=%.1f expect=%.6f window_scale=%.4f canvas_gain=%.6f" % [
		TURN_PX, angle, scale, explorer.look_gain_per_pixel(),
	])
	var found: Array[Dictionary] = []
	var seen: Dictionary = {}
	var meshes := 0
	var in_turn := 0
	for node: Node in game.find_children("*", "MeshInstance3D", true, false):
		var item := node as MeshInstance3D
		if item == null or not item.is_visible_in_tree() or item.mesh == null:
			continue
		meshes += 1
		if not _in_view(look_camera, item):
			continue
		in_turn += 1
		if _in_view(explorer.camera, item):
			continue
		var material := _mat_of(item)
		if material == null:
			continue
		var rid := material.get_rid()
		if seen.has(rid):
			continue
		seen[rid] = true
		found.append({"material": material, "mesh": item.mesh, "node": item})
	print("MATS182 SCAN meshes=%d in_turn_view=%d new_materials=%d" % [meshes, in_turn, found.size()])
	look_camera.queue_free()
	return found


func _time_frame() -> float:
	var last := Time.get_ticks_usec()
	await RenderingServer.frame_post_draw
	return float(Time.get_ticks_usec() - last) / 1000.0


func _scenario() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	var waited := 0
	while waited < 1600 and not (is_instance_valid(explorer) and explorer.active):
		await physics_frame
		waited += 1
	_check(is_instance_valid(explorer) and explorer.active, "Control arrives")
	print("MATS182 LOOK_GAIN per_px=%.6f canvas=%.6f step=%.4f sensitivity=%.2f" % [
		explorer.look_gain_per_pixel() / look_window_scale(), explorer.look_gain_per_pixel(),
		Explorer.LOOK_STEP, explorer.sensitivity,
	])
	await _frames(4)
	var list := _candidates()
	print("MATS182 candidates=%d" % list.size())
	_check(not list.is_empty(), "The turn brings new material into view")
	# One probe prop in front of the child. A surface override with the same
	# material object on a simple quad builds the same shader variant, so this is
	# the same pipeline the real prop pays for.
	var probe := MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2(0.55, 0.3)
	probe.mesh = quad
	probe.visible = false
	explorer.camera.add_child(probe)
	probe.position = Vector3(0, 0, -1.2)
	var floor_ms := 0.0
	var controls := 0
	for i in 6:
		probe.visible = false
		await RenderingServer.frame_post_draw
		var base := await _time_frame()
		floor_ms += base
		controls += 1
	floor_ms /= float(maxi(controls, 1))
	print("MATS182 floor_ms=%.2f" % floor_ms)
	var total := 0.0
	var counted := 0
	for entry: Dictionary in list.slice(0, MAX_CANDIDATES):
		var material: Material = entry.material
		probe.visible = false
		await RenderingServer.frame_post_draw
		var before := await _time_frame()
		probe.material_override = material
		probe.visible = true
		await RenderingServer.frame_post_draw
		var with_material := await _time_frame()
		probe.visible = false
		probe.material_override = null
		var rid := material.get_rid()
		var label := material.get_class()
		if material is ShaderMaterial:
			var shader: Shader = (material as ShaderMaterial).shader
			label = "shader:" + (shader.resource_path.get_file() if shader != null else "?")
		print("MATS182_COST rid=%s cost=%.1f base=%.1f with=%.1f %s node=%s" % [
			str(rid), with_material - before, before, with_material, label, str((entry.node as Node).name),
		])
		total += maxf(with_material - before, 0.0)
		counted += 1
	print("MATS182_TOTAL materials=%d sum_cost=%.1f mean=%.1f" % [
		counted, total, total / float(maxi(counted, 1)),
	])
	_check(counted > 0, "At least one material was timed")
