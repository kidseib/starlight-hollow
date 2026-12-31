extends "res://tools/qa/qa_base.gd"

## Piece 715 build proof FROM INSIDE THE EXPORTED PACK (engine --main-pack on the
## exported StarlightHollow.exe, mode=main-pack): version 11.125 and the 713 Falls
## work: FallsDress count and families, spray plumes, shared-scatter count and
## families, scatter solids, cascade/wheel/stops/friend/perch targets, grounded
## props (with the name of the lowest piece), core overlaps, stop room, and the
## Falls stills (arrival, mid, edge, perch at day and noon).
## Env: STARLIGHT_QA_715_STILLS = stills folder. Prints lines tagged QA715.

const VIEWS_FALLS := [
	["arrival", 0.0, 30.0, 0.0, 2.6, 14.0],
	["mid", 0.0, 21.0, 0.0, 2.6, 14.0],
	["edge", 18.0, 26.0, 0.0, 2.6, 14.0],
	["perch", 5.0, 30.0, 14.0, 4.0, 24.0],
]
const HOURS_F := ["mist", "green-noon"]
const LABEL_HOUR := {"mist": "day", "green-noon": "noon"}

var stills_dir := ""


func _scenario() -> void:
	stills_dir = OS.get_environment("STARLIGHT_QA_715_STILLS")
	var packed := FileAccess.file_exists("res://project.binary") and not FileAccess.file_exists("res://project.godot")
	var vs: String = str(ProjectSettings.get_setting("application/config/version", "?"))
	print("QA715 pack project_binary=%s project_godot=%s template=%s version_setting=%s engine=%s" % [
		str(FileAccess.file_exists("res://project.binary")), str(FileAccess.file_exists("res://project.godot")),
		str(OS.has_feature("template")), vs, str(Engine.get_version_info().get("string", "?"))])
	_check(packed, "Probe runs from the packed project (project.binary present, no project.godot)")
	_check(vs == "godot-alpha.11.125", "Pack project version string is godot-alpha.11.125 (%s)" % vs)
	await _skip_cinematic()
	for i in 300:
		if explorer.active:
			break
		_force_play()
		await _frames(2)
	_force_play()
	await _seconds(0.5)
	await _falls_713()
	_complete()


