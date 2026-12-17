extends "res://tools/qa/qa_base.gd"

## Piece 375: independent audit measurements of the 374 Pond bridge look pass.
## Own code (not a copy of the 374 probe): extracts the seed draws from the
## MultiMesh basis columns, measures the real PATHS polylines, exact collider
## shape distances (cross-checked with engine sphere queries), the actual
## bridge mesh surface distance, the real water disc top/ellipse, clearances,
## the BridgeLantern ZapTarget box in 3D, node scope and the arrival framing.
## Run windowed 1280x720. Calls _complete() on its last line.

const SPOTS := [
	[-18.7, 8.9, 0.96], [-19.6, 7.1, 0.98], [-17.8, 8.0, 1.04], [-16.9, 8.9, 0.94],
	[-17.8, 9.8, 1.02], [-19.6, 9.8, 1.10], [-16.0, 9.8, 1.12], [-16.9, 10.7, 0.96],
	[-15.1, 10.7, 1.08], [-17.8, 11.6, 1.00], [-16.0, 11.6, 0.92], [-14.2, 11.6, 1.04],
	[-16.9, 12.5, 0.96], [-15.1, 12.5, 1.02],
]
const SEED := 0x3741
const PATH_CLEAR := 1.25
const WIDTH := 1280
const HEIGHT := 720


func _r(v: float, d: int = 3) -> String:
	return ("%." + str(d) + "f") % v


func _v(v: Vector3, d: int = 3) -> String:
	return "%s,%s,%s" % [_r(v.x, d), _r(v.y, d), _r(v.z, d)]


func _seg(px: float, pz: float, a: Vector2, b: Vector2) -> float:
	var ab := b - a
	var t := clampf((Vector2(px, pz) - a).dot(ab) / maxf(ab.length_squared(), 0.000001), 0.0, 1.0)
	return Vector2(px, pz).distance_to(a + ab * t)


func _path(px: float, pz: float) -> Array:
	var best := 1.0e9
	var lab := ""
	for li in MeadowWorld.PATHS.size():
		var line: Array = MeadowWorld.PATHS[li]
		for k in range(line.size() - 1):
			var d := _seg(px, pz, line[k], line[k + 1])
			if d < best:
				best = d
				lab = "%d.%d" % [li, k]
	return [best, lab]


func _collect_cols() -> Array:
	var out: Array = []
	var stack: Array = [game]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		if cur is CollisionShape3D:
			var cs := cur as CollisionShape3D
			var sh = cs.shape
			if sh != null:
				var terrain := sh is ConcavePolygonShape3D
				var ext := Vector3.ZERO
				if sh is BoxShape3D:
					ext = (sh as BoxShape3D).size * 0.5
				elif sh is CylinderShape3D:
					ext = Vector3((sh as CylinderShape3D).radius, (sh as CylinderShape3D).height * 0.5, (sh as CylinderShape3D).radius)
				elif sh is SphereShape3D:
					var rr := (sh as SphereShape3D).radius
					ext = Vector3(rr, rr, rr)
				elif sh is CapsuleShape3D:
					ext = Vector3((sh as CapsuleShape3D).radius, (sh as CapsuleShape3D).height * 0.5, (sh as CapsuleShape3D).radius)
				else:
					ext = Vector3(1e6, 1e6, 1e6)
				var mn := Vector3(1e9, 1e9, 1e9)
				var mx := Vector3(-1e9, -1e9, -1e9)
				var gx := cs.global_transform
				for corner in [Vector3(-1, -1, -1), Vector3(1, -1, -1), Vector3(-1, 1, -1), Vector3(1, 1, -1), Vector3(-1, -1, 1), Vector3(1, -1, 1), Vector3(-1, 1, 1), Vector3(1, 1, 1)]:
					var w: Vector3 = gx * (corner * ext)
					mn = Vector3(minf(mn.x, w.x), minf(mn.y, w.y), minf(mn.z, w.z))
					mx = Vector3(maxf(mx.x, w.x), maxf(mx.y, w.y), maxf(mx.z, w.z))
				var layer := 0
				var par := cs.get_parent()
				if par is CollisionObject3D:
					layer = (par as CollisionObject3D).collision_layer
				out.append({"shape": sh, "inv": cs.global_transform.affine_inverse(), "terrain": terrain, "mn": mn, "mx": mx, "body": cs.get_parent(), "layer": layer,
					"label": "%s/%s" % [String(cs.get_parent().name if cs.get_parent() != null else "?"), sh.get_class()]})
		for c in cur.get_children():
			stack.append(c)
	return out


