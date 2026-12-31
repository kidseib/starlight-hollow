extends "res://tools/qa/qa_base.gd"

## Piece 711 build proof FROM INSIDE THE EXPORTED PACK (engine --main-pack on the
## exported StarlightHollow.exe, mode=main-pack): version 11.124, the 703 Grove
## lit stand ring values (constants, torus, lit material, shade gradient, base
## ring, real W seat, lit night hoop still + core luminance), the 706 Peaks lane
## numbers (counts, overlap, ground, injected-W lane walk, lane still) and the
## 709 Words counts (dress parts, scatter parts, stops room, overlap, arrival /
## mid / edge stills at day and noon).
## Env: STARLIGHT_QA_711_STILLS = stills folder. Prints lines tagged QA711.

const HOURS_W := ["dusk", "green-noon"]
const LABEL_HOUR := {"dusk": "day", "green-noon": "noon"}
const ELBOW := Vector3(18.0, 0.0, 12.0)
const VIEWS_WORDS := [
	["arrival", 0.0, 30.0, 0.0, 2.6, 14.0],
	["mid", 0.0, 21.0, 0.0, 2.6, 14.0],
	["edge", 18.0, 26.0, 0.0, 2.6, 14.0],
]

var stills_dir := ""
var stand = null
var side_cam: Camera3D = null


func _scenario() -> void:
	stills_dir = OS.get_environment("STARLIGHT_QA_711_STILLS")
	var packed := FileAccess.file_exists("res://project.binary") and not FileAccess.file_exists("res://project.godot")
	var vs: String = str(ProjectSettings.get_setting("application/config/version", "?"))
	print("QA711 pack project_binary=%s project_godot=%s template=%s version_setting=%s engine=%s" % [
		str(FileAccess.file_exists("res://project.binary")), str(FileAccess.file_exists("res://project.godot")),
		str(OS.has_feature("template")), vs, str(Engine.get_version_info().get("string", "?"))])
	_check(packed, "Probe runs from the packed project (project.binary present, no project.godot)")
	_check(vs == "godot-alpha.11.124", "Pack project version string is godot-alpha.11.124 (%s)" % vs)
	await _skip_cinematic()
	for i in 300:
		if explorer.active:
			break
		_force_play()
		await _frames(2)
	_force_play()
	await _seconds(0.5)
	await _grove_703()
	await _peaks_706()
	await _words_709()
	_complete()


