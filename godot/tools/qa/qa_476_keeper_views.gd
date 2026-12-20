extends "res://tools/qa/qa_base.gd"

## Piece 476 evidence-only capture: the Moss keeper beside the story lantern in
## Meadow, Grove and Hollow, from the child's stand in third person and first
## person, with a hidden-keeper neutral read for draws/primitives/objects and
## the live runtime node read (meshes, surfaces, materials, triangles, bounds).
## Works on the before tree too (no keeper in Grove/Hollow, old spot in
## Meadow): falls back to the lantern-derived stand when no keeper exists.
## Windowed D3D12 1280x720, HUD hidden, 12 warm frames per read. Not guarded
## and not in the suite.
##
## Run: powershell -File tools/qa/windows/qa.ps1 -Out build/qa/476-work/before \
##   -Scenario tools/qa/qa_476_keeper_views.gd

const ZONES := ["meadow", "grove", "hollow"]

var _island: Node3D
var _zone_id := ""
var _spot := Vector3.ZERO
var _aim := Vector3.ZERO
var _stand_tp := Vector3.ZERO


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
	print("V476_ENV adapter=%s api=%s window=%s warm=12 renderer=%s import_dir=%s" % [
		RenderingServer.get_video_adapter_name(), RenderingServer.get_video_adapter_api_version(), str(root.size),
		str(ProjectSettings.get_setting("rendering/renderer/rendering_method", "")),
		str(DirAccess.dir_exists_absolute("res://.godot/imported"))])
	for zone: String in ZONES:
		await _visit_zone(zone)
	print("V476_DONE")
	_complete()


func _visit_zone(zone: String) -> void:
	_zone_id = zone
	if not await _go(zone, true):
		_check(false, "the capture travels to %s" % zone)
		return
	await _seconds(1.4)
	_island = game.island
	var lantern := _island.zone_lantern as Node3D
	if lantern == null:
		_check(false, "%s ZoneLantern exists" % zone)
		return
	var d: Dictionary = _island.definition
	var arch := _vec(d.portals[0].at)
	var spawn := _vec(d.spawn)
	var approach := spawn - arch
	approach.y = 0.0
	approach = approach.normalized()
	var toward_child := -approach
	var side := Vector3(approach.z, 0.0, -approach.x).normalized()
	var keeper := lantern.get_node_or_null("MossKeeper") as Node3D
	var face_dir: Vector3
	if keeper != null:
		_spot = keeper.global_position
		face_dir = keeper.global_transform.basis.z
		face_dir.y = 0.0
		face_dir = face_dir.normalized()
	else:
		_spot = lantern.global_position + side * 1.15 + toward_child * 0.35
		_spot.y = _island._ground_at(_spot.x, _spot.z) + 0.04
		face_dir = (toward_child - side * 0.35).normalized()
	_aim = _spot + Vector3(0, 0.62, 0)
	_stand_tp = Vector3(_spot.x + face_dir.x * 2.5, 0.0, _spot.z + face_dir.z * 2.5)
	_stand_tp.y = _island._ground_at(_stand_tp.x, _stand_tp.z) + 0.10
	print("V476_STAND zone=%s lantern=(%.4f,%.4f,%.4f) keeper=%s spot=(%.4f,%.4f,%.4f) ground_at_spot=%.4f stand=(%.4f,%.4f,%.4f) face_dir=(%.4f,%.4f)" % [
		zone, lantern.global_position.x, lantern.global_position.y, lantern.global_position.z,
		"present" if keeper != null else "absent",
		_spot.x, _spot.y, _spot.z, _island._ground_at(_spot.x, _spot.z),
		_stand_tp.x, _stand_tp.y, _stand_tp.z, face_dir.x, face_dir.z])
	explorer.reduced_motion = false
	explorer.set_active(true)
	if keeper != null:
		_keeper_stats(zone, keeper)
	else:
		print("V476_KEEPER zone=%s present=false meshes=0 surfaces=0 tris=0 materials=0 textured_surfaces=0" % zone)
	var neutral := false
	if keeper != null:
		await _settle_tp()
		keeper.visible = false
		await _frames(12)
		_print_read("moss-neutral-tp", true)
		keeper.visible = true
		await _frames(12)
		neutral = true
	await _shot("moss-tp", true, false, neutral)
	await _shot("moss-fp", false, false, neutral)


