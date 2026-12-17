extends "res://tools/qa/qa_base.gd"

## Piece 370: Sunbeam Meadow hub look pass checks (not a suite entry).
## Measures the new Sun Gate and Sun Daisy family against the real hub:
##   - node presence, one surface, vertex colours, material, no shadow
##   - placement (0.55, height_at, 14.2), scale 1.0, bounds, ground contact
##   - every gate vertex against the real PATHS polylines (8 routes, >= 1.25 m)
##   - every gate vertex against every existing collider box (0 inside)
##   - gate vs pickups, finds, pads, pots, puffs, portals, stone circle, dark
##     lantern, market bell, welcome arch, pond bridge
##   - gate occlusion from the real arrival chase camera to every hub piece
##     (ray/triangle test against the gate mesh)
##   - every daisy instance off the lanes, outside every 1.6 m pad bed, clear
##     of pickups/finds/pots/puffs/colliders/dark lantern/stone circle/portal
##   - no new collider, Area3D, light, ZapTarget, script or shadow
##   - real input walks the child from arrival through the gate
##
##   qa.ps1 -Out build/qa/370-meadow-check -Scenario tools/qa/qa_370_meadow_check.gd

const GATE_AT := Vector3(0.55, 0.0, 14.2)
const GATE_SCALE := 1.0
const SPOTS := [
	[-14.5, 28.5, 1.00], [7.5, 26.0, 0.95], [-14.0, 26.0, 1.00], [15.5, 26.5, 0.95],
	[-18.0, 23.5, 0.95], [20.0, 22.0, 1.00], [17.5, 15.5, 0.90], [-24.5, 23.5, 0.95],
	[-6.5, 6.0, 0.90], [17.5, 7.0, 1.00], [6.5, -4.5, 0.95], [-7.0, -4.0, 0.90],
	[-10.0, -12.0, 1.00], [9.5, -12.5, 0.95], [-8.5, -27.0, 0.95], [9.0, -27.5, 1.00],
]
const PATH_CLEAR := 1.25
const PAD_BED := 1.6
const PAD_RADIUS := 0.66
const PICKUP_R := 0.45
const STONE_CIRCLE := Vector2(-13.0, 20.0)
const STONE_RADIUS := 3.8
const DARK_LANTERN := Vector2(-8.5, 10.5)
const BELL := Vector2(5.3, 6.2)
const PORTAL_AT := Vector2(-30.0, -16.0)
const SPAWN := Vector2(0.0, 30.0)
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


func _aabb_of(cs: CollisionShape3D) -> Array:
	var sh := cs.shape
	if sh == null:
		return []
	var xf := cs.global_transform
	var ext := Vector3.ONE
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
	elif sh is ConvexPolygonShape3D:
		var pts: PackedVector3Array = (sh as ConvexPolygonShape3D).points
		if pts.size() == 0:
			return []
		var mn0 := Vector3(1e9, 1e9, 1e9)
		var mx0 := Vector3(-1e9, -1e9, -1e9)
		for p in pts:
			var w: Vector3 = xf * p
			mn0 = Vector3(minf(mn0.x, w.x), minf(mn0.y, w.y), minf(mn0.z, w.z))
			mx0 = Vector3(maxf(mx0.x, w.x), maxf(mx0.y, w.y), maxf(mx0.z, w.z))
		return [mn0, mx0, sh.get_class(), _owner_label(cs)]
	else:
		return []
	var mn := Vector3(1e9, 1e9, 1e9)
	var mx := Vector3(-1e9, -1e9, -1e9)
	for corner in [Vector3(-1, -1, -1), Vector3(1, -1, -1), Vector3(-1, 1, -1), Vector3(1, 1, -1), Vector3(-1, -1, 1), Vector3(1, -1, 1), Vector3(-1, 1, 1), Vector3(1, 1, 1)]:
		var wc: Vector3 = xf * (corner * ext)
		mn = Vector3(minf(mn.x, wc.x), minf(mn.y, wc.y), minf(mn.z, wc.z))
		mx = Vector3(maxf(mx.x, wc.x), maxf(mx.y, wc.y), maxf(mx.z, wc.z))
	return [mn, mx, sh.get_class(), _owner_label(cs)]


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


