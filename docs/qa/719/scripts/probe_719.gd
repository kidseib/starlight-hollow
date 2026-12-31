extends "res://tools/qa/qa_base.gd"

## Piece 719 probe: Whispering Grove (Letterleaf Grove) opened up. Measures the
## Grove's own dress (ClearingTufts, ClearingMoss, GroveStorycaps, arch and
## glade cover) and the shared StorybookScenery scatter family by family, the
## visible mesh/draw/triangle/material counts at arrival, mid, edge and one stop,
## takes stills at dawn (day) and green-noon (noon), checks the 444 bars and the
## 719 targets against the real runtime, checks grounded dress and collider
## overlaps, checks pickups against solid bodies, and walks arrival, far side,
## both edges, the guardian pass and every stop with injected W. Prints QA719
## and SOLID719 lines.
## Args: <still_dir>. Env: STARLIGHT_QA_719_TAG.

const VIEWS := [
	["arrival", 0.0, 30.0, 0.0, 2.4, 0.0],
	["mid", 2.8, 11.0, -5.0, 3.4, 1.0],
	["edge", 18.0, 26.0, 0.0, 2.4, 0.0],
	["stop", -19.0, 22.0, -24.0, 1.2, 22.0],
]
const HOURS_SHOW := ["dawn", "green-noon"]
const LABEL_HOUR := {"dawn": "day", "green-noon": "noon"}
const SPAWN_XZ := Vector2(0.0, 32.0)
const ARCH_XZ := Vector2(0.0, 18.0)
const GUARDIAN_OFFSET := Vector3(-7.4, 0.0, 6.2)
const SCATTER_FAMILIES := ["ScatterGrass", "ScatterFlowerStems", "ScatterFlowerHeads", "ScatterShrubs",
	"ScatterRocks", "ScatterMushroomStems", "ScatterMushroomCaps", "ScatterPetals",
	"ScatterClouds", "ScatterRidgeNear", "ScatterRidgeFar"]

var still_dir := ""
var tag := "run"
var story = null
var scenery: StorybookScenery = null


func _scenario() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		still_dir = args[0]
	tag = OS.get_environment("STARLIGHT_QA_719_TAG")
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
	game._load_island("grove")
	await _wait_island("grove")
	_force_play()
	game.hud.visible = false
	if not explorer.third_person:
		explorer.toggle_view()
		await _frames(6)
	var island = game.island
	_check(island != null and island.id == "grove", "719 loaded Letterleaf Grove (%s)" % str(island.id if island != null else "none"))
	var vps: Vector2 = root.get_visible_rect().size
	print("QA719 window tag=%s image=%dx%d logical=%.0fx%.0f display=%s version=%s" % [
		tag, root.get_texture().get_width(), root.get_texture().get_height(),
		vps.x, vps.y, DisplayServer.get_name(), str(ProjectSettings.get_setting("application/config/version", "?"))])
	story = island.get("grove_story")
	for child in island.get_children():
		if child is StorybookScenery:
			scenery = child
			break
	_dress_counts(island)
	_targets(island)
	_solids_list(island)
	_stop_room(island)
	_ground_check(island)
	_overlap_check(island)
	_pickup_check(island)
	for view: Array in VIEWS:
		var vtag: String = str(view[0])
		var sx: float = float(view[1])
		var sz: float = float(view[2])
		for hour: String in HOURS_SHOW:
			game.island.hour.apply_hour(hour, false)
			await _place_shot(island, sx, sz, Vector3(float(view[3]), float(island._ground_at(float(view[3]), float(view[5]))) + float(view[4]), float(view[5])))
			if hour == "dawn":
				await _mesh_stats(island, vtag)
				if vtag == "arrival":
					_arrival_breakdown(island)
			await _capture_still(vtag, hour)
	game.island.hour.apply_hour("green-noon", false)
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
	var name_text := "719-%s-%s-%s.png" % [tag, vtag, str(LABEL_HOUR.get(hour, hour))]
	img.save_png(still_dir.path_join(name_text))


func _mm_visible(node: Node) -> int:
	if node is MultiMeshInstance3D and (node as MultiMeshInstance3D).multimesh != null:
		var mm: MultiMesh = (node as MultiMeshInstance3D).multimesh
		return mm.visible_instance_count if mm.visible_instance_count >= 0 else mm.instance_count
	return 0


func _mm_named(root: Node, nm: String) -> int:
	if root == null:
		return 0
	return _mm_visible(root.find_child(nm, true, false))


func _count_named_meshes(root: Node, prefix: String) -> int:
	var n := 0
	if root == null:
		return 0
	for node: Node in root.find_children("*", "MeshInstance3D", true, false):
		if (node as MeshInstance3D).is_visible_in_tree() and String(node.name).begins_with(prefix):
			n += 1
	return n


func _scatter_counts() -> Dictionary:
	var out := {}
	for nm: String in SCATTER_FAMILIES:
		out[nm] = _mm_named(scenery, nm)
	var trees := 0
	var tree_nodes := 0
	if scenery != null:
		for child in scenery.get_children():
			if child is MultiMeshInstance3D and String(child.name).begins_with("ScatterTrees_"):
				trees += _mm_visible(child)
				tree_nodes += 1
	out["ScatterTrees"] = trees
	out["ScatterTreeNodes"] = tree_nodes
	out["ScatterBlossoms"] = _count_named_meshes(scenery, "ScatterBlossom")
	var flies: Node = scenery.find_child("ScatterFireflies", true, false) if scenery != null else null
	out["ScatterFireflies"] = int((flies as CPUParticles3D).amount) if flies is CPUParticles3D else 0
	out["ground"] = int(out["ScatterGrass"]) + int(out["ScatterFlowerStems"]) + int(out["ScatterShrubs"]) + int(out["ScatterRocks"]) + trees + int(out["ScatterBlossoms"])
	out["all"] = int(out["ground"]) + int(out["ScatterMushroomStems"]) + int(out["ScatterMushroomCaps"]) + int(out["ScatterPetals"]) + int(out["ScatterClouds"]) + int(out["ScatterRidgeNear"]) + int(out["ScatterRidgeFar"])
	return out


