extends "res://tools/qa/qa_base.gd"

## Piece 713 probe: The Singing Falls opened up. Measures FallsDress, spray
## plumes and shared-scatter counts, visible mesh/draw/triangle/material counts
## at arrival, mid-zone, edge, one stop and the perch view, captures stills at
## mist (day) and green-noon (noon), checks the 436 targets against the real
## runtime, checks grounded props and core overlaps, and walks the arrival lane,
## far side, both edges and all 11 stops with injected W. Prints QA713 lines.
## Args: <still_dir>. Env: STARLIGHT_QA_713_TAG.

const VIEWS := [
	["arrival", 0.0, 30.0, 0.0, 2.6, 14.0],
	["mid", 0.0, 21.0, 0.0, 2.6, 14.0],
	["edge", 18.0, 26.0, 0.0, 2.6, 14.0],
	["stop", -17.0, 23.0, -17.0, 1.4, 17.0],
	["perch", 5.0, 30.0, 14.0, 4.0, 24.0],
]
const HOURS_SHOW := ["mist", "green-noon"]
const LABEL_HOUR := {"mist": "day", "green-noon": "noon"}

var still_dir := ""
var tag := "run"


func _scenario() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		still_dir = args[0]
	tag = OS.get_environment("STARLIGHT_QA_713_TAG")
	if tag.is_empty():
		tag = "run"
	await _skip_cinematic()
	for i in 300:
		if explorer.active:
			break
		_force_play()
		await _frames(2)
	_force_play()
	await _seconds(0.5)
	game._load_island("falls")
	await _wait_island("falls")
	_force_play()
	game.hud.visible = false
	if not explorer.third_person:
		explorer.toggle_view()
		await _frames(6)
	var island = game.island
	_check(island != null and island.id == "falls", "713 loaded The Singing Falls")
	var vps: Vector2 = root.get_visible_rect().size
	print("QA713 window tag=%s image=%dx%d logical=%.0fx%.0f display=%s" % [
		tag, root.get_texture().get_width(), root.get_texture().get_height(),
		vps.x, vps.y, DisplayServer.get_name()])
	_dress_counts(island)
	_qa_436_targets(island)
	_stop_room(island)
	_ground_check(island)
	_overlap_check(island)
	for view: Array in VIEWS:
		var vtag: String = str(view[0])
		var sx: float = float(view[1])
		var sz: float = float(view[2])
		for hour: String in HOURS_SHOW:
			game.island.hour.apply_hour(hour, false)
			await _place_shot(island, sx, sz, Vector3(float(view[3]), float(island._ground_at(float(view[3]), float(view[5]))) + float(view[4]), float(view[5])))
			if hour == "mist":
				await _mesh_stats(island, vtag)
			await _capture_still(vtag, hour)
	game.island.hour.apply_hour("mist", false)
	await _walk_all(island)
	_complete()


func _force_play() -> void:
	if is_instance_valid(game.cinematic) and game.cinematic.playing:
		game.cinematic.finish()
	if is_instance_valid(game.hud):
		game.hud.hide_menu()
		game.hud.visible = false
	paused = false
	explorer.set_active(true)


func _wait_island(id: String) -> void:
	var until := Time.get_ticks_msec() + 30000
	while Time.get_ticks_msec() < until:
		if is_instance_valid(game.island) and game.island.id == id and explorer.active \
				and not bool(game.warmup_running) and not bool(game.travel_queued) \
				and (DisplayServer.get_name() == "headless" or bool(game.get("warmup_done"))) \
				and game.find_child("LoadingSplash", true, false) == null:
			break
		await process_frame
	await _seconds(1.0)
	_force_play()
	game.hud.visible = false


func _place_shot(island, sx: float, sz: float, look: Vector3) -> void:
	_force_play()
	explorer.velocity = Vector3.ZERO
	explorer.global_position = Vector3(sx, float(island._ground_at(sx, sz)) + 0.10, sz)
	explorer.third_person = true
	_aim_shot_at(look)
	await _seconds(0.6)
	explorer.camera.make_current()
	await _frames(10)
	game.hud.visible = false


