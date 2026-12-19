extends "res://tools/qa/qa_base.gd"

## Piece 445: the big look pass, phase 3 — clutter cuts in Cove and Hollow, the
## Hollow observatory moved off the arrival axis, a trimmed Wishing Lights court
## and one shared material set plus static batches in Hollow.
##
## Cove: rim rocks 51 -> 24 (12 rock shelves + 12 sea rocks); strand 33 -> 15
##   (5 driftwood + 5 weed + 5 shells); the rowboat and net poles become one
##   harbour vignette (3 net poles in an arc beside the rowboat); the eight
##   lesson booths are restyled as five distinct harbour looks (one per look in
##   rotation) with their own frame colour and trim, every station kept.
## Hollow: the moon observatory moves from (0, 22) to (10, 23) off the arrival
##   axis; the shared scatter is thinned hardest here (named families); the
##   Wishing Lights court is trimmed (pavers 9 -> 5, path embers 9 -> 5, court
##   lanterns 4 -> 2, garland beads 14 -> 8) while every named light stays;
##   plain Scenery materials are shared into one set and the static Hollow props
##   (court pavers, garland, book, lantern shells, moon orbits) are batched.
## The two Hollow station groups at (-18, 28) and (22, 30) stay off the entry
## axis (spawn -> (0, 18)).
##
## Run headless: "$ENGINE" --headless --audio-driver Dummy --path godot --script res://tools/qa/qa_445_look_cuts_3.gd

const COVE_SHELVES := 12
const COVE_SEA_ROCKS := 12
const COVE_STRAND_MIN := 12
const COVE_STRAND_MAX := 18
const COVE_NET_POLE_MAX_BOAT := 3.5
const COVE_BOAT := Vector2(7.5, 21.0)
const COVE_LOOKS := 5
const HOLLOW_LANDMARK := Vector2(10.0, 23.0)
const HOLLOW_AXIS_MIN := 8.0
const HOLLOW_GROUPS_AXIS_MIN := 10.0
const HOLLOW_PATH_PAVERS := 5
const HOLLOW_PATH_EMBERS := 5
const HOLLOW_COURT_LANTERNS := 2
const HOLLOW_GARLAND_BEADS := 8
const HOLLOW_MATERIAL_MAX := 300
const HOLLOW_LANTERN_SHELL_MAX := 4


func _scenario() -> void:
	await _skip_cinematic()
	await _wait_control()
	_ensure_playing()
	await _cove_checks()
	await _hollow_checks()
	_complete()


func _seg_dist(px: float, pz: float, a: Vector2, b: Vector2) -> float:
	var ab := b - a
	var t := clampf((Vector2(px, pz) - a).dot(ab) / maxf(ab.length_squared(), 0.0001), 0.0, 1.0)
	return Vector2(px, pz).distance_to(a + ab * t)


func _entry_axis(zone: String, px: float, pz: float) -> float:
	var spawn := AdventureContent.vec(game.catalog.zones[zone].get("spawn", [0, 0, 0]))
	return _seg_dist(px, pz, Vector2(spawn.x, spawn.z), Vector2(0.0, 18.0))


func _mm_instances(root: Node, node_name: String) -> int:
	if root == null:
		return 0
	var node: Node = root.find_child(node_name, true, false)
	if node is MultiMeshInstance3D and (node as MultiMeshInstance3D).multimesh != null:
		var mm: MultiMesh = (node as MultiMeshInstance3D).multimesh
		return mm.visible_instance_count if mm.visible_instance_count >= 0 else mm.instance_count
	return -1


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


func _material_tally(island: Node) -> Vector2i:
	var active := {}
	var keys := {}
	for node in island.find_children("*", "MeshInstance3D", true, false):
		var item := node as MeshInstance3D
		if not item.is_visible_in_tree() or item.mesh == null:
			continue
		for s in item.mesh.get_surface_count():
			var mat: Material = item.get_active_material(s)
			if mat == null:
				continue
			active[mat.get_instance_id()] = true
			keys[_mat_key(mat)] = true
	return Vector2i(active.size(), keys.size())