func _dress_counts(island) -> void:
	var sc := _scatter_counts()
	var tufts := _mm_named(island, "ClearingTufts")
	var moss := 1 if island.find_child("ClearingMoss", true, false) != null else 0
	var caps := _mm_named(island, "GroveStorycaps")
	var edges: Node = island.find_child("GroveEdges", true, false)
	var caps_node := 0 if island.find_child("GroveStorycaps", true, false) == null else 1
	var shrine: Node = island.find_child("GroveStorybookShrine", true, false)
	var shrine_meshes := 0 if shrine == null else shrine.find_children("*", "MeshInstance3D", true, false).size()
	if shrine is MeshInstance3D:
		shrine_meshes += 1
	var answer: Node3D = island.get("meadow_answer") as Node3D
	var glide: Node = island.get("glide_gap")
	var lights: int = island.find_children("*", "Light3D", true, false).size()
	var occ := 0
	for node: Node in island.find_children("*", "StaticBody3D", true, false):
		if node.has_meta("camera_occluder"):
			occ += 1
	var cat_counts := {}
	for sp: Array in _solid_points(island):
		var c := str(sp[3])
		cat_counts[c] = int(cat_counts.get(c, 0)) + 1
	var solids := int(cat_counts.get("prop", 0)) + int(cat_counts.get("scatter", 0))
	var cats_txt: Array[String] = []
	for k in cat_counts:
		cats_txt.append("%s=%d" % [str(k), int(cat_counts[k])])
	var fun = island.get("fun_pass")
	var pickups := 0 if fun == null else int(fun.pickups.size())
	var crouch := 0
	if fun != null:
		for p in fun.pickups:
			if bool(p.get("crouch_only", false)):
				crouch += 1
	var covers := 0 if fun == null else int(fun.covers.size())
	var pads := 0 if fun == null else int(fun.pads.size())
	var pots := 0 if fun == null else int(fun.pots.size())
	var puffs := 0 if fun == null else int(fun.puffs.size())
	var def: Dictionary = island.definition
	print("QA719 dress tag=%s scatter_grass=%d scatter_flower_stems=%d scatter_flower_heads=%d scatter_shrubs=%d scatter_rocks=%d scatter_trees=%d scatter_blossoms=%d scatter_ground=%d scatter_mush_stems=%d scatter_mush_caps=%d scatter_petals=%d clouds=%d ridge_near=%d ridge_far=%d fireflies=%d scatter_all=%d tufts=%d moss=%d storycaps=%d storycaps_node=%d edges=%s shrine_meshes=%d answer=%s glide=%s" % [
		tag, int(sc["ScatterGrass"]), int(sc["ScatterFlowerStems"]), int(sc["ScatterFlowerHeads"]),
		int(sc["ScatterShrubs"]), int(sc["ScatterRocks"]), int(sc["ScatterTrees"]), int(sc["ScatterBlossoms"]),
		int(sc["ground"]), int(sc["ScatterMushroomStems"]), int(sc["ScatterMushroomCaps"]), int(sc["ScatterPetals"]),
		int(sc["ScatterClouds"]), int(sc["ScatterRidgeNear"]), int(sc["ScatterRidgeFar"]), int(sc["ScatterFireflies"]),
		int(sc["all"]), tufts, moss, caps, caps_node, str(edges != null), shrine_meshes,
		str(answer != null), str(glide != null)])
	print("QA719 grove_story tag=%s exists=%s children=%d letters=%d" % [
		tag, str(story != null), 0 if story == null else story.get_child_count(),
		0 if story == null else int((story.get("entries") as Dictionary).size())])
	if story != null:
		for child in story.get_children():
			var meshes := 0
			if child is MeshInstance3D:
				meshes = 1
			meshes += child.find_children("*", "MeshInstance3D", true, false).size()
			var mm := 0
			if child is MultiMeshInstance3D:
				mm = _mm_visible(child)
			for sub in child.find_children("*", "MultiMeshInstance3D", true, false):
				mm += _mm_visible(sub)
			print("QA719 story_child tag=%s name=%s class=%s meshes=%d mm=%d children=%d" % [
				tag, String(child.name), child.get_class(), meshes, mm, child.get_child_count()])
	if scenery != null:
		for child in scenery.get_children():
			if child is MultiMeshInstance3D:
				print("QA719 scenery_mm tag=%s name=%s count=%d" % [tag, String(child.name), _mm_visible(child)])
			elif child is MeshInstance3D:
				print("QA719 scenery_mesh tag=%s name=%s count=1" % [tag, String(child.name)])
	print("QA719 world tag=%s stations=%d puzzles=%d friends=%d portals=%d secrets=%d curios=%d solids_prop=%d camera_occ=%d lights=%d pickups=%d crouch_only=%d covers=%d pads=%d pots=%d puffs=%d body_cats=%s" % [
		tag, (def.get("stations", []) as Array).size(), (def.get("puzzles", []) as Array).size(),
		(def.get("friends", []) as Array).size(), (def.get("portals", []) as Array).size(),
		(def.get("secrets", []) as Array).size(), island.get("curios").size() if island.get("curios") != null else 0,
		solids, occ, lights, pickups, crouch, covers, pads, pots, puffs, ",".join(cats_txt)])


func _under_terrain(node: Node) -> bool:
	var n := node.get_parent()
	while n != null:
		if String(n.name).contains("Walkable") or String(n.name).contains("grove") or String(n.name).contains("Landscape"):
			return true
		n = n.get_parent()
	return false


func _seg_dist(px: float, pz: float, a: Vector2, b: Vector2) -> float:
	var ab := b - a
	var t := clampf((Vector2(px, pz) - a).dot(ab) / maxf(ab.length_squared(), 0.0001), 0.0, 1.0)
	return Vector2(px, pz).distance_to(a + ab * t)


func _axis_dist(px: float, pz: float) -> float:
	return _seg_dist(px, pz, SPAWN_XZ, ARCH_XZ)


func _route_segments(def: Dictionary) -> Array:
	var spawn_arr: Array = def.get("spawn", [0, 0, 0])
	var spawn := Vector2(float(spawn_arr[0]), float(spawn_arr[2]))
	var stops: Array[Vector2] = []
	var lm: Dictionary = def.get("landmark", {})
	if lm.has("at"):
		stops.append(Vector2(float(lm.at[0]), float(lm.at[2])))
	for spec: Dictionary in def.get("stations", []):
		if spec.has("at"):
			stops.append(Vector2(float(spec.at[0]), float(spec.at[2])))
	var segs := []
	if not stops.is_empty():
		segs.append([spawn, stops[0]])
		for i in range(1, stops.size()):
			segs.append([stops[0], stops[i]])
	for spec: Dictionary in def.get("portals", []):
		if spec.has("at"):
			segs.append([spawn, Vector2(float(spec.at[0]), float(spec.at[2]))])
	for trail: Array in def.get("trails", []):
		segs.append([spawn, Vector2(float(trail[0]), float(trail[1]))])
	return segs


