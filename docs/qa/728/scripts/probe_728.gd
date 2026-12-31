extends "res://tools/qa/qa_base.gd"

## Piece 727 probe: Lantern Hollow opened up (shared scatter to the 445 floor,
## authored Hollow dress pass, observatory and WishingLights court reading as
## destinations, spawn view).
## Measures the Hollow's own dress (observatory, WishingLights court: lanterns,
## bells, path embers, garland, book, constellations, cast), the shared
## StorybookScenery scatter family by family, the visible mesh / draw / triangle
## / material counts at five Hollow stands (arrival = spawn view, mid,
## observatory, wishing, path), takes stills at low-tide (day) and green-noon
## (noon), checks the 445 bars and the 727 targets against the real runtime,
## checks grounded dress, collider overlaps, the spawn yaw and what it looks at,
## the observatory reach and aim target, and walks the arrival lane, the
## observatory approach, the wish court, every station and every friend with
## injected W. Prints QA727 and SOLID727 lines. Args: <still_dir>.
## Env: STARLIGHT_QA_727_TAG.

const VIEWS := [
	["hollow-arrival", 0.0, 32.5, 0.0, 1.4, 20.0],
	["hollow-mid", 0.0, 18.0, 6.0, 1.2, 23.0],
	["hollow-observatory", 5.4, 26.2, 10.0, 1.2, 23.0],
	["hollow-wishing", 0.0, 15.5, 0.0, 0.9, 8.7],
	["hollow-path", -2.2, 26.5, -2.8, 0.8, 13.0],
]
const HOURS_SHOW := ["low-tide", "green-noon"]
const LABEL_HOUR := {"low-tide": "day", "green-noon": "noon"}
const OBS_XZ := Vector2(10.0, 23.0)
const WISH_XZ := Vector2(0.0, 8.7)
const HOLLOW_DRESS := "HollowDress727"
const SCATTER_FAMILIES := ["ScatterGrass", "ScatterFlowerStems", "ScatterFlowerHeads", "ScatterShrubs",
	"ScatterRocks", "ScatterMushroomStems", "ScatterMushroomCaps", "ScatterPetals",
	"ScatterClouds", "ScatterRidgeNear", "ScatterRidgeFar"]
## 445 scatter windows for Hollow (unchanged pins).
const P_GRASS_MIN := 3000
const P_GRASS_MAX := 3400
const P_FLOWERS_MIN := 400
const P_FLOWERS_MAX := 460
const P_SHRUBS_MIN := 8
const P_SHRUBS_MAX := 12
const P_ROCKS_MIN := 16
const P_ROCKS_MAX := 22
const P_MUSH_MIN := 6
const P_MUSH_MAX := 9
const P_PETALS_MIN := 40
const P_PETALS_MAX := 48
const P_BLOSSOM_MIN := 3
const P_BLOSSOM_MAX := 4
const P_FLIES_MIN := 10
const P_FLIES_MAX := 14
## 727 targets (set from the live before run in the record).
const T_GRASS_MAX := 3100
const T_FLOWERS_MAX := 415
const T_SHRUBS_MAX := 10
const T_ROCKS_MAX := 19
const T_MUSH_MAX := 7
const T_PETALS_MAX := 43
const T_BLOSSOM_MAX := 3
const T_FLIES_MAX := 11

var still_dir := ""
var tag := "run"
var scenery: StorybookScenery = null
var island_root: Node = null


func _scenario() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		still_dir = args[0]
	tag = OS.get_environment("STARLIGHT_QA_727_TAG")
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
	game._load_island("hollow")
	await _wait_island("hollow")
	_force_play()
	game.hud.visible = false
	await _frames(8)
	if not explorer.third_person:
		explorer.toggle_view()
		await _frames(6)
	var island = game.island
	_check(island != null and island.id == "hollow", "727 loaded Lantern Hollow (%s)" % str(island.id if island != null else "none"))
	var vps: Vector2 = root.get_visible_rect().size
	print("QA727 window tag=%s image=%dx%d logical=%.0fx%.0f display=%s version=%s" % [
		tag, root.get_texture().get_width(), root.get_texture().get_height(),
		vps.x, vps.y, DisplayServer.get_name(), str(ProjectSettings.get_setting("application/config/version", "?"))])
	for child in island.get_children():
		if child is StorybookScenery:
			scenery = child
			break
	island_root = island
	var mode := OS.get_environment("STARLIGHT_QA_728_MODE")
	if mode == "dress":
		_dress728(island)
		_complete()
		return
	if mode == "walks":
		await _walks728(island)
		_complete()
		return
	if mode == "draws":
		await _draws728(island)
		_complete()
		return
	if mode == "aim":
		await _aim728(island)
		_complete()
		return
	_spawn_view(island)
	_dress_counts(island)
	_targets(island)
	_solids_list(island)
	_ground_check(island)
	_overlap_check(island)
	for view: Array in VIEWS:
		var vtag: String = str(view[0])
		var sx: float = float(view[1])
		var sz: float = float(view[2])
		var lx: float = float(view[3])
		var lz: float = float(view[5])
		var look_y: float = float(island._ground_at(lx, lz)) + float(view[4])
		for hour: String in HOURS_SHOW:
			game.island.hour.apply_hour(hour, false)
			await _place_shot(island, sx, sz, Vector3(lx, look_y, lz))
			if hour == "low-tide":
				await _mesh_stats(island, vtag)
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
	var name_text := "727-%s-%s-%s.png" % [tag, vtag, str(LABEL_HOUR.get(hour, hour))]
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


func _axis(px: float, pz: float) -> float:
	var spawn := AdventureContent.vec(game.catalog.zones["hollow"].get("spawn", [0, 0, 0]))
	var a := Vector2(spawn.x, spawn.z)
	var b := Vector2(0.0, 18.0)
	var ab := b - a
	var t := clampf((Vector2(px, pz) - a).dot(ab) / maxf(ab.length_squared(), 0.0001), 0.0, 1.0)
	return Vector2(px, pz).distance_to(a + ab * t)


func _lesson_list(island) -> Array:
	var out: Array = []
	for ch in island.get_children():
		if ch.get_script() != null and ch.get_script().resource_path.ends_with("lesson_station.gd"):
			out.append(ch)
	return out


