extends "res://tools/qa/qa_base.gd"

## Piece 366: Falls look pass checks. New twin cascade landmark and spray-plume
## family present and well formed, old pale cube kerb gone, nothing added that
## collides, lights, zaps, scripts or casts a shadow, the counting wheel
## landmark untouched, the corridor under the bridge and the trail clear, plumes
## clear of beats, off the worn way, clear of colliders, the cascade top in the
## arrival frame, and real input still walks forward from the arrival stand.
##
##   qa.ps1 -Out build/qa/366-falls-check -Scenario tools/qa/qa_366_falls_check.gd

const NEW_NODES := ["FallsTwinCascade", "FallsSprayPlumes"]
const SPOTS := [
	[-12.8, 19.4, 1.00], [12.4, 10.2, 0.95], [-11.8, 8.6, 0.95], [11.6, 6.4, 0.90],
	[-15.6, 21.6, 0.95], [18.8, 12.8, 1.00], [5.8, 17.4, 0.90], [-6.8, 22.4, 0.95],
			[10.4, 31.6, 0.90], [-8.2, 31.2, 0.95], [-16.2, 29.4, 0.95], [14.8, 33.0, 0.90],
	[-13.2, 2.6, 1.00], [5.2, -17.8, 0.90], [-13.8, -15.6, 0.95], [27.6, 8.2, 0.95],
]
const CASCADE_SCALE := 0.92
# Measured GLB bounds at scale 1.0: x -11.347..11.297, y -0.350..11.625,
# z -3.647..3.150 (22.644 m wide, 11.975 m tall, 6.797 m deep).
const CASCADE_TOP := 11.625
const CASCADE_WIDTH := 22.644
const CASCADE_CENTRE_Z := 11.6
const PLUME_WIDTH := 1.694
const PLUME_HEIGHT := 1.565
const WONDER := ["landmark-falls", "This wheel once counted every drop of the falls. Listen to it turn."]
const EXTRA_BEATS := [
	["pad-shelf-south", 7.0, 24.0], ["pad-shelf-north", 7.0, 20.2], ["pad-trail", 9.2, 28.4],
	["shelf", 4.2, 24.0], ["wind-foot", 11.0, 24.0], ["perch", 14.0, 24.0],
	["wheel", 0.0, 14.0], ["lantern", 6.0, 27.0], ["spawn", 0.0, 32.0],
	["wind-shell-find", 24.0, 36.2], ["puff-log", -27.0, 3.0],
]
# Trail segments from the spawn to the wheel, and from the wheel to every
# station, puzzle, friend, secret and portal (IslandPaths routes).
const TRAILS := [
	[0.0, 32.0, 0.0, 14.0],
	[0.0, 14.0, -17.0, 17.0], [0.0, 14.0, 16.0, 15.0], [0.0, 14.0, -2.0, -8.0],
	[0.0, 14.0, 22.0, -20.0], [0.0, 14.0, -22.0, -22.0],
	[0.0, 32.0, 0.0, 46.0],
]
const TRAIL_CLEAR := 1.4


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


