extends "res://tools/qa/qa_base.gd"

## Piece 627b: gaps around the new play colliders (not a suite entry).
## The four new colliders are found in the built Meadow hub by node name:
##   SpireFoot (child of MarketLanternSpire), GatePostFoot x2 (far bridge gate),
##   ThresholdPostFoot x2 (near bridge threshold), ArchLegFoot x2 (Cove arch).
## Measured:
##   - the collider shapes (type, radius, height, layer, mask, world centre)
##   - the visible mesh footprint against each collider (vertices inside the
##     cylinder in its own height span, nearest visible radius above it)
##   - the distance from each collider's centre to the nearest PATHS centreline
##     and to the built lane, and the gap left beyond the path edge
##   - the free width between the two colliders a child walks between (gate,
##     threshold, arch), against the child's capsule diameter
##   - the worn-path disc widths built by the route lure (WornPath)
##   - real input walks: up the bowed market lane past the spire, along the
##     bridge line under the gate posts, and along the path to the Cove arch
##     (through the portal). Each sample is checked against every new collider.
##
##   qa.ps1 -Out build/qa/627b-gaps -Scenario tools/qa/qa_627b_gaps.gd

const SPIRE_AT := Vector3(4.6, 0.0, -1.4)
const COVE_ARCH_AT := Vector2(-29.0, 2.23)
const COVE_PATH_PREV := Vector2(-25.5, 1.4)
const LANE := [
	Vector2(6.95, 1.35), Vector2(7.55, 2.35), Vector2(8.2, 3.4), Vector2(8.85, 4.55),
	Vector2(9.2, 5.65), Vector2(9.08, 6.85), Vector2(8.62, 8.05), Vector2(7.9, 9.25),
	Vector2(7.18, 10.25), Vector2(6.98, 10.85),
]
const WALK_WP := [
	Vector2(6.95, 1.35), Vector2(8.0, 2.35), Vector2(8.45, 3.4), Vector2(8.85, 4.55),
	Vector2(8.95, 5.65), Vector2(8.38, 6.85), Vector2(8.22, 8.05), Vector2(7.65, 9.25),
	Vector2(7.18, 10.25), Vector2(7.0, 10.85),
]
const WIDTH := 1280
const HEIGHT := 720


func _r(v: float, d: int = 3) -> String:
	return ("%." + str(d) + "f") % v


func _v(v: Vector3, d: int = 3) -> String:
	return "%s,%s,%s" % [_r(v.x, d), _r(v.y, d), _r(v.z, d)]


func _seg_dist(p: Vector2, a: Vector2, b: Vector2) -> float:
	var ab := b - a
	var t := clampf((p - a).dot(ab) / maxf(ab.length_squared(), 0.0001), 0.0, 1.0)
	return p.distance_to(a + ab * t)


func _path_dist(px: float, pz: float) -> Array:
	var best := 1.0e9
	var label := ""
	for li in MeadowWorld.PATHS.size():
		var line: Array = MeadowWorld.PATHS[li]
		for i in range(line.size() - 1):
			var d := _seg_dist(Vector2(px, pz), line[i], line[i + 1])
			if d < best:
				best = d
				label = "line%d[%d]" % [li, i]
	return [best, label]


func _lane_dist(px: float, pz: float) -> Array:
	var best := 1.0e9
	var label := ""
	for i in range(LANE.size() - 1):
		var d := _seg_dist(Vector2(px, pz), LANE[i], LANE[i + 1])
		if d < best:
			best = d
			label = "lane[%d-%d]" % [i, i + 1]
	return [best, label]