func _dress_counts(island) -> void:
	var sc := _scatter_counts()
	var def: Dictionary = island.definition
	var cat_counts := {}
	for sp: Array in _solid_points(island):
		var c := str(sp[3])
		cat_counts[c] = int(cat_counts.get(c, 0)) + 1
	var solids_prop := int(cat_counts.get("prop", 0)) + int(cat_counts.get("scatter", 0))
	var cat_txt: Array[String] = []
	for k in cat_counts:
		cat_txt.append("%s=%d" % [str(k), int(cat_counts[k])])
	var occ := 0
	var bodies_all: int = island.find_children("*", "StaticBody3D", true, false).size()
	for node: Node in island.find_children("*", "StaticBody3D", true, false):
		if node.has_meta("camera_occluder"):
			occ += 1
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
	var curio_n := 0
	if island.get("curios") != null:
		curio_n = island.get("curios").size()
	var fun = island.get("fun_pass")
	var pickups := 0 if fun == null else int(fun.pickups.size())
	print("QA727 scatter tag=%s scatter_grass=%d scatter_flower_stems=%d scatter_flower_heads=%d scatter_shrubs=%d scatter_rocks=%d scatter_trees=%d scatter_blossoms=%d scatter_ground=%d scatter_mush_stems=%d scatter_mush_caps=%d scatter_petals=%d clouds=%d ridge_near=%d ridge_far=%d fireflies=%d scatter_all=%d" % [
		tag, int(sc["ScatterGrass"]), int(sc["ScatterFlowerStems"]), int(sc["ScatterFlowerHeads"]),
		int(sc["ScatterShrubs"]), int(sc["ScatterRocks"]), int(sc["ScatterTrees"]), int(sc["ScatterBlossoms"]),
		int(sc["ground"]), int(sc["ScatterMushroomStems"]), int(sc["ScatterMushroomCaps"]), int(sc["ScatterPetals"]),
		int(sc["ScatterClouds"]), int(sc["ScatterRidgeNear"]), int(sc["ScatterRidgeFar"]), int(sc["ScatterFireflies"]), int(sc["all"])])
	if scenery != null:
		for child in scenery.get_children():
			if child is MultiMeshInstance3D:
				print("QA727 scenery_mm tag=%s name=%s count=%d" % [tag, String(child.name), _mm_visible(child)])
			elif child is MeshInstance3D:
				print("QA727 scenery_mesh tag=%s name=%s count=1" % [tag, String(child.name)])
	print("QA727 world tag=%s stations=%d puzzles=%d friends=%d portals=%d secrets=%d curios=%d solids_prop=%d camera_occ=%d lights=%d pickups=%d body_cats=%s bodies_all=%d solids_top=%d shadow_casters=%d" % [
		tag, (def.get("stations", []) as Array).size(), (def.get("puzzles", []) as Array).size(),
		(def.get("friends", []) as Array).size(), (def.get("portals", []) as Array).size(),
		(def.get("secrets", []) as Array).size(), curio_n,
		solids_prop, occ, lights, pickups, ",".join(cat_txt), bodies_all, solids_in_tree, shadow_casters])
	# Stations, puzzles, friends and the lesson nodes that stand for them.
	var lesson_rows: Array[String] = []
	for item in _lesson_list(island):
		var l := item as Node3D
		var p := l.global_position
		lesson_rows.append("%s@(%.2f,%.2f) d_spawn=%.1f" % [String(l.name), p.x, p.z, Vector2(p.x, p.z).distance_to(Vector2(0.0, 31.0))])
	var spec_rows: Array[String] = []
	for spec: Dictionary in def.get("stations", []) + def.get("puzzles", []):
		var at := AdventureContent.vec(spec.get("at", [0, 0, 0]))
		spec_rows.append("%s@(%.2f,%.2f)%s" % [str(spec.get("id", "?")), at.x, at.z, "P" if spec.has("answers") or spec.has("pattern") else "S"])
	var friend_rows: Array[String] = []
	for spec: Dictionary in def.get("friends", []):
		var at2 := AdventureContent.vec(spec.get("at", [0, 0, 0]))
		friend_rows.append("%s@(%.2f,%.2f)" % [str(spec.get("id", "?")), at2.x, at2.z])
	print("QA727 stations tag=%s lessons=%d list=[%s] specs=[%s] friends=[%s]" % [
		tag, lesson_rows.size(), " ".join(lesson_rows), " ".join(spec_rows), " ".join(friend_rows)])


func _spawn_view(island) -> void:
	var def: Dictionary = island.definition
	var spawn := AdventureContent.vec(def.get("spawn", [0, 0, 0]))
	var want_yaw := float(def.get("spawn_yaw", 0.0))
	var p: Vector3 = explorer.global_position
	var yaw := explorer.rotation.y
	var cam: Camera3D = explorer.camera
	var fwd3: Vector3 = -cam.global_transform.basis.z
	var fwd2 := Vector2(fwd3.x, fwd3.z).normalized()
	var ex_fwd := Vector2(-sin(explorer.rotation.y), -cos(explorer.rotation.y))
	var vp: Vector2 = root.get_visible_rect().size
	var rows: Array[String] = []
	for item in [["observatory", Vector3(OBS_XZ.x, float(island._ground_at(OBS_XZ.x, OBS_XZ.y)) + 1.3, OBS_XZ.y)],
			["wish", Vector3(WISH_XZ.x, float(island._ground_at(WISH_XZ.x, WISH_XZ.y)) + 1.1, WISH_XZ.y)],
			["welcome", Vector3(-5.4, float(island._ground_at(-5.4, 24.7)) + 0.9, 24.7)],
			["amber_bell", Vector3(3.7, float(island._ground_at(3.7, 18.2)) + 0.3, 18.2)]]:
		var w: Vector3 = item[1]
		var d2 := Vector2(w.x - p.x, w.z - p.z)
		var ang_cam := rad_to_deg(fwd2.angle_to(d2.normalized())) if d2.length() > 0.1 else 0.0
		var ang_ex := rad_to_deg(ex_fwd.angle_to(d2.normalized())) if d2.length() > 0.1 else 0.0
		var infrustum := cam.is_position_in_frustum(w)
		var sp := cam.unproject_position(w)
		rows.append("%s d=%.1f yaw_cam=%.1f yaw_expl=%.1f in=%s at=(%.0f%%,%.0f%%)" % [
			str(item[0]), d2.length(), ang_cam, ang_ex, str(infrustum), 100.0 * sp.x / maxf(vp.x, 1.0), 100.0 * sp.y / maxf(vp.y, 1.0)])
	print("QA727 spawn tag=%s at=(%.2f,%.2f) yaw=%.3f want_yaw=%.3f cam_fwd=(%.2f,%.2f) explorer_fwd=(%.2f,%.2f) fov=%.1f targets=[%s]" % [
		tag, p.x, p.z, yaw, want_yaw, fwd2.x, fwd2.y, ex_fwd.x, ex_fwd.y, cam.fov, " | ".join(rows)])
	_check(absf(absf(angle_difference(yaw, want_yaw)) ) <= 0.02 or absf(angle_difference(yaw, want_yaw)) <= 0.02,
		"727 the Hollow spawn keeps spawn_yaw 0.0 (got %.3f)" % yaw)


var _obs_island: Node = null
func _ray_hit(eye: Vector3, at: Vector3, mask: int) -> Dictionary:
	var q := PhysicsRayQueryParameters3D.create(eye, at)
	q.collide_with_areas = true
	q.collision_mask = mask
	return (game.get_world_3d() as World3D).direct_space_state.intersect_ray(q)


func _chain(n: Node) -> String:
	var s := String(n.name)
	var up := n.get_parent()
	var hops := 0
	while up != null and hops < 4 and up != island_root:
		s += "<" + String(up.name)
		up = up.get_parent()
		hops += 1
	return s


func _observatory(island) -> void:
	var lm: Node3D = island.get("landmark") as Node3D
	var lp := Vector3(9999, 0, 9999)
	var axis := 9999.0
	if lm != null:
		lp = lm.global_position
		axis = _axis(lp.x, lp.z)
	var moon: Node = island.find_child("MoonObservatory", true, false)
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
	var target_ok := target is ZapTarget and not (island.get("wonder_line") as Array).is_empty()
	var tpos := Vector3.ZERO
	var tlayer := -1
	var tsize := Vector3.ZERO
	if target is ZapTarget:
		tpos = (target as ZapTarget).global_position
		tlayer = (target as ZapTarget).collision_layer
		var cshape = (target as ZapTarget).get("shape")
		if cshape is BoxShape3D:
			tsize = (cshape as BoxShape3D).size
	# Aim ray from a walking point 3.6 m in front of the base toward the wonder target.
	var dir := Vector2(-lp.x, 18.0 - lp.z).normalized()
	var ap := Vector2(lp.x + dir.x * (base_r + 1.1), lp.z + dir.y * (base_r + 1.1))
	var eye := Vector3(ap.x, float(_ground_y(island, ap.x, ap.y)) + 1.45, ap.y)
	var hit := _ray_hit(eye, tpos, 1 | 2)
	var hit_name := "none"
	var hit_ok := false
	if not hit.is_empty():
		var hc: Node = hit.collider as Node
		hit_name = _chain(hc)
		if target != null:
			hit_ok = hc == target or target.is_ancestor_of(hc) or hc.is_ancestor_of(target)
	var orbits: Node = null if lm == null else lm.find_child("MoonOrbits", true, false)
	var orbit_draws := 0
	if orbits != null:
		for nd in orbits.find_children("*", "MeshInstance3D", true, false):
			if (nd as MeshInstance3D).is_visible_in_tree() and nd.get_parent() == orbits:
				orbit_draws += 1
	var hg: Node = island.find_child("Hourglass", true, false)
	var hgp := Vector3.ZERO if not (hg is Node3D) else (hg as Node3D).global_position
	print("QA727 obs tag=%s at=(%.2f,%.2f,%.2f) axis=%.2f model=%s base=%s base_r=%.2f base_gap=%.2f target=%s tpos=(%.2f,%.2f,%.2f) tlayer=%d tsize=(%.2f,%.2f,%.2f) wonder=%s aim_eye=(%.2f,%.2f,%.2f) aim_hit=%s aim_ok=%s orbit_draws=%d hourglass=(%.2f,%.2f)" % [
		tag, lp.x, lp.y, lp.z, axis, str(moon != null), str(base is StaticBody3D), base_r, base_gap,
		str(target_ok), tpos.x, tpos.y, tpos.z, tlayer, tsize.x, tsize.y, tsize.z,
		str(not (island.get("wonder_line") as Array).is_empty()), eye.x, eye.y, eye.z, hit_name, str(hit_ok), orbit_draws, hgp.x, hgp.z])
	_check(lm != null and absf(lp.x - OBS_XZ.x) <= 0.05 and absf(lp.z - OBS_XZ.y) <= 0.05 and axis >= 8.0,
		"727 the moon observatory stays off the arrival axis at (10, 23) (at %.1f, %.1f; axis %.1f m)" % [lp.x, lp.z, axis])
	_check(moon != null and base is StaticBody3D and base_gap >= -0.05 and base_gap <= 0.15,
		"727 the moon observatory keeps its model and its solid base on the ground (gap %.2f m)" % base_gap)
	_check(target_ok and target is ZapTarget and (target as ZapTarget).collision_layer != 0 and hit_ok,
		"727 the moon observatory aim target takes a ray from the walk line (layer %d, first hit %s)" % [tlayer, hit_name])
	# Reach: walk from the corridor to a point 3.1 m from the observatory centre.
	_obs_island = island