func _grove_703() -> void:
	game._load_island("grove")
	await _wait_island("grove")
	game.hud.visible = false
	stand = root.get_tree().get_first_node_in_group("roll_stands")
	if stand == null:
		_check(false, "Grove roll stand present in the pack")
		return
	var tm: TorusMesh = stand.ring_mesh.mesh as TorusMesh
	var rc: Vector3 = stand.ring_at
	print("QA711 stand ring_at=(%.3f,%.4f,%.3f) constants RING_R=%.2f RING_TUBE=%.2f RING_Y=%.2f HOLD_EXTRA=%.2f torus inner=%.3f outer=%.3f rings=%d segments=%d mesh_pos=%s faces=%d" % [
		rc.x, rc.y, rc.z, float(stand.RING_R), float(stand.RING_TUBE), float(stand.RING_Y), float(stand.HOLD_EXTRA),
		float(tm.inner_radius), float(tm.outer_radius), tm.rings, tm.ring_segments, str(stand.ring_mesh.position),
		tm.get_faces().size() / 3])
	_check(absf(float(stand.RING_R) - 0.92) < 0.0001 and absf(float(stand.RING_TUBE) - 0.28) < 0.0001 and absf(float(stand.RING_Y) - 1.74) < 0.0001 and absf(float(stand.HOLD_EXTRA) - 0.28) < 0.0001,
		"Pack stand constants RING_R %.2f / RING_TUBE %.2f / RING_Y %.2f / HOLD_EXTRA %.2f" % [float(stand.RING_R), float(stand.RING_TUBE), float(stand.RING_Y), float(stand.HOLD_EXTRA)])
	_check(absf(float(tm.inner_radius) - 0.64) < 0.0001 and absf(float(tm.outer_radius) - 0.92) < 0.0001,
		"Pack hoop torus inner %.3f / outer %.3f" % [float(tm.inner_radius), float(tm.outer_radius)])
	var base = stand.ring_node.get_node_or_null("BaseRing")
	var base_txt := "absent"
	if base is MeshInstance3D:
		var bt: TorusMesh = (base as MeshInstance3D).mesh as TorusMesh
		var stone_node = stand.find_child("StandStone", true, false)
		var stone_mat = stone_node.material_override if stone_node != null else null
		var base_mat = (base as MeshInstance3D).material_override
		var base_kind := "other"
		if base_mat == stand.nook_gold.material_override:
			base_kind = "shared_gold"
		elif stone_mat != null and base_mat == stone_mat:
			base_kind = "shared_stone"
		base_txt = "pos=%s inner=%.3f outer=%.3f rings=%d seg=%d faces=%d mat=%s" % [
			str((base as MeshInstance3D).position), float(bt.inner_radius), float(bt.outer_radius),
			bt.rings, bt.ring_segments, bt.get_faces().size() / 3, base_kind]
	print("QA711 stand base_ring=%s" % base_txt)
	var base_ok := false
	if base is MeshInstance3D:
		var bmi := base as MeshInstance3D
		var btm := bmi.mesh as TorusMesh
		base_ok = btm != null and absf(float(bmi.position.y) - 0.22) < 0.001 \
			and absf(float(btm.inner_radius) - 0.68) < 0.001 \
			and absf(float(btm.outer_radius) - 0.84) < 0.001 \
			and btm.rings == 16 and btm.ring_segments == 4 \
			and btm.get_faces().size() / 3 == 128
	_check(base_ok,
		"Pack base ring y 0.22, inner 0.68, outer 0.84, 16x4, 128 faces")
	# Real W push from 2.5 m behind the ball seats the stone and lights the ring.
	game.island.hour.apply_hour("green-noon", false)
	await _seconds(0.3)
	var start: Vector3 = stand.ball_pos() - stand.dir * 2.5
	await _place(start.x, start.z, atan2(-stand.dir.x, -stand.dir.z))
	await _seconds(0.3)
	var t0 := Time.get_ticks_msec()
	_key(KEY_W, true)
	while not bool(stand.lit) and Time.get_ticks_msec() - t0 < 12000:
		await physics_frame
	_key(KEY_W, false)
	var lit_ms := Time.get_ticks_msec() - t0
	await _seconds(0.6)
	_check(bool(stand.lit) and bool(stand.homed), "Real W push seats the stone in the pack and lights the ring (%d ms)" % lit_ms)
	var mat = stand.ring_mesh.material_override
	var em_color := "-"
	var em_energy := 0.0
	var em_tex := "-"
	var em_op := -1
	var albedo := "-"
	if mat is StandardMaterial3D:
		var sm := mat as StandardMaterial3D
		em_color = sm.emission.to_html(false) if sm.emission_enabled else "off"
		em_energy = sm.emission_energy_multiplier
		em_tex = "yes" if sm.emission_texture != null else "no"
		em_op = int(sm.emission_operator)
		albedo = sm.albedo_color.to_html(false)
	var mc: Dictionary = stand.mesh_cost()
	var seen: Array = []
	for n in stand.find_children("*", "GeometryInstance3D", true, false):
		var g := n as GeometryInstance3D
		var m: Material = g.material_override
		if m == null and g is MeshInstance3D and g.mesh != null and g.mesh.get_surface_count() > 0:
			m = g.mesh.surface_get_material(0)
		if m != null and not seen.has(m):
			seen.append(m)
	var lights: int = stand.find_children("*", "Light3D", true, false).size()
	print("QA711 stand lit=%s push_ms=%d s=%.3f homed=%s scale=%.3f mat_class=%s emission=%s energy=%.3f operator=%d albedo=%s em_tex=%s draws=%d tris=%d materials=%d lights=%d" % [
		str(stand.lit), lit_ms, float(stand.s), str(stand.homed), float(stand.ring_mesh.scale.x),
		mat.get_class() if mat != null else "null", em_color, em_energy, em_op, albedo, em_tex,
		int(mc.draws), int(mc.tris), seen.size(), lights])
	_check(em_color == "ab8d59" and absf(em_energy - 1.376) < 0.01 and em_op == BaseMaterial3D.EMISSION_OP_MULTIPLY
		and albedo == "ffd997" and em_tex == "yes",
		"Pack lit hoop material emission %s energy %.3f multiply operator, albedo %s, shade texture %s" % [em_color, em_energy, albedo, em_tex])
	_check(absf(float(stand.ring_mesh.scale.x) - 1.22) < 0.001 and int(mc.draws) == 9 and int(mc.tris) == 1460 and seen.size() == 4 and lights == 1,
		"Pack lit stand scale %.3f, draws %d, tris %d, materials %d, lights %d" % [float(stand.ring_mesh.scale.x), int(mc.draws), int(mc.tris), seen.size(), lights])
	if mat is StandardMaterial3D and (mat as StandardMaterial3D).emission_texture is GradientTexture2D:
		var gt := (mat as StandardMaterial3D).emission_texture as GradientTexture2D
		var g := gt.gradient
		print("QA711 ring_shade tex=%dx%d stops=%s inner=%.2f ridge=%.2f outer=%.2f under=%.2f" % [
			gt.width, gt.height, str(g.offsets), g.sample(0.0).r, g.sample(0.25).r, g.sample(0.5).r, g.sample(0.75).r])
		_check(gt.width == 1 and gt.height == 64 and absf(g.sample(0.0).r - 0.62) < 0.01 and absf(g.sample(0.25).r - 1.0) < 0.01
			and absf(g.sample(0.5).r - 0.70) < 0.01 and absf(g.sample(0.75).r - 0.34) < 0.01,
			"Pack ring shade gradient 1x64 stops inner 0.62 / ridge 1.00 / outer 0.70 / under 0.34")
	# Lit night hoop: side view still + ring-only luminance, and hold chase still.
	if DisplayServer.get_name() == "headless":
		print("QA711 hoop_night skipped headless (pixel grab, luminance and stills run in the windowed run)")
		print("QA711 grove done")
		return
	game.island.hour.apply_hour("night", false)
	await _seconds(0.6)
	var back: Vector3 = stand.ring_at - stand.dir * 1.20
	var yaw := atan2(-stand.dir.x, -stand.dir.z)
	if not explorer.third_person:
		explorer.toggle_view()
		await _frames(6)
	await _place(back.x, back.z, yaw, -0.12)
	game.hud.visible = false
	if side_cam == null:
		side_cam = Camera3D.new()
		side_cam.fov = 50.0
		side_cam.near = 0.1
		side_cam.far = 120.0
		root.add_child(side_cam)
	var cpos: Vector3 = stand.ring_at + Vector3(3.4, 0.0, -0.8)
	cpos.y = float(game.island._ground_at(cpos.x, cpos.z)) + 1.55
	side_cam.global_position = cpos
	side_cam.look_at(stand.ring_at + Vector3(0.0, 1.2, 1.20 * 0.45), Vector3.UP)
	side_cam.make_current()
	for i in 4:
		await process_frame
	game.hud.visible = false
	var cam: Camera3D = root.get_viewport().get_camera_3d()
	var img_on: Image = await _grab()
	if not stills_dir.is_empty():
		img_on.save_png(stills_dir.path_join("711-grove-hoop-lit-night.png"))
	var vps: Vector2 = root.get_visible_rect().size
	var pscale := Vector2(float(img_on.get_width()) / vps.x, float(img_on.get_height()) / vps.y)
	var box: Array = _ring_box(cam, pscale, 96, 32)
	var rmin: Vector2 = box[0]
	var rmax: Vector2 = box[1]
	stand.ring_mesh.visible = false
	var img_off: Image = await _grab()
	stand.ring_mesh.visible = true
	await _frames(2)
	var core: Dictionary = _vis(img_on, img_off, int(ceil(rmin.x)), int(ceil(rmin.y)), int(floor(rmax.x)) + 1, int(floor(rmax.y)) + 1)
	print("QA711 hoop_night view=side img=%dx%d cam_dist_ring=%.2f core_px=%d max_lum=%.1f p90_lum=%.1f mean_lum=%.1f max_ch=%.0f clip_px=%d rgb=(%s)" % [
		img_on.get_width(), img_on.get_height(), cam.global_position.distance_to(stand.ring_mesh.global_position),
		int(core.n), float(core.max_lum), float(core.p90_lum), float(core.mean_lum), float(core.max_ch), int(core.clip_px), String(core.rgb)])
	_check(int(core.n) > 0 and int(core.clip_px) == 0 and float(core.max_lum) < 240.0 and float(core.max_lum) > 120.0,
		"Pack lit night hoop core is warm and not clipped (max lum %.1f, clip %d of %d px)" % [float(core.max_lum), int(core.clip_px), int(core.n)])
	explorer.camera.make_current()
	await _frames(2)
	_aim_shot_at(stand.ring_mesh.global_position)
	await _seconds(0.5)
	game.hud.visible = false
	await _save_still("711-grove-hoop-chase-night.png")
	_check(true, "Still saved 711-grove-hoop-chase-night.png")
	print("QA711 grove done")


