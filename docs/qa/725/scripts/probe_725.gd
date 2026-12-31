extends "res://tools/qa/qa_base.gd"

## Piece 725 probe: Pebblecount Cove opened up and the harbour vignette.
## Measures the Cove's own dress (rim rock shelves and sea rocks, strand line,
## rowboat, net poles, jetty, sea, lighthouse, the 8 lesson booths) and the
## shared StorybookScenery scatter family by family, the visible mesh / draw /
## triangle / material counts at the five Cove stands of the 356 view set
## (arrival, harbour, shore, strand-east, strand-west), takes stills at low-tide
## (day) and green-noon (noon), checks the 445 bars and the 725 targets against
## the real runtime, checks grounded dress and collider overlaps, checks
## pickups against solid bodies, and walks the arrival lane, the south lane,
## every stop and every friend with injected W. Prints QA725 and SOLID725 lines.
## Args: <still_dir>. Env: STARLIGHT_QA_725_TAG.

const VIEWS := [
	["cove-arrival", 0.0, 30.0, 0.0, 2.4, 14.0],
	["cove-harbour", 4.5, 27.5, 8.5, 1.0, 20.0],
	["cove-shore", 0.0, -40.0, 4.0, 0.0, -52.0],
	["cove-strand-east", 30.0, 14.0, 44.0, 0.0, 18.0],
	["cove-strand-west", -28.0, 14.0, -44.0, 0.0, 16.0],
]
## The view stands use an explicit world height for the look point where the
## 356 probe did not read the ground (shore = 0.0, strand-east/west = -0.5).
const VIEW_ABS_LOOK_Y := {"cove-shore": 0.0, "cove-strand-east": -0.5, "cove-strand-west": -0.5}
const HOURS_SHOW := ["low-tide", "green-noon"]
const LABEL_HOUR := {"low-tide": "day", "green-noon": "noon"}
const COVE_SEA_LEVEL := -1.5
const BOAT_XZ := Vector2(7.5, 21.0)
const SCATTER_FAMILIES := ["ScatterGrass", "ScatterFlowerStems", "ScatterFlowerHeads", "ScatterShrubs",
	"ScatterRocks", "ScatterMushroomStems", "ScatterMushroomCaps", "ScatterPetals",
	"ScatterClouds", "ScatterRidgeNear", "ScatterRidgeFar"]
const COVE_MM_FAMILIES := ["CoveRockShelves", "CoveSeaRocks", "CoveStrandDriftwood", "CoveStrandWeed", "CoveStrandShells", "CoveNetPoles"]
const SEA_FAMILIES := ["CoveRockShelves", "CoveSeaRocks"]
## 725 target bars (filled from the live before run in the record).
const COVE_GRASS_MAX := 2700
const COVE_FLOWERS_MAX := 500
const COVE_STRAND_FLOOR := 12
const COVE_SHELVES := 12
const COVE_SEA_ROCKS := 12
const HARBOUR_NODE := "CoveHarbour725"
const HARBOUR_LAMP := "CoveHarbourLamp"

var still_dir := ""
var tag := "run"
var scenery: StorybookScenery = null