func _capture_still(vtag: String, hour: String) -> void:
	if still_dir.is_empty() or DisplayServer.get_name() == "headless":
		return
	game.hud.visible = false
	for i in 3:
		await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	img.convert(Image.FORMAT_RGB8)
	var name_text := "713-%s-%s-%s.png" % [tag, vtag, str(LABEL_HOUR.get(hour, hour))]
	img.save_png(still_dir.path_join(name_text))


func _mm_visible(node: Node) -> int:
	if node is MultiMeshInstance3D and (node as MultiMeshInstance3D).multimesh != null:
		var mm: MultiMesh = (node as MultiMeshInstance3D).multimesh
		return mm.visible_instance_count if mm.visible_instance_count >= 0 else mm.instance_count
	return 0


func _dress_counts(island) -> void:
	var parts := {}
	var dress_total := 0
	var dress = island.get("falls_dress")
	if dress != null:
		for child in dress.get_children():
			if child is MultiMeshInstance3D and (child as MultiMeshInstance3D).multimesh != null:
				var n := _mm_visible(child)
				if String(child.name).begins_with("Falls"):
					parts[String(child.name)] = n
					dress_total += n
	var plumes := _mm_visible(island.find_child("FallsSprayPlumes", true, false))
	var scatter := {}
	var scatter_total := 0
	_game_scatter(island, scatter)
	for k in scatter:
		scatter_total += int(scatter[k])
	var dress_all := dress_total + plumes + scatter_total
	var solids := 0
	for child in island.get_children():
		if child is StorybookScenery:
			for sub in child.get_children():
				if sub is StaticBody3D:
					solids += 1
	print("QA713 dress tag=%s falls_mm=%d plumes=%d scatter=%d all=%d scatter_solids=%d parts=%s scatter_parts=%s" % [
		tag, dress_total, plumes, scatter_total, dress_all, solids, str(parts), str(scatter)])
	_check(dress_total >= 200 and dress_total <= 290, "713 Falls dress stays inside the 441 bar 200..290 (%d)" % dress_total)
	_check(plumes >= 6 and plumes <= 8, "713 Falls spray plumes stay 6..8 (%d)" % plumes)
	_check(solids >= 24, "713 Falls shared scatter keeps at least 24 solid trees/rocks (%d)" % solids)


func _game_scatter(island, out: Dictionary) -> void:
	for nm in ["ScatterGrass", "ScatterFlowerStems", "ScatterFlowerHeads", "ScatterShrubs",
			"ScatterRocks", "ScatterMushroomStems", "ScatterMushroomCaps", "ScatterPetals"]:
		out[nm] = _mm_visible(island.find_child(nm, true, false))
	var blossoms := 0
	for node in island.find_children("ScatterBlossom*", "MeshInstance3D", true, false):
		if (node as MeshInstance3D).is_visible_in_tree():
			blossoms += 1
	out["ScatterBlossoms"] = blossoms
	var flies: Node = island.find_child("ScatterFireflies", true, false)
	out["ScatterFireflies"] = int((flies as CPUParticles3D).amount) if flies is CPUParticles3D else 0


func _mm_named(island, nm: String) -> int:
	return _mm_visible(island.find_child(nm, true, false))


func _seg_dist(px: float, pz: float, a: Vector2, b: Vector2) -> float:
	var ab := b - a
	var t := clampf((Vector2(px, pz) - a).dot(ab) / maxf(ab.length_squared(), 0.0001), 0.0, 1.0)
	return Vector2(px, pz).distance_to(a + ab * t)


func _sight_line(island, eye: Vector3, target: Vector3) -> Dictionary:
	var space := (game.get_world_3d() as World3D).direct_space_state
	var query := PhysicsRayQueryParameters3D.create(eye, target)
	query.collide_with_areas = false
	query.collision_mask = 0xFFFFFFFF ^ (1 << 7)
	return space.intersect_ray(query)


func _hit_under(hit: Dictionary, root: Node) -> bool:
	if hit.is_empty() or root == null:
		return false
	var node: Node = hit.collider as Node
	var depth := 0
	while node != null and depth < 6:
		if node == root:
			return true
		node = node.get_parent()
		depth += 1
	return false