func _route_points(def: Dictionary) -> Array[Vector2]:
	var pts: Array[Vector2] = []
	for seg in _route_segments(def):
		var from: Vector2 = seg[0]
		var to: Vector2 = seg[1]
		var span := from.distance_to(to)
		if span < 3.0:
			continue
		var direction := (to - from) / span
		var normal := Vector2(-direction.y, direction.x)
		var bow := sin(float(abs(hash(Vector2i(from.round()))) % 1000) * 0.0063) * minf(span * 0.12, 2.6)
		for i in 65:
			var t := float(i) / 64.0
			pts.append(from.lerp(to, t) + normal * bow * sin(t * PI))
	return pts


func _route_nearest(def: Dictionary, px: float, pz: float) -> Array:
	var best := 1.0e9
	var best_from := Vector2.ZERO
	var best_to := Vector2.ZERO
	var best_pt := Vector2.ZERO
	var p := Vector2(px, pz)
	for seg in _route_segments(def):
		var from: Vector2 = seg[0]
		var to: Vector2 = seg[1]
		var span := from.distance_to(to)
		if span < 3.0:
			continue
		var direction := (to - from) / span
		var normal := Vector2(-direction.y, direction.x)
		var bow := sin(float(abs(hash(Vector2i(from.round()))) % 1000) * 0.0063) * minf(span * 0.12, 2.6)
		for i in 65:
			var t := float(i) / 64.0
			var pt: Vector2 = from.lerp(to, t) + normal * bow * sin(t * PI)
			var d := p.distance_to(pt)
			if d < best:
				best = d
				best_from = from
				best_to = to
				best_pt = pt
	return [best, best_from, best_to, best_pt]


func _route_dist(px: float, pz: float, pts: Array[Vector2]) -> float:
	var best := 1.0e9
	var p := Vector2(px, pz)
	for pt in pts:
		best = minf(best, p.distance_to(pt))
	return best


func _bounds_2d(node: Node) -> Array:
	# World-space plan bounds of every visible mesh under this node: [centre, radius, bottom_y, centre3].
	var lo := Vector3(1.0e9, 1.0e9, 1.0e9)
	var hi := Vector3(-1.0e9, -1.0e9, -1.0e9)
	var found := false
	var stack: Array = [node]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		for child in cur.get_children():
			stack.append(child)
		if not (cur is MeshInstance3D):
			continue
		var mi := cur as MeshInstance3D
		if not mi.is_visible_in_tree() or mi.mesh == null:
			continue
		var xf: Transform3D = mi.global_transform
		var box: AABB = mi.mesh.get_aabb()
		for i in 8:
			var corner: Vector3 = xf * (box.position + Vector3(box.size.x if i & 1 else 0.0, box.size.y if i & 2 else 0.0, box.size.z if i & 4 else 0.0))
			lo = Vector3(minf(lo.x, corner.x), minf(lo.y, corner.y), minf(lo.z, corner.z))
			hi = Vector3(maxf(hi.x, corner.x), maxf(hi.y, corner.y), maxf(hi.z, corner.z))
			found = true
	if not found:
		return []
	var c := (lo + hi) * 0.5
	return [Vector2(c.x, c.z), maxf(hi.x - lo.x, hi.z - lo.z) * 0.5, lo.y, c]


func _ground_y(island, x: float, z: float) -> float:
	var h := float(island._terrain_height(x, z))
	if not is_finite(h) or h == INF:
		h = float(island._ground_at(x, z))
	return h