func _scenario() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		still_dir = args[0]
	tag = OS.get_environment("STARLIGHT_QA_725_TAG")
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
	game._load_island("cove")
	await _wait_island("cove")
	_force_play()
	game.hud.visible = false
	if not explorer.third_person:
		explorer.toggle_view()
		await _frames(6)
	var island = game.island
	_check(island != null and island.id == "cove", "725 loaded Pebblecount Cove (%s)" % str(island.id if island != null else "none"))
	var vps: Vector2 = root.get_visible_rect().size
	print("QA725 window tag=%s image=%dx%d logical=%.0fx%.0f display=%s version=%s" % [
		tag, root.get_texture().get_width(), root.get_texture().get_height(),
		vps.x, vps.y, DisplayServer.get_name(), str(ProjectSettings.get_setting("application/config/version", "?"))])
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
		var lx: float = float(view[3])
		var lz: float = float(view[5])
		var look_y: float = float(island._ground_at(lx, lz)) + float(view[4])
		if VIEW_ABS_LOOK_Y.has(vtag):
			look_y = float(VIEW_ABS_LOOK_Y[vtag])
		for hour: String in HOURS_SHOW:
			game.island.hour.apply_hour(hour, false)
			await _place_shot(island, sx, sz, Vector3(lx, look_y, lz))
			if hour == "low-tide":
				await _mesh_stats(island, vtag)
				if vtag == "cove-arrival":
					_arrival_breakdown(island)
				if vtag == "cove-harbour":
					_harbour_sight(island)
			await _capture_still(vtag, hour)
	game.island.hour.apply_hour("low-tide", false)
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
	var name_text := "725-%s-%s-%s.png" % [tag, vtag, str(LABEL_HOUR.get(hour, hour))]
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
	var shelves := _mm_named(island, "CoveRockShelves")
	var sea_rocks := _mm_named(island, "CoveSeaRocks")
	var drift := _mm_named(island, "CoveStrandDriftwood")
	var weed := _mm_named(island, "CoveStrandWeed")
	var shells := _mm_named(island, "CoveStrandShells")
	var nets_node: Node = island.find_child("CoveNetPoles", true, false)
	var nets := _mm_visible(nets_node)
	var boat: Node3D = island.find_child("CoveRowboat", true, false) as Node3D
	var jetty: Node3D = island.find_child("CoveJetty", true, false) as Node3D
	var sea: Node3D = island.find_child("CoveSea", true, false) as Node3D
	var lighthouse: Node3D = island.find_child("CoveLighthouse", true, false) as Node3D
	var boat_x := -999.0
	var boat_z := -999.0
	var boat_gap := 9999.0
	var far_pole := 9999.0
	var pole_txt: Array[String] = []
	if boat != null:
		boat_x = boat.global_position.x
		boat_z = boat.global_position.z
		boat_gap = Vector2(boat_x - BOAT_XZ.x, boat_z - BOAT_XZ.y).length()
	if nets_node != null and nets_node.has_meta("placements"):
		var spots: Array = nets_node.get_meta("placements")
		var far_from_boat := 0.0
		for i in spots.size():
			var sp: Vector3 = spots[i]
			var d := Vector2(sp.x - boat_x, sp.z - boat_z).length()
			far_from_boat = maxf(far_from_boat, d)
			pole_txt.append("(%.2f,%.2f)d=%.2f" % [sp.x, sp.z, d])
		far_pole = far_from_boat
	var cove_lessons: Array = []
	for ch in island.get_children():
		if ch.get_script() != null and ch.get_script().resource_path.ends_with("lesson_station.gd"):
			cove_lessons.append(ch)
	var looks := {}
	var trimmed := 0
	var wood_set := {}
	var booth_txt: Array[String] = []
	for item in cove_lessons:
		var lesson := item as Node3D
		var look_raw = lesson.get("harbour_look")
		var trim_raw = lesson.get("harbour_trim")
		var look := int(look_raw) if look_raw != null else -1
		var trim := int(trim_raw) if trim_raw != null else -1
		var wood = lesson.get("harbour_wood")
		if look >= 0 and trim >= 0:
			looks[look] = true
		if trim >= 0:
			var trim_nodes := 0
			for kid in lesson.find_children("HarbourTrim*", "MeshInstance3D", true, false):
				trim_nodes += 1
			if trim_nodes >= 3:
				trimmed += 1
		if wood is Color:
			wood_set[(wood as Color).to_html(false)] = true
		booth_txt.append("%s@(%.1f,%.1f)look=%d" % [String(lesson.name), lesson.global_position.x, lesson.global_position.z, look])
	# 725 harbour vignette and lamp.
	var harbour: Node = island.find_child(HARBOUR_NODE, true, false)
	var harbour_geoms := 0
	var harbour_bodies := 0
	var harbour_shadow_on := 0
	var harbour_txt: Array[String] = []
	if harbour != null:
		for node: Node in harbour.find_children("*", "GeometryInstance3D", true, false):
			var gi := node as GeometryInstance3D
			harbour_geoms += 1
			if gi.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
				harbour_shadow_on += 1
		for node: Node in harbour.find_children("*", "StaticBody3D", true, false):
			harbour_bodies += 1
		for node: Node in harbour.find_children("*", "Node3D", true, false):
			if node is GeometryInstance3D:
				harbour_txt.append("%s@(%.1f,%.1f,%.1f)" % [String(node.name), (node as Node3D).global_position.x, (node as Node3D).global_position.y, (node as Node3D).global_position.z])
	var lamp: Node = island.find_child(HARBOUR_LAMP, true, false)
	var lamp_type := "none"
	var lamp_energy := -1.0
	var lamp_range := -1.0
	var lamp_shadow := true
	var lamp_pos := Vector3.ZERO
	var lamp_color := "none"
	if lamp != null:
		lamp_type = lamp.get_class()
		lamp_pos = (lamp as Node3D).global_position if lamp is Node3D else Vector3.ZERO
		if lamp is OmniLight3D:
			var omni := lamp as OmniLight3D
			lamp_energy = omni.light_energy
			lamp_range = omni.omni_range
			lamp_shadow = omni.shadow_enabled
			lamp_color = omni.light_color.to_html(false)
	elif harbour != null:
		var l: Node = harbour.find_child(HARBOUR_LAMP, true, false)
		if l != null:
			lamp_type = l.get_class()
			lamp_pos = (l as Node3D).global_position if l is Node3D else Vector3.ZERO
			if l is OmniLight3D:
				var omni2 := l as OmniLight3D
				lamp_energy = omni2.light_energy
				lamp_range = omni2.omni_range
				lamp_shadow = omni2.shadow_enabled
				lamp_color = omni2.light_color.to_html(false)
	# World stats.
	var def: Dictionary = island.definition
	var cat_counts := {}
	var solids_prop := 0
	for sp: Array in _solid_points(island):
		var c := str(sp[3])
		cat_counts[c] = int(cat_counts.get(c, 0)) + 1
	solids_prop = int(cat_counts.get("prop", 0)) + int(cat_counts.get("scatter", 0))
	var cat_txt: Array[String] = []
	for k in cat_counts:
		cat_txt.append("%s=%d" % [str(k), int(cat_counts[k])])
	var occ := 0
	for node: Node in island.find_children("*", "StaticBody3D", true, false):
		if node.has_meta("camera_occluder"):
			occ += 1
	var bodies_all: int = island.find_children("*", "StaticBody3D", true, false).size()
	var solids_in_tree := 0
	for node: Node in island.get_children():
		if node is StaticBody3D and not node.has_meta("camera_occluder"):
			solids_in_tree += 1
	var lights: int = island.find_children("*", "Light3D", true, false).size()
	var shadow_casters := 0
	for node: Node in island.find_children("*", "GeometryInstance3D", true, false):
		var g := node as GeometryInstance3D
		if g.is_visible_in_tree() and g.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
			shadow_casters += 1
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
	var curio_n := 0
	if island.get("curios") != null:
		curio_n = island.get("curios").size()
	print("QA725 dress tag=%s shelves=%d sea_rocks=%d rim_total=%d drift=%d weed=%d shells=%d strand_total=%d nets=%d boat=(%.2f,%.2f) boat_gap=%.2f far_pole=%.2f poles=[%s] jetty=%s sea=%s lighthouse=%s" % [
		tag, shelves, sea_rocks, shelves + sea_rocks, drift, weed, shells, drift + weed + shells, nets,
		boat_x, boat_z, boat_gap, far_pole, ",".join(pole_txt), str(jetty != null), str(sea != null), str(lighthouse != null)])
	print("QA725 scatter tag=%s scatter_grass=%d scatter_flower_stems=%d scatter_flower_heads=%d scatter_shrubs=%d scatter_rocks=%d scatter_trees=%d scatter_blossoms=%d scatter_ground=%d scatter_mush_stems=%d scatter_mush_caps=%d scatter_petals=%d clouds=%d ridge_near=%d ridge_far=%d fireflies=%d scatter_all=%d" % [
		tag, int(sc["ScatterGrass"]), int(sc["ScatterFlowerStems"]), int(sc["ScatterFlowerHeads"]),
		int(sc["ScatterShrubs"]), int(sc["ScatterRocks"]), int(sc["ScatterTrees"]), int(sc["ScatterBlossoms"]),
		int(sc["ground"]), int(sc["ScatterMushroomStems"]), int(sc["ScatterMushroomCaps"]), int(sc["ScatterPetals"]),
		int(sc["ScatterClouds"]), int(sc["ScatterRidgeNear"]), int(sc["ScatterRidgeFar"]), int(sc["ScatterFireflies"]), int(sc["all"])])
	if scenery != null:
		for child in scenery.get_children():
			if child is MultiMeshInstance3D:
				print("QA725 scenery_mm tag=%s name=%s count=%d" % [tag, String(child.name), _mm_visible(child)])
			elif child is MeshInstance3D:
				print("QA725 scenery_mesh tag=%s name=%s count=1" % [tag, String(child.name)])
	print("QA725 booths tag=%s booths=%d looks=%d trimmed=%d wood_colours=%d list=[%s]" % [
		tag, cove_lessons.size(), looks.size(), trimmed, wood_set.size(), " ".join(booth_txt)])
	print("QA725 harbour tag=%s node=%s geoms=%d bodies=%d shadow_on=%d lamp=%s lamp_pos=(%.2f,%.2f,%.2f) energy=%.2f range=%.1f shadow=%s colour=%s list=[%s]" % [
		tag, str(harbour != null), harbour_geoms, harbour_bodies, harbour_shadow_on, lamp_type,
		lamp_pos.x, lamp_pos.y, lamp_pos.z, lamp_energy, lamp_range, str(lamp_shadow), lamp_color, " ".join(harbour_txt)])
	print("QA725 world tag=%s stations=%d puzzles=%d friends=%d portals=%d secrets=%d curios=%d solids_prop=%d camera_occ=%d lights=%d pickups=%d crouch_only=%d covers=%d pads=%d pots=%d puffs=%d body_cats=%s bodies_all=%d solids_top=%d shadow_casters=%d" % [
		tag, (def.get("stations", []) as Array).size(), (def.get("puzzles", []) as Array).size(),
		(def.get("friends", []) as Array).size(), (def.get("portals", []) as Array).size(),
		(def.get("secrets", []) as Array).size(), curio_n,
		solids_prop, occ, lights, pickups, crouch, covers, pads, pots, puffs, ",".join(cat_txt), bodies_all, solids_in_tree, shadow_casters])