func _qa_436_targets(island) -> void:
	var cascade: Node3D = island.find_child("FallsTwinCascade", true, false) as Node3D
	var lm: Node3D = island.get("landmark") as Node3D
	var cascade_x := -1.0 if cascade == null else cascade.global_position.x
	var cascade_z := -1.0 if cascade == null else cascade.global_position.z
	var wheel_x := -1.0 if lm == null else lm.global_position.x
	var wheel_z := -1.0 if lm == null else lm.global_position.z
	var wheel := null if lm == null else lm.find_child("FallsWheel", true, false)
	var wheel_meshes := 0 if wheel == null else wheel.find_children("*", "MeshInstance3D", true, false).size()
	# arrival sight line to the wheel landmark
	var eye := Vector3(0.0, float(island._ground_at(0.0, 32.0)) + 1.55, 32.0)
	var target_node: Node3D = island.get("landmark_target") as Node3D
	var target := lm.global_position + Vector3(0.0, 2.4, 0.0) if target_node == null else target_node.global_position
	var hit := _sight_line(island, eye, target)
	var on_lm := _hit_under(hit, lm)
	# entry axis: spawn (0,32) -> (0,18)
	var a := Vector2(0.0, 32.0)
	var b := Vector2(0.0, 18.0)
	var def: Dictionary = island.definition
	var stops: Array = []
	for spec: Dictionary in def.get("stations", []) + def.get("puzzles", []):
		var at := AdventureContent.vec(spec.get("at", [0, 0, 0]))
		stops.append([str(spec.get("id", "?")), Vector2(at.x, at.z)])
	var friends: Array = []
	for spec: Dictionary in def.get("friends", []):
		var at := AdventureContent.vec(spec.get("at", [0, 0, 0]))
		friends.append([str(spec.get("id", "?")), Vector2(at.x, at.z)])
	var min_stop := 1.0e9
	var min_stop_id := ""
	var near_stops: Array[String] = []
	for s: Array in stops:
		var d := _seg_dist((s[1] as Vector2).x, (s[1] as Vector2).y, a, b)
		if d < min_stop:
			min_stop = d
			min_stop_id = str(s[0])
		if d < 8.0:
			near_stops.append("%s@(%.0f,%.0f)d=%.1f" % [str(s[0]), (s[1] as Vector2).x, (s[1] as Vector2).y, d])
	var min_friend := 1.0e9
	var min_friend_id := ""
	var friend_txt: Array[String] = []
	for f: Array in friends:
		var d := _seg_dist((f[1] as Vector2).x, (f[1] as Vector2).y, a, b)
		friend_txt.append("%s@(%.0f,%.0f)d=%.1f" % [str(f[0]), (f[1] as Vector2).x, (f[1] as Vector2).y, d])
		if d < min_friend:
			min_friend = d
			min_friend_id = str(f[0])
	# perch
	var perch: Node3D = island.get("wind_perch") as Node3D
	var perch_top := -1.0
	if perch != null and perch.has_meta("top"):
		perch_top = float(perch.get_meta("top")) - float(perch.global_position.y)
	var perch_meshes := 0 if perch == null else perch.find_children("*", "MeshInstance3D", true, false).size()
	var perch_dress: Node = island.get("perch_dress")
	var perch_dress_meshes := 0 if perch_dress == null else perch_dress.find_children("*", "MeshInstance3D", true, false).size()
	print("QA713 targets tag=%s cascade=(%.2f,%.2f) wheel=(%.2f,%.2f) wheel_meshes=%d wheel_rotor=%s sight_on_wheel=%s stops=%d stop_min_axis=%.1f(%s) friends=[%s] friend_min_axis=%.1f(%s) perch_top=%.2f perch_meshes=%d perch_dress_meshes=%d" % [
		tag, cascade_x, cascade_z, wheel_x, wheel_z, wheel_meshes,
		str(wheel != null and wheel.find_child("WheelRotor", true, false) != null),
		str(on_lm), stops.size(), min_stop, min_stop_id, ", ".join(friend_txt), min_friend, min_friend_id,
		perch_top, perch_meshes, perch_dress_meshes])
	if not near_stops.is_empty():
		print("QA713 targets_near_axis tag=%s %s" % [tag, " ".join(near_stops)])
	_check(cascade != null and absf(cascade_x) < 0.05 and cascade_z >= 11.5 and cascade_z <= 11.7,
		"436 target: cascade stands on the wheel centre line behind it (x %.2f, z %.2f)" % [cascade_x, cascade_z])
	_check(lm != null and absf(wheel_z - 14.0) < 0.5, "436 target: counting wheel stays at its landmark spot (x %.2f, z %.2f)" % [wheel_x, wheel_z])
	_check(on_lm, "436 target: the arrival eye sees the counting wheel with no other prop in the way")
	_check(min_friend >= 10.0, "436 target: no friend sits near the entry lane (nearest %.1f m, %s)" % [min_friend, min_friend_id])
	_check(perch != null and perch_top >= 6.3 and perch_meshes >= 10,
		"436 target: WindPerch keeps its high top and dressed tower (top %.2f m, %d meshes)" % [perch_top, perch_meshes])