func _targets(island) -> void:
	var world = game.world
	var def: Dictionary = island.definition
	var route := _route_points(def)
	var g: Node3D = story.get("guardian") as Node3D if story != null else null
	var gx := 9999.0
	var gz := 9999.0
	var gy := 9999.0
	var g_axis := 9999.0
	var g_route := 9999.0
	var g_ground := 9999.0
	var g_gap := 9999.0
	var g_bodies := 0
	if g != null:
		gx = g.global_position.x
		gz = g.global_position.z
		gy = g.global_position.y
		g_axis = _axis_dist(gx, gz)
		g_route = _route_dist(gx, gz, route)
		g_ground = _ground_y(island, gx, gz)
		var gb: Array = _bounds_2d(g)
		g_gap = (float(gb[2]) - g_ground) if not gb.is_empty() else 9999.0
		g_bodies = g.find_children("*", "StaticBody3D", true, false).size()
	var answer: Node3D = island.get("meadow_answer") as Node3D
	var kx := 9999.0
	var kz := 9999.0
	var ky := 9999.0
	var k_axis := 9999.0
	var k_spawn := 9999.0
	var k_route := 9999.0
	var k_bodies := 0
	if answer != null and answer.has_method("point"):
		var kp: Vector3 = answer.point()
		kx = kp.x
		ky = kp.y
		kz = kp.z
		k_axis = _axis_dist(kx, kz)
		k_spawn = Vector2(kx - SPAWN_XZ.x, kz - SPAWN_XZ.y).length()
		k_route = _route_dist(kx, kz, route)
		k_bodies = answer.find_children("*", "StaticBody3D", true, false).size()
	var edges: Node = island.find_child("GroveEdges", true, false)
	var tufts := _mm_named(island, "ClearingTufts")
	var caps := _mm_named(island, "GroveStorycaps")
	var stone_xz := Vector3(-5.0, 0.0, 1.0)
	var spawn := AdventureContent.vec(def.spawn)
	print("QA719 targets tag=%s guardian=(%.2f,%.2f,%.2f) axis=%.2f route=%.2f ground=%.2f gap=%.2f bodies=%d keyhole=(%.2f,%.2f,%.2f) k_axis=%.2f k_spawn=%.2f k_route=%.2f k_bodies=%d edges=%s tufts=%d caps=%d shrine_at=(-5.0,1.0)" % [
		tag, gx, gz, gy, g_axis, g_route, g_ground, g_gap, g_bodies, kx, kz, ky, k_axis, k_spawn, k_route, k_bodies,
		str(edges != null), tufts, caps])
	_check(edges == null, "719 the 18 GroveEdges kerb stones are absent")
	_check(tufts >= 140 and tufts <= 160, "719 ClearingTufts stays inside the 444 bar 140..160 (got %d)" % tufts)
	_check(g != null and g_axis >= 4.8 and gx <= -5.0,
		"719 the guardian stays 444-cleared off the arrival axis (x %.2f, axis %.2f m, needs >= 4.8)" % [gx, g_axis])
	_check(answer != null and k_axis >= 2.5 and absf(kx - (-2.8)) <= 0.05,
		"719 the gold keyhole hoop stays 444-cleared off the arrival axis (x %.2f, axis %.2f m, needs >= 2.5)" % [kx, k_axis])
	_check(g != null and absf(g_gap) <= 0.30, "719 the guardian stands on solid ground (gap %.2f m)" % g_gap)
	_check(g_route >= 2.0 and g_route <= 3.4, "719 the guardian sits 2..3 m off the walked lane (route %.2f m)" % g_route)
	_check(k_route >= 2.0 and k_route <= 3.4, "719 the keyhole sits 2..3 m off the walked lane (route %.2f m)" % k_route)
	_check(k_spawn < 10.0, "719 the keyhole stays inside the 10 m spawn bar (spawn %.2f m)" % k_spawn)
	_check(g_bodies == 1 and g != null and g.find_child("GuardianBody", true, false) != null,
		"719 the guardian carries its own collider (bodies %d)" % g_bodies)
	# Solids close to the guardian and the keyhole: a collider that sits on either.
	var near_g := []
	var near_k := []
	for sp: Array in _solid_points(island):
		var p2: Vector2 = sp[1]
		var dg := Vector2(p2.x - gx, p2.y - gz).length()
		if dg <= 1.6:
			near_g.append("%s@%.2f" % [str(sp[0]), dg])
		var dk := Vector2(p2.x - kx, p2.y - kz).length()
		if dk <= 1.6:
			near_k.append("%s@%.2f" % [str(sp[0]), dk])
	print("QA719 near tag=%s guardian_solids=[%s] keyhole_solids=[%s] guardian_route_min=%.2f keyhole_route_min=%.2f spawn=(%.1f,%.1f) arch=(%.1f,%.1f)" % [
		tag, "|".join(near_g), "|".join(near_k), g_route, k_route, spawn.x, spawn.z, ARCH_XZ.x, ARCH_XZ.y])
	if g != null:
		var rn := _route_nearest(def, gx, gz)
		print("QA719 route_near tag=%s who=guardian dist=%.2f seg=(%.1f,%.1f)->(%.1f,%.1f) near=(%.2f,%.2f)" % [
			tag, float(rn[0]), (rn[1] as Vector2).x, (rn[1] as Vector2).y, (rn[2] as Vector2).x, (rn[2] as Vector2).y, (rn[3] as Vector2).x, (rn[3] as Vector2).y])
	var rk := _route_nearest(def, kx, kz)
	print("QA719 route_near tag=%s who=keyhole dist=%.2f seg=(%.1f,%.1f)->(%.1f,%.1f) near=(%.2f,%.2f)" % [
		tag, float(rk[0]), (rk[1] as Vector2).x, (rk[1] as Vector2).y, (rk[2] as Vector2).x, (rk[2] as Vector2).y, (rk[3] as Vector2).x, (rk[3] as Vector2).y])


func _body_cat(body: Node) -> String:
	var pn := String(body.get_parent().name) if body.get_parent() != null else ""
	if body is ZapTarget:
		return "target"
	if pn.begins_with("FunPickup"):
		return "pickup"
	if pn == "GroveGlideGap":
		return "glide"
	if pn.begins_with("BreakPot") or String(body.name) == "PotBody":
		return "pot"
	if body.is_in_group("island_solid"):
		return "scatter"
	return "prop"


func _solid_points(island) -> Array:
	var out: Array = []
	for node: Node in island.find_children("*", "StaticBody3D", true, false):
		if node.has_meta("camera_occluder") or _under_terrain(node):
			continue
		var b := node as Node3D
		var nm := String(b.name)
		if nm.begins_with("@"):
			nm = "%s<%s>" % [nm, String(b.get_parent().name)]
		out.append([nm, Vector2(b.global_position.x, b.global_position.z), b, _body_cat(node)])
	return out


func _shape_bottom(body: Node3D) -> float:
	var lo := 1.0e20
	var any := false
	for child in body.get_children():
		var cs := child as CollisionShape3D
		if cs == null or cs.disabled or cs.shape == null:
			continue
		var xf: Transform3D = cs.global_transform
		if cs.shape is BoxShape3D:
			var half: Vector3 = (cs.shape as BoxShape3D).size * 0.5
			for i in 8:
				lo = minf(lo, float((xf * Vector3(half.x if i & 1 else -half.x, half.y if i & 2 else -half.y, half.z if i & 4 else -half.z)).y))
				any = true
		elif cs.shape is CylinderShape3D:
			lo = minf(lo, float(xf.origin.y) - (cs.shape as CylinderShape3D).height * 0.5 * absf(xf.basis.get_scale().y))
			any = true
		elif cs.shape is SphereShape3D:
			lo = minf(lo, float(xf.origin.y) - (cs.shape as SphereShape3D).radius * maxf(absf(xf.basis.get_scale().x), absf(xf.basis.get_scale().y)))
			any = true
		elif cs.shape is CapsuleShape3D:
			lo = minf(lo, float(xf.origin.y) - (cs.shape as CapsuleShape3D).height * 0.5 * absf(xf.basis.get_scale().y))
			any = true
	return lo if any else NAN


