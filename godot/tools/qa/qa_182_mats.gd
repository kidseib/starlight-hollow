extends "res://tools/qa/qa_base.gd"

## Piece 182: per-material first-draw cost. The turn the fill probe makes (22 px
## of mouse motion, at the live look gain the shipped tree uses) is injected, and
## the game's own camera is read before and after it, so the set of meshes the
## turn newly draws is the set the child's view really adds (piece 252). Each of
## those materials is then drawn once, alone, in front of the child, with a
## control frame either side, and the frame delta is that material's first-draw
## cost.

const TURN_PX := 22.0
## The true turn view adds tens of new materials, not hundreds: 20 at 1920x1080
## and 31 at 1152x648 on this machine, so this cap does not truncate the set.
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


## The yaw and pitch of a view's forward axis, in radians. A camera looks down
## its own -Z, so yaw 0 faces -Z and a positive pitch looks up.
func _view_yaw(basis: Basis) -> float:
	var forward := -basis.z
	return atan2(-forward.x, -forward.z)


func _view_pitch(basis: Basis) -> float:
	return asin(clampf((-basis.z).y, -1.0, 1.0))


## A camera with the live view's lens, so a frustum test sees what the child sees.
func _view_camera() -> Camera3D:
	var camera := Camera3D.new()
	camera.fov = explorer.camera.fov
	camera.near = explorer.camera.near
	camera.far = explorer.camera.far
	camera.cull_mask = explorer.camera.cull_mask
	root.add_child(camera)
	return camera


## Meshes the turn view draws that the control view does not, and how many
## materials that adds.
func _scan(turn_camera: Camera3D, control_camera: Camera3D) -> Dictionary:
	var found: Array[Dictionary] = []
	var seen: Dictionary = {}
	var meshes := 0
	var in_turn := 0
	for node: Node in game.find_children("*", "MeshInstance3D", true, false):
		var item := node as MeshInstance3D
		if item == null or not item.is_visible_in_tree() or item.mesh == null:
			continue
		meshes += 1
		if not _in_view(turn_camera, item):
			continue
		in_turn += 1
		if _in_view(control_camera, item):
			continue
		var material := _mat_of(item)
		if material == null:
			continue
		var rid := material.get_rid()
		if seen.has(rid):
			continue
		seen[rid] = true
		found.append({"material": material, "mesh": item.mesh, "node": item})
	return {"meshes": meshes, "in_turn": in_turn, "found": found}


func _candidates() -> Array[Dictionary]:
	## The materials the view draws after a real 22 px turn and did not draw
	## before it. Both views are the game's own camera: the turn is injected
	## through `Input.parse_input_event`, the same path `qa_first_five` turns
	## with, and the camera is read after the physics frame that applies it.
	##
	## The old code built its own camera from absolute world -Z, so it sat 36
	## degrees from the view the turn shows, ignored the child's yaw, and turned
	## the wrong way (audit 251, piece 252).
	await _ensure_look_gain()
	var gain: float = _aim_gain()
	var was_armed: bool = explorer.qa_look_input
	explorer.qa_look_input = true
	var control: Transform3D = explorer.camera.global_transform
	var before_yaw: float = explorer.rotation.y
	var before_pitch: float = explorer.look_pitch
	var before_lead: float = explorer.camera_lead_yaw
	_mouse_move(TURN_PX, 0.0)
	for i in 8:
		await physics_frame
		if not is_equal_approx(explorer.rotation.y, before_yaw):
			break
	await _frames(2)
	var turned: Transform3D = explorer.camera.global_transform
	var turned_yaw := wrapf(explorer.rotation.y - before_yaw, -PI, PI)
	# Put her view back the way the measurement found it.
	explorer.rotation.y = before_yaw
	explorer.look_pitch = before_pitch
	explorer.camera_lead_yaw = before_lead
	explorer.qa_look_input = was_armed
	print("MATS182 TURN px=%.1f expect=%.6f measured=%.6f window_scale=%.4f gain=%.6f sensitivity=%.2f" % [
		TURN_PX, -TURN_PX * gain, turned_yaw, look_window_scale(), gain, explorer.sensitivity,
	])
	var look_camera := _view_camera()
	look_camera.global_transform = turned
	var control_camera := _view_camera()
	control_camera.global_transform = control
	# The yaw and pitch the scan aims at, beside the yaw and pitch the view the
	# game shows is at. They are the same camera, so `d_deg` is 0 by
	# construction: the reading shows the turn did not lose the aim (piece 252).
	# `pos_delta` proves the two views differ by a turn and not by the chase
	# camera still walking to its spot.
	print("MATS182 AIM yaw=%.4f pitch=%.4f view_yaw=%.4f view_pitch=%.4f d_deg=%.4f explorer_yaw=%.4f look_pitch=%.4f control_yaw=%.4f turn_deg=%.4f pos_delta=%.4f" % [
		_view_yaw(look_camera.global_transform.basis), _view_pitch(look_camera.global_transform.basis),
		_view_yaw(turned.basis), _view_pitch(turned.basis),
		rad_to_deg(wrapf(_view_yaw(look_camera.global_transform.basis) - _view_yaw(turned.basis), -PI, PI)),
		before_yaw, explorer.look_pitch, _view_yaw(control.basis), rad_to_deg(turned_yaw),
		control.origin.distance_to(turned.origin),
	])
	var scan := _scan(look_camera, control_camera)
	print("MATS182 SCAN meshes=%d in_turn_view=%d new_materials=%d" % [
		scan.meshes, scan.in_turn, (scan.found as Array).size(),
	])
	# Diagnostic (piece 252): the control view read one frame after the yaw goes
	# back has the right basis but the turned camera position, because the chase
	# camera orbits the head. Counting against it shows whether the count comes
	# from the camera settling rather than from the turn. Audit 251 counted the
	# turn twice and got 6 at 1920 and 21 from a basis turned by the yaw delta.
	await _frames(1)
	var late_camera := _view_camera()
	late_camera.global_transform = explorer.camera.global_transform
	var late := _scan(look_camera, late_camera)
	print("MATS182 LATE late_yaw=%.4f late_camera_moved=%.4f new_against_late=%d" % [
		_view_yaw(late_camera.global_transform.basis),
		late_camera.global_transform.origin.distance_to(turned.origin),
		(late.found as Array).size(),
	])
	late_camera.queue_free()
	look_camera.queue_free()
	control_camera.queue_free()
	var list: Array[Dictionary] = []
	for entry: Dictionary in scan.found:
		list.append(entry)
	return list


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
	await _frames(4)
	var list: Array[Dictionary] = await _candidates()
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