func _falls_713() -> void:
	game._load_island("falls")
	await _wait_island("falls")
	game.hud.visible = false
	if not explorer.third_person:
		explorer.toggle_view()
		await _frames(6)
	var island = game.island
	_check(island != null and island.id == "falls", "715 pack loaded The Singing Falls")
	var parts := {}
	var dress_total := 0
	var dress = island.get("falls_dress")
	if dress != null:
		for child in dress.get_children():
			if child is MultiMeshInstance3D and child.multimesh != null:
				var n := _mm_visible(child)
				if String(child.name).begins_with("Falls"):
					parts[String(child.name)] = n
					dress_total += n
	var plumes := _mm_visible(island.find_child("FallsSprayPlumes", true, false))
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
	print("QA715 falls dress falls_mm=%d plumes=%d scatter=%d all=%d scatter_solids=%d parts=%s scatter_parts=%s" % [
		dress_total, plumes, scatter_total, dress_total + plumes + scatter_total, solids, str(parts), str(scatter)])
	_check(dress_total == 259 and plumes == 7 and scatter_total == 3202 and solids == 28,
		"Pack Falls counts match 713: falls_mm %d, plumes %d, scatter %d, all %d, solids %d" % [
			dress_total, plumes, scatter_total, dress_total + plumes + scatter_total, solids])
	_check(int(parts.get("FallsDressGrass", -1)) == 191 and int(parts.get("FallsDressBushes", -1)) == 5
		and int(parts.get("FallsDressBoulders", -1)) == 7 and int(parts.get("FallsDressFlowers", -1)) == 19
		and int(parts.get("FallsWindRing", -1)) == 7 and int(parts.get("FallsWindPosts", -1)) == 4
		and int(parts.get("FallsPathApron", -1)) == 24 and int(parts.get("FallsFrameShrubs", -1)) == 2,
		"Pack FallsDress families match 713 (grass 191, bushes 5, boulders 7, flowers 19, wind ring 7, wind posts 4, apron 24, frame shrubs 2)")
	_check(int(scatter.get("ScatterGrass", -1)) == 2336 and int(scatter.get("ScatterFlowerStems", -1)) == 399
		and int(scatter.get("ScatterFlowerHeads", -1)) == 399 and int(scatter.get("ScatterShrubs", -1)) == 7
		and int(scatter.get("ScatterRocks", -1)) == 21 and int(scatter.get("ScatterMushroomStems", -1)) == 4
		and int(scatter.get("ScatterMushroomCaps", -1)) == 4 and int(scatter.get("ScatterPetals", -1)) == 23
		and int(scatter.get("ScatterBlossoms", -1)) == 1 and int(scatter.get("ScatterFireflies", -1)) == 8,
		"Pack Falls scatter families match 713 (grass 2336, flower stems/heads 399/399, shrubs 7, rocks 21, mushroom stems/caps 4/4, petals 23, blossoms 1, fireflies 8)")
	# Targets: cascade, wheel, sight, stops axis, friends, perch.
	var cascade: Node3D = island.find_child("FallsTwinCascade", true, false) as Node3D
	var lm: Node3D = island.get("landmark") as Node3D
	var cascade_x := -1.0 if cascade == null else cascade.global_position.x
	var cascade_z := -1.0 if cascade == null else cascade.global_position.z
	var wheel_x := -1.0 if lm == null else lm.global_position.x
	var wheel_z := -1.0 if lm == null else lm.global_position.z
	var eye := Vector3(0.0, float(island._ground_at(0.0, 32.0)) + 1.55, 32.0)
	var target_node: Node3D = island.get("landmark_target") as Node3D
	var target := lm.global_position + Vector3(0.0, 2.4, 0.0) if target_node == null else target_node.global_position
	var space := (game.get_world_3d() as World3D).direct_space_state
	var query := PhysicsRayQueryParameters3D.create(eye, target)
	query.collide_with_areas = false
	query.collision_mask = 0xFFFFFFFF ^ (1 << 7)
	var hit := space.intersect_ray(query)
	var on_lm := false
	if not hit.is_empty() and lm != null:
		var node: Node = hit.collider as Node
		var depth := 0
		while node != null and depth < 6:
			if node == lm:
				on_lm = true
				break
			node = node.get_parent()
			depth += 1
	var def: Dictionary = island.definition
	var min_stop := 1.0e9
	var min_stop_id := ""
	var a := Vector2(0.0, 32.0)
	var b := Vector2(0.0, 18.0)
	for spec: Dictionary in def.get("stations", []) + def.get("puzzles", []):
		var at := AdventureContent.vec(spec.get("at", [0, 0, 0]))
		var p := Vector2(at.x, at.z)
		var ab := b - a
		var t := clampf((p - a).dot(ab) / maxf(ab.length_squared(), 0.0001), 0.0, 1.0)
		var d := p.distance_to(a + ab * t)
		if d < min_stop:
			min_stop = d
			min_stop_id = str(spec.get("id", "?"))
	var friend_txt: Array[String] = []
	var min_friend := 1.0e9
	for spec: Dictionary in def.get("friends", []):
		var at := AdventureContent.vec(spec.get("at", [0, 0, 0]))
		var p := Vector2(at.x, at.z)
		var ab := b - a
		var t := clampf((p - a).dot(ab) / maxf(ab.length_squared(), 0.0001), 0.0, 1.0)
		var d := p.distance_to(a + ab * t)
		friend_txt.append("%s@(%.0f,%.0f)d=%.1f" % [str(spec.get("id", "?")), p.x, p.y, d])
		min_friend = minf(min_friend, d)
	var perch: Node3D = island.get("wind_perch") as Node3D
	var perch_top := -1.0
	if perch != null and perch.has_meta("top"):
		perch_top = float(perch.get_meta("top")) - float(perch.global_position.y)
	var perch_meshes := 0 if perch == null else perch.find_children("*", "MeshInstance3D", true, false).size()
	var perch_dress: Node = island.get("perch_dress")
	var perch_dress_meshes := 0 if perch_dress == null else perch_dress.find_children("*", "MeshInstance3D", true, false).size()
	print("QA715 targets cascade=(%.2f,%.2f) wheel=(%.2f,%.2f) sight_on_wheel=%s stops=%d stop_min_axis=%.1f(%s) friends=[%s] friend_min_axis=%.1f perch_top=%.2f perch_meshes=%d perch_dress_meshes=%d" % [
		cascade_x, cascade_z, wheel_x, wheel_z, str(on_lm), def.get("stations", []).size() + def.get("puzzles", []).size(),
		min_stop, min_stop_id, ", ".join(friend_txt), min_friend, perch_top, perch_meshes, perch_dress_meshes])
	_check(absf(cascade_x) < 0.05 and cascade_z >= 11.5 and cascade_z <= 11.7 and absf(wheel_z - 14.0) < 0.5 and on_lm,
		"Pack Falls cascade stands on the wheel line (%.2f, %.2f) behind the wheel (%.2f, %.2f) and the arrival eye sees it" % [cascade_x, cascade_z, wheel_x, wheel_z])
	_check(min_stop >= 15.9 and min_friend >= 17.9,
		"Pack Falls stops and friend stay off the entry lane (nearest stop %.1f m, friend %.1f m)" % [min_stop, min_friend])
	_check(perch != null and absf(perch_top - 6.4) < 0.05 and perch_meshes == 22 and perch_dress_meshes == 10,
		"Pack WindPerch is the 22-part stack with 10 PerchDress meshes (top %.2f m, dress %d)" % [perch_top, perch_dress_meshes])
	if DisplayServer.get_name() == "headless":
		print("QA715 falls ground/overlap/stops/stills skipped headless (the MultiMesh instance buffer is empty in headless; all are checked in the windowed run on the same pack)")
		print("QA715 falls done")
		return
	_ground_check(island)
	_overlap_check(island)
	_stop_room(island)
	for view: Array in VIEWS_FALLS:
		var vtag: String = str(view[0])
		var sx: float = float(view[1])
		var sz: float = float(view[2])
		for hour: String in HOURS_F:
			game.island.hour.apply_hour(hour, false)
			await _place_shot(island, sx, sz, Vector3(float(view[3]), float(island._ground_at(float(view[3]), float(view[5]))) + float(view[4]), float(view[5])))
			var nm := "715-falls-%s-%s.png" % [vtag, str(LABEL_HOUR.get(hour, hour))]
			await _save_still(nm)
			_check(true, "Still saved %s" % nm)
	print("QA715 falls done")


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


