extends "res://tools/qa/qa_base.gd"

## Piece 751 probe: the Peaks star crystal near (-12.6, 5.6) that a scatter tree
## blocks from the lane side. Measures the crystal and the trees near it, runs
## four-side reach walks (lane, north, west, south), three tree solidity walks,
## the full lane walk through the crystal row, the straight lane walk and the
## lane width sweep at the crystal's z, and captures noon stills from the lane
## and from the north.
## Args: <still_dir>. Env: STARLIGHT_QA_751_TAG (before|after).

const ANCHOR := Vector2(-12.6, 5.6)
const TREE_ANCHOR := Vector2(-11.29, 5.88)
const LANE_X := -4.0
const START_R := 6.0
const STOP_R := 1.35
const REACH_R := 1.6
const REACH_MAX_FRAMES := 500
const TREE_START := 4.0
const TREE_MAX_FRAMES := 480
const TREE_STALL_STOP := 90
const CAPSULE_R := 0.33
const LANE_WAYPOINTS := [
	[0.0, 17.5], [4.0, 15.0], [3.0, 11.0], [0.0, 5.6], [0.0, 0.0],
	[3.5, -6.5], [4.5, -10.0], [4.5, -17.0], [0.0, -20.0],
]

var still_dir := ""
var tag := "run"
var crystal_pos := Vector3.ZERO
var crystal_scale := 1.0
var crystal_idx := -1
var trees: Array = []


func _scenario() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		still_dir = args[0]
	tag = OS.get_environment("STARLIGHT_QA_751_TAG")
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
	game._load_island("peaks")
	await _wait_island("peaks")
	_force_play()
	game.hud.visible = false
	explorer.third_person = true
	await _frames(8)
	var island = game.island
	_check(island != null and island.id == "peaks", "751 loaded Pattern Peaks")
	if island == null or island.id != "peaks":
		_complete()
		return
	var vps: Vector2 = root.get_visible_rect().size
	print("QA751 window tag=%s image=%dx%d logical=%.0fx%.0f display=%s version=%s" % [
		tag, root.get_texture().get_width(), root.get_texture().get_height(),
		vps.x, vps.y, DisplayServer.get_name(),
		str(ProjectSettings.get_setting("application/config/version", "?"))])
	_scan_crystals(island)
	_scan_trees(island)
	_counts(island)
	_ground_check(island)
	_overlap_check(island)
	await _arrival_stats(island)
	for side: Array in [
		["lane", LANE_X, crystal_pos.z],
		["north", crystal_pos.x, crystal_pos.z - START_R],
		["west", crystal_pos.x - START_R, crystal_pos.z],
		["south", crystal_pos.x, crystal_pos.z + START_R],
	]:
		await _walk_reach(island, str(side[0]), float(side[1]), float(side[2]))
	var target := _target_tree()
	if not target.is_empty():
		var tp: Vector3 = target.pos
		for side: Array in [
			["lane_east", tp.x + TREE_START, tp.z],
			["north", tp.x, tp.z - TREE_START],
			["south", tp.x, tp.z + TREE_START],
		]:
			await _walk_tree(island, target, str(side[0]), float(side[1]), float(side[2]))
	await _walk_full_lane(island)
	await _walk_straight_lane(island, ANCHOR.y)
	if absf(crystal_pos.z - ANCHOR.y) > 0.01:
		await _walk_straight_lane(island, crystal_pos.z)
	_width_at_crystal(island, ANCHOR.y, "fixed")
	if absf(crystal_pos.z - ANCHOR.y) > 0.01:
		_width_at_crystal(island, crystal_pos.z, "crystal")
	await _walk_across_lane(island, ANCHOR.y)
	if absf(crystal_pos.z - ANCHOR.y) > 0.01:
		await _walk_across_lane(island, crystal_pos.z)
	game.island.hour.apply_hour("green-noon", false)
	await _stills(island)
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
	var until := Time.get_ticks_msec() + 40000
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


func _floor(island, x: float, z: float) -> float:
	var h := float(island._terrain_height(x, z))
	if not is_finite(h) or h == INF:
		h = float(island._ground_at(x, z))
	return h