func _solids_list(island) -> void:
	var bodies: Array = _solid_points(island)
	var rows: Array[String] = []
	var float_count := 0
	var sink_count := 0
	var worst := -999.0
	var worst_at := ""
	var lowest := 999.0
	var lowest_at := ""
	var gap_checked := 0
	var cat_counts := {}
	var cat_floats := {}
	for sp: Array in bodies:
		var body: Node3D = sp[2]
		var p2: Vector2 = sp[1]
		var cat := str(sp[3])
		cat_counts[cat] = int(cat_counts.get(cat, 0)) + 1
		var prop_like := cat == "prop" or cat == "scatter"
		var gy: float = _ground_y(island, p2.x, p2.y)
		var bottom: float = _shape_bottom(body)
		var gap := NAN
		if not is_nan(bottom):
			gap = bottom - gy
			if prop_like:
				gap_checked += 1
				if gap > worst:
					worst = gap
					worst_at = "%s@(%.1f,%.1f)" % [str(sp[0]), p2.x, p2.y]
				if gap < lowest:
					lowest = gap
					lowest_at = "%s@(%.1f,%.1f)" % [str(sp[0]), p2.x, p2.y]
				if gap > 0.30:
					float_count += 1
					print("FLOAT719 %s @(%.2f,%.2f) bottom=%.2f ground=%.2f gap=%.2f" % [str(sp[0]), p2.x, p2.y, bottom, gy, gap])
				if gap < -1.20:
					sink_count += 1
					print("SINK719 %s @(%.2f,%.2f) bottom=%.2f ground=%.2f gap=%.2f" % [str(sp[0]), p2.x, p2.y, bottom, gy, gap])
			if gap > 0.30:
				cat_floats[cat] = int(cat_floats.get(cat, 0)) + 1
		rows.append("SOLID719 cat=%s %s @(%.2f,%.2f) y=%.2f gap=%.2f" % [cat, str(sp[0]), p2.x, p2.y, body.global_position.y, gap])
	rows.sort()
	for row in rows:
		print(row)
	# Colliders with no visible drawn mesh (or MultiMesh instance) within 2.5 m.
	var drawn: Array = []
	for node: Node in island.find_children("*", "GeometryInstance3D", true, false):
		var gi := node as GeometryInstance3D
		if not gi.is_visible_in_tree():
			continue
		if gi is MultiMeshInstance3D and (gi as MultiMeshInstance3D).multimesh != null:
			var mm: MultiMesh = (gi as MultiMeshInstance3D).multimesh
			var n: int = mm.visible_instance_count if mm.visible_instance_count >= 0 else mm.instance_count
			if n <= 24:
				for k in n:
					var xf: Transform3D = gi.global_transform * mm.get_instance_transform(k)
					drawn.append(Vector2(xf.origin.x, xf.origin.z))
			continue
		drawn.append(Vector2(gi.global_position.x, gi.global_position.z))
	var orphan := 0
	for sp: Array in bodies:
		var cat2 := str(sp[3])
		if cat2 != "prop" and cat2 != "scatter":
			continue
		var p2: Vector2 = sp[1]
		if p2.length() > 45.0:
			continue
		var best := 99.0
		for d: Vector2 in drawn:
			best = minf(best, d.distance_to(p2))
		if best > 2.5:
			orphan += 1
			print("ORPHAN719 %s @(%.1f,%.1f) nearest_mesh=%.1f" % [str(sp[0]), p2.x, p2.y, best])
	var cats: Array[String] = []
	for k in cat_counts:
		cats.append("%s=%d" % [str(k), int(cat_counts[k])])
	var fl: Array[String] = []
	for k in cat_floats:
		fl.append("%s=%d" % [str(k), int(cat_floats[k])])
	print("QA719 solids tag=%s count=%d cats=%s prop_like_gap_checked=%d floating_gt_0.30=%d sink_lt_-1.20=%d worst_gap=%.2f at=%s lowest_gap=%.2f at=%s orphan_solids=%d floats_all_cats=%s" % [
		tag, bodies.size(), ",".join(cats), gap_checked, float_count, sink_count, worst, worst_at, lowest, lowest_at, orphan, ",".join(fl)])


func _stop_room(island) -> void:
	var def: Dictionary = island.definition
	var stops: Array[Vector2] = []
	for spec: Dictionary in def.get("stations", []) + def.get("puzzles", []):
		var at := AdventureContent.vec(spec.get("at", [0, 0, 0]))
		stops.append(Vector2(at.x, at.z))
	for spec: Dictionary in def.get("friends", []):
		var at := AdventureContent.vec(spec.get("at", [0, 0, 0]))
		stops.append(Vector2(at.x, at.z))
	var pts: Array = []
	if scenery != null:
		for child in scenery.get_children():
			if not (child is MultiMeshInstance3D) or (child as MultiMeshInstance3D).multimesh == null:
				continue
			var cname := String(child.name)
			if not (cname == "ScatterGrass" or cname == "ScatterShrubs" or cname == "ScatterRocks" or cname.begins_with("ScatterTrees_")):
				continue
			var smm: MultiMesh = (child as MultiMeshInstance3D).multimesh
			var scount: int = smm.visible_instance_count if smm.visible_instance_count >= 0 else smm.instance_count
			for i in scount:
				var sxf: Transform3D = (child as Node3D).global_transform * smm.get_instance_transform(i)
				pts.append(Vector2(sxf.origin.x, sxf.origin.z))
	for nm in ["ClearingTufts", "GroveStorycaps"]:
		var sn: Node = island.find_child(nm, true, false)
		if sn is MultiMeshInstance3D and (sn as MultiMeshInstance3D).multimesh != null:
			var smm2: MultiMesh = (sn as MultiMeshInstance3D).multimesh
			for i in smm2.instance_count:
				var sxf2: Transform3D = (sn as Node3D).global_transform * smm2.get_instance_transform(i)
				pts.append(Vector2(sxf2.origin.x, sxf2.origin.z))
	for sp: Array in _solid_points(island):
		pts.append(sp[1])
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
	print("QA719 stops tag=%s ground_pieces=%d nearest_stop_dist=%.2f within4m=%d within5m=%d" % [tag, pts.size(), min_d, within4, within5])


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
	var lowest_at := ""
	var rows: Array = []
	# 0. The shrine's own origin against the ground (its authored dais has a buried skirt,
	#    so its mesh bounds bottom is not its foot; qa_ground_sites checks this foot).
	var shrine_gap_node: Node3D = island.find_child("GroveStorybookShrine", true, false) as Node3D
	if shrine_gap_node != null:
		var sg := shrine_gap_node.global_position
		var sgy := _ground_y(island, sg.x, sg.z)
		print("QA719 ground_shrine tag=%s origin=(%.2f,%.2f,%.2f) ground=%.2f foot_gap=%.3f" % [tag, sg.x, sg.y, sg.z, sgy, sg.y - sgy])
	# 1. Grove's own MultiMesh dress.
	for nm in ["ClearingTufts", "GroveStorycaps"]:
		var node: Node = island.find_child(nm, true, false)
		if node is MultiMeshInstance3D and (node as MultiMeshInstance3D).multimesh != null:
			var mm: MultiMesh = (node as MultiMeshInstance3D).multimesh
			if mm.mesh != null:
				var box := mm.mesh.get_aabb()
				var count: int = mm.visible_instance_count if mm.visible_instance_count >= 0 else mm.instance_count
				for i in count:
					var xf: Transform3D = (node as Node3D).global_transform * mm.get_instance_transform(i)
					var bottom := _aabb_bottom(xf, box)
					var gy: float = _ground_y(island, xf.origin.x, xf.origin.z)
					rows.append([bottom - gy, "%s@(%.1f,%.1f)" % [nm, xf.origin.x, xf.origin.z]])
	# 2. Shared scatter, every ground family, up to 400 instances per family.
	if scenery != null:
		for child in scenery.get_children():
			if not (child is MultiMeshInstance3D) or (child as MultiMeshInstance3D).multimesh == null:
				continue
			var cname := String(child.name)
			if cname == "ScatterClouds" or cname.begins_with("ScatterRidge") or cname == "ScatterFlowerHeads":
				continue
			var smm: MultiMesh = (child as MultiMeshInstance3D).multimesh
			if smm.mesh == null:
				continue
			var sbox := smm.mesh.get_aabb()
			var scount: int = smm.visible_instance_count if smm.visible_instance_count >= 0 else smm.instance_count
			for i in mini(scount, 400):
				var sxf: Transform3D = (child as Node3D).global_transform * smm.get_instance_transform(i)
				var sbottom := _aabb_bottom(sxf, sbox)
				var sgy: float = _ground_y(island, sxf.origin.x, sxf.origin.z)
				rows.append([sbottom - sgy, "%s@(%.1f,%.1f)" % [cname, sxf.origin.x, sxf.origin.z]])
	# 3. GroveStory's own grounded roots: guardian, staff, arch frame, rescue alcoves,
	#    glade and the rescue cues. High-hanging pieces are called out by name.
	if story != null:
		for child in story.get_children():
			if not (child is Node3D) or child is StorybookCreature:
				continue
			var cname2 := String(child.name)
			if cname2 == "ClearingTufts" or cname2 == "ClearingMoss":
				continue
			var b: Array = _bounds_2d(child)
			if b.is_empty():
				continue
			var c3: Vector3 = b[3]
			var gy2: float = _ground_y(island, c3.x, c3.z)
			rows.append([float(b[2]) - gy2, "grove_story:%s@(%.1f,%.1f)" % [cname2, c3.x, c3.z]])
		var g: Node3D = story.get("guardian") as Node3D
		if g != null:
			var gb: Array = _bounds_2d(g)
			if not gb.is_empty():
				var gc: Vector3 = gb[3]
				rows.append([float(gb[2]) - _ground_y(island, gc.x, gc.z), "guardian@(%.1f,%.1f)" % [gc.x, gc.z]])
	for row: Array in rows:
		checked += 1
		var gap: float = float(row[0])
		var at: String = str(row[1])
		if gap > worst:
			worst = gap
			worst_at = at
		if gap < lowest:
			lowest = gap
			lowest_at = at
		if gap > 0.30:
			float_count += 1
			if float_count <= 12:
				print("FLOAT719_dress %s gap=%.2f" % [at, gap])
		if gap < -1.20:
			sink_count += 1
			if sink_count <= 12:
				print("SINK719_dress %s gap=%.2f" % [at, gap])
	print("QA719 ground tag=%s checked=%d floating_gt_0.30=%d sink_lt_-1.20=%d worst_gap=%.2f at=%s lowest_gap=%.2f at=%s" % [
		tag, checked, float_count, sink_count, worst, worst_at, lowest, lowest_at])


