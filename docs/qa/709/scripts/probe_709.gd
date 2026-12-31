extends "res://tools/qa/qa_base.gd"

## Piece 709 probe: The Whispering Words opened up. Measures WordsDress and
## shared-scatter counts, visible mesh/draw/triangle/material counts at arrival,
## mid-zone, edge and one story stop, captures stills at dusk (day) and green-noon,
## checks the 436 targets against the real runtime, checks grounded props and
## core overlaps, and walks the arrival lane, far side, both edges and all 11
## stops with injected W. Prints QA709 lines.
## Args: <still_dir>. Env: STARLIGHT_QA_709_TAG.

const VIEWS := [
	["arrival", 0.0, 30.0, 0.0, 2.6, 14.0],
	["mid", 0.0, 21.0, 0.0, 2.6, 14.0],
	["edge", 18.0, 26.0, 0.0, 2.6, 14.0],
	["stop", -18.0, 22.0, -18.0, 1.4, 16.0],
]
const HOURS_SHOW := ["dusk", "green-noon"]
const LABEL_HOUR := {"dusk": "day", "green-noon": "noon"}

var still_dir := ""
var tag := "run"


func _scenario() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		still_dir = args[0]
	tag = OS.get_environment("STARLIGHT_QA_709_TAG")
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
	game._load_island("words")
	await _wait_island("words")
	_force_play()
	game.hud.visible = false
	if not explorer.third_person:
		explorer.toggle_view()
		await _frames(6)
	var island = game.island
	_check(island != null and island.id == "words", "709 loaded The Whispering Words")
	var vps: Vector2 = root.get_visible_rect().size
	print("QA709 window tag=%s image=%dx%d logical=%.0fx%.0f display=%s" % [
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
			if hour == "dusk":
				await _mesh_stats(island, vtag)
			await _capture_still(vtag, hour)
	game.island.hour.apply_hour("dusk", false)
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
	var name_text := "709-%s-%s-%s.png" % [tag, vtag, str(LABEL_HOUR.get(hour, hour))]
	img.save_png(still_dir.path_join(name_text))


func _mm_visible(node: Node) -> int:
	if node is MultiMeshInstance3D and (node as MultiMeshInstance3D).multimesh != null:
		var mm: MultiMesh = (node as MultiMeshInstance3D).multimesh
		return mm.visible_instance_count if mm.visible_instance_count >= 0 else mm.instance_count
	return 0


func _dress_counts(island) -> void:
	var parts := {}
	var words_total := 0
	var dress = island.get("words_dress")
	if dress != null:
		for child in dress.get_children():
			if child is MultiMeshInstance3D and (child as MultiMeshInstance3D).multimesh != null:
				var n := _mm_visible(child)
				if String(child.name).begins_with("Words"):
					parts[String(child.name)] = n
					words_total += n
	var lanterns := 0
	var lights := 0
	if dress != null:
		for child in dress.get_children():
			if String(child.name).begins_with("WordsTrailLantern"):
				lanterns += 1
				lights += child.find_children("*", "Light3D", true, false).size()
	var scatter := {}
	var scatter_total := 0
	_game_scatter(island, scatter)
	for k in scatter:
		scatter_total += int(scatter[k])
	var dress_all := words_total + scatter_total
	var solids := 0
	for child in island.get_children():
		if child is StorybookScenery:
			for sub in child.get_children():
				if sub is StaticBody3D:
					solids += 1
	print("QA709 dress tag=%s words_mm=%d trail_lanterns=%d trail_lights=%d scatter=%d all=%d scatter_solids=%d parts=%s scatter_parts=%s" % [
		tag, words_total, lanterns, lights, scatter_total, dress_all, solids, str(parts), str(scatter)])
	_check(words_total > 0 and words_total <= 900, "709 Words dress stays inside the 441 bar 1..900 (%d)" % words_total)
	_check(solids >= 24, "709 Words shared scatter keeps at least 24 solid trees/rocks (%d)" % solids)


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


func _qa_436_targets(island) -> void:
	var dress = island.get("words_dress")
	var gone := true
	for nm in ["WordsGate", "WordsFrameCanopy", "WordsFrameBoulders", "WordsFrameStones"]:
		if island.find_child(nm, true, false) != null:
			gone = false
	var arch: Node = island.find_child("WordsStoryArch", true, false)
	var arch_meshes := 0 if arch == null else arch.find_children("*", "MeshInstance3D", true, false).size()
	var lm: Node3D = island.get("landmark") as Node3D
	var stage: Node = null if lm == null else lm.find_child("StorysongStage", true, false)
	var stage_meshes := 0 if stage == null else stage.find_children("*", "MeshInstance3D", true, false).size()
	var poles := _mm_named(dress, "WordsBuntingPoles")
	var knobs := _mm_named(dress, "WordsBuntingKnobs")
	var flags := _mm_named(dress, "WordsBuntingFlags")
	var ropes := _mm_named(dress, "WordsBuntingRopes")
	var straw := _mm_named(dress, "WordsDressGrass")
	var peb_d := _mm_named(dress, "WordsDressPebbles")
	var peb_t := _mm_named(dress, "WordsTrailPebbles")
	var trail_straw := _mm_named(dress, "WordsTrailStraw")
	var sz_min := 99.0
	var sz_max := 0.0
	var grass_node: Node = island.find_child("WordsDressGrass", true, false)
	if grass_node is MultiMeshInstance3D and (grass_node as MultiMeshInstance3D).multimesh != null:
		var mm: MultiMesh = (grass_node as MultiMeshInstance3D).multimesh
		for i in mm.visible_instance_count if mm.visible_instance_count >= 0 else mm.instance_count:
			var nominal: float = mm.get_instance_transform(i).basis.get_scale().x / 1.15
			sz_min = minf(sz_min, nominal)
			sz_max = maxf(sz_max, nominal)
	var def: Dictionary = island.definition
	var stops: Array[Vector2] = []
	for spec: Dictionary in def.get("stations", []) + def.get("puzzles", []):
		var at := AdventureContent.vec(spec.get("at", [0, 0, 0]))
		stops.append(Vector2(at.x, at.z))
	var min_gap := 1.0e9
	for i in stops.size():
		for j in range(i + 1, stops.size()):
			min_gap = minf(min_gap, stops[i].distance_to(stops[j]))
	print("QA709 targets tag=%s gate_frame_gone=%s arch_meshes=%d stage_meshes=%d poles=%d knobs=%d flags=%d ropes=%d straw=%d straw_size=%.2f..%.2f dress_pebbles=%d trail_pebbles=%d trail_straw=%d stops=%d stop_min_gap=%.1f wonder=%s" % [
		tag, str(gone), arch_meshes, stage_meshes, poles, knobs, flags, ropes, straw, sz_min, sz_max,
		peb_d, peb_t, trail_straw, stops.size(), min_gap,
		str(island.get("landmark_target") is ZapTarget and not (island.get("wonder_line") as Array).is_empty())])
	_check(gone, "436 target: entry gate, canopy blobs and frame boulders are gone")
	_check(arch != null and arch_meshes == 1 and stage != null and stage_meshes == 11,
		"436 target: theatre arch and stage stand as one hero (arch %d mesh, stage %d meshes)" % [arch_meshes, stage_meshes])
	_check(island.get("landmark_target") is ZapTarget and not (island.get("wonder_line") as Array).is_empty(),
		"436 target: stage keeps its ray target and spoken wonder")
	_check(poles == 2 and knobs == 2 and flags >= 20 and flags <= 28 and ropes > 0 and ropes <= 30,
		"436 target: bunting is one span on 2 poles (%d poles, %d knobs, %d flags, %d ropes)" % [poles, knobs, flags, ropes])
	_check(straw > 0 and straw <= 280 and peb_t >= 60 and peb_t <= 100 and peb_d == 30 and peb_t == 88,
		"436 target: straw halved (<=280), trail pebbles 88 and dress pebbles 30 (straw %d, %d/%d)" % [straw, peb_d, peb_t])
	_check(sz_min >= 1.89 and sz_max <= 2.91, "436 target: straw clumps stay scale 1.9..2.9 (%.2f..%.2f)" % [sz_min, sz_max])
	_check(stops.size() == 11 and min_gap >= 8.0, "436 target: 11 story stops min gap >= 8 m (%d, %.1f m)" % [stops.size(), min_gap])


func _stop_room(island) -> void:
	var def: Dictionary = island.definition
	var stops: Array[Vector2] = []
	for spec: Dictionary in def.get("stations", []) + def.get("puzzles", []):
		var at := AdventureContent.vec(spec.get("at", [0, 0, 0]))
		stops.append(Vector2(at.x, at.z))
	var pts: Array = []
	var dress = island.get("words_dress")
	if dress != null:
		for child in dress.get_children():
			if not (child is MultiMeshInstance3D) or (child as MultiMeshInstance3D).multimesh == null:
				continue
			var cname := String(child.name)
			if cname.begins_with("WordsBunting") or cname == "WordsDressLanternOrbs":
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
	print("QA709 stops tag=%s ground_pieces=%d nearest_stop_dist=%.2f within4m=%d within5m=%d" % [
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
	var dress = island.get("words_dress")
	if dress != null:
		for child in dress.get_children():
			if child is MultiMeshInstance3D and (child as MultiMeshInstance3D).multimesh != null:
				var bname := String(child.name)
				if bname in ["WordsDressLanternOrbs", "WordsBuntingKnobs", "WordsBuntingRopes", "WordsBuntingFlags"]:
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
	print("QA709 ground tag=%s checked=%d floating_gt_0.30=%d sink_lt_-1.20=%d worst_gap=%.2f at=%s lowest_gap=%.2f" % [
		tag, checked, float_count, sink_count, worst, worst_at, lowest])
	_check(checked > 0 and float_count == 0, "709 no grounded Words dress prop floats (worst bottom gap %.2f m at %s)" % [worst, worst_at])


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
	var dress = island.get("words_dress")
	var names := ["WordsDressBoulders", "WordsDressPosts", "WordsDressHueStones", "WordsDressBushes",
		"WordsTrailBoulders", "WordsTrailPosts", "WordsDressLanternPosts", "WordsBuntingPoles"]
	for nm in names:
		_collect_blocks(island.find_child(nm, true, false), nm, blocks)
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
				print("QA709 overlap_pair tag=%s gap=%.2f a=%s@(%.1f,%.1f) r=%.2f b=%s@(%.1f,%.1f) r=%.2f" % [
					tag, gap, str(a[0]), (a[1] as Vector2).x, (a[1] as Vector2).y, float(a[2]),
					str(b[0]), (b[1] as Vector2).x, (b[1] as Vector2).y, float(b[2])])
	print("QA709 overlap tag=%s blocks=%d overlaps=%d min_gap=%.2f pair=%s" % [
		tag, blocks.size(), overlaps, worst, worst_pair])
	_check(blocks.size() >= 20 and overlaps == 0,
		"709 no drawn core Words prop overlaps (min gap %.2f m: %s)" % [worst, worst_pair])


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
	print("QA709 stats tag=%s view=%s hour=dusk nodes=%d surfaces=%d instances=%d tris=%d materials=%d material_keys=%d frame_draws=%.1f frame_prims=%.1f" % [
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
	var start_dist := Vector2(start.x - tx, start.z - tz).length()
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
	print("QA709 walk tag=%s seg=%s frames=%d start=(%.2f,%.2f,%.2f) end=(%.2f,%.2f,%.2f) walked=%.2f remain=%.2f reached=%s end_clear=%.2f min_clear=%.2f max_clear=%.2f max_drop=%.2f holes=%d below=%d max_stall_far=%d floor=%s" % [
		tag, label, frames, start.x, start.y, start.z, endp.x, endp.y, endp.z, walked, remain_end, str(reached),
		endp.y - end_gy, min_clear, max_clear, max_drop, holes, below, max_stall_far, str(explorer.is_on_floor())])
	_check(holes == 0 and below == 0 and max_drop < 0.45,
		"709 walk %s has no hole and no fall-through (holes %d, below %d, max drop %.2f)" % [label, holes, below, max_drop])
	_check(reached and max_stall_far < 45,
		"709 walk %s reaches its target with no snag (reached %s, remain %.2f m, max stall far %d frames)" % [label, str(reached), remain_end, max_stall_far])
	if label.begins_with("stop:"):
		_check(absf(endp.y - end_gy) <= 0.60, "709 walk %s ends on the floor (clearance %.2f)" % [label, endp.y - end_gy])


func _walk_all(island) -> void:
	await _walk_segment(island, "arrival", 0.0, 31.2, 0.0, 16.8, 0.6, 420)
	await _walk_segment(island, "far_side", 0.0, 9.5, 0.0, -6.0, 0.6, 420)
	await _walk_segment(island, "edge_left", -14.5, 31.0, -14.5, 11.0, 0.6, 420)
	await _walk_segment(island, "edge_right", 14.5, 31.0, 14.5, 11.0, 0.6, 420)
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
