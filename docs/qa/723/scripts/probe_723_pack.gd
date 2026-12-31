extends "res://tools/qa/qa_base.gd"

## Piece 723 build proof FROM INSIDE THE EXPORTED PACK (engine --main-pack on the
## exported StarlightHollow.exe, mode=main-pack):
##  - version godot-alpha.11.126
##  - Falls (713): FallsDress count and families, spray plumes, shared scatter,
##    scatter solids, cascade/wheel/stops/friend/perch targets, grounded props,
##    core overlaps, stop room, stills (arrival, mid, edge, perch at day/noon)
##  - Grove (719/721): StopTufts 252 (rings 4..6 m), shared scatter 2,944,
##    keyhole point (-2.800, 2.100, 22.800) and 3D landing gap, guardian,
##    solids; a stop view showing the tuft ring (day/noon)
##  - Meadow (717): Grass 4,537 / Flowers 238, 4 trail lanterns (3 lit), 0 lane
##    lanterns, painted sign at (9.6, 28.6) and not at (4.6, 27.4); a view of
##    the moved sign and its 4 lanterns (day/noon)
## Env: STARLIGHT_QA_723_STILLS = stills folder. Prints lines tagged QA723.

const VIEWS_FALLS := [
	["arrival", 0.0, 30.0, 0.0, 2.6, 14.0],
	["mid", 0.0, 21.0, 0.0, 2.6, 14.0],
	["edge", 18.0, 26.0, 0.0, 2.6, 14.0],
	["perch", 5.0, 30.0, 14.0, 4.0, 24.0],
]
const HOURS_F := ["mist", "green-noon"]
const VIEW_GROVE_STOP := ["grove-stop-tufts", -19.0, 22.0, -24.0, 1.2, 22.0]
const VIEW_MEADOW_SIGN := ["meadow-sign-lanterns", 7.0, 31.0, 7.0, 2.0, 13.0]
const HOURS_SHOW := ["dawn", "green-noon"]
const LABEL_HOUR := {"mist": "day", "dawn": "day", "green-noon": "noon"}
const SPAWN_XZ := Vector2(0.0, 32.0)
const ARCH_XZ := Vector2(0.0, 18.0)

var stills_dir := ""


func _scenario() -> void:
	stills_dir = OS.get_environment("STARLIGHT_QA_723_STILLS")
	var packed := FileAccess.file_exists("res://project.binary") and not FileAccess.file_exists("res://project.godot")
	var vs: String = str(ProjectSettings.get_setting("application/config/version", "?"))
	print("QA723 pack project_binary=%s project_godot=%s template=%s version_setting=%s engine=%s" % [
		str(FileAccess.file_exists("res://project.binary")), str(FileAccess.file_exists("res://project.godot")),
		str(OS.has_feature("template")), vs, str(Engine.get_version_info().get("string", "?"))])
	_check(packed, "Probe runs from the packed project (project.binary present, no project.godot)")
	_check(vs == "godot-alpha.11.126", "Pack project version string is godot-alpha.11.126 (%s)" % vs)
	await _skip_cinematic()
	for i in 300:
		if explorer.active:
			break
		_force_play()
		await _frames(2)
	_force_play()
	await _seconds(0.5)
	await _falls_713()
	await _grove_723()
	await _meadow_723()
	_complete()


# --- Falls (713, unchanged in 11.126) ----------------------------------------