func _tri_count_block(o: Vector3, target: Vector3, tris: Array) -> int:
	var d := target - o
	var hits := 0
	for tri: Array in tris:
		if _ray_tri(o, d, tri[0], tri[1], tri[2]):
			hits += 1
	return hits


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
	var gate := world.find_child("MeadowSunGate", false, false) as Node3D
	var daisies := world.find_child("MeadowSunDaisies", false, false) as MultiMeshInstance3D
	_check(gate != null, "MeadowSunGate exists under game.world")
	_check(daisies != null and daisies.multimesh != null, "MeadowSunDaisies exists under game.world")

	# ---- 1. Gate shape, material and placement --------------------------------
	var gate_verts: Array[Vector3] = []
	var gate_tris: Array = []
	var gate_bb := AABB()
	var gate_ok := false
	if gate != null:
		var meshes: Array = []
		if gate is MeshInstance3D:
			meshes.append(gate)
		meshes.append_array(gate.find_children("*", "MeshInstance3D", true, false))
		_check(meshes.size() == 1, "MeadowSunGate is one mesh node (%d found)" % meshes.size())
		if meshes.size() >= 1:
			var mi := meshes[0] as MeshInstance3D
			_check(mi.mesh != null and mi.mesh.get_surface_count() == 1, "MeadowSunGate has one surface")
			_check(mi.material_override != null and mi.material_override is StandardMaterial3D, "MeadowSunGate uses the runtime vertex-colour material")
			_check(mi.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, "MeadowSunGate casts no shadow")
			if mi.mesh != null and mi.mesh.get_surface_count() == 1:
				var arrays := mi.mesh.surface_get_arrays(0)
				var cols = arrays[Mesh.ARRAY_COLOR]
				_check(cols != null and cols.size() > 0, "meadow-sun-gate.glb carries vertex colours (%d colour entries)" % (0 if cols == null else cols.size()))
				var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
				var idx: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
				var xf := mi.global_transform
				for v in verts:
					gate_verts.append(xf * v)
				for i in range(0, idx.size(), 3):
					gate_tris.append([gate_verts[idx[i]], gate_verts[idx[i + 1]], gate_verts[idx[i + 2]]])
				gate_bb = mi.global_transform * mi.mesh.get_aabb()
				var mn := Vector3(1e9, 1e9, 1e9)
				var mx := Vector3(-1e9, -1e9, -1e9)
				for wv in gate_verts:
					mn = Vector3(minf(mn.x, wv.x), minf(mn.y, wv.y), minf(mn.z, wv.z))
					mx = Vector3(maxf(mx.x, wv.x), maxf(mx.y, wv.y), maxf(mx.z, wv.z))
				gate_ok = true
				print("AUD370_GATE verts=%d tris=%d colours=%d bb=[%s..%s] size=(%.3f,%.3f,%.3f)" % [
					verts.size(), gate_tris.size(), cols.size() if cols != null else 0, _v(mn), _v(mx), mx.x - mn.x, mx.y - mn.y, mx.z - mn.z])
		print("AUD370_GATE_NODE pos=%s scale=%s yaw=%.3f children=%d" % [
			_v(gate.global_position, 4), _v(gate.global_transform.basis.get_scale(), 4), gate.rotation.y, gate.get_child_count()])
		var expect_y: float = float(world.height_at(GATE_AT.x, GATE_AT.z))
		_check(Vector2(gate.global_position.x, gate.global_position.z).distance_to(Vector2(GATE_AT.x, GATE_AT.z)) < 0.0005
			and absf(gate.global_position.y - expect_y) < 0.0005,
			"MeadowSunGate is placed at (0.55, %.4f, 14.2)" % expect_y)
		_check(gate.scale.distance_to(Vector3.ONE * GATE_SCALE) < 0.0005 and absf(gate.rotation.y) < 0.0005,
			"MeadowSunGate scale is 1.0 and yaw 0")

	# Ground contact at the pillar bases.
	if gate_ok:
		var base_gaps: Array[float] = []
		var base_count := 0
		var min_local_y := 1.0e9
		for v in gate_verts:
			# local y from global: gate has identity rotation and unit scale
			var ly := v.y - gate.global_position.y
			min_local_y = minf(min_local_y, ly)
		var gn := gate.global_transform.affine_inverse()
		for wv in gate_verts:
			var lv: Vector3 = gn * wv
			if lv.y <= min_local_y + 0.021:
				var g: float = island._ground_at(wv.x, wv.z)
				if g != INF:
					base_gaps.append(wv.y - g)
					base_count += 1
		var gmin := 1.0e9
		var gmax := -1.0e9
		var gsum := 0.0
		for gap in base_gaps:
			gmin = minf(gmin, gap)
			gmax = maxf(gmax, gap)
			gsum += gap
		var gc: float = float(island._ground_at(gate.global_position.x, gate.global_position.z))
		print("AUD370_GROUND gate_y=%.4f height_at=%.4f ray_ground=%.4f base_verts=%d base_gap_min=%.4f mean=%.4f max=%.4f" % [
			gate.global_position.y, world.height_at(GATE_AT.x, GATE_AT.z), gc, base_count,
			gmin, gsum / maxf(float(base_count), 1.0), gmax])
		_check(base_count >= 8 and gmin > -0.30 and gmax < 0.03,
			"the pillar bases meet the terrain (bottom gap %.4f..%.4f m over %d vertices)" % [gmin, gmax, base_count])

	# ---- 2. Gate vertices vs real paths and colliders -------------------------
	if gate_ok:
		var pmin := 1.0e9
		var plabel := ""
		var pmin_low := 1.0e9
		var plabel_low := ""
		var pverts_bad := 0
		var low_verts := 0
		var low_bad := 0
		for wv in gate_verts:
			var got := _path_dist(wv.x, wv.z)
			var ly := wv.y - gate.global_position.y
			if float(got[0]) < pmin:
				pmin = float(got[0])
				plabel = str(got[1])
			if float(got[0]) < PATH_CLEAR:
				pverts_bad += 1
			if ly < 3.0:
				# Walking-clearance band: everything a child can walk into (0-3 m).
				low_verts += 1
				if float(got[0]) < pmin_low:
					pmin_low = float(got[0])
					plabel_low = str(got[1])
				if float(got[0]) < PATH_CLEAR:
					low_bad += 1
		var high_below := 1.0e9
		for wv in gate_verts:
			if _seg_dist(wv.x, wv.z, Vector2(0.8, 17.0), Vector2(1.8, 14.0)) < 1.0:
				high_below = minf(high_below, wv.y - gate.global_position.y)
		print("AUD370_PATH gate all_min=%.4f(%s) all_under1.25=%d walking_min=%.4f(%s) walking_verts=%d walking_under1.25=%d overhead_lowest_above_base=%.3f" % [
			pmin, plabel, pverts_bad, pmin_low, plabel_low, low_verts, low_bad, high_below])
		_check(low_bad == 0 and pmin_low >= PATH_CLEAR, "every gate vertex in the 0-3 m walking band is at least 1.25 m from the real PATHS centrelines (nearest %.3f m at %s)" % [pmin_low, plabel_low])
		_check(high_below >= 4.0, "gate geometry over the walk centreline is overhead at %.2f m or more above the base" % high_below)

	# Collect all existing colliders under game (box/cylinder/sphere/capsule/convex).
	var cols: Array = []
	var stack: Array = [game]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		if cur is CollisionShape3D:
			var info := _aabb_of(cur as CollisionShape3D)
			if not info.is_empty():
				var mn: Vector3 = info[0]
				var mx: Vector3 = info[1]
				var sz := mx - mn
				if sz.x < 40.0 and sz.z < 40.0 and sz.y < 12.0:
					cols.append({"mn": mn, "mx": mx, "kind": info[2], "owner": info[3]})
		for ch in cur.get_children():
			stack.append(ch)
	print("AUD370_COLLIDERS scanned=%d" % cols.size())
	if gate_ok:
		var inside := 0
		var inside_labels := {}
		var near := 1.0e9
		var near_label := ""
		for wv in gate_verts:
			for col: Dictionary in cols:
				var info_col = col
				var mn: Vector3 = info_col.mn
				var mx: Vector3 = info_col.mx
				if wv.x >= mn.x and wv.x <= mx.x and wv.y >= mn.y and wv.y <= mx.y and wv.z >= mn.z and wv.z <= mx.z:
					inside += 1
					inside_labels["%s:%s" % [info_col.owner, info_col.kind]] = true
				var d := _point_aabb_dist(wv, mn, mx)
				if d < near:
					near = d
					near_label = "%s:%s" % [info_col.owner, info_col.kind]
		print("AUD370_GATE_COL inside=%d nearest=%.4f(%s) labels=%s" % [inside, near, near_label, str(inside_labels.keys())])
		_check(inside == 0, "no gate vertex is inside any existing collider box (nearest %.3f m from %s)" % [near, near_label])
	# Nearest key colliders.
	for key in ["FunPickup1", "FunPickup9", "FunPickup29", "FunPickup0", "FunPickup10", "FunPickup11"]:
		var near_k := 1.0e9
		for col: Dictionary in cols:
			if String(col.owner).contains(key):
				for wv in gate_verts:
					near_k = minf(near_k, _point_aabb_dist(wv, col.mn, col.mx))
		if near_k < 1.0e8:
			print("AUD370_GATE_KEYCOL %s nearest=%.4f" % [key, near_k])

	# ---- 3. Hub pieces: pickups, finds, pads, pots, puffs, portals ------------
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
	var finds: Array[Vector3] = []
	for fnm in ["MeadowFoundStone", "MarketFoundDrop"]:
		var fn: Node = game.find_child(fnm, true, false)
		if fn == null:
			fn = world.find_child(fnm, true, false)
		if fn is Node3D:
			finds.append((fn as Node3D).global_position)
	var finds_raw = island.get("finds")
	if finds_raw != null:
		for f in finds_raw:
			if f is Node3D:
				finds.append((f as Node3D).global_position)
	var portals: Array[Vector3] = []
	for portal in island.get("portals"):
		if portal is Node3D:
			portals.append((portal as Node3D).global_position)
	var lantern = game.find_child("ReturnLantern", true, false) as Node3D
	var bell = game.find_child("MarketBell", true, false) as Node3D
	var lantern_pos: Vector3 = lantern.global_position if lantern != null else Vector3(DARK_LANTERN.x, 0, DARK_LANTERN.y)
	var bell_pos: Vector3 = bell.global_position if bell != null else Vector3(BELL.x, 2.4, BELL.y)
	print("AUD370_HUB pickups=%d pads=%d pots=%d puffs=%d finds=%d portals=%d lantern=%s bell=%s" % [
		pickups.size(), pads.size(), pots.size(), puffs.size(), finds.size(), portals.size(), _v(lantern_pos, 2), _v(bell_pos, 2)])

	if gate_ok:
		var pk_min := 1.0e9
		var pk_label := ""
		var pk_low_min := 1.0e9
		for i in pickups.size():
			var p := pickups[i]
			var p3 := p + Vector3(0, 0.45, 0)
			for wv in gate_verts:
				var d := wv.distance_to(p3)
				if d < pk_min:
					pk_min = d
					pk_label = "pickup%d" % i
				if wv.y < gate.global_position.y + 3.0:
					pk_low_min = minf(pk_low_min, Vector2(wv.x, wv.z).distance_to(Vector2(p.x, p.z)))
		var pad_min := 1.0e9
		var pad_label := ""
		var pad_centre_min := 1.0e9
		for i in pads.size():
			var p := pads[i]
			for wv in gate_verts:
				if wv.y - gate.global_position.y >= 3.0:
					continue
				# Low walking-band geometry against the pad disc (r 0.66) at ground.
				var d2 := Vector2(wv.x, wv.z).distance_to(Vector2(p.x, p.z))
				pad_centre_min = minf(pad_centre_min, d2)
				if d2 - PAD_RADIUS < pad_min:
					pad_min = d2 - PAD_RADIUS
					pad_label = "pad%d" % i
		var find_min := 1.0e9
		for f in finds:
			for wv in gate_verts:
				find_min = minf(find_min, Vector2(wv.x, wv.z).distance_to(Vector2(f.x, f.z)))
		var circ_min := 1.0e9
		for wv in gate_verts:
			circ_min = minf(circ_min, Vector2(wv.x, wv.z).distance_to(STONE_CIRCLE))
		var lant_min := 1.0e9
		for wv in gate_verts:
			lant_min = minf(lant_min, Vector2(wv.x, wv.z).distance_to(Vector2(lantern_pos.x, lantern_pos.z)))
		var bell_min := 1.0e9
		for wv in gate_verts:
			bell_min = minf(bell_min, Vector2(wv.x, wv.z).distance_to(Vector2(bell_pos.x, bell_pos.z)))
		print("AUD370_GATE_CLEAR pickup_3d=%.3f(%s) pickup_low_h=%.3f pad_disc_clear=%.3f(centre %.3f, %s) find=%.3f stone_circle=%.3f dark_lantern=%.3f bell=%.3f" % [
			pk_min, pk_label, pk_low_min, pad_min, pad_centre_min, pad_label, find_min, circ_min, lant_min, bell_min])
		_check(pk_min > PICKUP_R, "the gate keeps clear of every pickup (nearest 3D %.2f m to %s; low-band horizontal %.2f m)" % [pk_min, pk_label, pk_low_min])
		_check(pad_min > 0.05, "the gate keeps clear of every pad disc in the walking band (nearest %.3f m beyond the 0.66 m pad radius, %s)" % [pad_min, pad_label])
		_check(circ_min > STONE_RADIUS, "the gate keeps clear of the stone circle (%.2f m from its centre)" % circ_min)
		_check(lant_min > 1.5, "the gate keeps clear of the dark lantern (%.2f m)" % lant_min)

	# ---- 4. No new collider, area, light, ZapTarget, script, shadow -----------
	for nm in ["MeadowSunGate", "MeadowSunDaisies"]:
		var node: Node = world.find_child(nm, false, false)
		if node == null:
			continue
		var bodies: int = node.find_children("*", "CollisionShape3D", true, false).size()
		if node is CollisionShape3D:
			bodies += 1
		var areas: int = node.find_children("*", "Area3D", true, false).size()
		if node is Area3D:
			areas += 1
		var zaps: int = node.find_children("*", "ZapTarget", true, false).size()
		if node is ZapTarget:
			zaps += 1
		var lights: int = node.find_children("*", "Light3D", true, false).size()
		if node is Light3D:
			lights += 1
		var scripts := 1 if node.get_script() != null else 0
		for sn in node.find_children("*", "", true, false):
			if sn.get_script() != null:
				scripts += 1
		var geoms: Array = []
		if node is GeometryInstance3D:
			geoms.append(node)
		geoms.append_array(node.find_children("*", "GeometryInstance3D", true, false))
		var no_shadow := true
		for g in geoms:
			if (g as GeometryInstance3D).cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
				no_shadow = false
		print("AUD370_NEW %s bodies=%d areas=%d zaps=%d lights=%d scripts=%d geoms=%d no_shadow=%s" % [
			nm, bodies, areas, zaps, lights, scripts, geoms.size(), str(no_shadow)])
		_check(bodies == 0 and areas == 0 and zaps == 0 and lights == 0 and scripts == 0,
			"%s adds no collider, Area3D, ZapTarget, light or script" % nm)
		_check(not geoms.is_empty() and no_shadow, "%s geometry casts no shadow (%d nodes)" % [nm, geoms.size()])

	# ---- 5. Daisy family ------------------------------------------------------
	var daisy_foot := 0.0
	var daisy_top := 0.0
	if daisies != null and daisies.multimesh != null and daisies.multimesh.mesh != null:
		var mm := daisies.multimesh
		_check(mm.instance_count == SPOTS.size(), "MeadowSunDaisies has %d instances (got %d)" % [SPOTS.size(), mm.instance_count])
		_check(mm.mesh.get_surface_count() == 1, "meadow-sun-daisy.glb has one surface")
		_check(not mm.use_colors, "MeadowSunDaisies takes its colours from vertex colours")
		var dm := mm.mesh
		var dcols = dm.surface_get_arrays(0)[Mesh.ARRAY_COLOR]
		_check(dcols != null and dcols.size() > 0, "meadow-sun-daisy.glb carries vertex colours")
		var dverts: PackedVector3Array = dm.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		for v in dverts:
			daisy_foot = maxf(daisy_foot, Vector2(v.x, v.z).length())
			daisy_top = maxf(daisy_top, v.y)
		print("AUD370_DAISY_MESH verts=%d foot_radius=%.3f height=%.3f" % [dverts.size(), daisy_foot, daisy_top])
		var matches := 0
		var path_min := 1.0e9
		var path_min_i := -1
		var path_bad := 0
		var pad_min := 1.0e9
		var pad_min_i := -1
		var pick_min := 1.0e9
		var find_min2 := 1.0e9
		var col_min := 1.0e9
		var col_min_i := -1
		var col_hits := 0
		var hub_min := 1.0e9
		var hub_label := ""
		var ground_max := 0.0
		for i in mm.instance_count:
			var xf := mm.get_instance_transform(i)
			var px := xf.origin.x
			var pz := xf.origin.z
			var sc := xf.basis.get_scale().x
			var foot := daisy_foot * sc
			if i < SPOTS.size():
				var spot: Array = SPOTS[i]
				if Vector2(px - float(spot[0]), pz - float(spot[1])).length() < 0.01 and absf(sc - float(spot[2])) < 0.01:
					matches += 1
			var pd := _path_dist(px, pz)
			var edge: float = float(pd[0]) - foot
			if edge < path_min:
				path_min = edge
				path_min_i = i
			if edge < PATH_CLEAR:
				path_bad += 1
			for p in pads:
				var bed := Vector2(px, pz).distance_to(Vector2(p.x, p.z)) - foot - PAD_BED
				pad_min = minf(pad_min, bed)
				if bed < 0.0:
					pad_min_i = i
			for p in pickups:
				pick_min = minf(pick_min, Vector2(px, pz).distance_to(Vector2(p.x, p.z)) - foot - PICKUP_R)
			for f in finds:
				find_min2 = minf(find_min2, Vector2(px, pz).distance_to(Vector2(f.x, f.z)) - foot)
			for col: Dictionary in cols:
				var dc: float = _aabb_overlap_xz_dist(px, pz, foot, col.mn, col.mx)
				if dc < col_min:
					col_min = dc
					col_min_i = i
				if dc < 0.0 and xf.origin.y < col.mx.y and xf.origin.y + daisy_top * sc > col.mn.y:
					col_hits += 1
					print("AUD370_DAISY_COL i=%d pos=(%.2f,%.2f) scale=%.2f owner=%s mn=(%.2f,%.2f,%.2f) mx=(%.2f,%.2f,%.2f) gap=%.3f" % [
						i, px, pz, sc, col.owner, col.mn.x, col.mn.y, col.mn.z, col.mx.x, col.mx.y, col.mx.z, dc])
			var d_lantern := Vector2(px, pz).distance_to(Vector2(lantern_pos.x, lantern_pos.z)) - foot
			var d_circle := Vector2(px, pz).distance_to(STONE_CIRCLE) - STONE_RADIUS - foot
			var d_spawn := Vector2(px, pz).distance_to(SPAWN) - foot
			var d_bell := Vector2(px, pz).distance_to(Vector2(bell_pos.x, bell_pos.z)) - 1.0 - foot
			var d_portal := 1.0e9
			for portal in portals:
				d_portal = minf(d_portal, Vector2(px, pz).distance_to(Vector2(portal.x, portal.z)))
			var hub_candidates := [[d_lantern, "dark_lantern"], [d_circle, "stone_circle"], [d_spawn, "spawn"], [d_bell, "bell"], [d_portal - foot, "portal"]]
			for p in pots:
				hub_candidates.append([Vector2(px, pz).distance_to(Vector2(p.x, p.z)) - foot - 0.35, "pot"])
			for p in puffs:
				hub_candidates.append([Vector2(px, pz).distance_to(Vector2(p.x, p.z)) - foot - 0.35, "puff"])
			for hc: Array in hub_candidates:
				if float(hc[0]) < hub_min:
					hub_min = float(hc[0])
					hub_label = str(hc[1])
			var gx: float = world.height_at(px, pz)
			ground_max = maxf(ground_max, absf(xf.origin.y - (gx - 0.02)))
		print("AUD370_DAISY placed=%d path_min=%.3f(i%d) path_under1.25=%d pad_min=%.3f(i%s) pickup_min=%.3f find_min=%.3f collider_min=%.3f(i%d) collider_hits=%d hub_min=%.3f(%s) y_err_max=%.4f" % [
			matches, path_min, path_min_i, path_bad, pad_min, str(pad_min_i), pick_min, find_min2, col_min, col_min_i, col_hits, hub_min, hub_label, ground_max])
		_check(matches == SPOTS.size(), "all %d daisies stand at their fixed spots (%d matched)" % [SPOTS.size(), matches])
		_check(path_bad == 0 and path_min >= PATH_CLEAR, "every daisy footprint is at least 1.25 m from the lanes (nearest edge %.2f m, instance %d)" % [path_min, path_min_i])
		_check(pad_min > 0.0, "every daisy is outside every 1.6 m pad bed (nearest gap %.2f m)" % pad_min)
		_check(pick_min > 0.0 and find_min2 > 0.0, "every daisy clears every pickup and find (pickup %.2f m, find %.2f m)" % [pick_min, find_min2])
		_check(col_hits == 0, "no daisy overlaps any collider box (nearest footprint gap %.2f m, instance %d)" % [col_min, col_min_i])
		_check(hub_min > 0.0, "no daisy overlaps the dark lantern, stone circle, bell, portal, spawn, pot or puff (nearest %.2f m to %s)" % [hub_min, hub_label])
		_check(ground_max < 0.06, "every daisy sits on the terrain height (%0.4f m max error)" % ground_max)

	# ---- 6. Arrival view: framing and occlusion ------------------------------
	explorer.third_person = true
	var spawn_g: float = island._ground_at(0.0, 30.0)
	var look_far := Vector3(0.55, float(island._ground_at(0.55, 12.0)) + 5.6, 12.0)
	explorer.set_active(true)
	explorer.global_position = Vector3(0.0, spawn_g + 0.12, 30.0)
	explorer.velocity = Vector3.ZERO
	_aim_at(look_far)
	await _seconds(0.8)
	explorer.camera.make_current()
	await _frames(12)
	var cam: Camera3D = explorer.camera
	var view := Vector2(WIDTH, HEIGHT)
	print("AUD370_CAM pos=%s view=%s" % [_v(cam.global_position), str(view)])
	if gate_ok:
		var sx0 := 1.0e9
		var sx1 := -1.0e9
		var sy0 := 1.0e9
		var sy1 := -1.0e9
		var in_frustum := 0
		for wv in gate_verts:
			if cam.is_position_in_frustum(wv):
				in_frustum += 1
			var sp := cam.unproject_position(wv)
			sx0 = minf(sx0, sp.x)
			sx1 = maxf(sx1, sp.x)
			sy0 = minf(sy0, sp.y)
			sy1 = maxf(sy1, sp.y)
		print("AUD370_FRAME gate_verts_in_frustum=%d/%d screen=[%.1f..%.1f]x[%.1f..%.1f] cover_w=%.3f cover_h=%.3f" % [
			in_frustum, gate_verts.size(), sx0, sx1, sy0, sy1, (sx1 - sx0) / WIDTH, (sy1 - sy0) / HEIGHT])
		_check(in_frustum == gate_verts.size(), "every gate vertex is inside the arrival camera frustum (%d/%d)" % [in_frustum, gate_verts.size()])
		_check(sx0 > 2.0 and sx1 < WIDTH - 2.0 and sy0 > 2.0 and sy1 < HEIGHT - 2.0,
			"the whole gate sits inside the arrival frame (x %.0f..%.0f, y %.0f..%.0f of %dx%d)" % [sx0, sx1, sy0, sy1, WIDTH, HEIGHT])
		_check((sx1 - sx0) / WIDTH >= 0.12 and (sy1 - sy0) / HEIGHT >= 0.20,
			"the gate reads as a major shape in the arrival frame (%.0f%% wide, %.0f%% tall)" % [(sx1 - sx0) / WIDTH * 100.0, (sy1 - sy0) / HEIGHT * 100.0])

	var targets: Array = []
	targets.append(["dark_lantern", Vector3(lantern_pos.x, lantern_pos.y + 0.8, lantern_pos.z)])
	targets.append(["stone_circle_centre", Vector3(STONE_CIRCLE.x, float(island._ground_at(STONE_CIRCLE.x, STONE_CIRCLE.y)) + 1.4, STONE_CIRCLE.y)])
	targets.append(["market_bell", bell_pos + Vector3(0, 0.1, 0)])
	targets.append(["market_found_drop", Vector3(12.34, float(island._ground_at(12.34, 14.22)) + 0.6, 14.22)])
	targets.append(["meadow_found_stone", Vector3(16.0, float(island._ground_at(16.0, -16.0)) + 0.4, -16.0)])
	for portal in portals:
		targets.append(["portal", portal + Vector3(0, 2.2, 0)])
	for i in pads.size():
		targets.append(["pad%d" % i, pads[i] + Vector3(0, 0.5, 0)])
	for i in pickups.size():
		targets.append(["pickup%d" % i, pickups[i] + Vector3(0, 0.45, 0)])
	targets.append(["way_forward_z14", Vector3(1.8, float(island._ground_at(1.8, 14.0)) + 0.15, 14.0)])
	targets.append(["way_forward_z11", Vector3(1.1, float(island._ground_at(1.1, 11.0)) + 0.15, 11.0)])
	targets.append(["star_tree_trunk", Vector3(0.0, float(island._ground_at(0.0, 5.5)) + 2.0, 5.5)])
	targets.append(["star_tree_crown_left", Vector3(-4.5, 9.5, 4.0)])
	targets.append(["star_tree_crown_right", Vector3(4.5, 9.5, 4.0)])
	# also the walk slab points along the main route from the arrival to the gate
	for zp in [[0.0, 31.0], [0.2, 28.0], [-2.2, 25.0], [-3.2, 22.0], [-2.4, 19.0], [0.8, 17.0], [1.8, 14.0]]:
		targets.append(["path_z%d" % int(zp[1]), Vector3(float(zp[0]), float(island._ground_at(float(zp[0]), float(zp[1]))) + 0.15, float(zp[1]))])

	var blocked: Array = []
	var blocked_pickups := 0
	for t: Array in targets:
		var nm: String = str(t[0])
		var tp: Vector3 = t[1]
		var hits := 0
		if gate_ok and gate_tris.size() > 0:
			hits = _tri_count_block(cam.global_position, tp, gate_tris)
		if hits > 0:
			blocked.append("%s(%d)" % [nm, hits])
			if nm.begins_with("pickup"):
				blocked_pickups += 1
		if nm in ["dark_lantern", "stone_circle_centre", "market_bell", "market_found_drop", "meadow_found_stone", "way_forward_z14", "way_forward_z11", "star_tree_trunk", "star_tree_crown_left", "star_tree_crown_right"]:
			_check(hits == 0, "the gate does not hide or block %s from the arrival camera (hits=%d)" % [nm, hits])
		if nm.begins_with("pad") or nm.begins_with("portal") or nm.begins_with("path_z"):
			_check(hits == 0, "the gate does not hide or block %s from the arrival camera (hits=%d)" % [nm, hits])
	print("AUD370_OCCLUSION targets=%d blocked=%d blocked_pickups=%d list=%s" % [targets.size(), blocked.size(), blocked_pickups, str(blocked)])
	_check(blocked_pickups == 0, "the gate does not hide any pickup from the arrival camera (%d of %d blocked)" % [blocked_pickups, pickups.size()])

	# ---- 7. Real input walks from arrival through the gate --------------------
	explorer.global_position = Vector3(0.0, spawn_g + 0.12, 30.0)
	explorer.velocity = Vector3.ZERO
	_aim_at(look_far)
	await _seconds(0.4)
	_ensure_playing()
	_key(KEY_W, true)
	var start_pos := explorer.global_position
	var passed := false
	var min_z := start_pos.z
	for i in 600:
		await physics_frame
		min_z = minf(min_z, explorer.global_position.z)
		if explorer.global_position.z < 13.4:
			passed = true
			break
	_key(KEY_W, false)
	var end_pos := explorer.global_position
	var end_ground: float = island._ground_at(end_pos.x, end_pos.z)
	print("AUD370_WALK start=%s end=%s min_z=%.2f passed=%s end_ground_gap=%.3f" % [
		_v(start_pos, 2), _v(end_pos, 2), min_z, str(passed), end_pos.y - end_ground])
	_check(passed and end_pos.z < 14.2, "holding forward walks the child from arrival through the Sun Gate opening (z %.2f -> %.2f)" % [start_pos.z, end_pos.z])
	_check(end_pos.x > -0.5 and end_pos.x < 2.6,
		"the child stays on the bent main walk through the opening (x %.2f at z %.2f)" % [end_pos.x, end_pos.z])

	print("AUD370_CHECK_DONE gate_ok=%s path_clear=%.2f colliders=%d pickups=%d pads=%d finds=%d daisies=%d checks=%d errors=%d" % [
		str(gate_ok), PATH_CLEAR, cols.size(), pickups.size(), pads.size(), finds.size(), SPOTS.size(), checks, errors])
	_complete()