func _scan_crystals(island) -> void:
	var node: Node = island.find_child("PeaksStarCrystals", true, false)
	var best := 9999.0
	var all: Array = []
	if node is MultiMeshInstance3D and (node as MultiMeshInstance3D).multimesh != null:
		var item := node as MultiMeshInstance3D
		var mm: MultiMesh = item.multimesh
		var count: int = mm.visible_instance_count if mm.visible_instance_count >= 0 else mm.instance_count
		for i in count:
			var xf: Transform3D = item.global_transform * mm.get_instance_transform(i)
			var sc := xf.basis.get_scale().x
			var d := Vector2(xf.origin.x - ANCHOR.x, xf.origin.z - ANCHOR.y).length()
			all.append([i, xf.origin, sc, d])
			if d < best:
				best = d
				crystal_idx = i
				crystal_pos = xf.origin
				crystal_scale = sc
	_check(crystal_idx >= 0 and best < 3.0,
		"751 nearest crystal to (-12.6, 5.6) is idx %d at (%.2f,%.2f) scale %.2f, %.2f m from anchor" % [
			crystal_idx, crystal_pos.x, crystal_pos.z, crystal_scale, best])
	for row: Array in all:
		var p: Vector3 = row[1]
		print("QA751 crystal idx=%d pos=(%.2f,%.2f,%.2f) scale=%.2f dist_anchor=%.2f%s" % [
			int(row[0]), p.x, p.y, p.z, float(row[2]), float(row[3]),
			" <- target" if int(row[0]) == crystal_idx else ""])


func _scenery(island) -> Node:
	for ch in island.get_children():
		if ch.get_script() != null and String(ch.get_script().resource_path).ends_with("storybook_scenery.gd"):
			return ch
	return null


func _scan_trees(island) -> void:
	trees.clear()
	var scenery := _scenery(island)
	if scenery == null:
		print("QA751 trees scenery=missing")
		return
	var mm_trees: Array = []
	for child in scenery.get_children():
		if child is MultiMeshInstance3D and String(child.name).begins_with("ScatterTrees_") \
				and (child as MultiMeshInstance3D).multimesh != null:
			var item := child as MultiMeshInstance3D
			var mm: MultiMesh = item.multimesh
			var sp := String(item.name).substr("ScatterTrees_".length())
			var count: int = mm.visible_instance_count if mm.visible_instance_count >= 0 else mm.instance_count
			for i in count:
				var xf: Transform3D = item.global_transform * mm.get_instance_transform(i)
				mm_trees.append([xf.origin, sp, xf.basis.get_scale().x / 100.0])
	for child in scenery.get_children():
		if child is StaticBody3D:
			var body := child as StaticBody3D
			var cs := body.get_child(0) as CollisionShape3D if body.get_child_count() > 0 else null
			var cyl := cs.shape as CylinderShape3D if cs != null else null
			if cyl == null:
				continue
			var bp := body.global_position
			var matched := false
			for row: Array in mm_trees:
				var op: Vector3 = row[0]
				if Vector2(bp.x - op.x, bp.z - op.z).length() < 0.08 and absf(bp.y - op.y) < 0.12:
					matched = true
					trees.append({"pos": bp, "species": str(row[1]), "scale": float(row[2]),
						"r": cyl.radius, "h": cyl.height, "body": String(body.name)})
					break
			if not matched:
				trees.append({"pos": bp, "species": "?", "scale": cyl.radius / 0.34,
					"r": cyl.radius, "h": cyl.height, "body": String(body.name)})
	for t: Dictionary in trees:
		var p: Vector3 = t.pos
		var d := Vector2(p.x - ANCHOR.x, p.z - ANCHOR.y).length()
		if d < 8.0:
			print("QA751 tree near=1 body=%s species=%s pos=(%.2f,%.2f,%.2f) scale=%.3f r=%.3f h=%.3f dist_crystal_anchor=%.2f" % [
				str(t.body), str(t.species), p.x, p.y, p.z, float(t.scale), float(t.r), float(t.h), d])
	print("QA751 trees total=%d" % trees.size())