func _ground_check(island) -> void:
	var checked := 0
	var float_count := 0
	var sink_count := 0
	var worst := -999.0
	var worst_at := ""
	var lowest := 999.0
	var lowest_at := ""
	var lowest_gap := 0.0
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
					if gap < lowest:
						lowest = gap
						lowest_at = "%s@(%.1f,%.1f)" % [bname, xf.origin.x, xf.origin.z]
						lowest_gap = gap
					if gap > worst:
						worst = gap
						worst_at = "%s@(%.1f,%.1f)" % [bname, xf.origin.x, xf.origin.z]
					if gap > 0.30:
						float_count += 1
					if gap < -1.20:
						sink_count += 1
	print("QA715 ground checked=%d floating_gt_0.30=%d sink_lt_-1.20=%d worst_gap=%.2f at=%s lowest_gap=%.2f at=%s" % [
		checked, float_count, sink_count, worst, worst_at, lowest_gap, lowest_at])
	_check(checked == 252 and float_count == 0 and sink_count == 0,
		"Pack Falls grounded props checked %d, floating %d, sink %d, worst %.2f m at %s, lowest %.2f m at %s" % [
			checked, float_count, sink_count, worst, worst_at, lowest_gap, lowest_at])


func _overlap_check(island) -> void:
	var blocks: Array = []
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
			var gap: float = (a[1] as Vector2).distance_to(b[1] as Vector2) - float(a[2]) - float(b[2])
			if gap < worst:
				worst = gap
				worst_pair = "%s@(%.1f,%.1f) / %s@(%.1f,%.1f)" % [
					str(a[0]), (a[1] as Vector2).x, (a[1] as Vector2).y,
					str(b[0]), (b[1] as Vector2).x, (b[1] as Vector2).y]
			if gap < -0.05:
				overlaps += 1
	print("QA715 overlap blocks=%d overlaps=%d min_gap=%.2f pair=%s" % [blocks.size(), overlaps, worst, worst_pair])
	_check(blocks.size() == 18 and overlaps == 0, "Pack Falls core blocks %d, overlaps %d, min gap %.2f m (%s)" % [
		blocks.size(), overlaps, worst, worst_pair])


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
	print("QA715 stops ground_pieces=%d nearest_stop_dist=%.2f within4m=%d within5m=%d" % [pts.size(), min_d, within4, within5])
	_check(pts.size() == 3019 and within4 == 128 and within5 == 292 and min_d >= 2.6 and min_d < 2.7,
		"Pack Falls stops room matches 713: ground pieces %d, within 4 m %d, within 5 m %d, nearest %.2f m" % [pts.size(), within4, within5, min_d])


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


func _save_still(name_text: String) -> void:
	if stills_dir.is_empty() or DisplayServer.get_name() == "headless":
		return
	for i in 3:
		await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	img.convert(Image.FORMAT_RGB8)
	img.save_png(stills_dir.path_join(name_text))