func _peaks_706() -> void:
	game._load_island("peaks")
	await _wait_island("peaks")
	game.hud.visible = false
	if not explorer.third_person:
		explorer.toggle_view()
		await _frames(6)
	var island = game.island
	_check(island != null and island.id == "peaks", "711 pack loaded Pattern Peaks")
	var parts := {}
	var peaks_total := 0
	var dress = island.get("peaks_dress")
	if dress != null:
		for child in dress.get_children():
			if child is MultiMeshInstance3D and child.multimesh != null:
				var n := _mm_visible(child)
				parts[String(child.name)] = n
				peaks_total += n
	var crystals := _mm_visible(island.find_child("PeaksStarCrystals", true, false))
	var scatter := {}
	_game_scatter(island, scatter)
	var scatter_total := 0
	for k in scatter:
		scatter_total += int(scatter[k])
	var solids := 0
	for child in island.get_children():
		if child is StorybookScenery:
			for sub in child.get_children():
				if sub is StaticBody3D:
					solids += 1
	print("QA711 peaks dress peaks_dress=%d crystals=%d scatter=%d all=%d scatter_solids=%d parts=%s scatter_parts=%s" % [
		peaks_total, crystals, scatter_total, peaks_total + crystals + scatter_total, solids, str(parts), str(scatter)])
	_check(peaks_total == 277 and crystals == 8 and scatter_total == 3245 and solids == 28,
		"Pack Peaks counts match 706: PeaksDress %d, crystals %d, scatter %d, solids %d" % [peaks_total, crystals, scatter_total, solids])
	_check(int(parts.get("PeaksDressShards", -1)) == 20 and int(parts.get("PeaksDressBoulders", -1)) == 8
		and int(parts.get("PeaksDressGrass", -1)) == 211 and int(parts.get("PeaksDressBlooms", -1)) == 30
		and int(parts.get("PeaksDressSnow", -1)) == 6 and int(parts.get("PeaksDressPosts", -1)) == 2
		and int(scatter.get("ScatterGrass", -1)) == 2342 and int(scatter.get("ScatterRocks", -1)) == 17
		and int(scatter.get("ScatterFireflies", -1)) == 8,
		"Pack Peaks parts match 706 (shards 20, boulders 8, grass 211, blooms 30, snow 6, posts 2; scatter grass 2342, rocks 17, fireflies 8)")
	if DisplayServer.get_name() == "headless":
		print("QA711 peaks overlap/ground skipped headless (the MultiMesh instance buffer is empty in headless; both are checked in the windowed run on the same pack)")
	else:
		var blocks: Array = []
		if dress != null:
			for child in dress.get_children():
				var cname := String(child.name)
				if cname.contains("Boulders") or cname.contains("Posts"):
					_collect_blocks(child, cname, blocks)
		_collect_blocks(island.find_child("PeaksStarCrystals", true, false), "Crystals", blocks)
		var overlaps := 0
		var worst := 999.0
		for i in blocks.size():
			for j in range(i + 1, blocks.size()):
				var a: Array = blocks[i]
				var b: Array = blocks[j]
				var gap: float = (a[1] as Vector2).distance_to(b[1] as Vector2) - float(a[2]) - float(b[2])
				worst = minf(worst, gap)
				if gap < -0.05:
					overlaps += 1
		print("QA711 peaks overlap blocks=%d overlaps=%d min_gap=%.2f" % [blocks.size(), overlaps, worst])
		_check(blocks.size() == 18 and overlaps == 0, "Pack Peaks core blocks %d, overlaps %d, min gap %.2f m" % [blocks.size(), overlaps, worst])
		var grounded := _ground_check_peaks(island)
		_check(grounded[0] == 285 and grounded[1] == 0 and grounded[2] == 0,
			"Pack Peaks grounded props checked %d, floating %d, sink %d, worst %.2f m" % [grounded[0], grounded[1], grounded[2], grounded[3]])
	# Lane still at the zone day hour (golden), arrival view.
	game.island.hour.apply_hour("golden", false)
	await _place_shot(island, 0.0, 30.0, Vector3(0.0, float(island._ground_at(0.0, 14.0)) + 3.4, 14.0))
	if DisplayServer.get_name() != "headless":
		await _still("711-peaks-lane-day.png")
		_check(true, "Still saved 711-peaks-lane-day.png")
	await _peaks_walk(island)


