extends "res://tools/qa/qa_base.gd"

## Piece 376: Far gate look-pass checks (not a suite entry).
## Measures the new FarGateWaystars family and the existing far gate zone:
##   - FarGateWaystars node, one surface, vertex colours, shared material, no
##     shadow, no collider / Area3D / ZapTarget / light / script
##   - mesh bounds, height, footprint radius, 10 fixed spots
##   - RNG seed 0x3761 reproduction with the runtime draw order (yaw first, then
##     Y scale 0.94-1.06), reverse-order control and wrong-seed 0x3762 control
##   - ground contact on real terrain: bottom vertex gaps and origin height
##   - every waystar vertex against the real MeadowWorld.PATHS polylines (8
##     bowed routes) and the 0-3 m walking band, at least 1.25 m away
##   - every vertex clear of the gateway walk-through corridor (2.15 m wide,
##     half-width 1.075 m, from 8 m beyond the gate line to far_end)
##   - every vertex inside no existing collider shape (exact OBB/cylinder/
##     sphere/capsule test, 0 inside)
##   - named clearances: gate posts, pads (1.6 m bed), 40 pickups, finds,
##     portals, ZoneLantern, BridgeLantern, bridge lamp, PathLantern5/6,
##     SqueakPuff0, pots, stalls
##   - existing far gate pieces unchanged (crest orb, beam, arch lantern/light,
##     threshold mouth, deck collider)
##   - gate framing and occlusion from the arrival and approach chase cameras:
##     gate target points are in frame and 0 rays are blocked by waystars
##   - dump scope counts (world children, MultiMeshes, colliders, pickups, pads,
##     pots, puffs, finds, portals, stalls)
##
##   qa.ps1 -Out build/qa/376-far-check -Scenario tools/qa/qa_376_far_check.gd

const SPOTS := [
	[-18.45, -1.96, 1.00], [-21.83, 0.45, 0.96], [-19.11, -2.97, 1.04], [-22.59, -0.48, 1.00],
	[-19.85, -3.92, 1.00], [-23.35, -1.42, 1.03], [-20.59, -4.86, 1.05], [-24.00, -2.42, 0.97],
	[-21.28, -5.84, 0.95], [-24.66, -3.43, 0.98]
]
const STAR_SEED := 0x3761
const WRONG_SEED := 0x3762
const PATH_CLEAR := 1.25
const PAD_BED := 1.6
const PICKUP_R := 0.45
const GATE_HALF := 1.075
const WIDTH := 1280
const HEIGHT := 720


func _r(v: float, d: int = 3) -> String:
	return ("%." + str(d) + "f") % v


func _v(v: Vector3, d: int = 3) -> String:
	return "%s,%s,%s" % [_r(v.x, d), _r(v.y, d), _r(v.z, d)]


func _seg_dist(px: float, pz: float, a: Vector2, b: Vector2) -> float:
	var ab := b - a
	var t := clampf((Vector2(px, pz) - a).dot(ab) / maxf(ab.length_squared(), 0.0001), 0.0, 1.0)
	return Vector2(px, pz).distance_to(a + ab * t)


func _path_dist(px: float, pz: float) -> Array:
	var best := 1.0e9
	var label := ""
	for li in MeadowWorld.PATHS.size():
		var line: Array = MeadowWorld.PATHS[li]
		for i in range(line.size() - 1):
			var d := _seg_dist(px, pz, line[i], line[i + 1])
			if d < best:
				best = d
				label = "line%d[%d]" % [li, i]
	return [best, label]


func _shape_aabb(cs: CollisionShape3D) -> Array:
	var sh := cs.shape
	if sh == null:
		return []
	var xf := cs.global_transform
	var layer := 0
	var p := cs.get_parent()
	if p is CollisionObject3D:
		layer = (p as CollisionObject3D).collision_layer
	if sh is ConvexPolygonShape3D:
		var pts: PackedVector3Array = (sh as ConvexPolygonShape3D).points
		if pts.is_empty():
			return []
		var mn0 := Vector3(1e9, 1e9, 1e9)
		var mx0 := Vector3(-1e9, -1e9, -1e9)
		for q in pts:
			var w: Vector3 = xf * q
			mn0 = Vector3(minf(mn0.x, w.x), minf(mn0.y, w.y), minf(mn0.z, w.z))
			mx0 = Vector3(maxf(mx0.x, w.x), maxf(mx0.y, w.y), maxf(mx0.z, w.z))
		return [mn0, mx0, sh.get_class(), _owner_label(cs), layer]
	var ext := Vector3.ZERO
	if sh is BoxShape3D:
		ext = (sh as BoxShape3D).size * 0.5
	elif sh is CylinderShape3D:
		var c := sh as CylinderShape3D
		ext = Vector3(c.radius, c.height * 0.5, c.radius)
	elif sh is SphereShape3D:
		var rad := (sh as SphereShape3D).radius
		ext = Vector3(rad, rad, rad)
	elif sh is CapsuleShape3D:
		var cap := sh as CapsuleShape3D
		ext = Vector3(cap.radius, cap.height * 0.5, cap.radius)
	else:
		return []
	var mn := Vector3(1e9, 1e9, 1e9)
	var mx := Vector3(-1e9, -1e9, -1e9)
	for corner in [Vector3(-1, -1, -1), Vector3(1, -1, -1), Vector3(-1, 1, -1), Vector3(1, 1, -1), Vector3(-1, -1, 1), Vector3(1, -1, 1), Vector3(-1, 1, 1), Vector3(1, 1, 1)]:
		var wc: Vector3 = xf * (corner * ext)
		mn = Vector3(minf(mn.x, wc.x), minf(mn.y, wc.y), minf(mn.z, wc.z))
		mx = Vector3(maxf(mx.x, wc.x), maxf(mx.y, wc.y), maxf(mx.z, wc.z))
	return [mn, mx, sh.get_class(), _owner_label(cs), layer]