func _court(island) -> void:
	var wish = island.get("wishing_lights")
	var rows: Array[String] = []
	var robe: Array[String] = []
	if wish == null or not is_instance_valid(wish):
		print("QA727 court tag=%s wish=absent" % tag)
		return
	var lan: Array = wish.get("lanterns")
	var lrows: Array[String] = []
	var l_n := 0
	var l_t := 0
	for i in lan.size():
		var entry: Dictionary = lan[i]
		var stand: Node3D = entry.get("stand")
		var p := stand.global_position if stand != null else Vector3.ZERO
		lrows.append("%d@(%.2f,%.2f)%s" % [i, p.x, p.z, "+T" if entry.get("target") != null else ""])
		if entry.get("target") != null:
			l_t += 1
		l_n += 1
	var bro: Array[String] = []
	for entry2: Dictionary in (wish.get("bells") as Array):
		var bn: Node3D = entry2.get("node")
		bro.append("%s@(%.2f,%.2f)" % [String(entry2.get("spec", {}).get("id", "?")).replace("hollow-bell-", ""), bn.global_position.x, bn.global_position.z])
	var path: Array = wish.get("path")
	var pro: Array[String] = []
	for pn in path:
		if pn is Node3D:
			pro.append("(%.2f,%.2f)" % [(pn as Node3D).global_position.x, (pn as Node3D).global_position.z])
	var garland: Node = wish.get("garland")
	var gvis := 0
	var gorb := 0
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
				gvis += 1
		for node2 in (garland as Node).get_children():
			if node2 is GeometryInstance3D and (node2 as GeometryInstance3D).is_visible_in_tree():
				gorb += 1
	var book: Node3D = wish.get("book")
	var consts: Node3D = wish.get("constellations")
	var stars := 0
	if consts != null:
		for node3 in consts.find_children("*", "MeshInstance3D", true, false):
			if (node3 as MeshInstance3D).is_visible_in_tree():
				stars += 1
	var cast: Array = wish.get("cast")
	var cro: Array[String] = []
	for c in cast:
		if c is Node3D:
			cro.append("(%.2f,%.2f)" % [(c as Node3D).global_position.x, (c as Node3D).global_position.z])
	var court: Node = island.find_child("WishingCourt", true, false)
	var court_draws := 0
	var court_src := 0
	if court != null:
		for node4 in court.find_children("*", "MeshInstance3D", true, false):
			var mi := node4 as MeshInstance3D
			if mi.visible:
				court_draws += 1
				court_src = maxi(court_src, int(mi.get_meta("batch_source_count", 0)))
	# Ring of light points: lanterns, bells, path embers, constellation stars, the garland beads.
	var pts: Array[Vector2] = []
	for entry3: Dictionary in lan:
		var st: Node3D = entry3.get("stand")
		if st != null:
			pts.append(Vector2(st.global_position.x, st.global_position.z))
	for entry4: Dictionary in (wish.get("bells") as Array):
		var b2: Node3D = entry4.get("node")
		if b2 != null:
			pts.append(Vector2(b2.global_position.x, b2.global_position.z))
	for pn2 in path:
		if pn2 is Node3D:
			pts.append(Vector2((pn2 as Node3D).global_position.x, (pn2 as Node3D).global_position.z))
	if consts != null:
		for node5 in consts.find_children("*", "MeshInstance3D", true, false):
			var s5 := node5 as Node3D
			if s5 != null and (node5 as MeshInstance3D).is_visible_in_tree():
				pts.append(Vector2(s5.global_position.x, s5.global_position.z))
	if garland != null:
		for node6 in garland.find_children("*", "GeometryInstance3D", true, false):
			if (node6 as GeometryInstance3D).is_visible_in_tree() and String(node6.name).begins_with("Orb"):
				pts.append(Vector2((node6 as Node3D).global_position.x, (node6 as Node3D).global_position.z))
	var max_d := 0.0
	var sum_d := 0.0
	var min_pair := 99.0
	var within8 := 0
	var within12 := 0
	var within16 := 0
	var annulus := 0
	for i in pts.size():
		var d := pts[i].distance_to(WISH_XZ)
		max_d = maxf(max_d, d)
		sum_d += d
		if d <= 8.0:
			within8 += 1
		if d <= 12.0:
			within12 += 1
		if d <= 16.0:
			within16 += 1
		if d >= 2.5 and d <= 6.5:
			annulus += 1
		for j in range(i + 1, pts.size()):
			min_pair = minf(min_pair, pts[i].distance_to(pts[j]))
	var spawn_d := WISH_XZ.distance_to(Vector2(0.0, 31.0))
	rows.append("wish_lantern=%s" % str(lan.size() > 1 and lan[1].get("stand") != null))
	print("QA727 court tag=%s lanterns=%d targets=%d lant=[%s] bells=%d bell=[%s] path=%d paver_draws=%d paver_src=%d path=[%s] garland_vis=%d garland_orbs=%d garland_pos=(%.2f,%.2f) book=(%.2f,%.2f) stars=%d consts=(%.2f,%.2f) cast=%d cast_pos=[%s] ring_pts=%d ring_max=%.2f ring_mean=%.2f ring_min_pair=%.2f within8=%d within12=%d within16=%d annulus2.5_6.5=%d wish_to_spawn=%.1f" % [
		tag, l_n, l_t, " ".join(lrows), bro.size(), " ".join(bro), path.size(), court_draws, court_src, " ".join(pro),
		gvis, gorb, (garland as Node3D).global_position.x if garland is Node3D else 0.0, (garland as Node3D).global_position.z if garland is Node3D else 0.0,
		book.global_position.x if book != null else 0.0, book.global_position.z if book != null else 0.0, stars,
		consts.global_position.x if consts != null else 0.0, consts.global_position.z if consts != null else 0.0,
		cast.size(), " ".join(cro), pts.size(), max_d, sum_d / maxf(1.0, float(pts.size())), min_pair, within8, within12, within16, annulus, spawn_d])