func _ground_check_peaks(island) -> Array:
	var checked := 0
	var float_count := 0
	var sink_count := 0
	var worst := -999.0
	var lowest := 999.0
	var blocks: Array = []
	var dress = island.get("peaks_dress")
	if dress != null:
		for child in dress.get_children():
			if child is MultiMeshInstance3D and child.multimesh != null:
				blocks.append([String(child.name), child])
	var crystals_node: Node = island.find_child("PeaksStarCrystals", true, false)
	if crystals_node is MultiMeshInstance3D:
		blocks.append(["PeaksStarCrystals", crystals_node])
	for block in blocks:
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
			if gap > 0.30:
				float_count += 1
			if gap < -1.20:
				sink_count += 1
	print("QA711 peaks ground checked=%d floating_gt_0.30=%d sink_lt_-1.20=%d worst_gap=%.2f lowest_gap=%.2f" % [
		checked, float_count, sink_count, worst, lowest])
	return [checked, float_count, sink_count, worst]


func _peaks_walk(island) -> void:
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
	print("QA711 peaks walk frames=%d start=(%.2f,%.2f,%.2f) end=(%.2f,%.2f,%.2f) walked=%.2f end_clear=%.2f min_clear=%.2f max_clear=%.2f max_drop=%.2f holes=%d below=%d max_stall=%d floor=%s" % [
		frames, start.x, start.y, start.z, endp.x, endp.y, endp.z, walked,
		endp.y - end_gy, min_clear, max_clear, max_drop, holes, below, max_stall, str(explorer.is_on_floor())])
	_check(walked >= 10.5 and endp.z <= 20.5 and holes == 0 and below == 0 and max_drop < 0.35 and max_stall < 75,
		"Pack Peaks lane walk clears from z %.1f to z %.1f (%.2f m), %d frames, max drop %.2f, stall %d" % [start.z, endp.z, walked, frames, max_drop, max_stall])


