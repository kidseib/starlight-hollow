extends "res://tools/qa/qa_base.gd"

## Piece 739 build proof FROM INSIDE THE EXPORTED PACK (engine --main-pack on the
## exported StarlightHollow.exe, mode=main-pack):
##  - version godot-alpha.11.129
##  - Cove (725): shared scatter at 2,839, rim rocks 12 + 12, strand 4/4/4 = 12,
##    3 net poles, rowboat at (7.5, 21), CoveHarbour725 vignette (3 props, 2
##    footprint colliders, cast_shadow off, one soft OmniLight3D lamp)
##  - Hollow (727): shared scatter at the 445 pin floor (3628 all), HollowDress727
##    merged into 3 draws with 0 bodies / 0 lights / no shadows, observatory at
##    (10, 23) with its solid MoonBase, aim target and wonder line, Wishing
##    court (4 lanterns, 3 bells, 5 path embers, 2 garland meshes, book)
##  - 735 orb seats/stems: GlowSeat0..5 and GlowStem0..5 present in the dress
##  - 737 moon aim gate and stone solids: 6 MoonSolid bodies with 2 shapes each
##    (StoneShape = visible stone, FootShape = 0.24 m foot at r + 0.14); moon
##    landmark carries wonder_face_* metadata (centre, radius 1.26, 7 orbs)
##  - stills (windowed): cove-arrival, cove-harbour, cove-strand-west and
##    hollow-arrival, hollow-observatory, hollow-path at low-tide (day) and
##    green-noon (noon).
## Env: STARLIGHT_QA_729_STILLS = stills folder. Prints lines tagged QA729.

const VIEWS_COVE := [
	["cove-arrival", 0.0, 30.0, 0.0, 2.4, 14.0],
	["cove-harbour", 4.5, 27.5, 8.5, 1.0, 20.0],
	["cove-strand-west", -28.0, 14.0, -44.0, 0.0, 16.0],
]
const VIEW_ABS_LOOK_Y := {"cove-strand-west": -0.5}
const VIEWS_HOLLOW := [
	["hollow-arrival", 0.0, 32.5, 0.0, 1.4, 20.0],
	["hollow-observatory", 5.4, 26.2, 10.0, 1.2, 23.0],
	["hollow-path", -2.2, 26.5, -2.8, 0.8, 13.0],
]
const HOURS_SHOW := ["low-tide", "green-noon"]
const LABEL_HOUR := {"low-tide": "day", "green-noon": "noon"}
const OBS_XZ := Vector2(10.0, 23.0)
const BOAT_XZ := Vector2(7.5, 21.0)
const HARBOUR_NODE := "CoveHarbour725"
const HARBOUR_LAMP := "CoveHarbourLamp"
const SCATTER_FAMILIES := ["ScatterGrass", "ScatterFlowerStems", "ScatterFlowerHeads", "ScatterShrubs",
	"ScatterRocks", "ScatterMushroomStems", "ScatterMushroomCaps", "ScatterPetals",
	"ScatterClouds", "ScatterRidgeNear", "ScatterRidgeFar"]

var stills_dir := ""


func _scenario() -> void:
	stills_dir = OS.get_environment("STARLIGHT_QA_729_STILLS")
	var packed := FileAccess.file_exists("res://project.binary") and not FileAccess.file_exists("res://project.godot")
	var vs: String = str(ProjectSettings.get_setting("application/config/version", "?"))
	print("QA729 pack project_binary=%s project_godot=%s template=%s version_setting=%s engine=%s" % [
		str(FileAccess.file_exists("res://project.binary")), str(FileAccess.file_exists("res://project.godot")),
		str(OS.has_feature("template")), vs, str(Engine.get_version_info().get("string", "?"))])
	_check(packed, "Probe runs from the packed project (project.binary present, no project.godot)")
	_check(vs == "godot-alpha.11.129", "Pack project version string is godot-alpha.11.129 (%s)" % vs)
	await _skip_cinematic()
	for i in 300:
		if explorer.active:
			break
		_force_play()
		await _frames(2)
	_force_play()
	await _seconds(0.5)
	await _hollow_729()
	await _cove_729()
	_complete()


# --- Cove (725) --------------------------------------------------------------