## Signed distance in the collider's own local frame (negative inside).
func _sd(p: Vector3, c: Dictionary) -> float:
	var sh = c.shape
	var l: Vector3 = (c.inv as Transform3D) * p
	if sh is BoxShape3D:
		var h: Vector3 = (sh as BoxShape3D).size * 0.5
		var q := Vector3(absf(l.x) - h.x, absf(l.y) - h.y, absf(l.z) - h.z)
		return Vector3(maxf(q.x, 0.0), maxf(q.y, 0.0), maxf(q.z, 0.0)).length() + minf(maxf(q.x, maxf(q.y, q.z)), 0.0)
	if sh is CylinderShape3D:
		var cy := sh as CylinderShape3D
		var rx := Vector2(l.x, l.z).length() - cy.radius
		var ry := absf(l.y) - cy.height * 0.5
		return Vector2(maxf(rx, 0.0), maxf(ry, 0.0)).length() + minf(maxf(rx, ry), 0.0)
	if sh is SphereShape3D:
		return l.length() - (sh as SphereShape3D).radius
	if sh is CapsuleShape3D:
		var cap := sh as CapsuleShape3D
		var half := maxf(cap.height * 0.5 - cap.radius, 0.0)
		var qy := clampf(l.y, -half, half)
		return (l - Vector3(0.0, qy, 0.0)).length() - cap.radius
	return 1.0e9


func _paabb(p: Vector3, mn: Vector3, mx: Vector3) -> float:
	return p.distance_to(Vector3(clampf(p.x, mn.x, mx.x), clampf(p.y, mn.y, mx.y), clampf(p.z, mn.z, mx.z)))


func _aaabb(amn: Vector3, amx: Vector3, bmn: Vector3, bmx: Vector3) -> float:
	var d := Vector3(maxf(maxf(amn.x - bmx.x, bmn.x - amx.x), 0.0), maxf(maxf(amn.y - bmx.y, bmn.y - amx.y), 0.0), maxf(maxf(amn.z - bmx.z, bmn.z - amx.z), 0.0))
	return d.length()


func _pt_tri(p: Vector3, a: Vector3, b: Vector3, c: Vector3) -> float:
	var ab := b - a
	var ac := c - a
	var ap := p - a
	var d1 := ab.dot(ap)
	var d2 := ac.dot(ap)
	if d1 <= 0.0 and d2 <= 0.0:
		return p.distance_to(a)
	var bp := p - b
	var d3 := ab.dot(bp)
	var d4 := ac.dot(bp)
	if d3 >= 0.0 and d4 <= d3:
		return p.distance_to(b)
	var vc := d1 * d4 - d3 * d2
	if vc <= 0.0 and d1 >= 0.0 and d3 <= 0.0:
		return p.distance_to(a + ab * (d1 / (d1 - d3)))
	var cp := p - c
	var d5 := ab.dot(cp)
	var d6 := ac.dot(cp)
	if d6 >= 0.0 and d5 <= d6:
		return p.distance_to(c)
	var vb := d5 * d2 - d1 * d6
	if vb <= 0.0 and d2 >= 0.0 and d6 <= 0.0:
		return p.distance_to(a + ac * (d2 / (d2 - d6)))
	var va := d3 * d6 - d5 * d4
	if va <= 0.0 and (d4 - d3) >= 0.0 and (d5 - d6) >= 0.0:
		return p.distance_to(b + (c - b) * ((d4 - d3) / ((d4 - d3) + (d5 - d6))))
	var den := 1.0 / (va + vb + vc)
	return p.distance_to(a + ab * (vb * den) + ac * (vc * den))


func _ray_tri(o: Vector3, d: Vector3, a: Vector3, b: Vector3, c: Vector3) -> bool:
	var e1 := b - a
	var e2 := c - a
	var pv := d.cross(e2)
	var det := e1.dot(pv)
	if absf(det) < 1e-7:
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


func _ray_box(o: Vector3, d: Vector3, mn: Vector3, mx: Vector3) -> bool:
	var tmin := 0.0
	var tmax := 1.0
	for ax in 3:
		var oa: float = o[ax]
		var da: float = d[ax]
		if absf(da) < 1e-7:
			if oa < mn[ax] or oa > mx[ax]:
				return false
		else:
			var t1: float = (mn[ax] - oa) / da
			var t2: float = (mx[ax] - oa) / da
			if t1 > t2:
				var tt := t1
				t1 = t2
				t2 = tt
			tmin = maxf(tmin, t1)
			tmax = minf(tmax, t2)
			if tmin > tmax:
				return false
	return true


