extends "res://tools/qa/qa_base.gd"

## Piece 721 probe: Grove keyhole moved back north (qa_meadow_route 3D landing
## gap) and StopTufts rings around the Grove station/puzzle stops. Measures the
## keyhole point, its 3D gap to the landing spot, its 2D spawn distance, axis
## and bowed-route distance; StopTufts count, per-stop ring counts and radii,
## ground gaps; ClearingTufts/Storycaps/edges; shared scatter family counts;
## and every StaticBody3D as a normalised SOLID721 line for diffing against
## 86790aa. Takes stills at arrival, the 719 stop view and grove-sun, at dawn
## (day) and green-noon (noon).
## Args: <still_dir>. Env: STARLIGHT_QA_721_TAG.

const VIEWS := [
	["arrival", 0.0, 30.0, 0.0, 2.4, 0.0],
	["stop", -19.0, 22.0, -24.0, 1.2, 22.0],
	["sun", -4.0, -4.0, -4.0, 1.2, -10.0],
]
const HOURS_SHOW := ["dawn", "green-noon"]
const LABEL_HOUR := {"dawn": "day", "green-noon": "noon"}
const SPAWN_XZ := Vector2(0.0, 32.0)
const ARCH_XZ := Vector2(0.0, 18.0)

var still_dir := ""
var tag := "run"
var scenery: StorybookScenery = null


func _scenario() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		still_dir = args[0]
	tag = OS.get_environment("STARLIGHT_QA_721_TAG")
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
	_check(island != null and island.id == "grove", "721 loaded Letterleaf Grove (%s)" % str(island.id if island != null else "none"))
	var vps: Vector2 = root.get_visible_rect().size
	print("QA721 window tag=%s image=%dx%d logical=%.0fx%.0f display=%s version=%s" % [
		tag, root.get_texture().get_width(), root.get_texture().get_height(),
		vps.x, vps.y, DisplayServer.get_name(), str(ProjectSettings.get_setting("application/config/version", "?"))])
	for child in island.get_children():
		if child is StorybookScenery:
			scenery = child
			break
	_dress(island)
	_keyhole(island)
	_tufts(island)
	_solids(island)
	for view: Array in VIEWS:
		var vtag: String = str(view[0])
		var sx: float = float(view[1])
		var sz: float = float(view[2])
		for hour: String in HOURS_SHOW:
			game.island.hour.apply_hour(hour, false)
			await _place_shot(island, sx, sz, Vector3(float(view[3]), float(island._ground_at(float(view[3]), float(view[5]))) + float(view[4]), float(view[5])))
			await _capture_still(vtag, hour)
	game.island.hour.apply_hour("green-noon", false)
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
	var name_text := "721-%s-%s-%s.png" % [tag, vtag, str(LABEL_HOUR.get(hour, hour))]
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


func _dress(island) -> void:
	var sc := {}
	for nm: String in ["ScatterGrass", "ScatterFlowerStems", "ScatterFlowerHeads", "ScatterShrubs",
			"ScatterRocks", "ScatterMushroomStems", "ScatterMushroomCaps", "ScatterPetals",
			"ScatterClouds", "ScatterRidgeNear", "ScatterRidgeFar"]:
		sc[nm] = _mm_named(scenery, nm)
	var trees := 0
	if scenery != null:
		for child in scenery.get_children():
			if child is MultiMeshInstance3D and String(child.name).begins_with("ScatterTrees_"):
				trees += _mm_visible(child)
	var flies: Node = scenery.find_child("ScatterFireflies", true, false) if scenery != null else null
	var edges: Node = island.find_child("GroveEdges", true, false)
	var stop_node: Node = island.find_child("StopTufts", true, false)
	print("QA721 dress tag=%s scatter_grass=%d scatter_flower_stems=%d scatter_flower_heads=%d scatter_shrubs=%d scatter_rocks=%d scatter_trees=%d scatter_blossoms=%d scatter_clouds=%d ridge_near=%d ridge_far=%d fireflies=%d tufts=%d storycaps=%d stop_tufts=%d stop_tufts_node=%s edges=%s" % [
		tag, int(sc["ScatterGrass"]), int(sc["ScatterFlowerStems"]), int(sc["ScatterFlowerHeads"]),
		int(sc["ScatterShrubs"]), int(sc["ScatterRocks"]), trees,
		_count_named_meshes(scenery, "ScatterBlossom"), int(sc["ScatterClouds"]),
		int(sc["ScatterRidgeNear"]), int(sc["ScatterRidgeFar"]),
		int((flies as CPUParticles3D).amount) if flies is CPUParticles3D else 0,
		_mm_named(island, "ClearingTufts"), _mm_named(island, "GroveStorycaps"),
		_mm_visible(stop_node), str(stop_node != null), str(edges != null)])


