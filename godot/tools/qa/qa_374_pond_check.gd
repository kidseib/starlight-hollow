extends "res://tools/qa/qa_base.gd"

## Piece 374: Pond bridge look pass checks (not a suite entry).
## Measures the new PondMoonLilies family and the existing Pond bridge zone:
##   - PondMoonLilies node, one surface, vertex colours, shared material, no shadow,
##     no collider / Area3D / ZapTarget / light / script
##   - mesh bounds, height, footprint radius, 14 fixed spots, seed 0x3741 RNG
##     reproduction (yaw then Y scale) and wrong draw order
##   - water contact: origin at WATER_LEVEL + 0.03 (water top), mesh bottom at
##     water top, terrain well below the water at every spot, inside the pond
##     water ellipse
##   - every lily vertex against the real MeadowWorld.PATHS polylines (8 routes,
##     bowed segments), all vertices (all are low) at least 1.25 m away
##   - every lily vertex against the authored PondBridge body bounds in the
##     bridge's own frame, and against the deck/ramp/parapet corridor
##   - every lily vertex against every existing collider box (0 inside)
##   - every instance against pads (1.6 m bed), 40 pickups, finds, portals, dark
##     lantern, bridge lamp, bell, stone circle, stalls, Sun Gate, MoonMarket
##   - the existing bridge still reads: 7 surfaces visible, threshold mouth,
##     crest orb and gate beam present, unchanged deck collider
##   - arrival framing and occlusion: lilies in the arrival camera frame, and
##     the lilies block 0 of the bridge / pickup / pad / portal / find / path
##     targets from the arrival chase camera
##   - the fixed windowed dump scope (world children, MultiMeshes, colliders,
##     pickups, finds, other zones) is measured by qa_374_dump.gd; this probe
##     records the node counts and the bridge node for the record
##
##   qa.ps1 -Out build/qa/374-pond-check -Scenario tools/qa/qa_374_pond_check.gd

const SPOTS := [
	[-18.7, 8.9, 0.96], [-19.6, 7.1, 0.98], [-17.8, 8.0, 1.04], [-16.9, 8.9, 0.94],
	[-17.8, 9.8, 1.02], [-19.6, 9.8, 1.10], [-16.0, 9.8, 1.12], [-16.9, 10.7, 0.96],
	[-15.1, 10.7, 1.08], [-17.8, 11.6, 1.00], [-16.0, 11.6, 0.92], [-14.2, 11.6, 1.04],
	[-16.9, 12.5, 0.96], [-15.1, 12.5, 1.02],
]
const LILY_SEED := 0x3741
const WATER_TOP := -1.72 + 0.03
const POND_C := Vector2(-16.0, 8.0)
const POND_RX := 7.0
const POND_RZ := 5.18
const PATH_CLEAR := 1.25
const PAD_BED := 1.6
const PAD_RADIUS := 0.66
const PICKUP_R := 0.45
const STONE_CIRCLE := Vector2(-13.0, 20.0)
const STONE_RADIUS := 3.8
const ARRIVAL_AHEAD := 12.0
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


## Exact signed distance to a collider shape in its own local frame (negative
## inside). Boxes are true OBB tests, not world-AABB approximations.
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


func _tri_count_block_lilies(o: Vector3, target: Vector3, insts: Array) -> int:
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
	var lilies := world.find_child("PondMoonLilies", false, false) as MultiMeshInstance3D
	_check(lilies != null and lilies.multimesh != null, "PondMoonLilies exists under game.world")
	var bridge := world.get_node_or_null("PondBridge") as Node3D
	_check(bridge != null, "The Meadow scene carries PondBridge")
	_lily_checks(world, island, lilies, bridge)
	await _frame_checks(world, island, bridge, lilies)
	print("AUD374_CHECK_DONE checks=%d errors=%d" % [checks, errors])
	_complete()


