extends "res://tools/qa/qa_base.gd"

## Piece 493 zone flow probe: for each zone, walks the spawn -> activity line at
## child height, takes three third-person stills (spawn, path, landmark), checks
## the walk line for a blocker with a 0.32 m sphere at chest height, and prints
## art node counts, visible drawn nodes, small props within 12 m of the line and
## a 90-frame perf sample on the path stand.
##
##   qa.ps1 -Out build/qa/493-before -Scenario tools/qa/qa_493_flow_probe.gd
## Pass `after` as the first user argument? No: out_dir is the tag; the tag is
## read from the environment QA493_TAG (default "before").

const ZONES := ["meadow", "grove", "falls", "peaks", "words", "cove", "hollow"]
var only := ""


func _scenario() -> void:
	var tag := OS.get_environment("QA493_TAG")
	if tag.is_empty():
		tag = "before"
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	root.size = Vector2i(1280, 720)
	await _skip_cinematic()
	await _wait_control()
	for i in 2400:
		if not is_instance_valid(game.hud) or game.hud.get_node_or_null("FirstViewWarmupVeil") == null:
			break
		await _frames(1)
	await _seconds(0.5)
	_ensure_playing()
	if is_instance_valid(game.hud):
		game.hud.visible = false
	explorer.third_person = true
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	var args := OS.get_cmdline_args()
	args.append_array(OS.get_cmdline_user_args())
	print("QA493_CACHE tag=%s cold=%s imported_files=%d user_shader_cache_files=%d quality=%s window=%dx%d viewport=%dx%d host=%s" % [
		tag, str("--qa-cold" in args), _dir_count("res://.godot/imported"),
		_dir_count(ProjectSettings.globalize_path("user://shader_cache")),
		game.hud.quality if is_instance_valid(game.hud) else "?", root.size.x, root.size.y,
		root.get_visible_rect().size.x, root.get_visible_rect().size.y, host_load_text()])
	only = OS.get_environment("QA493_ONLY")
	for zone in ZONES:
		if only != "" and zone not in only.split(","):
			continue
		if not await _go(zone):
			_check(false, "probe reaches %s" % zone)
			continue
		await _seconds(1.0)
		var island = game.island
		var definition: Dictionary = island.definition
		var spawn := AdventureContent.vec(definition.spawn)
		var goal := AdventureContent.vec(definition.center)
		var landmark: Dictionary = definition.get("landmark", {})
		if landmark.has("at"):
			goal = AdventureContent.vec(landmark.at)
		var flow: Array[Vector3] = []
		var points := 32
		for i in points + 1:
			var t := float(i) / float(points)
			var p := spawn.lerp(goal, t)
			var gy: float = float(island._ground_at(p.x, p.z))
			if not is_finite(gy):
				gy = p.y
			flow.append(Vector3(p.x, gy, p.z))
		var before := _span_metrics(island, flow, goal, spawn)
		var walk := _walk_check(island, flow)
		print("QA493_ZONE tag=%s zone=%s spawn=%s goal=%s len=%.1f %s walk=%s" % [
			tag, zone, str(spawn.round()), str(goal.round()),
			Vector2(spawn.x - goal.x, spawn.z - goal.z).length(), before, walk])
		var look := Vector3(goal.x, float(island._ground_at(goal.x, goal.z)) + (2.4 if zone != "meadow" else 1.7), goal.z)
		var dy := Vector2(goal.x - spawn.x, goal.z - spawn.z)
		if dy.length() > 0.1:
			_aim_at(look + Vector3(0, 0, 0))
		await _stand_shot(flow[0], look, "493-%s-%s-spawn" % [tag, zone])
		await _stand_shot(flow[int(points * 0.55)], look, "493-%s-%s-path" % [tag, zone])
		var mark_i := maxi(0, points - 8)
		var mark_stand := flow[mark_i]
		var mark_look := Vector3(goal.x, float(island._ground_at(goal.x, goal.z)) + 1.9, goal.z)
		await _stand_shot(mark_stand, mark_look, "493-%s-%s-landmark" % [tag, zone])
		# Perf sample on the path stand, 90 frames, child camera settled.
		await _stand_shot(flow[int(points * 0.55)], look, "")
		await _frames(8)
		var frames: Array[float] = []
		var last := Time.get_ticks_usec()
		for i in 90:
			await process_frame
			var now := Time.get_ticks_usec()
			frames.append(float(now - last) / 1000000.0)
			last = now
		var sorted := frames.duplicate()
		sorted.sort()
		var total := 0.0
		for v in frames:
			total += v
		var mean := total / float(frames.size())
		print("QA493_PERF tag=%s zone=%s frames=%d fps=%.1f ms_mean=%.2f ms_p95=%.2f ms_max=%.2f draws=%d prims=%d" % [
			tag, zone, frames.size(), 1.0 / maxf(mean, 0.00001), mean * 1000.0,
			sorted[int(round(0.95 * float(sorted.size() - 1)))] * 1000.0,
			sorted[-1] * 1000.0,
			RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),
			RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)])
		await _frames(2)
	await _go("meadow")
	_check(true, "probe walked all seven zones")
	print("QA493_DONE tag=%s" % tag)
	_complete()