func _owner_label(cs: CollisionShape3D) -> String:
	var p := cs.get_parent()
	if p == null:
		return "?"
	var nm := String(p.name)
	if nm.begins_with("@"):
		var gp := p.get_parent()
		if gp != null:
			nm = "%s<%s>" % [nm, String(gp.name)]
	return nm


func _point_aabb_dist(p: Vector3, mn: Vector3, mx: Vector3) -> float:
	var q := Vector3(clampf(p.x, mn.x, mx.x), clampf(p.y, mn.y, mx.y), clampf(p.z, mn.z, mx.z))
	return p.distance_to(q)


func _aabb_aabb_dist(amn: Vector3, amx: Vector3, bmn: Vector3, bmx: Vector3) -> float:
	var dx := maxf(maxf(amn.x - bmx.x, bmn.x - amx.x), 0.0)
	var dy := maxf(maxf(amn.y - bmx.y, bmn.y - amx.y), 0.0)
	var dz := maxf(maxf(amn.z - bmx.z, bmn.z - amx.z), 0.0)
	return Vector3(dx, dy, dz).length()


func _col_dist(p: Vector3, col: Dictionary) -> float:
	var sh = col.shape
	var inv: Transform3D = col.inv
	if sh is BoxShape3D:
		var local: Vector3 = inv * p
		var half: Vector3 = (sh as BoxShape3D).size * 0.5
		var q := Vector3(absf(local.x) - half.x, absf(local.y) - half.y, absf(local.z) - half.z)
		var outside := Vector3(maxf(q.x, 0.0), maxf(q.y, 0.0), maxf(q.z, 0.0)).length()
		return outside + minf(maxf(q.x, maxf(q.y, q.z)), 0.0)
	if sh is SphereShape3D:
		return (inv * p).length() - (sh as SphereShape3D).radius
	if sh is CylinderShape3D:
		var lc: Vector3 = inv * p
		var cy := sh as CylinderShape3D
		var rad := Vector2(lc.x, lc.z).length() - cy.radius
		var ver := absf(lc.y) - cy.height * 0.5
		return Vector2(maxf(rad, 0.0), maxf(ver, 0.0)).length() + minf(maxf(rad, ver), 0.0)
	if sh is CapsuleShape3D:
		var lcap: Vector3 = inv * p
		var cap := sh as CapsuleShape3D
		var seg := maxf(cap.height * 0.5 - cap.radius, 0.0)
		var near_seg := Vector3(lcap.x, lcap.y - clampf(lcap.y, -seg, seg), lcap.z)
		return near_seg.length() - cap.radius
	return _point_aabb_dist(p, col.mn, col.mx)


func _aabb_overlap_xz_dist(px: float, pz: float, rad: float, mn: Vector3, mx: Vector3) -> float:
	var qx := clampf(px, mn.x, mx.x)
	var qz := clampf(pz, mn.z, mx.z)
	return Vector2(px, pz).distance_to(Vector2(qx, qz)) - rad


func _ray_tri(o: Vector3, d: Vector3, a: Vector3, b: Vector3, c: Vector3) -> bool:
	var e1 := b - a
	var e2 := c - a
	var pv := d.cross(e2)
	var det := e1.dot(pv)
	if absf(det) < 0.0000001:
		return false
	var inv := 1.0 / det
	var tv := o - a
	var u := tv.dot(pv) * inv
	if u < -0.0001 or u > 1.0001:
		return false
	var qv := tv.cross(e1)
	var v := d.dot(qv) * inv
	if v < -0.0001 or u + v > 1.0001:
		return false
	var t := e2.dot(qv) * inv
	return t > 0.0005 and t < 0.9995


func _ray_aabb(o: Vector3, d: Vector3, mn: Vector3, mx: Vector3) -> bool:
	var tmin := 0.0
	var tmax := 1.0
	for axis in 3:
		var oa: float = o[axis]
		var da: float = d[axis]
		if absf(da) < 0.0000001:
			if oa < mn[axis] or oa > mx[axis]:
				return false
		else:
			var t1: float = (mn[axis] - oa) / da
			var t2: float = (mx[axis] - oa) / da
			if t1 > t2:
				var tmp := t1
				t1 = t2
				t2 = tmp
			tmin = maxf(tmin, t1)
			tmax = minf(tmax, t2)
			if tmin > tmax:
				return false
	return true


func _tri_count_block(o: Vector3, target: Vector3, insts: Array) -> int:
	var d := target - o
	var hits := 0
	for inst: Dictionary in insts:
		if not _ray_aabb(o, d, inst.mn, inst.mx):
			continue
		for tri: Array in inst.tris:
			if _ray_tri(o, d, tri[0], tri[1], tri[2]):
				hits += 1
	return hits


func _max_basis_diff(a: Basis, b: Basis) -> float:
	var worst := 0.0
	for col in 3:
		worst = maxf(worst, (a[col] - b[col]).length())
	return worst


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
	var world: MeadowWorld = game.world as MeadowWorld
	_check(island.id == "meadow", "the probe is in the Meadow hub (island=%s)" % island.id)
	var stars := world.find_child("FarGateWaystars", false, false) as MultiMeshInstance3D
	_check(stars != null and stars.multimesh != null, "FarGateWaystars exists under game.world")
	var bridge := world.get_node_or_null("PondBridge") as Node3D
	_check(bridge != null, "The Meadow scene carries PondBridge")
	_star_checks(world, island, stars, bridge)
	await _frame_checks(world, island, bridge)
	print("AUD376_FAR_CHECK_DONE checks=%d errors=%d" % [checks, errors])
	_complete()