func _targets(island) -> void:
	_observatory(island)
	_court(island)
	var sc := _scatter_counts()
	var grass := int(sc["ScatterGrass"])
	var stems := int(sc["ScatterFlowerStems"])
	var heads := int(sc["ScatterFlowerHeads"])
	var shrubs := int(sc["ScatterShrubs"])
	var rocks := int(sc["ScatterRocks"])
	var mush := int(sc["ScatterMushroomStems"])
	var caps := int(sc["ScatterMushroomCaps"])
	var petals := int(sc["ScatterPetals"])
	var blossoms := int(sc["ScatterBlossoms"])
	var flies := int(sc["ScatterFireflies"])
	print("QA727 targets tag=%s grass=%d flowers=%d/%d shrubs=%d rocks=%d mushrooms=%d/%d petals=%d blossoms=%d flies=%d" % [
		tag, grass, stems, heads, shrubs, rocks, mush, caps, petals, blossoms, flies])
	# 445 windows (unchanged pins).
	_check(grass >= P_GRASS_MIN and grass <= P_GRASS_MAX, "727 Hollow grass stays in the 445 window 3000..3400 (got %d)" % grass)
	_check(stems >= P_FLOWERS_MIN and stems <= P_FLOWERS_MAX and stems == heads, "727 Hollow flowers stay in the 445 window 400..460 pairs (got %d/%d)" % [stems, heads])
	_check(shrubs >= P_SHRUBS_MIN and shrubs <= P_SHRUBS_MAX, "727 Hollow shrubs stay in the 445 window 8..12 (got %d)" % shrubs)
	_check(rocks >= P_ROCKS_MIN and rocks <= P_ROCKS_MAX, "727 Hollow rocks stay in the 445 window 16..22 (got %d)" % rocks)
	_check(mush >= P_MUSH_MIN and mush <= P_MUSH_MAX and mush == caps, "727 Hollow mushrooms stay in the 445 window 6..9 (got %d/%d)" % [mush, caps])
	_check(petals >= P_PETALS_MIN and petals <= P_PETALS_MAX, "727 Hollow petals stay in the 445 window 40..48 (got %d)" % petals)
	_check(blossoms >= P_BLOSSOM_MIN and blossoms <= P_BLOSSOM_MAX, "727 Hollow blossoms stay in the 445 window 3..4 (got %d)" % blossoms)
	_check(flies >= P_FLIES_MIN and flies <= P_FLIES_MAX, "727 Hollow fireflies stay in the 445 window 10..14 (got %d)" % flies)
	# 727 targets: scatter to the 445 floor.
	_check(grass <= T_GRASS_MAX, "727 Hollow grass is cut to the 445 floor (got %d <= %d)" % [grass, T_GRASS_MAX])
	_check(stems <= T_FLOWERS_MAX and stems == heads, "727 Hollow flowers are cut to the 445 floor (got %d/%d <= %d)" % [stems, heads, T_FLOWERS_MAX])
	_check(shrubs <= T_SHRUBS_MAX, "727 Hollow shrubs are cut to the 445 floor (got %d <= %d)" % [shrubs, T_SHRUBS_MAX])
	_check(rocks <= T_ROCKS_MAX, "727 Hollow rocks are cut to the 445 floor (got %d <= %d)" % [rocks, T_ROCKS_MAX])
	_check(mush <= T_MUSH_MAX and mush == caps, "727 Hollow mushrooms are cut to the 445 floor (got %d/%d <= %d)" % [mush, caps, T_MUSH_MAX])
	_check(petals <= T_PETALS_MAX, "727 Hollow petals are cut to the 445 floor (got %d <= %d)" % [petals, T_PETALS_MAX])
	_check(blossoms <= T_BLOSSOM_MAX, "727 Hollow blossoms are cut to the 445 floor (got %d <= %d)" % [blossoms, T_BLOSSOM_MAX])
	_check(flies <= T_FLIES_MAX, "727 Hollow fireflies are cut to the 445 floor (got %d <= %d)" % [flies, T_FLIES_MAX])
	# 727 dress pass and observatory reach come from the walk below; the dress
	# group is checked here.
	_dress_group(island)


func _dress_group(island) -> void:
	var grp: Node = island.find_child(HOLLOW_DRESS, true, false)
	var geoms := 0
	var bodies := 0
	var shadow_on := 0
	var draws := 0
	var rows: Array[String] = []
	var mm_count := 0
	if grp != null:
		for node: Node in grp.find_children("*", "GeometryInstance3D", true, false):
			var gi := node as GeometryInstance3D
			if not gi.is_visible_in_tree():
				continue
			if gi is MultiMeshInstance3D:
				var n := _mm_visible(gi)
				if n > 0:
					draws += 1
					mm_count += n
					rows.append("%s(mm,%d)@(%.1f,%.1f)" % [String(gi.name), n, gi.global_position.x, gi.global_position.z])
			else:
				draws += 1
				geoms += 1
				rows.append("%s@(%.1f,%.1f)" % [String(gi.name), gi.global_position.x, gi.global_position.z])
			if gi.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
				shadow_on += 1
		for node2: Node in grp.find_children("*", "StaticBody3D", true, false):
			bodies += 1
		for node3: Node in grp.find_children("*", "Light3D", true, false):
			rows.append("LIGHT:" + String(node3.name))
	print("QA727 dress tag=%s node=%s meshes=%d mm_instances=%d draw_nodes=%d bodies=%d lights=%d shadow_on=%d list=[%s]" % [
		tag, str(grp != null), geoms, mm_count, draws, bodies, grp.find_children("*", "Light3D", true, false).size() if grp != null else 0, shadow_on, " ".join(rows)])
	_check(grp != null and draws >= 1 and shadow_on == 0 and bodies == 0,
		"727 the Hollow dress pass exists with no shadow caster and no collider (draw nodes %d, shadow_on %d, bodies %d)" % [draws, shadow_on, bodies])


func _piece_aabb728(mi: MeshInstance3D) -> Array:
	var xf: Transform3D = mi.global_transform
	var box: AABB = mi.mesh.get_aabb()
	var lo := Vector3(1.0e9, 1.0e9, 1.0e9)
	var hi := Vector3(-1.0e9, -1.0e9, -1.0e9)
	for i in 8:
		var corner: Vector3 = xf * (box.position + Vector3(box.size.x if i & 1 else 0.0, box.size.y if i & 2 else 0.0, box.size.z if i & 4 else 0.0))
		lo = Vector3(minf(lo.x, corner.x), minf(lo.y, corner.y), minf(lo.z, corner.z))
		hi = Vector3(maxf(hi.x, corner.x), maxf(hi.y, corner.y), maxf(hi.z, corner.z))
	return [lo, hi]


func _pieces728(island) -> Array:
	var grp: Node = island.find_child(HOLLOW_DRESS, true, false)
	var out: Array = []
	if grp == null:
		return out
	for node in grp.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		if mi.mesh == null or not mi.is_visible_in_tree():
			continue
		var ab: Array = _piece_aabb728(mi)
		out.append({"name": String(mi.name), "lo": ab[0], "hi": ab[1], "mi": mi})
	return out


func _dress728(island) -> void:
	var grp: Node = island.find_child(HOLLOW_DRESS, true, false)
	var pieces := _pieces728(island)
	print("QA728 dress node=%s pieces=%d bodies=%d lights=%d shadow_on=%d" % [str(grp != null), pieces.size(), grp.find_children("*", "StaticBody3D", true, false).size() if grp != null else 0, grp.find_children("*", "Light3D", true, false).size() if grp != null else 0, 0])
	var hg := Vector2(5.80, 22.50)
	var shadow_on := 0
	for p: Dictionary in pieces:
		var lo: Vector3 = p.lo
		var hi: Vector3 = p.hi
		var c := Vector2((lo.x + hi.x) * 0.5, (lo.z + hi.z) * 0.5)
		var gy: float = float(island._ground_at(c.x, c.y))
		var gy_t: float = _ground_y(island, c.x, c.y)
		var mi: MeshInstance3D = p.mi
		var mat_txt := "?"
		if mi.mesh.get_surface_count() > 0:
			var m: Material = mi.get_active_material(0)
			if m is StandardMaterial3D:
				mat_txt = "#" + (m as StandardMaterial3D).albedo_color.to_html(false)
		var dx: float = maxf(maxf(lo.x - hg.x, hg.x - hi.x), 0.0)
		var dz: float = maxf(maxf(lo.z - hg.y, hg.y - hi.z), 0.0)
		var d_hg: float = Vector2(dx, dz).length()
		var sh := 1 if mi.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF else 0
		shadow_on += sh
		print("QA728 piece=%s centre=(%.2f,%.2f) size=(%.2f,%.2f,%.2f) bottom=%.2f gap_ground=%+.3f gap_terrain=%+.3f top_above=%+.3f shadow=%d mat=%s hourglass_dist=%.2f" % [p.name, c.x, c.y, hi.x - lo.x, hi.y - lo.y, hi.z - lo.z, lo.y, lo.y - gy, lo.y - gy_t, hi.y - gy, sh, mat_txt, d_hg])
	print("QA728 dress_end shadow_on=%d" % shadow_on)