func _cove_checks() -> void:
	if not await _go("cove"):
		_check(false, "445 the probe reaches Cove")
		return
	await _seconds(0.8)
	var island = game.island
	var shelves := _mm_instances(island, "CoveRockShelves")
	var rocks := _mm_instances(island, "CoveSeaRocks")
	var drift := _mm_instances(island, "CoveStrandDriftwood")
	var weed := _mm_instances(island, "CoveStrandWeed")
	var shells := _mm_instances(island, "CoveStrandShells")
	var nets_node: Node = island.find_child("CoveNetPoles", true, false)
	var nets := 0
	if nets_node is MultiMeshInstance3D and (nets_node as MultiMeshInstance3D).multimesh != null:
		nets = (nets_node as MultiMeshInstance3D).multimesh.instance_count
	print("QA445 cove shelves=%d sea_rocks=%d strand=%d+%d+%d nets=%d" % [shelves, rocks, drift, weed, shells, nets])
	_check(shelves == COVE_SHELVES and rocks == COVE_SEA_ROCKS,
		"445 the Cove rim rocks are cut from 51 to 24 (shelves %d, was 22; sea rocks %d, was 29)" % [shelves, rocks])
	var strand := maxi(drift, 0) + maxi(weed, 0) + maxi(shells, 0)
	_check(drift >= 0 and weed >= 0 and shells >= 0 and strand >= COVE_STRAND_MIN and strand <= COVE_STRAND_MAX,
		"445 the Cove strand is cut from 33 to about 15 (got %d: %d + %d + %d)" % [strand, drift, weed, shells])
	var boat: Node3D = island.find_child("CoveRowboat", true, false) as Node3D
	var boat_gap := 9999.0
	var far_pole := 0.0
	if boat != null:
		boat_gap = Vector2(boat.global_position.x - COVE_BOAT.x, boat.global_position.z - COVE_BOAT.y).length()
		if nets_node != null and nets_node.has_meta("placements"):
			var spots: Array = nets_node.get_meta("placements")
			for i in spots.size():
				var sp: Vector3 = spots[i]
				var d := Vector2(sp.x - boat.global_position.x, sp.z - boat.global_position.z).length()
				print("QA445 cove pole=%d at=(%.2f,%.2f) boat_gap=%.2f" % [i, sp.x, sp.z, d])
				far_pole = maxf(far_pole, d)
		else:
			far_pole = 9999.0
	print("QA445 cove boat=(%.2f,%.2f) gap=%.2f nets_far_from_boat=%.2f" % [
		boat.global_position.x if boat != null else -1.0, boat.global_position.z if boat != null else -1.0, boat_gap, far_pole])
	_check(boat != null and boat_gap <= 0.3, "445 the rowboat still sits at its cove harbour spot (%.2f m from (7.5, 21))" % boat_gap)
	_check(nets >= 2 and nets <= 4 and far_pole <= COVE_NET_POLE_MAX_BOAT,
		"445 the net poles stand with the rowboat as one harbour vignette (%d poles, farthest %.2f m from the boat, was 7.06 m)" % [nets, far_pole])
	# The eight Cove booths: every station kept, restyled as five harbour looks.
	var cove_lessons: Array = []
	for ch in island.get_children():
		if ch.get_script() != null and ch.get_script().resource_path.ends_with("lesson_station.gd"):
			cove_lessons.append(ch)
	var looks := {}
	var trimmed := 0
	var wood_set := {}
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
	print("QA445 cove lesson_booths=%d looks=%d trimmed=%d wood_colours=%d" % [cove_lessons.size(), looks.size(), trimmed, wood_set.size()])
	_check(cove_lessons.size() == 8, "445 all 8 Cove lesson booths are kept (got %d)" % cove_lessons.size())
	_check(looks.size() >= 4 and looks.size() <= COVE_LOOKS and trimmed == 8,
		"445 the 8 Cove booths are restyled as 4-5 harbour looks with trim on each (looks %d, trimmed %d/8)" % [looks.size(), trimmed])
	_check(wood_set.size() >= 4, "445 the Cove booth frames no longer share one wood colour (%d colours, was 1)" % wood_set.size())