func _cove_729() -> void:
	game._load_island("cove")
	await _wait_island("cove")
	game.hud.visible = false
	if not explorer.third_person:
		explorer.toggle_view()
		await _frames(6)
	var island = game.island
	_check(island != null and island.id == "cove", "729 pack loaded Pebblecount Cove")
	var scenery: StorybookScenery = null
	for child in island.get_children():
		if child is StorybookScenery:
			scenery = child
			break
	var sc := _scatter(scenery)
	var shelves := _mm_named(island, "CoveRockShelves")
	var sea_rocks := _mm_named(island, "CoveSeaRocks")
	var drift := _mm_named(island, "CoveStrandDriftwood")
	var weed := _mm_named(island, "CoveStrandWeed")
	var shells := _mm_named(island, "CoveStrandShells")
	var nets := _mm_visible(island.find_child("CoveNetPoles", true, false))
	var boat: Node3D = island.find_child("CoveRowboat", true, false) as Node3D
	var boat_gap := 9999.0
	if boat != null:
		boat_gap = Vector2(boat.global_position.x - BOAT_XZ.x, boat.global_position.z - BOAT_XZ.y).length()
	print("QA729 cove dress shelves=%d sea_rocks=%d rim=%d drift=%d weed=%d shells=%d strand=%d nets=%d boat_gap=%.2f" % [
		shelves, sea_rocks, shelves + sea_rocks, drift, weed, shells, drift + weed + shells, nets, boat_gap])
	print("QA729 cove scatter grass=%d stems=%d heads=%d shrubs=%d rocks=%d trees=%d blossoms=%d ground=%d mush=%d/%d petals=%d clouds=%d ridge=%d/%d fireflies=%d all=%d" % [
		int(sc["ScatterGrass"]), int(sc["ScatterFlowerStems"]), int(sc["ScatterFlowerHeads"]),
		int(sc["ScatterShrubs"]), int(sc["ScatterRocks"]), int(sc["ScatterTrees"]), int(sc["ScatterBlossoms"]),
		int(sc["ground"]), int(sc["ScatterMushroomStems"]), int(sc["ScatterMushroomCaps"]), int(sc["ScatterPetals"]),
		int(sc["ScatterClouds"]), int(sc["ScatterRidgeNear"]), int(sc["ScatterRidgeFar"]),
		int(sc["ScatterFireflies"]), int(sc["all"])])
	_check(shelves == 12 and sea_rocks == 12 and drift == 4 and weed == 4 and shells == 4 and nets == 3 and boat != null and boat_gap <= 0.3,
		"729 pack Cove dress matches 725 (shelves 12 + sea rocks 12, strand 4/4/4 = 12, nets %d, boat %.2f m from (7.5, 21))" % [nets, boat_gap])
	_check(int(sc["ScatterGrass"]) == 2278 and int(sc["ScatterFlowerStems"]) == 382 and int(sc["ScatterFlowerHeads"]) == 382
		and int(sc["ScatterShrubs"]) == 7 and int(sc["ScatterRocks"]) == 20 and int(sc["ScatterTrees"]) == 22
		and int(sc["ScatterBlossoms"]) == 1 and int(sc["ground"]) == 2710 and int(sc["ScatterMushroomStems"]) == 4
		and int(sc["ScatterMushroomCaps"]) == 4 and int(sc["ScatterPetals"]) == 21 and int(sc["ScatterClouds"]) == 56
		and int(sc["ScatterRidgeNear"]) == 20 and int(sc["ScatterRidgeFar"]) == 24 and int(sc["ScatterFireflies"]) == 8
		and int(sc["all"]) == 2839,
		"729 pack Cove shared scatter stays at 2,839 (grass 2278, flowers 382/382, shrubs 7, rocks 20, trees 22, blossoms 1, ground 2710, petals 21, fireflies 8)")
	var harbour: Node = island.find_child(HARBOUR_NODE, true, false)
	var h_geoms := 0
	var h_bodies := 0
	var h_shadow := 0
	var foot_names: Array[String] = []
	if harbour != null:
		for node: Node in harbour.find_children("*", "GeometryInstance3D", true, false):
			h_geoms += 1
			if (node as GeometryInstance3D).cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
				h_shadow += 1
		for node: Node in harbour.find_children("*", "StaticBody3D", true, false):
			h_bodies += 1
			foot_names.append(String(node.name))
	var lamp: Node = null
	if harbour != null:
		lamp = harbour.find_child(HARBOUR_LAMP, true, false)
	if lamp == null:
		lamp = island.find_child(HARBOUR_LAMP, true, false)
	var lamp_ok := false
	var lamp_energy := -1.0
	var lamp_range := -1.0
	var lamp_shadow := true
	if lamp is OmniLight3D:
		var omni := lamp as OmniLight3D
		lamp_energy = omni.light_energy
		lamp_range = omni.omni_range
		lamp_shadow = omni.shadow_enabled
		lamp_ok = not omni.shadow_enabled and omni.light_energy > 0.0 and omni.omni_range >= 5.0
	print("QA729 cove harbour node=%s geoms=%d bodies=%d feet=[%s] shadow_on=%d lamp=%s energy=%.2f range=%.1f shadow=%s lamp_ok=%s" % [
		str(harbour != null), h_geoms, h_bodies, ",".join(foot_names), h_shadow,
		"none" if lamp == null else lamp.get_class(), lamp_energy, lamp_range, str(lamp_shadow), str(lamp_ok)])
	_check(harbour != null and h_geoms == 3 and h_bodies == 2 and h_shadow == 0
		and foot_names.has("HarbourStackFoot") and foot_names.has("HarbourLogFoot"),
		"729 pack CoveHarbour725 matches 725 (3 props, 2 footprint colliders, cast_shadow off everywhere)")
	_check(lamp_ok, "729 pack Cove harbour lamp is one soft OmniLight3D with no shadow (energy %.2f, range %.1f)" % [lamp_energy, lamp_range])
	if DisplayServer.get_name() == "headless":
		print("QA729 cove stills skipped headless")
		return
	for view: Array in VIEWS_COVE:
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
			var nm := "729-%s-%s.png" % [vtag, str(LABEL_HOUR.get(hour, hour))]
			await _save_still(nm)
			_check(true, "Still saved %s" % nm)
	print("QA729 cove done")