func _seg_dist(px: float, pz: float, a: Vector2, b: Vector2) -> float:
	var ab := b - a
	var t := clampf((Vector2(px, pz) - a).dot(ab) / maxf(ab.length_squared(), 0.0001), 0.0, 1.0)
	return Vector2(px, pz).distance_to(a + ab * t)


func _route_points(def: Dictionary) -> Array[Vector2]:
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
		for i in stops.size():
			segs.append([spawn if i == 0 else stops[0], stops[i]])
	for spec: Dictionary in def.get("portals", []):
		if spec.has("at"):
			segs.append([spawn, Vector2(float(spec.at[0]), float(spec.at[2]))])
	for trail: Array in def.get("trails", []):
		segs.append([spawn, Vector2(float(trail[0]), float(trail[1]))])
	var pts: Array[Vector2] = []
	for seg in segs:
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


func _keyhole(island) -> void:
	var def: Dictionary = island.definition
	var answer: Node3D = island.get("meadow_answer") as Node3D
	var kp := Vector3.ZERO
	var bodies := 0
	if answer != null and answer.has_method("point"):
		kp = answer.point()
		bodies = answer.find_children("*", "StaticBody3D", true, false).size()
	var arrive: Vector3 = explorer.global_position
	var spawn_def := AdventureContent.vec(def.get("spawn", [0, 0, 0]))
	var gap3 := arrive.distance_to(kp)
	var gap3_def := spawn_def.distance_to(kp)
	var gap2 := Vector2(arrive.x - kp.x, arrive.z - kp.z).length()
	var axis := _seg_dist(kp.x, kp.z, SPAWN_XZ, ARCH_XZ)
	var route_min := 1.0e9
	var route_pt := Vector2.ZERO
	for pt in _route_points(def):
		var d := Vector2(kp.x, kp.z).distance_to(pt)
		if d < route_min:
			route_min = d
			route_pt = pt
	print("QA721 keyhole tag=%s point=(%.3f,%.3f,%.3f) arrive=(%.3f,%.3f,%.3f) spawn_def=(%.3f,%.3f,%.3f) gap3d=%.3f gap3d_def=%.3f gap2d=%.3f axis=%.3f route=%.3f route_near=(%.2f,%.2f) bodies=%d in_10m=%s" % [
		tag, kp.x, kp.y, kp.z, arrive.x, arrive.y, arrive.z,
		spawn_def.x, spawn_def.y, spawn_def.z, gap3, gap3_def, gap2, axis, route_min,
		route_pt.x, route_pt.y, bodies, str(gap3 < 10.0)])
	_check(answer != null and kp.x >= -2.85 and kp.x <= -2.75, "721 keyhole x stays inside the 444 pin [-2.85,-2.75] (x %.3f)" % kp.x)
	_check(axis >= 2.5, "721 keyhole stays off the arrival axis (axis %.2f m, needs >= 2.5)" % axis)
	_check(gap2 < 10.0, "721 keyhole 2D spawn distance stays under 10 m (%.2f m)" % gap2)
	_check(gap3 < 10.0, "721 keyhole 3D landing gap stays under 10 m (%.3f m)" % gap3)
	_check(route_min >= 2.0 and route_min <= 3.4, "721 keyhole stays 2..3 m off the bowed lane (route %.2f m)" % route_min)


func _aabb_bottom(xf: Transform3D, box: AABB) -> float:
	var lo := 1.0e20
	for i in 8:
		var corner := box.position + Vector3(
			box.size.x if i & 1 else 0.0,
			box.size.y if i & 2 else 0.0,
			box.size.z if i & 4 else 0.0)
		lo = minf(lo, float((xf * corner).y))
	return lo