func _shape_rects(body: StaticBody3D) -> Array:
	var out: Array = []
	for child in body.get_children():
		var cs := child as CollisionShape3D
		if cs == null or cs.disabled or cs.shape == null:
			continue
		var xf: Transform3D = cs.global_transform
		var lo := Vector2(1.0e9, 1.0e9)
		var hi := Vector2(-1.0e9, -1.0e9)
		if cs.shape is BoxShape3D:
			var half: Vector3 = (cs.shape as BoxShape3D).size * 0.5
			for i in 8:
				var c: Vector3 = xf * Vector3(half.x if i & 1 else -half.x, half.y if i & 2 else -half.y, half.z if i & 4 else -half.z)
				lo = Vector2(minf(lo.x, c.x), minf(lo.y, c.z))
				hi = Vector2(maxf(hi.x, c.x), maxf(hi.y, c.z))
		elif cs.shape is CylinderShape3D:
			var r := (cs.shape as CylinderShape3D).radius
			var o := Vector2(xf.origin.x, xf.origin.z)
			lo = o - Vector2(r, r)
			hi = o + Vector2(r, r)
		elif cs.shape is SphereShape3D:
			var r2 := (cs.shape as SphereShape3D).radius
			var o2 := Vector2(xf.origin.x, xf.origin.z)
			lo = o2 - Vector2(r2, r2)
			hi = o2 + Vector2(r2, r2)
		elif cs.shape is CapsuleShape3D:
			var r3 := (cs.shape as CapsuleShape3D).radius
			var o3 := Vector2(xf.origin.x, xf.origin.z)
			lo = o3 - Vector2(r3, r3)
			hi = o3 + Vector2(r3, r3)
		else:
			continue
		out.append(Rect2(lo, hi - lo))
	return out


