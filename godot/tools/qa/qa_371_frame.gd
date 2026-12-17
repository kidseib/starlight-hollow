extends "res://tools/qa/qa_base.gd"

## Piece 371 audit: independent measurements of the 370 Meadow hub look pass.
## Reads everything from the live runtime and the loaded GLBs. Read-only.
## Calls _complete() on its last line.

const WIDTH := 1280
const HEIGHT := 720
const PAD_RADIUS := 0.66
const PAD_BED := 1.6
const PICKUP_R := 0.45
const STONE_CIRCLE := Vector2(-13.0, 20.0)
const STONE_RADIUS := 3.8
const SPOTS := [
	[-14.5, 28.5, 1.0], [7.5, 26.0, 0.95], [-14.0, 26.0, 1.0], [15.5, 26.5, 0.95],
	[-18.0, 23.5, 0.95], [20.0, 22.0, 1.0], [17.5, 15.5, 0.9], [-24.5, 23.5, 0.95],
	[-6.5, 6.0, 0.9], [17.5, 7.0, 1.0], [6.5, -4.5, 0.95], [-7.0, -4.0, 0.9],
	[-10.0, -12.0, 1.0], [9.5, -12.5, 0.95], [-8.5, -27.0, 0.95], [9.0, -27.5, 1.0],
]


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


func _point_aabb_dist(p: Vector3, mn: Vector3, mx: Vector3) -> float:
	var q := Vector3(clampf(p.x, mn.x, mx.x), clampf(p.y, mn.y, mx.y), clampf(p.z, mn.z, mx.z))
	return p.distance_to(q)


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


func _tri_mesh(node: MeshInstance3D) -> Array:
	var out: Array = []
	var arr := node.mesh.surface_get_arrays(0)
	var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
	var xf := node.global_transform
	for i in range(0, idx.size(), 3):
		out.append([xf * verts[idx[i]], xf * verts[idx[i + 1]], xf * verts[idx[i + 2]]])
	return out


func _mesh_verts(node: MeshInstance3D) -> Array:
	var out: Array = []
	if node == null or node.mesh == null:
		return out
	for s in node.mesh.get_surface_count():
		var arr := node.mesh.surface_get_arrays(s)
		var verts = arr[Mesh.ARRAY_VERTEX]
		if verts == null:
			continue
		var xf := node.global_transform
		for v in verts:
			out.append(xf * (v as Vector3))
	return out