func _targets(island) -> void:
	var shelves := _mm_named(island, "CoveRockShelves")
	var sea_rocks := _mm_named(island, "CoveSeaRocks")
	var drift := _mm_named(island, "CoveStrandDriftwood")
	var weed := _mm_named(island, "CoveStrandWeed")
	var shells := _mm_named(island, "CoveStrandShells")
	var strand := drift + weed + shells
	var nets_node: Node = island.find_child("CoveNetPoles", true, false)
	var nets := _mm_visible(nets_node)
	var boat: Node3D = island.find_child("CoveRowboat", true, false) as Node3D
	var boat_gap := 9999.0
	var far_pole := 9999.0
	if boat != null:
		boat_gap = Vector2(boat.global_position.x - BOAT_XZ.x, boat.global_position.z - BOAT_XZ.y).length()
		if nets_node != null and nets_node.has_meta("placements"):
			far_pole = 0.0
			for sp: Vector3 in (nets_node.get_meta("placements") as Array):
				far_pole = maxf(far_pole, Vector2(sp.x - boat.global_position.x, sp.z - boat.global_position.z).length())
	var sc := _scatter_counts()
	print("QA725 targets tag=%s shelves=%d sea_rocks=%d strand=%d/%d/%d boat_gap=%.2f nets=%d far_pole=%.2f grass=%d flowers=%d" % [
		tag, shelves, sea_rocks, drift, weed, shells, boat_gap, nets, far_pole, int(sc["ScatterGrass"]), int(sc["ScatterFlowerStems"])])
	_check(shelves == COVE_SHELVES and sea_rocks == COVE_SEA_ROCKS,
		"725 the Cove rim rocks stay on the 445-pinned 12 shelves + 12 sea rocks (got %d + %d)" % [shelves, sea_rocks])
	_check(strand >= COVE_STRAND_FLOOR and strand <= 18,
		"725 the Cove strand stays inside the 445 bar 12..18 (got %d: %d + %d + %d)" % [strand, drift, weed, shells])
	_check(int(sc["ScatterGrass"]) <= COVE_GRASS_MAX and int(sc["ScatterFlowerStems"]) <= COVE_FLOWERS_MAX
			and int(sc["ScatterFlowerStems"]) == int(sc["ScatterFlowerHeads"]),
		"725 the Cove shared scatter is cut hard (grass %d <= %d, flowers %d <= %d, stems == heads)" % [
			int(sc["ScatterGrass"]), COVE_GRASS_MAX, int(sc["ScatterFlowerStems"]), COVE_FLOWERS_MAX])
	_check(boat != null and boat_gap <= 0.3, "725 the Cove rowboat stays at its harbour spot (%.2f m from (7.5, 21))" % boat_gap)
	_check(nets >= 2 and nets <= 4 and far_pole <= 3.5,
		"725 the Cove net poles stay one vignette beside the boat (%d poles, farthest %.2f m, 445 bar)" % [nets, far_pole])
	var harbour: Node = island.find_child(HARBOUR_NODE, true, false)
	var harbour_geoms := 0
	var harbour_bodies := 0
	var harbour_shadow_on := 0
	var foot_names: Array[String] = []
	if harbour != null:
		for node: Node in harbour.find_children("*", "GeometryInstance3D", true, false):
			harbour_geoms += 1
			if (node as GeometryInstance3D).cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
				harbour_shadow_on += 1
		for node: Node in harbour.find_children("*", "StaticBody3D", true, false):
			harbour_bodies += 1
			foot_names.append(String(node.name))
	var lamp: Node = null
	if harbour != null:
		lamp = harbour.find_child(HARBOUR_LAMP, true, false)
	if lamp == null:
		lamp = island.find_child(HARBOUR_LAMP, true, false)
	var lamp_ok := false
	if lamp is OmniLight3D:
		var omni := lamp as OmniLight3D
		lamp_ok = not omni.shadow_enabled and omni.light_energy > 0.0 and omni.omni_range >= 5.0
	var foot_ok := harbour_bodies == 2 and foot_names.has("HarbourStackFoot") and foot_names.has("HarbourLogFoot")
	print("QA725 harbour_target tag=%s harbour=%s geoms=%d bodies=%d feet=[%s] shadow_on=%d lamp=%s lamp_ok=%s" % [
		tag, str(harbour != null), harbour_geoms, harbour_bodies, ",".join(foot_names), harbour_shadow_on,
		"none" if lamp == null else lamp.get_class(), str(lamp_ok)])
	_check(harbour != null and harbour_geoms >= 3 and foot_ok and harbour_shadow_on == 0,
		"725 the harbour vignette has cast_shadow off everywhere and only the two large props' footprint colliders (geoms %d, feet [%s], shadow_on %d)" % [
			harbour_geoms, ",".join(foot_names), harbour_shadow_on])
	_check(lamp_ok, "725 one soft harbour lamp glows with no shadow (OmniLight3D, energy > 0, range >= 5)")
	var boat_node: Node3D = island.find_child("CoveRowboat", true, false) as Node3D
	if boat_node != null and harbour != null:
		var boat_p := Vector2(boat_node.global_position.x, boat_node.global_position.z)
		var nearest := 99.0
		var nearest_nm := ""
		for node: Node in harbour.find_children("*", "Node3D", true, false):
			if not (node is GeometryInstance3D):
				continue
			var p := Vector2((node as Node3D).global_position.x, (node as Node3D).global_position.z)
			var d := p.distance_to(boat_p)
			if d < nearest:
				nearest = d
				nearest_nm = String(node.name)
		print("QA725 harbour_gap tag=%s nearest_to_boat=%.2f name=%s" % [tag, nearest, nearest_nm])
		_check(nearest >= 0.8 and nearest <= 6.0,
			"725 the harbour vignette frames the boat from 0.8..6.0 m (nearest %s at %.2f m)" % [nearest_nm, nearest])