func _walk_probe728(island, label: String, sx: float, sz: float, tx: float, tz: float, stop_radius: float, max_frames: int, pieces: Array) -> void:
	_force_play()
	explorer.third_person = true
	explorer.velocity = Vector3.ZERO
	var sy: float = _lane_floor(island, sx, sz)
	explorer.global_position = Vector3(sx, sy + 0.08, sz)
	_aim_at(Vector3(tx, _lane_floor(island, tx, tz) + 1.1, tz))
	await _seconds(0.35)
	_force_play()
	var start: Vector3 = explorer.global_position
	var frames := 0
	var reached := false
	var holes := 0
	var below := 0
	var min_clear := 99.0
	var max_drop := 0.0
	var prev_y := start.y
	var hit := {}
	for p: Dictionary in pieces:
		hit[p.name] = [0, 99.0, 99.0]
	_key(KEY_W, true)
	while frames < max_frames:
		await physics_frame
		frames += 1
		if not explorer.active:
			_force_play()
		var p3: Vector3 = explorer.global_position
		var gy: float = _lane_floor(island, p3.x, p3.z)
		if not is_finite(gy) or gy == INF:
			holes += 1
			gy = p3.y
		var clear := p3.y - gy
		min_clear = minf(min_clear, clear)
		if clear < -0.45:
			below += 1
		var drop := prev_y - p3.y
		if drop > max_drop:
			max_drop = drop
		for p: Dictionary in pieces:
			var lo: Vector3 = p.lo
			var hi: Vector3 = p.hi
			var ddx: float = maxf(maxf(lo.x - p3.x, p3.x - hi.x), 0.0)
			var ddz: float = maxf(maxf(lo.z - p3.z, p3.z - hi.z), 0.0)
			var hd: float = Vector2(ddx, ddz).length()
			var rec: Array = hit[p.name]
			if hd < float(rec[2]):
				rec[2] = hd
			if hd <= 0.0:
				rec[0] = int(rec[0]) + 1
				rec[1] = minf(float(rec[1]), p3.y - hi.y)
		if Vector2(p3.x, p3.z).distance_to(Vector2(tx, tz)) <= stop_radius:
			reached = true
			break
		prev_y = p3.y
	_key(KEY_W, false)
	await _seconds(0.2)
	_force_play()
	var endp: Vector3 = explorer.global_position
	var walked := Vector2(endp.x - start.x, endp.z - start.z).length()
	var remain := Vector2(endp.x - tx, endp.z - tz).length()
	var touched: Array[String] = []
	var worst_pen := 0.0
	var worst_pen_name := "none"
	var min_near := 99.0
	var min_near_name := "none"
	for p: Dictionary in pieces:
		var rec2: Array = hit[p.name]
		if int(rec2[0]) > 0:
			touched.append("%s(frames=%d,foot_minus_top=%+.3f,min_h=%.2f)" % [p.name, int(rec2[0]), float(rec2[1]), float(rec2[2])])
			if float(rec2[1]) < worst_pen:
				worst_pen = float(rec2[1])
				worst_pen_name = String(p.name)
		if float(rec2[2]) < min_near:
			min_near = float(rec2[2])
			min_near_name = String(p.name)
	print("QA728 walk label=%s frames=%d start=(%.2f,%.2f,%.2f) end=(%.2f,%.2f,%.2f) walked=%.2f remain=%.2f reached=%s min_clear=%.2f max_drop=%.2f holes=%d below=%d touched=[%s] nearest=%s@%.2f worst_penetration=%s@%+.3f" % [label, frames, start.x, start.y, start.z, endp.x, endp.y, endp.z, walked, remain, str(reached), min_clear, max_drop, holes, below, " ".join(touched), min_near_name, min_near, worst_pen_name, worst_pen])


func _walks728(island) -> void:
	var pieces := _pieces728(island)
	print("QA728 walks pieces=%d" % pieces.size())
	await _walk_probe728(island, "arrival_lane_to_bell", 0.0, 31.2, 0.0, 19.62, 0.62, 480, pieces)
	await _walk_probe728(island, "flag_line_to_apron", 0.2, 27.2, 6.9, 23.1, 0.3, 480, pieces)
	await _walk_probe728(island, "obs_approach_probe", 2.0, 25.5, 7.03, 22.79, 0.42, 480, pieces)
	await _walk_probe728(island, "wish_court_from_path", 0.0, 16.0, 0.0, 10.79, 0.59, 480, pieces)
	await _walk_probe728(island, "wish_court_diagonal", 0.6, 13.0, 5.4, 9.0, 0.3, 480, pieces)
	await _walk_probe728(island, "lane_to_first_flag", -1.5, 27.5, 1.7, 24.7, 0.25, 480, pieces)
	await _walk_probe728(island, "lane_north_to_obs", 10.0, 29.5, 10.0, 25.7, 0.3, 480, pieces)
	await _walk_probe728(island, "northwest_diag_to_obs", 6.0, 28.5, 9.0, 24.5, 0.3, 480, pieces)
	await _walk_probe728(island, "northeast_diag_to_obs", 13.8, 28.2, 11.0, 24.8, 0.3, 480, pieces)
	await _walk_probe728(island, "wish_court_from_east", 11.0, 9.0, 2.0, 9.0, 0.3, 480, pieces)
	var def: Dictionary = game.catalog.zones["hollow"]
	var stage := Vector2(0.0, 14.0)
	var specs: Array = []
	specs.append_array(def.get("stations", []))
	specs.append_array(def.get("puzzles", []))
	for spec: Dictionary in specs:
		var at := AdventureContent.vec(spec.get("at", [0, 0, 0]))
		var stop := Vector2(at.x, at.z)
		var dir := (stage - stop).normalized()
		var s0 := stop + dir * 6.0
		var best := 99.0
		var bn := "none"
		for p: Dictionary in pieces:
			var lo: Vector3 = p.lo
			var hi: Vector3 = p.hi
			for k in 25:
				var q := s0.lerp(stop, float(k) / 24.0)
				var ddx: float = maxf(maxf(lo.x - q.x, q.x - hi.x), 0.0)
				var ddz: float = maxf(maxf(lo.z - q.y, q.y - hi.z), 0.0)
				var hd: float = Vector2(ddx, ddz).length()
				if hd < best:
					best = hd
					bn = String(p.name)
		print("QA728 station_line %s nearest_piece=%s dist=%.2f" % [str(spec.get("id", "?")), bn, best])


func _draws728(island) -> void:
	var grp: Node = island.find_child(HOLLOW_DRESS, true, false)
	for view: Array in VIEWS:
		var vtag: String = str(view[0])
		var sx: float = float(view[1])
		var sz: float = float(view[2])
		var lx: float = float(view[3])
		var lz: float = float(view[5])
		var look_y: float = float(island._ground_at(lx, lz)) + float(view[4])
		game.island.hour.apply_hour("low-tide", false)
		await _place_shot(island, sx, sz, Vector3(lx, look_y, lz))
		await _mesh_stats(island, vtag + "-dress-on")
		if grp != null:
			grp.visible = false
		await _frames(6)
		await _mesh_stats(island, vtag + "-dress-off")
		if grp != null:
			grp.visible = true
		await _frames(4)


