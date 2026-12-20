extends "res://tools/qa/qa_base.gd"

## Piece 474 evidence-only capture: the Moss keeper presence beside the Meadow
## zone lantern, from the child's stand in third person and first person, with
## a fixed camera, a hidden-keeper neutral read for draws/primitives/objects
## and the live runtime node read (meshes, surfaces, materials, triangles,
## bounds). Windowed D3D12 1280x720, HUD hidden, 12 warm frames per read.
## Not guarded and not in the suite.
##
## Run: powershell -File tools/qa/windows/qa.ps1 -Out build/qa/474-work/before \
##   -Scenario tools/qa/qa_474_moss_views.gd

var _island: Node3D
var _lantern: Node3D
var _spot := Vector3.ZERO
var _face_dir := Vector3(0, 0, 1)
var _stand_tp := Vector3.ZERO
var _stand_approach := Vector3.ZERO
var _stand_side := Vector3.ZERO
var _aim_at_point := Vector3.ZERO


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
	print("V474_ENV adapter=%s api=%s window=%s warm=12 renderer=%s import_dir=%s" % [
		RenderingServer.get_video_adapter_name(), RenderingServer.get_video_adapter_api_version(), str(root.size),
		str(ProjectSettings.get_setting("rendering/renderer/rendering_method", "")),
		str(DirAccess.dir_exists_absolute("res://.godot/imported"))])
	if not await _go("meadow", true):
		_check(false, "the capture travels to meadow")
		return
	await _seconds(1.4)
	_island = game.island
	_lantern = _island.zone_lantern as Node3D
	if _lantern == null:
		_check(false, "Meadow ZoneLantern exists")
		return
	var d: Dictionary = _island.definition
	var arch := _vec(d.portals[0].at)
	var spawn := _vec(d.spawn)
	var approach := spawn - arch
	approach.y = 0.0
	approach = approach.normalized()
	var toward_child := -approach
	var side := Vector3(approach.z, 0.0, -approach.x).normalized()
	_spot = _lantern.global_position + side * 1.15 + toward_child * 0.35
	_spot.y = _island._ground_at(_spot.x, _spot.z) + 0.04
	_face_dir = (toward_child - side * 0.35).normalized()
	_aim_at_point = _spot + Vector3(0, 0.62, 0)
	_stand_tp = _ground_stand(_spot + _face_dir * 2.5)
	_stand_approach = _ground_stand(_spot + _face_dir * 4.2)
	_stand_side = _ground_stand(_spot + _face_dir.rotated(Vector3.UP, 0.75) * 2.5)
	var keeper := _lantern.get_node_or_null("MossKeeper") as Node3D
	if keeper != null:
		_aim_at_point = keeper.global_position + Vector3(0, 0.62, 0)
	print("V474_STAND lantern=(%.2f,%.2f,%.2f) spot=(%.2f,%.2f,%.2f) keeper=%s aim=(%.2f,%.2f,%.2f)" % [
		_lantern.global_position.x, _lantern.global_position.y, _lantern.global_position.z,
		_spot.x, _spot.y, _spot.z, "present" if keeper != null else "absent",
		_aim_at_point.x, _aim_at_point.y, _aim_at_point.z])
	explorer.reduced_motion = false
	explorer.set_active(true)
	if keeper != null:
		_keeper_stats(keeper)
	else:
		print("V474_KEEPER_RUNTIME present=false meshes=0 surfaces=0 tris=0 materials=0 textured_surfaces=0")
	# Neutral read: the same fixed stand and camera with the keeper hidden.
	var neutral := false
	if keeper != null:
		keeper.visible = false
		neutral = true
		await _frames(12)
		await _shot("moss-neutral-tp", true, true, false)
		keeper.visible = true
		await _frames(12)
	await _shot("moss-tp", true, false, neutral)
	await _shot("moss-fp", false, false, neutral)
	await _shot("moss-approach-tp", true, false, neutral, _stand_approach, 0.75)
	await _shot("moss-side-tp", true, false, neutral, _stand_side, 0.55)
	print("V474_DONE")
	_complete()


