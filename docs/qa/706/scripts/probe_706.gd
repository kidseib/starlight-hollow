extends "res://tools/qa/qa_base.gd"

## Piece 706 probe: Pattern Peaks opened up. Measures dress pieces, visible
## mesh/draw/triangle/material counts at arrival, mid-zone and edge views,
## captures day stills (golden + green-noon), checks the 436 targets against the
## real runtime and walks the arrival lane with injected W. Prints QA706 lines.
## Args: <still_dir>. Env: STARLIGHT_QA_706_TAG.

const VIEWS := [
	["arrival", 0.0, 30.0, 0.0, 3.4, 14.0],
	["mid", 0.0, 21.0, 0.0, 3.4, 14.0],
	["edge", 18.0, 25.0, 0.0, 3.4, 14.0],
	["side", -7.0, 27.0, 0.0, 3.4, 14.0],
]
const HOURS_SHOW := ["golden", "green-noon"]
const LABEL_HOUR := {"golden": "day", "green-noon": "noon"}

var still_dir := ""
var tag := "run"


func _scenario() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		still_dir = args[0]
	tag = OS.get_environment("STARLIGHT_QA_706_TAG")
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
	if not explorer.third_person:
		explorer.toggle_view()
		await _frames(6)
	var island = game.island
	_check(island != null and island.id == "peaks", "706 loaded Pattern Peaks")
	var vps: Vector2 = root.get_visible_rect().size
	print("QA706 window tag=%s image=%dx%d logical=%.0fx%.0f display=%s" % [
		tag, root.get_texture().get_width(), root.get_texture().get_height(),
		vps.x, vps.y, DisplayServer.get_name()])
	_dress_counts(island)
	_qa_436_targets(island)
	_ground_check(island)
	_overlap_check(island)
	# Stills and counts at each view/hour (golden = the zone's day hour).
	for view: Array in VIEWS:
		var vtag: String = str(view[0])
		var sx: float = float(view[1])
		var sz: float = float(view[2])
		for hour: String in HOURS_SHOW:
			game.island.hour.apply_hour(hour, false)
			await _place_shot(island, sx, sz, Vector3(float(view[3]), float(island._ground_at(float(view[3]), float(view[5]))) + float(view[4]), float(view[5])))
			if hour == "golden":
				await _mesh_stats(island, vtag)
			await _capture_still(vtag, hour)
	# Walk the arrival lane with injected W input from the spawn toward the board.
	game.island.hour.apply_hour("golden", false)
	await _walk_lane(island)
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
	var name_text := "706-%s-%s-%s.png" % [tag, vtag, str(LABEL_HOUR.get(hour, hour))]
	img.save_png(still_dir.path_join(name_text))


func _mm_visible(node: Node) -> int:
	if node is MultiMeshInstance3D and (node as MultiMeshInstance3D).multimesh != null:
		var mm: MultiMesh = (node as MultiMeshInstance3D).multimesh
		return mm.visible_instance_count if mm.visible_instance_count >= 0 else mm.instance_count
	return 0


func _dress_counts(island) -> void:
	var parts := {}
	var peaks_total := 0
	var dress = island.get("peaks_dress")
	if dress != null:
		for child in dress.get_children():
			if child is MultiMeshInstance3D and (child as MultiMeshInstance3D).multimesh != null:
				var n := _mm_visible(child)
				parts[String(child.name)] = n
				peaks_total += n
	var crystals_node: Node = island.find_child("PeaksStarCrystals", true, false)
	var crystals := _mm_visible(crystals_node)
	var scatter := {}
	var scatter_total := 0
	_game_scatter(island, scatter)
	for k in scatter:
		scatter_total += int(scatter[k])
	var dress_all := peaks_total + crystals + scatter_total
	var solids := 0
	for child in island.get_children():
		if child is StorybookScenery:
			for sub in child.get_children():
				if sub is StaticBody3D:
					solids += 1
	print("QA706 dress tag=%s peaks_dress=%d crystals=%d scatter=%d all=%d scatter_solids=%d parts=%s scatter_parts=%s" % [
		tag, peaks_total, crystals, scatter_total, dress_all, solids, str(parts), str(scatter)])
	_check(peaks_total >= 260 and peaks_total <= 300, "706 PeaksDress stays in the 444 bar 260..300 (%d)" % peaks_total)
	_check(crystals == 8, "706 PeaksStarCrystals is 8 (%d)" % crystals)
	_check(solids >= 24, "706 Peaks shared scatter keeps at least 24 solid trees/rocks (%d)" % solids)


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