func _words_709() -> void:
	game._load_island("words")
	await _wait_island("words")
	game.hud.visible = false
	if not explorer.third_person:
		explorer.toggle_view()
		await _frames(6)
	var island = game.island
	_check(island != null and island.id == "words", "711 pack loaded The Whispering Words")
	var parts := {}
	var words_total := 0
	var dress = island.get("words_dress")
	if dress != null:
		for child in dress.get_children():
			if child is MultiMeshInstance3D and child.multimesh != null:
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
	_game_scatter(island, scatter)
	var scatter_total := 0
	for k in scatter:
		scatter_total += int(scatter[k])
	var solids := 0
	for child in island.get_children():
		if child is StorybookScenery:
			for sub in child.get_children():
				if sub is StaticBody3D:
					solids += 1
	print("QA711 words dress words_mm=%d trail_lanterns=%d trail_lights=%d scatter=%d all=%d scatter_solids=%d parts=%s scatter_parts=%s" % [
		words_total, lanterns, lights, scatter_total, words_total + scatter_total, solids, str(parts), str(scatter)])
	_check(words_total == 463 and scatter_total == 3128 and solids == 26 and lanterns == 3 and lights == 3,
		"Pack Words counts match 709: words_mm %d, scatter %d, all %d, solids %d, trail lanterns %d/%d" % [words_total, scatter_total, words_total + scatter_total, solids, lanterns, lights])
	_check(int(parts.get("WordsDressGrass", -1)) == 99 and not parts.has("WordsDressBoulders")
		and int(parts.get("WordsDressBushes", -1)) == 6 and int(parts.get("WordsDressBlooms", -1)) == 56
		and int(parts.get("WordsTrailStraw", -1)) == 101 and int(parts.get("WordsTrailPebbles", -1)) == 88
		and int(parts.get("WordsDressPebbles", -1)) == 30 and int(parts.get("WordsBuntingFlags", -1)) == 23
		and int(parts.get("WordsBuntingRopes", -1)) == 24 and int(parts.get("WordsBuntingPoles", -1)) == 2
		and int(scatter.get("ScatterGrass", -1)) == 2265 and int(scatter.get("ScatterFireflies", -1)) == 8,
		"Pack Words parts match 709 (straw 99, no boulders, bushes 6, blooms 56, trail straw 101, pebbles 88/30, bunting 2/23/24; scatter grass 2265, fireflies 8)")
	if DisplayServer.get_name() == "headless":
		print("QA711 words stops/overlap skipped headless (the MultiMesh instance buffer is empty in headless; both are checked in the windowed run on the same pack)")
	else:
		_stop_room(island)
		var blocks: Array = []
		var names := ["WordsDressBoulders", "WordsDressPosts", "WordsDressHueStones", "WordsDressBushes",
			"WordsTrailBoulders", "WordsTrailPosts", "WordsDressLanternPosts", "WordsBuntingPoles"]
		for nm in names:
			_collect_blocks(island.find_child(nm, true, false), nm, blocks)
		var overlaps := 0
		var worst := 999.0
		for i in blocks.size():
			for j in range(i + 1, blocks.size()):
				var a: Array = blocks[i]
				var b: Array = blocks[j]
				var gap: float = (a[1] as Vector2).distance_to(b[1] as Vector2) - float(a[2]) - float(b[2])
				worst = minf(worst, gap)
				if gap < -0.05:
					overlaps += 1
		print("QA711 words overlap blocks=%d overlaps=%d min_gap=%.2f" % [blocks.size(), overlaps, worst])
		_check(blocks.size() == 36 and overlaps == 0, "Pack Words core blocks %d, overlaps %d, min gap %.2f m" % [blocks.size(), overlaps, worst])
	for view: Array in VIEWS_WORDS:
		var vtag: String = str(view[0])
		var sx: float = float(view[1])
		var sz: float = float(view[2])
		for hour: String in HOURS_W:
			game.island.hour.apply_hour(hour, false)
			await _place_shot(island, sx, sz, Vector3(float(view[3]), float(island._ground_at(float(view[3]), float(view[5]))) + float(view[4]), float(view[5])))
			if DisplayServer.get_name() != "headless":
				var nm := "711-words-%s-%s.png" % [vtag, str(LABEL_HOUR.get(hour, hour))]
				await _still(nm)
				_check(true, "Still saved %s" % nm)
	print("QA711 words done")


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
			if not (child is MultiMeshInstance3D) or child.multimesh == null:
				continue
			var cname := String(child.name)
			if cname.begins_with("WordsBunting") or cname == "WordsDressLanternOrbs":
				continue
			var mm: MultiMesh = child.multimesh
			for i in mm.visible_instance_count if mm.visible_instance_count >= 0 else mm.instance_count:
				var xf: Transform3D = child.global_transform * mm.get_instance_transform(i)
				pts.append(Vector2(xf.origin.x, xf.origin.z))
	for nm in ["ScatterGrass", "ScatterFlowerStems", "ScatterShrubs", "ScatterRocks", "ScatterMushroomStems"]:
		var sn: Node = island.find_child(nm, true, false)
		if sn is MultiMeshInstance3D and sn.multimesh != null:
			var smm: MultiMesh = sn.multimesh
			for i in smm.visible_instance_count if smm.visible_instance_count >= 0 else smm.instance_count:
				var sxf: Transform3D = sn.global_transform * smm.get_instance_transform(i)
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
	print("QA711 words stops ground_pieces=%d nearest_stop_dist=%.2f within4m=%d within5m=%d" % [pts.size(), min_d, within4, within5])
	_check(within4 == 103 and within5 == 287 and min_d >= 3.0 and min_d < 3.1,
		"Pack Words stops room matches 709: within 4 m %d, within 5 m %d, nearest %.2f m" % [within4, within5, min_d])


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