func _dir_count(path: String) -> int:
	var dir := DirAccess.open(path)
	if dir == null:
		return -1
	var count := 0
	for name in dir.get_files():
		count += 1
	for name in dir.get_directories():
		count += _dir_count(path.path_join(name))
	return count


func _stand_shot(at: Vector3, look: Vector3, tag: String) -> void:
	explorer.set_active(true)
	explorer.global_position = at + Vector3(0, 0.12, 0)
	explorer.velocity = Vector3.ZERO
	explorer.third_person = true
	_aim_at(look)
	await _seconds(0.5)
	if tag != "":
		explorer.camera.make_current()
		await _frames(10)
		await _capture(tag)


func _span_metrics(island, flow: Array[Vector3], goal: Vector3, spawn: Vector3) -> String:
	var art := 0
	var drawn := 0
	var props := 0
	var multi := 0
	var stack: Array = [island]
	while not stack.is_empty():
		var node: Node = stack.pop_back()
		if not (node is Node3D) or not (node as Node3D).is_visible_in_tree():
			continue
		var skip_props: bool = node is LessonStation or String(node.name) in ["landscape", "stage_art", "Honey"] \
			or String(node.get_class()) == "IslandQuest" or node.get_parent() == island and (String(node.name) == "landscape" or String(node.name) == "stage_art")
		for child in node.get_children():
			stack.append(child)
		if node is GeometryInstance3D:
			drawn += 1
		if node is MultiMeshInstance3D:
			art += 1
			multi += 1
			var mmi := node as MultiMeshInstance3D
			if not skip_props and mmi.multimesh != null and not _under_excluded(mmi, island):
				var seen: int = mmi.multimesh.visible_instance_count if mmi.multimesh.visible_instance_count >= 0 else mmi.multimesh.instance_count
				for inst in seen:
					if _near_flow(mmi.global_transform * mmi.multimesh.get_instance_transform(inst).origin, flow):
						props += 1
		elif node is MeshInstance3D:
			var mi := node as MeshInstance3D
			if mi.mesh == null:
				continue
			art += 1
			var box := mi.mesh.get_aabb()
			if box.size.length() <= 5.0 and box.size.y <= 3.5 and not skip_props \
					and not _under_excluded(mi, island) and _near_flow(mi.global_position, flow):
				props += 1
	return "art_nodes=%d drawn_nodes=%d props12=%d multimesh=%d" % [art, drawn, props, multi]


func _under_excluded(node: Node, island: Node) -> bool:
	var p := node.get_parent()
	while p != null and p != island:
		if p is LessonStation or p.name in ["landscape", "stage_art", "Honey", "Trails", "FallsDress", "PeaksDress", "WordsDress", "GroveStorybookShrine"]:
			return p.name in ["landscape", "stage_art"]
		if p.get_script() != null and String(p.get_script().resource_path).ends_with("island_quest.gd"):
			return true
		p = p.get_parent()
	return false


func _near_flow(at: Vector3, flow: Array[Vector3]) -> bool:
	var flat := Vector2(at.x, at.z)
	for p in flow:
		if flat.distance_to(Vector2(p.x, p.z)) <= 12.0:
			return true
	return false


func _walk_check(island, flow: Array[Vector3]) -> String:
	var space: PhysicsDirectSpaceState3D = explorer.get_world_3d().direct_space_state
	var shape := SphereShape3D.new()
	shape.radius = 0.32
	var hits := 0
	var first := ""
	var checked := 0
	for i in range(2, flow.size() - 6):
		var p: Vector3 = flow[i]
		var q := PhysicsShapeQueryParameters3D.new()
		q.shape = shape
		q.transform = Transform3D(Basis.IDENTITY, p + Vector3(0, 0.95, 0))
		q.collision_mask = 1
		q.exclude = [explorer.get_rid()] if explorer is CollisionObject3D else []
		var result: Array = space.intersect_shape(q, 4)
		checked += 1
		if not result.is_empty():
			var col = result[0].get("collider")
			var nm := str(col.get_path()) if col is Node else str(col)
			hits += 1
			if first.is_empty():
				first = "%.1fm:%s" % [Vector2(p.x - flow[0].x, p.z - flow[0].z).length(), nm]
	return "samples=%d blocked=%d first=%s" % [checked, hits, ("none" if first.is_empty() else first)]