func _qa_436_targets(island) -> void:
	var lm: Node3D = island.get("landmark") as Node3D
	var crown: Node = island.find_child("PeaksSummitCrown", true, false)
	var spire := null if lm == null else lm.find_child("PeaksSpire", true, false)
	var crystals_node: Node = island.find_child("PeaksStarCrystals", true, false)
	var crystals := _mm_visible(crystals_node)
	var cscale_min := 99.0
	var cscale_max := 0.0
	if crystals_node is MultiMeshInstance3D and (crystals_node as MultiMeshInstance3D).multimesh != null:
		var mm: MultiMesh = (crystals_node as MultiMeshInstance3D).multimesh
		for i in mm.visible_instance_count if mm.visible_instance_count >= 0 else mm.instance_count:
			var sc: float = mm.get_instance_transform(i).basis.get_scale().x
			cscale_min = minf(cscale_min, sc)
			cscale_max = maxf(cscale_max, sc)
	var dress = island.get("peaks_dress")
	var pieces := 0
	if dress != null:
		for child in dress.get_children():
			if child is MultiMeshInstance3D:
				pieces += _mm_visible(child)
	var beat = island.get("character_beat")
	var bx := 9999.0
	var bz := 9999.0
	if beat != null and is_instance_valid(beat):
		bx = (beat as Node3D).global_position.x
		bz = (beat as Node3D).global_position.z
	var spawn := AdventureContent.vec(game.catalog.zones["peaks"].get("spawn", [0, 0, 0]))
	var hearth_axis := _seg_dist(bx, bz, Vector2(spawn.x, spawn.z), Vector2(0.0, 18.0))
	var spire_pos := Vector3.ZERO if lm == null else lm.global_position
	print("QA706 targets tag=%s crown=%s spire=%s spire_at=(%.2f,%.2f) crystals=%d cscale=%.2f..%.2f dress=%d hearth=(%.2f,%.2f) axis=%.2f wonder=%s" % [
		tag, str(crown != null), str(spire != null), spire_pos.x, spire_pos.z, crystals,
		cscale_min, cscale_max, pieces, bx, bz, hearth_axis,
		str(island.get("landmark_target") is ZapTarget and not (island.get("wonder_line") as Array).is_empty())])
	_check(crown == null and spire != null, "436 target: crown retired, spire is the one hero")
	_check(island.get("landmark_target") is ZapTarget and not (island.get("wonder_line") as Array).is_empty(),
		"436 target: spire keeps ray target and spoken wonder")
	_check(bx <= -16.2 and hearth_axis >= 16.2, "436 target: hearth is off the lane (x %.2f, axis %.2f)" % [bx, hearth_axis])