func _tufts(island) -> void:
	var def: Dictionary = island.definition
	var node: Node = island.find_child("StopTufts", true, false)
	if not (node is MultiMeshInstance3D) or (node as MultiMeshInstance3D).multimesh == null:
		print("QA721 stop_tufts tag=%s count=0" % tag)
		return
	var mm: MultiMesh = (node as MultiMeshInstance3D).multimesh
	var count: int = mm.visible_instance_count if mm.visible_instance_count >= 0 else mm.instance_count
	var box := mm.mesh.get_aabb()
	var specs: Array = []
	specs.append_array(def.get("stations", []))
	specs.append_array(def.get("puzzles", []))
	var stops: Array = []
	for spec: Dictionary in specs:
		var at := AdventureContent.vec(spec.get("at", [0, 0, 0]))
		stops.append([str(spec.get("id", "?")), Vector2(at.x, at.z)])
	var per := {}
	var rmin := {}
	var rmax := {}
	var nearest := 1.0e9
	var furthest := 0.0
	var worst_hi := -999.0
	var worst_lo := 999.0
	var worst_at := ""
	var rows: Array = []
	for i in count:
		var xf: Transform3D = (node as Node3D).global_transform * mm.get_instance_transform(i)
		var p := Vector2(xf.origin.x, xf.origin.z)
		var best := 1.0e9
		var bid := ""
		for st: Array in stops:
			var d: float = p.distance_to(st[1])
			if d < best:
				best = d
				bid = st[0]
		per[bid] = int(per.get(bid, 0)) + 1
		rmin[bid] = minf(float(rmin.get(bid, 999.0)), best)
		rmax[bid] = maxf(float(rmax.get(bid, 0.0)), best)
		nearest = minf(nearest, best)
		furthest = maxf(furthest, best)
		var bottom := _aabb_bottom(xf, box)
		var gy: float = float(island._terrain_height(xf.origin.x, xf.origin.z))
		if not is_finite(gy) or gy == INF:
			gy = float(island._ground_at(xf.origin.x, xf.origin.z))
		var gap := bottom - gy
		if gap > worst_hi:
			worst_hi = gap
			worst_at = "%s@(%.1f,%.1f)" % [bid, xf.origin.x, xf.origin.z]
		worst_lo = minf(worst_lo, gap)
		rows.append([bid, xf.origin.x, xf.origin.z, best])
	for st: Array in stops:
		var id: String = st[0]
		var c := Vector2(st[1].x, st[1].y)
		if not per.has(id):
			print("QA721 stop_ring tag=%s stop=%s at=(%.2f,%.2f) count=0" % [tag, id, c.x, c.y])
			continue
		print("QA721 stop_ring tag=%s stop=%s at=(%.2f,%.2f) count=%d r_min=%.2f r_max=%.2f" % [
			tag, id, c.x, c.y, int(per[id]), float(rmin[id]), float(rmax[id])])
	print("QA721 stop_tufts tag=%s count=%d stops=%d nearest=%.2f furthest=%.2f ground_gap_min=%.3f ground_gap_max=%.3f worst_at=%s" % [
		tag, count, per.size(), nearest, furthest, worst_lo, worst_hi, worst_at])
	_check(count >= 30, "721 StopTufts adds a ring of tufts around the Grove stops (count %d)" % count)
	_check(nearest >= 3.85 and furthest <= 6.15, "721 every StopTuft sits in a 4..6 m ring (nearest %.2f, furthest %.2f)" % [nearest, furthest])
	_check(worst_hi <= 0.30 and worst_lo >= -0.30, "721 every StopTuft stands on the ground (gap %.3f..%.3f)" % [worst_lo, worst_hi])


func _under_terrain(node: Node) -> bool:
	var n := node.get_parent()
	while n != null:
		if String(n.name).contains("Walkable") or String(n.name).contains("grove") or String(n.name).contains("Landscape"):
			return true
		n = n.get_parent()
	return false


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


func _solids(island) -> void:
	var rows: Array = []
	var cats := {}
	for node: Node in island.find_children("*", "StaticBody3D", true, false):
		if node.has_meta("camera_occluder") or _under_terrain(node):
			continue
		var b := node as Node3D
		var cat := _body_cat(node)
		cats[cat] = int(cats.get(cat, 0)) + 1
		var nm := String(b.name)
		if nm.begins_with("@"):
			nm = "anon<" + String(b.get_parent().name) + ">"
		var p := Vector2(b.global_position.x, b.global_position.z)
		rows.append("SOLID721 cat=%s %s @(%.2f,%.2f) y=%.3f" % [cat, nm, p.x, p.y, b.global_position.y])
	rows.sort()
	for row in rows:
		print(row)
	var cats_txt: Array[String] = []
	for k in cats:
		cats_txt.append("%s=%d" % [str(k), int(cats[k])])
	print("QA721 solids tag=%s count=%d cats=%s" % [tag, rows.size(), ",".join(cats_txt)])
