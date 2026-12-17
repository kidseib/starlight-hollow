extends "res://tools/qa/qa_base.gd"

## Piece 373 audit: independent measurements of the 372 Market look pass.
## Reads everything from the live runtime and loaded GLBs. Read-only.
## Calls _complete() on its last line.

const WIDTH := 1280
const HEIGHT := 720
const PAD_RADIUS := 0.66
const PAD_BED := 1.6
const PICKUP_R := 0.45
const STONE_CIRCLE := Vector2(-13.0, 20.0)
const STONE_RADIUS := 3.8
const SPIRE_AT := Vector2(5.05, 0.25)
const SPICE_SEED := 0x3721
const SPOTS := [
	[5.5, -2.0, 0.66], [8.5, -2.0, 0.62], [3.5, -1.5, 0.64], [10.0, -3.5, 0.66],
	[3.0, 2.0, 0.60], [13.0, 1.5, 0.66], [12.5, 3.5, 0.60], [14.2, 5.5, 0.64],
	[14.5, 7.6, 0.62], [15.2, 10.0, 0.66], [14.6, 12.2, 0.60], [11.5, 16.2, 0.64],
	[9.5, 13.8, 0.66], [8.0, 14.5, 0.62], [16.5, 5.8, 0.62], [10.5, 15.6, 0.64],
]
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
const ARRIVAL := Vector2(15.0, -4.666667)
const HUB_ARRIVAL := Vector2(0.0, 30.0)
const PATH_CLEAR := 1.25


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


func _lane_dist(px: float, pz: float) -> Array:
	var best := 1.0e9
	var label := ""
	for i in range(LANE.size() - 1):
		var d := _seg_dist(px, pz, LANE[i], LANE[i + 1])
		if d < best:
			best = d
			label = "lane[%d-%d]" % [i, i + 1]
	return [best, label]


func _aabb_of(cs: CollisionShape3D) -> Array:
	var sh := cs.shape
	if sh == null:
		return []
	var xf := cs.global_transform
	if sh is ConcavePolygonShape3D:
		return [null, null, "ConcavePolygonShape3D", _owner_label(cs)]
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
		return [null, null, sh.get_class(), _owner_label(cs)]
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


func _owner_path(cs: CollisionShape3D) -> String:
	var parts: Array[String] = []
	var n: Node = cs
	for i in 4:
		if n == null:
			break
		parts.append(String(n.name))
		n = n.get_parent()
	return "/".join(parts)


func _point_aabb_dist(p: Vector3, mn: Vector3, mx: Vector3) -> float:
	var q := Vector3(clampf(p.x, mn.x, mx.x), clampf(p.y, mn.y, mx.y), clampf(p.z, mn.z, mx.z))
	return p.distance_to(q)


func _xz_box_dist(px: float, pz: float, mn: Vector3, mx: Vector3) -> float:
	var qx := clampf(px, mn.x, mx.x)
	var qz := clampf(pz, mn.z, mx.z)
	return Vector2(px, pz).distance_to(Vector2(qx, qz))


func _ray_tri(o: Vector3, d: Vector3, a: Vector3, b: Vector3, c: Vector3) -> float:
	var e1 := b - a
	var e2 := c - a
	var pv := d.cross(e2)
	var det := e1.dot(pv)
	if absf(det) < 0.0000001:
		return -1.0
	var inv := 1.0 / det
	var tv := o - a
	var u := tv.dot(pv) * inv
	if u < -0.0001 or u > 1.0001:
		return -1.0
	var qv := tv.cross(e1)
	var v := d.dot(qv) * inv
	if v < -0.0001 or u + v > 1.0001:
		return -1.0
	return e2.dot(qv) * inv


func _blocked(o: Vector3, target: Vector3, tris: Array) -> int:
	var d := target - o
	var hits := 0
	for tri: Array in tris:
		var t := _ray_tri(o, d, tri[0], tri[1], tri[2])
		if t > 0.0005 and t < 0.9995:
			hits += 1
	return hits


func _max_basis_diff(a: Basis, b: Basis) -> float:
	var worst := 0.0
	for col in 3:
		worst = maxf(worst, (a[col] - b[col]).length())
	return worst


func _shape_dist(sh: Shape3D, inv: Transform3D, wp: Vector3) -> float:
	var p: Vector3 = inv * wp
	if sh is BoxShape3D:
		var h := (sh as BoxShape3D).size * 0.5
		var q := Vector3(absf(p.x) - h.x, absf(p.y) - h.y, absf(p.z) - h.z)
		var out := Vector3(maxf(q.x, 0.0), maxf(q.y, 0.0), maxf(q.z, 0.0)).length()
		var ins := minf(maxf(q.x, maxf(q.y, q.z)), 0.0)
		return out + ins
	if sh is CylinderShape3D:
		var c := sh as CylinderShape3D
		var rad := sqrt(p.x * p.x + p.z * p.z) - c.radius
		var ver := absf(p.y) - c.height * 0.5
		var out2 := Vector2(maxf(rad, 0.0), maxf(ver, 0.0)).length()
		return out2 + minf(maxf(rad, ver), 0.0)
	if sh is SphereShape3D:
		return p.length() - (sh as SphereShape3D).radius
	if sh is CapsuleShape3D:
		var cap := sh as CapsuleShape3D
		var half := maxf(cap.height * 0.5 - cap.radius, 0.0)
		var qy := clampf(p.y, -half, half)
		return (p - Vector3(0.0, qy, 0.0)).length() - cap.radius
	return 1.0e9


func _capsule_gap(col: Dictionary, pos: Vector3) -> float:
	var best := 1.0e9
	for k in 11:
		var yy: float = pos.y + 0.05 + 1.40 * float(k) / 10.0
		var d := _shape_dist(col.shape, col.inv, Vector3(pos.x, yy, pos.z))
		best = minf(best, d)
	return best - 0.33


func _capsule_hits(space: PhysicsDirectSpaceState3D, pos: Vector3, excl: Array) -> Array:
	var cap := CapsuleShape3D.new()
	cap.radius = 0.33
	cap.height = 1.5
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = cap
	q.transform = Transform3D(Basis(), pos + Vector3(0.0, 0.75, 0.0))
	q.collision_mask = 1
	q.exclude = excl
	var out: Array = []
	for hit in space.intersect_shape(q, 16):
		var coln: Object = hit.collider
		if coln is Node:
			var nn := coln as Node
			var lbl := String(nn.name)
			if lbl.begins_with("@") and nn.get_parent() != null:
				lbl = "%s<%s>" % [lbl, String(nn.get_parent().name)]
			if lbl == "GroundCollision":
				continue
			out.append(lbl)
	return out