func _star_checks(world: MeadowWorld, island: Node3D, stars: MultiMeshInstance3D, bridge: Node3D) -> void:
	var cols: Array = []
	var stack: Array = [game]
	var col_boxes := {}
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		if cur is CollisionShape3D:
			var cs := cur as CollisionShape3D
			var info := _shape_aabb(cs)
			if not info.is_empty():
				var sz: Vector3 = (info[1] as Vector3) - (info[0] as Vector3)
				if sz.x < 40.0 and sz.z < 40.0 and sz.y < 12.0:
					cols.append({"mn": info[0], "mx": info[1], "kind": info[2], "owner": info[3], "layer": info[4],
						"shape": cs.shape, "inv": cs.global_transform.affine_inverse()})
					var key := String(info[3])
					if not col_boxes.has(key):
						col_boxes[key] = [info[0], info[1]]
		for ch in cur.get_children():
			stack.append(ch)
	print("AUD376_COLLIDERS scanned=%d" % cols.size())

	# Existing far gate pieces must still stand unchanged.
	var threshold := game.get_tree().get_nodes_in_group("bridge_threshold")
	var arch_group := game.get_tree().get_nodes_in_group("bridge_arch")
	var crest := world.find_child("BridgeCrestOrb", true, false) as Node3D
	var gate_beam := world.find_child("BridgeGateBeam", true, false) as Node3D
	var arch_lantern := world.find_child("BridgeArchLantern", true, false) as Node3D
	var arch_light := world.find_child("BridgeArchLight", true, false) as Light3D
	var threshold_node := world.find_child("BridgeThreshold347", true, false) as Node3D
	var bridge_lantern := world.find_child("BridgeLantern", true, false) as Node3D
	var zone_lantern := game.find_child("ZoneLantern", true, false) as Node3D
	var arch: Vector3 = world.arch_point()
	var gate_ground: float = float(world.height_at(arch.x, arch.z))
	_check(crest != null and gate_beam != null and arch_lantern != null and arch_light != null and threshold_node != null and bridge_lantern != null and zone_lantern != null,
		"existing far gate pieces still exist (crest orb, gate beam, arch lantern/light, threshold, bridge lantern, zone lantern)")
	_check(threshold.size() >= 10 and arch_group.size() >= 20,
		"existing bridge threshold and arch groups keep their pieces (threshold %d, arch %d)" % [threshold.size(), arch_group.size()])
	if crest != null and gate_beam != null:
		_check(crest.global_position.distance_to(Vector3(-17.4375, 5.567325, 1.9549)) < 0.01
			and gate_beam.global_position.distance_to(Vector3(-17.4375, 2.617325, 1.9549)) < 0.01,
			"gate crest orb and beam stay at their measured positions")
	var deck := world.get_node_or_null("PondBridgeDeck") as StaticBody3D
	var deck_shape := deck.get_child(0) as CollisionShape3D if deck != null and deck.get_child_count() > 0 else null
	var deck_box := deck_shape.shape as BoxShape3D if deck_shape != null else null
	_check(deck_box != null and deck_box.size.is_equal_approx(Vector3(8.2, 0.18, 3.36))
		and deck.position.is_equal_approx(PondBridgeFrame.CENTRE + Vector3(0.0, -0.08, 0.0)),
		"the deck collider is unchanged (8.2 x 0.18 x 3.36 at the bridge centre)")

	if stars == null or stars.multimesh == null or stars.multimesh.mesh == null:
		return
	var mm := stars.multimesh
	_check(mm.instance_count == SPOTS.size(), "FarGateWaystars has %d instances (got %d)" % [SPOTS.size(), mm.instance_count])
	_check(mm.mesh.get_surface_count() == 1, "far-gate-waystar.glb has one surface")
	_check(not mm.use_colors, "FarGateWaystars takes its colours from vertex colours")
	_check(stars.material_override is StandardMaterial3D, "FarGateWaystars uses the runtime vertex-colour material")
	if stars.material_override is StandardMaterial3D:
		var mat := stars.material_override as StandardMaterial3D
		_check(mat.vertex_color_use_as_albedo and mat.albedo_color == Color.WHITE, "waystar material reads vertex colours as albedo")
		_check(absf(mat.roughness - 0.88) < 0.001 and absf(mat.metallic_specular - 0.10) < 0.001
			and mat.rim_enabled and absf(mat.rim - 0.10) < 0.001 and absf(mat.rim_tint - 0.40) < 0.001,
			"waystar material matches the zone look-pass material (roughness 0.88, spec 0.10, rim 0.10/0.40)")
	_check(stars.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, "FarGateWaystars casts no shadow")
	_check(stars.get_child_count() == 0, "FarGateWaystars has no child nodes (%d)" % stars.get_child_count())
	var bodies := stars.find_children("*", "CollisionShape3D", true, false).size()
	var areas := stars.find_children("*", "Area3D", true, false).size()
	var zaps := stars.find_children("*", "ZapTarget", true, false).size()
	var lights := stars.find_children("*", "Light3D", true, false).size()
	var scripts := 1 if stars.get_script() != null else 0
	_check(bodies == 0 and areas == 0 and zaps == 0 and lights == 0 and scripts == 0,
		"FarGateWaystars adds no collider, Area3D, ZapTarget, light or script")

	var arrays := mm.mesh.surface_get_arrays(0)
	var cols_arr = arrays[Mesh.ARRAY_COLOR]
	_check(cols_arr != null and cols_arr.size() > 0, "far-gate-waystar.glb carries vertex colours")
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var idx: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	var foot := 0.0
	var top := -1.0e9
	var bottom := 1.0e9
	var lmn := Vector3(1e9, 1e9, 1e9)
	var lmx := Vector3(-1e9, -1e9, -1e9)
	var local_verts: Array[Vector3] = []
	for v in verts:
		local_verts.append(v)
		foot = maxf(foot, Vector2(v.x, v.z).length())
		top = maxf(top, v.y)
		bottom = minf(bottom, v.y)
		lmn = Vector3(minf(lmn.x, v.x), minf(lmn.y, v.y), minf(lmn.z, v.z))
		lmx = Vector3(maxf(lmx.x, v.x), maxf(lmx.y, v.y), maxf(lmx.z, v.z))
	print("AUD376_MESH verts=%d tris=%d colours=%d local_bb=[%s..%s] foot_radius=%.4f top=%.4f bottom=%.4f" % [
		verts.size(), idx.size() / 3, cols_arr.size() if cols_arr != null else 0, _v(lmn, 4), _v(lmx, 4), foot, top, bottom])
	_check(verts.size() > 0 and idx.size() > 0 and cols_arr != null and cols_arr.size() == verts.size(),
		"the GLB mesh has vertices, indices and matching per-vertex colours")
	_check(absf(foot - 0.27) < 0.005 and absf(bottom - -0.06) < 0.002,
		"the authored mesh is 0.27 m radius with its foot 0.06 m below the origin (foot %.3f, bottom %.3f)" % [foot, bottom])

	# Other pieces.
	var fun = island.get("fun_pass")
	var pickups: Array[Vector3] = []
	var pads: Array[Vector3] = []
	var pots: Array[Vector3] = []
	var puffs: Array[Vector3] = []
	if fun != null:
		for p in fun.pickups:
			if p is Dictionary:
				var b = p.get("base")
				if b is Vector3:
					pickups.append(b)
			elif p is Node3D:
				pickups.append((p as Node3D).global_position)
		for p in fun.pads:
			var n = p.get("node") if p is Dictionary else p
			if n is Node3D:
				pads.append((n as Node3D).global_position)
		for p in fun.pots:
			var n2 = p.get("node")
			if n2 is Node3D:
				pots.append((n2 as Node3D).global_position)
		for p in fun.puffs:
			var n3 = p.get("node")
			if n3 is Node3D:
				puffs.append((n3 as Node3D).global_position)
	var finds: Array = []
	for fnm in ["MeadowFoundStone", "MarketFoundDrop"]:
		var fn: Node = game.find_child(fnm, true, false)
		if fn == null:
			fn = world.find_child(fnm, true, false)
		if fn is Node3D:
			finds.append({"name": fnm, "pos": (fn as Node3D).global_position})
	var finds_raw = island.get("finds")
	if finds_raw != null:
		for f in finds_raw:
			if f is Node3D:
				finds.append({"name": String((f as Node3D).name), "pos": (f as Node3D).global_position})
	var portals: Array[Vector3] = []
	for portal in island.get("portals"):
		if portal is Node3D:
			portals.append((portal as Node3D).global_position)
	var stall_centres: Array[Vector3] = []
	for spec: Dictionary in VillageStalls.STALLS:
		var at: Vector2 = spec.at
		stall_centres.append(Vector3(at.x, float(world.height_at(at.x, at.y)) + 1.2, at.y))
	var lantern = game.find_child("ReturnLantern", true, false) as Node3D
	var sun_gate = world.find_child("MeadowSunGate", true, false) as Node3D
	var moon_market = game.find_child("MoonMarket", true, false) as Node3D
	var lantern_pos: Vector3 = lantern.global_position if lantern != null else Vector3(-8.5, 0, 10.5)
	var sun_pos: Vector3 = sun_gate.global_position if sun_gate != null else Vector3(0.55, -0.85, 14.2)
	var moon_pos: Vector3 = moon_market.global_position if moon_market != null else Vector3(11.0, -0.489, 10.0)
	var bridge_lamp := Vector2(-17.6, 2.8)
	var path_lanterns: Array[Vector2] = []
	for lnm in ["PathLantern5", "PathLantern6"]:
		var pn := world.find_child(lnm, true, false) as Node3D
		if pn != null:
			path_lanterns.append(Vector2(pn.global_position.x, pn.global_position.z))
	print("AUD376_PIECES pickups=%d pads=%d pots=%d puffs=%d finds=%d portals=%d stalls=%d path_lanterns=%d" % [
		pickups.size(), pads.size(), pots.size(), puffs.size(), finds.size(), portals.size(), stall_centres.size(), path_lanterns.size()])
	var world_children := world.get_child_count()
	var world_mm := world.find_children("*", "MultiMeshInstance3D", true, false).size()
	var collider_total := cols.size() + 1
	print("AUD376_SCOPE world_children=%d multimeshes=%d colliders_total=%d pickups=%d pads=%d pots=%d puffs=%d finds=%d portals=%d" % [
		world_children, world_mm, collider_total, pickups.size(), pads.size(), pots.size(), puffs.size(), finds.size(), portals.size()])
	_check(world_children == 494, "world children 494 = 374 tree 493 plus the one FarGateWaystars node (got %d)" % world_children)
	_check(world_mm == 14, "MultiMeshes 14 = 374 tree 13 plus the one FarGateWaystars MultiMesh (got %d)" % world_mm)
	_check(collider_total == 231, "world colliders 231 = baseline 231, no collider added (got %d)" % collider_total)
	_check(pickups.size() == 40 and pads.size() == 3 and pots.size() == 3 and puffs.size() == 2 and finds.size() == 2 and portals.size() == 6 and stall_centres.size() == 4,
		"pickups (40), pads (3), pots (3), puffs (2), finds (2), portals (6) and stalls (4) match the baseline")

	var along := Vector3(PondBridgeFrame.ALONG.x, 0.0, PondBridgeFrame.ALONG.y)
	var across := Vector3(along.z, 0.0, -along.x)
	var post_a: Vector2 = Vector2(arch.x, arch.z) + Vector2(across.x, across.z) * 2.45
	var post_b: Vector2 = Vector2(arch.x, arch.z) - Vector2(across.x, across.z) * 2.45

	var matches := 0
	var seed_ok := 0
	var seed_worst := 0.0
	var wrong_ok := 0
	var wrong_worst := 1.0e9
	var wr_seed_ok := 0
	var wr_seed_worst := 1.0e9
	var ground_gap_min := 1.0e9
	var ground_gap_max := -1.0e9
	var origin_err_max := 0.0
	var path_min := 1.0e9
	var path_min_label := ""
	var path_under := 0
	var band_verts := 0
	var band_min := 1.0e9
	var band_under := 0
	var corridor_bad := 0
	var corridor_across_min := 1.0e9
	var corridor_verts := 0
	var post_min := 1.0e9
	var col_inside := 0
	var col_labels := {}
	var col_gap_min := 1.0e9
	var col_gap_label := ""
	var col_gap_i := -1
	var pad_min := 1.0e9
	var pad_i := -1
	var pick2d_min := 1.0e9
	var pick2d_label := ""
	var pick3d_min := 1.0e9
	var pick3d_label := ""
	var find_min := 1.0e9
	var find_label := ""
	var portal_min := 1.0e9
	var zone_box_min := 1.0e9
	var bridge_lantern_box_min := 1.0e9
	var puff_box_min := 1.0e9
	var bridge_lamp_min := 1.0e9
	var path_lantern_min := 1.0e9
	var hub_min := 1.0e9
	var hub_label := ""
	var spacing_min := 1.0e9
	var spacing_pair := ""
	var origin_pts: Array[Vector3] = []
	var insts_tris: Array = []
	var all_star_verts: Array[Vector3] = []
	var rng_good := RandomNumberGenerator.new()
	rng_good.seed = STAR_SEED
	var rng_wrong := RandomNumberGenerator.new()
	rng_wrong.seed = STAR_SEED
	var rng_wrseed := RandomNumberGenerator.new()
	rng_wrseed.seed = WRONG_SEED

	for i in mm.instance_count:
		var xf := mm.get_instance_transform(i)
		var px := xf.origin.x
		var pz := xf.origin.z
		var sc := xf.basis.get_scale().x
		var foot_w := foot * sc
		origin_pts.append(xf.origin)
		var spot: Array = SPOTS[i]
		if Vector2(px - float(spot[0]), pz - float(spot[1])).length() < 0.01 and absf(sc - float(spot[2])) < 0.001:
			matches += 1
		var expect_y: float = float(world.height_at(px, pz)) - 0.015
		origin_err_max = maxf(origin_err_max, absf(xf.origin.y - expect_y))
		# Correct draw order: yaw first, then Y scale.
		var yaw_g: float = rng_good.randf() * TAU
		var ysf_g: float = rng_good.randf_range(0.94, 1.06)
		var basis_g := Basis(Vector3.UP, yaw_g).scaled(Vector3(sc, sc * ysf_g, sc))
		var origin_g := Vector3(px, expect_y, pz)
		var err_g := maxf(_max_basis_diff(xf.basis, basis_g), xf.origin.distance_to(origin_g))
		seed_worst = maxf(seed_worst, err_g)
		if err_g < 0.0005:
			seed_ok += 1
		# Reverse control: Y scale first, then yaw, same seed.
		var ysf_w: float = rng_wrong.randf_range(0.94, 1.06)
		var yaw_w: float = rng_wrong.randf() * TAU
		var basis_w := Basis(Vector3.UP, yaw_w).scaled(Vector3(sc, sc * ysf_w, sc))
		var err_w := maxf(_max_basis_diff(xf.basis, basis_w), xf.origin.distance_to(origin_g))
		wrong_worst = minf(wrong_worst, err_w)
		if err_w < 0.0005:
			wrong_ok += 1
		# Wrong-seed control: seed 0x3762, same draw order.
		var yaw_s: float = rng_wrseed.randf() * TAU
		var ysf_s: float = rng_wrseed.randf_range(0.94, 1.06)
		var basis_s := Basis(Vector3.UP, yaw_s).scaled(Vector3(sc, sc * ysf_s, sc))
		var err_s := maxf(_max_basis_diff(xf.basis, basis_s), xf.origin.distance_to(origin_g))
		wr_seed_worst = minf(wr_seed_worst, err_s)
		if err_s < 0.0005:
			wr_seed_ok += 1
		for j in range(i):
			var sep := Vector2(px, pz).distance_to(Vector2(origin_pts[j].x, origin_pts[j].z))
			if sep < spacing_min:
				spacing_min = sep
				spacing_pair = "i%d-i%d" % [j, i]

		var w_verts: Array[Vector3] = []
		var imn := Vector3(1e9, 1e9, 1e9)
		var imx := Vector3(-1e9, -1e9, -1e9)
		for v in local_verts:
			var wv: Vector3 = xf * v
			w_verts.append(wv)
			all_star_verts.append(wv)
			imn = Vector3(minf(imn.x, wv.x), minf(imn.y, wv.y), minf(imn.z, wv.z))
			imx = Vector3(maxf(imx.x, wv.x), maxf(imx.y, wv.y), maxf(imx.z, wv.z))
			if v.y <= bottom + 0.0005:
				var gap := wv.y - float(world.height_at(wv.x, wv.z))
				ground_gap_min = minf(ground_gap_min, gap)
				ground_gap_max = maxf(ground_gap_max, gap)
			var pd := _path_dist(wv.x, wv.z)
			if float(pd[0]) < path_min:
				path_min = float(pd[0])
				path_min_label = "%s i%d at (%s)" % [str(pd[1]), i, _v(wv, 2)]
			if float(pd[0]) < PATH_CLEAR:
				path_under += 1
			if wv.y >= xf.origin.y - 0.01 and wv.y <= xf.origin.y + 3.0:
				band_verts += 1
				band_min = minf(band_min, float(pd[0]))
				if float(pd[0]) < PATH_CLEAR:
					band_under += 1
			var rel := wv - arch
			var la := rel.dot(along)
			var lc := absf(rel.dot(across))
			if la >= -8.0 and la <= 2.6:
				corridor_verts += 1
				corridor_across_min = minf(corridor_across_min, lc)
				if lc <= GATE_HALF:
					corridor_bad += 1
			var d_post := minf(Vector2(wv.x, wv.z).distance_to(post_a), Vector2(wv.x, wv.z).distance_to(post_b))
			post_min = minf(post_min, d_post)
		for col: Dictionary in cols:
			if _aabb_aabb_dist(imn, imx, col.mn, col.mx) > 12.0:
				continue
			var clabel := "%s:%s" % [col.owner, col.kind]
			for wv in w_verts:
				var dcol := _col_dist(wv, col)
				if dcol < 0.0:
					col_inside += 1
					col_labels[clabel] = true
				if dcol < col_gap_min:
					col_gap_min = dcol
					col_gap_label = clabel
					col_gap_i = i
		var tris: Array = []
		for k in range(0, idx.size(), 3):
			tris.append([w_verts[idx[k]], w_verts[idx[k + 1]], w_verts[idx[k + 2]]])
		insts_tris.append({"mn": imn, "mx": imx, "tris": tris})
		for p in pads:
			var bed: float = Vector2(px, pz).distance_to(Vector2(p.x, p.z)) - foot_w - PAD_BED
			if bed < pad_min:
				pad_min = bed
				pad_i = i
		for j in pickups.size():
			var pk: float = Vector2(px, pz).distance_to(Vector2(pickups[j].x, pickups[j].z)) - foot_w - PICKUP_R
			if pk < pick2d_min:
				pick2d_min = pk
				pick2d_label = "pickup%d base_y=%.2f" % [j, pickups[j].y]
			var p3 := Vector3(pickups[j].x, pickups[j].y + 0.45, pickups[j].z)
			for wv in w_verts:
				var d3 := wv.distance_to(p3)
				if d3 < pick3d_min:
					pick3d_min = d3
					pick3d_label = "pickup%d" % j
		for f: Dictionary in finds:
			var fp: Vector3 = f.pos
			var fd: float = Vector2(px, pz).distance_to(Vector2(fp.x, fp.z)) - foot_w
			if fd < find_min:
				find_min = fd
				find_label = str(f.name)
		var d_portal := 1.0e9
		for portal in portals:
			d_portal = minf(d_portal, Vector2(px, pz).distance_to(Vector2(portal.x, portal.z)))
		portal_min = minf(portal_min, d_portal - foot_w)
		for key in ["ZoneLantern", "BridgeLantern", "SqueakPuff0"]:
			for ck in col_boxes.keys():
				if not String(ck).contains(key):
					continue
				var bx: Array = col_boxes[ck]
				var dbox: float = _aabb_overlap_xz_dist(px, pz, foot_w, bx[0], bx[1])
				if key == "ZoneLantern":
					zone_box_min = minf(zone_box_min, dbox)
				elif key == "BridgeLantern":
					bridge_lantern_box_min = minf(bridge_lantern_box_min, dbox)
				else:
					puff_box_min = minf(puff_box_min, dbox)
		bridge_lamp_min = minf(bridge_lamp_min, Vector2(px, pz).distance_to(bridge_lamp) - foot_w)
		for lp in path_lanterns:
			path_lantern_min = minf(path_lantern_min, Vector2(px, pz).distance_to(lp) - foot_w - 0.12)
		var candidates: Array = [
			[Vector2(px, pz).distance_to(Vector2(lantern_pos.x, lantern_pos.z)) - foot_w, "dark_lantern"],
			[Vector2(px, pz).distance_to(Vector2(sun_pos.x, sun_pos.z)) - 3.0 - foot_w, "sun_gate"],
			[Vector2(px, pz).distance_to(Vector2(moon_pos.x, moon_pos.z)) - 1.0 - foot_w, "moon_market"],
		]
		for st_i in stall_centres.size():
			candidates.append([Vector2(px, pz).distance_to(Vector2(stall_centres[st_i].x, stall_centres[st_i].z)) - 2.0 - foot_w, "stall%d" % st_i])
		for p in pots:
			candidates.append([Vector2(px, pz).distance_to(Vector2(p.x, p.z)) - foot_w - 0.35, "pot"])
		for p in puffs:
			candidates.append([Vector2(px, pz).distance_to(Vector2(p.x, p.z)) - foot_w - 0.35, "puff"])
		for hc: Array in candidates:
			if float(hc[0]) < hub_min:
				hub_min = float(hc[0])
				hub_label = str(hc[1])

	print("AUD376_RNG seed=0x%x order=yaw_then_Y_scale correct=%d/%d max_err=%.6f reverse=%d/%d min_err=%.4f wrongseed=%d/%d min_err=%.4f" % [
		STAR_SEED, seed_ok, SPOTS.size(), seed_worst, wrong_ok, SPOTS.size(), wrong_worst, wr_seed_ok, SPOTS.size(), wr_seed_worst])
	print("AUD376_SPOTS placed=%d spacing_min=%.3f(%s)" % [matches, spacing_min, spacing_pair])
	print("AUD376_GROUND gap_min=%.4f gap_max=%.4f origin_err_max=%.5f" % [ground_gap_min, ground_gap_max, origin_err_max])
	print("AUD376_PATH all_vertex_min=%.4f(%s) under1.25=%d verts=%d band_verts=%d band_min=%.4f band_under1.25=%d" % [
		path_min, path_min_label, path_under, all_star_verts.size(), band_verts, band_min, band_under])
	print("AUD376_CORRIDOR verts_in_range=%d across_min=%.3f bad=%d half_width=%.3f gate_post_2d_min=%.3f" % [
		corridor_verts, corridor_across_min, corridor_bad, GATE_HALF, post_min])
	print("AUD376_COL verts_inside=%d nearest=%.3f(%s i%d) labels=%s scanned=%d" % [col_inside, col_gap_min, col_gap_label, col_gap_i, str(col_labels.keys()), cols.size()])
	print("AUD376_CLEAR pad_bed=%.3f(i%d) pickup_2d=%.3f(%s) pickup_3d=%.3f(%s) find=%.3f(%s) portal=%.3f zone_box=%.3f bridge_lantern_box=%.3f puff_box=%.3f bridge_lamp=%.3f path_lantern=%.3f hub_min=%.3f(%s)" % [
		pad_min, pad_i, pick2d_min, pick2d_label, pick3d_min, pick3d_label, find_min, find_label, portal_min,
		zone_box_min, bridge_lantern_box_min, puff_box_min, bridge_lamp_min, path_lantern_min, hub_min, hub_label])

	_check(matches == SPOTS.size(), "all %d waystars stand at their fixed spots and scales (%d matched)" % [SPOTS.size(), matches])
	_check(seed_ok == SPOTS.size(), "seed 0x3761 with yaw-then-Y-scale draw order reproduces all %d MultiMesh transforms (%d matched, worst error %.6f)" % [SPOTS.size(), seed_ok, seed_worst])
	_check(wrong_ok == 0, "the reverse Y-scale-then-yaw draw order does not reproduce the transforms (%d/%d matched, closest error %.4f)" % [wrong_ok, SPOTS.size(), wrong_worst])
	_check(wr_seed_ok == 0, "wrong seed 0x3762 with the correct draw order does not reproduce the transforms (%d/%d matched, closest error %.4f)" % [wr_seed_ok, SPOTS.size(), wr_seed_worst])
	_check(ground_gap_max <= 0.02 and ground_gap_min >= -0.20 and origin_err_max < 0.0005,
		"every foot vertex meets the terrain without floating (bottom gap %.4f..%.4f m, origin error %.5f)" % [ground_gap_min, ground_gap_max, origin_err_max])
	_check(path_under == 0 and path_min >= PATH_CLEAR, "every waystar vertex is at least 1.25 m from the real PATHS centreline (nearest %.3f m at %s, %d under 1.25)" % [path_min, path_min_label, path_under])
	_check(band_verts > 0 and band_under == 0 and band_min >= PATH_CLEAR, "every waystar vertex in the 0-3 m walking band clears the real PATHS centreline by 1.25 m (%d vertices, nearest %.3f m)" % [band_verts, band_min])
	_check(corridor_bad == 0 and corridor_across_min > GATE_HALF, "no waystar vertex enters the 2.15 m gateway corridor (nearest across %.3f m over %d vertices in range)" % [corridor_across_min, corridor_verts])
	_check(post_min > 0.40, "every waystar vertex clears the two gate post foot centres (nearest 2D %.3f m, post base radius 0.40 m)" % post_min)
	_check(col_inside == 0, "no waystar vertex is inside any existing collider shape (nearest %.3f m from %s, %d vertices inside)" % [col_gap_min, col_gap_label, col_inside])
	_check(pad_min > 0.0, "every waystar is outside every 1.6 m pad bed (nearest gap %.3f m, i%d)" % [pad_min, pad_i])
	_check(pick2d_min > 0.0 and pick3d_min > PICKUP_R and find_min > 0.0,
		"every waystar clears every pickup and find (2D footprint edge %.3f m to %s; 3D %.3f m to %s; find %.3f m to %s)" % [pick2d_min, pick2d_label, pick3d_min, pick3d_label, find_min, find_label])
	_check(portal_min > 1.0 and zone_box_min > 0.0 and bridge_lantern_box_min > 0.0 and puff_box_min > 0.0 and bridge_lamp_min > 0.0 and path_lantern_min > 0.0 and hub_min > 0.0,
		"every waystar clears the portal, ZoneLantern box, BridgeLantern box, puff box, bridge lamp, path lanterns and hub pieces (nearest hub piece %.3f m to %s)" % [hub_min, hub_label])
	_check(spacing_min >= 0.8, "the waystar instances do not overlap each other (closest centres %.3f m, %s)" % [spacing_min, spacing_pair])

	_framing_data = {
		"world": world, "stars": stars, "insts": insts_tris, "all_verts": all_star_verts,
		"crest": crest, "gate_beam": gate_beam, "arch_lantern": arch_lantern,
		"arch": arch, "gate_ground": gate_ground,
	}


