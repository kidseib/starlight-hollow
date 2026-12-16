extends "res://tools/qa/qa_base.gd"

## Piece 364: Peaks look pass checks. New crown and star-crystal family present
## and well formed, old pale cube kerb gone, nothing added that collides, lights,
## zaps, scripts or casts a shadow, the spire landmark untouched, crystals clear
## of beats and colliders, the crown peaks in frame from the arrival stand, and
## the child can still walk forward from the arrival stand.
##
##   qa.ps1 -Out build/qa/364-peaks-check -Scenario tools/qa/qa_364_peaks_check.gd

const NEW_NODES := ["PeaksSummitCrown", "PeaksStarCrystals"]
const SPOTS := [
	[-4.2, 31.2, 1.10], [4.4, 31.0, 1.15], [-4.0, 28.2, 0.95], [5.0, 26.6, 0.90],
	[-12.8, 29.0, 1.00], [12.0, 27.0, 0.95], [-4.6, 22.6, 0.85], [3.2, 22.5, 0.80],
	[-8.8, 20.6, 0.95], [10.8, 19.4, 1.00], [-12.6, 5.6, 0.95], [12.8, 0.4, 0.90],
	[-18.5, -1.5, 1.00], [17.5, -3.0, 0.95], [-8.6, -13.2, 0.90], [7.6, -19.5, 0.90],
]
# Extra named beats from the zone's runtime data (pads, lantern, character beat,
# hourglass) plus the pattern board and spawn, so a crystal cannot sit on them.
const EXTRA_BEATS := [
	["pad-sun", -7.0, 24.0], ["pad-leaf", 0.0, 21.0], ["pad-star", 7.0, 24.0],
	["pattern-board", 0.0, 18.0], ["lantern", -6.0, 27.0],
	["character-beat", -13.2, 23.6], ["hourglass", 5.8, 23.5], ["spawn", 0.0, 32.0],
]
const CROWN_SCALE := 0.90
# Measured GLB bounds at scale 1.0: x -11.616..11.404, y -0.070..11.883,
# z -5.383..3.173 (23.02 m wide, 11.953 m tall).
const CROWN_TOP := 11.883
const CROWN_RIGHT_PEAK := Vector3(5.58, 11.883, -0.27)
const CROWN_LEFT_PEAK := Vector3(-5.445, 11.883, -0.09)
const CRYSTAL_HEIGHT := 1.77
const CRYSTAL_WIDTH := 1.38
const WONDER := ["landmark-peaks", "This spire remembers every pattern the mountain ever made."]


func _count_colliders(root: Node) -> int:
	var total := 0
	var stack: Array = [root]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		if cur is CollisionShape3D or cur is Area3D:
			total += 1
		for child in cur.get_children():
			stack.append(child)
	return total