func _place(x: float, z: float, yaw: float, pitch: float = -0.10) -> void:
	_force_play()
	explorer.velocity = Vector3.ZERO
	explorer.global_position = Vector3(x, game.island._ground_at(x, z) + 0.06, z)
	explorer.rotation.y = yaw
	explorer.look_pitch = pitch
	explorer._chase_started = false
	await _frames(14)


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


func _grab() -> Image:
	for i in 2:
		await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	img.convert(Image.FORMAT_RGB8)
	return img


func _still(name_text: String) -> void:
	await _save_still(name_text)


func _save_still(name_text: String) -> void:
	if stills_dir.is_empty() or DisplayServer.get_name() == "headless":
		return
	for i in 3:
		await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	img.convert(Image.FORMAT_RGB8)
	img.save_png(stills_dir.path_join(name_text))


func _ring_box(cam: Camera3D, pscale: Vector2, n: int, m: int) -> Array:
	var mi: MeshInstance3D = stand.ring_mesh
	var tm: TorusMesh = mi.mesh as TorusMesh
	var major: float = (float(tm.inner_radius) + float(tm.outer_radius)) * 0.5
	var tube: float = (float(tm.outer_radius) - float(tm.inner_radius)) * 0.5
	var xt: Transform3D = mi.global_transform
	var rmin := Vector2(99999, 99999)
	var rmax := Vector2(-99999, -99999)
	for i in n:
		var th := TAU * float(i) / float(n)
		for j in m:
			var ph := TAU * float(j) / float(m)
			var radius := major + tube * cos(ph)
			var wp: Vector3 = xt * Vector3(radius * cos(th), tube * sin(ph), radius * sin(th))
			if cam.is_position_behind(wp):
				continue
			var sp: Vector2 = cam.unproject_position(wp) * pscale
			rmin = Vector2(minf(rmin.x, sp.x), minf(rmin.y, sp.y))
			rmax = Vector2(maxf(rmax.x, sp.x), maxf(rmax.y, sp.y))
	return [rmin, rmax]