func _lily_checks(world: MeadowWorld, island: Node3D, lilies: MultiMeshInstance3D, bridge: Node3D) -> void:
	var cols: Array = []
	var stack: Array = [game]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		if cur is CollisionShape3D:
			var info := _shape_aabb(cur as CollisionShape3D)
			if not info.is_empty():
				var sz: Vector3 = (info[1] as Vector3) - (info[0] as Vector3)
				if sz.x < 40.0 and sz.z < 40.0 and sz.y < 12.0:
					var cshape := cur as CollisionShape3D
					cols.append({"mn": info[0], "mx": info[1], "kind": info[2], "owner": info[3], "layer": info[4],
						"shape": cshape.shape, "inv": cshape.global_transform.affine_inverse()})
		for ch in cur.get_children():
			stack.append(ch)
	print("AUD374_COLLIDERS scanned=%d" % cols.size())

	var bridge_ok := false
	var bridge_local := AABB()
	var bridge_inv := Transform3D.IDENTITY
	if bridge != null:
		var bm: Mesh = null
		var bvisible := 0
		for node in bridge.find_children("*", "MeshInstance3D", true, false):
			var mi := node as MeshInstance3D
			if mi.mesh != null and mi.is_visible_in_tree():
				bvisible += 1
				if bm == null:
					bm = mi.mesh
		var surfaces := bm.get_surface_count() if bm != null else 0
		_check(bvisible >= 1 and surfaces >= 7, "the authored bridge body is still visible with its seven surfaces (%d mesh, %d surfaces)" % [bvisible, surfaces])
		if bm != null:
			var arrays := bm.surface_get_arrays(0)
			bridge_local = bm.get_aabb()
			print("AUD374_BRIDGE node_pos=%s yaw=%.4f local_bb=[%s..%s] surfaces=%d" % [
				_v(bridge.global_position), bridge.rotation.y, _v(bridge_local.position), _v(bridge_local.end), surfaces])
		bridge_inv = bridge.global_transform.affine_inverse()
		bridge_ok = true
	var threshold := game.get_tree().get_nodes_in_group("bridge_threshold")
	var crest := world.find_child("BridgeCrestOrb", true, false) as Node3D
	var gate_beam := world.find_child("BridgeGateBeam", true, false) as Node3D
	_check(threshold.size() >= 10, "the near-bank threshold mouth still stands (%d pieces)" % threshold.size())
	_check(crest != null and gate_beam != null, "the far gate still carries its crest orb and gate beam")
	var deck := world.get_node_or_null("PondBridgeDeck") as StaticBody3D
	var deck_shape := deck.get_child(0) as CollisionShape3D if deck != null and deck.get_child_count() > 0 else null
	var deck_box := deck_shape.shape as BoxShape3D if deck_shape != null else null
	_check(deck_box != null and deck_box.size.is_equal_approx(Vector3(8.2, 0.18, 3.36))
		and deck.position.is_equal_approx(PondBridgeFrame.CENTRE + Vector3(0.0, -0.08, 0.0)),
		"the deck collider is unchanged (8.2 x 0.18 x 3.36 at the bridge centre)")

	if lilies == null or lilies.multimesh == null or lilies.multimesh.mesh == null:
		return
	var mm := lilies.multimesh
	_check(mm.instance_count == SPOTS.size(), "PondMoonLilies has %d instances (got %d)" % [SPOTS.size(), mm.instance_count])
	_check(mm.mesh.get_surface_count() == 1, "pond-moon-lily.glb has one surface")
	_check(not mm.use_colors, "PondMoonLilies takes its colours from vertex colours")
	_check(lilies.material_override is StandardMaterial3D, "PondMoonLilies uses the runtime vertex-colour material")
	if lilies.material_override is StandardMaterial3D:
		var mat := lilies.material_override as StandardMaterial3D
		_check(mat.vertex_color_use_as_albedo and mat.albedo_color == Color.WHITE, "lily material reads vertex colours as albedo")
		_check(absf(mat.roughness - 0.88) < 0.001 and absf(mat.metallic_specular - 0.10) < 0.001
			and mat.rim_enabled and absf(mat.rim - 0.10) < 0.001 and absf(mat.rim_tint - 0.40) < 0.001,
			"lily material matches the zone look-pass material (roughness 0.88, spec 0.10, rim 0.10/0.40)")
	_check(lilies.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, "PondMoonLilies casts no shadow")
	_check(lilies.get_child_count() == 0, "PondMoonLilies has no child nodes (%d)" % lilies.get_child_count())

	var bodies := lilies.find_children("*", "CollisionShape3D", true, false).size()
	var areas := lilies.find_children("*", "Area3D", true, false).size()
	var zaps := lilies.find_children("*", "ZapTarget", true, false).size()
	var lights := lilies.find_children("*", "Light3D", true, false).size()
	var scripts := 1 if lilies.get_script() != null else 0
	_check(bodies == 0 and areas == 0 and zaps == 0 and lights == 0 and scripts == 0,
		"PondMoonLilies adds no collider, Area3D, ZapTarget, light or script")

	var arrays := mm.mesh.surface_get_arrays(0)
	var cols_arr = arrays[Mesh.ARRAY_COLOR]
	_check(cols_arr != null and cols_arr.size() > 0, "pond-moon-lily.glb carries vertex colours")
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
	print("AUD374_LILY_MESH verts=%d tris=%d colours=%d local_bb=[%s..%s] foot_radius=%.4f top=%.4f bottom=%.4f" % [
		verts.size(), idx.size() / 3, cols_arr.size() if cols_arr != null else 0, _v(lmn, 4), _v(lmx, 4), foot, top, bottom])
	_check(verts.size() > 0 and idx.size() > 0 and cols_arr != null and cols_arr.size() == verts.size(),
		"the GLB mesh has vertices, indices and matching per-vertex colours")
	_check(bottom >= -0.001 and bottom <= 0.02, "the lily pad underside is the origin plane (bottom local y %.4f)" % bottom)

	# Bridge body mesh AABB in its own local frame for the body clearance test.
	var bridge_bb := AABB()
	var bridge_bb_ok := false
	if bridge != null:
		var bm: Mesh = null
		for node in bridge.find_children("*", "MeshInstance3D", true, false):
			var mi := node as MeshInstance3D
			if mi.mesh != null and bm == null:
				bm = mi.mesh
		if bm != null:
			bridge_bb = bm.get_aabb()
			bridge_bb_ok = true
			print("AUD374_BRIDGE_MESH_BB local=[%s..%s] size=(%.3f,%.3f,%.3f)" % [
				_v(bridge_bb.position), _v(bridge_bb.end), bridge_bb.size.x, bridge_bb.size.y, bridge_bb.size.z])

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
	var lantern = game.find_child("ReturnLantern", true, false) as Node3D
	var bell = game.find_child("MarketBell", true, false) as Node3D
	var sun_gate = world.find_child("MeadowSunGate", true, false) as Node3D
	var moon_market = game.find_child("MoonMarket", true, false) as Node3D
	var lantern_pos: Vector3 = lantern.global_position if lantern != null else Vector3(-8.5, 0, 10.5)
	var bell_pos: Vector3 = bell.global_position if bell != null else Vector3(5.3, 2.4, 6.2)
	var sun_pos: Vector3 = sun_gate.global_position if sun_gate != null else Vector3(0.55, -0.85, 14.2)
	var moon_pos: Vector3 = moon_market.global_position if moon_market != null else Vector3(11.0, -0.489, 10.0)
	var bridge_lamp := Vector2(-17.6, 2.8)
	var bridge_lantern := world.find_child("BridgeLantern", true, false) as Node3D
	var bridge_lantern_at: Vector2 = Vector2(bridge_lantern.global_position.x, bridge_lantern.global_position.z) if bridge_lantern != null else Vector2(-18.6, 5.2)
	var arch: Vector3 = world.arch_point()
	var stall_centres: Array[Vector3] = []
	for spec: Dictionary in VillageStalls.STALLS:
		var at: Vector2 = spec.at
		stall_centres.append(Vector3(at.x, float(world.height_at(at.x, at.y)) + 1.2, at.y))
	print("AUD374_PIECES pickups=%d pads=%d pots=%d puffs=%d finds=%d portals=%d stalls=%d" % [
		pickups.size(), pads.size(), pots.size(), puffs.size(), finds.size(), portals.size(), stall_centres.size()])
	# Dump scope: counts measured here must match the clean 418988d baseline
	# plus exactly the one new PondMoonLilies node.
	var world_children := world.get_child_count()
	var world_mm := world.find_children("*", "MultiMeshInstance3D", true, false).size()
	var collider_total := cols.size() + 1
	print("AUD374_SCOPE world_children=%d multimeshes=%d colliders_total=%d pickups=%d pads=%d pots=%d puffs=%d finds=%d portals=%d" % [
		world_children, world_mm, collider_total, pickups.size(), pads.size(), pots.size(), puffs.size(), finds.size(), portals.size()])
	_check(world_children == 493, "world children 493 = clean 418988d baseline 492 plus the one PondMoonLilies node (got %d)" % world_children)
	_check(world_mm == 13, "MultiMeshes 13 = clean 418988d baseline 12 plus the one PondMoonLilies MultiMesh (got %d)" % world_mm)
	_check(collider_total == 231, "world colliders 231 = clean 418988d baseline 231, no collider added (got %d)" % collider_total)
	_check(pickups.size() == 40 and pads.size() == 3 and pots.size() == 3 and puffs.size() == 2 and finds.size() == 2 and portals.size() == 6 and stall_centres.size() == 4,
		"pickups (40), pads (3), pots (3), puffs (2), finds (2), portals (6) and stalls (4) match the clean 418988d dump")

	var matches := 0
	var seed_ok := 0
	var seed_worst := 0.0
	var wrong_ok := 0
	var wrong_worst := 1.0e9
	var water_err_max := 0.0
	var depth_min := 1.0e9
	var depth_max := -1.0e9
	var ellipse_max := 0.0
	var path_min := 1.0e9
	var path_min_label := ""
	var path_under := 0
	var band_verts := 0
	var band_min := 1.0e9
	var band_under := 0
	var bridge_gap_min := 1.0e9
	var bridge_gap_i := -1
	var bridge_inside := 0
	var corridor_bad := 0
	var corridor_across_min := 1.0e9
	var col_inside := 0
	var col_labels := {}
	var col_gap_min := 1.0e9
	var col_gap_label := ""
	var col_gap_i := -1
	var pad_min := 1.0e9
	var pad_i := -1
	var pick_min := 1.0e9
	var pick_i := -1
	var pick_label := ""
	var find_min := 1.0e9
	var find_label := ""
	var find_i := -1
	var portal_min := 1.0e9
	var portal_label := ""
	var hub_min := 1.0e9
	var hub_label := ""
	var spacing_min := 1.0e9
	var spacing_pair := ""
	var origin_pts: Array[Vector3] = []
	var insts_tris: Array = []
	var all_lily_verts: Array[Vector3] = []
	var rng_good := RandomNumberGenerator.new()
	rng_good.seed = LILY_SEED
	var rng_wrong := RandomNumberGenerator.new()
	rng_wrong.seed = LILY_SEED
	var bridge_xf_inv := bridge.global_transform.affine_inverse() if bridge != null else Transform3D.IDENTITY

	for i in mm.instance_count:
		var xf := mm.get_instance_transform(i)
		var px := xf.origin.x
		var pz := xf.origin.z
		var sc := xf.basis.get_scale().x
		var foot_w := foot * sc
		origin_pts.append(xf.origin)
		if i < SPOTS.size():
			var spot: Array = SPOTS[i]
			if Vector2(px - float(spot[0]), pz - float(spot[1])).length() < 0.01 and absf(sc - float(spot[2])) < 0.001:
				matches += 1
			# Runtime draws yaw first, then Y scale, explicitly.
			var yaw_g: float = rng_good.randf() * TAU
			var ysf_g: float = rng_good.randf_range(0.92, 1.08)
			var basis_g := Basis(Vector3.UP, yaw_g).scaled(Vector3(sc, sc * ysf_g, sc))
			var origin_g := Vector3(float(spot[0]), WATER_TOP, float(spot[1]))
			var err_g := maxf(_max_basis_diff(xf.basis, basis_g), xf.origin.distance_to(origin_g))
			seed_worst = maxf(seed_worst, err_g)
			if err_g < 0.0005:
				seed_ok += 1
			# Wrong order: Y scale first, then yaw.
			var ysf_w: float = rng_wrong.randf_range(0.92, 1.08)
			var yaw_w: float = rng_wrong.randf() * TAU
			var basis_w := Basis(Vector3.UP, yaw_w).scaled(Vector3(sc, sc * ysf_w, sc))
			var err_w := maxf(_max_basis_diff(xf.basis, basis_w), xf.origin.distance_to(origin_g))
			wrong_worst = minf(wrong_worst, err_w)
			if err_w < 0.0005:
				wrong_ok += 1
		water_err_max = maxf(water_err_max, absf(xf.origin.y - WATER_TOP))
		var terr: float = float(world.height_at(px, pz))
		var depth := xf.origin.y - terr
		depth_min = minf(depth_min, depth)
		depth_max = maxf(depth_max, depth)
		ellipse_max = maxf(ellipse_max, pow((px - POND_C.x) / POND_RX, 2) + pow((pz - POND_C.y) / POND_RZ, 2))
		# For spacing between instances.
		for j in range(i):
			var sep := Vector2(px, pz).distance_to(Vector2(origin_pts[j].x, origin_pts[j].z))
			if sep < spacing_min:
				spacing_min = sep
				spacing_pair = "i%d-i%d" % [j, i]
		# Instance world triangles and AABB for occlusion.
		var w_verts: Array[Vector3] = []
		var imn := Vector3(1e9, 1e9, 1e9)
		var imx := Vector3(-1e9, -1e9, -1e9)
		for v in local_verts:
			var wv: Vector3 = xf * v
			w_verts.append(wv)
			all_lily_verts.append(wv)
			imn = Vector3(minf(imn.x, wv.x), minf(imn.y, wv.y), minf(imn.z, wv.z))
			imx = Vector3(maxf(imx.x, wv.x), maxf(imx.y, wv.y), maxf(imx.z, wv.z))
			var pd := _path_dist(wv.x, wv.z)
			if float(pd[0]) < path_min:
				path_min = float(pd[0])
				path_min_label = "%s i%d at (%s)" % [str(pd[1]), i, _v(wv, 2)]
			if float(pd[0]) < PATH_CLEAR:
				path_under += 1
			# Real walking band: 0-3 m above the pond water top (every lily
			# sits in this band; all 29,736 vertices are low over the water).
			if wv.y >= WATER_TOP - 0.01 and wv.y <= WATER_TOP + 3.0:
				band_verts += 1
				band_min = minf(band_min, float(pd[0]))
				if float(pd[0]) < PATH_CLEAR:
					band_under += 1
			if bridge_ok and bridge_bb_ok:
				var lp: Vector3 = bridge_xf_inv * wv
				if lp.x > bridge_bb.position.x and lp.x < bridge_bb.end.x and lp.y > bridge_bb.position.y and lp.y < bridge_bb.end.y and lp.z > bridge_bb.position.z and lp.z < bridge_bb.end.z:
					bridge_inside += 1
				var bg := _point_aabb_dist(lp, bridge_bb.position, bridge_bb.end)
				if bg < bridge_gap_min:
					bridge_gap_min = bg
					bridge_gap_i = i
				# Deck/ramp/parapet corridor in the bridge's own frame: along the
				# local x axis, across the local z axis.
				if absf(lp.x) <= PondBridgeFrame.RAMP_OUT + 0.6 and absf(lp.z) <= PondBridgeFrame.DECK_HALF_WIDTH + 0.5:
					corridor_bad += 1
				if absf(lp.x) <= PondBridgeFrame.RAMP_OUT + 0.6:
					corridor_across_min = minf(corridor_across_min, absf(lp.z))
		# Exact collider test per vertex (true OBB / cylinder / sphere / capsule;
		# only colliders within 12 m of the instance AABB are tested).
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
		# Footprint clearances against pads, pickups, finds, portals, hub pieces.
		for p in pads:
			var bed: float = Vector2(px, pz).distance_to(Vector2(p.x, p.z)) - foot_w - PAD_BED
			if bed < pad_min:
				pad_min = bed
				pad_i = i
		for j in pickups.size():
			var pk: float = Vector2(px, pz).distance_to(Vector2(pickups[j].x, pickups[j].z)) - foot_w - PICKUP_R
			if pk < pick_min:
				pick_min = pk
				pick_i = j
				pick_label = "pickup%d base_y=%.2f" % [j, pickups[j].y]
		for f: Dictionary in finds:
			var fp: Vector3 = f.pos
			var fd: float = Vector2(px, pz).distance_to(Vector2(fp.x, fp.z)) - foot_w
			if fd < find_min:
				find_min = fd
				find_label = str(f.name)
				find_i = i
		var d_portal := 1.0e9
		for portal in portals:
			d_portal = minf(d_portal, Vector2(px, pz).distance_to(Vector2(portal.x, portal.z)))
		if d_portal - foot_w < portal_min:
			portal_min = d_portal - foot_w
			portal_label = "portal"
		var bl_dx := maxf(absf(px - bridge_lantern_at.x) - 0.8, 0.0)
		var bl_dz := maxf(absf(pz - bridge_lantern_at.y) - 0.8, 0.0)
		var candidates := [
			[Vector2(px, pz).distance_to(Vector2(lantern_pos.x, lantern_pos.z)) - foot_w, "dark_lantern"],
			[Vector2(px, pz).distance_to(bridge_lamp) - foot_w, "bridge_lamp"],
			[Vector2(bl_dx, bl_dz).length() - foot_w, "bridge_lantern_zap_box"],
			[Vector2(px, pz).distance_to(STONE_CIRCLE) - STONE_RADIUS - foot_w, "stone_circle"],
			[Vector2(px, pz).distance_to(Vector2(bell_pos.x, bell_pos.z)) - 1.0 - foot_w, "bell"],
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

	print("AUD374_RNG seed=0x%x yaw_first=%d/%d max_err=%.6f wrong_order=%d/%d min_wrong_err=%.4f" % [
		LILY_SEED, seed_ok, SPOTS.size(), seed_worst, wrong_ok, SPOTS.size(), wrong_worst])
	print("AUD374_WATER water_top=%.3f origin_err_max=%.5f pond_depth_below=[%.3f..%.3f] ellipse_max=%.3f bottom=%.4f" % [
		WATER_TOP, water_err_max, depth_min, depth_max, ellipse_max, bottom])
	print("AUD374_SPOTS placed=%d spacing_min=%.3f(%s)" % [matches, spacing_min, spacing_pair])
	print("AUD374_PATH all_vertex_min=%.4f(%s) under1.25=%d verts=%d band_verts=%d band_min=%.4f band_under1.25=%d" % [path_min, path_min_label, path_under, all_lily_verts.size(), band_verts, band_min, band_under])
	if bridge_ok and bridge_bb_ok:
		print("AUD374_BRIDGE_CLEAR gap_min=%.3f(i%d) inside=%d corridor_bad=%d corridor_across_min=%.3f" % [
			bridge_gap_min, bridge_gap_i, bridge_inside, corridor_bad, corridor_across_min])
	print("AUD374_COL verts_inside=%d nearest=%.3f(%s i%d) labels=%s scanned=%d" % [col_inside, col_gap_min, col_gap_label, col_gap_i, str(col_labels.keys()), cols.size()])
	print("AUD374_CLEAR pad_bed_min=%.3f(i%d) pickup_min=%.3f(i%d %s) find_min=%.3f(%s i%d) portal_min=%.3f(%s) hub_min=%.3f(%s)" % [
		pad_min, pad_i, pick_min, pick_i, pick_label, find_min, find_label, find_i, portal_min, portal_label, hub_min, hub_label])

	_check(matches == SPOTS.size(), "all %d lilies stand at their fixed spots and scales (%d matched)" % [SPOTS.size(), matches])
	_check(seed_ok == SPOTS.size(), "seed 0x3741 with yaw-then-Y-scale draw order reproduces all %d MultiMesh transforms (%d matched, worst basis/origin error %.6f)" % [SPOTS.size(), seed_ok, seed_worst])
	_check(wrong_ok == 0, "the reverse Y-scale-then-yaw draw order does not reproduce the transforms (%d/%d matched, closest error %.4f)" % [wrong_ok, SPOTS.size(), wrong_worst])
	_check(water_err_max < 0.0005, "every lily origin sits on the water top WATER_LEVEL + 0.03 = %.3f (max error %.5f m)" % [WATER_TOP, water_err_max])
	_check(depth_min >= 0.15, "the pond bed is at least 0.15 m below every lily origin (bed is %.3f..%.3f m below the water top; no lily meets the ground)" % [depth_min, depth_max])
	_check(ellipse_max <= 0.90, "every lily sits inside the pond water ellipse (max ellipse value %.3f <= 0.90)" % ellipse_max)
	_check(path_under == 0 and path_min >= PATH_CLEAR, "every lily vertex is at least 1.25 m from the real PATHS centreline (nearest %.3f m at %s, %d under 1.25)" % [path_min, path_min_label, path_under])
	_check(band_verts > 0 and band_under == 0 and band_min >= PATH_CLEAR, "every lily vertex in the 0-3 m walking band clears the real PATHS centreline by 1.25 m (%d vertices, nearest %.3f m, %d under 1.25)" % [band_verts, band_min, band_under])
	if bridge_ok and bridge_bb_ok:
		_check(bridge_inside == 0 and bridge_gap_min >= 0.25, "no lily vertex enters the authored bridge body bounds (nearest %.3f m at i%d, 0 inside)" % [bridge_gap_min, bridge_gap_i])
		_check(corridor_bad == 0, "no lily vertex enters the bridge deck/ramp/parapet corridor (nearest across %.3f m in the corridor's along range)" % corridor_across_min)
	_check(col_inside == 0, "no lily vertex is inside any existing collider box (nearest %.3f m from %s, %d vertices inside)" % [col_gap_min, col_gap_label, col_inside])
	_check(pad_min > 0.0, "every lily is outside every 1.6 m pad bed (nearest gap %.3f m, i%d)" % [pad_min, pad_i])
	_check(pick_min > 0.0 and find_min > 0.0, "every lily clears every pickup and find (pickup %.3f m at i%d, find %.3f m at %s)" % [pick_min, pick_i, find_min, find_label])
	_check(portal_min > 1.0 and hub_min > 0.0, "every lily clears every portal, lantern, lamp, bell, stall, Sun Gate and MoonMarket (portal %.2f m, nearest %.2f m to %s)" % [portal_min, hub_min, hub_label])
	_check(spacing_min >= 1.2, "the lily instances do not overlap each other (closest centres %.3f m, %s)" % [spacing_min, spacing_pair])

	# Store for the framing check.
	_framing_data = {
		"world": world, "island": island, "lilies": lilies, "insts": insts_tris,
		"all_verts": all_lily_verts, "pickups": pickups, "pads": pads, "portals": portals,
		"finds": finds, "lantern_pos": lantern_pos, "bell_pos": bell_pos, "crest": crest,
		"gate_beam": gate_beam, "bridge": bridge, "stack": [],
	}


var _framing_data: Dictionary = {}


func _frame_checks(world: MeadowWorld, island: Node3D, bridge: Node3D, lilies: MultiMeshInstance3D) -> void:
	if bridge == null or lilies == null or _framing_data.is_empty():
		return
	var along := Vector3(PondBridgeFrame.ALONG.x, 0.0, PondBridgeFrame.ALONG.y)
	var across := Vector3(along.z, 0.0, -along.x)
	var arch: Vector3 = world.arch_point()
	var gate_ground: float = float(world.height_at(arch.x, arch.z))
	var near_at: Vector3 = PondBridgeFrame.CENTRE + along * 6.95
	# Arrival stand: on path 4, 12 m before the bridge centre, aiming at the gate.
	var arrival := PondBridgeFrame.CENTRE + along * ARRIVAL_AHEAD
	explorer.third_person = true
	explorer.set_active(true)
	explorer.global_position = Vector3(arrival.x, float(world.height_at(arrival.x, arrival.z)) + 0.12, arrival.z)
	explorer.velocity = Vector3.ZERO
	_aim_at(Vector3(arch.x, gate_ground + 2.35, arch.z))
	await _seconds(0.8)
	explorer.camera.make_current()
	await _frames(12)
	var cam: Camera3D = explorer.camera
	print("AUD374_CAM arrival_path=%s child=%s cam=%s look=%s" % [
		str(Vector2(arrival.x, arrival.z)), _v(explorer.global_position), _v(cam.global_position),
		_v(Vector3(arch.x, gate_ground + 2.35, arch.z))])
	var sx0 := 1.0e9
	var sx1 := -1.0e9
	var sy0 := 1.0e9
	var sy1 := -1.0e9
	var in_frustum := 0
	var all_verts: Array = _framing_data.all_verts
	for wv: Vector3 in all_verts:
		if cam.is_position_in_frustum(wv):
			in_frustum += 1
		var sp := cam.unproject_position(wv)
		sx0 = minf(sx0, sp.x)
		sx1 = maxf(sx1, sp.x)
		sy0 = minf(sy0, sp.y)
		sy1 = maxf(sy1, sp.y)
	var insts: Array = _framing_data.insts
	var inst_in := 0
	for inst: Dictionary in insts:
		var c: Vector3 = ((inst.mn as Vector3) + (inst.mx as Vector3)) * 0.5
		if cam.is_position_in_frustum(c):
			inst_in += 1
	print("AUD374_FRAME lily_verts_in_frustum=%d/%d instances_in_frustum=%d/%d screen=[%.1f..%.1f]x[%.1f..%.1f]" % [
		in_frustum, all_verts.size(), inst_in, insts.size(), sx0, sx1, sy0, sy1])
	_check(in_frustum > 0, "at least some lily vertices are inside the arrival camera frustum (%d/%d, %d/%d instances)" % [in_frustum, all_verts.size(), inst_in, insts.size()])

	# Occlusion targets: the bridge crossing itself, its gate, and every hub target.
	var targets: Array = []
	targets.append(["bridge_deck_near", PondBridgeFrame.CENTRE + along * 3.6 + Vector3(0, 0.15, 0)])
	targets.append(["bridge_deck_centre", PondBridgeFrame.CENTRE + Vector3(0, 0.2, 0)])
	targets.append(["bridge_deck_far", PondBridgeFrame.CENTRE - along * 3.6 + Vector3(0, 0.15, 0)])
	targets.append(["bridge_arch_top", arch + Vector3(0, 4.25, 0)])
	targets.append(["bridge_banner", arch + Vector3(0, 3.55, 0)])
	targets.append(["threshold_left", near_at - across * 2.45 + Vector3(0, float(world.height_at(near_at.x, near_at.z)) + 1.65, 0)])
	targets.append(["threshold_right", near_at + across * 2.45 + Vector3(0, float(world.height_at(near_at.x, near_at.z)) + 1.65, 0)])
	var crest_n = _framing_data.crest as Node3D
	var beam_n = _framing_data.gate_beam as Node3D
	if crest_n != null:
		targets.append(["bridge_crest_orb", crest_n.global_position])
	if beam_n != null:
		targets.append(["bridge_gate_beam", beam_n.global_position])
	var pks: Array = _framing_data.pickups
	var pads: Array = _framing_data.pads
	var portals: Array = _framing_data.portals
	var finds: Array = _framing_data.finds
	for i in pks.size():
		targets.append(["pickup%d" % i, (pks[i] as Vector3) + Vector3(0, 0.45, 0)])
	for i in pads.size():
		targets.append(["pad%d" % i, (pads[i] as Vector3) + Vector3(0, 0.5, 0)])
	for i in portals.size():
		targets.append(["portal%d" % i, (portals[i] as Vector3) + Vector3(0, 2.2, 0)])
	for f: Dictionary in finds:
		var fp: Vector3 = f.pos
		targets.append(["find_" + str(f.name), fp + Vector3(0, 0.5, 0)])
	var lan: Vector3 = _framing_data.lantern_pos
	var bel: Vector3 = _framing_data.bell_pos
	targets.append(["dark_lantern", lan + Vector3(0, 0.8, 0)])
	targets.append(["market_bell", bel + Vector3(0, 0.1, 0)])
	targets.append(["stone_circle", Vector3(STONE_CIRCLE.x, float(world.height_at(STONE_CIRCLE.x, STONE_CIRCLE.y)) + 1.4, STONE_CIRCLE.y)])
	# Path 4 points on both sides of the bridge (the way in and the way out).
	for pi in MeadowWorld.PATHS[3].size():
		var pt: Vector2 = MeadowWorld.PATHS[3][pi]
		targets.append(["path4_%d" % pi, Vector3(pt.x, float(world.height_at(pt.x, pt.y)) + 0.15, pt.y)])
	var cam_pos := cam.global_position
	var blocked: Array = []
	var blocked_pickups := 0
	var bridge_targets := 0
	var bridge_in_frustum := 0
	for t: Array in targets:
		var nm: String = str(t[0])
		var tp: Vector3 = t[1]
		if nm.begins_with("bridge_") or nm.begins_with("threshold_"):
			bridge_targets += 1
			if cam.is_position_in_frustum(tp):
				bridge_in_frustum += 1
		var hits := _tri_count_block_lilies(cam_pos, tp, insts)
		if hits > 0:
			blocked.append("%s(%d)" % [nm, hits])
			if nm.begins_with("pickup"):
				blocked_pickups += 1
	print("AUD374_OCCLUSION targets=%d blocked=%d blocked_pickups=%d bridge_targets=%d bridge_targets_in_frustum=%d list=%s" % [
		targets.size(), blocked.size(), blocked_pickups, bridge_targets, bridge_in_frustum, str(blocked)])
	_check(blocked.is_empty(), "the lilies do not block any bridge, pickup, pad, portal, find, lantern or path target from the arrival camera (%d of %d blocked)" % [blocked.size(), targets.size()])
	_check(blocked_pickups == 0, "the lilies do not hide any pickup from the arrival camera (%d of %d blocked)" % [blocked_pickups, pks.size()])
	_check(bridge_in_frustum == bridge_targets, "the bridge deck, threshold and far gate targets are all inside the arrival camera frame (%d of %d)" % [bridge_in_frustum, bridge_targets])