func _aim_probe728(island, tpos: Vector3, label: String) -> void:
	_force_play()
	_aim_shot_at(tpos)
	await _frames(12)
	explorer.camera.make_current()
	await _frames(15)
	_force_play()
	var cam: Camera3D = explorer.camera
	var aim: RayCast3D = explorer.aim
	var cpos: Vector3 = cam.global_position
	var hpos: Vector3 = explorer.global_position
	var target: Node = island.get("landmark_target")
	var hit_name := "none"
	var hit_is_target := false
	if aim.is_colliding():
		var hc0: Node = aim.get_collider() as Node
		hit_name = _chain(hc0)
		hit_is_target = hc0 == target or (target != null and (target.is_ancestor_of(hc0) or hc0.is_ancestor_of(target)))
	var cur_name := "none"
	var cur_is_target := false
	if explorer.current_target != null:
		cur_name = _chain(explorer.current_target as Node)
		cur_is_target = explorer.current_target == target
	var reach_name := "none"
	var rt: ZapTarget = explorer._zap_target_in_reach()
	if rt != null:
		reach_name = _chain(rt as Node)
	var assist_name := "none"
	var at: ZapTarget = explorer._assist_target()
	if at != null:
		assist_name = _chain(at as Node)
	var fwd: Vector3 = -cam.global_basis.z
	var cam_hit := _ray_hit(cpos, cpos + fwd * 30.0, 3)
	var cam_hit_name := "none"
	if not cam_hit.is_empty():
		cam_hit_name = _chain(cam_hit.collider as Node)
	var ray_to_t := _ray_hit(cpos, tpos, 3)
	var ray_to_t_name := "none"
	if not ray_to_t.is_empty():
		ray_to_t_name = _chain(ray_to_t.collider as Node)
	var head := hpos + Vector3(0, 1.45, 0)
	var dot_deg := rad_to_deg(acos(clampf(fwd.normalized().dot((tpos - cpos).normalized()), -1.0, 1.0)))
	if island.get("wonder_cooldown") != null:
		island.set("wonder_cooldown", 0.0)
	explorer.pending_zap = true
	await _frames(5)
	var fired: bool = float(island.get("wonder_cooldown")) > 0.0
	explorer.pending_zap = false
	var assist_after: ZapTarget = explorer._assist_target()
	var assist_after_name := "none"
	if assist_after != null:
		assist_after_name = _chain(assist_after as Node)
	var dbg_hit_name := "none"
	var dbg_hit_pos := Vector3.ZERO
	var dbg_cam_pos := Vector3.ZERO
	var cam_hit2 := _ray_hit(cpos, cpos + fwd * 30.0, 3)
	if not cam_hit2.is_empty():
		dbg_hit_pos = cam_hit2.position
		dbg_cam_pos = cpos
		var dir2: Vector3 = (dbg_hit_pos - head)
		var q2 := PhysicsRayQueryParameters3D.create(head, dbg_hit_pos + dir2.normalized() * 0.15)
		q2.collide_with_areas = false
		q2.collision_mask = 3
		var h2: Dictionary = (game.get_world_3d() as World3D).direct_space_state.intersect_ray(q2)
		if not h2.is_empty():
			dbg_hit_name = _chain(h2.collider as Node) + "@%.2f" % head.distance_to(h2.position)
	var q3 := PhysicsRayQueryParameters3D.create(head, tpos)
	q3.collide_with_areas = false
	q3.collision_mask = 3
	var h3: Dictionary = (game.get_world_3d() as World3D).direct_space_state.intersect_ray(q3)
	var dbg_head_to_t := "none"
	if not h3.is_empty():
		dbg_head_to_t = _chain(h3.collider as Node) + "@%.2f" % head.distance_to(h3.position)
	print("QA728 aimdbg label=%s cam_hit_pos=(%.2f,%.2f,%.2f) head=(%.2f,%.2f,%.2f) head_shot_hit=%s head_to_target_hit=%s aim_target_pos=(%.2f,%.2f,%.2f) cam_collider=%s" % [label, dbg_hit_pos.x, dbg_hit_pos.y, dbg_hit_pos.z, head.x, head.y, head.z, dbg_hit_name, dbg_head_to_t, aim.global_position.x - head.x, aim.global_position.y, aim.global_position.z, str(aim.is_colliding())])
	print("QA728 aim label=%s child=(%.2f,%.2f,%.2f) cam=(%.2f,%.2f,%.2f) cam_dist=%.2f cam_to_target_angle=%.1f aim_hit=%s aim_hit_is_target=%s current_target=%s cur_is_target=%s in_reach=%s assist=%s assist_after_press=%s wonder_fired_on_press=%s aim_blocked=%s cam_centre_hit=%s cam_to_target_hit=%s aim_len=%.2f aim_mask=%d" % [label, hpos.x, hpos.y, hpos.z, cpos.x, cpos.y, cpos.z, cpos.distance_to(hpos), dot_deg, hit_name, str(hit_is_target), cur_name, str(cur_is_target), reach_name, assist_name, assist_after_name, str(fired), str(explorer.aim_blocked), cam_hit_name, ray_to_t_name, absf(aim.target_position.z), aim.collision_mask])


func _aim728(island) -> void:
	var target: Node = island.get("landmark_target")
	var tpos := Vector3(10.0, 1.65, 24.08)
	if target is ZapTarget:
		tpos = (target as ZapTarget).global_position
	var box_txt := "?"
	if target != null:
		for ch in target.get_children():
			if ch is CollisionShape3D and (ch as CollisionShape3D).shape is BoxShape3D:
				var bs: BoxShape3D = (ch as CollisionShape3D).shape
				box_txt = "size=(%.2f,%.2f,%.2f) child_pos=(%.2f,%.2f,%.2f)" % [bs.size.x, bs.size.y, bs.size.z, (ch as Node3D).position.x, (ch as Node3D).position.y, (ch as Node3D).position.z]
	var tscale := Vector3.ZERO
	var shapes_txt := ""
	if target is Node3D:
		tscale = (target as Node3D).global_transform.basis.get_scale()
		for ch in target.get_children():
			if ch is CollisionShape3D:
				var cs: CollisionShape3D = ch
				if cs.shape is BoxShape3D:
					shapes_txt += "Box(%.2f,%.2f,%.2f)@(%.2f,%.2f,%.2f) " % [(cs.shape as BoxShape3D).size.x, (cs.shape as BoxShape3D).size.y, (cs.shape as BoxShape3D).size.z, cs.global_position.x, cs.global_position.y, cs.global_position.z]
				elif cs.shape is SphereShape3D:
					shapes_txt += "Sphere(%.2f)@(%.2f,%.2f,%.2f) " % [(cs.shape as SphereShape3D).radius, cs.global_position.x, cs.global_position.y, cs.global_position.z]
	print("QA728 aim_begin target_pos=(%.2f,%.2f,%.2f) target_chain=%s target_box=%s scale=(%.3f,%.3f,%.3f) shapes=[%s] target_layer=%d third_person=%s aim_mask=%d aim_areas=%s" % [tpos.x, tpos.y, tpos.z, _chain(target) if target != null else "none", box_txt, tscale.x, tscale.y, tscale.z, shapes_txt, (target as CollisionObject3D).collision_layer if target is CollisionObject3D else -1, str(explorer.third_person), explorer.aim.collision_mask, str(explorer.aim.collide_with_areas)])
	await _walk_segment(island, "aim:walk_in", 2.0, 25.5, 7.03, 22.79, 0.42, 480)
	var stand: Vector3 = explorer.global_position
	await _aim_probe728(island, tpos, "walked_stand")
	for ang_deg in [150.0, 170.0, 190.0, 210.0, 230.0]:
		var a := deg_to_rad(ang_deg)
		var px: float = 10.0 + cos(a) * 3.0
		var pz: float = 23.0 + sin(a) * 3.0
		explorer.velocity = Vector3.ZERO
		explorer.global_position = Vector3(px, _lane_floor(island, px, pz) + 0.08, pz)
		await _seconds(0.3)
		_force_play()
		await _aim_probe728(island, tpos, "arc%d" % int(ang_deg))
	# Walk up from the lane side (+z) instead: a second natural approach from the arrival corridor.
	explorer.velocity = Vector3.ZERO
	explorer.global_position = Vector3(10.0, _lane_floor(island, 10.0, 26.4) + 0.08, 26.4)
	await _seconds(0.3)
	_force_play()
	await _aim_probe728(island, tpos, "lane_north")
	explorer.third_person = false
	explorer.global_position = stand
	explorer.velocity = Vector3.ZERO
	await _seconds(0.3)
	_force_play()
	await _aim_probe728(island, tpos, "first_person_walked")
	explorer.third_person = true


func _under_terrain(node: Node) -> bool:
	var n := node.get_parent()
	while n != null:
		if String(n.name).contains("Walkable") or String(n.name).contains("hollow") or String(n.name).contains("Landscape") or String(n.name).contains("hollow.glb"):
			return true
		n = n.get_parent()
	return false