func _stop_room(island) -> void:
	var def: Dictionary = island.definition
	var stops: Array[Vector2] = []
	for spec: Dictionary in def.get("stations", []) + def.get("puzzles", []):
		var at := AdventureContent.vec(spec.get("at", [0, 0, 0]))
		stops.append(Vector2(at.x, at.z))
	var pts: Array = []
	var dress = island.get("falls_dress")
	if dress != null:
		for child in dress.get_children():
			if not (child is MultiMeshInstance3D) or (child as MultiMeshInstance3D).multimesh == null:
				continue
			var cname := String(child.name)
			if not cname.begins_with("Falls") or cname == "FallsWindRing":
				continue
			var mm: MultiMesh = (child as MultiMeshInstance3D).multimesh
			for i in mm.visible_instance_count if mm.visible_instance_count >= 0 else mm.instance_count:
				var xf: Transform3D = (child as Node3D).global_transform * mm.get_instance_transform(i)
				pts.append(Vector2(xf.origin.x, xf.origin.z))
	for nm in ["ScatterGrass", "ScatterFlowerStems", "ScatterShrubs", "ScatterRocks", "ScatterMushroomStems"]:
		var sn: Node = island.find_child(nm, true, false)
		if sn is MultiMeshInstance3D and (sn as MultiMeshInstance3D).multimesh != null:
			var smm: MultiMesh = (sn as MultiMeshInstance3D).multimesh
			for i in smm.visible_instance_count if smm.visible_instance_count >= 0 else smm.instance_count:
				var sxf: Transform3D = (sn as Node3D).global_transform * smm.get_instance_transform(i)
				pts.append(Vector2(sxf.origin.x, sxf.origin.z))
	var min_d := 1.0e9
	var within4 := 0
	var within5 := 0
	for pt: Vector2 in pts:
		var best := 1.0e9
		for stop: Vector2 in stops:
			best = minf(best, pt.distance_to(stop))
		min_d = minf(min_d, best)
		if best < 4.0:
			within4 += 1
		if best < 5.0:
			within5 += 1
	print("QA713 stops tag=%s ground_pieces=%d nearest_stop_dist=%.2f within4m=%d within5m=%d" % [
		tag, pts.size(), min_d, within4, within5])


func _aabb_bottom(xf: Transform3D, box: AABB) -> float:
	var lo := 1.0e20
	for i in 8:
		var corner := box.position + Vector3(
			box.size.x if i & 1 else 0.0,
			box.size.y if i & 2 else 0.0,
			box.size.z if i & 4 else 0.0)
		lo = minf(lo, float((xf * corner).y))
	return lo