func _hollow_checks() -> void:
	if not await _go("hollow"):
		_check(false, "445 the probe reaches Hollow")
		return
	await _seconds(0.8)
	var island = game.island
	var lm: Node3D = island.get("landmark") as Node3D
	var lp := Vector3(9999, 0, 9999)
	var axis := 9999.0
	if lm != null:
		lp = lm.global_position
		axis = _entry_axis("hollow", lp.x, lp.z)
	print("QA445 hollow landmark=(%.2f,%.2f,%.2f) axis=%.2f" % [lp.x, lp.y, lp.z, axis])
	_check(lm != null and absf(lp.x - HOLLOW_LANDMARK.x) <= 0.05 and absf(lp.z - HOLLOW_LANDMARK.y) <= 0.05 and axis >= HOLLOW_AXIS_MIN,
		"445 the moon observatory moves off the arrival axis from (0, 22) to (10, 23) (at %.1f, %.1f; axis %.1f m, was 0.0)" % [lp.x, lp.z, axis])
	var moon: Node = island.find_child("MoonObservatory", true, false)
	var base: Node = null if lm == null else lm.find_child("MoonBase", true, false)
	_check(moon != null and base is StaticBody3D,
		"445 the moon observatory keeps its authored model and solid base at the new spot")
	_check(island.get("landmark_target") is ZapTarget and not (island.get("wonder_line") as Array).is_empty(),
		"445 the moon observatory keeps its ray target and spoken wonder")
	# Shared scatter: the named Hollow counts.
	var grass := _mm_instances(island, "ScatterGrass")
	var stems := _mm_instances(island, "ScatterFlowerStems")
	var heads := _mm_instances(island, "ScatterFlowerHeads")
	var shrubs := _mm_instances(island, "ScatterShrubs")
	var rocks := _mm_instances(island, "ScatterRocks")
	var shrooms := _mm_instances(island, "ScatterMushroomStems")
	var petals := _mm_instances(island, "ScatterPetals")
	var flies: Node = island.find_child("ScatterFireflies", true, false)
	var fly_count := int((flies as CPUParticles3D).amount) if flies is CPUParticles3D else -1
	var blossom_count := 0
	for node in island.find_children("ScatterBlossom*", "MeshInstance3D", true, false):
		blossom_count += 1
	print("QA445 hollow scatter grass=%d flowers=%d/%d shrubs=%d rocks=%d mushrooms=%d petals=%d blossoms=%d flies=%d" % [
		grass, stems, heads, shrubs, rocks, shrooms, petals, blossom_count, fly_count])
	_check(grass >= 3000 and grass <= 3400, "445 Hollow grass is cut hardest from 16000 to about 3200 (got %d)" % grass)
	_check(stems >= 400 and stems <= 460 and stems == heads, "445 Hollow flowers are cut from 1100 to about 425 pairs (got %d/%d)" % [stems, heads])
	_check(shrubs >= 8 and shrubs <= 12, "445 Hollow shrubs are cut from 32 to about 11 (got %d)" % shrubs)
	_check(rocks >= 16 and rocks <= 22, "445 Hollow rocks are cut from 44 to about 20 (got %d)" % rocks)
	_check(shrooms >= 6 and shrooms <= 9, "445 Hollow mushrooms are cut from 22 to about 8 (got %d)" % shrooms)
	_check(petals >= 40 and petals <= 48, "445 Hollow petals are cut from 180 to 45 (got %d)" % petals)
	_check(blossom_count >= 3 and blossom_count <= 4, "445 Hollow tree blossoms are cut from 8 to 4 (got %d)" % blossom_count)
	_check(fly_count >= 10 and fly_count <= 14, "445 Hollow fireflies are cut from 30 to 12 (got %d)" % fly_count)
	# Wishing Lights court trimmed, every named light kept.
	var wish = island.get("wishing_lights")
	var wish_ok: bool = wish != null and is_instance_valid(wish)
	var path_n := 0
	var lanterns_n := 0
	var bells_n := 0
	var welcome_target := false
	var wish_target := false
	var garland: Node = null
	var book: Node = null
	if wish_ok:
		path_n = (wish.get("path") as Array).size()
		var lant: Array = wish.get("lanterns")
		lanterns_n = lant.size()
		bells_n = (wish.get("bells") as Array).size()
		welcome_target = lant.size() > 0 and lant[0].get("target") != null and is_instance_valid(lant[0].get("target"))
		wish_target = lant.size() > 1 and lant[1].get("target") != null and is_instance_valid(lant[1].get("target"))
		garland = wish.get("garland")
		book = wish.get("book")
	var garland_vis := 0
	if garland != null:
		for node in (garland as Node).find_children("*", "MeshInstance3D", true, false):
			var gm := node as MeshInstance3D
			var shown := gm.visible
			var anc: Node = gm.get_parent()
			while anc != null and anc != garland:
				if anc is Node3D and not (anc as Node3D).visible:
					shown = false
					break
				anc = anc.get_parent()
			if shown:
				garland_vis += 1
	var book_meshes := 0
	var book_ok: bool = false
	if book != null:
		book_meshes = (book as Node).find_children("*", "MeshInstance3D", true, false).size()
		var post = wish.get("page_post")
		book_ok = post != null and is_instance_valid(post) and post is ZapTarget
	print("QA445 hollow lights path=%d lanterns=%d bells=%d garland_visible_meshes=%d book_meshes=%d book_target=%s" % [
		path_n, lanterns_n, bells_n, garland_vis, book_meshes, str(book_ok)])
	_check(wish_ok and path_n == HOLLOW_PATH_EMBERS, "445 the Wishing Lights court path is trimmed from 9 pavers/embers to 5 (got %d embers)" % path_n)
	_check(wish_ok and lanterns_n == 2 + HOLLOW_COURT_LANTERNS and lanterns_n >= 4,
		"445 the court lanterns are cut from 4 to 2, keeping the welcome and wish lanterns (total %d, was 6)" % lanterns_n)
	_check(welcome_target and wish_target and bells_n == 3, "445 the welcome lantern, wish lantern and three wishing bells keep their targets")
	_check(garland != null and garland_vis >= 1 and garland_vis <= 3,
		"445 the garland is batched and trimmed to 8 beads (visible meshes %d, was 18 beads/18 meshes)" % garland_vis)
	_check(book_ok, "445 the celebration book and its zappable page post are kept")
	var court: Node = island.find_child("WishingCourt", true, false)
	var court_batches := 0
	var court_sources := 0
	if court != null:
		for node in court.find_children("*", "MeshInstance3D", true, false):
			var mi := node as MeshInstance3D
			if mi.visible:
				court_batches += 1
				court_sources = maxi(court_sources, int(mi.get_meta("batch_source_count", 0)))
	_check(court != null and court_batches >= 1 and court_batches <= 2 and court_sources == HOLLOW_PATH_PAVERS,
		"445 the 5 court pavers are batched into %d draw(s) (batch sources %d, was 9 separate)" % [court_batches, court_sources])
	# Lantern shells batched (paper stays separate because its material toggles).
	var shells_ok := 0
	var shell_meshes_max := 0
	if wish_ok:
		for entry: Dictionary in (wish.get("lanterns") as Array):
			var model = entry.get("model")
			if model == null or not is_instance_valid(model):
				continue
			var vis := 0
			for node in (model as Node).find_children("*", "MeshInstance3D", true, false):
				if (node as MeshInstance3D).is_visible_in_tree():
					vis += 1
			shell_meshes_max = maxi(shell_meshes_max, vis)
			if vis >= 1 and vis <= HOLLOW_LANTERN_SHELL_MAX:
				shells_ok += 1
	print("QA445 hollow lantern shells batched=%d max_visible=%d" % [shells_ok, shell_meshes_max])
	_check(shells_ok >= 4 and shell_meshes_max <= HOLLOW_LANTERN_SHELL_MAX,
		"445 the wishing lantern shells are batched (max %d visible shell meshes, was 13 separate)" % shell_meshes_max)
	# Material set: one shared instance per plain material.
	var tally := _material_tally(island)
	print("QA445 hollow materials instances=%d keys=%d" % [tally.x, tally.y])
	_check(tally.x <= HOLLOW_MATERIAL_MAX,
		"445 Hollow shares its plain base materials into one small set (visible material instances %d, was 446; limit %d)" % [tally.x, HOLLOW_MATERIAL_MAX])
	# The two station groups stay off the entry axis.
	var moong := 9999.0
	var countg := 9999.0
	for spec: Dictionary in game.catalog.zones["hollow"].get("stations", []):
		var at := AdventureContent.vec(spec.get("at", [0, 0, 0]))
		if str(spec.get("id", "")) == "hollow-moon-word":
			moong = _entry_axis("hollow", at.x, at.z)
		if str(spec.get("id", "")) == "hollow-lantern-count":
			countg = _entry_axis("hollow", at.x, at.z)
	print("QA445 hollow station_groups moon_word_axis=%.1f lantern_count_axis=%.1f" % [moong, countg])
	_check(moong >= HOLLOW_GROUPS_AXIS_MIN and countg >= HOLLOW_GROUPS_AXIS_MIN,
		"445 the two Hollow station/friend groups stay off the entry axis ((-18, 28) axis %.1f m; (22, 30) axis %.1f m)" % [moong, countg])
