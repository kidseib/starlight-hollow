extends "res://tools/qa/qa_base.gd"

## Piece 377: independent audit measurements of the 376 Far gate look pass.
## Own code (not a copy of the 376 check probe): extracts yaw/Y-scale from the
## MultiMesh basis columns, measures the real PATHS polylines, exact collider
## shape distances (cross-checked with engine sphere queries), engine capsule
## probes along the far-bank path, 2D and 3D clearances for every named box,
## node scope and the arrival/approach chase-camera framing + gate occlusion.
## Run windowed 1280x720. Calls _complete() on its last line.

const SPOTS := [
	[-18.45, -1.96, 1.00], [-21.83, 0.45, 0.96], [-19.11, -2.97, 1.04], [-22.59, -0.48, 1.00],
	[-19.85, -3.92, 1.00], [-23.35, -1.42, 1.03], [-20.59, -4.86, 1.05], [-24.00, -2.42, 0.97],
	[-21.28, -5.84, 0.95], [-24.66, -3.43, 0.98],
]
const SEED := 0x3761
const PATH_CLEAR := 1.25
const GATE_HALF := 1.075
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
				lab = "line%d[%d]" % [li, k]
	return [best, lab]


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
					"label": "%s/%s" % [_owner_label(cs), sh.get_class()]})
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


func _aaabb(amn: Vector3, amx: Vector3, bmn: Vector3, bmx: Vector3) -> float:
	var d := Vector3(maxf(maxf(amn.x - bmx.x, bmn.x - amx.x), 0.0), maxf(maxf(amn.y - bmx.y, bmn.y - amx.y), 0.0), maxf(maxf(amn.z - bmx.z, bmn.z - amx.z), 0.0))
	return d.length()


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


