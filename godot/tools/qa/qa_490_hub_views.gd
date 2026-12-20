extends "res://tools/qa/qa_base.gd"

## Piece 490 evidence-only capture: where the game loads the child into the
## Sunbeam Meadow hub, a 360 set of stills (every 30 degrees, 12 stills) in
## third person and the same in first person, one still a few steps back, and
## the measured read of the six land arches from that load-in point.
## Windowed D3D12 1280x720, HUD hidden. Not guarded and not in the suite.
##
##   qa.ps1 -Out build/qa/490/hub-views -Scenario tools/qa/qa_490_hub_views.gd
##   (with STARLIGHT_QA_NO_MERGE=1 in the shell for the unmerged read)

const WIDTH := 1280
const HEIGHT := 720


func _scenario() -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	root.size = Vector2i(WIDTH, HEIGHT)
	await _skip_cinematic()
	await _wait_control()
	for i in 2400:
		if not is_instance_valid(game.hud) or game.hud.get_node_or_null("FirstViewWarmupVeil") == null:
			break
		await _frames(1)
	await _seconds(0.8)
	_ensure_playing()
	if is_instance_valid(game.hud):
		game.hud.visible = false
	await _seconds(0.4)
	print("V490_ENV adapter=%s api=%s window=%s renderer=%s import_dir=%s no_merge=%s" % [
		RenderingServer.get_video_adapter_name(), RenderingServer.get_video_adapter_api_version(), str(root.size),
		str(ProjectSettings.get_setting("rendering/renderer/rendering_method", "")),
		str(DirAccess.dir_exists_absolute("res://.godot/imported")),
		OS.get_environment("STARLIGHT_QA_NO_MERGE")])
	var island: Node3D = game.island
	_check(island.id == "meadow", "the probe loads in the Meadow hub (island=%s)" % island.id)
	explorer.set_active(true)
	explorer.velocity = Vector3.ZERO
	explorer.set_physics_process(false)
	# The load-in pose as the game left it: position, yaw and look pitch.
	var at: Vector3 = explorer.global_position
	var facing: Vector3 = -explorer.global_basis.z
	facing.y = 0.0
	facing = facing.normalized()
	var yaw0 := rad_to_deg(atan2(-facing.x, -facing.z))
	print("V490_SPAWN at=(%.3f,%.3f,%.3f) yaw_deg=%.1f pitch_deg=%.1f third_person=%s ground=%.3f cam=(%.3f,%.3f,%.3f)" % [
		at.x, at.y, at.z, yaw0, rad_to_deg(explorer.look_pitch), str(explorer.third_person),
		island._ground_at(at.x, at.z), explorer.camera.global_position.x, explorer.camera.global_position.y, explorer.camera.global_position.z])
	print("V490_TREE at=(%.3f,%.3f,%.3f) dist_from_spawn=%.2f" % [
		game.world.star_tree.global_position.x, game.world.star_tree.global_position.y, game.world.star_tree.global_position.z,
		Vector2(game.world.star_tree.global_position.x - at.x, game.world.star_tree.global_position.z - at.z).length()])
	_read_hub(island, at, facing)
	_read_arches(island, at)
	# 360 set: 12 stills every 30 degrees, third person, then the same first person.
	for third_pass in [true, false]:
		var key := "tp" if third_pass else "fp"
		explorer.third_person = third_pass
		explorer._apply_view()
		explorer.camera.make_current()
		explorer.set_physics_process(true)
		for step in 12:
			var deg := step * 30
			var yaw := deg_to_rad(float(deg))
			var dir := Vector3(-sin(yaw), 0.0, -cos(yaw))
			explorer.velocity = Vector3.ZERO
			explorer.global_position = at
			explorer.rotation.y = yaw
			explorer.look_pitch = -0.02
			if third_pass:
				explorer.camera.rotation.x = -0.02
				for settle in 120:
					explorer._update_chase_camera(1.0 / 60.0)
					explorer.camera.make_current()
			else:
				explorer.camera.rotation.x = explorer.look_pitch
				explorer.camera.rotation.y = 0.0
				explorer.camera.make_current()
			await _frames(10)
			explorer.global_position = at
			explorer.rotation.y = yaw
			explorer.look_pitch = -0.02
			await _frames(4)
			var tag := "490-%s-%03d" % [key, deg]
			await _capture(tag)
			var cam: Camera3D = explorer.camera
			print("V490_STILL %s yaw=%d dir=(%.2f,%.2f) cam=(%.2f,%.2f,%.2f) cam_yaw=%.1f draws=%d" % [
				tag, deg, dir.x, dir.z, cam.global_position.x, cam.global_position.y, cam.global_position.z,
				rad_to_deg(atan2(-(-cam.global_basis.z).x, -(-cam.global_basis.z).z)),
				RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)])
	# One still from a few steps back behind the spawn, looking at the hub.
	explorer.third_person = true
	explorer._apply_view()
	explorer.camera.make_current()
	explorer.velocity = Vector3.ZERO
	explorer.global_position = Vector3(at.x, island._ground_at(at.x, at.z + 4.0) + 0.12, at.z + 4.0)
	explorer.rotation.y = 0.0
	explorer.look_pitch = -0.05
	for settle in 120:
		explorer._update_chase_camera(1.0 / 60.0)
	await _frames(12)
	await _capture("490-back-tp")
	print("V490_STILL 490-back-tp at=(%.2f,%.2f,%.2f)" % [explorer.global_position.x, explorer.global_position.y, explorer.global_position.z])
	# Hub clutter counts, before/after comparison.
	_count_clutter(island, at)
	print("V490_DONE")
	_complete()