func _hull(pts: Array) -> Array:
	var p: Array = pts.duplicate()
	p.sort_custom(func(a, b): return a.x < b.x or (a.x == b.x and a.y < b.y))
	var lo: Array = []
	for q in p:
		while lo.size() >= 2 and (lo[lo.size() - 1] - lo[lo.size() - 2]).cross(q - lo[lo.size() - 1]) <= 0.0:
			lo.pop_back()
		lo.append(q)
	var up: Array = []
	for i in range(p.size() - 1, -1, -1):
		var q: Vector2 = p[i]
		while up.size() >= 2 and (up[up.size() - 1] - up[up.size() - 2]).cross(q - up[up.size() - 1]) <= 0.0:
			up.pop_back()
		up.append(q)
	lo.pop_back()
	up.pop_back()
	return lo + up


func _inscribed(ring: Array) -> float:
	var h := _hull(ring)
	if h.size() < 3:
		return -1.0
	var inr := 1.0e9
	for i in h.size():
		var a: Vector2 = h[i]
		var b: Vector2 = h[(i + 1) % h.size()]
		var ab := b - a
		inr = minf(inr, absf(ab.cross(-a)) / maxf(ab.length(), 0.0001))
	return inr


func _mesh_world_verts(n: Node, out: Array) -> void:
	if n is MeshInstance3D and (n as MeshInstance3D).mesh != null:
		var mi := n as MeshInstance3D
		var m := mi.mesh
		for s in m.get_surface_count():
			var a: Array = m.surface_get_arrays(s)
			var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
			for p in v:
				out.append(mi.global_transform * p)
	for c in n.get_children():
		_mesh_world_verts(c, out)


func _foot_metrics(tag: String, body: StaticBody3D, verts: Array) -> Vector2:
	# verts: world-space visible mesh vertices of the decor. Returns
	# (vertices inside the collider cylinder in its own height span, nearest
	# visible vertex radius above the collider in the child's body band).
	var cs := body.get_child(0) as CollisionShape3D
	var sh := cs.shape as CylinderShape3D
	var c := body.global_position
	var r := sh.radius
	var top := c.y + sh.height * 0.5
	var inside := 0
	var near_above := 1.0e9
	for p: Vector3 in verts:
		var d2 := Vector2(p.x - c.x, p.z - c.z).length()
		if p.y >= c.y - sh.height * 0.5 and p.y <= top and d2 < r - 0.001:
			inside += 1
		if p.y > top and p.y <= c.y - sh.height * 0.5 + 1.9 and d2 < near_above:
			near_above = d2
	print("G627B_FOOT %s verts_inside_collider=%d nearest_visible_above_collider=%.3f" % [tag, inside, near_above])
	return Vector2(inside, near_above)


func _walk(world: Node3D, from: Vector2, to: Vector2, max_frames: int, stop_short: float = 0.30) -> Dictionary:
	var g: float = float(world.height_at(from.x, from.y))
	explorer.global_position = Vector3(from.x, g + 0.12, from.y)
	explorer.velocity = Vector3.ZERO
	explorer.third_person = true
	_aim_at(Vector3(to.x, g + 0.8, to.y))
	await _seconds(0.4)
	_ensure_playing()
	_key(KEY_W, true)
	var samples: Array[Vector3] = []
	var reached := false
	var left_island := ""
	for i in max_frames:
		await physics_frame
		var pos := explorer.global_position
		samples.append(pos)
		if is_instance_valid(game.island) and game.island.id != "meadow":
			left_island = str(game.island.id)
			break
		var stop_p := to
		if Vector2(pos.x, pos.z).distance_to(stop_p) < stop_short:
			reached = true
			break
		_aim_at(Vector3(to.x, pos.y + 0.8, to.y))
	_key(KEY_W, false)
	return {"samples": samples, "reached": reached, "island": left_island, "frames": samples.size()}