func _under_terrain(node: Node) -> bool:
	var n := node.get_parent()
	while n != null:
		if String(n.name).contains("Walkable") or String(n.name).contains("cove") or String(n.name).contains("Landscape"):
			return true
		n = n.get_parent()
	return false


func _bounds_2d(node: Node) -> Array:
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
					print("FLOAT725 %s @(%.2f,%.2f) bottom=%.2f ground=%.2f gap=%.2f" % [str(sp[0]), p2.x, p2.y, bottom, gy, gap])
				if gap < -1.20:
					sink_count += 1
					print("SINK725 %s @(%.2f,%.2f) bottom=%.2f ground=%.2f gap=%.2f" % [str(sp[0]), p2.x, p2.y, bottom, gy, gap])
			if gap > 0.30:
				cat_floats[cat] = int(cat_floats.get(cat, 0)) + 1
		rows.append("SOLID725 cat=%s %s @(%.2f,%.2f) y=%.2f gap=%.2f" % [cat, str(sp[0]), p2.x, p2.y, body.global_position.y, gap])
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
			if n <= 80:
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
			print("ORPHAN725 %s @(%.1f,%.1f) nearest_mesh=%.1f" % [str(sp[0]), p2.x, p2.y, best])
	var cats: Array[String] = []
	for k in cat_counts:
		cats.append("%s=%d" % [str(k), int(cat_counts[k])])
	var fl: Array[String] = []
	for k in cat_floats:
		fl.append("%s=%d" % [str(k), int(cat_floats[k])])
	print("QA725 solids tag=%s count=%d cats=%s prop_like_gap_checked=%d floating_gt_0.30=%d sink_lt_-1.20=%d worst_gap=%.2f at=%s lowest_gap=%.2f at=%s orphan_solids=%d floats_all_cats=%s" % [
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
	for nm in COVE_MM_FAMILIES:
		var sn: Node = island.find_child(nm, true, false)
		if sn is MultiMeshInstance3D and (sn as MultiMeshInstance3D).multimesh != null:
			var smm2: MultiMesh = (sn as MultiMeshInstance3D).multimesh
			for i in smm2.visible_instance_count if smm2.visible_instance_count >= 0 else smm2.instance_count:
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
	print("QA725 stops tag=%s ground_pieces=%d nearest_stop_dist=%.2f within4m=%d within5m=%d" % [tag, pts.size(), min_d, within4, within5])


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
	var min_bottom := 999.0
	var min_bottom_at := ""
	var rows: Array = []
	# 1. Cove's own MultiMesh dress: rock shelves and sea rocks against the sea
	#    datum (they stand in the water at the cliff foot); strand line and net
	#    poles against the terrain.
	for nm: String in COVE_MM_FAMILIES:
		var node: Node = island.find_child(nm, true, false)
		if not (node is MultiMeshInstance3D) or (node as MultiMeshInstance3D).multimesh == null:
			continue
		var mm: MultiMesh = (node as MultiMeshInstance3D).multimesh
		if mm.mesh == null:
			continue
		var box := mm.mesh.get_aabb()
		var count: int = mm.visible_instance_count if mm.visible_instance_count >= 0 else mm.instance_count
		var fam_lowest := 999.0
		var fam_miny := 999.0
		var fam_maxy := -999.0
		var sea_fam := nm in SEA_FAMILIES
		for i in count:
			var xf: Transform3D = (node as Node3D).global_transform * mm.get_instance_transform(i)
			var bottom := _aabb_bottom(xf, box)
			var gy: float = COVE_SEA_LEVEL if sea_fam else _ground_y(island, xf.origin.x, xf.origin.z)
			var gap := bottom - gy
			rows.append([gap, "%s@(%.1f,%.1f)" % [nm, xf.origin.x, xf.origin.z], count])
			fam_lowest = minf(fam_lowest, gap)
			fam_miny = minf(fam_miny, bottom)
			fam_maxy = maxf(fam_maxy, bottom)
			if bottom < min_bottom:
				min_bottom = bottom
				min_bottom_at = "%s@(%.1f,%.1f)" % [nm, xf.origin.x, xf.origin.z]
		print("QA725 ground_family tag=%s name=%s count=%d ref=%s min_gap=%.2f bottom_y=[%.2f..%.2f]" % [
			tag, nm, count, "sea" if sea_fam else "terrain", fam_lowest, fam_miny, fam_maxy])
	# 2. Rowboat, jetty and each 725 harbour prop against the terrain.
	for nm2 in ["CoveRowboat", "CoveJetty"]:
		var nd: Node = island.find_child(nm2, true, false)
		if nd == null:
			continue
		var b: Array = _bounds_2d(nd)
		if b.is_empty():
			continue
		var c3: Vector3 = b[3]
		var gy2: float = _ground_y(island, c3.x, c3.z)
		rows.append([float(b[2]) - gy2, "%s@(%.1f,%.1f)" % [nm2, c3.x, c3.z], 1])
	var harbour_g: Node = island.find_child(HARBOUR_NODE, true, false)
	if harbour_g != null:
		for child in harbour_g.get_children():
			if not (child is Node3D):
				continue
			var hb: Array = _bounds_2d(child)
			if hb.is_empty():
				continue
			var hc: Vector3 = hb[3]
			var hgy: float = _ground_y(island, hc.x, hc.z)
			rows.append([float(hb[2]) - hgy, "%s@(%.1f,%.1f)" % [String(child.name), hc.x, hc.z], 1])
	# 3. Shared scatter, every ground family, up to 400 instances per family.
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
				rows.append([sbottom - sgy, "%s@(%.1f,%.1f)" % [cname, sxf.origin.x, sxf.origin.z], 1])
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
				print("FLOAT725_dress %s gap=%.2f" % [at, gap])
		if gap < -1.20:
			sink_count += 1
			if sink_count <= 12:
				print("SINK725_dress %s gap=%.2f" % [at, gap])
	print("QA725 ground tag=%s checked=%d floating_gt_0.30=%d sink_lt_-1.20=%d worst_gap=%.2f at=%s lowest_gap=%.2f at=%s min_bottom_y=%.2f at=%s" % [
		tag, checked, float_count, sink_count, worst, worst_at, lowest, lowest_at, min_bottom, min_bottom_at])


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
		if lower.contains("ground") or lower.contains("boundary") or lower.contains("water") or lower.contains("pond") or lower.contains("bridge") or lower.contains("rim") or lower.contains("deck") or lower.contains("terrain") or lower.contains("walkable"):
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
				print("QA725 overlap_pair tag=%s area=%.2f a=%s rect=%s b=%s rect=%s" % [
					tag, area, str(rects[i][0]), str(a), str(rects[j][0]), str(b)])
	print("QA725 overlap tag=%s colliders=%d overlaps=%d overlap_area=%.2f" % [tag, rects.size(), overlaps, area_sum])
	# Drawn core props: the rowboat, the 3 net poles and the 725 harbour meshes.
	var blocks: Array = []
	var boat: Node3D = island.find_child("CoveRowboat", true, false) as Node3D
	if boat != null:
		var bb: Array = _bounds_2d(boat)
		if not bb.is_empty():
			blocks.append(["rowboat", bb[0], float(bb[1])])
	var nets_node: Node = island.find_child("CoveNetPoles", true, false)
	if nets_node != null and nets_node.has_meta("placements"):
		var pi := 0
		for sp: Vector3 in (nets_node.get_meta("placements") as Array):
			blocks.append(["net%d" % pi, Vector2(sp.x, sp.z), 0.35])
			pi += 1
	var harbour: Node = island.find_child(HARBOUR_NODE, true, false)
	if harbour != null:
		for child in harbour.get_children():
			if child is Node3D and child.find_children("*", "MeshInstance3D", true, false).size() + (1 if child is MeshInstance3D else 0) > 0:
				var hb: Array = _bounds_2d(child)
				if not hb.is_empty():
					blocks.append(["harbour:" + String(child.name), hb[0], float(hb[1])])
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
				print("QA725 overlap_dress tag=%s gap=%.2f %s@(%.1f,%.1f) r=%.2f / %s@(%.1f,%.1f) r=%.2f" % [
					tag, gap, str(a2[0]), (a2[1] as Vector2).x, (a2[1] as Vector2).y, float(a2[2]),
					str(b2[0]), (b2[1] as Vector2).x, (b2[1] as Vector2).y, float(b2[2])])
	print("QA725 overlap_dress tag=%s blocks=%d overlaps=%d min_gap=%.2f pair=%s" % [tag, blocks.size(), d_overlaps, d_worst, d_pair])
	_check(d_overlaps == 0, "725 no drawn Cove harbour prop overlaps (min gap %.2f m: %s)" % [d_worst, d_pair])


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
	print("QA725 pickups_clear tag=%s pickups=%d in_prop_plan=%d no_free_stand_point=%d nearest_prop_gap=%.2f list=%s" % [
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
	print("QA725 stats tag=%s view=%s hour=low-tide nodes=%d surfaces=%d instances=%d tris=%d materials=%d material_keys=%d frame_draws=%.1f frame_prims=%.1f" % [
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
	print("QA725 arrival_geoms tag=%s frustum_geoms=%d groups=%s" % [tag, total, " ".join(parts)])


## 725: the harbour sight line, against the real runtime.
##   (a) walking-line eyes: the bowed spawn -> lighthouse path point nearest the
##       rowboat (the harbour bend) and the point nearest the lamp: the rowboat,
##       the 725 props and the lamp must each be clear of foreign solid bodies
##       from at least one of the two eyes;
##   (b) the harbour view camera (the cove-harbour still being captured now):
##       the 725 props and the lamp must be in the camera frame and their ray
##       from the camera eye must hit nothing foreign (solid layer 1 only; the
##       island hourglass's aim box is layer 2, camera occluders are ignored).
##       The rowboat is reported too: the authored hourglass stands between it
##       and this stand, so it is not required to be clear here.
var island_root: Node = null
func _sight_ray(space, eye: Vector3, at: Vector3, own: Node) -> String:
	if eye.distance_to(at) <= 0.2:
		return "clear"
	var q := PhysicsRayQueryParameters3D.create(eye, at)
	q.collide_with_areas = false
	q.collision_mask = 1
	var hit: Dictionary = space.intersect_ray(q)
	if hit.is_empty():
		return "clear"
	var hc: Node = hit.collider as Node
	if hc == null:
		return "clear"
	if own != null and (hc == own or own.is_ancestor_of(hc) or hc.is_ancestor_of(own)):
		return "clear"
	# Camera occluders are invisible, layer-128 chase-camera shapes; they cannot
	# block a look and are not drawn geometry.
	var walk: Node = hc
	while walk != null:
		if walk.has_meta("camera_occluder"):
			return "clear"
		walk = walk.get_parent()
	var chain := String(hc.name)
	var up: Node = hc.get_parent()
	var hops := 0
	while up != null and hops < 3 and up != island_root:
		chain += "<" + String(up.name)
		up = up.get_parent()
		hops += 1
	return "%s@(%s)" % [chain, str((hc as Node3D).global_position.round() if hc is Node3D else "?")]


func _harbour_sight(island) -> void:
	island_root = island
	var space := (game.get_world_3d() as World3D).direct_space_state
	var cam: Camera3D = explorer.camera
	var cam_eye: Vector3 = cam.global_position
	var vp: Vector2 = root.get_visible_rect().size
	var boat: Node3D = island.find_child("CoveRowboat", true, false) as Node3D
	var targets: Array = []
	if boat != null:
		var bb: Array = _bounds_2d(boat)
		if not bb.is_empty():
			targets.append(["rowboat", boat, bb[3]])
	var harbour: Node = island.find_child(HARBOUR_NODE, true, false)
	if harbour != null:
		for child in harbour.get_children():
			if not (child is Node3D):
				continue
			var hb: Array = _bounds_2d(child)
			if hb.is_empty():
				continue
			targets.append([String(child.name), child, hb[3]])
	var lamp: Node = harbour.find_child(HARBOUR_LAMP, true, false) if harbour != null else island.find_child(HARBOUR_LAMP, true, false)
	if lamp != null and lamp is Node3D:
		targets.append([HARBOUR_LAMP, lamp, (lamp as Node3D).global_position])
	# (a) two walking-line eyes.
	var pts: Array = island._cove_path_points()
	var bend := Vector2.ZERO
	var bend_d := 9999.0
	var edge := Vector2.ZERO
	var edge_d := 9999.0
	var lamp_at := Vector2(3.6, 24.6)
	for pp: Vector2 in pts:
		if boat != null:
			var d1: float = pp.distance_to(Vector2(boat.global_position.x, boat.global_position.z))
			if d1 < bend_d:
				bend_d = d1
				bend = pp
		var d2: float = pp.distance_to(lamp_at)
		if d2 < edge_d:
			edge_d = d2
			edge = pp
	var eyes: Array = [["bend(%.2f,%.2f)" % [bend.x, bend.y], Vector3(bend.x, float(island._ground_at(bend.x, bend.y)) + 1.55, bend.y)],
		["harbour_edge(%.2f,%.2f)" % [edge.x, edge.y], Vector3(edge.x, float(island._ground_at(edge.x, edge.y)) + 1.55, edge.y)]]
	var path_rows: Array[String] = []
	var path_clear := 0
	for item: Array in targets:
		var at: Vector3 = item[2]
		var best := ""
		for eye_item: Array in eyes:
			var r := _sight_ray(space, eye_item[1], at, item[1])
			if r == "clear":
				best = "clear from %s" % str(eye_item[0])
				break
			if best.is_empty():
				best = "%s from %s" % [r, str(eye_item[0])]
		if best.begins_with("clear"):
			path_clear += 1
		path_rows.append("%s: %s" % [str(item[0]), best])
	# (b) the harbour view camera.
	var cam_rows: Array[String] = []
	var cam_clear := 0
	var cam_new := 0
	var cam_in := 0
	var cam_new_in := 0
	for item: Array in targets:
		var tname := str(item[0])
		var at2: Vector3 = item[2]
		var sp := cam.unproject_position(at2)
		var on := sp.x >= 0.0 and sp.x <= vp.x and sp.y >= 0.0 and sp.y <= vp.y and not cam.is_position_behind(at2)
		var r2 := _sight_ray(space, cam_eye, at2, item[1])
		if on:
			cam_in += 1
		if tname != "rowboat":
			cam_new += 1
			if on:
				cam_new_in += 1
			if r2 == "clear":
				cam_clear += 1
		cam_rows.append("%s in=%s (%.0f%%,%.0f%%) d=%.1f hit=%s" % [tname, str(on), 100.0 * sp.x / maxf(vp.x, 1.0), 100.0 * sp.y / maxf(vp.y, 1.0), cam_eye.distance_to(at2), r2])
	print("QA725 harbour_sight tag=%s targets=%d path=[%s] cam=[%s]" % [
		tag, targets.size(), " | ".join(path_rows), " | ".join(cam_rows)])
	if harbour != null:
		_check(path_clear == targets.size() and cam_new_in == cam_new and cam_clear == cam_new,
			"725 the harbour sight line reads from the path and the harbour camera (path clear %d/%d; camera in-frame %d/%d and clear %d/%d of the 725 props and lamp; %d/%d targets in frame)" % [
				path_clear, targets.size(), cam_new_in, cam_new, cam_clear, cam_new, cam_in, targets.size()])


func _lane_floor(island, x: float, z: float) -> float:
	return _ground_y(island, x, z)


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
	print("QA725 walk tag=%s seg=%s frames=%d start=(%.2f,%.2f,%.2f) end=(%.2f,%.2f,%.2f) walked=%.2f remain=%.2f reached=%s end_clear=%.2f min_clear=%.2f max_clear=%.2f max_drop=%.2f holes=%d below=%d max_stall_far=%d floor=%s" % [
		tag, label, frames, start.x, start.y, start.z, endp.x, endp.y, endp.z, walked, remain_end, str(reached),
		endp.y - end_gy, min_clear, max_clear, max_drop, holes, below, max_stall_far, str(explorer.is_on_floor())])
	_check(holes == 0 and below == 0 and max_drop < 0.45,
		"725 walk %s has no hole and no fall-through (holes %d, below %d, max drop %.2f)" % [label, holes, below, max_drop])
	_check(reached and max_stall_far < 45,
		"725 walk %s reaches its target with no snag (reached %s, remain %.2f m, max stall far %d frames)" % [label, str(reached), remain_end, max_stall_far])
	if label.begins_with("stop:"):
		_check(absf(endp.y - end_gy) <= 0.60, "725 walk %s ends on the floor (clearance %.2f)" % [label, endp.y - end_gy])


func _walk_all(island) -> void:
	var def: Dictionary = island.definition
	await _walk_segment(island, "arrival_to_light", 0.0, 31.2, 0.0, 17.5, 0.8, 480)
	# The south lane from the lighthouse toward cove-take (-2, -9): straight lane,
	# stops 3 m short of the stop.
	await _walk_segment(island, "south_lane", -0.35, 10.0, -1.75, -6.0, 0.6, 480)
	var stage := Vector2(0.0, 14.0)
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