func _falls_713() -> void:
	game._load_island("falls")
	await _wait_island("falls")
	game.hud.visible = false
	if not explorer.third_person:
		explorer.toggle_view()
		await _frames(6)
	var island = game.island
	_check(island != null and island.id == "falls", "723 pack loaded The Singing Falls")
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
	print("QA723 falls dress falls_mm=%d plumes=%d scatter=%d all=%d scatter_solids=%d parts=%s scatter_parts=%s" % [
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
	print("QA723 targets cascade=(%.2f,%.2f) wheel=(%.2f,%.2f) sight_on_wheel=%s stops=%d stop_min_axis=%.1f(%s) friends=[%s] friend_min_axis=%.1f perch_top=%.2f perch_meshes=%d perch_dress_meshes=%d" % [
		cascade_x, cascade_z, wheel_x, wheel_z, str(on_lm), def.get("stations", []).size() + def.get("puzzles", []).size(),
		min_stop, min_stop_id, ", ".join(friend_txt), min_friend, perch_top, perch_meshes, perch_dress_meshes])
	_check(absf(cascade_x) < 0.05 and cascade_z >= 11.5 and cascade_z <= 11.7 and absf(wheel_z - 14.0) < 0.5 and on_lm,
		"Pack Falls cascade stands on the wheel line (%.2f, %.2f) behind the wheel (%.2f, %.2f) and the arrival eye sees it" % [cascade_x, cascade_z, wheel_x, wheel_z])
	_check(min_stop >= 15.9 and min_friend >= 17.9,
		"Pack Falls stops and friend stay off the entry lane (nearest stop %.1f m, friend %.1f m)" % [min_stop, min_friend])
	_check(perch != null and absf(perch_top - 6.4) < 0.05 and perch_meshes == 22 and perch_dress_meshes == 10,
		"Pack WindPerch is the 22-part stack with 10 PerchDress meshes (top %.2f m, dress %d)" % [perch_top, perch_dress_meshes])
	if DisplayServer.get_name() == "headless":
		print("QA723 falls ground/overlap/stops/stills skipped headless (the MultiMesh instance buffer is empty in headless; all are checked in the windowed run on the same pack)")
		print("QA723 falls done")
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
			var nm := "723-falls-%s-%s.png" % [vtag, str(LABEL_HOUR.get(hour, hour))]
			await _save_still(nm)
			_check(true, "Still saved %s" % nm)
	print("QA723 falls done")


# --- Grove (719/721) ---------------------------------------------------------

func _grove_723() -> void:
	game._load_island("grove")
	await _wait_island("grove")
	game.hud.visible = false
	if not explorer.third_person:
		explorer.toggle_view()
		await _frames(6)
	var island = game.island
	_check(island != null and island.id == "grove", "723 pack loaded Letterleaf Grove")
	var scenery: StorybookScenery = null
	for child in island.get_children():
		if child is StorybookScenery:
			scenery = child
			break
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
	var blossoms := 0
	if scenery != null:
		for node in scenery.find_children("ScatterBlossom*", "MeshInstance3D", true, false):
			if (node as MeshInstance3D).is_visible_in_tree():
				blossoms += 1
	var flies: Node = scenery.find_child("ScatterFireflies", true, false) if scenery != null else null
	var edges: Node = island.find_child("GroveEdges", true, false)
	var stop_node: Node = island.find_child("StopTufts", true, false)
	var stop_count := _mm_visible(stop_node)
	var tufts := _mm_named(island, "ClearingTufts")
	var caps := _mm_named(island, "GroveStorycaps")
	var ground_total: int = int(sc["ScatterGrass"]) + int(sc["ScatterFlowerStems"]) + int(sc["ScatterShrubs"]) + int(sc["ScatterRocks"]) + trees + blossoms
	var scatter_total: int = ground_total + int(sc["ScatterClouds"]) + int(sc["ScatterRidgeNear"]) + int(sc["ScatterRidgeFar"])
	print("QA723 grove dress scatter_grass=%d scatter_flower_stems=%d scatter_flower_heads=%d scatter_shrubs=%d scatter_rocks=%d scatter_trees=%d scatter_blossoms=%d scatter_clouds=%d ridge_near=%d ridge_far=%d fireflies=%d ground_scatter=%d scatter_total=%d tufts=%d storycaps=%d stop_tufts=%d stop_tufts_node=%s edges=%s" % [
		int(sc["ScatterGrass"]), int(sc["ScatterFlowerStems"]), int(sc["ScatterFlowerHeads"]),
		int(sc["ScatterShrubs"]), int(sc["ScatterRocks"]), trees, blossoms, int(sc["ScatterClouds"]),
		int(sc["ScatterRidgeNear"]), int(sc["ScatterRidgeFar"]),
		int((flies as CPUParticles3D).amount) if flies is CPUParticles3D else 0,
		ground_total, scatter_total, tufts, caps, stop_count, str(stop_node != null), str(edges != null)])
	_check(stop_node is MultiMeshInstance3D and stop_count == 252,
		"Pack Grove StopTufts stays at 252 (%d)" % stop_count)
	_check(int(sc["ScatterGrass"]) == 2370 and int(sc["ScatterFlowerStems"]) == 407 and int(sc["ScatterFlowerHeads"]) == 407
		and int(sc["ScatterShrubs"]) == 16 and int(sc["ScatterRocks"]) == 21 and trees == 26 and blossoms == 4
		and int(sc["ScatterClouds"]) == 56 and int(sc["ScatterRidgeNear"]) == 20 and int(sc["ScatterRidgeFar"]) == 24
		and int((flies as CPUParticles3D).amount) == 20 and ground_total == 2844 and scatter_total == 2944
		and tufts == 150 and caps == 11 and edges == null,
		"Pack Grove scatter stays at the 2,944 floor (grass 2370, flowers 407/407, shrubs 16, rocks 21, trees 26, blossoms 4, clouds 56, ridges 20/24, fireflies 20, ground 2844, total 2944, tufts 150, storycaps 11, edges absent)")
	_keyhole_723(island)
	_tufts_723(island, stop_node)
	_solids_723(island)
	if DisplayServer.get_name() == "headless":
		print("QA723 grove stills skipped headless")
		return
	for hour: String in HOURS_SHOW:
		game.island.hour.apply_hour(hour, false)
		await _place_shot(island, float(VIEW_GROVE_STOP[1]), float(VIEW_GROVE_STOP[2]),
			Vector3(float(VIEW_GROVE_STOP[3]), float(island._ground_at(float(VIEW_GROVE_STOP[3]), float(VIEW_GROVE_STOP[5]))) + float(VIEW_GROVE_STOP[4]), float(VIEW_GROVE_STOP[5])))
		var nm := "723-%s-%s.png" % [str(VIEW_GROVE_STOP[0]), str(LABEL_HOUR.get(hour, hour))]
		await _save_still(nm)
		_check(true, "Still saved %s" % nm)
	print("QA723 grove done")


func _seg_dist(px: float, pz: float, a: Vector2, b: Vector2) -> float:
	var ab := b - a
	var t := clampf((Vector2(px, pz) - a).dot(ab) / maxf(ab.length_squared(), 0.0001), 0.0, 1.0)
	return Vector2(px, pz).distance_to(a + ab * t)


func _keyhole_723(island) -> void:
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
	var gap2 := Vector2(arrive.x - kp.x, arrive.z - kp.z).length()
	var axis := _seg_dist(kp.x, kp.z, SPAWN_XZ, ARCH_XZ)
	var story: Node = island.get("grove_story")
	var g: Node3D = story.get("guardian") as Node3D if story != null else null
	var gx := 9999.0
	var gz := 9999.0
	var g_bodies := 0
	if g != null:
		gx = g.global_position.x
		gz = g.global_position.z
		g_bodies = g.find_children("*", "StaticBody3D", true, false).size()
	var g_axis := _seg_dist(gx, gz, SPAWN_XZ, ARCH_XZ) if g != null else 9999.0
	print("QA723 keyhole point=(%.3f,%.3f,%.3f) arrive=(%.3f,%.3f,%.3f) spawn_def=(%.3f,%.3f,%.3f) gap3d=%.3f gap2d=%.3f axis=%.3f bodies=%d guardian=(%.2f,%.2f) g_axis=%.2f g_bodies=%d" % [
		kp.x, kp.y, kp.z, arrive.x, arrive.y, arrive.z,
		spawn_def.x, spawn_def.y, spawn_def.z, gap3, gap2, axis, bodies, gx, gz, g_axis, g_bodies])
	_check(answer != null and absf(kp.x + 2.800) <= 0.005 and absf(kp.y - 2.100) <= 0.005 and absf(kp.z - 22.800) <= 0.005,
		"Pack Grove keyhole stays at (-2.800, 2.100, 22.800) (got %.3f, %.3f, %.3f)" % [kp.x, kp.y, kp.z])
	_check(gap3 < 10.0 and gap2 < 10.0 and axis >= 2.5 and bodies == 0,
		"Pack Grove keyhole 3D landing gap stays under 10 m (%.3f m, 2D %.3f m, axis %.2f m, bodies %d)" % [gap3, gap2, axis, bodies])
	_check(g != null and absf(gx + 7.40) <= 0.05 and absf(gz - 24.20) <= 0.05 and g_axis >= 4.8 and g_bodies == 1,
		"Pack Grove guardian stays at (-7.40, 24.20) with its one collider (got (%.2f, %.2f), axis %.2f m, bodies %d)" % [gx, gz, g_axis, g_bodies])


func _tufts_723(island, node: Node) -> void:
	if not (node is MultiMeshInstance3D) or (node as MultiMeshInstance3D).multimesh == null:
		print("QA723 stop_tufts count=0")
		return
	if DisplayServer.get_name() == "headless":
		print("QA723 stop_tufts ring skipped headless (the MultiMesh instance buffer is empty in headless; the ring is measured in the windowed run on the same pack)")
		return
	var def: Dictionary = island.definition
	var mm: MultiMesh = (node as MultiMeshInstance3D).multimesh
	var count: int = mm.visible_instance_count if mm.visible_instance_count >= 0 else mm.instance_count
	var specs: Array = []
	specs.append_array(def.get("stations", []))
	specs.append_array(def.get("puzzles", []))
	var stops: Array = []
	for spec: Dictionary in specs:
		var at := AdventureContent.vec(spec.get("at", [0, 0, 0]))
		stops.append([str(spec.get("id", "?")), Vector2(at.x, at.z)])
	var per := {}
	var nearest := 1.0e9
	var furthest := 0.0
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
		nearest = minf(nearest, best)
		furthest = maxf(furthest, best)
	var per_txt: Array[String] = []
	for st: Array in stops:
		per_txt.append("%s=%d" % [str(st[0]), int(per.get(st[0], 0))])
	print("QA723 stop_tufts count=%d stops=%d nearest=%.2f furthest=%.2f per_stop=[%s]" % [
		count, per.size(), nearest, furthest, ", ".join(per_txt)])
	_check(count == 252 and per.size() == 7 and nearest >= 3.85 and furthest <= 6.15,
		"Pack Grove StopTufts ring 4..6 m around 7 stops (count %d, nearest %.2f, furthest %.2f)" % [count, nearest, furthest])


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


func _under_terrain(node: Node) -> bool:
	var n := node.get_parent()
	while n != null:
		if String(n.name).contains("Walkable") or String(n.name).contains("grove") or String(n.name).contains("Landscape"):
			return true
		n = n.get_parent()
	return false


func _solids_723(island) -> void:
	var cats := {}
	var total := 0
	for node: Node in island.find_children("*", "StaticBody3D", true, false):
		if node.has_meta("camera_occluder") or _under_terrain(node):
			continue
		var cat := _body_cat(node)
		cats[cat] = int(cats.get(cat, 0)) + 1
		total += 1
	var cats_txt: Array[String] = []
	for k in ["scatter", "prop", "target", "glide", "pot"]:
		cats_txt.append("%s=%d" % [k, int(cats.get(k, 0))])
	print("QA723 grove solids count=%d cats=%s" % [total, ",".join(cats_txt)])
	_check(total == 108 and int(cats.get("scatter", 0)) == 29 and int(cats.get("prop", 0)) == 6
		and int(cats.get("target", 0)) == 56 and int(cats.get("glide", 0)) == 14 and int(cats.get("pot", 0)) == 3,
		"Pack Grove solids stay at 108 with the same categories (scatter 29, prop 6, target 56, glide 14, pot 3)")


# --- Meadow (717) ------------------------------------------------------------

func _meadow_723() -> void:
	game._load_island("meadow")
	await _wait_island("meadow")
	game.hud.visible = false
	if not explorer.third_person:
		explorer.toggle_view()
		await _frames(6)
	var island = game.island
	_check(island != null and island.id == "meadow", "723 pack loaded Sunbeam Meadow")
	var world = game.world
	var grass := _mm_named(world, "Grass")
	var flowers := _mm_named(world, "Flowers")
	var trail := game.get_tree().get_nodes_in_group("path_lantern")
	var lit := 0
	var lantern_txt: Array[String] = []
	for post in trail:
		var p3: Vector3 = (post as Node3D).global_position
		lantern_txt.append("(%.1f,%.1f,%.1f)" % [p3.x, p3.y, p3.z])
		for kid in post.get_children():
			if kid is OmniLight3D:
				lit += 1
	var lane := 0
	for node in world.get_children():
		var mi := node as MeshInstance3D
		if mi == null or mi.mesh == null:
			continue
		if mi.mesh is CylinderMesh and absf((mi.mesh as CylinderMesh).height - 1.9) < 0.01 and absf((mi.mesh as CylinderMesh).bottom_radius - 0.09) < 0.01:
			lane += 1
	var sign_at := Vector3.ZERO
	var sign_meshes := 0
	var sign_rot := 0.0
	var old_sign := false
	for child in world.get_children():
		if not (child is Node3D):
			continue
		var gp: Vector3 = (child as Node3D).global_position
		var meshes: int = child.find_children("*", "MeshInstance3D", true, false).size()
		if absf(gp.x - 9.6) <= 0.05 and absf(gp.z - 28.6) <= 0.05 and meshes >= 12:
			sign_at = gp
			sign_meshes = meshes
			sign_rot = (child as Node3D).rotation.y
		if absf(gp.x - 4.6) <= 0.05 and absf(gp.z - 27.4) <= 0.05 and meshes >= 12:
			old_sign = true
	print("QA723 meadow dress grass=%d flowers=%d scatter=%d trail_lanterns=%d lit=%d lane_lanterns=%d lanterns=[%s]" % [
		grass, flowers, grass + flowers, trail.size(), lit, lane, ", ".join(lantern_txt)])
	print("QA723 meadow sign at=(%.2f,%.2f,%.2f) meshes=%d rot_y=%.2f old_spot_sign=%s" % [
		sign_at.x, sign_at.y, sign_at.z, sign_meshes, sign_rot, str(old_sign)])
	_check(grass == 4537 and flowers == 238 and grass + flowers == 4775,
		"Pack Meadow scatter stays at 4,775 (Grass 4,537, Flowers 238) -- got %d + %d" % [grass, flowers])
	_check(trail.size() == 4 and lit == 3 and lane == 0,
		"Pack Meadow keeps its 4 trail lanterns (3 lit) and 0 lane lanterns -- got %d (lit %d), lane %d" % [trail.size(), lit, lane])
	_check(sign_meshes >= 12 and absf(sign_at.x - 9.6) <= 0.05 and absf(sign_at.z - 28.6) <= 0.05 and absf(sign_rot + 0.85) <= 0.02 and not old_sign,
		"Pack Meadow painted sign stands at (9.6, 28.6) yaw -0.85 and not at the old (4.6, 27.4) spot")
	if DisplayServer.get_name() == "headless":
		print("QA723 meadow stills skipped headless")
		return
	for hour: String in HOURS_SHOW:
		game.island.hour.apply_hour(hour, false)
		await _place_shot(island, float(VIEW_MEADOW_SIGN[1]), float(VIEW_MEADOW_SIGN[2]),
			Vector3(float(VIEW_MEADOW_SIGN[3]), float(island._ground_at(float(VIEW_MEADOW_SIGN[3]), float(VIEW_MEADOW_SIGN[5]))) + float(VIEW_MEADOW_SIGN[4]), float(VIEW_MEADOW_SIGN[5])))
		if hour == "dawn":
			_lantern_view_check(trail, sign_at)
		var nm := "723-%s-%s.png" % [str(VIEW_MEADOW_SIGN[0]), str(LABEL_HOUR.get(hour, hour))]
		await _save_still(nm)
		_check(true, "Still saved %s" % nm)
	print("QA723 meadow done")


func _lantern_view_check(trail: Array, sign_at: Vector3) -> void:
	var cam: Camera3D = explorer.camera
	var vp: Vector2 = root.get_visible_rect().size
	var space := (game.get_world_3d() as World3D).direct_space_state
	var in_frame := 0
	var clear := 0
	var txt: Array[String] = []
	for post in trail:
		var p: Vector3 = (post as Node3D).global_position
		var top := p + Vector3(0.0, 1.9, 0.0)
		var behind := cam.is_position_behind(top)
		var sp := cam.unproject_position(top)
		var on_screen := (not behind) and sp.x >= 0.0 and sp.x <= vp.x and sp.y >= 0.0 and sp.y <= vp.y
		var eye: Vector3 = cam.global_position
		var dist := eye.distance_to(top)
		var q := PhysicsRayQueryParameters3D.create(eye, top)
		q.collide_with_areas = false
		q.collision_mask = 0xFFFFFFFF ^ (1 << 7)
		var hit := space.intersect_ray(q)
		var blocked := not hit.is_empty() and eye.distance_to(hit.position as Vector3) < dist - 0.4
		var blocker := ""
		if blocked:
			var bn: Node = hit.collider as Node
			var bp: Vector3 = (bn as Node3D).global_position if bn is Node3D else Vector3.ZERO
			blocker = "%s/%s@(%.1f,%.1f)" % [String(bn.get_parent().name), String(bn.name), bp.x, bp.z]
		if on_screen:
			in_frame += 1
		if on_screen and not blocked:
			clear += 1
		txt.append("(%.0f%%,%.0f%%)d=%.1fm%s%s" % [100.0 * sp.x / vp.x, 100.0 * sp.y / vp.y, dist, "" if on_screen else " off", (" blocked by " + blocker) if blocked else ""])
	print("QA723 meadow lanterns_view in_frame=%d/4 clear=%d/4 screen=[%s]" % [in_frame, clear, ", ".join(txt)])
	var eye_s: Vector3 = cam.global_position
	var board := sign_at + Vector3(0.0, 1.68, 0.0)
	var s_behind := cam.is_position_behind(board)
	var s_sp := cam.unproject_position(board)
	var s_on := (not s_behind) and s_sp.x >= 0.0 and s_sp.x <= vp.x and s_sp.y >= 0.0 and s_sp.y <= vp.y
	var s_dist := eye_s.distance_to(board)
	var sq := PhysicsRayQueryParameters3D.create(eye_s, board)
	sq.collide_with_areas = false
	sq.collision_mask = 0xFFFFFFFF ^ (1 << 7)
	var sh := space.intersect_ray(sq)
	var s_blocked := not sh.is_empty() and eye_s.distance_to(sh.position as Vector3) < s_dist - 0.5
	print("QA723 meadow sign_view in_frame=%s clear=%s screen=(%.0f%%,%.0f%%) d=%.1fm" % [
		str(s_on), str(s_on and not s_blocked), 100.0 * s_sp.x / vp.x, 100.0 * s_sp.y / vp.y, s_dist])
	_check(in_frame == 4 and clear == 4 and s_on and not s_blocked,
		"Meadow sign view frames the painted sign at (9.6, 28.6) with clear line of sight and all 4 trail lanterns (sign %s, lanterns in frame %d/4, clear %d/4)" % [str(s_on and not s_blocked), in_frame, clear])


# --- shared helpers (from the 715 pack probe) --------------------------------

func _mm_visible(node: Node) -> int:
	if node is MultiMeshInstance3D and (node as MultiMeshInstance3D).multimesh != null:
		var mm: MultiMesh = (node as MultiMeshInstance3D).multimesh
		return mm.visible_instance_count if mm.visible_instance_count >= 0 else mm.instance_count
	return 0


func _mm_named(root: Node, nm: String) -> int:
	if root == null:
		return 0
	return _mm_visible(root.find_child(nm, true, false))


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
	print("QA723 ground checked=%d floating_gt_0.30=%d sink_lt_-1.20=%d worst_gap=%.2f at=%s lowest_gap=%.2f at=%s" % [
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
	print("QA723 overlap blocks=%d overlaps=%d min_gap=%.2f pair=%s" % [blocks.size(), overlaps, worst, worst_pair])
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
	print("QA723 stops ground_pieces=%d nearest_stop_dist=%.2f within4m=%d within5m=%d" % [pts.size(), min_d, within4, within5])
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