func _gap_walk(tag: String, w: Dictionary, bodies: Array) -> void:
	# nearest horizontal distance from any sample to each collider surface and
	# deepest penetration (negative = child centre inside the surface radius).
	var surfs: Array = []
	for b: StaticBody3D in bodies:
		var sh := (b.get_child(0) as CollisionShape3D).shape as CylinderShape3D
		surfs.append(b.global_position)
	var worst := 1.0e9
	var deepest := 0.0
	for s in w.samples:
		var sp: Vector3 = s
		for bi in bodies.size():
			var b: StaticBody3D = bodies[bi]
			var sh := (b.get_child(0) as CollisionShape3D).shape as CylinderShape3D
			var bc: Vector3 = surfs[bi]
			var d := Vector2(sp.x - bc.x, sp.z - bc.z).length() - sh.radius
			worst = minf(worst, d)
			if sp.y > bc.y - sh.height * 0.5 and sp.y + 0.05 < bc.y + sh.height * 0.5:
				deepest = minf(deepest, d)
	var s0: Vector3 = w.samples[0]
	var s1: Vector3 = w.samples[w.samples.size() - 1]
	print("G627B_WALK %s start=%s end=%s frames=%d reached=%s island=%s min_surface_dist=%.3f" % [
		tag, _v(s0, 2), _v(s1, 2), int(w.frames), str(w.reached), str(w.island), worst])