func _scenario() -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	root.size = Vector2i(1152, 648)
	await _skip_cinematic()
	await _wait_control()
	for i in 2400:
		if not is_instance_valid(game.hud) or game.hud.get_node_or_null("FirstViewWarmupVeil") == null:
			break
		await _frames(1)
	await _seconds(0.6)
	_ensure_playing()
	if is_instance_valid(game.hud):
		game.hud.visible = false
	if not await _go("peaks"):
		_check(false, "the probe reaches Peaks")
		return
	var hour = game.catalog.zones["peaks"].get("hour_start", "")
	if hour != "":
		game.progress.story["hour"] = hour
	await _seconds(1.2)
	var island: Node3D = game.island
	var definition: Dictionary = island.definition

	# 1. New nodes and their shape.
	for nm: String in NEW_NODES:
		_check(island.find_child(nm, true, false) != null, "%s exists" % nm)
	var crown := island.find_child("PeaksSummitCrown", true, false) as Node3D
	var crystals := island.find_child("PeaksStarCrystals", true, false) as MultiMeshInstance3D
	_check(crystals != null and crystals.multimesh != null and crystals.multimesh.instance_count == SPOTS.size(),
		"PeaksStarCrystals has %d instances (got %s)" % [SPOTS.size(), "missing" if crystals == null or crystals.multimesh == null else str(crystals.multimesh.instance_count)])
	_check(crystals != null and crystals.multimesh != null and crystals.multimesh.mesh != null and crystals.multimesh.mesh.get_surface_count() == 1,
		"PeaksStarCrystals uses one-surface mesh")
	_check(crystals != null and crystals.multimesh != null and not crystals.multimesh.use_colors,
		"PeaksStarCrystals takes its colours from vertex colours")

	# 2. Crown model and placement.
	var crown_bb := AABB()
	if crown != null:
		var meshes: Array = []
		if crown is MeshInstance3D:
			meshes.append(crown)
		meshes.append_array(crown.find_children("*", "MeshInstance3D", true, false))
		_check(meshes.size() == 1, "PeaksSummitCrown is one vertex-colour mesh (%d mesh nodes)" % meshes.size())
		if meshes.size() >= 1:
			var mi := meshes[0] as MeshInstance3D
			_check(mi.mesh != null and mi.mesh.get_surface_count() == 1, "PeaksSummitCrown has one surface")
			if mi.mesh != null and mi.mesh.get_surface_count() == 1:
				var cols = mi.mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR]
				_check(cols != null and cols.size() > 0, "PeaksSummitCrown carries vertex colours")
			_check(mi.material_override != null, "PeaksSummitCrown uses the runtime vertex-colour material")
			crown_bb = mi.global_transform * mi.mesh.get_aabb()
		var ground14: float = (island.landmark as Node3D).global_position.y
		_check(Vector2(crown.global_position.x, crown.global_position.z).distance_to(Vector2(0.0, 14.0)) < 0.01 and absf(crown.global_position.y - ground14) < 0.01,
			"PeaksSummitCrown sits on the ground at (0, 14) (y %.4f, ground %.4f)" % [crown.global_position.y, ground14])
		_check(absf(crown.scale.x - CROWN_SCALE) < 0.001 and absf(crown.scale.y - CROWN_SCALE) < 0.001 and absf(crown.scale.z - CROWN_SCALE) < 0.001,
			"PeaksSummitCrown is scaled %.2f" % CROWN_SCALE)
		_check(crown_bb.size.x > 20.0 and crown_bb.size.y > 10.5,
			"PeaksSummitCrown measures about %.2f m wide and %.2f m tall" % [crown_bb.size.x, crown_bb.size.y])
		var foot := crown.global_position.y - ground14
		_check(absf(foot) <= 0.02, "PeaksSummitCrown origin sits at the spire ground (%.4f m)" % foot)
	if crystals != null and crystals.multimesh != null and crystals.multimesh.mesh != null:
		var cmesh := crystals.multimesh.mesh
		if cmesh.get_surface_count() == 1:
			var ccols = cmesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR]
			_check(ccols != null and ccols.size() > 0, "peaks-star-crystal.glb carries vertex colours")
		var cbb := cmesh.get_aabb()
		_check(cbb.size.y > CRYSTAL_HEIGHT - 0.08 and cbb.size.y < CRYSTAL_HEIGHT + 0.08 and cbb.size.x > CRYSTAL_WIDTH - 0.08 and cbb.size.x < CRYSTAL_WIDTH + 0.08,
			"star crystal cluster measures %.2f m wide and %.2f m tall" % [cbb.size.x, cbb.size.y])
		var placed := 0
		for i in mini(crystals.multimesh.instance_count, SPOTS.size()):
			var xf := crystals.multimesh.get_instance_transform(i)
			var spot: Array = SPOTS[i]
			if Vector2(xf.origin.x - float(spot[0]), xf.origin.z - float(spot[1])).length() < 0.01 and absf(xf.basis.get_scale().x - float(spot[2])) < 0.01:
				placed += 1
		_check(placed == SPOTS.size(), "all %d star crystals stand at their fixed spots (%d matched)" % [SPOTS.size(), placed])

	# 3. The duplicated pale cube kerb is gone.
	_check(island.find_child("PeaksDressKerb", true, false) == null, "the pale cube kerb node is gone")
	var pd: Node = island.get("peaks_dress")
	if pd != null:
		var kerbs := 0
		for child in pd.get_children():
			if String(child.name).to_lower().contains("kerb"):
				kerbs += 1
		_check(pd.get_child_count() == 6 and kerbs == 0,
			"PeaksDress keeps its 6 remaining families and no kerb (%d children, %d kerb)" % [pd.get_child_count(), kerbs])

	# 4. Nothing new collides, lights, zaps, scripts or casts a shadow.
	for nm: String in NEW_NODES:
		var node: Node = island.find_child(nm, true, false)
		if node == null:
			continue
		var bodies: int = _count_colliders(node)
		var zaps: int = node.find_children("*", "ZapTarget", true, false).size()
		var lights: int = node.find_children("*", "Light3D", true, false).size()
		var scripts: int = 0
		if node.get_script() != null:
			scripts += 1
		for sn in node.find_children("*", "", true, false):
			if sn.get_script() != null:
				scripts += 1
		_check(bodies == 0, "%s adds no collider" % nm)
		_check(zaps == 0, "%s adds no ZapTarget" % nm)
		_check(lights == 0, "%s adds no light" % nm)
		_check(scripts == 0, "%s adds no script" % nm)
	var shadow_nodes: Array = []
	for nm: String in NEW_NODES:
		var holder: Node = island.find_child(nm, true, false)
		if holder == null:
			continue
		if holder is GeometryInstance3D:
			shadow_nodes.append(holder)
		shadow_nodes.append_array(holder.find_children("*", "GeometryInstance3D", true, false))
	var no_shadow := true
	for g in shadow_nodes:
		var gi := g as GeometryInstance3D
		if gi != null and gi.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
			no_shadow = false
	_check(shadow_nodes.size() == 2 and no_shadow, "both new geometry nodes cast no shadow (%d checked)" % shadow_nodes.size())

	# 5. The spire landmark is untouched.
	var lm: Node3D = island.landmark
	_check(lm != null and Vector2(lm.global_position.x, lm.global_position.z).distance_to(Vector2(0.0, 14.0)) < 0.01,
		"the spire landmark stays at (0, 14)")
	var spire := lm.find_child("PeaksSpire", true, false) as Node3D
	var spire_meshes := spire.find_children("*", "MeshInstance3D", true, false).size() if spire != null else 0
	_check(spire != null and spire_meshes == 12, "the authored PeaksSpire keeps its 12 meshes (%d)" % spire_meshes)
	_check(lm.find_child("SpireVane", true, false) != null, "the spire keeps its SpireVane wind part")
	var owned := true
	for body_name in ["SpireHead", "SpirePlinth", "SpireShaft"]:
		var body := lm.get_node_or_null(body_name) as StaticBody3D
		owned = owned and body != null and body.get_parent() == lm
	_check(owned, "the three spire collision bodies stay owned by the landmark")
	_check(island.landmark_target is ZapTarget and island.wonder_line == WONDER,
		"the spire keeps its ray target and spoken wonder")
	_check(definition.stations.size() == 5 and definition.puzzles.size() == 2 and definition.secrets.size() == 3 and definition.friends.size() == 3 and definition.portals.size() == 1,
		"the zone keeps 5 stations, 2 puzzles, 3 finds, 3 friends and 1 portal")
	var find_node: Node3D = null
	var finds: Array = island.get("finds")
	if finds != null and not finds.is_empty():
		find_node = finds[0] as Node3D
	_check(find_node != null and Vector2(find_node.global_position.x, find_node.global_position.z).distance_to(Vector2(-14.0, -14.0)) < 0.05,
		"the tin bell cairn find stays at (-14, -14) (%s)" % ("missing" if find_node == null else "%.3f, %.3f" % [find_node.global_position.x, find_node.global_position.z]))
	var colliders := _count_colliders(island)
	_check(colliders == 93, "the island keeps its 93 existing colliders (%d)" % colliders)

	# 6. Star crystals: off the worn way, clear of beats, clear of colliders.
	var space := explorer.get_world_3d().direct_space_state
	var sphere := SphereShape3D.new()
	sphere.radius = 0.35
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = sphere
	q.collision_mask = 1
	q.exclude = [explorer.get_rid()]
	var off_way := true
	for spot: Array in SPOTS:
		var sx: float = float(spot[0])
		var sz: float = float(spot[1])
		if sz > 8.0 and sz < 35.0 and absf(sx) < 3.0:
			off_way = false
	_check(off_way, "every star crystal stands clear of the worn way (|x| >= 3.0 m)")
	var targets: Array = []
	for spec: Dictionary in definition.stations:
		targets.append(["station:" + str(spec.id), AdventureContent.vec(spec.at)])
	for spec: Dictionary in definition.puzzles:
		targets.append(["puzzle:" + str(spec.id), AdventureContent.vec(spec.at)])
	for spec: Dictionary in definition.friends:
		targets.append(["friend:" + str(spec.id), AdventureContent.vec(spec.at)])
	for spec: Dictionary in definition.secrets:
		targets.append(["find:" + str(spec.id), AdventureContent.vec(spec.at)])
	for spec: Dictionary in definition.portals:
		targets.append(["portal", AdventureContent.vec(spec.at)])
	for item: Array in EXTRA_BEATS:
		targets.append(item)
	var near_best := 999.0
	var near_label := ""
	for spot: Array in SPOTS:
		var sx: float = float(spot[0])
		var sz: float = float(spot[1])
		for t: Array in targets:
			var tx := 0.0
			var tz := 0.0
			if t[1] is Vector3:
				tx = (t[1] as Vector3).x
				tz = (t[1] as Vector3).z
			else:
				tx = float(t[1])
				tz = float(t[2])
			var d := Vector2(tx - sx, tz - sz).length()
			if d < near_best:
				near_best = d
				near_label = str(t[0])
	_check(near_best >= 2.0, "nearest star crystal to any beat, find, pad or spawn is %.2f m (%s, needs 2.0)" % [near_best, near_label])
	var hits := 0
	var probes := 0
	for spot: Array in SPOTS:
		var sx: float = float(spot[0])
		var sz: float = float(spot[1])
		var gy := float(island._dress_ground(sx, sz))
		for h in [0.4, 1.0]:
			q.transform = Transform3D(Basis(), Vector3(sx, gy + h, sz))
			probes += 1
			var found := space.intersect_shape(q, 4)
			for hit in found:
				var col: Node = hit["collider"]
				var nm := str(col.name)
				print("AUD364_CRYSTALHIT spot=(%.1f,%.1f) h=%.1f %s" % [sx, sz, h, nm])
				if nm.contains("Walkable") or nm.contains("Ground") or nm.contains("terrain"):
					continue
				hits += 1
	_check(hits == 0, "no star crystal overlaps a collider (hits %d, %d probes)" % [hits, probes])

	# 7. The crown peaks are in the arrival chase-camera frame.
	explorer.third_person = true
	var stand_ground := float(island._ground_at(0.0, 30.0))
	explorer.set_active(true)
	explorer.global_position = Vector3(0.0, stand_ground + 0.12, 30.0)
	explorer.velocity = Vector3.ZERO
	_aim_at(Vector3(0.0, float(island._ground_at(0.0, 14.0)) + 3.6, 14.0))
	await _seconds(0.8)
	await _frames(12)
	var cam: Camera3D = explorer.camera
	var view := cam.get_viewport().get_visible_rect().size
	var base: float = (island.landmark as Node3D).global_position.y
	var right_top := Vector3(CROWN_RIGHT_PEAK.x * CROWN_SCALE, base + CROWN_TOP * CROWN_SCALE, 14.0 + CROWN_RIGHT_PEAK.z * CROWN_SCALE)
	var left_top := Vector3(CROWN_LEFT_PEAK.x * CROWN_SCALE, base + CROWN_TOP * CROWN_SCALE, 14.0 + CROWN_LEFT_PEAK.z * CROWN_SCALE)
	var right_at := cam.unproject_position(right_top)
	var left_at := cam.unproject_position(left_top)
	print("AUD364_CHECK cam=%s view=%s right_top=(%.1f, %.1f) left_top=(%.1f, %.1f) crown_bb=%s" % [
		str(cam.global_position.round()), str(view.round()), right_at.x, right_at.y, left_at.x, left_at.y, str(crown_bb.size.snapped(Vector3.ONE * 0.01)),
	])
	_check(cam.is_position_in_frustum(right_top) and cam.is_position_in_frustum(left_top), "both crown peaks are inside the arrival camera frustum")
	_check(right_at.x > 8.0 and right_at.x < view.x - 8.0 and right_at.y > 4.0 and right_at.y < view.y - 8.0,
		"the right crown peak top is inside the arrival frame with margin (x %.1f, y %.1f of %dx%d)" % [right_at.x, right_at.y, int(view.x), int(view.y)])
	_check(left_at.x > 8.0 and left_at.x < view.x - 8.0 and left_at.y > 4.0 and left_at.y < view.y - 8.0,
		"the left crown peak top is inside the arrival frame with margin (x %.1f, y %.1f of %dx%d)" % [left_at.x, left_at.y, int(view.x), int(view.y)])

	# 8. Real input still walks forward from the arrival stand.
	explorer.global_position = Vector3(0.0, stand_ground + 0.12, 30.0)
	explorer.velocity = Vector3.ZERO
	_aim_at(Vector3(0.0, float(island._ground_at(0.0, 14.0)) + 3.6, 14.0))
	await _seconds(0.4)
	_ensure_playing()
	_key(KEY_W, true)
	var start_z := explorer.global_position.z
	for i in 240:
		await physics_frame
		if explorer.global_position.z < 25.0:
			break
	_key(KEY_W, false)
	var walked := start_z - explorer.global_position.z
	_check(explorer.global_position.z < 26.5, "holding forward walks the child toward the gate (z %.2f -> %.2f, %.1f m)" % [start_z, explorer.global_position.z, walked])
	print("AUD364_CHECK_DONE crystals=%d nearest=%.2f(%s) probes=%d" % [SPOTS.size(), near_best, near_label, probes])
	_complete()