func _vec(a: Array) -> Vector3:
	return Vector3(float(a[0]), float(a[1]), float(a[2]))


func _ground_stand(at: Vector3) -> Vector3:
	return Vector3(at.x, _island._ground_at(at.x, at.z) + 0.10, at.z)


func _shot(tag: String, third_person: bool, neutral_only: bool, has_neutral: bool,
		stand_override: Variant = null, aim_lift := -1.0) -> void:
	var stand: Vector3 = _stand_tp if stand_override == null else stand_override
	var aim: Vector3 = _aim_at_point
	if aim_lift >= 0.0:
		aim = _spot + Vector3(0, aim_lift, 0)
	explorer.velocity = Vector3.ZERO
	if third_person:
		explorer.set_physics_process(false)
		explorer.global_position = stand
		explorer.third_person = true
		explorer._apply_view()
		explorer.camera.make_current()
		var last := Vector3(1e9, 1e9, 1e9)
		for settle in 900:
			_aim_at(aim)
			explorer._update_chase_camera(1.0 / 60.0)
			var now: Vector3 = explorer.camera.global_position
			if now.distance_to(last) < 0.000001:
				break
			last = now
		await _frames(12)
		_aim_at(aim)
		await _frames(12)
	else:
		explorer.set_physics_process(true)
		explorer.global_position = stand
		explorer.third_person = false
		explorer._apply_view()
		explorer.camera.make_current()
		await _frames(8)
		explorer.velocity = Vector3.ZERO
		explorer.global_position = stand
		explorer.set_physics_process(false)
		_aim_at(aim)
		await _frames(12)
		_aim_at(aim)
		await _frames(12)
	if not neutral_only:
		await _capture(tag)
	_print_read(tag, third_person)
	explorer.set_physics_process(true)


func _print_read(tag: String, third_person: bool) -> void:
	var cam: Camera3D = explorer.camera
	var draws := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
	var prims := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)
	var objs := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_OBJECTS_IN_FRAME)
	print("V474_STILL %s tp=%s cam=(%.4f,%.4f,%.4f) draws=%d prims=%d objects=%d" % [
		tag, str(third_person), cam.global_position.x, cam.global_position.y, cam.global_position.z,
		draws, prims, objs])


func _keeper_stats(keeper: Node3D) -> void:
	var meshes := 0
	var surfaces := 0
	var tris := 0
	var textured := 0
	var mat_names: Array[String] = []
	var box := AABB()
	var has_box := false
	for node in keeper.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		if mi == null or mi.mesh == null:
			continue
		meshes += 1
		surfaces += mi.mesh.get_surface_count()
		tris += mi.mesh.get_faces().size() / 3
		for s in mi.mesh.get_surface_count():
			var mat = mi.mesh.surface_get_material(s)
			if mat != null:
				var nm := String(mat.resource_name)
				if not mat_names.has(nm):
					mat_names.append(nm)
				if mat is BaseMaterial3D and (mat as BaseMaterial3D).albedo_texture != null:
					textured += 1
		var wb: AABB = mi.global_transform * mi.get_aabb()
		if not has_box:
			box = wb
			has_box = true
		else:
			box = box.merge(wb)
	var child_names: Array[String] = []
	for c in keeper.get_children():
		child_names.append(String(c.name))
	print("V474_KEEPER_RUNTIME present=true root=%s meshes=%d surfaces=%d tris=%d materials=%d textured_surfaces=%d children=%s bounds_size=(%.3f,%.3f,%.3f) at=(%.2f,%.2f,%.2f)" % [
		String(keeper.name), meshes, surfaces, tris, mat_names.size(), textured, str(child_names),
		box.size.x, box.size.y, box.size.z, keeper.global_position.x, keeper.global_position.y, keeper.global_position.z])