func _overlap_check(island) -> void:
	# (a) Solid bodies against each other, one plan rectangle per body (union of its
	# own shapes). Terrain, rim and anything over 12 m a side is not prop collision.
	var rects: Array = []
	for sp: Array in _solid_points(island):
		var body: StaticBody3D = sp[2]
		var cat0 := str(sp[3])
		if cat0 != "prop" and cat0 != "scatter":
			continue
		var nm := String(body.name)
		var parent_nm := String(body.get_parent().name)
		var label := nm + "<" + parent_nm + ">"
		var lower := label.to_lower()
		if lower.contains("ground") or lower.contains("boundary") or lower.contains("water") or lower.contains("pond") or lower.contains("bridge") or lower.contains("rim") or lower.contains("deck"):
			continue
		var shapes: Array = _shape_rects(body)
		if shapes.is_empty():
			continue
		var r: Rect2 = shapes[0]
		for k in range(1, shapes.size()):
			r = r.merge(shapes[k])
		if r.size.x > 12.0 or r.size.y > 12.0:
			continue
		rects.append([label, r])
	var overlaps := 0
	var area_sum := 0.0
	for i in rects.size():
		for j in range(i + 1, rects.size()):
			var a: Rect2 = rects[i][1]
			var b: Rect2 = rects[j][1]
			var inter := a.intersection(b)
			var area := inter.size.x * inter.size.y
			if area > 0.05:
				overlaps += 1
				area_sum += area
				print("QA719 overlap_pair tag=%s area=%.2f a=%s rect=%s b=%s rect=%s" % [
					tag, area, str(rects[i][0]), str(a), str(rects[j][0]), str(b)])
	print("QA719 overlap tag=%s colliders=%d overlaps=%d overlap_area=%.2f" % [tag, rects.size(), overlaps, area_sum])
	# (b) Drawn core props: the 11 GroveStorycaps against each other and against
	#     the guardian and the shrine dais.
	var blocks: Array = []
	var caps_node: Node = island.find_child("GroveStorycaps", true, false)
	if caps_node is MultiMeshInstance3D and (caps_node as MultiMeshInstance3D).multimesh != null:
		var mm: MultiMesh = (caps_node as MultiMeshInstance3D).multimesh
		if mm.mesh != null:
			var box := mm.mesh.get_aabb()
			for i in mm.instance_count:
				var xf: Transform3D = (caps_node as Node3D).global_transform * mm.get_instance_transform(i)
				var sc := maxf(absf(xf.basis.get_scale().x), absf(xf.basis.get_scale().z))
				blocks.append(["cap", Vector2(xf.origin.x, xf.origin.z), maxf(box.size.x, box.size.z) * 0.5 * sc])
	var g: Node3D = story.get("guardian") as Node3D if story != null else null
	if g != null:
		blocks.append(["guardian", Vector2(g.global_position.x, g.global_position.z), 0.55])
	var shrine: Node3D = island.find_child("GroveStorybookShrine", true, false) as Node3D
	if shrine != null:
		blocks.append(["shrine", Vector2(shrine.global_position.x, shrine.global_position.z), 2.05 * 1.28])
	var d_overlaps := 0
	var d_worst := 999.0
	var d_pair := ""
	for i in blocks.size():
		for j in range(i + 1, blocks.size()):
			var a2: Array = blocks[i]
			var b2: Array = blocks[j]
			var gap: float = (a2[1] as Vector2).distance_to(b2[1]) - float(a2[2]) - float(b2[2])
			if gap < d_worst:
				d_worst = gap
				d_pair = "%s@(%.1f,%.1f) / %s@(%.1f,%.1f)" % [str(a2[0]), (a2[1] as Vector2).x, (a2[1] as Vector2).y,
					str(b2[0]), (b2[1] as Vector2).x, (b2[1] as Vector2).y]
			if gap < -0.05:
				d_overlaps += 1
				print("QA719 overlap_dress tag=%s gap=%.2f %s@(%.1f,%.1f) r=%.2f / %s@(%.1f,%.1f) r=%.2f" % [
					tag, gap, str(a2[0]), (a2[1] as Vector2).x, (a2[1] as Vector2).y, float(a2[2]),
					str(b2[0]), (b2[1] as Vector2).x, (b2[1] as Vector2).y, float(b2[2])])
	print("QA719 overlap_dress tag=%s blocks=%d overlaps=%d min_gap=%.2f pair=%s" % [tag, blocks.size(), d_overlaps, d_worst, d_pair])
	_check(d_overlaps == 0, "719 no drawn Grove core prop overlaps (min gap %.2f m: %s)" % [d_worst, d_pair])


func _pickup_check(island) -> void:
	var fun = island.get("fun_pass")
	if fun == null:
		return
	var space := (game.get_world_3d() as World3D).direct_space_state
	var inside := 0
	var near := 0
	var inside_list: Array[String] = []
	var nearest := 99.0
	for item: Dictionary in fun.pickups:
		var node: Node3D = item.get("node") as Node3D
		if node == null:
			continue
		var at: Vector3 = node.global_position
		var key := str(item.get("key", "?"))
		for sp: Array in _solid_points(island):
			var cat := str(sp[3])
			if cat != "prop" and cat != "scatter":
				continue
			var body: StaticBody3D = sp[2]
			var shapes: Array = _shape_rects(body)
			for rect: Rect2 in shapes:
				var cx := clampf(at.x, rect.position.x, rect.position.x + rect.size.x)
				var cz := clampf(at.z, rect.position.y, rect.position.y + rect.size.y)
				var d := Vector2(at.x - cx, at.z - cz).length()
				var inside_rect := at.x >= rect.position.x and at.x <= rect.position.x + rect.size.x and at.z >= rect.position.y and at.z <= rect.position.y + rect.size.y
				if inside_rect:
					d = -minf(minf(at.x - rect.position.x, rect.position.x + rect.size.x - at.x), minf(at.z - rect.position.y, rect.position.y + rect.size.y - at.z))
				if d < nearest:
					nearest = d
				if d < 0.05:
					inside += 1
					inside_list.append("%s in %s (d=%.2f)" % [key, str(sp[0]), d])
		# Standing room: 12 points on the 1.20 m take circle, checked at ankle,
		# waist and eye height against mask 1, terrain and pickup bodies ignored.
		var free := 0
		for k in 12:
			var ang := TAU * float(k) / 12.0
			var px: float = at.x + cos(ang) * 1.20
			var pz: float = at.z + sin(ang) * 1.20
			var gy: float = _ground_y(island, px, pz)
			var ok := true
			for lift in [0.35, 1.0, 1.5]:
				var shape := SphereShape3D.new()
				shape.radius = 0.26
				var q := PhysicsShapeQueryParameters3D.new()
				q.shape = shape
				q.transform = Transform3D(Basis(), Vector3(px, gy + lift, pz))
				q.collision_mask = 1
				q.collide_with_areas = false
				q.exclude = [node.get_rid()] if node is CollisionObject3D else []
				for hit in space.intersect_shape(q, 8):
					var col = hit.get("collider")
					if col == null or not (col is Node):
						continue
					var cn := col as Node
					if cn == node or node.is_ancestor_of(cn) or cn.is_ancestor_of(node):
						continue
					if _is_floor_like(cn):
						continue
					ok = false
					break
				if not ok:
					break
			if ok:
				free += 1
		if free == 0:
			near += 1
			inside_list.append("%s has no free stand point" % key)
	print("QA719 pickups_clear tag=%s pickups=%d in_prop_plan=%d no_free_stand_point=%d nearest_prop_gap=%.2f list=%s" % [
		tag, fun.pickups.size(), inside, near, nearest, "|".join(inside_list)])