func _target_tree() -> Dictionary:
	var best := 9999.0
	var pick: Dictionary = {}
	for t: Dictionary in trees:
		var p: Vector3 = t.pos
		var d := Vector2(p.x - TREE_ANCHOR.x, p.z - TREE_ANCHOR.y).length()
		if d < best:
			best = d
			pick = t
	if not pick.is_empty():
		var p: Vector3 = pick.pos
		print("QA751 tree_target body=%s species=%s pos=(%.2f,%.2f,%.2f) scale=%.3f r=%.3f h=%.3f dist_old_spot=%.2f dist_crystal=%.2f" % [
			str(pick.body), str(pick.species), p.x, p.y, p.z, float(pick.scale), float(pick.r), float(pick.h),
			best, Vector2(p.x - crystal_pos.x, p.z - crystal_pos.z).length()])
	return pick


func _counts(island) -> void:
	var bodies: int = island.find_children("*", "StaticBody3D", true, false).size()
	var shapes: int = island.find_children("*", "CollisionShape3D", true, false).size()
	var dress = island.get("peaks_dress")
	var dress_bodies := 0
	var dress_parts: Array = []
	if dress != null:
		dress_bodies = dress.find_children("*", "StaticBody3D", true, false).size()
		for child in dress.get_children():
			if child is MultiMeshInstance3D and (child as MultiMeshInstance3D).multimesh != null:
				var item := child as MultiMeshInstance3D
				var mm: MultiMesh = item.multimesh
				dress_parts.append("%s:%d" % [String(item.name).replace("PeaksDress", ""), mm.instance_count])
	var crystals_node: Node = island.find_child("PeaksStarCrystals", true, false)
	var crystals := 0
	if crystals_node is MultiMeshInstance3D and (crystals_node as MultiMeshInstance3D).multimesh != null:
		crystals = (crystals_node as MultiMeshInstance3D).multimesh.instance_count
	var crystal_bodies: int = crystals_node.find_children("*", "StaticBody3D", true, false).size() if crystals_node != null else 0
	print("QA751 counts solids_bodies=%d solids_shapes=%d crystals=%d crystal_bodies=%d dress_bodies=%d parts=%s" % [
		bodies, shapes, crystals, crystal_bodies, dress_bodies, str(dress_parts)])


func _aabb_bottom(xf: Transform3D, box: AABB) -> float:
	var lo := 1.0e9
	for i in 8:
		var corner := Vector3(
			box.position.x + (box.size.x if i & 1 else 0.0),
			box.position.y + (box.size.y if i & 2 else 0.0),
			box.position.z + (box.size.z if i & 4 else 0.0))
		lo = minf(lo, float((xf * corner).y))
	return lo