func _scenario() -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	root.size = Vector2i(WIDTH, HEIGHT)
	await _skip_cinematic()
	await _wait_control()
	for i in 2400:
		if not is_instance_valid(game.hud) or game.hud.get_node_or_null("FirstViewWarmupVeil") == null:
			break
		await _frames(1)
	await _seconds(0.8)
	_ensure_playing()
	if is_instance_valid(game.hud):
		game.hud.visible = false
	await _seconds(0.6)
	var island: Node3D = game.island
	var world: Node3D = game.world
	_check(island.id == "meadow", "the probe is in the Meadow hub (island=%s)" % island.id)

	# ---- child capsule ---------------------------------------------------------
	var cap_r := -1.0
	var cap_h := -1.0
	for cs in explorer.find_children("*", "CollisionShape3D", true, false):
		var sh := (cs as CollisionShape3D).shape
		if sh is CapsuleShape3D:
			cap_r = (sh as CapsuleShape3D).radius
			cap_h = (sh as CapsuleShape3D).height
			break
	print("G627B_CHILD capsule_r=%.3f capsule_h=%.3f diameter=%.3f" % [cap_r, cap_h, cap_r * 2.0])

	# ---- new colliders ---------------------------------------------------------
	var names := ["SpireFoot", "GatePostFoot*", "ThresholdPostFoot*", "ArchLegFoot*"]
	var all: Array = []
	for nm in names:
		all.append_array(game.find_children(nm, "StaticBody3D", true, false))
	print("G627B_COLLIDERS found=%d" % all.size())
	for b: StaticBody3D in all:
		var cs := b.get_child(0) as CollisionShape3D
		var sh := cs.shape as CylinderShape3D
		var owner_name := b.get_parent().name
		print("G627B_COLLIDER name=%s owner=%s shape=%s r=%.3f h=%.3f layer=%d mask=%d centre=%s bottom=%.3f top=%.3f" % [
			b.name, owner_name, sh.get_class(), sh.radius, sh.height, b.collision_layer, b.collision_mask,
			_v(b.global_position), b.global_position.y - sh.height * 0.5, b.global_position.y + sh.height * 0.5])

	var spire_foot := world.find_child("SpireFoot", true, false) as StaticBody3D
	var spire_node := world.find_child("MarketLanternSpire", false, false) as Node3D
	var gate_feet: Array = []
	var thr_feet: Array = []
	var arch_feet: Array = []
	for b: StaticBody3D in all:
		if str(b.name).begins_with("GatePostFoot"):
			gate_feet.append(b)
		elif str(b.name).begins_with("ThresholdPostFoot"):
			thr_feet.append(b)
		elif str(b.name).begins_with("ArchLegFoot"):
			arch_feet.append(b)

	# ---- worn path discs ---------------------------------------------------------

	# ---- worn path discs ---------------------------------------------------------
	var lures := game.find_children("MeadowRouteLure", "", true, false)
	var worn := game.find_children("WornPath", "", true, false)
	var discs := 0
	var dmin := 1.0e9
	var dmax := 0.0
	for wnode in worn:
		for ch in wnode.get_children():
			if ch is MeshInstance3D and (ch as MeshInstance3D).mesh is CylinderMesh:
				var cm := (ch as MeshInstance3D).mesh as CylinderMesh
				var mi := ch as MeshInstance3D
				var dia := maxf(cm.top_radius, cm.bottom_radius) * 2.0 * maxf(mi.scale.x, mi.scale.z)
				discs += 1
				dmin = minf(dmin, dia)
				dmax = maxf(dmax, dia)
	print("G627B_WORN lures=%d nodes=%d discs=%d width_min=%.3f width_max=%.3f" % [lures.size(), worn.size(), discs, dmin if discs > 0 else -1.0, dmax])
	_check(discs > 0, "the hub's worn path is built from %d discs, width %.3f..%.3f m" % [discs, dmin, dmax])
	var worn_half := dmax * 0.5

	# ---- spire footprint and gaps ---------------------------------------------
	_check(spire_foot != null and spire_foot.collision_layer == 1 and spire_foot.collision_mask == 0,
		"SpireFoot exists under the spire on layer 1, mask 0")
	if spire_foot != null and spire_node != null:
		var sh := (spire_foot.get_child(0) as CollisionShape3D).shape as CylinderShape3D
		var sc := spire_foot.global_position
		var sverts: Array = []
		_mesh_world_verts(spire_node, sverts)
		var low_ring := 0.0
		var ring_n := 0
		var ring_sum := 0.0
		for p: Vector3 in sverts:
			var d2 := Vector2(p.x - sc.x, p.z - sc.z).length()
			if p.y < sc.y - sh.height * 0.5 + 0.12 and d2 > 0.51:
				low_ring = maxf(low_ring, d2)
				ring_n += 1
				ring_sum += d2
		print("G627B_SPIRE_FOOT base_ring_verts=%d circumradius=%.3f collider_r=%.3f verts=%d" % [ring_n, low_ring, sh.radius, sverts.size()])
		var fm := _foot_metrics("spire", spire_foot, sverts)
		_check(fm.x == 0.0, "no spire vertex lies inside the SpireFoot cylinder in its own height span (%d)" % int(fm.x))
		var stop_d := sh.radius + cap_r
		print("G627B_SPIRE_STOP child stops at axis distance %.3f; nearest spire vertex above the collider %.3f -> clearance %.3f (capsule radius %.3f)" % [stop_d, fm.y, stop_d - fm.y, cap_r])
		var pd := _path_dist(sc.x, sc.z)
		var ld := _lane_dist(sc.x, sc.z)
		print("G627B_SPIRE_GAP path_dist=%.3f(%s) gap_beyond_path_edge=%.3f gap_beyond_worn_edge=%.3f lane_dist=%.3f(%s) gap_beyond_lane_edge=%.3f" % [
			float(pd[0]), str(pd[1]), float(pd[0]) - sh.radius, float(pd[0]) - sh.radius - worn_half, float(ld[0]), str(ld[1]), float(ld[0]) - sh.radius])
		_check(float(pd[0]) - sh.radius > 1.25, "the spire collider keeps the 1.25 m path clearance measured by qa_372 (surface %.3f m from the path line)" % (float(pd[0]) - sh.radius))

	# ---- arch legs (Cove arch pair) ----------------------------------------------
	var arch_body: Node3D = null
	var best_mid := 1.0e9
	var by_parent: Dictionary = {}
	for b: StaticBody3D in arch_feet:
		var p: Node3D = b.get_parent()
		if not by_parent.has(p):
			by_parent[p] = []
		(by_parent[p] as Array).append(b)
	for p2: Node3D in by_parent:
		var arr2: Array = by_parent[p2]
		if arr2.size() != 2:
			continue
		var mp: Vector3 = ((arr2[0] as StaticBody3D).global_position + (arr2[1] as StaticBody3D).global_position) * 0.5
		var md := Vector2(mp.x, mp.z).distance_to(COVE_ARCH_AT)
		if md < best_mid:
			best_mid = md
			arch_body = p2
	var cove_legs: Array = []
	if arch_body != null:
		cove_legs = by_parent[arch_body]
	print("G627B_ARCH_PICK arches=%d chosen_mid_dist=%.3f" % [by_parent.size(), best_mid])
	_check(cove_legs.size() == 2, "the Cove arch has 2 ArchLegFoot colliders (%d)" % cove_legs.size())
	if cove_legs.size() == 2:
		var la: StaticBody3D = cove_legs[0]
		var lb: StaticBody3D = cove_legs[1]
		var sha := (la.get_child(0) as CollisionShape3D).shape as CylinderShape3D
		var shb := (lb.get_child(0) as CollisionShape3D).shape as CylinderShape3D
		var dist := Vector2(la.global_position.x - lb.global_position.x, la.global_position.z - lb.global_position.z).length()
		var free := dist - sha.radius - shb.radius
		print("G627B_ARCH_GAP legs=%s | %s axis_dist=%.3f leg_r=%.3f/%.3f free_width=%.3f capsule_diameter=%.3f" % [
			_v(la.global_position, 2), _v(lb.global_position, 2), dist, sha.radius, shb.radius, free, cap_r * 2.0])
		_check(free > cap_r * 2.0 + 0.5, "the Cove arch pass between the leg colliders is %.3f m wide for a %.3f m child" % [free, cap_r * 2.0])
		var averts: Array = []
		_mesh_world_verts(arch_body, averts)
		var inv := (arch_body as Node3D).global_transform.affine_inverse()
		var loc: Array = []
		for p: Vector3 in averts:
			loc.append(inv * p)
		for li in 2:
			var leg: StaticBody3D = cove_legs[li]
			var lsh := (leg.get_child(0) as CollisionShape3D).shape as CylinderShape3D
			var lc := leg.global_position
			var lown := inv * lc
			var band: Array = []
			var near_above := 1.0e9
			for q: Vector3 in loc:
				if absf(q.x - lown.x) > 0.85:
					continue
				var rel := q.y - lown.y
				if rel >= -lsh.height * 0.5 - 0.001 and rel < lsh.height * 0.5:
					band.append(Vector2(q.x - lown.x, q.z - lown.z))
				elif rel >= lsh.height * 0.5 and rel < lsh.height * 0.5 + 0.65:
					near_above = minf(near_above, Vector2(q.x - lown.x, q.z - lown.z).length())
			var cmax := 0.0
			for v2: Vector2 in band:
				cmax = maxf(cmax, v2.length())
			var inr := _inscribed(band)
			print("G627B_ARCH_FOOT leg=%d local_centre=%s band_verts=%d circumradius=%.3f inscribed_radius=%.3f collider_r=%.3f nearest_visible_above=%.3f" % [
				li, _v(lown, 2), band.size(), cmax, inr, lsh.radius, near_above])
			_check(band.size() > 0 and inr >= lsh.radius - 0.005 and cmax >= lsh.radius,
				"ArchLegFoot %d stays inside the visible leg base (visible flats %.3f, corners %.3f; collider radius %.3f)" % [li, inr, cmax, lsh.radius])
			var pd2 := _path_dist(lc.x, lc.z)
			print("G627B_ARCH_LEG_GAP leg=%d path_dist=%.3f(%s) gap_beyond_path_edge=%.3f gap_beyond_worn_edge=%.3f" % [li, float(pd2[0]), str(pd2[1]), float(pd2[0]) - lsh.radius, float(pd2[0]) - lsh.radius - worn_half])
		var mid := (la.global_position + lb.global_position) * 0.5
		print("G627B_ARCH_MID %s" % _v(mid, 3))

	# ---- bridge gate and threshold pairs -------------------------------------------
	for pair in [["far_gate", gate_feet], ["near_threshold", thr_feet]]:
		var arr: Array = pair[1]
		_check(arr.size() == 2, "%s has 2 post foot colliders (%d)" % [str(pair[0]), arr.size()])
		if arr.size() != 2:
			continue
		var pa: StaticBody3D = arr[0]
		var pb: StaticBody3D = arr[1]
		var ra := ((pa.get_child(0) as CollisionShape3D).shape as CylinderShape3D).radius
		var rb := ((pb.get_child(0) as CollisionShape3D).shape as CylinderShape3D).radius
		var dist := Vector2(pa.global_position.x - pb.global_position.x, pa.global_position.z - pb.global_position.z).length()
		var free := dist - ra - rb
		print("G627B_GATE_GAP pair=%s axis_dist=%.3f r=%.3f/%.3f free_width=%.3f capsule_diameter=%.3f" % [str(pair[0]), dist, ra, rb, free, cap_r * 2.0])
		_check(free > cap_r * 2.0 + 1.0, "%s pass between the post colliders is %.3f m wide for a %.3f m child" % [str(pair[0]), free, cap_r * 2.0])
		for leg: StaticBody3D in arr:
			var pdg := _path_dist(leg.global_position.x, leg.global_position.z)
			var rr := ((leg.get_child(0) as CollisionShape3D).shape as CylinderShape3D).radius
			print("G627B_GATE_POST_GAP pair=%s post=%s path_dist=%.3f(%s) gap_beyond_path_edge=%.3f gap_beyond_worn_edge=%.3f" % [str(pair[0]), _v(leg.global_position, 2), float(pdg[0]), str(pdg[1]), float(pdg[0]) - rr, float(pdg[0]) - rr - worn_half])
		if arr == gate_feet and gate_feet.size() == 2 and thr_feet.size() == 2:
			var gm := ((gate_feet[0] as StaticBody3D).global_position + (gate_feet[1] as StaticBody3D).global_position) * 0.5
			var tm := ((thr_feet[0] as StaticBody3D).global_position + (thr_feet[1] as StaticBody3D).global_position) * 0.5
			var gd2 := _path_dist(gm.x, gm.z)
			var td2 := _path_dist(tm.x, tm.z)
			print("G627B_GATE_MID gate_mid=%s path_dist=%.3f(%s) thr_mid=%s path_dist=%.3f(%s) bridge_length=%.3f" % [
				_v(gm, 2), float(gd2[0]), str(gd2[1]), _v(tm, 2), float(td2[0]), str(td2[1]),
				Vector2(gm.x - tm.x, gm.z - tm.z).length()])

	# ---- real input walk 1: up the bowed market lane, past the spire ----------------
	if WALK_WP.size() > 1:
		var g0: float = float(world.height_at(WALK_WP[0].x, WALK_WP[0].y))
		explorer.global_position = Vector3(WALK_WP[0].x, g0 + 0.12, WALK_WP[0].y)
		explorer.velocity = Vector3.ZERO
		explorer.third_person = true
		var wp_i := 1
		_aim_at(Vector3(WALK_WP[1].x, g0 + 0.7, WALK_WP[1].y))
		await _seconds(0.4)
		_ensure_playing()
		_key(KEY_W, true)
		var samples: Array[Vector3] = []
		var reached := false
		for i in 1800:
			await physics_frame
			var pos := explorer.global_position
			samples.append(pos)
			if wp_i < WALK_WP.size():
				var tgt: Vector2 = WALK_WP[wp_i]
				if Vector2(tgt.x - pos.x, tgt.y - pos.z).length() < 0.34:
					wp_i += 1
				if wp_i < WALK_WP.size():
					tgt = WALK_WP[wp_i]
					_aim_at(Vector3(tgt.x, pos.y + 0.8, tgt.y))
			if wp_i >= WALK_WP.size():
				reached = true
				break
		_key(KEY_W, false)
		var end_pos := explorer.global_position
		var lane_worst := 0.0
		var spire_min := 1.0e9
		var path_worst := 0.0
		var p0 := explorer.global_position
		for s in samples:
			var ld3 := _lane_dist(s.x, s.z)
			lane_worst = maxf(lane_worst, float(ld3[0]))
			path_worst = maxf(path_worst, float(_path_dist(s.x, s.z)[0]))
			if spire_foot != null:
				var ssh := (spire_foot.get_child(0) as CollisionShape3D).shape as CylinderShape3D
				spire_min = minf(spire_min, Vector2(s.x - spire_foot.global_position.x, s.z - spire_foot.global_position.z).length() - ssh.radius)
		print("G627B_WALK lane start=%s end=%s frames=%d reached=%s lane_worst=%.3f path_worst=%.3f spire_surface_min=%.3f" % [
			_v(samples[0], 2), _v(end_pos, 2), samples.size(), str(reached), lane_worst, path_worst, spire_min])
		_check(reached and Vector2(end_pos.x, end_pos.z).distance_to(WALK_WP[WALK_WP.size() - 1]) < 0.8,
			"holding forward with steering still walks the child up the bowed lane past the spire (end %s)" % _v(end_pos, 2))
		_check(spire_min > cap_r, "the lane walk never touches the spire collider (nearest surface %.3f m, child radius %.3f)" % [spire_min, cap_r])

	# ---- real input walk 2: through the bridge gate and the threshold ---------------
	if gate_feet.size() == 2 and thr_feet.size() == 2:
		var gm2 := ((gate_feet[0] as StaticBody3D).global_position + (gate_feet[1] as StaticBody3D).global_position) * 0.5
		var tm2 := ((thr_feet[0] as StaticBody3D).global_position + (thr_feet[1] as StaticBody3D).global_position) * 0.5
		var dir := Vector2(gm2.x - tm2.x, gm2.z - tm2.z).normalized()
		var bodies: Array = []
		bodies.append_array(gate_feet)
		bodies.append_array(thr_feet)
		# W2a: near bank -> far gate, straight along the bridge line.
		var from := Vector2(tm2.x, tm2.z) - dir * 2.6
		var w := await _walk(world, from, Vector2(gm2.x, gm2.z), 900, 0.45)
		_gap_walk("gate_near_to_far", w, bodies)
		var e1: Vector3 = w.samples[w.samples.size() - 1]
		var beyond_thr := Vector2(e1.x - tm2.x, e1.z - tm2.z).dot(dir)
		var short_of_gate := Vector2(gm2.x - e1.x, gm2.z - e1.z).dot(dir)
		print("G627B_GATE_WALK_A reached=%s beyond_threshold_plane=%.3f short_of_gate_mid=%.3f frames=%d end_g=%s terrain_at_end_gate=%.3f/%.3f" % [
			str(w.reached), beyond_thr, short_of_gate, int(w.frames), _v(e1, 2),
			float(world.height_at(gm2.x, gm2.z)), float(world.height_at(e1.x, e1.z))])
		_check(bool(w.reached) or beyond_thr > 5.0, "holding forward walks the child from the near bank through the threshold posts along the bridge line (end %s)" % _v(e1, 2))
		if not bool(w.reached):
			# What stops the child on the far bank, if anything solid is there.
			var stack2: Array = [game]
			var near_solid: Array = []
			while not stack2.is_empty():
				var cur2: Node = stack2.pop_back()
				if cur2 is CollisionShape3D and cur2.get_parent() is CollisionObject3D and ((cur2.get_parent() as CollisionObject3D).collision_layer & 1) != 0:
					var sh2 := (cur2 as CollisionShape3D).shape
					var c2 := (cur2 as CollisionShape3D).global_position
					if sh2 is BoxShape3D or sh2 is CylinderShape3D or sh2 is SphereShape3D or sh2 is CapsuleShape3D or sh2 is ConvexPolygonShape3D:
						var ext := 1.2
						if sh2 is BoxShape3D:
							ext = (sh2 as BoxShape3D).size.length() * 0.5
						elif sh2 is CylinderShape3D:
							ext = Vector2((sh2 as CylinderShape3D).radius, (sh2 as CylinderShape3D).height * 0.5).length()
						elif sh2 is CapsuleShape3D:
							ext = (sh2 as CapsuleShape3D).height * 0.5
						if c2.distance_to(e1) < ext + 1.0 and not bodies.has(cur2.get_parent()):
							near_solid.append("%s@%s(%s)" % [cur2.get_parent().name, _v(c2, 2), sh2.get_class()])
				for ch2 in cur2.get_children():
					stack2.append(ch2)
			print("G627B_GATE_STOP solid_near_stop=%d list=%s" % [near_solid.size(), str(near_solid.slice(0, 8))])
		# W2b: from 1.2 m past the gate back through the gate posts, over the deck, through the threshold.
		var from2 := Vector2(gm2.x, gm2.z) + dir * 1.2
		var w3 := await _walk(world, from2, Vector2(tm2.x, tm2.z), 1400, 0.45)
		_gap_walk("gate_far_to_near", w3, bodies)
		var e3: Vector3 = w3.samples[w3.samples.size() - 1]
		_check(bool(w3.reached), "holding forward walks the child from 1.2 m past the gate back through the gate posts, across the bridge and through the threshold to the near midpoint (end %s)" % _v(e3, 2))

	# ---- real input walk 3: along the path to the Cove arch (through the portal) -------
	if cove_legs.size() == 2:
		var la2: StaticBody3D = cove_legs[0]
		var lb2: StaticBody3D = cove_legs[1]
		var mid2 := (la2.global_position + lb2.global_position) * 0.5
		var sep := Vector2(la2.global_position.x - lb2.global_position.x, la2.global_position.z - lb2.global_position.z).normalized()
		var nrm := Vector2(-sep.y, sep.x)
		var toward := Vector2(COVE_PATH_PREV.x - mid2.x, COVE_PATH_PREV.y - mid2.z)
		if nrm.dot(toward) < 0.0:
			nrm = -nrm
		var from2 := Vector2(mid2.x, mid2.z) + nrm * 3.5
		var to2 := Vector2(mid2.x, mid2.z) - nrm * 1.0
		var w2 := await _walk(world, from2, to2, 900)
		_gap_walk("arch", w2, cove_legs)
		var end2: Vector3 = w2.samples[w2.samples.size() - 1]
		var beyond := Vector2(end2.x - mid2.x, end2.z - mid2.z).dot(-nrm)
		var near_min := 1.0e9
		for s2 in w2.samples:
			var dpl := absf(Vector2(s2.x - mid2.x, s2.z - mid2.z).dot(sep))
			near_min = minf(near_min, dpl)
		print("G627B_ARCH_WALK beyond_arch_plane=%.3f closest_to_arch_mid_axis=%.3f portal_travelled=%s" % [beyond, near_min, str(str(w2.island) != "")])
		_check(beyond > 0.4, "holding forward walks the child from the arch path between the leg colliders to %.3f m beyond the arch plane (end %s, island=%s)" % [beyond, _v(end2, 2), str(w2.island)])
		var surf_min2 := 1.0e9
		for s in w2.samples:
			for b: StaticBody3D in cove_legs:
				var shb3 := (b.get_child(0) as CollisionShape3D).shape as CylinderShape3D
				surf_min2 = minf(surf_min2, Vector2(s.x - b.global_position.x, s.z - b.global_position.z).length() - shb3.radius)
		_check(surf_min2 > cap_r, "the arch walk keeps the child capsule clear of both leg colliders (nearest surface %.3f m, child radius %.3f)" % [surf_min2, cap_r])

	print("G627B_DONE checks=%d errors=%d" % [checks, errors])
	_complete()