func _seed_matches(mm: MultiMesh, reverse: bool, seed_val: int) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_val
	var ok := 0
	var worst := 0.0
	for i in mm.instance_count:
		var xf := mm.get_instance_transform(i)
		var sc: float = float(SPOTS[i][2])
		var yaw: float
		var ys: float
		if reverse:
			ys = rng.randf_range(0.92, 1.08)
			yaw = rng.randf() * TAU
		else:
			yaw = rng.randf() * TAU
			ys = rng.randf_range(0.92, 1.08)
		var rot := Basis(Vector3.UP, yaw)
		var lx := xf.basis.x.length() - sc
		var ly := xf.basis.y.length() - sc * ys
		var lz := xf.basis.z.length() - sc
		var ex := xf.basis.x.normalized().distance_to(rot.x)
		var ez := xf.basis.z.normalized().distance_to(rot.z)
		var ey := xf.basis.y.normalized().distance_to(Vector3.UP)
		var e := maxf(maxf(absf(lx), absf(ly)), maxf(absf(lz), maxf(maxf(ex, ez), ey)))
		worst = maxf(worst, e)
		if e < 0.0005:
			ok += 1
	return {"ok": ok, "worst": worst}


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
	_check(island.id == "meadow", "in Meadow hub")

	var lilies := world.find_child("PondMoonLilies", false, false) as MultiMeshInstance3D
	_check(lilies != null and lilies.multimesh != null and lilies.multimesh.mesh != null, "PondMoonLilies present")
	if lilies == null:
		_allow_early_exit()
		return
	var mm := lilies.multimesh
	# --- node and scale/seed ---
	print("AUD375_NODE parent_is_world=%s parent=%s last_child=%s child_count=%d inst=%d shadow=%d groups=%s children=%d" % [
		str(lilies.get_parent() == world), String(lilies.get_parent().name), String(world.get_child(world.get_child_count() - 1).name),
		world.get_child_count(), mm.instance_count, lilies.cast_shadow, str(lilies.get_groups()),
		lilies.get_child_count()])
	var bad_kinds := 0
	for cls in ["CollisionShape3D", "CollisionObject3D", "Area3D", "ZapTarget", "Light3D", "Script"]:
		bad_kinds += lilies.find_children("*", cls, true, false).size()
	print("AUD375_NODE_EXTRA bad=%d script=%s material=%s" % [bad_kinds, str(lilies.get_script()), lilies.material_override.get_class() if lilies.material_override != null else "-"])
	if lilies.material_override is StandardMaterial3D:
		var m := lilies.material_override as StandardMaterial3D
		print("AUD375_MAT vcol=%s albedo=%s rough=%.3f spec=%.3f rim=%s %.3f/%.3f" % [
			str(m.vertex_color_use_as_albedo), str(m.albedo_color), m.roughness, m.metallic_specular,
			str(m.rim_enabled), m.rim, m.rim_tint])

	var arrays := mm.mesh.surface_get_arrays(0)
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var idx: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	var vcols = arrays[Mesh.ARRAY_COLOR]
	var lmn := Vector3(1e9, 1e9, 1e9)
	var lmx := Vector3(-1e9, -1e9, -1e9)
	var true_foot := 0.0
	for v in verts:
		lmn = Vector3(minf(lmn.x, v.x), minf(lmn.y, v.y), minf(lmn.z, v.z))
		lmx = Vector3(maxf(lmx.x, v.x), maxf(lmx.y, v.y), maxf(lmx.z, v.z))
		true_foot = maxf(true_foot, Vector2(v.x, v.z).length())
	var bx := maxf(absf(lmn.x), absf(lmx.x))
	var bz := maxf(absf(lmn.z), absf(lmx.z))
	var bbox_corner := Vector2(bx, bz).length()
	print("AUD375_MESH verts=%d tris=%d colours=%d surfaces=%d bb=[%s..%s] true_foot=%.4f bbox_corner=%.4f" % [
		verts.size(), idx.size() / 3, vcols.size() if vcols != null else 0, mm.mesh.get_surface_count(),
		_v(lmn, 4), _v(lmx, 4), true_foot, bbox_corner])

	var spots_ok := 0
	var inst_xf: Array = []
	var inst_verts: Array = []
	var inst_bb: Array = []
	var all_world: Array = []
	for i in mm.instance_count:
		var xf := mm.get_instance_transform(i)
		inst_xf.append(xf)
		var sc := xf.basis.get_scale().x
		if i < SPOTS.size() and Vector2(xf.origin.x - float(SPOTS[i][0]), xf.origin.z - float(SPOTS[i][1])).length() < 0.001 and absf(sc - float(SPOTS[i][2])) < 0.0005:
			spots_ok += 1
		var wv: Array = []
		var mn := Vector3(1e9, 1e9, 1e9)
		var mx := Vector3(-1e9, -1e9, -1e9)
		for v in verts:
			var w: Vector3 = xf * v
			wv.append(w)
			all_world.append(w)
			mn = Vector3(minf(mn.x, w.x), minf(mn.y, w.y), minf(mn.z, w.z))
			mx = Vector3(maxf(mx.x, w.x), maxf(mx.y, w.y), maxf(mx.z, w.z))
		inst_verts.append(wv)
		inst_bb.append([mn, mx])
	print("AUD375_SPOTS matched=%d/%d" % [spots_ok, SPOTS.size()])

	var fwd := _seed_matches(mm, false, SEED)
	var rev := _seed_matches(mm, true, SEED)
	var wrong := _seed_matches(mm, false, 0x3742)
	var yaws: Array = []
	var ysc: Array = []
	var rng_print := RandomNumberGenerator.new()
	rng_print.seed = SEED
	var yaw_lines: Array[String] = []
	for i in mm.instance_count:
		var yy := rng_print.randf() * TAU
		var ysv := rng_print.randf_range(0.92, 1.08)
		yaws.append(yy)
		ysc.append(ysv)
		yaw_lines.append("i%d yaw=%.3f ys=%.3f col=%.3f/%.3f/%.3f" % [i, yy, ysv, inst_xf[i].basis.x.length(), inst_xf[i].basis.y.length(), inst_xf[i].basis.z.length()])
	print("AUD375_SEED yaw_first=%d/%d worst=%.6f reverse=%d/%d worst=%.4f wrong_seed=%d/%d" % [
		fwd.ok, mm.instance_count, fwd.worst, rev.ok, mm.instance_count, rev.worst, wrong.ok, mm.instance_count])
	print("AUD375_SEED_LINES " + " | ".join(yaw_lines))
	var all_yaw_set := {}
	for yy in yaws:
		all_yaw_set[snappedf(yy, 0.001)] = true
	print("AUD375_SEED_VARIETY distinct_yaw=%d min_ys=%.3f max_ys=%.3f" % [all_yaw_set.size(), ysc.min(), ysc.max()])
	_check(fwd.ok == mm.instance_count, "own seed extraction: yaw-first RNG reproduces all 14 bases")
	_check(rev.ok == 0, "own seed extraction: reverse order fails")
	_check(wrong.ok == 0, "own seed extraction: wrong seed fails")
	_check(all_yaw_set.size() >= 13, "the 14 yaws are distinct (seed genuinely drives rotation)")

	# --- real water disc ---
	var water: MeshInstance3D = null
	for ch in world.get_children():
		if ch is MeshInstance3D and (ch as MeshInstance3D).mesh is CylinderMesh:
			var cm := (ch as MeshInstance3D).mesh as CylinderMesh
			if cm.top_radius > 6.5 and cm.height < 0.1:
				water = ch as MeshInstance3D
	var water_top := -1.69
	var wrx := 7.0
	var wrz := 5.18
	var wpos := Vector3(-16.0, -1.72, 8.0)
	if water != null:
		var cm2 := water.mesh as CylinderMesh
		wpos = water.global_position
		water_top = wpos.y + cm2.height * 0.5 * water.scale.y
		wrx = cm2.top_radius * water.scale.x
		wrz = cm2.top_radius * water.scale.z
	print("AUD375_WATERMESH found=%s pos=%s top=%.4f rx=%.3f rz=%.3f" % [str(water != null), _v(wpos, 4), water_top, wrx, wrz])
	var origin_err := 0.0
	var ell_max := 0.0
	var bed_min := 1e9
	var bed_max := -1e9
	var ell_i := -1
	for i in mm.instance_count:
		var o: Vector3 = inst_xf[i].origin
		origin_err = maxf(origin_err, absf(o.y - water_top))
		var e := pow((o.x - wpos.x) / wrx, 2.0) + pow((o.z - wpos.z) / wrz, 2.0)
		if e > ell_max:
			ell_max = e
			ell_i = i
		var gap := o.y - float(world.height_at(o.x, o.z))
		bed_min = minf(bed_min, gap)
		bed_max = maxf(bed_max, gap)
	print("AUD375_WATER origin_err=%.5f ellipse_max=%.3f(i%d) bed_depth=[%.3f..%.3f]" % [origin_err, ell_max, ell_i, bed_min, bed_max])
	_check(origin_err < 0.0005, "origins on real water disc top")
	_check(ell_max < 0.9, "origins inside real water ellipse")

	# --- PATHS ---
	var pmin := 1e9
	var plab := ""
	var punder := 0
	var band_n := 0
	for i in inst_verts.size():
		for wv in inst_verts[i]:
			var pd := _path(wv.x, wv.z)
			if pd[0] < pmin:
				pmin = pd[0]
				plab = "%s i%d" % [pd[1], i]
			if pd[0] < PATH_CLEAR:
				punder += 1
			if wv.y >= water_top - 0.01 and wv.y <= water_top + 3.0:
				band_n += 1
	print("AUD375_PATH all_min=%.4f(%s) under=%.0f n=%d band_n=%d" % [pmin, plab, punder, all_world.size(), band_n])

	# --- colliders exact + engine cross-check ---
	var cols := _collect_cols()
	var nonterrain: Array = []
	for c in cols:
		if not c.terrain:
			nonterrain.append(c)
	var inside := 0
	var nearest := 1e9
	var near_lab := ""
	var near_i := -1
	var inst_min: Array = []
	for i in inst_verts.size():
		var d_i := 1e9
		var p_i := Vector3.ZERO
		var imn0: Vector3 = inst_bb[i][0]
		var imx0: Vector3 = inst_bb[i][1]
		for wv in inst_verts[i]:
			for c in nonterrain:
				if _aaabb(imn0, imx0, c.mn, c.mx) > 4.0:
					continue
				var d: float = _sd(wv, c)
				if d < 0.0:
					inside += 1
				if d < d_i:
					d_i = d
					p_i = wv
				if d < nearest:
					nearest = d
					near_lab = c.label
					near_i = i
		inst_min.append([d_i, p_i, i])
	print("AUD375_COLS total=%d nonterrain=%d inside=%d nearest=%.4f(%s i%d)" % [cols.size(), nonterrain.size(), inside, nearest, near_lab, near_i])
	var terrain_bodies: Array = []
	for c0 in cols:
		if c0.terrain:
			terrain_bodies.append(c0.body)
	var layer0 := 0
	var layer0_near: Array[String] = []
	var active_near: Array = []
	for i in inst_verts.size():
		var d_i0 := 1e9
		var p_i0 := Vector3.ZERO
		for c in nonterrain:
			if c.layer == 0:
				continue
			for wv in inst_verts[i]:
				if _aaabb(inst_bb[i][0], inst_bb[i][1], c.mn, c.mx) > 4.0:
					continue
				var dd: float = _sd(wv, c)
				if dd < d_i0:
					d_i0 = dd
					p_i0 = wv
		active_near.append([d_i0, p_i0, i])
	for c in nonterrain:
		if c.layer == 0:
			layer0 += 1
	for entry in active_near:
		var d_a: float = entry[0]
		var p_a: Vector3 = entry[1]
		for c in nonterrain:
			if c.layer != 0 and _aaabb(p_a, p_a, c.mn, c.mx) < 4.0 and absf(_sd(p_a, c) - d_a) < 0.0005:
				layer0_near.append("i%d active_near=%.3f:%s(layer=%d)" % [entry[2], d_a, c.label, c.layer])
				break
	var nearest_layer := -1
	for c in nonterrain:
		if c.label == near_lab:
			nearest_layer = c.layer
			break
	print("AUD375_COL_LAYERS layer0=%d nearest_layer=%d list=%s" % [layer0, nearest_layer, str(layer0_near)])
	var space := explorer.get_world_3d().direct_space_state
	var q_hits_hi := 0
	var q_hits_lo := 0
	var q_fail: Array[String] = []
	var inst_near_lab: Array[String] = []
	for entry in active_near:
		var d_i: float = entry[0]
		var p_i: Vector3 = entry[1]
		var ii: int = entry[2]
		var nlab := ""
		for c in nonterrain:
			if c.layer != 0 and _sd(p_i, c) < d_i + 0.0005:
				nlab = c.label
				break
		inst_near_lab.append("i%d:%.3f:%s" % [ii, d_i, nlab])
		var sp := SphereShape3D.new()
		sp.radius = d_i + 0.012
		var q := PhysicsShapeQueryParameters3D.new()
		q.shape = sp
		q.transform = Transform3D(Basis(), p_i)
		q.collision_mask = 0xFFFFFFFF
		q.collide_with_areas = true
		q.collide_with_bodies = true
		var n_hi := 0
		for hit in space.intersect_shape(q, 64):
			if not terrain_bodies.has(hit.collider):
				n_hi += 1
		sp.radius = maxf(d_i - 0.02, 0.001)
		var n_lo := 0
		for hit in space.intersect_shape(q, 64):
			if not terrain_bodies.has(hit.collider):
				n_lo += 1
		if n_hi > 0:
			q_hits_hi += 1
		else:
			q_fail.append("i%d hi=0 d=%.3f" % [ii, d_i])
		if n_lo == 0:
			q_hits_lo += 1
		else:
			q_fail.append("i%d lo=%d d=%.3f" % [ii, n_lo, d_i])
	print("AUD375_COL_ENGINE checked=%d hi_hit=%d lo_clear=%d fails=%s" % [inst_min.size(), q_hits_hi, q_hits_lo, str(q_fail)])
	print("AUD375_COL_PER_INST " + " ".join(inst_near_lab))

	# --- bridge body mesh distance and corridor ---
	var bridge := world.get_node_or_null("PondBridge") as Node3D
	var bmi: MeshInstance3D = null
	if bridge != null:
		for ch in bridge.find_children("*", "MeshInstance3D", true, false):
			bmi = ch as MeshInstance3D
			break
	var bmesh: Mesh = bmi.mesh
	var bxf := bmi.global_transform
	var binv := bridge.global_transform.affine_inverse()
	var btris: Array = []
	var bmn := Vector3(1e9, 1e9, 1e9)
	var bmx := Vector3(-1e9, -1e9, -1e9)
	var surf_count := bmesh.get_surface_count()
	for s in surf_count:
		var ba := bmesh.surface_get_arrays(s)
		var bv: PackedVector3Array = ba[Mesh.ARRAY_VERTEX]
		var bi: PackedInt32Array = ba[Mesh.ARRAY_INDEX]
		for v in bv:
			var w: Vector3 = bxf * v
			bmn = Vector3(minf(bmn.x, w.x), minf(bmn.y, w.y), minf(bmn.z, w.z))
			bmx = Vector3(maxf(bmx.x, w.x), maxf(bmx.y, w.y), maxf(bmx.z, w.z))
		for k in range(0, bi.size(), 3):
			var ta: Vector3 = bxf * bv[bi[k]]
			var tb: Vector3 = bxf * bv[bi[k + 1]]
			var tc: Vector3 = bxf * bv[bi[k + 2]]
			var tmn := Vector3(minf(ta.x, minf(tb.x, tc.x)), minf(ta.y, minf(tb.y, tc.y)), minf(ta.z, minf(tb.z, tc.z)))
			var tmx := Vector3(maxf(ta.x, maxf(tb.x, tc.x)), maxf(ta.y, maxf(tb.y, tc.y)), maxf(ta.z, maxf(tb.z, tc.z)))
			btris.append([ta, tb, tc, tmn, tmx])
	print("AUD375_BRIDGE surfaces=%d bridge_tris=%d world_min=%s world_max=%s" % [surf_count, btris.size(), _v(bmn, 2), _v(bmx, 2)])
	var mesh_gap := 1e9
	var mesh_i := -1
	var mesh_inside := 0
	var corridor_bad := 0
	var across_min := 1e9
	for i in inst_verts.size():
		var imn: Vector3 = inst_bb[i][0]
		var imx: Vector3 = inst_bb[i][1]
		var near_bridge := _aaabb(imn, imx, bmn, bmx) < 4.0
		for wv in inst_verts[i]:
			var lp: Vector3 = binv * wv
			if absf(lp.x) <= PondBridgeFrame.RAMP_OUT + 0.6 and absf(lp.z) <= PondBridgeFrame.DECK_HALF_WIDTH + 0.5:
				corridor_bad += 1
			if absf(lp.x) <= PondBridgeFrame.RAMP_OUT + 0.6:
				across_min = minf(across_min, absf(lp.z))
			if not near_bridge:
				continue
			if _paabb(lp, Vector3(-PondBridgeFrame.RAMP_OUT - 0.7, -1.0, -PondBridgeFrame.DECK_HALF_WIDTH - 0.7), Vector3(PondBridgeFrame.RAMP_OUT + 0.7, 6.0, PondBridgeFrame.DECK_HALF_WIDTH + 0.7)) < 2.0:
				mesh_inside += 1
			for t in btris:
				if _paabb(wv, t[3], t[4]) > 2.0:
					continue
				var dd := _pt_tri(wv, t[0], t[1], t[2])
				if dd < mesh_gap:
					mesh_gap = dd
					mesh_i = i
	print("AUD375_BRIDGE_MESH gap=%.4f(i%d) corridor_bad=%d across_min=%.3f" % [mesh_gap, mesh_i, corridor_bad, across_min])

	# --- clearances ---
	var fun = island.get("fun_pass")
	var pickups: Array = []
	var pads: Array = []
	var pots: Array = []
	var puffs: Array = []
	if fun != null:
		for p in fun.pickups:
			var b = p.get("base") if p is Dictionary else ((p as Node3D).global_position if p is Node3D else null)
			if b is Vector3:
				pickups.append(b)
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
		var fn = world.find_child(fnm, true, false)
		if fn is Node3D:
			finds.append({"name": fnm, "pos": (fn as Node3D).global_position})
	var portals: Array = []
	for portal in island.get("portals"):
		if portal is Node3D:
			portals.append((portal as Node3D).global_position)
	var pad_min := 1e9
	var pick_min := 1e9
	var pick_lab := ""
	var find_min := 1e9
	var find_lab := ""
	var portal_min := 1e9
	for i in inst_xf.size():
		var xf: Transform3D = inst_xf[i]
		var fw := true_foot * xf.basis.get_scale().x
		var o2 := Vector2(xf.origin.x, xf.origin.z)
		for p in pads:
			pad_min = minf(pad_min, o2.distance_to(Vector2(p.x, p.z)) - fw - 1.6)
		for j in pickups.size():
			var pk: float = o2.distance_to(Vector2(pickups[j].x, pickups[j].z)) - fw - 0.45
			if pk < pick_min:
				pick_min = pk
				pick_lab = "pickup%d base_y=%.2f" % [j, pickups[j].y]
		for f in finds:
			var fd: float = o2.distance_to(Vector2(f.pos.x, f.pos.z)) - fw
			if fd < find_min:
				find_min = fd
				find_lab = f.name
		for p in portals:
			portal_min = minf(portal_min, o2.distance_to(Vector2(p.x, p.z)) - fw)
	var dark_lantern = game.find_child("ReturnLantern", true, false) as Node3D
	var bell = game.find_child("MarketBell", true, false) as Node3D
	var sun_gate = world.find_child("MeadowSunGate", true, false) as Node3D
	var moon_market = game.find_child("MoonMarket", true, false) as Node3D
	var hub_min := 1e9
	var hub_lab := ""
	var hub_parts: Array = []
	if dark_lantern != null:
		hub_parts.append([Vector2(dark_lantern.global_position.x, dark_lantern.global_position.z), 0.0, "dark_lantern"])
	hub_parts.append([Vector2(-17.6, 2.8), 0.0, "bridge_lamp"])
	hub_parts.append([Vector2(-13.0, 20.0), 3.8, "stone_circle"])
	if bell != null:
		hub_parts.append([Vector2(bell.global_position.x, bell.global_position.z), 1.0, "bell"])
	if sun_gate != null:
		hub_parts.append([Vector2(sun_gate.global_position.x, sun_gate.global_position.z), 3.0, "sun_gate"])
	if moon_market != null:
		hub_parts.append([Vector2(moon_market.global_position.x, moon_market.global_position.z), 1.0, "moon_market"])
	for spec in VillageStalls.STALLS:
		var at: Vector2 = spec.at
		hub_parts.append([at, 2.0, "stall"])
	for p in pots:
		hub_parts.append([Vector2(p.x, p.z), 0.35, "pot"])
	for p in puffs:
		hub_parts.append([Vector2(p.x, p.z), 0.35, "puff"])
	for i in inst_xf.size():
		var xf2: Transform3D = inst_xf[i]
		var fw2 := true_foot * xf2.basis.get_scale().x
		var o3 := Vector2(xf2.origin.x, xf2.origin.z)
		for hp in hub_parts:
			var gap: float = o3.distance_to(hp[0]) - float(hp[1]) - fw2
			if gap < hub_min:
				hub_min = gap
				hub_lab = hp[2]
	var spacing := 1e9
	for i in inst_xf.size():
		for j in range(i):
			spacing = minf(spacing, Vector2(inst_xf[i].origin.x - inst_xf[j].origin.x, inst_xf[i].origin.z - inst_xf[j].origin.z).length())
	print("AUD375_CLEAR pad=%.3f pickup=%.3f(%s) find=%.3f(%s) portal=%.3f hub=%.3f(%s) spacing=%.3f" % [
		pad_min, pick_min, pick_lab, find_min, find_lab, portal_min, hub_min, hub_lab, spacing])
	# BridgeLantern ZapTarget box in true 3D.
	var bl := world.find_child("BridgeLantern", true, false) as Node3D
	if bl != null:
		var bl_boxes: Array = []
		for ch in bl.find_children("*", "CollisionShape3D", true, false):
			var cs2 := ch as CollisionShape3D
			if cs2.shape is BoxShape3D:
				bl_boxes.append({"shape": cs2.shape, "inv": cs2.global_transform.affine_inverse(), "label": "bridge_lantern_box"})
		var b3 := 1e9
		var bxz := 1e9
		for c in bl_boxes:
			var bb3: BoxShape3D = c.shape
			var halfx := bb3.size.x * 0.5
			var halfz := bb3.size.z * 0.5
			var cpos := (c.inv as Transform3D).affine_inverse().origin
			for wv in all_world:
				b3 = minf(b3, _sd(wv, c))
				var dx := maxf(absf(wv.x - cpos.x) - halfx, 0.0)
				var dz := maxf(absf(wv.z - cpos.z) - halfz, 0.0)
				bxz = minf(bxz, Vector2(dx, dz).length() - true_foot * 1.0)
		print("AUD375_LANTERN_ZAP boxes=%d box_size=%s box_pos=%s gap3d=%.3f footprint2d_est=%.3f" % [
			bl_boxes.size(), str((bl_boxes[0].shape as BoxShape3D).size) if bl_boxes.size() > 0 else "-",
			_v((bl_boxes[0].inv as Transform3D).affine_inverse().origin) if bl_boxes.size() > 0 else "-", b3, bxz])

	# --- scope ---
	var mm_count := world.find_children("*", "MultiMeshInstance3D", true, false).size()
	var pots_n: int = fun.pots.size() if fun != null else -1
	var puffs_n: int = fun.puffs.size() if fun != null else -1
	var pads_n: int = fun.pads.size() if fun != null else -1
	var portal_n: int = island.get("portals").size()
	print("AUD375_SCOPE children=%d mm=%d colliders=%d pickups=%d pads=%d pots=%d puffs=%d finds=%d portals=%d stalls=%d" % [
		world.get_child_count(), mm_count, cols.size(), pickups.size(), pads_n, pots_n, puffs_n, finds.size(), portal_n, VillageStalls.STALLS.size()])

	# --- framing ---
	var along := Vector3(PondBridgeFrame.ALONG.x, 0.0, PondBridgeFrame.ALONG.y)
	var across := Vector3(along.z, 0.0, -along.x)
	var arch: Vector3 = world.arch_point()
	var gate_ground: float = float(world.height_at(arch.x, arch.z))
	var near_at: Vector3 = PondBridgeFrame.CENTRE + along * 6.95
	explorer.third_person = true
	explorer.set_active(true)
	var arrival := PondBridgeFrame.CENTRE + along * 12.0
	explorer.global_position = Vector3(arrival.x, float(world.height_at(arrival.x, arrival.z)) + 0.12, arrival.z)
	explorer.velocity = Vector3.ZERO
	_aim_at(Vector3(arch.x, gate_ground + 2.35, arch.z))
	await _seconds(0.8)
	explorer.camera.make_current()
	await _frames(12)
	var cam: Camera3D = explorer.camera
	var in_fr := 0
	var sx0 := 1e9
	var sx1 := -1e9
	var sy0 := 1e9
	var sy1 := -1e9
	for wv in all_world:
		if cam.is_position_in_frustum(wv):
			in_fr += 1
		var sp := cam.unproject_position(wv)
		sx0 = minf(sx0, sp.x)
		sx1 = maxf(sx1, sp.x)
		sy0 = minf(sy0, sp.y)
		sy1 = maxf(sy1, sp.y)
	var inst_in := 0
	for i in inst_bb.size():
		var c3: Vector3 = ((inst_bb[i][0] as Vector3) + (inst_bb[i][1] as Vector3)) * 0.5
		if cam.is_position_in_frustum(c3):
			inst_in += 1
	print("AUD375_FRAME cam=%s child=%s infrustum=%d/%d inst=%d/%d rect=[%.1f..%.1f]x[%.1f..%.1f]" % [
		_v(cam.global_position), _v(explorer.global_position), in_fr, all_world.size(), inst_in, mm.instance_count, sx0, sx1, sy0, sy1])
	# occlusion: build lily world triangles
	var all_tris: Array = []
	for i in inst_verts.size():
		var wv_i: Array = inst_verts[i]
		var imn2: Vector3 = inst_bb[i][0]
		var imx2: Vector3 = inst_bb[i][1]
		var tris: Array = []
		for k in range(0, idx.size(), 3):
			tris.append([wv_i[idx[k]], wv_i[idx[k + 1]], wv_i[idx[k + 2]]])
		all_tris.append({"mn": imn2, "mx": imx2, "tris": tris})
	var targets: Array = []
	targets.append(["bridge_deck_near", PondBridgeFrame.CENTRE + along * 3.6 + Vector3(0, 0.15, 0)])
	targets.append(["bridge_deck_centre", PondBridgeFrame.CENTRE + Vector3(0, 0.2, 0)])
	targets.append(["bridge_deck_far", PondBridgeFrame.CENTRE - along * 3.6 + Vector3(0, 0.15, 0)])
	targets.append(["bridge_arch_top", arch + Vector3(0, 4.25, 0)])
	targets.append(["bridge_banner", arch + Vector3(0, 3.55, 0)])
	targets.append(["threshold_left", near_at - across * 2.45 + Vector3(0, float(world.height_at(near_at.x, near_at.z)) + 1.65, 0)])
	targets.append(["threshold_right", near_at + across * 2.45 + Vector3(0, float(world.height_at(near_at.x, near_at.z)) + 1.65, 0)])
	var crest = world.find_child("BridgeCrestOrb", true, false)
	var beam = world.find_child("BridgeGateBeam", true, false)
	if crest is Node3D:
		targets.append(["bridge_crest_orb", (crest as Node3D).global_position])
	if beam is Node3D:
		targets.append(["bridge_gate_beam", (beam as Node3D).global_position])
	for i in pickups.size():
		targets.append(["pickup%d" % i, pickups[i] + Vector3(0, 0.45, 0)])
	for i in pads.size():
		targets.append(["pad%d" % i, pads[i] + Vector3(0, 0.5, 0)])
	for i in portals.size():
		targets.append(["portal%d" % i, portals[i] + Vector3(0, 2.2, 0)])
	for f in finds:
		targets.append(["find_" + f.name, f.pos + Vector3(0, 0.5, 0)])
	var lan = game.find_child("ReturnLantern", true, false)
	if lan is Node3D:
		targets.append(["dark_lantern", (lan as Node3D).global_position + Vector3(0, 0.8, 0)])
	if bell != null:
		targets.append(["market_bell", bell.global_position + Vector3(0, 0.1, 0)])
	targets.append(["stone_circle", Vector3(-13.0, float(world.height_at(-13.0, 20.0)) + 1.4, 20.0)])
	for pi in MeadowWorld.PATHS[3].size():
		var pt: Vector2 = MeadowWorld.PATHS[3][pi]
		targets.append(["path4_%d" % pi, Vector3(pt.x, float(world.height_at(pt.x, pt.y)) + 0.15, pt.y)])
	var blocked: Array = []
	var blocked_pk := 0
	var o := cam.global_position
	for t in targets:
		var d: Vector3 = t[1] - o
		var hit := 0
		for inst in all_tris:
			if not _ray_box(o, d, inst.mn, inst.mx):
				continue
			for tri in inst.tris:
				if _ray_tri(o, d, tri[0], tri[1], tri[2]):
					hit += 1
		if hit > 0:
			blocked.append("%s(%d)" % [t[0], hit])
			if String(t[0]).begins_with("pickup"):
				blocked_pk += 1
	print("AUD375_OCC targets=%d blocked=%d blocked_pickups=%d list=%s" % [targets.size(), blocked.size(), blocked_pk, str(blocked)])

	_check(spots_ok == SPOTS.size(), "all 14 spots and scales match")
	_check(inside == 0 and nearest > 0.3, "0 lily vertices inside own exact collider shapes; nearest %.3f" % nearest)
	_check(q_hits_hi == active_near.size() and q_hits_lo == active_near.size(), "engine sphere query agrees with own exact distance at the nearest vertex of every instance (active colliders)")
	_check(corridor_bad == 0, "0 vertices in the bridge deck/ramp/parapet corridor")
	_check(blocked.is_empty(), "0 blocked targets from arrival camera")
	print("AUD375_DONE checks=%d errors=%d" % [checks, errors])
	_complete()