func _owner_path(cs: CollisionShape3D) -> String:
	var parts: Array[String] = []
	var n: Node = cs
	for i in 4:
		if n == null:
			break
		parts.append(String(n.name))
		n = n.get_parent()
	return "/".join(parts)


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
	var gate_mi: MeshInstance3D = null
	if gate is MeshInstance3D:
		gate_mi = gate as MeshInstance3D
	elif gate != null:
		var mm := gate.find_children("*", "MeshInstance3D", true, false)
		if not mm.is_empty():
			gate_mi = mm[0] as MeshInstance3D
	var gverts: Array[Vector3] = []
	var gtris: Array = []
	var glocal: Array[Vector3] = []
	var min_local := Vector3(1e9, 1e9, 1e9)
	var max_local := Vector3(-1e9, -1e9, -1e9)
	var wmin := Vector3(1e9, 1e9, 1e9)
	var wmax := Vector3(-1e9, -1e9, -1e9)
	var gcols: PackedColorArray = PackedColorArray()
	if gate_mi != null and gate_mi.mesh != null:
		var arr := gate_mi.mesh.surface_get_arrays(0)
		var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
		var cols = arr[Mesh.ARRAY_COLOR]
		if cols != null:
			gcols = cols
		var xf := gate_mi.global_transform
		for v in verts:
			glocal.append(v)
			min_local = Vector3(minf(min_local.x, v.x), minf(min_local.y, v.y), minf(min_local.z, v.z))
			max_local = Vector3(maxf(max_local.x, v.x), maxf(max_local.y, v.y), maxf(max_local.z, v.z))
			var w: Vector3 = xf * v
			gverts.append(w)
			wmin = Vector3(minf(wmin.x, w.x), minf(wmin.y, w.y), minf(wmin.z, w.z))
			wmax = Vector3(maxf(wmax.x, w.x), maxf(wmax.y, w.y), maxf(wmax.z, w.z))
		for i in range(0, idx.size(), 3):
			gtris.append([gverts[idx[i]], gverts[idx[i + 1]], gverts[idx[i + 2]]])
	print("AUD371_GATE class=%s parent=%s surfaces=%d verts=%d tris=%d colours=%d local=[%s..%s] local_size=(%.4f,%.4f,%.4f) world=[%s..%s] world_size=(%.4f,%.4f,%.4f)" % [
		gate.get_class(), String(gate.get_parent().name), gate_mi.mesh.get_surface_count() if gate_mi != null else 0,
		gverts.size(), gtris.size(), gcols.size(), _v(min_local, 4), _v(max_local, 4),
		max_local.x - min_local.x, max_local.y - min_local.y, max_local.z - min_local.z,
		_v(wmin, 4), _v(wmax, 4), wmax.x - wmin.x, wmax.y - wmin.y, wmax.z - wmin.z,
	])
	print("AUD371_GATE_NODE pos=%s expect_height=%.4f scale=%s yaw=%.4f children=%d" % [
		_v(gate.global_position, 4), float(world.height_at(0.55, 14.2)), _v(gate.global_transform.basis.get_scale(), 4), gate.rotation.y, gate.get_child_count(),
	])
	if gate_mi != null:
		var mat := gate_mi.material_override as StandardMaterial3D
		print("AUD371_MAT shared_with_daisies=%s albedo=%s vcol=%s roughness=%.3f metallic_specular=%.3f rim=%s rim_amt=%.3f rim_tint=%.3f gate_shadow=%d" % [
			str(daisies != null and daisies.material_override == gate_mi.material_override), str(mat.albedo_color) if mat != null else "null",
			str(mat.vertex_color_use_as_albedo) if mat != null else "null", mat.roughness if mat != null else -1.0,
			mat.metallic_specular if mat != null else -1.0, str(mat.rim_enabled) if mat != null else "null",
			mat.rim if mat != null else -1.0, mat.rim_tint if mat != null else -1.0, gate_mi.cast_shadow,
		])
	for nm in ["MeadowSunGate", "MeadowSunDaisies"]:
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
		print("AUD371_NEW name=%s bodies=%d areas=%d zaps=%d lights=%d scripts=%d geoms=%d shadow_off=%s" % [nm, bodies, areas, zaps, lights, scripts, geoms.size(), str(shadow_off)])

	# ---- Ground contact: terrain function vs terrain ray vs _ground_at.
	var bottom_n := 0
	var gmin_h := 1e9
	var gmax_h := -1e9
	var gsum_h := 0.0
	var gmin_r := 1e9
	var gmax_r := -1e9
	var gmin_g := 1e9
	var gmax_g := -1e9
	var ray_diff := 0
	var base_hits := {}
	var space0 := explorer.get_world_3d().direct_space_state
	if gate_mi != null:
		var gn := gate_mi.global_transform.affine_inverse()
		for wv in gverts:
			var lv: Vector3 = gn * wv
			if lv.y <= min_local.y + 0.021:
				bottom_n += 1
				var th: float = float(world.height_at(wv.x, wv.z))
				var ray0 := PhysicsRayQueryParameters3D.create(Vector3(wv.x, 60.0, wv.z), Vector3(wv.x, -60.0, wv.z), 1)
				ray0.exclude = [explorer.get_rid()]
				var hit0 := space0.intersect_ray(ray0)
				var tr := -1e9
				var hname := "none"
				if not hit0.is_empty():
					tr = hit0.position.y
					var hc0: Node = hit0.collider
					hname = String(hc0.name)
					if hc0.get_parent() != null:
						hname = "%s/%s" % [String(hc0.get_parent().name), hname]
				base_hits[hname] = int(base_hits.get(hname, 0)) + 1
				var gr: float = float(island._ground_at(wv.x, wv.z))
				var gh: float = wv.y - th
				var grr: float = wv.y - tr
				var ggr: float = wv.y - gr
				gmin_h = minf(gmin_h, gh)
				gmax_h = maxf(gmax_h, gh)
				gsum_h += gh
				gmin_r = minf(gmin_r, grr)
				gmax_r = maxf(gmax_r, grr)
				gmin_g = minf(gmin_g, ggr)
				gmax_g = maxf(gmax_g, ggr)
				if absf(gr - tr) > 0.002:
					ray_diff += 1
	print("AUD371_GROUND gate_y=%.4f height_at=%.4f ground_at=%.4f base_verts=%d gap_height_at=%.4f..%.4f(mean %.4f) gap_ray=%.4f..%.4f gap_ground_at=%.4f..%.4f ground_at_vs_ray_diff=%d hits=%s" % [
		gate.global_position.y, float(world.height_at(0.55, 14.2)), float(island._ground_at(0.55, 14.2)),
		bottom_n, gmin_h, gmax_h, gsum_h / maxf(float(bottom_n), 1.0), gmin_r, gmax_r, gmin_g, gmax_g, ray_diff, str(base_hits),
	])

	# ---- Real PATHS clearance.
	var walking_n := 0
	var walking_min := 1e9
	var walking_label := ""
	var walking_bad := 0
	var solid_n := 0
	var solid_min := 1e9
	var solid_label := ""
	var solid_bad := 0
	var pillar_n := 0
	var pillar_min := 1e9
	var pillar_label := ""
	var pillar_bad := 0
	var all_min := 1e9
	var all_bad := 0
	var overhead_min_any := 1e9
	var overhead_min_1m := 1e9
	var overhead_over_paths := 0
	if not gverts.is_empty():
		var gn2 := gate_mi.global_transform.affine_inverse()
		for i in gverts.size():
			var wv: Vector3 = gverts[i]
			var lv2: Vector3 = gn2 * wv
			var dres := _path_dist(wv.x, wv.z)
			var d: float = float(dres[0])
			if d < all_min:
				all_min = d
			if d < 1.25:
				all_bad += 1
			if lv2.y < 3.0:
				walking_n += 1
				if d < walking_min:
					walking_min = d
					walking_label = str(dres[1])
				if d < 1.25:
					walking_bad += 1
			if lv2.y < 5.90:
				solid_n += 1
				if d < solid_min:
					solid_min = d
					solid_label = str(dres[1])
				if d < 1.25:
					solid_bad += 1
				if lv2.x < -2.45 or lv2.x > 2.45:
					pillar_n += 1
					if d < pillar_min:
						pillar_min = d
						pillar_label = str(dres[1])
					if d < 1.25:
						pillar_bad += 1
			if lv2.y >= 3.0:
				if d < 1.25:
					overhead_over_paths += 1
					overhead_min_any = minf(overhead_min_any, lv2.y)
				if d < 1.0:
					overhead_min_1m = minf(overhead_min_1m, lv2.y)
	print("AUD371_PATH all_min=%.4f all_under1p25=%d walking_n=%d walking_min=%.4f(%s) walking_under1p25=%d pillar_n=%d pillar_min=%.4f(%s) pillar_under1p25=%d low_structure_n=%d low_structure_min=%.4f overhead_within1p25_n=%d lowest_above_base=%.3f overhead_within1m_lowest=%.3f" % [
		all_min, all_bad, walking_n, walking_min, walking_label, walking_bad, pillar_n, pillar_min, pillar_label, pillar_bad,
		solid_n, solid_min, overhead_over_paths, overhead_min_any, overhead_min_1m,
	])
	# Opening width at the gate plane from the low solid vertices.
	if not gverts.is_empty():
		var gn3 := gate_mi.global_transform.affine_inverse()
		var left_face := -1e9
		var right_face := 1e9
		for wv in gverts:
			var lv3: Vector3 = gn3 * wv
			if lv3.y < 3.0:
				if wv.x < 0.55 and wv.x > left_face:
					left_face = wv.x
				if wv.x > 0.55 and wv.x < right_face:
					right_face = wv.x
		var path_x := 0.8 + (1.8 - 0.8) * ((17.0 - 14.2) / 3.0)
		print("AUD371_OPENING band_lt3m left_face_world=%.3f right_face_world=%.3f gap=%.3f path_x_at_z14p2=%.3f clear_left=%.3f clear_right=%.3f child_radius=0.330 margin_right=%.3f" % [
			left_face, right_face, right_face - left_face, path_x, path_x - left_face, right_face - path_x, right_face - path_x - 0.33,
		])

	# ---- Colliders.
	var cols: Array = []
	var col_classes := {}
	var total_shapes := 0
	var skipped_small := 0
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
				var mn: Vector3 = info[0]
				var mx: Vector3 = info[1]
				var sz := mx - mn
				if sz.x < 40.0 and sz.z < 40.0 and sz.y < 12.0:
					var layer := 0
					if cs.get_parent() is CollisionObject3D:
						layer = (cs.get_parent() as CollisionObject3D).collision_layer
					cols.append({"mn": mn, "mx": mx, "kind": info[2], "owner": info[3], "path": _owner_path(cs), "layer": layer, "parent": String(cs.get_parent().name) if cs.get_parent() != null else "?"})
				else:
					skipped_small += 1
		for ch in cur.get_children():
			stack.append(ch)
	print("AUD371_COLLIDERS total_shapes=%d scanned=%d skipped_large_or_unsupported=%d classes=%s" % [total_shapes, cols.size(), skipped_small, str(col_classes)])
	var inside := 0
	var near_v := 1e9
	var near_l := ""
	for wv in gverts:
		for col: Dictionary in cols:
			var mn2: Vector3 = col.mn
			var mx2: Vector3 = col.mx
			if wv.x >= mn2.x and wv.x <= mx2.x and wv.y >= mn2.y and wv.y <= mx2.y and wv.z >= mn2.z and wv.z <= mx2.z:
				inside += 1
			var dd := _point_aabb_dist(wv, mn2, mx2)
			if dd < near_v:
				near_v = dd
				near_l = "%s:%s" % [col.owner, col.kind]
	print("AUD371_GATE_COL inside=%d nearest=%.4f(%s)" % [inside, near_v, near_l])
	for key in ["FunPickup29", "FunPickup1", "FunPickup9", "FunPickup0", "FunPickup10", "FunPickup11"]:
		var nk := 1e9
		for col: Dictionary in cols:
			if String(col.path).contains(key) or String(col.owner).contains(key):
				for wv in gverts:
					nk = minf(nk, _point_aabb_dist(wv, col.mn, col.mx))
		print("AUD371_KEYCOL %s nearest=%.4f" % [key, nk])

	# ---- Hub pieces.
	var fun = island.get("fun_pass")
	var pickups: Array = []
	var pads: Array = []
	var pots: Array = []
	var puffs: Array = []
	if fun != null:
		for p in fun.pickups:
			var b = p.get("base") if p is Dictionary else null
			if b is Vector3:
				pickups.append(b)
			elif p is Dictionary and p.get("node") is Node3D:
				pickups.append((p.get("node") as Node3D).global_position)
			elif p is Node3D:
				pickups.append((p as Node3D).global_position)
		for p in fun.pads:
			var n = p.get("node") if p is Dictionary else p
			if n is Node3D:
				pads.append(n as Node3D)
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
		var fn: Node = world.find_child(fnm, true, false)
		if fn == null:
			fn = game.find_child(fnm, true, false)
		if fn is Node3D:
			finds.append((fn as Node3D).global_position)
	var portals: Array = []
	for portal in island.get("portals"):
		if portal is Node3D:
			portals.append(portal as Node3D)
	var lantern := game.find_child("ReturnLantern", true, false) as Node3D
	var bell := game.find_child("MarketBell", true, false) as Node3D
	var lant_pos: Vector3 = lantern.global_position if lantern != null else Vector3(-8.5, 0.0, 10.5)
	var bell_pos: Vector3 = bell.global_position if bell != null else Vector3(5.3, 2.4, 6.2)
	print("AUD371_HUB pickups=%d pads=%d pots=%d puffs=%d finds=%d portals=%d lantern=%s bell=%s" % [
		pickups.size(), pads.size(), pots.size(), puffs.size(), finds.size(), portals.size(), _v(lant_pos, 3), _v(bell_pos, 3),
	])
	var pk_min := 1e9
	var pk_min45 := 1e9
	var pk_low := 1e9
	var pk_i := -1
	for i in pickups.size():
		var p: Vector3 = pickups[i]
		for h in [0.05, 0.25, 0.45, 0.70]:
			for wv in gverts:
				var dd2: float = wv.distance_to(p + Vector3(0, h, 0))
				if dd2 < pk_min:
					pk_min = dd2
					pk_i = i
				if absf(h - 0.45) < 0.001 and dd2 < pk_min45:
					pk_min45 = dd2
		for wv in gverts:
			if wv.y < gate.global_position.y + 3.0:
				pk_low = minf(pk_low, Vector2(wv.x, wv.z).distance_to(Vector2(p.x, p.z)))
	print("AUD371_GATE_PICKUP min3d_any=%.3f min3d_h0p45=%.3f(pickup%d base=%s) low_horizontal=%.3f" % [pk_min, pk_min45, pk_i, _v(pickups[pk_i], 3) if pk_i >= 0 else "?", pk_low])
	var pad_clear := 1e9
	var pad_centre := 1e9
	var pad_idx := -1
	var pad_r_max := 0.0
	var pad_rows: Array[String] = []
	for i in pads.size():
		var pn: Node3D = pads[i]
		var p3 := pn.global_position
		var vrad := 0.0
		for ch in pn.find_children("*", "MeshInstance3D", true, false):
			for v in _mesh_verts(ch as MeshInstance3D):
				vrad = maxf(vrad, Vector2(v.x - p3.x, v.z - p3.z).length())
		for v in _mesh_verts(pn as MeshInstance3D):
			vrad = maxf(vrad, Vector2(v.x - p3.x, v.z - p3.z).length())
		pad_r_max = maxf(pad_r_max, vrad)
		var cmin := 1e9
		for wv in gverts:
			if wv.y - gate.global_position.y < 3.0:
				cmin = minf(cmin, Vector2(wv.x, wv.z).distance_to(Vector2(p3.x, p3.z)))
		if cmin - PAD_RADIUS < pad_clear:
			pad_clear = cmin - PAD_RADIUS
			pad_centre = cmin
			pad_idx = i
		pad_rows.append("%s@(%.3f,%.3f) centre_min=%.3f clear_disc=%.3f radius0p66=%.3f mesh_radius=%.3f bed_gap=%.3f" % [
			String(pn.name), p3.x, p3.z, cmin, cmin - PAD_RADIUS, PAD_RADIUS, vrad, cmin - PAD_RADIUS - PAD_BED,
		])
	print("AUD371_PADS " + " | ".join(pad_rows))
	var find_min := 1e9
	var find_xy := Vector3.ZERO
	for f in finds:
		for wv in gverts:
			var df := Vector2(wv.x, wv.z).distance_to(Vector2(f.x, f.z))
			if df < find_min:
				find_min = df
				find_xy = f
	var circ_min := 1e9
	var lant_min := 1e9
	var bell_min := 1e9
	for wv in gverts:
		circ_min = minf(circ_min, Vector2(wv.x, wv.z).distance_to(STONE_CIRCLE))
		lant_min = minf(lant_min, Vector2(wv.x, wv.z).distance_to(Vector2(lant_pos.x, lant_pos.z)))
		bell_min = minf(bell_min, Vector2(wv.x, wv.z).distance_to(Vector2(bell_pos.x, bell_pos.z)))
	print("AUD371_GATE_CLEAR find=%.3f at=%s stone_circle_centre=%.3f dark_lantern=%.3f bell=%.3f" % [find_min, _v(find_xy, 2), circ_min, lant_min, bell_min])

	# ---- Daisies.
	var dverts: PackedVector3Array = PackedVector3Array()
	var dcols: PackedColorArray = PackedColorArray()
	var dmaxr := 0.0
	var dtop := -1e9
	var dbot := 1e9
	var dtris := 0
	if daisies != null and daisies.multimesh != null and daisies.multimesh.mesh != null:
		var mm2 := daisies.multimesh
		var arr2 := mm2.mesh.surface_get_arrays(0)
		dverts = arr2[Mesh.ARRAY_VERTEX]
		var didx: PackedInt32Array = arr2[Mesh.ARRAY_INDEX]
		dtris = didx.size() / 3
		var c2 = arr2[Mesh.ARRAY_COLOR]
		if c2 != null:
			dcols = c2
		for v in dverts:
			dmaxr = maxf(dmaxr, Vector2(v.x, v.z).length())
			dtop = maxf(dtop, v.y)
			dbot = minf(dbot, v.y)
		var rng := RandomNumberGenerator.new()
		rng.seed = 0x3701
		var rng_b := RandomNumberGenerator.new()
		rng_b.seed = 0x3701
		var seed_ok := 0
		var seed_ok_b := 0
		var spot_ok := 0
		var max_berr := 0.0
		var max_berr_b := 0.0
		var max_oerr := 0.0
		var rows: Array[String] = []
		var path_min := 1e9
		var path_min_i := -1
		var path_bad := 0
		var pad_bed_min := 1e9
		var pick_min := 1e9
		var find_min2 := 1e9
		var col_min := 1e9
		var col_min_i := -1
		var col_hits := 0
		var hub_min := 1e9
		var hub_label := ""
		var ground_err := 0.0
		for i in mm2.instance_count:
			var xf2 := mm2.get_instance_transform(i)
			var sc := xf2.basis.get_scale().x
			var sy_b := sc * rng_b.randf_range(0.94, 1.06)
			var yaw_b := rng_b.randf() * TAU
			var want_basis_b := Basis(Vector3.UP, yaw_b).scaled(Vector3(sc, sy_b, sc))
			var berr_b := (xf2.basis.x - want_basis_b.x).length() + (xf2.basis.y - want_basis_b.y).length() + (xf2.basis.z - want_basis_b.z).length()
			max_berr_b = maxf(max_berr_b, berr_b)
			if berr_b < 0.0001:
				seed_ok_b += 1
			var yaw := rng.randf() * TAU
			var sy := sc * rng.randf_range(0.94, 1.06)
			var want_basis := Basis(Vector3.UP, yaw).scaled(Vector3(sc, sy, sc))
			var px := xf2.origin.x
			var pz := xf2.origin.z
			var gy: float = float(world.height_at(px, pz)) - 0.02
			var want := Transform3D(want_basis, Vector3(px, gy, pz))
			var berr := (xf2.basis.x - want.basis.x).length() + (xf2.basis.y - want.basis.y).length() + (xf2.basis.z - want.basis.z).length()
			var oerr := absf(xf2.origin.y - gy)
			max_berr = maxf(max_berr, berr)
			max_oerr = maxf(max_oerr, oerr)
			if berr < 0.0001 and oerr < 0.0001:
				seed_ok += 1
			if i < SPOTS.size():
				var sp: Array = SPOTS[i]
				if Vector2(px - float(sp[0]), pz - float(sp[1])).length() < 0.005 and absf(sc - float(sp[2])) < 0.005:
					spot_ok += 1
			var foot := dmaxr * sc
			var pr := _path_dist(px, pz)
			var edge: float = float(pr[0]) - foot
			if edge < path_min:
				path_min = edge
				path_min_i = i
			if edge < 1.25:
				path_bad += 1
			for pn2 in pads:
				var ppos: Vector3 = (pn2 as Node3D).global_position
				pad_bed_min = minf(pad_bed_min, Vector2(px, pz).distance_to(Vector2(ppos.x, ppos.z)) - foot - PAD_BED)
			for p2 in pickups:
				pick_min = minf(pick_min, Vector2(px, pz).distance_to(Vector2(p2.x, p2.z)) - foot - PICKUP_R)
			for f2 in finds:
				find_min2 = minf(find_min2, Vector2(px, pz).distance_to(Vector2(f2.x, f2.z)) - foot)
			for col2: Dictionary in cols:
				var qx := clampf(px, col2.mn.x, col2.mx.x)
				var qz := clampf(pz, col2.mn.z, col2.mx.z)
				var dc := Vector2(px, pz).distance_to(Vector2(qx, qz)) - foot
				if dc < col_min:
					col_min = dc
					col_min_i = i
				if dc < 0.0 and gy < col2.mx.y and gy + dtop * sc > col2.mn.y:
					col_hits += 1
			var hub_c := [
				[Vector2(px, pz).distance_to(Vector2(lant_pos.x, lant_pos.z)) - foot, "dark_lantern"],
				[Vector2(px, pz).distance_to(STONE_CIRCLE) - STONE_RADIUS - foot, "stone_circle"],
				[Vector2(px, pz).distance_to(Vector2(0.0, 30.0)) - foot, "spawn"],
				[Vector2(px, pz).distance_to(Vector2(bell_pos.x, bell_pos.z)) - 1.0 - foot, "bell"],
				[_path_dist(px, pz)[0] - foot, "path"],
			]
			for p3 in pots:
				hub_c.append([Vector2(px, pz).distance_to(Vector2(p3.x, p3.z)) - foot - 0.35, "pot"])
			for p4 in puffs:
				hub_c.append([Vector2(px, pz).distance_to(Vector2(p4.x, p4.z)) - foot - 0.35, "puff"])
			for po in portals:
				hub_c.append([Vector2(px, pz).distance_to(Vector2((po as Node3D).global_position.x, (po as Node3D).global_position.z)) - foot, "portal"])
			for hc: Array in hub_c:
				if float(hc[0]) < hub_min:
					hub_min = float(hc[0])
					hub_label = str(hc[1])
			ground_err = maxf(ground_err, absf(xf2.origin.y - gy))
			rows.append("%d:(%.1f,%.1f)x%.2f foot=%.3f path_edge=%.2f" % [i, px, pz, sc, foot, edge])
		print("AUD371_DAISY instances=%d surface=%d verts=%d tris=%d colours=%d y=%.3f..%.3f height=%.3f max_radius=%.4f use_colors=%s cast_shadow=%d material_shared=%s" % [
			mm2.instance_count, mm2.mesh.get_surface_count(), dverts.size(), dtris, dcols.size(), dbot, dtop, dtop - dbot, dmaxr,
			str(mm2.use_colors), daisies.cast_shadow, str(gate_mi != null and daisies.material_override == gate_mi.material_override),
		])
		print("AUD371_DAISY_SEED seed=0x3701 yaw_first_matched=%d/%d(err=%.5f) yscale_first_matched=%d/%d(err=%.5f) spot_list_matched=%d/%d max_origin_err=%.5f ground_err=%.4f" % [
			seed_ok, mm2.instance_count, max_berr, seed_ok_b, mm2.instance_count, max_berr_b, spot_ok, SPOTS.size(), max_oerr, ground_err,
		])
		print("AUD371_DAISY_CLEAR path_min=%.3f(i%d) path_under1p25=%d pad_bed_min=%.3f pickup_min=%.3f find_min=%.3f collider_min=%.3f(i%d) collider_hits=%d hub_min=%.3f(%s)" % [
			path_min, path_min_i, path_bad, pad_bed_min, pick_min, find_min2, col_min, col_min_i, col_hits, hub_min, hub_label,
		])
		print("AUD371_DAISY_SPOTS " + " ".join(rows))

	# ---- Arrival camera, frame, honest occlusion targets.
	explorer.third_person = true
	var spawn_g: float = float(island._ground_at(0.0, 30.0))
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
	print("AUD371_CAM pos=%s view=%s look=%s" % [_v(cam.global_position, 3), str(view), _v(look_far, 3)])
	var in_frustum := 0
	var sx0 := 1e9
	var sx1 := -1e9
	var sy0 := 1e9
	var sy1 := -1e9
	for wv in gverts:
		if cam.is_position_in_frustum(wv):
			in_frustum += 1
		var sp := cam.unproject_position(wv)
		sx0 = minf(sx0, sp.x)
		sx1 = maxf(sx1, sp.x)
		sy0 = minf(sy0, sp.y)
		sy1 = maxf(sy1, sp.y)
	print("AUD371_FRAME in_frustum=%d/%d screen=[%.1f..%.1f]x[%.1f..%.1f] cover_w=%.3f cover_h=%.3f" % [
		in_frustum, gverts.size(), sx0, sx1, sy0, sy1, (sx1 - sx0) / float(WIDTH), (sy1 - sy0) / float(HEIGHT),
	])
	var co := cam.global_position
	var blocked_list: Array[String] = []
	var targets: Array = []
	# Identical 66-point target set the 370 check claims.
	targets.append(["claim:dark_lantern", Vector3(lant_pos.x, lant_pos.y + 0.8, lant_pos.z)])
	targets.append(["claim:stone_circle_centre", Vector3(STONE_CIRCLE.x, float(island._ground_at(STONE_CIRCLE.x, STONE_CIRCLE.y)) + 1.4, STONE_CIRCLE.y)])
	targets.append(["claim:market_bell", bell_pos + Vector3(0, 0.1, 0)])
	targets.append(["claim:market_found_drop", Vector3(12.34, float(island._ground_at(12.34, 14.22)) + 0.6, 14.22)])
	targets.append(["claim:meadow_found_stone", Vector3(16.0, float(island._ground_at(16.0, -16.0)) + 0.4, -16.0)])
	for po in portals:
		targets.append(["claim:portal", (po as Node3D).global_position + Vector3(0, 2.2, 0)])
	for pn3 in pads:
		targets.append(["claim:pad", (pn3 as Node3D).global_position + Vector3(0, 0.5, 0)])
	for p5 in pickups:
		targets.append(["claim:pickup", p5 + Vector3(0, 0.45, 0)])
	targets.append(["claim:way_forward_z14", Vector3(1.8, float(island._ground_at(1.8, 14.0)) + 0.15, 14.0)])
	targets.append(["claim:way_forward_z11", Vector3(1.1, float(island._ground_at(1.1, 11.0)) + 0.15, 11.0)])
	targets.append(["claim:star_tree_trunk", Vector3(0.0, float(island._ground_at(0.0, 5.5)) + 2.0, 5.5)])
	targets.append(["claim:star_tree_crown_left", Vector3(-4.5, 9.5, 4.0)])
	targets.append(["claim:star_tree_crown_right", Vector3(4.5, 9.5, 4.0)])
	for zp in [[0.0, 31.0], [0.2, 28.0], [-2.2, 25.0], [-3.2, 22.0], [-2.4, 19.0], [0.8, 17.0], [1.8, 14.0]]:
		targets.append(["claim:path", Vector3(float(zp[0]), float(island._ground_at(float(zp[0]), float(zp[1]))) + 0.15, float(zp[1]))])
	var claim_blocked := 0
	var claim_by_cat := {}
	var claim_cat_total := {}
	for t: Array in targets:
		var cat := str(t[0]).trim_prefix("claim:")
		claim_cat_total[cat] = int(claim_cat_total.get(cat, 0)) + 1
		if _blocked(co, t[1], gtris) > 0:
			claim_blocked += 1
			claim_by_cat[cat] = int(claim_by_cat.get(cat, 0)) + 1
			blocked_list.append(str(t[0]))
	print("AUD371_OCC_CLAIM targets=%d blocked=%d by_cat=%s total_by_cat=%s list=%s" % [targets.size(), claim_blocked, str(claim_by_cat), str(claim_cat_total), str(blocked_list)])

	# Broader honest targets: multiple points on key objects and extra path points.
	var broad: Array = []
	# pickups: bottom, centre, top
	for p6 in pickups:
		for h2 in [0.10, 0.45, 0.80]:
			broad.append(["pickup", p6 + Vector3(0, h2, 0)])
	# pads: centre and 8 rim points
	for pn4 in pads:
		var ppos2: Vector3 = (pn4 as Node3D).global_position
		broad.append(["pad_rim", ppos2 + Vector3(0, 0.15, 0)])
		broad.append(["pad_rim", ppos2 + Vector3(0, 0.5, 0)])
		for k in 8:
			var ang := TAU * float(k) / 8.0
			broad.append(["pad_rim", ppos2 + Vector3(cos(ang) * 0.66, 0.15, sin(ang) * 0.66)])
	# portals: base, centre, top, sides
	for po2 in portals:
		var pp: Vector3 = (po2 as Node3D).global_position
		for off in [Vector3(0, 0.2, 0), Vector3(0, 1.4, 0), Vector3(0, 2.6, 0), Vector3(1.0, 1.4, 0), Vector3(-1.0, 1.4, 0), Vector3(0, 1.4, 1.0), Vector3(0, 1.4, -1.0)]:
			broad.append(["portal_shape", pp + off])
	# finds actual nodes
	for f in finds:
		for off2 in [Vector3(0, 0.1, 0), Vector3(0, 0.6, 0), Vector3(0.5, 0.3, 0), Vector3(-0.5, 0.3, 0)]:
			broad.append(["find_shape", f + off2])
	# lantern and bell
	for off3 in [Vector3(0, 0.0, 0), Vector3(0, 0.8, 0), Vector3(0, 1.5, 0), Vector3(0.5, 0.8, 0), Vector3(-0.5, 0.8, 0)]:
		broad.append(["lantern_shape", lant_pos + off3])
	for off4 in [Vector3(0, -0.5, 0), Vector3(0, 0.1, 0), Vector3(0.4, 0.1, 0), Vector3(-0.4, 0.1, 0), Vector3(0, 0.5, 0)]:
		broad.append(["bell_shape", bell_pos + off4])
	# stone circle ring at 3.8 m, 9 rocks, two heights
	for k in 9:
		var ang2 := TAU * float(k) / 9.0
		var rx := STONE_CIRCLE.x + cos(ang2) * 3.8
		var rz := STONE_CIRCLE.y + sin(ang2) * 3.8
		for hh in [0.6, 1.4]:
			broad.append(["stone_ring", Vector3(rx, float(island._ground_at(rx, rz)) + hh, rz)])
	# Star Tree trunk and canopy samples
	var tg := float(island._ground_at(0.0, 5.5))
	for yoff in [0.5, 1.5, 2.5, 3.5, 4.5]:
		broad.append(["tree_trunk", Vector3(0.0, tg + yoff, 5.5)])
	for sx in [-5.0, -3.0, -1.5, 0.0, 1.5, 3.0, 5.0]:
		for sy in [7.0, 8.5, 10.0]:
			broad.append(["tree_crown", Vector3(sx, sy, 4.0)])
	# Main path + continuation way forward
	var way_pts := [[0.0, 32.0], [1.2, 31.0], [0.2, 28.0], [-2.2, 25.0], [-3.2, 22.0], [-2.4, 19.0], [0.8, 17.0], [1.8, 14.0], [1.733, 14.2], [1.3, 12.5], [1.1, 11.0], [0.5, 9.0], [0.0, 8.0], [0.0, 5.5]]
	for wp in way_pts:
		var wx: float = float(wp[0])
		var wz: float = float(wp[1])
		broad.append(["way_forward", Vector3(wx, float(island._ground_at(wx, wz)) + 0.15, wz)])
	# Market groups: sample mesh AABBs under MarketRead346 / MarketFocal334 and the four stalls.
	var market_roots: Array = []
	for nm2 in ["MarketRead346", "MarketFocal334"]:
		var mr := world.find_child(nm2, true, false)
		if mr != null:
			market_roots.append(mr)
	for i in 4:
		var vs := world.find_child("VillageStall%d" % i, true, false)
		if vs != null:
			market_roots.append(vs)
	for mr2 in market_roots:
		var mn3 := Vector3(1e9, 1e9, 1e9)
		var mx3 := Vector3(-1e9, -1e9, -1e9)
		var meshes2: Array = []
		if mr2 is MeshInstance3D:
			meshes2.append(mr2)
		meshes2.append_array((mr2 as Node3D).find_children("*", "MeshInstance3D", true, false))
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
						var pt := Vector3(lerpf(mn3.x, mx3.x, float(ix) / 4.0), lerpf(mn3.y, mx3.y, float(iy) / 2.0), lerpf(mn3.z, mx3.z, float(iz) / 2.0))
						broad.append(["market_" + String((mr2 as Node).name), pt])
	var broad_by_cat := {}
	var broad_tot := {}
	for t2: Array in broad:
		var c3 := str(t2[0])
		broad_tot[c3] = int(broad_tot.get(c3, 0)) + 1
		if _blocked(co, t2[1], gtris) > 0:
			broad_by_cat[c3] = int(broad_by_cat.get(c3, 0)) + 1
	print("AUD371_OCC_BROAD targets=%d blocked_by_cat=%s totals=%s" % [broad.size(), str(broad_by_cat), str(broad_tot)])

	# ---- Real W walk from arrival.
	explorer.global_position = Vector3(0.0, spawn_g + 0.12, 30.0)
	explorer.velocity = Vector3.ZERO
	_aim_at(look_far)
	await _seconds(0.4)
	_ensure_playing()
	_key(KEY_W, true)
	var start_pos := explorer.global_position
	var passed_gate := false
	var min_pillar_h := 1e9
	var min_pillar_at := Vector3.ZERO
	var collider_frames := 0
	var col3d_frames := 0
	var solid_frames := 0
	var near_solid_min := 1e9
	var near_solid_owner := ""
	var col_overlap_names := {}
	var solid_overlap_names := {}
	var max_path_d := 0.0
	var max_path_z := 0.0
	var max_path_x := 0.0
	var path_over_1 := 0
	var path_over_1p5 := 0
	var path_over_2 := 0
	var samples := 0
	var z_samples := {}
	var prev_z := start_pos.z
	var min_y := start_pos.y
	for i in 900:
		await physics_frame
		var pos := explorer.global_position
		samples += 1
		min_y = minf(min_y, pos.y)
		var pd := _path_dist(pos.x, pos.z)
		var pdist: float = float(pd[0])
		if pdist > max_path_d:
			max_path_d = pdist
			max_path_z = pos.z
			max_path_x = pos.x
		if pdist > 1.0:
			path_over_1 += 1
		if pdist > 1.5:
			path_over_1p5 += 1
		if pdist > 2.0:
			path_over_2 += 1
		if pos.z < 14.2 and not passed_gate:
			passed_gate = true
		for wv2 in gverts:
			var ly2: float = wv2.y - gate.global_position.y
			if ly2 > -0.1 and ly2 < 5.9 and wv2.y > pos.y - 0.05 and wv2.y < pos.y + 1.55:
				var hd := Vector2(wv2.x - pos.x, wv2.z - pos.z).length()
				if hd < min_pillar_h:
					min_pillar_h = hd
					min_pillar_at = pos
		for col3: Dictionary in cols:
			if pos.x >= col3.mn.x and pos.x <= col3.mx.x and pos.z >= col3.mn.z and pos.z <= col3.mx.z:
				collider_frames += 1
				if pos.y + 1.5 > col3.mn.y and pos.y < col3.mx.y:
					col3d_frames += 1
					col_overlap_names[str(col3.owner)] = int(col_overlap_names.get(str(col3.owner), 0)) + 1
			var cy0 := clampf(pos.y + 0.33, col3.mn.y, col3.mx.y)
			var cy1 := clampf(pos.y + 1.17, col3.mn.y, col3.mx.y)
			var q1 := Vector3(clampf(pos.x, col3.mn.x, col3.mx.x), cy0, clampf(pos.z, col3.mn.z, col3.mx.z))
			var q2 := Vector3(clampf(pos.x, col3.mn.x, col3.mx.x), cy1, clampf(pos.z, col3.mn.z, col3.mx.z))
			var dseg := minf(Vector3(pos.x, pos.y + 0.33, pos.z).distance_to(q1), Vector3(pos.x, pos.y + 1.17, pos.z).distance_to(q2))
			var is_solid: bool = (int(col3.layer) & 1) != 0 and String(col3.parent) != "Explorer"
			if is_solid:
				if dseg < near_solid_min:
					near_solid_min = dseg
					near_solid_owner = str(col3.owner)
				if dseg < 0.001:
					solid_frames += 1
					solid_overlap_names[str(col3.owner)] = int(solid_overlap_names.get(str(col3.owner), 0)) + 1
		for zmark in [25.0, 22.0, 19.0, 17.0, 14.2, 13.4]:
			if prev_z >= float(zmark) and pos.z < float(zmark) and not z_samples.has(float(zmark)):
				z_samples[float(zmark)] = [pos.x, pos.y, pos.z, pdist]
		prev_z = pos.z
		if pos.z < 11.2:
			break
	_key(KEY_W, false)
	var end_pos := explorer.global_position
	var end_height: float = float(world.height_at(end_pos.x, end_pos.z))
	var end_ground: float = float(island._ground_at(end_pos.x, end_pos.z))
	var ray := PhysicsRayQueryParameters3D.create(Vector3(end_pos.x, 60, end_pos.z), Vector3(end_pos.x, -60, end_pos.z), 1)
	var rhit := explorer.get_world_3d().direct_space_state.intersect_ray(ray)
	var ray2 := PhysicsRayQueryParameters3D.create(Vector3(end_pos.x, 60, end_pos.z), Vector3(end_pos.x, -60, end_pos.z), 1)
	ray2.exclude = [explorer.get_rid()]
	var rhit2 := explorer.get_world_3d().direct_space_state.intersect_ray(ray2)
	var rhit2_name := "none"
	var rhit2_y := -1e9
	if not rhit2.is_empty():
		rhit2_y = rhit2.position.y
		rhit2_name = String(rhit2.collider.name)
	var rname := "none"
	if not rhit.is_empty():
		var rc: Node = rhit.collider
		rname = String(rc.name)
		if rc.get_parent() != null:
			rname = "%s/%s" % [String(rc.get_parent().name), rname]
	var zs: Array[String] = []
	for zk in [25.0, 22.0, 19.0, 17.0, 14.2, 13.4]:
		if z_samples.has(zk):
			var zr: Array = z_samples[zk]
			zs.append("z%.1f:(x=%.2f,off=%.2f)" % [zk, float(zr[0]), float(zr[3])])
	print("AUD371_WALK start=%s end=%s passed_gate=%s min_pillar_horizontal=%.3f(at %s) child_radius=0.33 pillar_touch=%s all_scan_xz_frames=%d all_scan_3d_frames=%d solid_frames=%d near_solid_min=%.3f(%s) max_path_off=%.3f(at x=%.2f z=%.2f) frames_path_off_gt1=%d gt1p5=%d gt2=%d samples=%d" % [
		_v(start_pos, 2), _v(end_pos, 2), str(passed_gate), min_pillar_h, _v(min_pillar_at, 2), str(min_pillar_h <= 0.33), collider_frames, col3d_frames, solid_frames, near_solid_min, near_solid_owner,
		max_path_d, max_path_x, max_path_z, path_over_1, path_over_1p5, path_over_2, samples,
	])
	print("AUD371_WALK_COL3D all=" + str(col_overlap_names) + " solid=" + str(solid_overlap_names))
	print("AUD371_WALK_Z " + " ".join(zs))
	print("AUD371_WALK_GROUND end_height_at=%.4f end_ground_at=%.4f end_y=%.4f gap_ground_at=%.4f ray_hit=%s ray_y=%.3f ray_excluding_explorer=(%s,%.3f) terrain_gap=%.4f" % [
		end_height, end_ground, end_pos.y, end_pos.y - end_ground, rname, float(rhit.get("position", Vector3.ZERO).y) if not rhit.is_empty() else 0.0,
		rhit2_name, rhit2_y, end_pos.y - rhit2_y if rhit2_y > -1e8 else -1.0,
	])
	# Clearance of sampled points along the real PATHS main line to low gate solids.
	var main_line: Array = MeadowWorld.PATHS[0]
	var path_min_gate := 1e9
	var path_min_seg := ""
	for i in range(main_line.size() - 1):
		var a: Vector2 = main_line[i]
		var b: Vector2 = main_line[i + 1]
		for s in 41:
			var pt2 := a.lerp(b, float(s) / 40.0)
			var p3d := Vector3(pt2.x, 0.0, pt2.y)
			for wv3 in gverts:
				var ly3: float = wv3.y - gate.global_position.y
				if ly3 < 0.0 or ly3 > 1.8:
					continue
				var dpl := Vector2(wv3.x - pt2.x, wv3.z - pt2.y).length()
				if dpl < path_min_gate:
					path_min_gate = dpl
					path_min_seg = "line0[%d]" % i
	print("AUD371_PATH_CLEAR main_line_low_solid_min=%.3f(%s) body_radius=0.33 margin=%.3f" % [path_min_gate, path_min_seg, path_min_gate - 0.33])

	print("AUD371_FRAME_DONE checks=%d errors=%d" % [checks, errors])
	_complete()