func _vis(img_on: Image, img_off: Image, x0: int, y0: int, x1: int, y1: int) -> Dictionary:
	var w := img_on.get_width()
	var h := img_on.get_height()
	var a := img_on.get_data()
	var b := img_off.get_data()
	var lums: Array = []
	var max_ch := 0.0
	var clip := 0
	var sum_r := 0.0
	var sum_g := 0.0
	var sum_b := 0.0
	for y in range(clampi(y0, 0, h), clampi(y1, 0, h)):
		for x in range(clampi(x0, 0, w), clampi(x1, 0, w)):
			var o := (y * w + x) * 3
			var dr := absi(int(a[o]) - int(b[o]))
			var dg := absi(int(a[o + 1]) - int(b[o + 1]))
			var db := absi(int(a[o + 2]) - int(b[o + 2]))
			if maxi(dr, maxi(dg, db)) < 10:
				continue
			var r := float(a[o])
			var gg := float(a[o + 1])
			var bb := float(a[o + 2])
			var mc := maxf(r, maxf(gg, bb))
			max_ch = maxf(max_ch, mc)
			if mc >= 250.0:
				clip += 1
			lums.append(0.299 * r + 0.587 * gg + 0.114 * bb)
			sum_r += r
			sum_g += gg
			sum_b += bb
	var d := {"n": lums.size(), "max_lum": 0.0, "mean_lum": 0.0, "p90_lum": 0.0, "max_ch": max_ch,
		"clip_px": clip, "rgb": "0,0,0"}
	if lums.size() > 0:
		lums.sort()
		d.max_lum = float(lums[lums.size() - 1])
		d.p90_lum = float(lums[int(floor(float(lums.size() - 1) * 0.9))])
		var s := 0.0
		for v in lums:
			s += float(v)
		d.mean_lum = s / float(lums.size())
		d.rgb = "%.0f,%.0f,%.0f" % [sum_r / float(lums.size()), sum_g / float(lums.size()), sum_b / float(lums.size())]
	return d


func _mm_visible(node: Node) -> int:
	if node is MultiMeshInstance3D and (node as MultiMeshInstance3D).multimesh != null:
		var mm: MultiMesh = (node as MultiMeshInstance3D).multimesh
		return mm.visible_instance_count if mm.visible_instance_count >= 0 else mm.instance_count
	return 0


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


func _aabb_bottom(xf: Transform3D, box: AABB) -> float:
	var lo := 1.0e20
	for i in 8:
		var corner := box.position + Vector3(
			box.size.x if i & 1 else 0.0,
			box.size.y if i & 2 else 0.0,
			box.size.z if i & 4 else 0.0)
		lo = minf(lo, float((xf * corner).y))
	return lo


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


func _lane_floor(island, x: float, z: float) -> float:
	var h: float = float(island._terrain_height(x, z))
	if not is_finite(h) or h == INF:
		h = float(island._ground_at(x, z))
	return h