## Independent extraction: yaw = atan2(-col0.z, col0.x), sc = |col0|,
## ys = |col1| / sc; compare with RNG draws in the given order.
func _seed_check(mm: MultiMesh, reverse: bool, seed_val: int) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_val
	var ok := 0
	var worst := 0.0
	for i in mm.instance_count:
		var xf := mm.get_instance_transform(i)
		var col0 := xf.basis.x
		var col1 := xf.basis.y
		var col2 := xf.basis.z
		var sc := col0.length()
		var yaw := atan2(-col0.z, col0.x)
		var ys := col1.length() / maxf(sc, 1e-9)
		var rot := Basis(Vector3.UP, yaw)
		var ex := col0.normalized().distance_to(rot.x)
		var ez := col2.normalized().distance_to(rot.z)
		var ey := col1.normalized().distance_to(Vector3.UP)
		var yaw_e: float
		var ys_e: float
		if reverse:
			ys_e = rng.randf_range(0.94, 1.06)
			yaw_e = rng.randf() * TAU
		else:
			yaw_e = rng.randf() * TAU
			ys_e = rng.randf_range(0.94, 1.06)
		var dy := absf(wrapf(yaw - yaw_e, -PI, PI))
		var dys := absf(ys - ys_e)
		var e := maxf(maxf(ex, maxf(ez, ey)), maxf(dy, dys))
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

	var stars := world.find_child("FarGateWaystars", false, false) as MultiMeshInstance3D
	_check(stars != null and stars.multimesh != null and stars.multimesh.mesh != null, "FarGateWaystars present")
	if stars == null or stars.multimesh == null or stars.multimesh.mesh == null:
		_allow_early_exit()
		return
	var mm := stars.multimesh
	print("AUD377_NODE parent_is_world=%s parent=%s last_child=%s child_count=%d inst=%d shadow=%d groups=%s children=%d" % [
		str(stars.get_parent() == world), String(stars.get_parent().name), String(world.get_child(world.get_child_count() - 1).name),
		world.get_child_count(), mm.instance_count, stars.cast_shadow, str(stars.get_groups()), stars.get_child_count()])
	var bad_kinds := 0
	for cls in ["CollisionShape3D", "CollisionObject3D", "Area3D", "ZapTarget", "Light3D", "Script"]:
		bad_kinds += stars.find_children("*", cls, true, false).size()
	print("AUD377_NODE_EXTRA bad=%d script=%s material=%s" % [bad_kinds, str(stars.get_script()), stars.material_override.get_class() if stars.material_override != null else "-"])
	if stars.material_override is StandardMaterial3D:
		var m := stars.material_override as StandardMaterial3D
		print("AUD377_MAT vcol=%s albedo=%s rough=%.3f spec=%.3f rim=%s %.3f/%.3f" % [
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
	print("AUD377_MESH verts=%d tris=%d colours=%d surfaces=%d bb=[%s..%s] true_foot=%.4f bbox_corner=%.4f" % [
		verts.size(), idx.size() / 3, vcols.size() if vcols != null else 0, mm.mesh.get_surface_count(),
		_v(lmn, 4), _v(lmx, 4), true_foot, Vector2(bx, bz).length()])

	var along := Vector3(PondBridgeFrame.ALONG.x, 0.0, PondBridgeFrame.ALONG.y)
	var across := Vector3(along.z, 0.0, -along.x)
	var arch: Vector3 = world.arch_point()
	var gate_ground: float = float(world.height_at(arch.x, arch.z))

	var spots_ok := 0
	var origin_err := 0.0
	var inst_xf: Array = []
	var inst_verts: Array = []
	var inst_bb: Array = []
	var all_world: Array = []
	var pos_lines: Array[String] = []
	for i in mm.instance_count:
		var xf := mm.get_instance_transform(i)
		inst_xf.append(xf)
		var sc := xf.basis.x.length()
		if i < SPOTS.size() and Vector2(xf.origin.x - float(SPOTS[i][0]), xf.origin.z - float(SPOTS[i][1])).length() < 0.001 and absf(sc - float(SPOTS[i][2])) < 0.0005:
			spots_ok += 1
		origin_err = maxf(origin_err, absf(xf.origin.y - (float(world.height_at(xf.origin.x, xf.origin.z)) - 0.015)))
		var rel := xf.origin - arch
		pos_lines.append("i%d la=%.2f lc=%.2f" % [i, rel.dot(along), rel.dot(across)])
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
	print("AUD377_SPOTS matched=%d/%d origin_err_max=%.5f" % [spots_ok, SPOTS.size(), origin_err])
	print("AUD377_ORIGIN_LONG " + " | ".join(pos_lines))

	var fwd := _seed_check(mm, false, SEED)
	var rev := _seed_check(mm, true, SEED)
	var wrong := _seed_check(mm, false, 0x3762)
	var rng_print := RandomNumberGenerator.new()
	rng_print.seed = SEED
	var yaws: Array = []
	var ysc: Array = []
	var seed_lines: Array[String] = []
	for i in mm.instance_count:
		var yy := rng_print.randf() * TAU
		var ysv := rng_print.randf_range(0.94, 1.06)
		yaws.append(yy)
		ysc.append(ysv)
		var xf0: Transform3D = inst_xf[i]
		var c0 := xf0.basis.x.length()
		var c1 := xf0.basis.y.length() / maxf(c0, 1e-9)
		var cyaw := atan2(-xf0.basis.x.z, xf0.basis.x.x)
		seed_lines.append("i%d yaw=%.3f/%.3f ys=%.3f/%.3f col=%.3f/%.3f/%.3f" % [i, cyaw, yy, c1, ysv, xf0.basis.x.length(), xf0.basis.y.length(), xf0.basis.z.length()])
	print("AUD377_SEED yaw_first=%d/%d worst=%.6f reverse=%d/%d worst=%.4f wrong_seed=%d/%d worst=%.4f" % [
		fwd.ok, mm.instance_count, fwd.worst, rev.ok, mm.instance_count, rev.worst, wrong.ok, mm.instance_count, wrong.worst])
	print("AUD377_SEED_LINES " + " | ".join(seed_lines))
	var yaw_set := {}
	for yy in yaws:
		yaw_set[snappedf(yy, 0.001)] = true
	print("AUD377_SEED_VARIETY distinct_yaw=%d min_ys=%.3f max_ys=%.3f" % [yaw_set.size(), ysc.min(), ysc.max()])
	_check(fwd.ok == mm.instance_count, "own seed extraction: yaw-first RNG reproduces all 10 bases")
	_check(rev.ok == 0, "own seed extraction: reverse order fails")
	_check(wrong.ok == 0, "own seed extraction: wrong seed fails")
	_check(yaw_set.size() >= 9, "the 10 yaws are distinct")
	_check(spots_ok == SPOTS.size() and origin_err < 0.0005, "all 10 spots, scales and origins match")

	# --- ground ---
	var gap_min := 1e9
	var gap_max := -1e9
	for i in inst_verts.size():
		var oy: float = (inst_xf[i] as Transform3D).origin.y
		for wv in inst_verts[i]:
			var vloc: Vector3 = (inst_xf[i] as Transform3D).affine_inverse() * (wv as Vector3)
			if vloc.y <= lmn.y + 0.0005:
				var gap: float = wv.y - float(world.height_at(wv.x, wv.z))
				gap_min = minf(gap_min, gap)
				gap_max = maxf(gap_max, gap)
	print("AUD377_GROUND gap_min=%.4f gap_max=%.4f origin_err_max=%.5f" % [gap_min, gap_max, origin_err])

	# --- PATHS ---
	var pmin := 1e9
	var plab := ""
	var punder := 0
	var band_n := 0
	var band_min := 1e9
	var band_under := 0
	for i in inst_verts.size():
		var oy2: float = (inst_xf[i] as Transform3D).origin.y
		for wv in inst_verts[i]:
			var pd := _path(wv.x, wv.z)
			if pd[0] < pmin:
				pmin = pd[0]
				plab = "%s i%d at (%s)" % [pd[1], i, _v(wv, 2)]
			if pd[0] < PATH_CLEAR:
				punder += 1
			if wv.y >= oy2 - 0.01 and wv.y <= oy2 + 3.0:
				band_n += 1
				if pd[0] < band_min:
					band_min = pd[0]
				if pd[0] < PATH_CLEAR:
					band_under += 1
	print("AUD377_PATH lines=%d all_min=%.4f(%s) under=%.0f n=%d band_n=%d band_min=%.4f band_under=%d" % [
		MeadowWorld.PATHS.size(), pmin, plab, punder, all_world.size(), band_n, band_min, band_under])

	# --- gateway corridor and longitudinal positions ---
	var corridor_bad := 0
	var corridor_n := 0
	var across_min := 1e9
	var post_a: Vector2 = Vector2(arch.x, arch.z) + Vector2(across.x, across.z) * 2.45
	var post_b: Vector2 = Vector2(arch.x, arch.z) - Vector2(across.x, across.z) * 2.45
	var post_min := 1e9
	var far_min := 1e9
	var near_max := -1e9
	for i in inst_verts.size():
		for wv in inst_verts[i]:
			var rel: Vector3 = wv - arch
			var la: float = rel.dot(along)
			var lc := absf(rel.dot(across))
			far_min = minf(far_min, la)
			near_max = maxf(near_max, la)
			if la >= -8.0 and la <= 2.6:
				corridor_n += 1
				across_min = minf(across_min, lc)
				if lc <= GATE_HALF:
					corridor_bad += 1
			post_min = minf(post_min, minf(Vector2(wv.x, wv.z).distance_to(post_a), Vector2(wv.x, wv.z).distance_to(post_b)))
	print("AUD377_CORRIDOR verts_in_range=%d across_min=%.3f bad=%d half_width=%.3f post_2d_min=%.3f la_range=[%.3f..%.3f]" % [
		corridor_n, across_min, corridor_bad, GATE_HALF, post_min, far_min, near_max])

	# --- colliders exact + engine cross-check ---
	var cols := _collect_cols()
	var nonterrain: Array = []
	var terrain_bodies: Array = []
	for c in cols:
		if c.terrain:
			terrain_bodies.append(c.body)
		else:
			nonterrain.append(c)
	var layer0 := 0
	for c in nonterrain:
		if c.layer == 0:
			layer0 += 1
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
				if _aaabb(imn0, imx0, c.mn, c.mx) > 6.0:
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
	print("AUD377_COLS total=%d nonterrain=%d inside=%d nearest=%.4f(%s i%d) layer0=%d" % [cols.size(), nonterrain.size(), inside, nearest, near_lab, near_i, layer0])
	var space := explorer.get_world_3d().direct_space_state
	var q_hits_hi := 0
	var q_hits_lo := 0
	var q_fail: Array[String] = []
	var inst_lab: Array[String] = []
	for entry in inst_min:
		var d_i: float = entry[0]
		var p_i: Vector3 = entry[1]
		var ii: int = entry[2]
		var nlab := ""
		for c in nonterrain:
			if c.layer != 0 and _aaabb(p_i, p_i, c.mn, c.mx) < 3.0 and _sd(p_i, c) < d_i + 0.0005:
				nlab = "%s(layer=%d)" % [c.label, c.layer]
				break
		if nlab == "":
			for c in nonterrain:
				if _aaabb(p_i, p_i, c.mn, c.mx) < 3.0 and _sd(p_i, c) < d_i + 0.0005:
					nlab = "%s(layer=%d)" % [c.label, c.layer]
					break
		inst_lab.append("i%d:%.3f:%s" % [ii, d_i, nlab])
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
	print("AUD377_COL_ENGINE checked=%d hi_hit=%d lo_clear=%d fails=%s" % [inst_min.size(), q_hits_hi, q_hits_lo, str(q_fail)])
	print("AUD377_COL_PER_INST " + " ".join(inst_lab))

	# --- engine capsule along the far-bank path near the waystars ---
	var cap := CapsuleShape3D.new()
	cap.radius = 0.35
	cap.height = 1.2
	var cap_pts := 0
	var cap_hits := 0
	var cap_hits_near := 0
	var cap_hit_labels := {}
	var cap_min_path := 1e9
	var cap_near_inst := -1
	var cap_min_vertex := 1e9
	var cap_min_vertex_i := -1
	for li in MeadowWorld.PATHS.size():
		var line: Array = MeadowWorld.PATHS[li]
		for k in range(line.size() - 1):
			var a: Vector2 = line[k]
			var b: Vector2 = line[k + 1]
			var seg_n := int(maxf(ceil(a.distance_to(b) / 0.25), 1.0))
			for s in seg_n + 1:
				var pt := a.lerp(b, float(s) / float(seg_n))
				var near_d := 1e9
				var near_ii := -1
				for i in inst_xf.size():
					var o2: Vector2 = Vector2((inst_xf[i] as Transform3D).origin.x, (inst_xf[i] as Transform3D).origin.z)
					var dd := pt.distance_to(o2)
					if dd < near_d:
						near_d = dd
						near_ii = i
				if near_d > 12.0:
					continue
				var relp := Vector3(pt.x - arch.x, 0.0, pt.y - arch.z)
				var lap: float = relp.dot(along)
				if lap > -2.9:
					continue
				cap_pts += 1
				var cw := Vector3(pt.x, float(world.height_at(pt.x, pt.y)) + 0.72, pt.y)
				for i in inst_xf.size():
					var oc: Vector2 = Vector2((inst_xf[i] as Transform3D).origin.x, (inst_xf[i] as Transform3D).origin.z)
					if pt.distance_to(oc) < cap_min_path:
						cap_min_path = pt.distance_to(oc)
						cap_near_inst = i
				var near_v := 1e9
				for i in inst_verts.size():
					for wv in inst_verts[i]:
						var qd := Vector2(pt.x, pt.y).distance_to(Vector2((wv as Vector3).x, (wv as Vector3).z))
						if qd < near_v:
							near_v = qd
							if qd < cap_min_vertex:
								cap_min_vertex = qd
								cap_min_vertex_i = i
				var q2 := PhysicsShapeQueryParameters3D.new()
				q2.shape = cap
				q2.transform = Transform3D(Basis(), cw)
				q2.collision_mask = 0xFFFFFFFF
				q2.collide_with_areas = true
				q2.collide_with_bodies = true
				for hit in space.intersect_shape(q2, 32):
					if not terrain_bodies.has(hit.collider):
						cap_hits += 1
						if near_v < 0.6:
							cap_hits_near += 1
						var cn: Node = hit.collider
						var cl := String(cn.name)
						if cl.begins_with("@") and cn.get_parent() != null:
							cl = "%s<%s>" % [cl, String(cn.get_parent().name)]
						cap_hit_labels[cl] = int(cap_hit_labels.get(cl, 0)) + 1
	print("AUD377_CAPSULE r=0.35 h=1.2 path_points_near=%d nonterrain_hits=%d hits_near_waystar=%.0f hit_bodies=%s min_path_vertex_xz=%.3f(i%d) nearest_origin_center=%.3f(i%d)" % [cap_pts, cap_hits, cap_hits_near, str(cap_hit_labels), cap_min_vertex, cap_min_vertex_i, cap_min_path, cap_near_inst])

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
	var pad_i := -1
	var pick2d_min := 1e9
	var pick2d_lab := ""
	var pick3d_min := 1e9
	var pick3d_lab := ""
	var find_min := 1e9
	var find_lab := ""
	var portal_min := 1e9
	for i in inst_xf.size():
		var xf: Transform3D = inst_xf[i]
		var fw := true_foot * xf.basis.x.length()
		var o2 := Vector2(xf.origin.x, xf.origin.z)
		for p in pads:
			var bed: float = o2.distance_to(Vector2(p.x, p.z)) - fw - 1.6
			if bed < pad_min:
				pad_min = bed
				pad_i = i
		for j in pickups.size():
			var pk: float = o2.distance_to(Vector2(pickups[j].x, pickups[j].z)) - fw - 0.45
			if pk < pick2d_min:
				pick2d_min = pk
				pick2d_lab = "pickup%d base_y=%.2f" % [j, pickups[j].y]
			var p3: Vector3 = pickups[j] + Vector3(0.0, 0.45, 0.0)
			for wv in inst_verts[i]:
				var d3: float = wv.distance_to(p3)
				if d3 < pick3d_min:
					pick3d_min = d3
					pick3d_lab = "pickup%d" % j
		for f in finds:
			var fd: float = o2.distance_to(Vector2(f.pos.x, f.pos.z)) - fw
			if fd < find_min:
				find_min = fd
				find_lab = f.name
		for p in portals:
			portal_min = minf(portal_min, o2.distance_to(Vector2(p.x, p.z)) - fw)
	print("AUD377_CLEAR pad_bed=%.3f(i%d) pickup_2d=%.3f(%s) pickup_3d=%.3f(%s) find=%.3f(%s) portal=%.3f" % [
		pad_min, pad_i, pick2d_min, pick2d_lab, pick3d_min, pick3d_lab, find_min, find_lab, portal_min])

	# Hub pieces and named boxes (2D footprint gap and 3D vertex gap).
	var dark_lantern = game.find_child("ReturnLantern", true, false) as Node3D
	var bell = game.find_child("MarketBell", true, false) as Node3D
	var sun_gate = world.find_child("MeadowSunGate", true, false) as Node3D
	var moon_market = game.find_child("MoonMarket", true, false) as Node3D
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
	var hub_min := 1e9
	var hub_lab := ""
	for i in inst_xf.size():
		var xf2: Transform3D = inst_xf[i]
		var fw2 := true_foot * xf2.basis.x.length()
		var o3 := Vector2(xf2.origin.x, xf2.origin.z)
		for hp in hub_parts:
			var gap: float = o3.distance_to(hp[0]) - float(hp[1]) - fw2
			if gap < hub_min:
				hub_min = gap
				hub_lab = hp[2]
	print("AUD377_HUB hub_min=%.3f(%s)" % [hub_min, hub_lab])
	for lnm in ["PathLantern5", "PathLantern6"]:
		var pn = world.find_child(lnm, true, false)
		if pn is Node3D:
			var pl_min := 1e9
			for i in inst_xf.size():
				var xf3: Transform3D = inst_xf[i]
				var fw3 := true_foot * xf3.basis.x.length()
				pl_min = minf(pl_min, Vector2(xf3.origin.x, xf3.origin.z).distance_to(Vector2((pn as Node3D).global_position.x, (pn as Node3D).global_position.z)) - fw3 - 0.12)
			print("AUD377_PATHLANTERN %s gap=%.3f" % [lnm, pl_min])
	for knm in ["ZoneLantern", "BridgeLantern", "SqueakPuff0"]:
		var kn = game.find_child(knm, true, false)
		if kn == null:
			kn = world.find_child(knm, true, false)
		if kn == null:
			continue
		var boxes: Array = []
		for ch in (kn as Node).find_children("*", "CollisionShape3D", true, false):
			var cs2 := ch as CollisionShape3D
			if cs2.shape is BoxShape3D:
				boxes.append({"shape": cs2.shape, "inv": cs2.global_transform.affine_inverse()})
		var b2d := 1e9
		var b3d := 1e9
		for c in boxes:
			var half: Vector3 = (c.shape as BoxShape3D).size * 0.5
			var inv: Transform3D = c.inv
			var cpos: Vector3 = inv.affine_inverse().origin
			for i in inst_xf.size():
				var xf4: Transform3D = inst_xf[i]
				var fw4 := true_foot * xf4.basis.x.length()
				var qx := maxf(absf(xf4.origin.x - cpos.x) - half.x, 0.0)
				var qz := maxf(absf(xf4.origin.z - cpos.z) - half.z, 0.0)
				b2d = minf(b2d, Vector2(qx, qz).length() - fw4)
			for wv in all_world:
				b3d = minf(b3d, _sd(wv, {"shape": c.shape, "inv": inv}))
		print("AUD377_BOX name=%s boxes=%d size=%s pos=%s gap2d_footprint=%.3f gap3d_vertex=%.3f" % [
			knm, boxes.size(), str((boxes[0].shape as BoxShape3D).size) if boxes.size() > 0 else "-",
			_v((boxes[0].inv as Transform3D).affine_inverse().origin) if boxes.size() > 0 else "-", b2d, b3d])
	var spacing := 1e9
	var spacing_pair := ""
	for i in inst_xf.size():
		for j in range(i):
			var sep := Vector2((inst_xf[i] as Transform3D).origin.x - (inst_xf[j] as Transform3D).origin.x, (inst_xf[i] as Transform3D).origin.z - (inst_xf[j] as Transform3D).origin.z).length()
			if sep < spacing:
				spacing = sep
				spacing_pair = "i%d-i%d" % [j, i]
	print("AUD377_SPACING min=%.3f(%s)" % [spacing, spacing_pair])

	# --- scope ---
	var mm_count := world.find_children("*", "MultiMeshInstance3D", true, false).size()
	var pots_n: int = fun.pots.size() if fun != null else -1
	var puffs_n: int = fun.puffs.size() if fun != null else -1
	var pads_n: int = fun.pads.size() if fun != null else -1
	print("AUD377_SCOPE children=%d mm=%d colliders=%d pickups=%d pads=%d pots=%d puffs=%d finds=%d portals=%d stalls=%d" % [
		world.get_child_count(), mm_count, cols.size(), pickups.size(), pads_n, pots_n, puffs_n, finds.size(), island.get("portals").size(), VillageStalls.STALLS.size()])

	# --- framing at arrival and approach ---
	var near_at: Vector3 = PondBridgeFrame.CENTRE + along * 6.95
	var all_tris: Array = []
	for i in inst_verts.size():
		var wv_i: Array = inst_verts[i]
		var tris: Array = []
		for k in range(0, idx.size(), 3):
			tris.append([wv_i[idx[k]], wv_i[idx[k + 1]], wv_i[idx[k + 2]]])
		all_tris.append({"mn": inst_bb[i][0], "mx": inst_bb[i][1], "tris": tris})
	explorer.third_person = true
	explorer.set_active(true)
	for st in [["arrival", 12.0], ["approach", 8.6]]:
		var at: Vector3 = PondBridgeFrame.CENTRE + along * float(st[1])
		explorer.global_position = Vector3(at.x, float(world.height_at(at.x, at.z)) + 0.12, at.z)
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
		var targets: Array = []
		for side: float in [-1.0, 1.0]:
			var foot: Vector3 = arch + across * (2.45 * side)
			foot.y = float(world.height_at(foot.x, foot.z))
			targets.append(["post_head_%d" % int(side), foot + Vector3(0, 4.35, 0)])
			targets.append(["post_base_%d" % int(side), foot + Vector3(0, 0.6, 0)])
		targets.append(["beam_centre", Vector3(arch.x, gate_ground + 4.25, arch.z)])
		targets.append(["beam_left", Vector3(arch.x, gate_ground + 4.25, arch.z) + across * 2.6])
		targets.append(["beam_right", Vector3(arch.x, gate_ground + 4.25, arch.z) - across * 2.6])
		targets.append(["banner_centre", Vector3(arch.x, gate_ground + 3.55, arch.z)])
		targets.append(["banner_left", Vector3(arch.x, gate_ground + 3.55, arch.z) + across * 1.9])
		targets.append(["banner_right", Vector3(arch.x, gate_ground + 3.55, arch.z) - across * 1.9])
		var crest = world.find_child("BridgeCrestOrb", true, false)
		if crest is Node3D:
			targets.append(["crest_orb", (crest as Node3D).global_position])
		targets.append(["crest_flag_left", Vector3(arch.x, gate_ground + 6.30, arch.z) + across * 0.62])
		targets.append(["crest_flag_right", Vector3(arch.x, gate_ground + 6.30, arch.z) - across * 0.62])
		targets.append(["arch_lantern", Vector3(arch.x, gate_ground + 2.77, arch.z)])
		var ng: float = float(world.height_at(near_at.x, near_at.z))
		targets.append(["threshold_left", near_at - across * 2.45 + Vector3(0, ng + 2.4, 0)])
		targets.append(["threshold_right", near_at + across * 2.45 + Vector3(0, ng + 2.4, 0)])
		var in_frame := 0
		var blocked: Array = []
		var o := cam.global_position
		for t in targets:
			var tp: Vector3 = t[1]
			if cam.is_position_in_frustum(tp):
				in_frame += 1
			var d: Vector3 = tp - o
			var hits := 0
			for inst in all_tris:
				if not _ray_box(o, d, inst.mn, inst.mx):
					continue
				for tri in inst.tris:
					if _ray_tri(o, d, tri[0], tri[1], tri[2]):
						hits += 1
			if hits > 0:
				blocked.append("%s(%d)" % [t[0], hits])
		print("AUD377_FRAME stand=%s cam=%s child=%s infrustum=%d/%d inst=%d/%d rect=[%.1f..%.1f]x[%.1f..%.1f] targets=%d in_frame=%d blocked=%d list=%s" % [
			str(st[0]), _v(cam.global_position), _v(explorer.global_position), in_fr, all_world.size(), inst_in, mm.instance_count,
			sx0, sx1, sy0, sy1, targets.size(), in_frame, blocked.size(), str(blocked)])
		_check(in_frame == targets.size(), "%s: all %d own gate targets in frame" % [str(st[0]), targets.size()])
		_check(blocked.is_empty(), "%s: own waystar triangles block 0 gate targets" % str(st[0]))

	_check(inside == 0 and nearest > 0.5, "0 waystar vertices inside own exact collider shapes; nearest %.3f" % nearest)
	_check(q_hits_hi == inst_min.size() and q_hits_lo == inst_min.size(), "engine sphere query agrees with own exact distance at the nearest vertex of every instance")
	_check(corridor_bad == 0, "0 vertices in the 2.15 m gateway corridor")
	_check(punder == 0 and pmin >= PATH_CLEAR, "every waystar vertex is at least 1.25 m from the real PATHS centreline")
	_check(cap_hits_near == 0 and cap_min_vertex > 0.6, "engine capsule (r 0.35) along the far-bank path beyond the gate finds 0 hits near any waystar and the nearest path point to any waystar vertex is %.3f m" % cap_min_vertex)
	print("AUD377_DONE checks=%d errors=%d" % [checks, errors])
	_complete()