func _seg_dist(px: float, pz: float, ax: float, az: float, bx: float, bz: float) -> float:
	var dx := bx - ax
	var dz := bz - az
	var len2 := dx * dx + dz * dz
	if len2 < 0.0001:
		return Vector2(px - ax, pz - az).length()
	var t := clampf(((px - ax) * dx + (pz - az) * dz) / len2, 0.0, 1.0)
	return Vector2(px - (ax + dx * t), pz - (az + dz * t)).length()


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
	if not await _go("falls"):
		_check(false, "the probe reaches Falls")
		return
	var hour = game.catalog.zones["falls"].get("hour_start", "")
	if hour != "":
		game.progress.story["hour"] = hour
	await _seconds(1.2)
	var island: Node3D = game.island
	var definition: Dictionary = island.definition

	# 1. New nodes and their shape.
	for nm: String in NEW_NODES:
		_check(island.find_child(nm, true, false) != null, "%s exists" % nm)
	var cascade := island.find_child("FallsTwinCascade", true, false) as Node3D
	var plumes := island.find_child("FallsSprayPlumes", true, false) as MultiMeshInstance3D
	_check(plumes != null and plumes.multimesh != null and plumes.multimesh.instance_count == SPOTS.size(),
		"FallsSprayPlumes has %d instances (got %s)" % [SPOTS.size(), "missing" if plumes == null or plumes.multimesh == null else str(plumes.multimesh.instance_count)])
	_check(plumes != null and plumes.multimesh != null and plumes.multimesh.mesh != null and plumes.multimesh.mesh.get_surface_count() == 1,
		"FallsSprayPlumes uses one-surface mesh")
	_check(plumes != null and plumes.multimesh != null and not plumes.multimesh.use_colors,
		"FallsSprayPlumes takes its colours from vertex colours")

	# 2. Cascade model and placement.
	var cascade_bb := AABB()
	if cascade != null:
		var meshes: Array = []
		if cascade is MeshInstance3D:
			meshes.append(cascade)
		meshes.append_array(cascade.find_children("*", "MeshInstance3D", true, false))
		_check(meshes.size() == 1, "FallsTwinCascade is one vertex-colour mesh (%d mesh nodes)" % meshes.size())
		if meshes.size() >= 1:
			var mi := meshes[0] as MeshInstance3D
			_check(mi.mesh != null and mi.mesh.get_surface_count() == 1, "FallsTwinCascade has one surface")
			if mi.mesh != null and mi.mesh.get_surface_count() == 1:
				var cols = mi.mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR]
				_check(cols != null and cols.size() > 0, "FallsTwinCascade carries vertex colours")
			_check(mi.material_override != null, "FallsTwinCascade uses the runtime vertex-colour material")
			cascade_bb = mi.global_transform * mi.mesh.get_aabb()
		var ground_at := float(island._ground_at(0.0, CASCADE_CENTRE_Z))
		_check(Vector2(cascade.global_position.x, cascade.global_position.z).distance_to(Vector2(0.0, CASCADE_CENTRE_Z)) < 0.01 and absf(cascade.global_position.y - ground_at) < 0.01,
			"FallsTwinCascade sits on the ground at (0, %.1f) (y %.4f, ground %.4f)" % [CASCADE_CENTRE_Z, cascade.global_position.y, ground_at])
		_check(absf(cascade.scale.x - CASCADE_SCALE) < 0.001 and absf(cascade.scale.y - CASCADE_SCALE) < 0.001 and absf(cascade.scale.z - CASCADE_SCALE) < 0.001,
			"FallsTwinCascade is scaled %.2f" % CASCADE_SCALE)
		_check(cascade_bb.size.x > 20.0 and cascade_bb.size.y > 10.5,
			"FallsTwinCascade measures about %.2f m wide and %.2f m tall" % [cascade_bb.size.x, cascade_bb.size.y])
		var foot := cascade.global_position.y - ground_at
		_check(absf(foot) <= 0.02, "FallsTwinCascade origin sits at its ground (%.4f m)" % foot)
	if plumes != null and plumes.multimesh != null and plumes.multimesh.mesh != null:
		var pmesh := plumes.multimesh.mesh
		if pmesh.get_surface_count() == 1:
			var pcols = pmesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR]
			_check(pcols != null and pcols.size() > 0, "falls-spray-plume.glb carries vertex colours")
		var pbb := pmesh.get_aabb()
		_check(pbb.size.y > PLUME_HEIGHT - 0.08 and pbb.size.y < PLUME_HEIGHT + 0.08 and pbb.size.x > PLUME_WIDTH - 0.08 and pbb.size.x < PLUME_WIDTH + 0.08,
			"spray plume measures %.2f m wide and %.2f m tall" % [pbb.size.x, pbb.size.y])
		var placed := 0
		for i in mini(plumes.multimesh.instance_count, SPOTS.size()):
			var xf := plumes.multimesh.get_instance_transform(i)
			var spot: Array = SPOTS[i]
			if Vector2(xf.origin.x - float(spot[0]), xf.origin.z - float(spot[1])).length() < 0.01 and absf(xf.basis.get_scale().x - float(spot[2])) < 0.01:
				placed += 1
		_check(placed == SPOTS.size(), "all %d spray plumes stand at their fixed spots (%d matched)" % [SPOTS.size(), placed])

	# 3. The duplicated pale cube kerb is gone; the rest of the dress is intact.
	_check(island.find_child("FallsDressKerb", true, false) == null, "the pale cube kerb node is gone")
	var fd: Node = island.get("falls_dress")
	if fd != null:
		var kerbs := 0
		var batches := 0
		var pieces := 0
		for child in fd.get_children():
			if String(child.name).to_lower().contains("kerb"):
				kerbs += 1
			var batch := child as MultiMeshInstance3D
			if batch != null and batch.multimesh != null:
				batches += 1
				pieces += batch.multimesh.instance_count
		_check(batches == 8 and pieces == 514 and kerbs == 0,
			"FallsDress keeps its 8 remaining families (514 pieces) and no kerb (%d batches, %d pieces, %d kerb)" % [batches, pieces, kerbs])
		_check(fd.get_child_count() == 10, "FallsDress keeps its apron body and mill pool (%d children)" % fd.get_child_count())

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

	# 5. The wheel landmark is untouched.
	var lm: Node3D = island.landmark
	_check(lm != null and Vector2(lm.global_position.x, lm.global_position.z).distance_to(Vector2(0.0, 14.0)) < 0.01,
		"the counting wheel landmark stays at (0, 14)")
	var wheel := lm.find_child("FallsWheel", true, false) as Node3D
	_check(wheel != null and lm.find_child("WheelRotor", true, false) != null, "the authored FallsWheel keeps its rotor")
	var owned := true
	var body_names: Array[String] = []
	for b in lm.find_children("*", "StaticBody3D", true, false):
		body_names.append(String(b.name))
	body_names.sort()
	var expected_bodies := ["WheelDisc", "WheelGantryL", "WheelGantryR", "WheelPierL", "WheelPierR", "WheelPlinth"]
	var kept_bodies := 0
	for want: String in expected_bodies:
		if body_names.has(want):
			kept_bodies += 1
	_check(kept_bodies == 6, "the six wheel collision bodies stay owned by the landmark (%s)" % ",".join(body_names))
	_check(island.landmark_target is ZapTarget and island.wonder_line == WONDER,
		"the wheel keeps its ray target and spoken wonder")
	_check(definition.stations.size() == 5 and definition.puzzles.size() == 6 and definition.secrets.size() == 4 and definition.friends.size() == 3 and definition.portals.size() == 1,
		"the zone keeps 5 stations, 6 puzzle entries, 4 secrets, 3 friends and 1 portal (got %d/%d/%d/%d/%d)" % [definition.stations.size(), definition.puzzles.size(), definition.secrets.size(), definition.friends.size(), definition.portals.size()])
	var find_node: Node3D = null
	var finds: Array = island.get("finds")
	if finds != null and not finds.is_empty():
		find_node = finds[0] as Node3D
	_check(find_node != null and Vector2(find_node.global_position.x, find_node.global_position.z).distance_to(Vector2(24.0, 36.2)) < 0.05,
		"the wind-shell find stays at (24, 36.2) (%s)" % ("missing" if find_node == null else "%.3f, %.3f" % [find_node.global_position.x, find_node.global_position.z]))
	var colliders := _count_colliders(island)
	_check(colliders == 188, "the island keeps its existing 188 colliders (%d)" % colliders)

	# 6. The cascade leaves the centre corridor open under the bridge.
	var cascade_mesh: Mesh = null
	if cascade != null:
		var cmeshes: Array = cascade.find_children("*", "MeshInstance3D", true, false)
		if cascade is MeshInstance3D:
			cmeshes.append(cascade)
		if not cmeshes.is_empty():
			cascade_mesh = (cmeshes[0] as MeshInstance3D).mesh
	var corridor_low := 0
	var corridor_mid := 0
	var corridor_min_x := 999.0
	if cascade_mesh != null and cascade != null:
		var xform := cascade.global_transform
		var verts = cascade_mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		for v in verts:
			var w: Vector3 = xform * (v as Vector3)
			var ax := absf(w.x)
			if ax < corridor_min_x:
				corridor_min_x = ax
			if ax < 2.6 and w.y - cascade.global_position.y < 7.0:
				corridor_low += 1
			if ax < 3.0 and w.y - cascade.global_position.y > 0.30 and w.y - cascade.global_position.y < 7.0:
				corridor_mid += 1
	print("AUD366_CORRIDOR min_abs_x=%.3f below_2p6=%d mid_air_under_3p0=%d" % [corridor_min_x, corridor_low, corridor_mid])
	_check(corridor_low == 0, "no cascade vertex enters the centre corridor |x| < 2.6 m (%d, nearest %.2f m)" % [corridor_low, corridor_min_x])
	_check(corridor_mid == 0, "the corridor under the bridge is open from 0.3 to 7.0 m up inside |x| < 3.0 m (%d vertices)" % corridor_mid)

	# 7. Spray plumes: clear of beats, trails and colliders.
	var space := explorer.get_world_3d().direct_space_state
	var sphere := SphereShape3D.new()
	sphere.radius = 0.40
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = sphere
	q.collision_mask = 1
	q.exclude = [explorer.get_rid()]
	var targets: Array = []
	for spec: Dictionary in definition.stations:
		targets.append(["station:" + str(spec.id), AdventureContent.vec(spec.at)])
	for spec: Dictionary in definition.puzzles:
		targets.append(["puzzle:" + str(spec.id), AdventureContent.vec(spec.at)])
	for spec: Dictionary in definition.friends:
		targets.append(["friend:" + str(spec.id), AdventureContent.vec(spec.at)])
	for spec: Dictionary in definition.secrets:
		targets.append(["secret:" + str(spec.id), AdventureContent.vec(spec.at)])
	for spec: Dictionary in definition.portals:
		targets.append(["portal", AdventureContent.vec(spec.at)])
	for item: Array in EXTRA_BEATS:
		targets.append(item)
	var near_best := 999.0
	var near_label := ""
	var trail_min := 999.0
	var trail_spot := ""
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
		for seg: Array in TRAILS:
			var td := _seg_dist(sx, sz, float(seg[0]), float(seg[1]), float(seg[2]), float(seg[3]))
			if td < trail_min:
				trail_min = td
				trail_spot = "(%.1f, %.1f)" % [sx, sz]
	_check(near_best >= 2.0, "nearest spray plume to any beat, find, secret, pad or spawn is %.2f m (%s, needs 2.0)" % [near_best, near_label])
	_check(trail_min >= TRAIL_CLEAR, "nearest spray plume to any worn trail centre is %.2f m at %s (needs %.1f)" % [trail_min, trail_spot, TRAIL_CLEAR])
	var off_way := true
	for spot: Array in SPOTS:
		var sx: float = float(spot[0])
		var sz: float = float(spot[1])
		if absf(sx) < 3.0 and sz > 14.0 and sz < 33.5:
			off_way = false
		if absf(sx) > 1.2 and absf(sx) < 3.4 and sz > 26.5 and sz < 32.3:
			off_way = false
	_check(off_way, "every spray plume stands clear of the arrival way and apron")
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
				print("AUD366_PLUMEHIT spot=(%.1f,%.1f) h=%.1f %s" % [sx, sz, h, nm])
				if nm.contains("Walkable") or nm.contains("Ground") or nm.contains("terrain"):
					continue
				hits += 1
	_check(hits == 0, "no spray plume overlaps a collider (hits %d, %d probes)" % [hits, probes])

	# 8. The cascade crest is in the arrival chase-camera frame.
	explorer.third_person = true
	var stand_ground := float(island._ground_at(0.0, 30.0))
	explorer.set_active(true)
	explorer.global_position = Vector3(0.0, stand_ground + 0.12, 30.0)
	explorer.velocity = Vector3.ZERO
	_aim_at(Vector3(0.0, float(island._ground_at(0.0, 14.0)) + 3.4, 14.0))
	await _seconds(0.8)
	await _frames(12)
	var cam: Camera3D = explorer.camera
	var view := cam.get_viewport().get_visible_rect().size
	var top_world := Vector3(0.0, cascade.global_position.y + CASCADE_TOP * CASCADE_SCALE, CASCADE_CENTRE_Z)
	var top_at := cam.unproject_position(top_world)
	var left_world := Vector3(-CASCADE_WIDTH * 0.5 * CASCADE_SCALE, top_world.y - 2.4, CASCADE_CENTRE_Z)
	var right_world := Vector3(CASCADE_WIDTH * 0.5 * CASCADE_SCALE, top_world.y - 2.4, CASCADE_CENTRE_Z)
	var left_at := cam.unproject_position(left_world)
	var right_at := cam.unproject_position(right_world)
	print("AUD366_CHECK cam=%s view=%s top=(%.1f, %.1f) left=(%.1f, %.1f) right=(%.1f, %.1f) cascade_bb=%s" % [
		str(cam.global_position.round()), str(view.round()), top_at.x, top_at.y, left_at.x, left_at.y, right_at.x, right_at.y,
		str(cascade_bb.size.snapped(Vector3.ONE * 0.01)),
	])
	_check(cam.is_position_in_frustum(top_world), "the cascade crest is inside the arrival camera frustum")
	_check(top_at.x > 8.0 and top_at.x < view.x - 8.0 and top_at.y > 4.0 and top_at.y < view.y - 8.0,
		"the cascade crest is inside the arrival frame with margin (x %.1f, y %.1f of %dx%d)" % [top_at.x, top_at.y, int(view.x), int(view.y)])
	_check(cam.is_position_in_frustum(left_world) and cam.is_position_in_frustum(right_world),
		"both cascade shoulders are inside the arrival camera frustum")

	# 9. Real input still walks forward from the arrival stand.
	explorer.global_position = Vector3(0.0, stand_ground + 0.12, 30.0)
	explorer.velocity = Vector3.ZERO
	_aim_at(Vector3(0.0, float(island._ground_at(0.0, 14.0)) + 3.4, 14.0))
	await _seconds(0.4)
	_ensure_playing()
	_key(KEY_W, true)
	var start_z := explorer.global_position.z
	for i in 240:
		await physics_frame
		if explorer.global_position.z < 26.0:
			break
	_key(KEY_W, false)
	var walked := start_z - explorer.global_position.z
	_check(explorer.global_position.z < 27.0, "holding forward walks the child toward the wheel (z %.2f -> %.2f, %.1f m)" % [start_z, explorer.global_position.z, walked])
	print("AUD366_CHECK_DONE plumes=%d nearest=%.2f(%s) trail=%.2f probes=%d colliders=%d" % [SPOTS.size(), near_best, near_label, trail_min, probes, colliders])
	_complete()