func _ground_check(island) -> void:
	var checked := 0
	var float_count := 0
	var sink_count := 0
	var worst := -999.0
	var worst_at := ""
	var lowest := 999.0
	var blocks: Array = []
	var dress = island.get("peaks_dress")
	if dress != null:
		for child in dress.get_children():
			if child is MultiMeshInstance3D and (child as MultiMeshInstance3D).multimesh != null:
				blocks.append([String(child.name), child])
	var crystals_node: Node = island.find_child("PeaksStarCrystals", true, false)
	if crystals_node is MultiMeshInstance3D:
		blocks.append(["PeaksStarCrystals", crystals_node])
	for block in blocks:
		var bname: String = str(block[0])
		var node := block[1] as MultiMeshInstance3D
		var mm: MultiMesh = node.multimesh
		if mm == null or mm.mesh == null:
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
	print("QA751 ground tag=%s checked=%d floating_gt_0.30=%d sink_lt_-1.20=%d worst_gap=%.2f at=%s lowest_gap=%.2f" % [
		tag, checked, float_count, sink_count, worst, worst_at, lowest])
	_check(checked > 0 and float_count == 0, "751 no Peaks dress/crystal prop floats (worst bottom gap %.2f m at %s)" % [worst, worst_at])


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
	var dress = island.get("peaks_dress")
	if dress != null:
		for child in dress.get_children():
			var cname := String(child.name)
			if cname.contains("Boulders") or cname.contains("Posts"):
				_collect_blocks(child, cname, blocks)
	var crystals_node: Node = island.find_child("PeaksStarCrystals", true, false)
	_collect_blocks(crystals_node, "Crystals", blocks)
	var overlaps := 0
	var worst := 999.0
	var worst_pair := ""
	for i in blocks.size():
		var ai: Array = blocks[i]
		var api: Vector2 = ai[1]
		if Vector2(api.x - ANCHOR.x, api.y - ANCHOR.y).length() < 8.0:
			print("QA751 block label=%s at=(%.2f,%.2f) radius=%.2f" % [str(ai[0]), api.x, api.y, float(ai[2])])
		for j in range(i + 1, blocks.size()):
			var a: Array = blocks[i]
			var b: Array = blocks[j]
			var dist: float = (a[1] as Vector2).distance_to(b[1] as Vector2)
			var gap: float = dist - float(a[2]) - float(b[2])
			if gap < worst:
				worst = gap
				worst_pair = "%s@(%.1f,%.1f) / %s@(%.1f,%.1f)" % [
					str(a[0]), (a[1] as Vector2).x, (a[1] as Vector2).y,
					str(b[0]), (b[1] as Vector2).x, (b[1] as Vector2).y]
			if gap < -0.05:
				overlaps += 1
	print("QA751 overlap tag=%s blocks=%d overlaps=%d min_gap=%.2f pair=%s" % [
		tag, blocks.size(), overlaps, worst, worst_pair])
	_check(blocks.size() >= 10 and overlaps == 0,
		"751 no drawn crystal/boulder/post overlaps (min gap %.2f m: %s)" % [worst, worst_pair])
	_candidates(blocks)


func _seg_dist2(p: Vector2, a: Vector2, b: Vector2) -> float:
	var ab := b - a
	var t := clampf((p - a).dot(ab) / maxf(ab.length_squared(), 0.0001), 0.0, 1.0)
	return p.distance_to(a + ab * t)


func _tree_line_clear(z_or_x: float, horizontal: bool, a: Vector2, b: Vector2) -> float:
	var worst := 999.0
	for t: Dictionary in trees:
		var p: Vector3 = t.pos
		var tp := Vector2(p.x, p.z)
		var d := _seg_dist2(tp, a, b) - float(t.r) - CAPSULE_R
		worst = minf(worst, d)
	return worst


func _candidates(blocks: Array) -> void:
	for cand: Array in [
		[-12.6, 3.2], [-12.6, 2.8], [-13.2, 3.2], [-13.6, 3.2], [-13.8, 3.4],
		[-14.0, 3.0], [-11.8, 2.6], [-12.6, 8.2],
	]:
		var c := Vector2(float(cand[0]), float(cand[1]))
		var min_gap := 999.0
		var min_pair := ""
		for blk: Array in blocks:
			var bp: Vector2 = blk[1]
			var gap: float = c.distance_to(bp) - float(blk[2]) - _crystal_radius()
			if gap < min_gap:
				min_gap = gap
				min_pair = "%s@(%.1f,%.1f)" % [str(blk[0]), bp.x, bp.y]
		var lane_m := _tree_line_clear(c.y, true, Vector2(LANE_X, c.y), c)
		var north_m := _tree_line_clear(c.x, false, Vector2(c.x, c.y - START_R), c)
		var west_m := _tree_line_clear(c.x, false, Vector2(c.x - START_R, c.y), c)
		var south_m := _tree_line_clear(c.x, false, c, Vector2(c.x, c.y + START_R))
		var near_tree := 999.0
		for t: Dictionary in trees:
			var p: Vector3 = t.pos
			near_tree = minf(near_tree, c.distance_to(Vector2(p.x, p.z)) - float(t.r) - _crystal_radius())
		print("QA751 cand at=(%.2f,%.2f) block_gap=%.2f (%s) crystal_to_tree=%.2f lane_clear=%.2f north_clear=%.2f west_clear=%.2f south_clear=%.2f" % [
			c.x, c.y, min_gap, min_pair, near_tree, lane_m, north_m, west_m, south_m])