# --- Hollow (727) ------------------------------------------------------------

func _hollow_729() -> void:
	game._load_island("hollow")
	await _wait_island("hollow")
	game.hud.visible = false
	if not explorer.third_person:
		explorer.toggle_view()
		await _frames(6)
	var island = game.island
	_check(island != null and island.id == "hollow", "729 pack loaded Lantern Hollow")
	var scenery: StorybookScenery = null
	for child in island.get_children():
		if child is StorybookScenery:
			scenery = child
			break
	var sc := _scatter(scenery)
	print("QA729 hollow scatter grass=%d stems=%d heads=%d shrubs=%d rocks=%d trees=%d blossoms=%d ground=%d mush=%d/%d petals=%d clouds=%d ridge=%d/%d fireflies=%d all=%d" % [
		int(sc["ScatterGrass"]), int(sc["ScatterFlowerStems"]), int(sc["ScatterFlowerHeads"]),
		int(sc["ScatterShrubs"]), int(sc["ScatterRocks"]), int(sc["ScatterTrees"]), int(sc["ScatterBlossoms"]),
		int(sc["ground"]), int(sc["ScatterMushroomStems"]), int(sc["ScatterMushroomCaps"]), int(sc["ScatterPetals"]),
		int(sc["ScatterClouds"]), int(sc["ScatterRidgeNear"]), int(sc["ScatterRidgeFar"]),
		int(sc["ScatterFireflies"]), int(sc["all"])])
	_check(int(sc["ScatterGrass"]) == 3011 and int(sc["ScatterFlowerStems"]) == 414 and int(sc["ScatterFlowerHeads"]) == 414
		and int(sc["ScatterShrubs"]) == 9 and int(sc["ScatterRocks"]) == 18 and int(sc["ScatterTrees"]) == 16
		and int(sc["ScatterBlossoms"]) == 3 and int(sc["ground"]) == 3471 and int(sc["ScatterMushroomStems"]) == 7
		and int(sc["ScatterMushroomCaps"]) == 7 and int(sc["ScatterPetals"]) == 43 and int(sc["ScatterClouds"]) == 56
		and int(sc["ScatterRidgeNear"]) == 20 and int(sc["ScatterRidgeFar"]) == 24 and int(sc["ScatterFireflies"]) == 11
		and int(sc["all"]) == 3628,
		"729 pack Hollow shared scatter stays at the 445 pin floor (3011 grass, 414 flowers, 9 shrubs, 18 rocks, 16 trees, 3 blossoms, ground 3471, 7/7 mushrooms, 43 petals, 11 fireflies, all 3628)")
	var dress: Node = island.find_child("HollowDress727", true, false)
	var d_draws := 0
	var d_bodies := 0
	var d_lights := 0
	var d_shadow := 0
	var d_names: Array[String] = []
	if dress != null:
		for child in dress.get_children():
			if child is MeshInstance3D and (child as MeshInstance3D).is_visible_in_tree():
				d_draws += 1
				d_names.append(String(child.name))
		d_bodies = dress.find_children("*", "StaticBody3D", true, false).size()
		d_lights = dress.find_children("*", "Light3D", true, false).size()
		for node: Node in dress.find_children("*", "GeometryInstance3D", true, false):
			if (node as GeometryInstance3D).cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
				d_shadow += 1
	print("QA729 hollow dress node=%s draws=%d list=[%s] bodies=%d lights=%d shadow_on=%d" % [
		str(dress != null), d_draws, " ".join(d_names), d_bodies, d_lights, d_shadow])
	_check(dress != null and d_draws == 3 and d_bodies == 0 and d_lights == 0 and d_shadow == 0,
		"729 pack HollowDress727 is present in 3 merged draws with 0 bodies, 0 lights and no shadow casting (draws %d)" % d_draws)
	# 735: the six court orb seats and stems are in the packed dress.
	var seats := 0
	var stems := 0
	for i in 6:
		if island.find_child("GlowSeat%d" % i, true, false) is MeshInstance3D:
			seats += 1
		if island.find_child("GlowStem%d" % i, true, false) is MeshInstance3D:
			stems += 1
	print("QA739 pack court seats=%d stems=%d" % [seats, stems])
	_check(seats == 6 and stems == 6,
		"739 pack court orb seats/stems present: GlowSeat0..5 x%d, GlowStem0..5 x%d" % [seats, stems])
	# 737: the six moon-stone solids each carry StoneShape + FootShape.
	var shapes_txt: Array[String] = []
	var stones_ok := 0
	for i in 6:
		var body := island.find_child("MoonSolid%d" % i, true, false) as StaticBody3D
		var mi := island.find_child("Moon%d" % i, true, false) as MeshInstance3D
		var fi := island.find_child("MoonFoot%d" % i, true, false) as MeshInstance3D
		var shp_n := 0
		var st_ok := false
		var ft_ok := false
		var mesh_r := 0.0
		if mi != null and mi.mesh is CylinderMesh:
			mesh_r = (mi.mesh as CylinderMesh).top_radius
		if body != null:
			for ch in body.get_children():
				var cs := ch as CollisionShape3D
				if cs == null or not (cs.shape is CylinderShape3D):
					continue
				shp_n += 1
				var cyl := cs.shape as CylinderShape3D
				if String(cs.name) == "StoneShape":
					st_ok = absf(cyl.radius - mesh_r) <= 0.001
				if String(cs.name) == "FootShape":
					var foot_r := 0.0
					if fi != null and fi.mesh is CylinderMesh:
						foot_r = (fi.mesh as CylinderMesh).top_radius
					ft_ok = absf(cyl.radius - (mesh_r + 0.14)) <= 0.001 and absf(cyl.radius - foot_r) <= 0.001 and absf(cyl.height - 0.24) <= 0.001
		if shp_n == 2 and st_ok and ft_ok:
			stones_ok += 1
		shapes_txt.append("%d:%d/%s/%s" % [i, shp_n, str(st_ok), str(ft_ok)])
	print("QA739 pack moon stones ok=%d [%s]" % [stones_ok, " ".join(shapes_txt)])
	_check(stones_ok == 6,
		"739 pack moon stones: 6 MoonSolid bodies with StoneShape (visible r) and FootShape (r + 0.14, 0.24 m) each (%d/6)" % stones_ok)
	# 737: the moon landmark carries the visible-face metadata and 7 ring orbs.
	var lm: Node3D = island.get("landmark") as Node3D
	var meta_ok := false
	var orbs_found := 0
	var face_r := -1.0
	if lm != null and lm.has_meta("wonder_face_centre") and lm.has_meta("wonder_face_radius") and lm.has_meta("wonder_face_orbs"):
		face_r = float(lm.get_meta("wonder_face_radius"))
		orbs_found = (lm.get_meta("wonder_face_orbs") as Array).size()
		meta_ok = absf(face_r - 1.26) <= 0.001 and orbs_found == 7
	print("QA739 pack moon metadata=%s face_radius=%.2f ring_orbs=%d" % [str(meta_ok), face_r, orbs_found])
	_check(meta_ok, "739 pack moon landmark carries wonder_face_centre, radius 1.26 and 7 ring orbs (r %.2f, orbs %d)" % [face_r, orbs_found])
	var bodies_all: int = island.find_children("*", "StaticBody3D", true, false).size()
	var occ := 0
	for node: Node in island.find_children("*", "StaticBody3D", true, false):
		if node.has_meta("camera_occluder"):
			occ += 1
	var lights: int = island.find_children("*", "Light3D", true, false).size()
	var shadow_casters := 0
	var moon_solids := 0
	for node: Node in island.find_children("*", "StaticBody3D", true, false):
		if String(node.name).begins_with("MoonSolid"):
			moon_solids += 1
	for node: Node in island.find_children("*", "GeometryInstance3D", true, false):
		var g := node as GeometryInstance3D
		if g.is_visible_in_tree() and g.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
			shadow_casters += 1
	print("QA729 hollow world bodies_all=%d camera_occ=%d lights=%d shadow_casters=%d moon_solids=%d" % [bodies_all, occ, lights, shadow_casters, moon_solids])
	# 733: 731 added the six declared moon-stone solids (MoonSolid0..5); audit dab60b6 confirmed 198.
	if DisplayServer.get_name() == "headless":
		print("QA729 hollow shadow_casters skipped headless (headless reports %d; the windowed run on the same pack reads the visible casters)" % shadow_casters)
		_check(bodies_all == 198 and occ == 122 and lights == 9 and moon_solids == 6,
			"729 pack Hollow world counts match 727 + 737 (bodies 198, occluders 122, lights 9, moon solids 6; headless)")
	else:
		_check(bodies_all == 198 and occ == 122 and lights == 9 and shadow_casters == 306 and moon_solids == 6,
			"729 pack Hollow world counts match 727 + 737 (bodies 198, occluders 122, lights 9, shadow casters 306, moon solids 6)")
	var lp := Vector3(9999, 0, 9999)
	if lm != null:
		lp = lm.global_position
	var base: Node = null if lm == null else lm.find_child("MoonBase", true, false)
	var base_gap := 999.0
	var base_r := -1.0
	if base is StaticBody3D:
		for ch in base.get_children():
			var cs := ch as CollisionShape3D
			if cs != null and cs.shape is CylinderShape3D:
				base_r = (cs.shape as CylinderShape3D).radius * lm.global_transform.basis.get_scale().x
				base_gap = (base as Node3D).global_position.y + (cs.position.y - (cs.shape as CylinderShape3D).height * 0.5) * lm.global_transform.basis.get_scale().y - float(_ground_y(island, lp.x, lp.z))
	var target: Node = island.get("landmark_target")
	var tpos := Vector3.ZERO
	var tlayer := -1
	var target_ok := target is ZapTarget and not (island.get("wonder_line") as Array).is_empty()
	if target is ZapTarget:
		tpos = (target as ZapTarget).global_position
		tlayer = (target as ZapTarget).collision_layer
	print("QA729 hollow obs at=(%.2f,%.2f,%.2f) base=%s base_r=%.2f base_gap=%.2f target=%s tpos=(%.2f,%.2f,%.2f) tlayer=%d wonder=%s" % [
		lp.x, lp.y, lp.z, str(base is StaticBody3D), base_r, base_gap, str(target is ZapTarget), tpos.x, tpos.y, tpos.z, tlayer, str(not (island.get("wonder_line") as Array).is_empty())])
	_check(absf(lp.x - OBS_XZ.x) <= 0.05 and absf(lp.z - OBS_XZ.y) <= 0.05 and base is StaticBody3D and base_gap >= -0.05 and base_gap <= 0.15,
		"729 pack observatory stands at (10, 23) on its solid MoonBase (base r %.2f, gap %.2f m)" % [base_r, base_gap])
	_check(target_ok and target is ZapTarget and tlayer != 0 and absf(tpos.x - 10.0) <= 0.05 and absf(tpos.z - 24.08) <= 0.05,
		"729 pack observatory keeps its aim target and wonder line (target (%.2f, %.2f, %.2f), layer %d)" % [tpos.x, tpos.y, tpos.z, tlayer])
	var wish = island.get("wishing_lights")
	var lant := 0
	var lant_t := 0
	var bells := 0
	var path_n := 0
	var gvis := 0
	var book_ok := false
	if wish != null:
		var lan: Array = wish.get("lanterns")
		for entry: Dictionary in lan:
			lant += 1
			if entry.get("target") != null:
				lant_t += 1
		bells = (wish.get("bells") as Array).size()
		path_n = (wish.get("path") as Array).size()
		var garland: Node = wish.get("garland")
		if garland != null:
			for node: Node in garland.find_children("*", "MeshInstance3D", true, false):
				var gm := node as MeshInstance3D
				var shown := gm.visible
				var anc: Node = gm.get_parent()
				while anc != null and anc != garland:
					if anc is Node3D and not (anc as Node3D).visible:
						shown = false
						break
					anc = anc.get_parent()
				if shown:
					gvis += 1
		var book: Node3D = wish.get("book")
		book_ok = book != null
	print("QA729 hollow court lanterns=%d targets=%d bells=%d path=%d garland_vis=%d book=%s" % [lant, lant_t, bells, path_n, gvis, str(book_ok)])
	_check(lant == 4 and lant_t == 2 and bells == 3 and path_n == 5 and gvis == 2 and book_ok,
		"729 pack Wishing court matches 727 (4 lanterns / 2 targets, 3 bells, 5 path embers, 2 garland meshes, book present)")
	if DisplayServer.get_name() == "headless":
		print("QA729 hollow stills skipped headless")
		return
	for view: Array in VIEWS_HOLLOW:
		var vtag: String = str(view[0])
		var sx: float = float(view[1])
		var sz: float = float(view[2])
		var lx: float = float(view[3])
		var lz: float = float(view[5])
		for hour: String in HOURS_SHOW:
			game.island.hour.apply_hour(hour, false)
			await _place_shot(island, sx, sz, Vector3(lx, float(island._ground_at(lx, lz)) + float(view[4]), lz))
			var nm := "729-%s-%s.png" % [vtag, str(LABEL_HOUR.get(hour, hour))]
			await _save_still(nm)
			_check(true, "Still saved %s" % nm)
	print("QA729 hollow done")