func _file_size(path: String) -> int:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return -1
	var n := f.get_length()
	f.close()
	return n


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

	# ---- 0. Asset files.
	print("AUD373_FILE spire=%d %s" % [_file_size("res://assets/models/market-lantern-spire.glb"), FileAccess.get_sha256("res://assets/models/market-lantern-spire.glb")])
	print("AUD373_FILE jar=%d %s" % [_file_size("res://assets/models/market-spice-jar.glb"), FileAccess.get_sha256("res://assets/models/market-spice-jar.glb")])

	# ---- 1. Spire mesh, node, material.
	var spire := world.find_child("MarketLanternSpire", false, false) as Node3D
	var jars := world.find_child("MarketSpiceJars", false, false) as MultiMeshInstance3D
	var spire_mi: MeshInstance3D = null
	if spire is MeshInstance3D:
		spire_mi = spire as MeshInstance3D
	elif spire != null:
		var sms := spire.find_children("*", "MeshInstance3D", true, false)
		if not sms.is_empty():
			spire_mi = sms[0] as MeshInstance3D
	var sverts: Array[Vector3] = []
	var slverts: Array[Vector3] = []
	var stris: Array = []
	var lmn := Vector3(1e9, 1e9, 1e9)
	var lmx := Vector3(-1e9, -1e9, -1e9)
	var wmn := Vector3(1e9, 1e9, 1e9)
	var wmx := Vector3(-1e9, -1e9, -1e9)
	var scol_n := 0
	if spire_mi != null and spire_mi.mesh != null:
		var arr := spire_mi.mesh.surface_get_arrays(0)
		var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
		var cols = arr[Mesh.ARRAY_COLOR]
		if cols != null:
			scol_n = cols.size()
		var xf := spire_mi.global_transform
		for v in verts:
			slverts.append(v)
			lmn = Vector3(minf(lmn.x, v.x), minf(lmn.y, v.y), minf(lmn.z, v.z))
			lmx = Vector3(maxf(lmx.x, v.x), maxf(lmx.y, v.y), maxf(lmx.z, v.z))
			var w: Vector3 = xf * v
			sverts.append(w)
			wmn = Vector3(minf(wmn.x, w.x), minf(wmn.y, w.y), minf(wmn.z, w.z))
			wmx = Vector3(maxf(wmx.x, w.x), maxf(wmx.y, w.y), maxf(wmx.z, w.z))
		for i in range(0, idx.size(), 3):
			stris.append([sverts[idx[i]], sverts[idx[i + 1]], sverts[idx[i + 2]]])
	print("AUD373_SPIRE surfaces=%d verts=%d tris=%d colours=%d local=[%s..%s] local_size=(%.4f,%.4f,%.4f) world=[%s..%s] world_size=(%.4f,%.4f,%.4f)" % [
		spire_mi.mesh.get_surface_count() if spire_mi != null and spire_mi.mesh != null else -1,
		sverts.size(), stris.size(), scol_n, _v(lmn, 4), _v(lmx, 4),
		lmx.x - lmn.x, lmx.y - lmn.y, lmx.z - lmn.z,
		_v(wmn, 4), _v(wmx, 4), wmx.x - wmn.x, wmx.y - wmn.y, wmx.z - wmn.z,
	])
	var mat: StandardMaterial3D = null
	if spire_mi != null and spire_mi.material_override is StandardMaterial3D:
		mat = spire_mi.material_override as StandardMaterial3D
	print("AUD373_SPIRE_NODE pos=%s expect_height=%.4f scale=%s yaw=%.4f children=%d shadow=%d" % [
		_v(spire.global_position, 4), float(world.height_at(SPIRE_AT.x, SPIRE_AT.y)),
		_v(spire.global_transform.basis.get_scale(), 4), spire.rotation.y, spire.get_child_count(), spire_mi.cast_shadow if spire_mi != null else -1,
	])
	print("AUD373_MAT shared_with_jars=%s albedo=%s vcol=%s roughness=%.3f metallic_specular=%.3f rim=%s rim_amt=%.3f rim_tint=%.3f" % [
		str(jars != null and spire_mi != null and jars.material_override == spire_mi.material_override),
		str(mat.albedo_color) if mat != null else "null",
		str(mat.vertex_color_use_as_albedo) if mat != null else "null",
		mat.roughness if mat != null else -1.0, mat.metallic_specular if mat != null else -1.0,
		str(mat.rim_enabled) if mat != null else "null", mat.rim if mat != null else -1.0, mat.rim_tint if mat != null else -1.0,
	])
	for nm in ["MarketLanternSpire", "MarketSpiceJars"]:
		var node: Node = world.find_child(nm, false, false)
		if node == null:
			continue
		var bodies: int = node.find_children("*", "CollisionShape3D", true, false).size() + (1 if node is CollisionShape3D else 0)
		var areas: int = node.find_children("*", "Area3D", true, false).size() + (1 if node is Area3D else 0)
		var zaps: int = node.find_children("*", "ZapTarget", true, false).size() + (1 if node is ZapTarget else 0)
		var lights: int = node.find_children("*", "Light3D", true, false).size() + (1 if node is Light3D else 0)
		var scripts := 1 if node.get_script() != null else 0
		for ch in node.find_children("*", "", true, false):
			if ch.get_script() != null:
				scripts += 1
		var geoms: Array = []
		if node is GeometryInstance3D:
			geoms.append(node)
		geoms.append_array(node.find_children("*", "GeometryInstance3D", true, false))
		var shadow_off := true
		for g in geoms:
			if (g as GeometryInstance3D).cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
				shadow_off = false
		print("AUD373_NEW name=%s bodies=%d areas=%d zaps=%d lights=%d scripts=%d geoms=%d shadow_off=%s" % [nm, bodies, areas, zaps, lights, scripts, geoms.size(), str(shadow_off)])
		_check(bodies == 0 and areas == 0 and zaps == 0 and lights == 0 and scripts == 0, "%s adds no collider, Area3D, ZapTarget, light or script" % nm)
		_check(not geoms.is_empty() and shadow_off, "%s geometry casts no shadow" % nm)

	# Ground contact of the spire base ring.
	var bottom_n := 0
	var gh_min := 1e9
	var gh_max := -1e9
	var gh_sum := 0.0
	var gray_min := 1e9
	var gray_max := -1e9
	var base_hits := {}
	var space0 := explorer.get_world_3d().direct_space_state
	if not sverts.is_empty():
		for i in sverts.size():
			if slverts[i].y <= lmn.y + 0.001:
				bottom_n += 1
				var wv := sverts[i]
				var th: float = float(island._ground_at(wv.x, wv.z))
				var ray0 := PhysicsRayQueryParameters3D.create(Vector3(wv.x, 60.0, wv.z), Vector3(wv.x, -60.0, wv.z), 1)
				ray0.exclude = [explorer.get_rid()]
				var hit0 := space0.intersect_ray(ray0)
				var tr := -1e9
				var hname := "none"
				if not hit0.is_empty():
					tr = hit0.position.y
					var hc: Node = hit0.collider
					hname = String(hc.name)
					if hc.get_parent() != null:
						hname = "%s/%s" % [String(hc.get_parent().name), hname]
				base_hits[hname] = int(base_hits.get(hname, 0)) + 1
				var gaph: float = wv.y - float(world.height_at(wv.x, wv.z))
				gh_min = minf(gh_min, gaph)
				gh_max = maxf(gh_max, gaph)
				gh_sum += gaph
				var gapr: float = wv.y - tr
				gray_min = minf(gray_min, gapr)
				gray_max = maxf(gray_max, gapr)
	print("AUD373_GROUND spire_y=%.4f height_at=%.4f origin_gap=%.4f bottom_local_y=%.3f bottom_verts=%d gap_height_at=%.4f..%.4f(mean %.4f) gap_ray=%.4f..%.4f hits=%s" % [
		spire.global_position.y, float(world.height_at(SPIRE_AT.x, SPIRE_AT.y)), spire.global_position.y - float(world.height_at(SPIRE_AT.x, SPIRE_AT.y)),
		lmn.y, bottom_n, gh_min, gh_max, gh_sum / maxf(float(bottom_n), 1.0), gray_min, gray_max, str(base_hits),
	])

	# ---- 2. Spire vs real PATHS and the bowed lane.
	var all_min := 1e9
	var all_label := ""
	var walk_n := 0
	var walk_min := 1e9
	var walk_label := ""
	var walk_bad := 0
	var pillar_n := 0
	var pillar_min := 1e9
	var pillar_label := ""
	var pillar_bad := 0
	var overhead_min := 1e9
	var overhead_label := ""
	var lane_all_min := 1e9
	var lane_all_label := ""
	var lane_walk_min := 1e9
	var lane_walk_label := ""
	var lane_walk_bad := 0
	var lane_pillar_min := 1e9
	var lane_pillar_label := ""
	var lane_pillar_bad := 0
	var lane_overhead_min := 1e9
	var lane_overhead_label := ""
	for i in sverts.size():
		var wv2 := sverts[i]
		var ly: float = slverts[i].y
		var axis_r := Vector2(wv2.x - SPIRE_AT.x, wv2.z - SPIRE_AT.y).length()
		var pd := _path_dist(wv2.x, wv2.z)
		var ld := _lane_dist(wv2.x, wv2.z)
		if float(pd[0]) < all_min:
			all_min = float(pd[0])
			all_label = str(pd[1])
		if float(ld[0]) < lane_all_min:
			lane_all_min = float(ld[0])
			lane_all_label = str(ld[1])
		if ly < 3.0:
			walk_n += 1
			if float(pd[0]) < walk_min:
				walk_min = float(pd[0])
				walk_label = "%s at (%s)" % [str(pd[1]), _v(wv2)]
			if float(pd[0]) < PATH_CLEAR:
				walk_bad += 1
			if float(ld[0]) < lane_walk_min:
				lane_walk_min = float(ld[0])
				lane_walk_label = "%s at (%s)" % [str(ld[1]), _v(wv2)]
			if float(ld[0]) < PATH_CLEAR:
				lane_walk_bad += 1
		if ly <= 4.85 and axis_r <= 0.62:
			pillar_n += 1
			if float(pd[0]) < pillar_min:
				pillar_min = float(pd[0])
				pillar_label = "%s at (%s)" % [str(pd[1]), _v(wv2)]
			if float(pd[0]) < PATH_CLEAR:
				pillar_bad += 1
			if float(ld[0]) < lane_pillar_min:
				lane_pillar_min = float(ld[0])
				lane_pillar_label = "%s at (%s)" % [str(ld[1]), _v(wv2)]
			if float(ld[0]) < PATH_CLEAR:
				lane_pillar_bad += 1
		if float(pd[0]) < PATH_CLEAR and ly < overhead_min:
			overhead_min = ly
			overhead_label = "%s at (%s)" % [str(pd[1]), _v(wv2)]
		if float(ld[0]) < PATH_CLEAR and ly < lane_overhead_min:
			lane_overhead_min = ly
			lane_overhead_label = "%s at (%s)" % [str(ld[1]), _v(wv2)]
	print("AUD373_SPIRE_PATH all_min=%.4f(%s) walking_n=%d walk_min=%.4f(%s) under1p25=%d pillar_n=%d pillar_min=%.4f(%s) pillar_under=%d overhead_lowest_local=%.3f(%s)" % [
		all_min, all_label, walk_n, walk_min, walk_label, walk_bad, pillar_n, pillar_min, pillar_label, pillar_bad, overhead_min, overhead_label,
	])
	print("AUD373_SPIRE_LANE all_min=%.4f(%s) walk_min=%.4f(%s) under1p25=%d pillar_min=%.4f(%s) pillar_under=%d overhead_lowest_local=%.3f(%s)" % [
		lane_all_min, lane_all_label, lane_walk_min, lane_walk_label, lane_walk_bad, lane_pillar_min, lane_pillar_label, lane_pillar_bad, lane_overhead_min, lane_overhead_label,
	])

	# ---- 3. Colliders.
	var cols: Array = []
	var col_classes := {}
	var total_shapes := 0
	var skipped_large := 0
	var stack: Array = [game]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		if cur is CollisionShape3D:
			total_shapes += 1
			var cs := cur as CollisionShape3D
			var cls := cs.shape.get_class() if cs.shape != null else "null"
			col_classes[cls] = int(col_classes.get(cls, 0)) + 1
			var info := _aabb_of(cs)
			if info.size() >= 4 and info[0] != null:
				var cmn: Vector3 = info[0]
				var cmx: Vector3 = info[1]
				var sz := cmx - cmn
				if sz.x < 40.0 and sz.z < 40.0 and sz.y < 12.0:
					var layer := 0
					if cs.get_parent() is CollisionObject3D:
						layer = (cs.get_parent() as CollisionObject3D).collision_layer
					cols.append({"mn": cmn, "mx": cmx, "kind": info[2], "owner": info[3], "path": _owner_path(cs), "layer": layer, "parent": String(cs.get_parent().name) if cs.get_parent() != null else "?", "shape": cs.shape, "inv": cs.global_transform.affine_inverse(), "body_parent": String(cs.get_parent().get_parent().name) if cs.get_parent() != null and cs.get_parent().get_parent() != null else "?"})
				else:
					skipped_large += 1
		for ch in cur.get_children():
			stack.append(ch)
	print("AUD373_COLLIDERS total_shapes=%d scanned=%d skipped_large_or_unsupported=%d classes=%s" % [total_shapes, cols.size(), skipped_large, str(col_classes)])
	var inside := 0
	var nearest := 1e9
	var nearest_label := ""
	var near_by_key := {"StallCollider": 1e9, "Curio": 1e9, "FunPickup": 1e9, "PopPad": 1e9, "MeadowSunGate": 1e9, "MoonMarket": 1e9, "MarketFocal": 1e9, "VillageStall": 1e9}
	for wv3 in sverts:
		for col: Dictionary in cols:
			var cmn2: Vector3 = col.mn
			var cmx2: Vector3 = col.mx
			if wv3.x >= cmn2.x and wv3.x <= cmx2.x and wv3.y >= cmn2.y and wv3.y <= cmx2.y and wv3.z >= cmn2.z and wv3.z <= cmx2.z:
				inside += 1
			var dd := _point_aabb_dist(wv3, cmn2, cmx2)
			if dd < nearest:
				nearest = dd
				nearest_label = "%s:%s" % [col.owner, col.kind]
			for key in near_by_key.keys():
				if String(col.owner).contains(key) or String(col.path).contains(key):
					if dd < float(near_by_key[key]):
						near_by_key[key] = dd
	print("AUD373_SPIRE_COL inside=%d nearest=%.4f(%s) by_key=%s" % [inside, nearest, nearest_label, str(near_by_key)])
	var seen_auto := {}
	for colx: Dictionary in cols:
		if String(colx.owner).contains("<@Node3D@") and not seen_auto.has(String(colx.owner)):
			seen_auto[String(colx.owner)] = true
			print("AUD373_AUTO_COL owner=%s path=%s kind=%s aabb=[%s..%s] y=[%.2f..%.2f]" % [colx.owner, colx.path, colx.kind, _v(colx.mn, 2), _v(colx.mx, 2), colx.mn.y, colx.mx.y])

	# ---- 4. Hub pieces.
	var fun = island.get("fun_pass")
	var pickups: Array = []
	var pads: Array[Vector3] = []
	var pots: Array[Vector3] = []
	var puffs: Array[Vector3] = []
	if fun != null:
		for p in fun.pickups:
			if p is Dictionary:
				var b = p.get("base")
				if b is Vector3:
					pickups.append({"pos": b, "crouch": bool(p.get("crouch_only", false)), "walk_in": bool(p.get("walk_in", false)), "big": bool(p.get("big", false))})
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
	var portals: Array[Vector3] = []
	for portal in island.get("portals"):
		if portal is Node3D:
			portals.append((portal as Node3D).global_position)
	var lantern := game.find_child("ReturnLantern", true, false) as Node3D
	var bell := game.find_child("MarketBell", true, false) as Node3D
	var lantern_pos: Vector3 = lantern.global_position if lantern != null else Vector3(-8.5, 0, 10.5)
	var bell_pos: Vector3 = bell.global_position if bell != null else Vector3(5.3, 2.4, 6.2)
	var stall_centres: Array[Vector3] = []
	for spec: Dictionary in VillageStalls.STALLS:
		var at: Vector2 = spec.at
		stall_centres.append(Vector3(at.x, float(world.height_at(at.x, at.y)) + 1.2, at.y))
	var focal_at := Vector3(6.95, float(world.height_at(6.95, 10.9)) + 2.0, 10.9)
	var moon_market := game.find_child("MoonMarket", true, false) as Node3D
	var moon_pos: Vector3 = moon_market.global_position if moon_market != null else Vector3(11.0, -0.489, 10.0)
	var sun_gate := world.find_child("MeadowSunGate", true, false) as Node3D
	var star_tree := world.find_child("star_tree_alpha8", true, false) as Node3D
	var elevated_n := 0
	var crouch_n := 0
	for pk: Dictionary in pickups:
		var ppos: Vector3 = pk.pos
		var above: float = ppos.y - float(world.height_at(ppos.x, ppos.z))
		if above > 1.1:
			elevated_n += 1
		if bool(pk.crouch):
			crouch_n += 1
	print("AUD373_HUB pickups=%d elevated=%d crouch_only=%d pads=%d pots=%d puffs=%d finds=%d portals=%d stalls=%d lantern=%s bell=%s moon=%s sun_gate=%s star_tree=%s" % [
		pickups.size(), elevated_n, crouch_n, pads.size(), pots.size(), puffs.size(), finds.size(), portals.size(), stall_centres.size(),
		_v(lantern_pos, 2), _v(bell_pos, 2), _v(moon_pos, 2),
		_v(sun_gate.global_position, 2) if sun_gate != null else "missing", _v(star_tree.global_position, 2) if star_tree != null else "missing",
	])
	var low_verts: Array[Vector3] = []
	for i in sverts.size():
		if slverts[i].y < 3.0:
			low_verts.append(sverts[i])
	# Spire clearances.
	var pk_base_min := 1e9
	var pk_base_label := ""
	var pk_orb_min := 1e9
	var pk_orb_label := ""
	var pk_low_h_min := 1e9
	var pk_low_h_label := ""
	var pk_045_min := 1e9
	var pk_045_label := ""
	for i in pickups.size():
		var ppos2: Vector3 = pickups[i].pos
		var orb: Vector3 = ppos2 + Vector3(0, 0.88, 0)
		var mid: Vector3 = ppos2 + Vector3(0, 0.45, 0)
		for wv4 in sverts:
			var dd2 := wv4.distance_to(ppos2)
			if dd2 < pk_base_min:
				pk_base_min = dd2
				pk_base_label = "pickup%d%s y=%.3f above_ground=%.3f" % [i, "elev" if float(ppos2.y - float(world.height_at(ppos2.x, ppos2.z))) > 1.1 else ("crouch" if bool(pickups[i].crouch) else ""), ppos2.y, ppos2.y - float(world.height_at(ppos2.x, ppos2.z))]
			var dd3 := wv4.distance_to(orb)
			if dd3 < pk_orb_min:
				pk_orb_min = dd3
				pk_orb_label = "pickup%d" % i
			var dd45 := wv4.distance_to(mid)
			if dd45 < pk_045_min:
				pk_045_min = dd45
				pk_045_label = "pickup%d" % i
		for wv5 in low_verts:
			var dh := Vector2(wv5.x, wv5.z).distance_to(Vector2(ppos2.x, ppos2.z))
			if dh < pk_low_h_min:
				pk_low_h_min = dh
				pk_low_h_label = "pickup%d" % i
	var pad_disc_min := 1e9
	var pad_bed_min := 1e9
	var pad_centre_min := 1e9
	var pad_i := -1
	for i in pads.size():
		for wv6 in low_verts:
			var dc := Vector2(wv6.x, wv6.z).distance_to(Vector2(pads[i].x, pads[i].z))
			pad_centre_min = minf(pad_centre_min, dc)
			if dc - PAD_RADIUS < pad_disc_min:
				pad_disc_min = dc - PAD_RADIUS
				pad_i = i
			pad_bed_min = minf(pad_bed_min, dc - PAD_BED)
	var find_h_min := 1e9
	var find_h_label := ""
	var find_3d_min := 1e9
	var find_3d_label := ""
	for f: Dictionary in finds:
		var fp: Vector3 = f.pos
		for wv7 in sverts:
			var d3 := wv7.distance_to(fp + Vector3(0, 0.5, 0))
			if d3 < find_3d_min:
				find_3d_min = d3
				find_3d_label = str(f.name)
		for wv8 in low_verts:
			var dh2 := Vector2(wv8.x, wv8.z).distance_to(Vector2(fp.x, fp.z))
			if dh2 < find_h_min:
				find_h_min = dh2
				find_h_label = str(f.name)
	var circ_min := 1e9
	var lant_min := 1e9
	var bell_min := 1e9
	var stall_min := 1e9
	var stall_label := ""
	var portal_min := 1e9
	var portal_label := ""
	var focal_min := 1e9
	var moon_min := 1e9
	var gate_min := 1e9
	var tree_min := 1e9
	for wv9 in low_verts:
		circ_min = minf(circ_min, Vector2(wv9.x, wv9.z).distance_to(STONE_CIRCLE))
		lant_min = minf(lant_min, Vector2(wv9.x, wv9.z).distance_to(Vector2(lantern_pos.x, lantern_pos.z)))
		bell_min = minf(bell_min, Vector2(wv9.x, wv9.z).distance_to(Vector2(bell_pos.x, bell_pos.z)))
		focal_min = minf(focal_min, Vector2(wv9.x, wv9.z).distance_to(Vector2(focal_at.x, focal_at.z)))
		moon_min = minf(moon_min, Vector2(wv9.x, wv9.z).distance_to(Vector2(moon_pos.x, moon_pos.z)))
		if sun_gate != null:
			gate_min = minf(gate_min, Vector2(wv9.x, wv9.z).distance_to(Vector2(sun_gate.global_position.x, sun_gate.global_position.z)))
		if star_tree != null:
			tree_min = minf(tree_min, Vector2(wv9.x, wv9.z).distance_to(Vector2(star_tree.global_position.x, star_tree.global_position.z)))
	for i in stall_centres.size():
		for wv10 in low_verts:
			var ds := Vector2(wv10.x, wv10.z).distance_to(Vector2(stall_centres[i].x, stall_centres[i].z))
			if ds < stall_min:
				stall_min = ds
				stall_label = "stall%d" % i
	for i in portals.size():
		for wv11 in low_verts:
			var dp := Vector2(wv11.x, wv11.z).distance_to(Vector2(portals[i].x, portals[i].z))
			if dp < portal_min:
				portal_min = dp
				portal_label = "portal%d" % i
	var find_all_h_min := 1e9
	var find_all_h_label := ""
	for f3: Dictionary in finds:
		var fp4: Vector3 = f3.pos
		for wv16 in sverts:
			var dall := Vector2(wv16.x, wv16.z).distance_to(Vector2(fp4.x, fp4.z))
			if dall < find_all_h_min:
				find_all_h_min = dall
				find_all_h_label = str(f3.name)
	print("AUD373_SPIRE_CLEAR pickup_orb_centre=%.3f(%s) pickup_base_plus_0p45=%.3f(%s) pickup_base_plus_0p88=%.3f(%s) pickup_low_h=%.3f(%s) pad_disc=%.3f(pad%d centre %.3f) pad_bed=%.3f find_low_h=%.3f(%s) find_all_h=%.3f(%s) find_3d=%.3f(%s) circle=%.3f lantern=%.3f bell=%.3f stall_centre=%.3f(%s) portal=%.3f(%s) focal=%.3f moon=%.3f sun_gate=%.3f star_tree=%.3f" % [
		pk_base_min, pk_base_label, pk_045_min, pk_045_label, pk_orb_min, pk_orb_label, pk_low_h_min, pk_low_h_label, pad_disc_min, pad_i, pad_centre_min, pad_bed_min,
		find_h_min, find_h_label, find_all_h_min, find_all_h_label, find_3d_min, find_3d_label, circ_min, lant_min, bell_min, stall_min, stall_label, portal_min, portal_label, focal_min, moon_min, gate_min, tree_min,
	])

	# ---- 5. Jars.
	var jverts: Array[Vector3] = []
	var jfoot := 0.0
	var jtop := -1e9
	var jbot := 1e9
	var jok := false
	if jars != null and jars.multimesh != null and jars.multimesh.mesh != null:
		var jmm := jars.multimesh
		var jm := jmm.mesh
		var jarrs := jm.surface_get_arrays(0)
		var jcols = jarrs[Mesh.ARRAY_COLOR]
		var jvs: PackedVector3Array = jarrs[Mesh.ARRAY_VERTEX]
		for v in jvs:
			jverts.append(v)
			jfoot = maxf(jfoot, Vector2(v.x, v.z).length())
			jtop = maxf(jtop, v.y)
			jbot = minf(jbot, v.y)
		print("AUD373_JAR_MESH surfaces=%d verts=%d colours=%d foot=%.4f height=%.4f bottom=%.4f instances=%d use_colors=%s shadow=%d" % [
			jm.get_surface_count(), jvs.size(), 0 if jcols == null else jcols.size(), jfoot, jtop, jbot, jmm.instance_count, str(jmm.use_colors), jars.cast_shadow,
		])
		jok = true
		var rng_good := RandomNumberGenerator.new()
		rng_good.seed = SPICE_SEED
		var rng_wrong := RandomNumberGenerator.new()
		rng_wrong.seed = SPICE_SEED
		var placed := 0
		var seed_ok := 0
		var seed_err := 0.0
		var wrong_ok := 0
		var wrong_err := 0.0
		var j_path_min := 1e9
		var j_path_i := -1
		var j_path_bad := 0
		var j_lane_min := 1e9
		var j_lane_i := -1
		var j_lane_bad := 0
		var j_pad_min := 1e9
		var j_pad_i := -1
		var j_pick_min := 1e9
		var j_pick_i := -1
		var j_find_min := 1e9
		var j_find_i := -1
		var j_col_min := 1e9
		var j_col_i := -1
		var j_col_hits := 0
		var j_vert_inside := 0
		var j_hub_min := 1e9
		var j_hub_label := ""
		var j_ground_err := 0.0
		var j_gap_min := 1e9
		var j_gap_max := -1e9
		var j_stall_min := 1e9
		var j_spire_min := 1e9
		for i in jmm.instance_count:
			var xf := jmm.get_instance_transform(i)
			var px := xf.origin.x
			var pz := xf.origin.z
			var sc := xf.basis.get_scale().x
			var foot := jfoot * sc
			var spot: Array = SPOTS[i]
			if Vector2(px - float(spot[0]), pz - float(spot[1])).length() < 0.01 and absf(sc - float(spot[2])) < 0.001:
				placed += 1
			var yaw_g: float = rng_good.randf() * TAU
			var ysf_g: float = rng_good.randf_range(0.92, 1.08)
			var basis_g := Basis(Vector3.UP, yaw_g).scaled(Vector3(sc, sc * ysf_g, sc))
			var origin_g := Vector3(float(spot[0]), float(world.height_at(float(spot[0]), float(spot[1]))) - 0.02, float(spot[1]))
			var eg := maxf(_max_basis_diff(xf.basis, basis_g), xf.origin.distance_to(origin_g))
			seed_err = maxf(seed_err, eg)
			if eg < 0.0005:
				seed_ok += 1
			var ysf_w: float = rng_wrong.randf_range(0.92, 1.08)
			var yaw_w: float = rng_wrong.randf() * TAU
			var basis_w := Basis(Vector3.UP, yaw_w).scaled(Vector3(sc, sc * ysf_w, sc))
			var ew := maxf(_max_basis_diff(xf.basis, basis_w), xf.origin.distance_to(origin_g))
			wrong_err = maxf(wrong_err, ew)
			if ew < 0.0005:
				wrong_ok += 1
			var pd2 := _path_dist(px, pz)
			var edge: float = float(pd2[0]) - foot
			if edge < j_path_min:
				j_path_min = edge
				j_path_i = i
			if edge < PATH_CLEAR:
				j_path_bad += 1
			var ld2 := _lane_dist(px, pz)
			var ledge: float = float(ld2[0]) - foot
			if ledge < j_lane_min:
				j_lane_min = ledge
				j_lane_i = i
			if ledge < PATH_CLEAR:
				j_lane_bad += 1
			for p in pads:
				var gap := Vector2(px, pz).distance_to(Vector2(p.x, p.z)) - foot - PAD_BED
				if gap < j_pad_min:
					j_pad_min = gap
					j_pad_i = i
			for j in pickups.size():
				var ppos3: Vector3 = pickups[j].pos
				var clear := Vector2(px, pz).distance_to(Vector2(ppos3.x, ppos3.z)) - foot - PICKUP_R
				if clear < j_pick_min:
					j_pick_min = clear
					j_pick_i = j
			for j in finds.size():
				var fp2: Vector3 = finds[j].pos
				var fd: float = Vector2(px, pz).distance_to(Vector2(fp2.x, fp2.z)) - foot
				if fd < j_find_min:
					j_find_min = fd
					j_find_i = j
			for col2: Dictionary in cols:
				var dc2: float = _xz_box_dist(px, pz, col2.mn, col2.mx) - foot
				if dc2 < j_col_min:
					j_col_min = dc2
					j_col_i = i
				if dc2 < 0.0 and xf.origin.y < col2.mx.y and xf.origin.y + jtop * sc > col2.mn.y:
					j_col_hits += 1
			for v2 in jverts:
				var wv12: Vector3 = xf * v2
				for col3: Dictionary in cols:
					if wv12.x > col3.mn.x and wv12.x < col3.mx.x and wv12.y > col3.mn.y and wv12.y < col3.mx.y and wv12.z > col3.mn.z and wv12.z < col3.mx.z:
						j_vert_inside += 1
			for sc3 in stall_centres:
				j_stall_min = minf(j_stall_min, Vector2(px, pz).distance_to(Vector2(sc3.x, sc3.z)) - foot)
			# Jars vs spire geometry (any height) horizontal.
			for wv13 in sverts:
				var dsx := Vector2(px, pz).distance_to(Vector2(wv13.x, wv13.z)) - foot
				j_spire_min = minf(j_spire_min, dsx)
			var d_lantern := Vector2(px, pz).distance_to(Vector2(lantern_pos.x, lantern_pos.z)) - foot
			var d_circle := Vector2(px, pz).distance_to(STONE_CIRCLE) - STONE_RADIUS - foot
			var d_spawn := Vector2(px, pz).distance_to(HUB_ARRIVAL) - foot
			var d_bell := Vector2(px, pz).distance_to(Vector2(bell_pos.x, bell_pos.z)) - 1.0 - foot
			var d_portal := 1e9
			for portal in portals:
				d_portal = minf(d_portal, Vector2(px, pz).distance_to(Vector2(portal.x, portal.z)))
			var cand := [[d_lantern, "dark_lantern"], [d_circle, "stone_circle"], [d_spawn, "spawn"], [d_bell, "bell"], [d_portal - foot, "portal"]]
			for p in pots:
				cand.append([Vector2(px, pz).distance_to(Vector2(p.x, p.z)) - foot - 0.35, "pot"])
			for p in puffs:
				cand.append([Vector2(px, pz).distance_to(Vector2(p.x, p.z)) - foot - 0.35, "puff"])
			for hc: Array in cand:
				if float(hc[0]) < j_hub_min:
					j_hub_min = float(hc[0])
					j_hub_label = str(hc[1])
			var gx: float = float(world.height_at(px, pz))
			j_ground_err = maxf(j_ground_err, absf(xf.origin.y - (gx - 0.02)))
			var bgap: float = (xf.origin.y + jbot * sc) - gx
			j_gap_min = minf(j_gap_min, bgap)
			j_gap_max = maxf(j_gap_max, bgap)
		print("AUD373_JAR placed=%d seed_yaw_first=%d/%d err=%.6f reverse=%d/%d min_err=%.4f" % [placed, seed_ok, SPOTS.size(), seed_err, wrong_ok, SPOTS.size(), wrong_err])
		print("AUD373_JAR_CLEAR path_edge=%.3f(i%d) under1p25=%d lane_edge=%.3f(i%d) under1p25=%d pad_bed=%.3f(i%d) pickup=%.3f(i%d) find=%.3f(i%d) collider=%.3f(i%d) hits=%d verts_inside=%d hub=%.3f(%s) stall=%.3f spire=%.3f ground_err=%.5f bottom_gap=[%.4f..%.4f]" % [
			j_path_min, j_path_i, j_path_bad, j_lane_min, j_lane_i, j_lane_bad, j_pad_min, j_pad_i, j_pick_min, j_pick_i, j_find_min, j_find_i,
			j_col_min, j_col_i, j_col_hits, j_vert_inside, j_hub_min, j_hub_label, j_stall_min, j_spire_min, j_ground_err, j_gap_min, j_gap_max,
		])

	# ---- 6. Arrival framing and occlusion (PATH5 arrival + hub arrival).
	var targets: Array = []
	targets.append(["dark_lantern", Vector3(lantern_pos.x, lantern_pos.y + 0.8, lantern_pos.z)])
	targets.append(["stone_circle", Vector3(STONE_CIRCLE.x, float(world.height_at(STONE_CIRCLE.x, STONE_CIRCLE.y)) + 1.4, STONE_CIRCLE.y)])
	targets.append(["market_bell", bell_pos + Vector3(0, 0.1, 0)])
	for f2: Dictionary in finds:
		var fp3: Vector3 = f2.pos
		targets.append(["find_" + str(f2.name), Vector3(fp3.x, fp3.y + 0.5, fp3.z)])
	for i in portals.size():
		targets.append(["portal%d" % i, portals[i] + Vector3(0, 2.2, 0)])
	for i in pads.size():
		targets.append(["pad%d" % i, pads[i] + Vector3(0, 0.5, 0)])
	for i in pickups.size():
		var ppos4: Vector3 = pickups[i].pos
		targets.append(["pickup%d" % i, ppos4 + Vector3(0, 0.88, 0)])
	for i in stall_centres.size():
		targets.append(["stall%d" % i, stall_centres[i]])
	targets.append(["focal_canopy", focal_at])
	targets.append(["moon_market", moon_pos + Vector3(0, 1.5, 0)])
	targets.append(["sun_gate", Vector3(0.55, float(world.height_at(0.55, 14.2)) + 4.0, 14.2)])
	targets.append(["star_tree_trunk", Vector3(0.0, float(world.height_at(0.0, 5.5)) + 2.0, 5.5)])
	for i in LANE.size():
		targets.append(["lane%d" % i, Vector3(LANE[i].x, float(world.height_at(LANE[i].x, LANE[i].y)) + 0.15, LANE[i].y)])
	for wp in [[1.1, 11.0], [1.8, 14.0], [0.8, 17.0], [0.0, 8.0], [0.0, 5.0]]:
		targets.append(["hub_way_z%d" % int(wp[1]), Vector3(float(wp[0]), float(world.height_at(float(wp[0]), float(wp[1]))) + 0.15, float(wp[1]))])
	# Broader: sample existing market piece AABBs.
	var broad: Array = []
	for nm2 in ["MarketRead346", "MarketFocal334", "MarketBell", "MoonMarket", "MeadowSunGate", "VillageStall0", "VillageStall1", "VillageStall2", "VillageStall3", "star_tree_alpha8"]:
		var mr := world.find_child(nm2, true, false)
		if mr == null:
			continue
		var mn3 := Vector3(1e9, 1e9, 1e9)
		var mx3 := Vector3(-1e9, -1e9, -1e9)
		var meshes2: Array = []
		if mr is MeshInstance3D:
			meshes2.append(mr)
		meshes2.append_array((mr as Node3D).find_children("*", "MeshInstance3D", true, false))
		for m3 in meshes2:
			var mi3 := m3 as MeshInstance3D
			if mi3.mesh == null:
				continue
			var abb: AABB = mi3.global_transform * mi3.mesh.get_aabb()
			mn3 = Vector3(minf(mn3.x, abb.position.x), minf(mn3.y, abb.position.y), minf(mn3.z, abb.position.z))
			mx3 = Vector3(maxf(mx3.x, abb.end.x), maxf(mx3.y, abb.end.y), maxf(mx3.z, abb.end.z))
		if mn3.x < 1e8:
			for ix in 5:
				for iy in 3:
					for iz in 3:
						broad.append([nm2, Vector3(lerpf(mn3.x, mx3.x, float(ix) / 4.0), lerpf(mn3.y, mx3.y, float(iy) / 2.0), lerpf(mn3.z, mx3.z, float(iz) / 2.0))])
	explorer.third_person = true
	explorer.set_active(true)
	var arr_g: float = float(island._ground_at(ARRIVAL.x, ARRIVAL.y))
	var look_arr := Vector3(5.6, float(world.height_at(5.6, 1.0)) + 5.2, 1.0)
	explorer.global_position = Vector3(ARRIVAL.x, arr_g + 0.12, ARRIVAL.y)
	explorer.velocity = Vector3.ZERO
	_aim_at(look_arr)
	await _seconds(0.8)
	explorer.camera.make_current()
	await _frames(12)
	var cam: Camera3D = explorer.camera
	var cam_arr := cam.global_position
	print("AUD373_CAM arrival=%s child=%s look=%s" % [_v(cam_arr), _v(explorer.global_position), _v(look_arr, 2)])
	var sx0 := 1e9
	var sx1 := -1e9
	var sy0 := 1e9
	var sy1 := -1e9
	var in_frustum := 0
	for wv14 in sverts:
		if cam.is_position_in_frustum(wv14):
			in_frustum += 1
		var sp := cam.unproject_position(wv14)
		sx0 = minf(sx0, sp.x)
		sx1 = maxf(sx1, sp.x)
		sy0 = minf(sy0, sp.y)
		sy1 = maxf(sy1, sp.y)
	print("AUD373_FRAME in_frustum=%d/%d screen=[%.1f..%.1f]x[%.1f..%.1f] cover=%.3f x %.3f" % [
		in_frustum, sverts.size(), sx0, sx1, sy0, sy1, (sx1 - sx0) / WIDTH, (sy1 - sy0) / HEIGHT,
	])
	var blocked: Array = []
	for t: Array in targets:
		if _blocked(cam_arr, t[1], stris) > 0:
			blocked.append(str(t[0]))
	var broad_tot := {}
	var broad_hit := {}
	for t2: Array in broad:
		var cat := str(t2[0])
		broad_tot[cat] = int(broad_tot.get(cat, 0)) + 1
		if _blocked(cam_arr, t2[1], stris) > 0:
			broad_hit[cat] = int(broad_hit.get(cat, 0)) + 1
	print("AUD373_OCC_ARR targets=%d blocked=%d list=%s broad_blocked=%s broad_tot=%s" % [targets.size(), blocked.size(), str(blocked), str(broad_hit), str(broad_tot)])
	_check(blocked.is_empty(), "spire blocks none of the %d arrival targets from PATH5 arrival" % targets.size())
	_check(in_frustum == sverts.size(), "every spire vertex is in the arrival frustum (%d/%d)" % [in_frustum, sverts.size()])

	var hub_g: float = float(island._ground_at(HUB_ARRIVAL.x, HUB_ARRIVAL.y))
	var look_hub := Vector3(0.55, float(island._ground_at(0.55, 12.0)) + 5.6, 12.0)
	explorer.global_position = Vector3(HUB_ARRIVAL.x, hub_g + 0.12, HUB_ARRIVAL.y)
	explorer.velocity = Vector3.ZERO
	_aim_at(look_hub)
	await _seconds(0.8)
	explorer.camera.make_current()
	await _frames(12)
	var hcam: Camera3D = explorer.camera
	var hblocked: Array = []
	for t: Array in targets:
		if _blocked(hcam.global_position, t[1], stris) > 0:
			hblocked.append(str(t[0]))
	var hx0 := 1e9
	var hx1 := -1e9
	var hy0 := 1e9
	var hy1 := -1e9
	var h_in := 0
	for wv17 in sverts:
		if hcam.is_position_in_frustum(wv17):
			h_in += 1
		var hsp := hcam.unproject_position(wv17)
		hx0 = minf(hx0, hsp.x)
		hx1 = maxf(hx1, hsp.x)
		hy0 = minf(hy0, hsp.y)
		hy1 = maxf(hy1, hsp.y)
	print("AUD373_OCC_HUB cam=%s targets=%d blocked=%d list=%s spire_in_frustum=%d/%d screen=[%.1f..%.1f]x[%.1f..%.1f]" % [_v(hcam.global_position), targets.size(), hblocked.size(), str(hblocked), h_in, sverts.size(), hx0, hx1, hy0, hy1])
	_check(hblocked.is_empty(), "spire blocks none of the %d targets from hub arrival (0,30)" % targets.size())

	# ---- 7. Real input steering walk up the bowed lane.
	var walk_p := WALK_WP[0]
	var start_g: float = float(world.height_at(walk_p.x, walk_p.y))
	explorer.global_position = Vector3(walk_p.x, start_g + 0.12, walk_p.y)
	explorer.velocity = Vector3.ZERO
	explorer.third_person = true
	var wp_i := 1
	var yaw0 := atan2(-(WALK_WP[1].x - walk_p.x), -(WALK_WP[1].y - walk_p.y))
	explorer.rotation.y = yaw0
	_aim_at(Vector3(WALK_WP[1].x, start_g + 0.7, WALK_WP[1].y))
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
			var to := Vector2(tgt.x - pos.x, tgt.y - pos.z)
			if to.length() < 0.34:
				wp_i += 1
				if wp_i < WALK_WP.size():
					tgt = WALK_WP[wp_i]
					to = Vector2(tgt.x - pos.x, tgt.y - pos.z)
			if wp_i < WALK_WP.size():
				_aim_at(Vector3(tgt.x, pos.y + 0.8, tgt.y))
		if wp_i >= WALK_WP.size():
			reached = true
			break
	_key(KEY_W, false)
	var end_pos := explorer.global_position
	var lane_worst := 0.0
	var lane_worst_i := -1
	var lane_worst_pos := Vector3.ZERO
	var solid_center := 0
	var solid_capsule := 0
	var pickup_trigger := 0
	var spire_low_worst := 1e9
	var spire_axis_worst := 1e9
	var near_solid_worst := 1e9
	var near_solid_owner := ""
	var off_over_035 := 0
	var off_near_collider := 0
	var off_detail: Array[String] = []
	var cap_frames := 0
	var cap_frame_owners := {}
	var off_frames_not_cap := 0
	var worst_solid_gap := 1e9
	var worst_solid_gap_owner := ""
	var worst_solid_gap_s := -1
	var worst_solid_pos := Vector3.ZERO
	var worst_s_noncap := 0
	var worst_s_detail := ""
	var phys_frames := 0
	var phys_owners := {}
	var phys_nearest := 1e9
	var phys_nearest_own := ""
	var phys_nearest_s := -1
	var phys_worst_detail := ""
	var phys_off_frames_not_hit := 0
	var off_lane_blocked := 0
	var off_lane_free := 0
	var off_free_worst := 0.0
	var off_free_worst_at := ""
	var space_w := explorer.get_world_3d().direct_space_state
	for si in samples.size():
		var sp2 := samples[si]
		var ld3 := _lane_dist(sp2.x, sp2.z)
		var off: float = float(ld3[0])
		if off > lane_worst:
			lane_worst = off
			lane_worst_i = si
			lane_worst_pos = sp2
		spire_axis_worst = minf(spire_axis_worst, Vector2(sp2.x, sp2.z).distance_to(SPIRE_AT))
		for wv15 in low_verts:
			spire_low_worst = minf(spire_low_worst, Vector2(sp2.x, sp2.z).distance_to(Vector2(wv15.x, wv15.z)))
		# Nearest solid colliders at this sample.
		var near_gap := 1e9
		var near_own := ""
		var frame_cap := false
		var frame_cap_own := ""
		for col4: Dictionary in cols:
			if (int(col4.layer) & 1) == 0 or String(col4.parent) == "Explorer":
				continue
			var y_ov: bool = sp2.y + 1.45 > col4.mn.y and sp2.y + 0.05 < col4.mx.y
			if not y_ov:
				continue
			var gx2: float = _xz_box_dist(sp2.x, sp2.z, col4.mn, col4.mx)
			if gx2 < near_gap:
				near_gap = gx2
				near_own = str(col4.owner)
			var c_inside: bool = sp2.x > col4.mn.x + 0.02 and sp2.x < col4.mx.x - 0.02 and sp2.z > col4.mn.z + 0.02 and sp2.z < col4.mx.z - 0.02 and sp2.y > col4.mn.y and sp2.y + 0.9 < col4.mx.y
			if c_inside:
				solid_center += 1
			if gx2 < 0.33:
				solid_capsule += 1
				frame_cap = true
				frame_cap_own = str(col4.owner)
			if gx2 < 0.001 and sp2.y > col4.mn.y and sp2.y + 0.9 < col4.mx.y and (int(col4.layer) & 2) != 0:
				pickup_trigger += 1
		if frame_cap:
			cap_frames += 1
			cap_frame_owners[frame_cap_own] = int(cap_frame_owners.get(frame_cap_own, 0)) + 1
		# Engine capsule query (real rotated shapes).
		var hulls := _capsule_hits(space_w, sp2, [explorer.get_rid()])
		if not hulls.is_empty():
			phys_frames += 1
			for hname2 in hulls:
				phys_owners[hname2] = int(phys_owners.get(hname2, 0)) + 1
		# Exact nearest solid collider gap to the child capsule.
		for col8: Dictionary in cols:
			if (int(col8.layer) & 1) == 0 or String(col8.parent) == "Explorer":
				continue
			var eg2 := _capsule_gap(col8, sp2)
			if eg2 < phys_nearest:
				phys_nearest = eg2
				phys_nearest_own = str(col8.owner)
				phys_nearest_s = si
				phys_worst_detail = "s%d pos=(%.2f,%.2f) exact_gap=%.3f(%s) lane_off=%.3f" % [si, sp2.x, sp2.z, eg2, str(col8.owner), off]
		if off > 0.35 and hulls.is_empty():
			phys_off_frames_not_hit += 1
		if near_gap < near_solid_worst:
			near_solid_worst = near_gap
			near_solid_owner = near_own
		if near_gap < worst_solid_gap:
			worst_solid_gap = near_gap
			worst_solid_gap_owner = near_own
			worst_solid_gap_s = si
			worst_solid_pos = sp2
		if si == lane_worst_i:
			worst_s_detail = "lane_worst_s%d pos=(%.2f,%.2f) off=%.3f near_solid_aabb_gap=%.3f(%s) aabb_capsule_overlap=%s engine_capsule_hits=%s" % [si, sp2.x, sp2.z, off, near_gap, near_own, str(frame_cap), str(hulls)]
			worst_s_noncap = 1 if not frame_cap else 0
		if off > 0.35:
			off_over_035 += 1
			if near_gap < 0.45:
				off_near_collider += 1
			if not frame_cap:
				off_frames_not_cap += 1
			# Is the lane centreline at the nearest lane point itself blocked?
			var lp2 := _nearest_lane_point(sp2.x, sp2.z)
			var lpy: float = float(world.height_at(lp2.x, lp2.y))
			var lane_gap := 1e9
			for col9: Dictionary in cols:
				if (int(col9.layer) & 1) == 0 or String(col9.parent) == "Explorer":
					continue
				lane_gap = minf(lane_gap, _capsule_gap(col9, Vector3(lp2.x, lpy, lp2.y)))
			if lane_gap < 0.0:
				off_lane_blocked += 1
			else:
				off_lane_free += 1
				if off > off_free_worst:
					off_free_worst = off
					off_free_worst_at = "s%d pos=(%.2f,%.2f) lane=(%.2f,%.2f) lane_gap=%.3f" % [si, sp2.x, sp2.z, lp2.x, lp2.y, lane_gap]
			if off_detail.size() < 12:
				# Lane-centre nearest solid at the matching nearest lane point.
				var lp := _nearest_lane_point(sp2.x, sp2.z)
				var centre_gap := 1e9
				var centre_own := ""
				for col5: Dictionary in cols:
					if (int(col5.layer) & 1) == 0 or String(col5.parent) == "Explorer":
						continue
					if sp2.y + 1.45 > col5.mn.y and sp2.y + 0.05 < col5.mx.y:
						var g5: float = _xz_box_dist(lp.x, lp.y, col5.mn, col5.mx)
						if g5 < centre_gap:
							centre_gap = g5
							centre_own = str(col5.owner)
				off_detail.append("s%d off=%.2f pos=(%.2f,%.2f) near=%.2f(%s) lane_centre_near=%.2f(%s)" % [si, off, sp2.x, sp2.z, near_gap, near_own, centre_gap, centre_own])
	print("AUD373_WALK start=%s end=%s frames=%d reached=%s lane_worst=%.3f(sample %d at %.2f,%.2f) solid_center_inside=%d solid_capsule_overlap=%d pickup_trigger=%d nearest_solid=%.3f(%s) spire_low_h_min=%.3f spire_axis_min=%.3f end_ground_gap=%.3f" % [
		_v(samples[0], 2), _v(end_pos, 2), samples.size(), str(reached), lane_worst, lane_worst_i, lane_worst_pos.x, lane_worst_pos.z,
		solid_center, solid_capsule, pickup_trigger, near_solid_worst, near_solid_owner, spire_low_worst, spire_axis_worst,
		end_pos.y - float(world.height_at(end_pos.x, end_pos.z)),
	])
	print("AUD373_WALK_OFF frames_gt0p35=%d of %d with_near_solid_lt0.45=%d frames_gt0p35_without_capsule_overlap=%d" % [off_over_035, samples.size(), off_near_collider, off_frames_not_cap])
	print("AUD373_WALK_CAPSULE frames_with_capsule_overlap=%d/%d owners=%s nearest_solid_gap=%.3f(%s at sample %d %.2f,%.2f) %s" % [cap_frames, samples.size(), str(cap_frame_owners), worst_solid_gap, worst_solid_gap_owner, worst_solid_gap_s, worst_solid_pos.x, worst_solid_pos.z, worst_s_detail])
	print("AUD373_WALK_ENGINE frames_engine_capsule_hit=%d/%d owners=%s nearest_exact_gap=%.3f %s" % [phys_frames, samples.size(), str(phys_owners), phys_nearest, phys_worst_detail])
	print("AUD373_WALK_OFF2 frames_gt0p35=%d lane_centre_blocked_at_nearest_point=%d lane_centre_free=%d free_worst_off=%.3f(%s)" % [off_over_035, off_lane_blocked, off_lane_free, off_free_worst, off_free_worst_at])
	print("AUD373_WALK_OFF3 frames_gt0p35=%d engine_hit_among_gt0p35=%d no_engine_hit_among_gt0p35=%d" % [off_over_035, off_over_035 - phys_off_frames_not_hit, phys_off_frames_not_hit])
	for line in off_detail:
		print("AUD373_WALK_OFFLINE " + line)

	# Stationary lane-centre pinch scan: is the lane centreline itself blocked
	# for a 0.33 m child capsule by existing solid colliders? Engine shape query.
	await physics_frame
	var pinch_ranges: Array[String] = []
	var blocked_seg := {}
	var blocked_n := 0
	var aabb_blocked_n := 0
	var total_pts := 0
	for i in range(LANE.size() - 1):
		var a2: Vector2 = LANE[i]
		var b2: Vector2 = LANE[i + 1]
		var steps := maxi(1, int(ceil(a2.distance_to(b2) / 0.1)))
		for s in steps:
			var pt := a2.lerp(b2, (float(s) + 0.5) / float(steps))
			var gy: float = float(world.height_at(pt.x, pt.y))
			total_pts += 1
			var hulls2 := _capsule_hits(space_w, Vector3(pt.x, gy, pt.y), [explorer.get_rid()])
			if not hulls2.is_empty():
				blocked_n += 1
				for h2 in hulls2:
					var key := "lane[%d-%d] %s" % [i, i + 1, str(h2)]
					blocked_seg[key] = int(blocked_seg.get(key, 0)) + 1
				if pinch_ranges.size() < 24:
					pinch_ranges.append("lane[%d-%d] pt=(%.2f,%.2f) hits=%s" % [i, i + 1, pt.x, pt.y, str(hulls2)])
			var min_g := 1e9
			var own := ""
			for col6: Dictionary in cols:
				if (int(col6.layer) & 1) == 0 or String(col6.parent) == "Explorer":
					continue
				var eg6 := _capsule_gap(col6, Vector3(pt.x, gy, pt.y))
				if eg6 < min_g:
					min_g = eg6
					own = str(col6.owner)
			if min_g < 0.0:
				aabb_blocked_n += 1
	print("AUD373_LANE_PINCH points=%d engine_centre_blocked=%d exact_capsule_lt0=%d segments=%s" % [total_pts, blocked_n, aabb_blocked_n, str(blocked_seg)])
	var exact_seg := {}
	for i in range(LANE.size() - 1):
		var a3: Vector2 = LANE[i]
		var b3: Vector2 = LANE[i + 1]
		var steps3 := maxi(1, int(ceil(a3.distance_to(b3) / 0.1)))
		for s in steps3:
			var pt3 := a3.lerp(b3, (float(s) + 0.5) / float(steps3))
			var gy3: float = float(world.height_at(pt3.x, pt3.y))
			var min_g3 := 1e9
			var own3 := ""
			for col10: Dictionary in cols:
				if (int(col10.layer) & 1) == 0 or String(col10.parent) == "Explorer":
					continue
				var eg10 := _capsule_gap(col10, Vector3(pt3.x, gy3, pt3.y))
				if eg10 < min_g3:
					min_g3 = eg10
					own3 = str(col10.owner)
			if min_g3 < 0.0:
				var key3 := "lane[%d-%d] %s" % [i, i + 1, own3]
				exact_seg[key3] = int(exact_seg.get(key3, 0)) + 1
	print("AUD373_LANE_PINCH_EXACT segments=%s" % str(exact_seg))
	for line in pinch_ranges:
		print("AUD373_LANE_PINCH_LINE " + line)
	# Collider boxes near the two named pinch points.
	for pt2 in [Vector2(7.55, 2.35), Vector2(9.03, 6.68)]:
		var near_list: Array[String] = []
		for col7: Dictionary in cols:
			if (int(col7.layer) & 1) == 0 or String(col7.parent) == "Explorer":
				continue
			var g7: float = _xz_box_dist(pt2.x, pt2.y, col7.mn, col7.mx)
			if g7 < 1.5:
				near_list.append("%s gap=%.2f xz=[%.2f..%.2f, %.2f..%.2f] y=[%.2f..%.2f]" % [col7.owner, g7, col7.mn.x, col7.mx.x, col7.mn.z, col7.mx.z, col7.mn.y, col7.mx.y])
		print("AUD373_NEAR_PT %s: %s" % [str(pt2), str(near_list)])

	print("AUD373_FRAME_DONE checks=%d errors=%d" % [checks, errors])
	_complete()


func _nearest_lane_point(px: float, pz: float) -> Vector2:
	var best := 1e9
	var out := Vector2.ZERO
	for i in range(LANE.size() - 1):
		var a: Vector2 = LANE[i]
		var b: Vector2 = LANE[i + 1]
		var ab := b - a
		var t := clampf((Vector2(px, pz) - a).dot(ab) / maxf(ab.length_squared(), 0.0001), 0.0, 1.0)
		var q := a + ab * t
		var d := Vector2(px, pz).distance_to(q)
		if d < best:
			best = d
			out = q
	return out