func _read_hub(island: Node3D, at: Vector3, facing: Vector3) -> void:
	var world: Node = game.world
	var top: Array[String] = []
	for child in world.get_children():
		if child is Node3D:
			top.append(String(child.name))
	print("V490_WORLD children=%d names=%s" % [top.size(), ",".join(top)])
	var merged := 0
	var loose := 0
	var mm := 0
	var hidden := 0
	for node in world.find_children("*", "MeshInstance3D", true, false):
		var mesh := node as MeshInstance3D
		if not mesh.is_visible_in_tree():
			hidden += 1
			continue
		if mesh.has_meta("static_batch_source") or mesh.name.begins_with("StaticBatch"):
			merged += 1
		elif mesh.mesh is QuadMesh or mesh.name.contains("Ground"):
			pass
		else:
			loose += 1
	mm = world.find_children("*", "MultiMeshInstance3D", true, false).size()
	print("V490_CLUTTER world_meshes_visible=%d hidden=%d merged_or_source=%d loose=%d multimesh=%d" % [merged + loose, hidden, merged, loose, mm])


func _read_arches(island: Node3D, at: Vector3) -> void:
	var portals: Array = island.portals
	print("V490_PORTALS count=%d" % portals.size())
	var eye := at + Vector3(0, 1.45, 0)
	var space := explorer.get_world_3d().direct_space_state
	for portal in portals:
		var p: Node3D = portal
		var dest: String = String(p.get_meta("destination"))
		var locked: bool = bool(p.get_meta("locked"))
		var gp: Vector3 = p.global_position
		var thicket = p.get_meta("thicket", null)
		var label: Label3D = p.get_meta("title_label", null)
		var art: Node = null
		for child in p.get_children():
			if child is Node3D and not child.has_meta("swirl") and child != label:
				art = child
		var vis_meshes := 0
		var all_meshes := 0
		for m in p.find_children("*", "MeshInstance3D", true, false):
			all_meshes += 1
			if (m as MeshInstance3D).is_visible_in_tree():
				vis_meshes += 1
		var d2 := Vector2(gp.x - at.x, gp.z - at.z)
		var dist := d2.length()
		var to := Vector3(gp.x - at.x, 0, gp.z - at.z).normalized()
		var bearing := rad_to_deg(atan2(-to.x, -to.z))
		var target := Vector3(gp.x, gp.y + 1.9, gp.z)
		var target_title := Vector3(gp.x, gp.y + 8.0, gp.z)
		var hit := _ray(space, eye, target)
		var hit_title := _ray(space, eye, target_title)
		print("V490_ARCH dest=%s at=(%.2f,%.2f,%.2f) dist=%.2f bearing_deg=%.1f locked=%s visible=%s art=%s meshes_visible=%d/%d thicket=%s title=%s label_modulate=%s title_ink=%s ray_hit=%s title_ray_hit=%s" % [
			dest, gp.x, gp.y, gp.z, dist, bearing, str(locked), str(p.is_visible_in_tree()),
			String(art.name) if art != null else "none", vis_meshes, all_meshes,
			"yes" if is_instance_valid(thicket) else "no",
			label.text.replace("\n", " ") if label != null else "none",
			str(label.modulate) if label != null else "-",
			"%dx%d" % [label.font_size, label.outline_size] if label != null else "-",
			hit, hit_title])


func _ray(space: PhysicsDirectSpaceState3D, from: Vector3, to: Vector3) -> String:
	var query := PhysicsRayQueryParameters3D.create(from, to)
	query.collision_mask = 1
	query.exclude = []
	var result: Dictionary = space.intersect_ray(query)
	if result.is_empty():
		return "clear(%.1f)" % from.distance_to(to)
	var hit_pos: Vector3 = result.position
	var col: Object = result.collider
	var nm := String(col.name) if col is Node else "?"
	if col is Node:
		var n: Node = col
		if n.get_parent() != null:
			nm = "%s/%s" % [String(n.get_parent().name), nm]
	return "HIT %s at %.1fm of %.1fm" % [nm, from.distance_to(hit_pos), from.distance_to(to)]


func _count_clutter(island: Node3D, at: Vector3) -> void:
	var world: Node = game.world
	var near15 := 0
	var near8 := 0
	var cone := 0
	var all := 0
	for node in world.find_children("*", "MeshInstance3D", true, false):
		var mesh := node as MeshInstance3D
		if not mesh.is_visible_in_tree():
			continue
		if mesh.name.begins_with("StaticBatch") or mesh.has_meta("static_batch_source"):
			continue
		var mp: Vector3 = mesh.global_position
		var d := Vector2(mp.x - at.x, mp.z - at.z).length()
		all += 1
		if d <= 15.0:
			near15 += 1
		if d <= 8.0:
			near8 += 1
		if d < 45.0 and d > 0.01:
			var to := Vector3(mp.x - at.x, 0, mp.z - at.z).normalized()
			if to.z < -0.5:
				cone += 1
	print("V490_CLUTTER loose_visible=%d within8=%d within15=%d forward_cone45=%d" % [all, near8, near15, cone])