func _aabb_bounds(node: Node) -> Array:
	if not (node is MeshInstance3D) or (node as MeshInstance3D).mesh == null:
		return []
	var mi := node as MeshInstance3D
	var xf: Transform3D = mi.global_transform
	var box: AABB = mi.mesh.get_aabb()
	var lo := Vector3(1.0e9, 1.0e9, 1.0e9)
	var hi := Vector3(-1.0e9, -1.0e9, -1.0e9)
	for i in 8:
		var corner: Vector3 = xf * (box.position + Vector3(box.size.x if i & 1 else 0.0, box.size.y if i & 2 else 0.0, box.size.z if i & 4 else 0.0))
		lo = Vector3(minf(lo.x, corner.x), minf(lo.y, corner.y), minf(lo.z, corner.z))
		hi = Vector3(maxf(hi.x, corner.x), maxf(hi.y, corner.y), maxf(hi.z, corner.z))
	var c := (lo + hi) * 0.5
	return [Vector2(c.x, c.z), maxf(hi.x - lo.x, hi.z - lo.z) * 0.5, lo.y, c]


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
					print("FLOAT727 %s @(%.2f,%.2f) bottom=%.2f ground=%.2f gap=%.2f" % [str(sp[0]), p2.x, p2.y, bottom, gy, gap])
				if gap < -1.20:
					sink_count += 1
					print("SINK727 %s @(%.2f,%.2f) bottom=%.2f ground=%.2f gap=%.2f" % [str(sp[0]), p2.x, p2.y, bottom, gy, gap])
			rows.append("SOLID727 cat=%s %s @(%.2f,%.2f) y=%.2f gap=%.2f" % [cat, str(sp[0]), p2.x, p2.y, body.global_position.y, gap])
	rows.sort()
	for row in rows:
		print(row)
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
	for sp2: Array in bodies:
		var cat2 := str(sp2[3])
		if cat2 != "prop" and cat2 != "scatter":
			continue
		var p3: Vector2 = sp2[1]
		if p3.length() > 45.0:
			continue
		var best := 99.0
		for d: Vector2 in drawn:
			best = minf(best, d.distance_to(p3))
		if best > 2.5:
			orphan += 1
			print("ORPHAN727 %s @(%.1f,%.1f) nearest_mesh=%.1f" % [str(sp2[0]), p3.x, p3.y, best])
	var cats: Array[String] = []
	for k in cat_counts:
		cats.append("%s=%d" % [str(k), int(cat_counts[k])])
	print("QA727 solids tag=%s count=%d cats=%s prop_like_gap_checked=%d floating_gt_0.30=%d sink_lt_-1.20=%d worst_gap=%.2f at=%s lowest_gap=%.2f at=%s orphan_solids=%d" % [
		tag, bodies.size(), ",".join(cats), gap_checked, float_count, sink_count, worst, worst_at, lowest, lowest_at, orphan])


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
	# 1. Shared scatter, every ground family, up to 400 instances per family.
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
			var fam_lowest := 999.0
			var fam_miny := 999.0
			var fam_maxy := -999.0
			for i in mini(scount, 400):
				var sxf: Transform3D = (child as Node3D).global_transform * smm.get_instance_transform(i)
				var sbottom := _aabb_bottom(sxf, sbox)
				var sgy: float = _ground_y(island, sxf.origin.x, sxf.origin.z)
				var sgap := sbottom - sgy
				rows.append([sgap, "%s@(%.1f,%.1f)" % [cname, sxf.origin.x, sxf.origin.z], 1, sbottom])
				fam_lowest = minf(fam_lowest, sgap)
				fam_miny = minf(fam_miny, sbottom)
				fam_maxy = maxf(fam_maxy, sbottom)
			print("QA727 ground_family tag=%s name=%s checked=%d min_gap=%.2f bottom_y=[%.2f..%.2f]" % [tag, cname, mini(scount, 400), fam_lowest, fam_miny, fam_maxy])
	# 2. Authored Hollow pieces: observatory, WishingLights court, lanterns, bells, garland, book, constellations, cast, dress.
	var pieces: Array = []
	var lm: Node3D = island.get("landmark")
	if lm != null:
		pieces.append(["MoonObservatory", lm])
	var wish = island.get("wishing_lights")
	if wish != null and is_instance_valid(wish):
		for child2 in (wish as Node).get_children():
			if child2 is Node3D and child2.get_child_count() > 0:
				var nm2 := String(child2.name)
				if nm2.begins_with("@") or nm2 == "WishingCourt" or nm2 == "garland" or nm2 == "book" or nm2 == "constellations" or child2.find_children("*", "MeshInstance3D", true, false).size() > 0:
					pieces.append([nm2, child2])
			elif child2 is Node3D and (child2 as Node3D).get_child_count() == 0 and child2 is not CollisionObject3D:
				pass
		for ch3 in (wish as Node).get_children():
			if ch3 is Node3D and ch3.name == "court":
				pieces.append(["court", ch3])
	for piece: Array in pieces:
		var b: Array = _bounds_2d(piece[1])
		if b.is_empty():
			continue
		var c3: Vector3 = b[3]
		var gy2: float = _ground_y(island, c3.x, c3.z)
		var pc_gap := float(b[2]) - gy2
		rows.append([pc_gap, "%s@(%.1f,%.1f)" % [str(piece[0]), c3.x, c3.z], 1, float(b[2])])
		print("QA727 ground_piece tag=%s name=%s gap=%.2f" % [tag, str(piece[0]), pc_gap])
	# 3. The 727 dress pieces, one per source mesh (the batched nodes span the zone).
	var grp: Node = island.find_child(HOLLOW_DRESS, true, false)
	if grp != null:
		for child4 in grp.find_children("*", "MeshInstance3D", true, false):
			if child4.has_meta("batch_source_group") or String(child4.name).begins_with("Glow"):
				continue
			var db: Array = _aabb_bounds(child4)
			if db.is_empty():
				continue
			var dc: Vector3 = db[3]
			var dgap := float(db[2]) - _ground_y(island, dc.x, dc.z)
			rows.append([dgap, "dress:%s@(%.1f,%.1f)" % [String(child4.name), dc.x, dc.z], 1, float(db[2])])
			print("QA727 ground_piece tag=%s name=dress:%s gap=%.2f" % [tag, String(child4.name), dgap])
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
				print("FLOAT727_dress %s gap=%.2f" % [at, gap])
		if gap < -1.20:
			sink_count += 1
			if sink_count <= 12:
				print("SINK727_dress %s gap=%.2f" % [at, gap])
		var btm: float = float(row[3])
		if btm < min_bottom:
			min_bottom = btm
			min_bottom_at = at
	print("QA727 ground tag=%s checked=%d floating_gt_0.30=%d sink_lt_-1.20=%d worst_gap=%.2f at=%s lowest_gap=%.2f at=%s min_bottom_y=%.2f at=%s" % [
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
				print("QA727 overlap_pair tag=%s area=%.2f a=%s rect=%s b=%s rect=%s" % [
					tag, area, str(rects[i][0]), str(a), str(rects[j][0]), str(b)])
	print("QA727 overlap tag=%s colliders=%d overlaps=%d overlap_area=%.2f" % [tag, rects.size(), overlaps, area_sum])
	# Drawn core pieces: observatory, welcome/wish lanterns, the three bells, the dress pieces.
	var blocks: Array = []
	var lm: Node3D = island.get("landmark")
	if lm != null:
		var bb: Array = _bounds_2d(lm)
		if not bb.is_empty() and float(bb[1]) < 12.0:
			blocks.append(["observatory", bb[0], minf(float(bb[1]), 2.6)])
	var wish = island.get("wishing_lights")
	if wish != null and is_instance_valid(wish):
		for entry: Dictionary in (wish.get("lanterns") as Array):
			var st: Node3D = entry.get("stand")
			if st != null:
				var lb: Array = _bounds_2d(st)
				if not lb.is_empty():
					blocks.append(["lantern:" + str(st.get_index()), lb[0], float(lb[1])])
		for entry2: Dictionary in (wish.get("bells") as Array):
			var bn: Node3D = entry2.get("node")
			if bn != null:
				blocks.append(["bell:" + String(entry2.get("spec", {}).get("id", "?")).replace("hollow-bell-", ""), Vector2(bn.global_position.x, bn.global_position.z), 0.95])
		var book: Node3D = wish.get("book")
		if book != null:
			blocks.append(["book", Vector2(book.global_position.x, book.global_position.z), 0.6])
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
				print("QA727 overlap_dress tag=%s gap=%.2f %s@(%.1f,%.1f) r=%.2f / %s@(%.1f,%.1f) r=%.2f" % [
					tag, gap, str(a2[0]), (a2[1] as Vector2).x, (a2[1] as Vector2).y, float(a2[2]),
					str(b2[0]), (b2[1] as Vector2).x, (b2[1] as Vector2).y, float(b2[2])])
	print("QA727 overlap_dress tag=%s blocks=%d overlaps=%d min_gap=%.2f pair=%s" % [tag, blocks.size(), d_overlaps, d_worst, d_pair])
	# The 727 dress pieces against the drawn pieces and the scatter solids.
	var grp: Node = island.find_child(HOLLOW_DRESS, true, false)
	if grp != null:
		var others: Array = []
		for b0: Array in blocks:
			others.append(b0)
		for sp4: Array in _solid_points(island):
			if str(sp4[3]) == "scatter":
				var body4: Node3D = sp4[2]
				var rr := 0.45
				for ch in body4.get_children():
					var cs4 := ch as CollisionShape3D
					if cs4 != null and cs4.shape is SphereShape3D:
						rr = (cs4.shape as SphereShape3D).radius
					elif cs4 != null and cs4.shape is CylinderShape3D:
						rr = (cs4.shape as CylinderShape3D).radius
				others.append(["scatter:" + str(sp4[0]), sp4[1], rr])
		var dr_worst := 999.0
		var dr_pair := ""
		var dr_over := 0
		var dcount := 0
		for child in grp.find_children("*", "MeshInstance3D", true, false):
			if child.has_meta("batch_source_group") or String(child.name).begins_with("Glow"):
				continue
			var db2: Array = _aabb_bounds(child)
			if db2.is_empty():
				continue
			dcount += 1
			for o: Array in others:
				var gap2: float = (db2[0] as Vector2).distance_to(o[1]) - float(db2[1]) - float(o[2])
				if gap2 < dr_worst:
					dr_worst = gap2
					dr_pair = "%s@(%.1f,%.1f) / %s@(%.1f,%.1f)" % ["dress:" + String(child.name), (db2[0] as Vector2).x, (db2[0] as Vector2).y, str(o[0]), (o[1] as Vector2).x, (o[1] as Vector2).y]
				if gap2 < -0.05:
					dr_over += 1
					print("QA727 overlap_dress2_pair gap=%.2f dress:%s@(%.1f,%.1f) vs %s@(%.1f,%.1f)" % [gap2, String(child.name), (db2[0] as Vector2).x, (db2[0] as Vector2).y, str(o[0]), (o[1] as Vector2).x, (o[1] as Vector2).y])
		print("QA727 overlap_dress2 tag=%s dress_pieces=%d against=%d overlaps=%d min_gap=%.2f pair=%s" % [tag, dcount, others.size(), dr_over, dr_worst, dr_pair])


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
	print("QA727 stats tag=%s view=%s hour=low-tide nodes=%d surfaces=%d instances=%d tris=%d materials=%d material_keys=%d frame_draws=%.1f frame_prims=%.1f" % [
		tag, vtag, nodes, surfaces, instances, tris, active.size(), keys.size(), frame_draws, frame_prims])
	return {"nodes": nodes, "surfaces": surfaces, "instances": instances, "tris": tris,
		"materials": active.size(), "keys": keys.size(), "frame_draws": frame_draws, "frame_prims": frame_prims}


func _lane_floor(island, x: float, z: float) -> float:
	return _ground_y(island, x, z)


func _walk_segment(island, label: String, sx: float, sz: float, tx: float, tz: float, stop_radius: float, max_frames: int) -> Vector3:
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
	print("QA727 walk tag=%s seg=%s frames=%d start=(%.2f,%.2f,%.2f) end=(%.2f,%.2f,%.2f) walked=%.2f remain=%.2f reached=%s end_clear=%.2f min_clear=%.2f max_clear=%.2f max_drop=%.2f holes=%d below=%d max_stall_far=%d floor=%s" % [
		tag, label, frames, start.x, start.y, start.z, endp.x, endp.y, endp.z, walked, remain_end, str(reached),
		endp.y - end_gy, min_clear, max_clear, max_drop, holes, below, max_stall_far, str(explorer.is_on_floor())])
	_check(holes == 0 and below == 0 and max_drop < 0.45,
		"727 walk %s has no hole and no fall-through (holes %d, below %d, max drop %.2f)" % [label, holes, below, max_drop])
	_check(reached and max_stall_far < 45,
		"727 walk %s reaches its target with no snag (reached %s, remain %.2f m, max stall far %d frames)" % [label, str(reached), remain_end, max_stall_far])
	if label.begins_with("stop:") or label.begins_with("obs:") or label.begins_with("wish:"):
		_check(absf(endp.y - end_gy) <= 0.60, "727 walk %s ends on the floor (clearance %.2f)" % [label, endp.y - end_gy])
	return endp


func _walk_all(island) -> void:
	var def: Dictionary = island.definition
	await _walk_segment(island, "arrival_to_bell", 0.0, 31.2, 0.0, 19.0, 0.8, 480)
	# The observatory approach: from the corridor to a point 3.0 m from its centre (base radius 2.57 m).
	var obs_end := await _walk_segment(island, "obs:approach", 2.0, 25.5, 7.4, 22.6, 0.6, 480)
	var od := Vector2(obs_end.x - OBS_XZ.x, obs_end.z - OBS_XZ.y).length()
	print("QA727 obs_reach tag=%s end=(%.2f,%.2f) gap_to_center=%.2f" % [tag, obs_end.x, obs_end.z, od])
	_check(od <= 3.6, "727 the moon observatory can be walked up to (end %.2f m from its centre, base radius 2.57 m)" % od)
	# Aim ray from the walk point with the third-person camera eye behind the
	# child, 3.6 m further back along the approach line (the zap comes from the
	# camera, and the moon target box is 6.2 m across so a ray from closer in
	# would start inside the box).
	# (a) the child's own stand point: inside the 6.2 m target box, hit_from_inside.
	# (b) the third-person camera eye behind the child, the real zap ray.
	var back := Vector2(obs_end.x - OBS_XZ.x, obs_end.z - OBS_XZ.y).normalized()
	var eye_p := Vector2(obs_end.x, obs_end.z) + back * 3.6
	var eye := Vector3(eye_p.x, float(_ground_y(island, eye_p.x, eye_p.y)) + 1.45, eye_p.y)
	var eye_in := Vector3(obs_end.x, float(_ground_y(island, obs_end.x, obs_end.z)) + 1.45, obs_end.z)
	var target: Node = island.get("landmark_target")
	var hit_in := "none"
	var hit_cam := "none"
	var in_ok := false
	var cam_ok := false
	if target is ZapTarget:
		var tpos2: Vector3 = (target as ZapTarget).global_position
		var q1 := PhysicsRayQueryParameters3D.create(eye_in, tpos2)
		q1.collide_with_areas = true
		q1.collision_mask = 1 | 2
		q1.hit_from_inside = true
		var r1: Dictionary = (game.get_world_3d() as World3D).direct_space_state.intersect_ray(q1)
		if not r1.is_empty():
			var h1: Node = r1.collider as Node
			hit_in = _chain(h1)
			in_ok = h1 == target or target.is_ancestor_of(h1) or h1.is_ancestor_of(target)
		var r2 := _ray_hit(eye, tpos2, 1 | 2)
		if not r2.is_empty():
			var h2: Node = r2.collider as Node
			hit_cam = _chain(h2)
			cam_ok = h2 == target or target.is_ancestor_of(h2) or h2.is_ancestor_of(target)
	print("QA727 obs_aim_walk tag=%s stand_eye=(%.2f,%.2f,%.2f) stand_hit=%s stand_ok=%s cam_eye=(%.2f,%.2f,%.2f) cam_hit=%s cam_ok=%s" % [tag, eye_in.x, eye_in.y, eye_in.z, hit_in, str(in_ok), eye.x, eye.y, eye.z, hit_cam, str(cam_ok)])
	_check(in_ok or cam_ok, "727 the moon observatory aim target answers a ray from the walked approach (stand hit %s; camera hit %s)" % [hit_in, hit_cam])
	# The wish court: from the path to the wish lantern.
	await _walk_segment(island, "wish:court", 0.0, 16.0, 0.0, 10.2, 0.8, 480)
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