func _is_floor_like(cn: Node) -> bool:
	var n := cn
	var depth := 0
	while n != null and depth < 4:
		var nm := (String(n.name) + "<" + String(n.get_parent().name if n.get_parent() != null else "") + ">").to_lower()
		if nm.contains("walkable") or nm.contains("ground") or nm.contains("boundary") or nm.contains("terrain") or nm.contains("floor") or nm.contains("check") or nm.contains("pickup") or nm.contains("funpickup") or nm.contains("rim"):
			return true
		n = n.get_parent()
		depth += 1
	return false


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
	print("QA719 stats tag=%s view=%s hour=dawn nodes=%d surfaces=%d instances=%d tris=%d materials=%d material_keys=%d frame_draws=%.1f frame_prims=%.1f" % [
		tag, vtag, nodes, surfaces, instances, tris, active.size(), keys.size(), frame_draws, frame_prims])
	return {"nodes": nodes, "surfaces": surfaces, "instances": instances, "tris": tris,
		"materials": active.size(), "keys": keys.size(), "frame_draws": frame_draws, "frame_prims": frame_prims}


func _arrival_breakdown(island) -> void:
	var cam: Camera3D = explorer.camera
	var groups := {}
	var stack: Array = [game]
	var total := 0
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		for child in cur.get_children():
			stack.append(child)
		if not (cur is GeometryInstance3D):
			continue
		var gi := cur as GeometryInstance3D
		if not gi.is_visible_in_tree():
			continue
		var c: Vector3 = gi.global_transform * gi.get_aabb().get_center()
		if not cam.is_position_in_frustum(c):
			continue
		total += 1
		var key := "other"
		if island.is_ancestor_of(cur):
			key = "island"
			if gi is MultiMeshInstance3D:
				key = "island_mm_" + String(cur.name)
			else:
				var p := cur.get_parent()
				if p == island:
					key = "island_loose"
				elif p != null and island.is_ancestor_of(p):
					key = "island:" + String(p.name)
		else:
			var n := cur
			var branch := ""
			while n.get_parent() != null and n.get_parent() != game:
				branch = String(n.name)
				n = n.get_parent()
			if n == game:
				key = "game:" + branch
			else:
				key = String(n.name)
		groups[key] = int(groups.get(key, 0)) + 1
	var parts: Array[String] = []
	var rows: Array = []
	for k in groups:
		rows.append([int(groups[k]), str(k)])
	rows.sort_custom(func(a, b): return a[0] > b[0])
	for row in rows:
		parts.append("%s=%d" % [str(row[1]), int(row[0])])
	print("QA719 arrival_geoms tag=%s frustum_geoms=%d groups=%s" % [tag, total, " ".join(parts)])


func _lane_floor(island, x: float, z: float) -> float:
	var h: float = _ground_y(island, x, z)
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
	print("QA719 walk tag=%s seg=%s frames=%d start=(%.2f,%.2f,%.2f) end=(%.2f,%.2f,%.2f) walked=%.2f remain=%.2f reached=%s end_clear=%.2f min_clear=%.2f max_clear=%.2f max_drop=%.2f holes=%d below=%d max_stall_far=%d floor=%s" % [
		tag, label, frames, start.x, start.y, start.z, endp.x, endp.y, endp.z, walked, remain_end, str(reached),
		endp.y - end_gy, min_clear, max_clear, max_drop, holes, below, max_stall_far, str(explorer.is_on_floor())])
	_check(holes == 0 and below == 0 and max_drop < 0.45,
		"719 walk %s has no hole and no fall-through (holes %d, below %d, max drop %.2f)" % [label, holes, below, max_drop])
	_check(reached and max_stall_far < 45,
		"719 walk %s reaches its target with no snag (reached %s, remain %.2f m, max stall far %d frames)" % [label, str(reached), remain_end, max_stall_far])
	if label.begins_with("stop:"):
		_check(absf(endp.y - end_gy) <= 0.60, "719 walk %s ends on the floor (clearance %.2f)" % [label, endp.y - end_gy])


func _walk_all(island) -> void:
	await _walk_segment(island, "arrival_to_arch", 0.0, 31.2, 0.0, 18.0, 0.6, 480)
	await _walk_segment(island, "edge_left", -20.0, 31.0, -20.0, 11.0, 0.9, 540)
	await _walk_segment(island, "edge_right", 20.0, 31.0, 20.0, 11.0, 0.9, 540)
	var def: Dictionary = island.definition
	# Guardian pass: walk the walked route through its closest point to the guardian.
	var g: Node3D = story.get("guardian") as Node3D if story != null else null
	if g != null:
		var pts := _route_points(def)
		var gp := Vector2(g.global_position.x, g.global_position.z)
		var bi := 0
		var bd := 1.0e9
		for i in pts.size():
			var d := pts[i].distance_to(gp)
			if d < bd:
				bd = d
				bi = i
		var i0 := maxi(0, bi - 6)
		var i1 := mini(pts.size() - 1, bi + 6)
		var a: Vector2 = pts[i0]
		var b: Vector2 = pts[i1]
		var g_clear := _seg_dist(gp.x, gp.y, a, b)
		print("QA719 guardian_pass tag=%s nearest_route=%.2f from=(%.2f,%.2f) to=(%.2f,%.2f) guardian=(%.2f,%.2f) guardian_to_walk_line=%.2f" % [tag, bd, a.x, a.y, b.x, b.y, gp.x, gp.y, g_clear])
		await _walk_segment(island, "guardian_pass", a.x, a.y, b.x, b.y, 0.8, 360)
	# Note: the seed glade's closed vine curtain (4.6 m wide) stands at (0, 14) until
	# the word is finished, so the far-side walk passes east of it at x = 4.
	await _walk_segment(island, "far_side", 4.0, 16.0, 4.0, -6.0, 0.6, 480)
	var stage := Vector2(0.0, 18.0)
	var specs: Array = []
	specs.append_array(def.get("stations", []))
	specs.append_array(def.get("puzzles", []))
	for spec: Dictionary in specs:
		var at := AdventureContent.vec(spec.get("at", [0, 0, 0]))
		var stop := Vector2(at.x, at.z)
		var dir := (stage - stop).normalized()
		var start := stop + dir * 6.0
		await _walk_segment(island, "stop:" + str(spec.get("id", "?")), start.x, start.y, stop.x, stop.y, 3.0, 300)
	for spec: Dictionary in def.get("friends", []):
		var at := AdventureContent.vec(spec.get("at", [0, 0, 0]))
		var stop := Vector2(at.x, at.z)
		var dir := (stage - stop).normalized()
		var start := stop + dir * 6.0
		await _walk_segment(island, "friend:" + str(spec.get("id", "?")), start.x, start.y, stop.x, stop.y, 2.6, 300)