func _ground_check(island) -> void:
	var checked := 0
	var float_count := 0
	var sink_count := 0
	var worst := -999.0
	var worst_at := ""
	var lowest := 999.0
	var dress = island.get("falls_dress")
	if dress != null:
		for child in dress.get_children():
			if child is MultiMeshInstance3D and (child as MultiMeshInstance3D).multimesh != null:
				var bname := String(child.name)
				if not bname.begins_with("Falls") or bname == "FallsWindRing":
					continue
				var node := child as MultiMeshInstance3D
				var mm: MultiMesh = node.multimesh
				if mm.mesh == null:
					continue
				var box := mm.mesh.get_aabb()
				var count: int = mm.visible_instance_count if mm.visible_instance_count >= 0 else mm.instance_count
				for i in count:
					var xf: Transform3D = node.global_transform * mm.get_instance_transform(i)
					var bottom := _aabb_bottom(xf, box)
					var gy: float = float(island._dress_ground(xf.origin.x, xf.origin.z))
					var gap := bottom - gy
					checked += 1
					lowest = minf(lowest, gap)
					if gap > worst:
						worst = gap
						worst_at = "%s@(%.1f,%.1f)" % [bname, xf.origin.x, xf.origin.z]
					if gap > 0.30:
						float_count += 1
					if gap < -1.20:
						sink_count += 1
	print("QA713 ground tag=%s checked=%d floating_gt_0.30=%d sink_lt_-1.20=%d worst_gap=%.2f at=%s lowest_gap=%.2f" % [
		tag, checked, float_count, sink_count, worst, worst_at, lowest])
	_check(checked > 0 and float_count == 0, "713 no grounded Falls dress prop floats (worst bottom gap %.2f m at %s)" % [worst, worst_at])


func _radius_xz(mesh: Mesh, basis: Basis) -> float:
	var box := mesh.get_aabb()
	var sc := maxf(absf(basis.get_scale().x), absf(basis.get_scale().z))
	return maxf(box.size.x, box.size.z) * 0.5 * sc


func _collect_blocks(node: Node, label: String, out: Array) -> void:
	if node is MultiMeshInstance3D and (node as MultiMeshInstance3D).multimesh != null:
		var mm: MultiMesh = (node as MultiMeshInstance3D).multimesh
		if mm.mesh == null:
			return
		var count: int = mm.visible_instance_count if mm.visible_instance_count >= 0 else mm.instance_count
		for i in count:
			var xf: Transform3D = node.global_transform * mm.get_instance_transform(i)
			out.append([label, Vector2(xf.origin.x, xf.origin.z), _radius_xz(mm.mesh, xf.basis)])


func _overlap_check(island) -> void:
	var blocks: Array = []
	var dress = island.get("falls_dress")
	# Core upright props only: boulders, bushes, wind ring posts and frame shrubs.
	# The low ridge bank and the flat path apron are ground cover the props sit on
	# or beside, as in 709 (stones and straw), so they are not core blocks.
	var names := ["FallsDressBoulders", "FallsDressBushes", "FallsWindPosts", "FallsFrameShrubs"]
	for nm in names:
		_collect_blocks(island.find_child(nm, true, false), nm, blocks)
	var overlaps := 0
	var worst := 999.0
	var worst_pair := ""
	for i in blocks.size():
		for j in range(i + 1, blocks.size()):
			var a: Array = blocks[i]
			var b: Array = blocks[j]
			var dist: float = (a[1] as Vector2).distance_to(b[1])
			var gap: float = dist - float(a[2]) - float(b[2])
			if gap < worst:
				worst = gap
				worst_pair = "%s@(%.1f,%.1f) / %s@(%.1f,%.1f)" % [
					str(a[0]), (a[1] as Vector2).x, (a[1] as Vector2).y,
					str(b[0]), (b[1] as Vector2).x, (b[1] as Vector2).y]
			if gap < -0.05:
				overlaps += 1
				print("QA713 overlap_pair tag=%s gap=%.2f a=%s@(%.1f,%.1f) r=%.2f b=%s@(%.1f,%.1f) r=%.2f" % [
					tag, gap, str(a[0]), (a[1] as Vector2).x, (a[1] as Vector2).y, float(a[2]),
					str(b[0]), (b[1] as Vector2).x, (b[1] as Vector2).y, float(b[2])])
	print("QA713 overlap tag=%s blocks=%d overlaps=%d min_gap=%.2f pair=%s" % [
		tag, blocks.size(), overlaps, worst, worst_pair])
	# Falls core upright props are 7 boulders, 5 bushes, 4 wind posts, 2 frame
	# shrubs = 18 blocks; the bound guards against an empty scan.
	_check(blocks.size() >= 16 and overlaps == 0,
		"713 no drawn core Falls prop overlaps (min gap %.2f m: %s)" % [worst, worst_pair])