func _crystal_radius() -> float:
	var node: Node = game.island.find_child("PeaksStarCrystals", true, false)
	if node is MultiMeshInstance3D and (node as MultiMeshInstance3D).multimesh != null:
		var mm: MultiMesh = (node as MultiMeshInstance3D).multimesh
		if mm.mesh != null:
			var xf: Transform3D = (node as MultiMeshInstance3D).global_transform * mm.get_instance_transform(crystal_idx)
			return _radius_xz(mm.mesh, xf.basis)
	return 0.9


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
			var item2 := cur as MeshInstance3D
			if not item2.is_visible_in_tree() or item2.mesh == null:
				continue
			nodes += 1
			instances += 1
			surfaces += item2.mesh.get_surface_count()
			tris += item2.mesh.get_faces().size() / 3
			for s in item2.mesh.get_surface_count():
				var mat2: Material = item2.get_active_material(s)
				if mat2 != null:
					active[mat2.get_instance_id()] = true
					keys[_mat_key(mat2)] = true
	var frame_draws := 0.0
	var frame_prims := 0.0
	for i in 6:
		await RenderingServer.frame_post_draw
		frame_draws += float(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
		frame_prims += float(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
	frame_draws /= 6.0
	frame_prims /= 6.0
	print("QA751 stats tag=%s view=%s hour=golden nodes=%d surfaces=%d instances=%d tris=%d materials=%d material_keys=%d frame_draws=%.1f frame_prims=%.1f" % [
		tag, vtag, nodes, surfaces, instances, tris, active.size(), keys.size(), frame_draws, frame_prims])
	return {"nodes": nodes, "surfaces": surfaces, "instances": instances, "tris": tris,
		"materials": active.size(), "keys": keys.size(), "frame_draws": frame_draws, "frame_prims": frame_prims}


func _place_shot(island, sx: float, sz: float, look: Vector3) -> void:
	_force_play()
	explorer.velocity = Vector3.ZERO
	explorer.global_position = Vector3(sx, _floor(island, sx, sz) + 0.10, sz)
	explorer.third_person = true
	_aim_shot_at(look)
	await _seconds(0.6)
	explorer.camera.make_current()
	await _frames(10)
	game.hud.visible = false


func _arrival_stats(island) -> void:
	game.island.hour.apply_hour("golden", false)
	await _place_shot(island, 0.0, 30.0, Vector3(0.0, _floor(island, 0.0, 14.0) + 3.4, 14.0))
	await _mesh_stats(island, "arrival")


func _walk_reach(island, side: String, sx: float, sz: float) -> void:
	var cx := crystal_pos.x
	var cz := crystal_pos.z
	_force_play()
	explorer.third_person = true
	explorer.velocity = Vector3.ZERO
	explorer.global_position = Vector3(sx, _floor(island, sx, sz) + 0.10, sz)
	_force_play()
	_aim_shot_at(Vector3(cx, _floor(island, cx, cz) + 1.0, cz))
	await _seconds(0.5)
	_force_play()
	var start: Vector3 = explorer.global_position
	var prev := start
	var frames := 0
	var stall := 0
	var in_a_row := 0
	var max_stall := 0
	var at160 := -1.0
	var f160 := 0
	var stop_dist := -1.0
	var collected := false
	_key(KEY_W, true)
	while frames < REACH_MAX_FRAMES:
		await physics_frame
		frames += 1
		if not explorer.active:
			_force_play()
		var p: Vector3 = explorer.global_position
		var d := Vector2(p.x - cx, p.z - cz).length()
		if at160 < 0.0 and d <= REACH_R:
			at160 = d
			f160 = frames
		if d <= STOP_R:
			stop_dist = d
			collected = true
			break
		if frames > 6 and Vector2(p.x - prev.x, p.z - prev.z).length() < 0.002:
			stall += 1
			in_a_row += 1
			max_stall = maxi(max_stall, in_a_row)
		else:
			in_a_row = 0
		prev = p
	_key(KEY_W, false)
	await _frames(8)
	_force_play()
	var endp: Vector3 = explorer.global_position
	var end_dist := Vector2(endp.x - cx, endp.z - cz).length()
	print("QA751 reach tag=%s side=%s crystal=(%.2f,%.2f) start=(%.2f,%.2f) frames=%d stall=%d max_stall=%d at160=%.2f f160=%d stop_dist=%.2f end=(%.2f,%.2f) end_dist=%.2f collected=%s" % [
		tag, side, cx, cz, start.x, start.z, frames, stall, max_stall,
		at160, f160, stop_dist, endp.x, endp.z, end_dist, str(collected)])
	_check(collected and stall == 0,
		"751 reach %s: collected=%s end %.2f m, stall %d" % [side, str(collected), end_dist, stall])
	if side == "north":
		_check(end_dist <= 1.43, "751 north reach is at or below 1.43 m (%.2f m)" % end_dist)
	elif side == "west":
		_check(end_dist <= 1.51, "751 west reach is at or below 1.51 m (%.2f m)" % end_dist)
	elif side == "south":
		_check(end_dist <= 1.35, "751 south reach is at or below 1.35 m (%.2f m)" % end_dist)


func _walk_tree(island, tree: Dictionary, side: String, sx: float, sz: float) -> void:
	var tp: Vector3 = tree.pos
	var r := float(tree.r)
	_force_play()
	explorer.third_person = true
	explorer.velocity = Vector3.ZERO
	explorer.global_position = Vector3(sx, _floor(island, sx, sz) + 0.10, sz)
	_force_play()
	explorer.rotation.y = _yaw_to(Vector3(tp.x, tp.y, tp.z))
	explorer.look_pitch = 0.0
	await _seconds(0.5)
	_force_play()
	var prev: Vector3 = explorer.global_position
	var start: Vector3 = prev
	var frames := 0
	var stall := 0
	var in_a_row := 0
	var max_stall := 0
	var min_dist := 9999.0
	_key(KEY_W, true)
	while frames < TREE_MAX_FRAMES:
		await physics_frame
		frames += 1
		if not explorer.active:
			_force_play()
		var p: Vector3 = explorer.global_position
		var d := Vector2(p.x - tp.x, p.z - tp.z).length()
		min_dist = minf(min_dist, d)
		if frames > 6 and Vector2(p.x - prev.x, p.z - prev.z).length() < 0.002:
			stall += 1
			in_a_row += 1
			max_stall = maxi(max_stall, in_a_row)
			if in_a_row >= TREE_STALL_STOP:
				break
		else:
			in_a_row = 0
		prev = p
	_key(KEY_W, false)
	await _frames(8)
	_force_play()
	var endp: Vector3 = explorer.global_position
	var stop_dist := Vector2(endp.x - tp.x, endp.z - tp.z).length()
	var feet_inside := min_dist < r - 0.001
	var capsule_gap := stop_dist - r - CAPSULE_R
	print("QA751 treewalk tag=%s side=%s tree=(%.2f,%.2f) r=%.3f start=(%.2f,%.2f) frames=%d stall=%d max_stall=%d stop_dist=%.3f min_dist=%.3f feet_inside=%s capsule_gap=%.3f" % [
		tag, side, tp.x, tp.z, r, start.x, start.z, frames, stall, max_stall, stop_dist, min_dist, str(feet_inside), capsule_gap])
	_check(not feet_inside and stop_dist > r,
		"751 tree %s: child stopped at %.2f m from trunk centre (r %.2f), feet outside" % [side, stop_dist, r])


func _walk_leg(island, wx: float, wz: float, stop_r: float, max_frames: int) -> Dictionary:
	_force_play()
	explorer.third_person = true
	_aim_shot_at(Vector3(wx, _floor(island, wx, wz) + 1.0, wz))
	await _frames(2)
	_force_play()
	var prev: Vector3 = explorer.global_position
	var frames := 0
	var stall := 0
	var in_a_row := 0
	var max_stall := 0
	var moved := 0.0
	var arrived := false
	var stuck := false
	_key(KEY_W, true)
	while frames < max_frames:
		await physics_frame
		frames += 1
		if not explorer.active:
			_force_play()
		var p: Vector3 = explorer.global_position
		var step := Vector2(p.x - prev.x, p.z - prev.z).length()
		moved += step
		var d := Vector2(p.x - wx, p.z - wz).length()
		if d <= stop_r:
			arrived = true
			break
		if frames > 6 and step < 0.002:
			stall += 1
			in_a_row += 1
			max_stall = maxi(max_stall, in_a_row)
			if in_a_row >= TREE_STALL_STOP:
				stuck = true
				break
		else:
			in_a_row = 0
		prev = p
	_key(KEY_W, false)
	await _frames(4)
	_force_play()
	var endp: Vector3 = explorer.global_position
	return {"frames": frames, "stall": stall, "max_stall": max_stall, "moved": moved,
		"arrived": arrived, "stuck": stuck, "end": endp}


func _walk_full_lane(island) -> void:
	_force_play()
	explorer.third_person = true
	explorer.velocity = Vector3.ZERO
	explorer.global_position = Vector3(0.0, _floor(island, 0.0, 31.2) + 0.10, 31.2)
	_force_play()
	_aim_shot_at(Vector3(0.0, _floor(island, 0.0, 17.5) + 1.5, 17.5))
	await _seconds(0.5)
	_force_play()
	var total_frames := 0
	var total_stall := 0
	var max_stall := 0
	var total_moved := 0.0
	var stuck_at := ""
	var legs: Array = []
	for wp: Array in LANE_WAYPOINTS:
		var wx := float(wp[0])
		var wz := float(wp[1])
		var res: Dictionary = await _walk_leg(island, wx, wz, 0.7, 420)
		total_frames += int(res.frames)
		total_stall += int(res.stall)
		max_stall = maxi(max_stall, int(res.max_stall))
		total_moved += float(res.moved)
		var endp: Vector3 = res.end
		legs.append("(%.1f,%.1f)->(%.2f,%.2f) f=%d st=%d arr=%s" % [wx, wz, endp.x, endp.z, int(res.frames), int(res.stall), str(res.arrived)])
		if not bool(res.arrived) or bool(res.stuck):
			stuck_at = "waypoint(%.1f,%.1f) at (%.2f,%.2f)" % [wx, wz, endp.x, endp.z]
			break
	print("QA751 lanewalk tag=%s frames=%d stall=%d max_stall=%d moved=%.2f stuck_at=%s legs=%s" % [
		tag, total_frames, total_stall, max_stall, total_moved, stuck_at, str(legs)])
	_check(stuck_at.is_empty() and total_stall == 0,
		"751 full lane walk: %d frames, %.1f m, 0 stall, no stuck point" % [total_frames, total_moved])


func _walk_straight_lane(island, linear_z: float) -> void:
	var cz := linear_z
	_force_play()
	explorer.third_person = true
	explorer.velocity = Vector3.ZERO
	var sz := cz + 4.0
	var ez := cz - 4.0
	explorer.global_position = Vector3(0.0, _floor(island, 0.0, sz) + 0.10, sz)
	_force_play()
	_aim_shot_at(Vector3(0.0, _floor(island, 0.0, ez) + 1.0, ez))
	await _seconds(0.5)
	_force_play()
	var prev: Vector3 = explorer.global_position
	var start: Vector3 = prev
	var frames := 0
	var stall := 0
	var moved := 0.0
	_key(KEY_W, true)
	while frames < 360:
		await physics_frame
		frames += 1
		if not explorer.active:
			_force_play()
		var p: Vector3 = explorer.global_position
		moved += Vector2(p.x - prev.x, p.z - prev.z).length()
		if p.z <= ez:
			break
		if frames > 6 and Vector2(p.x - prev.x, p.z - prev.z).length() < 0.002:
			stall += 1
		prev = p
	_key(KEY_W, false)
	await _frames(6)
	_force_play()
	var endp: Vector3 = explorer.global_position
	print("QA751 straightlane tag=%s crystal_z=%.2f start=(%.2f,%.2f) end=(%.2f,%.2f) frames=%d stall=%d moved=%.2f" % [
		tag, cz, start.x, start.z, endp.x, endp.z, frames, stall, moved])
	_check(stall == 0 and endp.z <= ez + 0.05,
		"751 straight lane walk through z %.2f: %.1f m, 0 stall" % [cz, moved])


func _shape_hit(p: Vector3) -> String:
	var shape := SphereShape3D.new()
	shape.radius = CAPSULE_R
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = shape
	q.transform = Transform3D(Basis(), p)
	q.collision_mask = 1
	q.collide_with_bodies = true
	q.collide_with_areas = false
	q.exclude = [explorer.get_rid()]
	var hits := (game.get_world_3d() as World3D).direct_space_state.intersect_shape(q, 1)
	if hits.is_empty():
		return ""
	var col: Node = hits[0].collider as Node
	return String(col.name) if col != null else "?"


func _width_at_crystal(island, linear_z: float, row: String) -> void:
	var cz := linear_z
	var y := _floor(island, 0.0, cz) + 0.6
	var west := -1.0
	var west_hit := ""
	var x := 0.0
	while x <= 30.0:
		var h := _shape_hit(Vector3(-x, y, cz))
		if h != "":
			west = x
			west_hit = h
			break
		x += 0.05
	var east := -1.0
	var east_hit := ""
	x = 0.0
	while x <= 30.0:
		var h2 := _shape_hit(Vector3(x, y, cz))
		if h2 != "":
			east = x
			east_hit = h2
			break
		x += 0.05
	var width := (west if west >= 0.0 else 30.0) + (east if east >= 0.0 else 30.0)
	print("QA751 width tag=%s row=%s z=%.2f west=%.2f (%s) east=%.2f (%s) width=%s%.2f" % [
		tag, row, cz, west, west_hit, east, east_hit, ">=" if east < 0.0 or west < 0.0 else "", width])
	_check((west >= 4.0 or west < 0.0) and (east >= 4.0 or east < 0.0),
		"751 lane width at row %s z %.2f: %s%.2f m (west %.2f, east %s)" % [
			row, cz, ">=" if east < 0.0 or west < 0.0 else "", width, west, ("open 30+" if east < 0.0 else "%.2f" % east)])


func _walk_across_lane(island, linear_z: float) -> void:
	var cz := linear_z
	_force_play()
	explorer.third_person = true
	explorer.velocity = Vector3.ZERO
	explorer.global_position = Vector3(-5.5, _floor(island, -5.5, cz) + 0.10, cz)
	_force_play()
	_aim_shot_at(Vector3(5.5, _floor(island, 5.5, cz) + 1.0, cz))
	await _seconds(0.5)
	_force_play()
	var prev: Vector3 = explorer.global_position
	var frames := 0
	var stall := 0
	_key(KEY_W, true)
	while frames < 420:
		await physics_frame
		frames += 1
		if not explorer.active:
			_force_play()
		var p: Vector3 = explorer.global_position
		if p.x >= 5.4:
			break
		if frames > 6 and Vector2(p.x - prev.x, p.z - prev.z).length() < 0.002:
			stall += 1
		prev = p
	_key(KEY_W, false)
	await _frames(6)
	_force_play()
	var endp: Vector3 = explorer.global_position
	print("QA751 acrosslane tag=%s z=%.2f start=(-5.50,%.2f) end=(%.2f,%.2f) frames=%d stall=%d crossed=%s" % [
		tag, cz, cz, endp.x, endp.z, frames, stall, str(endp.x >= 5.4)])
	_check(endp.x >= 5.4 and stall == 0,
		"751 cross-lane walk at z %.2f from x -5.5 to %.2f passes with 0 stall" % [cz, endp.x])


func _stills(island) -> void:
	if still_dir.is_empty() or DisplayServer.get_name() == "headless":
		return
	var cz := crystal_pos.z
	var cx := crystal_pos.x
	var look := Vector3(cx, _floor(island, cx, cz) + 1.1, cz)
	await _place_shot(island, LANE_X, cz, look)
	await _save_still("crystal-lane")
	await _place_shot(island, cx, cz - 5.0, look)
	await _save_still("crystal-north")


func _save_still(vtag: String) -> void:
	game.hud.visible = false
	for i in 3:
		await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	img.convert(Image.FORMAT_RGB8)
	var name_text := "751-%s-%s-noon.png" % [tag, vtag]
	img.save_png(still_dir.path_join(name_text))
	print("QA751 still saved %s" % name_text)
