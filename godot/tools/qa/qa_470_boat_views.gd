extends "res://tools/qa/qa_base.gd"

## Piece 470 evidence-only capture: the two Paper Boat finds (Words ordinary,
## Hollow moonlit) from the child's stand in third person and first person,
## with a fixed camera, a hidden-boat neutral read for draws/primitives/objects
## and the live runtime node read (meshes, surfaces, materials, triangles,
## bounds). Windowed D3D12 1280x720, HUD hidden, 12 warm frames per read.
## Not guarded and not in the suite.
##
## Run: powershell -File tools/qa/windows/qa.ps1 -Out build/qa/470-work/before \
##   -Scenario tools/qa/qa_470_boat_views.gd

const FINDS := {
	"words": {"id": "words-paper-boat", "away": Vector3(-3.2, 0.0, 2.5), "dist": 2.6},
	"hollow": {"id": "hollow-paper-boat", "away": Vector3(-30.0, 0.0, -22.0), "dist": 2.6},
}

var _island: Node3D
var _stand_at := Vector3.ZERO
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
	print("V470_ENV adapter=%s api=%s window=%s warm=12 renderer=%s import_dir=%s" % [
		RenderingServer.get_video_adapter_name(), RenderingServer.get_video_adapter_api_version(), str(root.size),
		str(ProjectSettings.get_setting("rendering/renderer/rendering_method", "")),
		str(DirAccess.dir_exists_absolute("res://.godot/imported"))])
	game.island.unlock_hollow()
	game.progress.stars["words"] = true
	game.progress.stars["hollow"] = true
	game.progress.write()
	await _frames(6)
	for zone: String in ["words", "hollow"]:
		await _zone(zone)
	print("V470_DONE")
	_complete()


func _zone(zone: String) -> void:
	var spec: Dictionary = FINDS[zone]
	if not await _go(zone, true):
		_check(false, "the capture travels to %s" % zone)
		return
	await _seconds(1.4)
	_island = game.island
	var treasure := _island.secrets.get(str(spec.id)) as Node3D
	if treasure == null:
		_check(false, "%s find exists in %s" % [str(spec.id), zone])
		return
	var away: Vector3 = spec.away
	away.y = 0.0
	away = away.normalized() * float(spec.dist)
	_stand_at = Vector3(treasure.global_position.x + away.x, 0.0, treasure.global_position.z + away.z)
	_stand_at.y = _island._ground_at(_stand_at.x, _stand_at.z) + 0.10
	_aim_at_point = treasure.global_position + Vector3(0, 0.06, 0)
	explorer.reduced_motion = false
	explorer.set_active(true)
	_boat_stats(zone, treasure)
	print("V470_STAND zone=%s boat=(%.2f,%.2f,%.2f) stand=(%.2f,%.2f,%.2f) aim=(%.2f,%.2f,%.2f)" % [
		zone, treasure.global_position.x, treasure.global_position.y, treasure.global_position.z,
		_stand_at.x, _stand_at.y, _stand_at.z, _aim_at_point.x, _aim_at_point.y, _aim_at_point.z])
	# Neutral read: the same fixed stand and camera with the find hidden.
	treasure.visible = false
	_island.secrets.erase(str(spec.id))
	await _frames(12)
	await _shot(zone + "-neutral-tp", true, true)
	treasure.visible = true
	_island.secrets[str(spec.id)] = treasure
	await _frames(12)
	await _shot(zone + "-tp", true, false)
	await _shot(zone + "-fp", false, false)


func _shot(tag: String, third_person: bool, neutral_only: bool) -> void:
	explorer.velocity = Vector3.ZERO
	if third_person:
		explorer.set_physics_process(false)
		explorer.global_position = _stand_at
		explorer.third_person = true
		explorer._apply_view()
		explorer.camera.make_current()
		var last := Vector3(1e9, 1e9, 1e9)
		for settle in 900:
			_aim_at(_aim_at_point)
			explorer._update_chase_camera(1.0 / 60.0)
			var now: Vector3 = explorer.camera.global_position
			if now.distance_to(last) < 0.000001:
				break
			last = now
		await _frames(12)
		_aim_at(_aim_at_point)
		await _frames(12)
	else:
		explorer.set_physics_process(true)
		explorer.global_position = _stand_at
		explorer.third_person = false
		explorer._apply_view()
		explorer.camera.make_current()
		await _frames(8)
		explorer.velocity = Vector3.ZERO
		explorer.global_position = _stand_at
		explorer.set_physics_process(false)
		_aim_at(_aim_at_point)
		await _frames(12)
		_aim_at(_aim_at_point)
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
	print("V470_STILL %s tp=%s cam=(%.4f,%.4f,%.4f) draws=%d prims=%d objects=%d" % [
		tag, str(third_person), cam.global_position.x, cam.global_position.y, cam.global_position.z,
		draws, prims, objs])


func _boat_stats(zone: String, treasure: Node3D) -> void:
	var meshes := 0
	var surfaces := 0
	var tris := 0
	var textured := 0
	var mat_names: Array[String] = []
	var box := AABB()
	var has_box := false
	for node in treasure.find_children("*", "MeshInstance3D", true, false):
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
	var root_names: Array[String] = []
	for c in treasure.get_children():
		root_names.append(String(c.name))
	print("V470_BOAT_RUNTIME zone=%s meshes=%d surfaces=%d tris=%d materials=%d textured_surfaces=%d children=%s bounds_size=(%.3f,%.3f,%.3f)" % [
		zone, meshes, surfaces, tris, mat_names.size(), textured, str(root_names),
		box.size.x, box.size.y, box.size.z])