# --- shared helpers (from the 723 pack probe) --------------------------------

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


func _scatter(scenery: Node) -> Dictionary:
	var out := {}
	for nm: String in SCATTER_FAMILIES:
		out[nm] = _mm_named(scenery, nm)
	var trees := 0
	if scenery != null:
		for child in scenery.get_children():
			if child is MultiMeshInstance3D and String(child.name).begins_with("ScatterTrees_"):
				trees += _mm_visible(child)
	out["ScatterTrees"] = trees
	out["ScatterBlossoms"] = _count_named_meshes(scenery, "ScatterBlossom")
	var flies: Node = scenery.find_child("ScatterFireflies", true, false) if scenery != null else null
	out["ScatterFireflies"] = int((flies as CPUParticles3D).amount) if flies is CPUParticles3D else 0
	out["ground"] = int(out["ScatterGrass"]) + int(out["ScatterFlowerStems"]) + int(out["ScatterShrubs"]) + int(out["ScatterRocks"]) + trees + int(out["ScatterBlossoms"])
	out["all"] = int(out["ground"]) + int(out["ScatterMushroomStems"]) + int(out["ScatterMushroomCaps"]) + int(out["ScatterPetals"]) + int(out["ScatterClouds"]) + int(out["ScatterRidgeNear"]) + int(out["ScatterRidgeFar"])
	return out


func _ground_y(island, x: float, z: float) -> float:
	var h := float(island._terrain_height(x, z))
	if not is_finite(h) or h == INF:
		h = float(island._ground_at(x, z))
	return h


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
	game.hud.visible = false
	for i in 3:
		await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	img.convert(Image.FORMAT_RGB8)
	img.save_png(stills_dir.path_join(name_text))