func _mat_key(material: Material) -> String:
	if material == null:
		return "none"
	if material is ShaderMaterial:
		return "shader:" + str((material as ShaderMaterial).shader.resource_path)
	if material is BaseMaterial3D:
		var m := material as BaseMaterial3D
		return "%s|%s|%s|%.2f|%.2f|%d|%d|%d" % [
			m.get_class(), str(m.albedo_color), str(m.emission), m.emission_energy_multiplier,
			m.roughness, m.transparency, m.shading_mode, int(m.rim_enabled)]
	return material.get_class() + ":" + material.resource_path


func _mesh_stats(island, vtag: String) -> Dictionary:
	var nodes := 0
	var surfaces := 0
	var instances := 0
	var tris := 0
	var active := {}
	var keys := {}
	var stack: Array = [island]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		for child in cur.get_children():
			stack.append(child)
		if cur is MultiMeshInstance3D:
			var item := cur as MultiMeshInstance3D
			if not item.is_visible_in_tree() or item.multimesh == null or item.multimesh.mesh == null:
				continue
			var mm: MultiMesh = item.multimesh
			var n: int = mm.visible_instance_count if mm.visible_instance_count >= 0 else mm.instance_count
			if n <= 0:
				continue
			nodes += 1
			instances += n
			var m: Mesh = mm.mesh
			surfaces += m.get_surface_count()
			tris += (m.get_faces().size() / 3) * n
			for s in m.get_surface_count():
				var mat: Material = item.material_override
				if mat == null:
					mat = m.surface_get_material(s)
				if mat != null:
					active[mat.get_instance_id()] = true
					keys[_mat_key(mat)] = true
			continue
		if cur is MeshInstance3D:
			var item := cur as MeshInstance3D
			if not item.is_visible_in_tree() or item.mesh == null:
				continue
			nodes += 1
			instances += 1
			surfaces += item.mesh.get_surface_count()
			tris += item.mesh.get_faces().size() / 3
			for s in item.mesh.get_surface_count():
				var mat: Material = item.get_active_material(s)
				if mat != null:
					active[mat.get_instance_id()] = true
					keys[_mat_key(mat)] = true
	var frame_draws := 0.0
	var frame_prims := 0.0
	for i in 6:
		await RenderingServer.frame_post_draw
		frame_draws += float(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
		frame_prims += float(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
	frame_draws /= 6.0
	frame_prims /= 6.0
	print("QA713 stats tag=%s view=%s hour=mist nodes=%d surfaces=%d instances=%d tris=%d materials=%d material_keys=%d frame_draws=%.1f frame_prims=%.1f" % [
		tag, vtag, nodes, surfaces, instances, tris, active.size(), keys.size(), frame_draws, frame_prims])
	return {"nodes": nodes, "surfaces": surfaces, "instances": instances, "tris": tris,
		"materials": active.size(), "keys": keys.size(), "frame_draws": frame_draws, "frame_prims": frame_prims}


func _lane_floor(island, x: float, z: float) -> float:
	var h: float = float(island._terrain_height(x, z))
	if not is_finite(h) or h == INF:
		h = float(island._ground_at(x, z))
	return h


func _walk_segment(island, label: String, sx: float, sz: float, tx: float, tz: float, stop_radius: float, max_frames: int) -> void:
	_force_play()
	explorer.third_person = true
	explorer.velocity = Vector3.ZERO
	var sy: float = _lane_floor(island, sx, sz)
	explorer.global_position = Vector3(sx, sy + 0.08, sz)
	_aim_at(Vector3(tx, _lane_floor(island, tx, tz) + 1.1, tz))
	await _seconds(0.35)
	_force_play()
	var start: Vector3 = explorer.global_position
	var prev := Vector2(start.x, start.z)
	var prev_y := start.y
	var min_clear := 99.0
	var max_clear := -99.0
	var below := 0
	var holes := 0
	var max_drop := 0.0
	var stall_frames := 0
	var max_stall_far := 0
	var frames := 0
	var reached := false
	_key(KEY_W, true)
	while frames < max_frames:
		await physics_frame
		frames += 1
		if not explorer.active:
			_force_play()
		var p: Vector3 = explorer.global_position
		var gy: float = _lane_floor(island, p.x, p.z)
		if not is_finite(gy) or gy == INF:
			holes += 1
			gy = p.y
		var clear := p.y - gy
		min_clear = minf(min_clear, clear)
		max_clear = maxf(max_clear, clear)
		if clear < -0.45:
			below += 1
		var drop := prev_y - p.y
		if drop > max_drop:
			max_drop = drop
		var cur := Vector2(p.x, p.z)
		var moved := cur.distance_to(prev)
		var remain := cur.distance_to(Vector2(tx, tz))
		if remain <= stop_radius:
			reached = true
			break
		if moved < 0.002 and remain > stop_radius + 0.3 and frames > 10:
			stall_frames += 1
			if stall_frames > max_stall_far:
				max_stall_far = stall_frames
		else:
			stall_frames = 0
		prev = cur
		prev_y = p.y
	_key(KEY_W, false)
	await _seconds(0.2)
	_force_play()
	var endp: Vector3 = explorer.global_position
	var end_gy: float = _lane_floor(island, endp.x, endp.z)
	var walked := Vector2(endp.x - start.x, endp.z - start.z).length()
	var remain_end := Vector2(endp.x - tx, endp.z - tz).length()
	print("QA713 walk tag=%s seg=%s frames=%d start=(%.2f,%.2f,%.2f) end=(%.2f,%.2f,%.2f) walked=%.2f remain=%.2f reached=%s end_clear=%.2f min_clear=%.2f max_clear=%.2f max_drop=%.2f holes=%d below=%d max_stall_far=%d floor=%s" % [
		tag, label, frames, start.x, start.y, start.z, endp.x, endp.y, endp.z, walked, remain_end, str(reached),
		endp.y - end_gy, min_clear, max_clear, max_drop, holes, below, max_stall_far, str(explorer.is_on_floor())])
	_check(holes == 0 and below == 0 and max_drop < 0.45,
		"713 walk %s has no hole and no fall-through (holes %d, below %d, max drop %.2f)" % [label, holes, below, max_drop])
	_check(reached and max_stall_far < 45,
		"713 walk %s reaches its target with no snag (reached %s, remain %.2f m, max stall far %d frames)" % [label, str(reached), remain_end, max_stall_far])
	if label.begins_with("stop:"):
		_check(absf(endp.y - end_gy) <= 0.60, "713 walk %s ends on the floor (clearance %.2f)" % [label, endp.y - end_gy])


func _walk_all(island) -> void:
	await _walk_segment(island, "arrival", 0.0, 31.2, 0.0, 17.5, 0.6, 480)
	await _walk_segment(island, "far_side", 0.0, 9.5, 0.0, -6.0, 0.6, 420)
	await _walk_segment(island, "edge_left", -15.0, 31.0, -15.0, 11.0, 0.9, 480)
	await _walk_segment(island, "edge_right", 19.0, 31.0, 19.0, 11.0, 0.9, 480)
	var def: Dictionary = island.definition
	var stage := Vector2(0.0, 14.0)
	var specs: Array = []
	specs.append_array(def.get("stations", []))
	specs.append_array(def.get("puzzles", []))
	for spec: Dictionary in specs:
		var at := AdventureContent.vec(spec.get("at", [0, 0, 0]))
		var stop := Vector2(at.x, at.z)
		var dir := (stage - stop).normalized()
		var start := stop + dir * 6.0
		await _walk_segment(island, "stop:" + str(spec.get("id", "?")), start.x, start.y, stop.x, stop.y, 3.0, 240)