func _vec(a: Array) -> Vector3:
	return Vector3(float(a[0]), float(a[1]), float(a[2]))


func _settle_tp() -> void:
	explorer.velocity = Vector3.ZERO
	explorer.set_physics_process(false)
	explorer.global_position = _stand_tp
	explorer.third_person = true
	explorer._apply_view()
	explorer.camera.make_current()
	var last := Vector3(1e9, 1e9, 1e9)
	for settle in 900:
		_aim_at(_aim)
		explorer._update_chase_camera(1.0 / 60.0)
		var now: Vector3 = explorer.camera.global_position
		if now.distance_to(last) < 0.000001:
			break
		last = now
	await _frames(12)
	_aim_at(_aim)
	await _frames(12)


func _shot(tag: String, third_person: bool, neutral_only: bool, has_neutral: bool) -> void:
	var aim: Vector3 = _aim
	if third_person:
		await _settle_tp()
	else:
		explorer.set_physics_process(true)
		explorer.global_position = _stand_tp
		explorer.third_person = false
		explorer._apply_view()
		explorer.camera.make_current()
		await _frames(8)
		explorer.velocity = Vector3.ZERO
		explorer.global_position = _stand_tp
		explorer.set_physics_process(false)
		_aim_at(aim)
		await _frames(12)
		_aim_at(aim)
		await _frames(12)
	if not neutral_only:
		await _capture("%s-%s" % [_zone_id, tag])
	_print_read(tag, third_person)
	explorer.set_physics_process(true)


func _collect(node: Node, acc: Array) -> void:
	for c in node.get_children():
		acc.append(c)
		_collect(c, acc)


func _print_read(tag: String, third_person: bool) -> void:
	var cam: Camera3D = explorer.camera
	var draws := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
	var prims := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)
	var objs := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_OBJECTS_IN_FRAME)
	print("V476_STILL zone=%s %s tp=%s cam=(%.4f,%.4f,%.4f) draws=%d prims=%d objects=%d" % [
		_zone_id, tag, str(third_person), cam.global_position.x, cam.global_position.y, cam.global_position.z,
		draws, prims, objs])


func _keeper_stats(zone: String, keeper: Node3D) -> void:
	var meshes := 0
	var surfaces := 0
	var tris := 0
	var textured := 0
	var mat_names: Array[String] = []
	var box := AABB()
	var has_box := false
	var bodies := 0
	var lights := 0
	var all: Array = []
	_collect(keeper, all)
	for node in all:
		if node is CollisionObject3D:
			bodies += 1
		if node is Light3D:
			lights += 1
		if node is MeshInstance3D:
			var mi := node as MeshInstance3D
			if mi.mesh == null:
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
	print("V476_KEEPER zone=%s present=true root=%s meshes=%d surfaces=%d tris=%d materials=%d textured_surfaces=%d children=%s collision_objects=%d lights=%d bounds_size=(%.3f,%.3f,%.3f) at=(%.2f,%.2f,%.2f) local_y=%.4f basis_z=(%.3f,%.3f,%.3f)" % [
		zone, String(keeper.name), meshes, surfaces, tris, mat_names.size(), textured, str(child_names),
		bodies, lights, box.size.x, box.size.y, box.size.z,
		keeper.global_position.x, keeper.global_position.y, keeper.global_position.z, keeper.position.y,
		keeper.global_transform.basis.z.x, keeper.global_transform.basis.z.y, keeper.global_transform.basis.z.z])