var _framing_data: Dictionary = {}


func _frame_checks(world: MeadowWorld, island: Node3D, bridge: Node3D) -> void:
	if bridge == null or _framing_data.is_empty():
		return
	var along := Vector3(PondBridgeFrame.ALONG.x, 0.0, PondBridgeFrame.ALONG.y)
	var across := Vector3(along.z, 0.0, -along.x)
	var arch: Vector3 = _framing_data.arch
	var ground: float = _framing_data.gate_ground
	var near_at: Vector3 = PondBridgeFrame.CENTRE + along * 6.95
	var insts: Array = _framing_data.insts
	var all_verts: Array = _framing_data.all_verts
	explorer.third_person = true
	explorer.set_active(true)
	var stands := [["arrival", 12.0], ["approach", 8.6]]
	for st: Array in stands:
		var stand_name: String = str(st[0])
		var at: Vector3 = PondBridgeFrame.CENTRE + along * float(st[1])
		explorer.global_position = Vector3(at.x, float(world.height_at(at.x, at.z)) + 0.12, at.z)
		explorer.velocity = Vector3.ZERO
		_aim_at(Vector3(arch.x, ground + 2.35, arch.z))
		await _seconds(0.8)
		explorer.camera.make_current()
		await _frames(12)
		var cam: Camera3D = explorer.camera
		var in_frustum := 0
		var inst_in := 0
		var sx0 := 1.0e9
		var sx1 := -1.0e9
		var sy0 := 1.0e9
		var sy1 := -1.0e9
		for wv: Vector3 in all_verts:
			if cam.is_position_in_frustum(wv):
				in_frustum += 1
				var sp := cam.unproject_position(wv)
				sx0 = minf(sx0, sp.x)
				sx1 = maxf(sx1, sp.x)
				sy0 = minf(sy0, sp.y)
				sy1 = maxf(sy1, sp.y)
		for inst: Dictionary in insts:
			var c: Vector3 = ((inst.mn as Vector3) + (inst.mx as Vector3)) * 0.5
			if cam.is_position_in_frustum(c):
				inst_in += 1
		# Gate target points that must stay in frame and unblocked.
		var targets: Array = []
		targets.append(["post_left_head", Vector3(arch.x, arch.z, 0.0) + Vector3.ZERO])
		targets.clear()
		for side: float in [-1.0, 1.0]:
			var foot: Vector3 = arch + across * (2.45 * side)
			foot.y = float(world.height_at(foot.x, foot.z))
			targets.append(["post_head_%d" % int(side), foot + Vector3(0, 4.35, 0)])
			targets.append(["post_base_%d" % int(side), foot + Vector3(0, 0.6, 0)])
		targets.append(["beam_centre", Vector3(arch.x, ground + 4.25, arch.z)])
		targets.append(["beam_left", Vector3(arch.x, ground + 4.25, arch.z) + across * 2.6])
		targets.append(["beam_right", Vector3(arch.x, ground + 4.25, arch.z) - across * 2.6])
		targets.append(["banner_centre", Vector3(arch.x, ground + 3.55, arch.z)])
		targets.append(["banner_left", Vector3(arch.x, ground + 3.55, arch.z) + across * 1.9])
		targets.append(["banner_right", Vector3(arch.x, ground + 3.55, arch.z) - across * 1.9])
		var crest_n := _framing_data.crest as Node3D
		if crest_n != null:
			targets.append(["crest_orb", crest_n.global_position])
		targets.append(["crest_flag_left", Vector3(arch.x, ground + 6.30, arch.z) + across * 0.62])
		targets.append(["crest_flag_right", Vector3(arch.x, ground + 6.30, arch.z) - across * 0.62])
		targets.append(["arch_lantern", Vector3(arch.x, ground + 2.77, arch.z)])
		targets.append(["threshold_left", near_at - across * 2.45 + Vector3(0, float(world.height_at(near_at.x, near_at.z)) + 2.4, 0)])
		targets.append(["threshold_right", near_at + across * 2.45 + Vector3(0, float(world.height_at(near_at.x, near_at.z)) + 2.4, 0)])
		var in_frame := 0
		var blocked: Array = []
		for t: Array in targets:
			var tp: Vector3 = t[1]
			if cam.is_position_in_frustum(tp):
				in_frame += 1
			var hits := _tri_count_block(cam.global_position, tp, insts)
			if hits > 0:
				blocked.append("%s(%d)" % [str(t[0]), hits])
		print("AUD376_FRAME stand=%s child_path=%s cam=%s waystar_verts_in_frustum=%d/%d instances_in_frustum=%d/%d screen=[%.1f..%.1f]x[%.1f..%.1f] gate_targets=%d in_frame=%d blocked=%d list=%s" % [
			stand_name, str(Vector2(at.x, at.z)), _v(cam.global_position), in_frustum, all_verts.size(), inst_in, insts.size(),
			sx0, sx1, sy0, sy1, targets.size(), in_frame, blocked.size(), str(blocked)])
		_check(in_frame == targets.size(), "%s: all %d gate targets are inside the chase camera frame (%d)" % [stand_name, targets.size(), in_frame])
		_check(blocked.is_empty(), "%s: the waystars block none of the gate targets (%d of %d blocked)" % [stand_name, blocked.size(), targets.size()])
		_check(in_frustum > 0, "%s: at least one waystar is in frame (%d/%d vertices, %d/%d instances)" % [stand_name, in_frustum, all_verts.size(), inst_in, insts.size()])