func _seg_dist(px: float, pz: float, a: Vector2, b: Vector2) -> float:
	var ab := b - a
	var t := clampf((Vector2(px, pz) - a).dot(ab) / maxf(ab.length_squared(), 0.0001), 0.0, 1.0)
	return Vector2(px, pz).distance_to(a + ab * t)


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
	print("QA706 ground tag=%s checked=%d floating_gt_0.30=%d sink_lt_-1.20=%d worst_gap=%.2f at=%s lowest_gap=%.2f" % [
		tag, checked, float_count, sink_count, worst, worst_at, lowest])
	_check(checked > 0 and float_count == 0, "706 no Peaks dress/crystal prop floats (worst bottom gap %.2f m at %s)" % [worst, worst_at])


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
	print("QA706 overlap tag=%s blocks=%d overlaps=%d min_gap=%.2f pair=%s" % [
		tag, blocks.size(), overlaps, worst, worst_pair])
	_check(blocks.size() >= 10 and overlaps == 0,
		"706 no drawn crystal/boulder/post overlaps (min gap %.2f m: %s)" % [worst, worst_pair])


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
			var n := 1
			nodes += 1
			instances += n
			surfaces += item.mesh.get_surface_count()
			tris += (item.mesh.get_faces().size() / 3) * n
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
	print("QA706 stats tag=%s view=%s hour=golden nodes=%d surfaces=%d instances=%d tris=%d materials=%d material_keys=%d frame_draws=%.1f frame_prims=%.1f" % [
		tag, vtag, nodes, surfaces, instances, tris, active.size(), keys.size(), frame_draws, frame_prims])
	return {"nodes": nodes, "surfaces": surfaces, "instances": instances, "tris": tris,
		"materials": active.size(), "keys": keys.size(), "frame_draws": frame_draws, "frame_prims": frame_prims}


func _lane_floor(island, x: float, z: float) -> float:
	var h: float = float(island._terrain_height(x, z))
	if not is_finite(h) or h == INF:
		h = float(island._ground_at(x, z))
	return h


func _walk_lane(island) -> void:
	var spawn := AdventureContent.vec(game.catalog.zones["peaks"].get("spawn", [0, 0, 0]))
	var sx := spawn.x
	var sz := minf(spawn.z, 31.2)
	_force_play()
	explorer.third_person = true
	explorer.velocity = Vector3.ZERO
	explorer.global_position = Vector3(sx, _lane_floor(island, sx, sz) + 0.08, sz)
	var look := Vector3(0.0, _lane_floor(island, 0.0, 18.0) + 1.6, 18.0)
	_aim_shot_at(look)
	await _seconds(0.5)
	_force_play()
	var start: Vector3 = explorer.global_position
	var prev_z := start.z
	var prev_y := start.y
	var min_clear := 99.0
	var max_clear := -99.0
	var below := 0
	var holes := 0
	var max_drop := 0.0
	var stall_frames := 0
	var max_stall := 0
	var frames := 0
	var blocked_at := ""
	_key(KEY_W, true)
	while frames < 900:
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
		if absf(p.z - prev_z) < 0.002 and p.z > 19.6:
			stall_frames += 1
			if stall_frames > max_stall:
				max_stall = stall_frames
			if stall_frames > 75 and blocked_at.is_empty():
				blocked_at = "(%.2f,%.2f,%.2f)" % [p.x, p.y, p.z]
		else:
			stall_frames = 0
		prev_z = p.z
		prev_y = p.y
		if p.z <= 19.6:
			break
	_key(KEY_W, false)
	await _seconds(0.3)
	_force_play()
	var endp: Vector3 = explorer.global_position
	var end_gy: float = _lane_floor(island, endp.x, endp.z)
	var walked := start.z - endp.z
	print("QA706 walk tag=%s frames=%d start=(%.2f,%.2f,%.2f) end=(%.2f,%.2f,%.2f) walked=%.2f end_clear=%.2f min_clear=%.2f max_clear=%.2f max_drop=%.2f holes=%d below=%d max_stall=%d blocked_at=%s floor=%s" % [
		tag, frames, start.x, start.y, start.z, endp.x, endp.y, endp.z, walked,
		endp.y - end_gy, min_clear, max_clear, max_drop, holes, below, max_stall, blocked_at,
		str(explorer.is_on_floor())])
	_check(walked >= 10.5 and endp.z <= 20.5, "706 injected W walks the arrival lane from z %.1f to %.1f (%.1f m)" % [start.z, endp.z, walked])
	_check(holes == 0 and below == 0 and max_drop < 0.35, "706 lane has no hole and no fall-through (holes %d, below %d, max drop %.2f)" % [holes, below, max_drop])
	_check(max_stall < 75, "706 lane has no snag (max stall %d frames)" % max_stall)
	_check(absf(endp.y - end_gy) <= 0.60, "706 child ends on the lane floor (clearance %.2f)" % (endp.y - end_gy))
