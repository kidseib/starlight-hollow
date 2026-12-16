extends "res://tools/qa/qa_base.gd"

## Piece 367 audit: own independent measurements of the 366 Falls art.
##  - cascade and plume node facts (class, meshes, surfaces, tris, colours,
##    material, shadows, scripts, colliders, ZapTargets, lights);
##  - cascade runtime bounds, placement, foot and terrain contact per bottom
##    vertex; ACTUAL top vertices unprojected in the arrival chase camera next
##    to the nominal points the 366 check probe uses;
##  - corridor and clearance: real trail ribbon mesh, pads and their 1.6 m
##    beds, shelf, wind ring, perch, wheel, lip, lanterns, find, puff log,
##    definitions, spawn; wheel occlusion from the arrival camera;
##  - 16 plumes: real instances, own seed 0x3661 reproduction, nearest beats
##    and actual trail ribbon, unfiltered sphere probes, ground contact;
##  - dress, kerb absence, triangle ledger, collider count, walk tests.
## Read-only; calls _complete() on its last line.

const SPOTS := [
	[-12.8, 19.4, 1.00], [12.4, 10.2, 0.95], [-11.8, 8.6, 0.95], [11.6, 6.4, 0.90],
	[-15.6, 21.6, 0.95], [18.8, 12.8, 1.00], [5.8, 17.4, 0.90], [-6.8, 22.4, 0.95],
	[10.4, 31.6, 0.90], [-8.2, 31.2, 0.95], [-16.2, 29.4, 0.95], [14.8, 33.0, 0.90],
	[-13.2, 2.6, 1.00], [5.2, -17.8, 0.90], [-13.8, -15.6, 0.95], [27.6, 8.2, 0.95],
]
const EXTRA_BEATS := [
	["pad-shelf-south", 7.0, 24.0], ["pad-shelf-north", 7.0, 20.2], ["pad-trail", 9.2, 28.4],
	["shelf", 4.2, 24.0], ["wind-foot", 11.0, 24.0], ["perch", 14.0, 24.0],
	["wheel", 0.0, 14.0], ["lantern-at", 6.0, 27.0], ["spawn", 0.0, 32.0],
	["wind-shell-find", 24.0, 36.2], ["puff-log", -27.0, 3.0],
]
const CASCADE_TOP := 11.625
const CASCADE_WIDTH := 22.644
const CASCADE_CENTRE_Z := 11.6
const SCALE := 0.92
const TRAILS := [
	[0.0, 32.0, 0.0, 14.0],
	[0.0, 14.0, -17.0, 17.0], [0.0, 14.0, 16.0, 15.0], [0.0, 14.0, -2.0, -8.0],
	[0.0, 14.0, 22.0, -20.0], [0.0, 14.0, -22.0, -22.0],
	[0.0, 32.0, 0.0, 46.0],
]


func _r(v: float, d: int = 3) -> String:
	return ("%." + str(d) + "f") % v


func _v(v: Vector3, d: int = 3) -> String:
	return "%s,%s,%s" % [_r(v.x, d), _r(v.y, d), _r(v.z, d)]


func _tri_count(mesh: Mesh) -> int:
	if mesh == null:
		return 0
	var total := 0
	for s in mesh.get_surface_count():
		var arr := mesh.surface_get_arrays(s)
		var idx = arr[Mesh.ARRAY_INDEX]
		if idx != null and idx.size() > 0:
			total += int(idx.size()) / 3
		else:
			var verts = arr[Mesh.ARRAY_VERTEX]
			if verts != null:
				total += int(verts.size()) / 3
	return total


func _sub_script_count(node: Node) -> int:
	var n := 0
	for c in node.find_children("*", "", true, false):
		if c.get_script() != null:
			n += 1
	return n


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


func _closest_on_tri(p: Vector3, a: Vector3, b: Vector3, c: Vector3) -> Vector3:
	var ab := b - a
	var ac := c - a
	var ap := p - a
	var d1 := ab.dot(ap)
	var d2 := ac.dot(ap)
	if d1 <= 0.0 and d2 <= 0.0:
		return a
	var bp := p - b
	var d3 := ab.dot(bp)
	var d4 := ac.dot(bp)
	if d3 >= 0.0 and d4 <= d3:
		return b
	var vc := d1 * d4 - d3 * d2
	if vc <= 0.0 and d1 >= 0.0 and d3 <= 0.0:
		var vv := d1 / (d1 - d3)
		return a + ab * vv
	var cp := p - c
	var d5 := ab.dot(cp)
	var d6 := ac.dot(cp)
	if d6 >= 0.0 and d5 <= d6:
		return c
	var vb := d5 * d2 - d1 * d6
	if vb <= 0.0 and d2 >= 0.0 and d6 <= 0.0:
		var ww := d2 / (d2 - d6)
		return a + ac * ww
	var va := d3 * d6 - d5 * d4
	if va <= 0.0 and (d4 - d3) >= 0.0 and (d5 - d6) >= 0.0:
		var uu := (d4 - d3) / ((d4 - d3) + (d5 - d6))
		return b + (c - b) * uu
	var denom := 1.0 / (va + vb + vc)
	var vv2 := vb * denom
	var ww2 := vc * denom
	return a + ab * vv2 + ac * ww2


func _tri_mesh_tris(node: MeshInstance3D) -> Array:
	# Returns world-space triangles [a,b,c] of surface 0.
	var out: Array = []
	if node == null or node.mesh == null or node.mesh.get_surface_count() == 0:
		return out
	var arr := node.mesh.surface_get_arrays(0)
	var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var idx = arr[Mesh.ARRAY_INDEX]
	var xf := node.global_transform
	if idx != null and idx.size() > 0:
		for i in range(0, idx.size(), 3):
			out.append([xf * verts[int(idx[i])], xf * verts[int(idx[i + 1])], xf * verts[int(idx[i + 2])]])
	else:
		for i in range(0, verts.size(), 3):
			out.append([xf * verts[i], xf * verts[i + 1], xf * verts[i + 2]])
	return out


func _min_dist_trail(p: Vector3, tris: Array) -> float:
	var best := 1.0e9
	for t in tris:
		# Cheap reject by triangle-centre distance.
		var q: Vector3 = _closest_on_tri(p, t[0], t[1], t[2])
		var d := Vector2(p.x - q.x, p.z - q.z).length()
		if d < best:
			best = d
	return best


func _ray_tri(orig: Vector3, dir: Vector3, a: Vector3, b: Vector3, c: Vector3) -> float:
	var e1 := b - a
	var e2 := c - a
	var pvec := dir.cross(e2)
	var det := e1.dot(pvec)
	if absf(det) < 0.0000001:
		return -1.0
	var inv := 1.0 / det
	var tvec := orig - a
	var u := tvec.dot(pvec) * inv
	if u < 0.0 or u > 1.0:
		return -1.0
	var qvec := tvec.cross(e1)
	var v := dir.dot(qvec) * inv
	if v < 0.0 or u + v > 1.0:
		return -1.0
	return e2.dot(qvec) * inv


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
	var def: Dictionary = island.definition

	# ---- New nodes: classes, tris, scripts, shadows, materials, colliders.
	var added := 0
	for nm: String in ["FallsTwinCascade", "FallsSprayPlumes"]:
		var node: Node = island.find_child(nm, true, false)
		if node == null:
			print("AUD367_NEW name=%s missing=true" % nm)
			continue
		var mesh_nodes := 0
		var tris := 0
		var inst := 1
		var surf := 0
		var cols_ok := false
		var shadow := "n/a"
		var mat_ok := false
		if node is MultiMeshInstance3D and (node as MultiMeshInstance3D).multimesh != null:
			var mmi: MultiMeshInstance3D = node
			var mm: MultiMesh = mmi.multimesh
			mesh_nodes = 1
			inst = mm.instance_count
			if mm.mesh != null:
				surf = mm.mesh.get_surface_count()
				tris = _tri_count(mm.mesh) * inst
				cols_ok = mm.mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR] != null
			shadow = str(mmi.cast_shadow)
			mat_ok = mmi.material_override != null
			added += tris
		else:
			var meshes: Array = []
			if node is MeshInstance3D:
				meshes.append(node)
			meshes.append_array(node.find_children("*", "MeshInstance3D", true, false))
			var all_off := true
			var all_cols := true
			var all_mat := true
			for item in meshes:
				var mi := item as MeshInstance3D
				if mi.mesh == null:
					continue
				mesh_nodes += 1
				surf += mi.mesh.get_surface_count()
				tris += _tri_count(mi.mesh)
				if mi.mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR] == null:
					all_cols = false
				if mi.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
					all_off = false
				if mi.material_override == null:
					all_mat = false
			cols_ok = all_cols and mesh_nodes > 0
			mat_ok = all_mat and mesh_nodes > 0
			shadow = "all_off=%s" % str(all_off)
			added += tris
		print("AUD367_NEW name=%s class=%s parent=%s mesh_nodes=%d instances=%d surfaces=%d tris_total=%d vertex_colors=%s material=%s cast_shadow=%s scripts=%d colliders=%d zaps=%d lights=%d" % [
			nm, node.get_class(), String(node.get_parent().name), mesh_nodes, inst, surf, tris, str(cols_ok), str(mat_ok), shadow,
			(1 if node.get_script() != null else 0) + _sub_script_count(node),
			_count_colliders(node), node.find_children("*", "ZapTarget", true, false).size(),
			node.find_children("*", "Light3D", true, false).size(),
		])
	print("AUD367_LEDGER new_tris=%d" % added)

	# ---- Cascade placement, real bounds, terrain contact.
	var cascade := island.find_child("FallsTwinCascade", true, false) as Node3D
	var cascade_mi: MeshInstance3D = null
	if cascade != null:
		if cascade is MeshInstance3D:
			cascade_mi = cascade as MeshInstance3D
		else:
			var found := cascade.find_children("*", "MeshInstance3D", true, false)
			if found.size() > 0:
				cascade_mi = found[0] as MeshInstance3D
	var ground_origin := float(island._ground_at(0.0, CASCADE_CENTRE_Z))
	var terrain_origin := float(island._terrain_height(0.0, CASCADE_CENTRE_Z))
	var dress_origin := float(island._dress_ground(0.0, CASCADE_CENTRE_Z))
	var cascade_verts_world: Array[Vector3] = []
	var wmin := Vector3(1e9, 1e9, 1e9)
	var wmax := Vector3(-1e9, -1e9, -1e9)
	if cascade != null and cascade_mi != null and cascade_mi.mesh != null:
		var verts: PackedVector3Array = cascade_mi.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		var xf := cascade_mi.global_transform
		for v in verts:
			var w: Vector3 = xf * v
			cascade_verts_world.append(w)
			wmin = Vector3(minf(wmin.x, w.x), minf(wmin.y, w.y), minf(wmin.z, w.z))
			wmax = Vector3(maxf(wmax.x, w.x), maxf(wmax.y, w.y), maxf(wmax.z, w.z))
	if cascade != null:
		print("AUD367_CASCADE pos=%s rot=%s scale=%s origin_ground_ray=%.4f terrain=%.4f dress=%.4f foot=%.4f" % [
			_v(cascade.global_position, 4), _v(cascade.rotation, 4), _v(cascade.scale, 4),
			ground_origin, terrain_origin, dress_origin, cascade.global_position.y - ground_origin,
		])
		var bb := AABB(wmin, wmax - wmin)
		print("AUD367_CASCADE_BOUNDS real_verts=%d min=%s max=%s size=%s top_above_origin=%.4f" % [
			cascade_verts_world.size(), _v(wmin, 4), _v(wmax, 4), _v(bb.size, 4), wmax.y - cascade.global_position.y,
		])
		# Terrain contact on every vertex in the bottom 1.0 m.
		var gaps: Array[float] = []
		var gap_min := 1e9
		var gap_max := -1e9
		var floating := 0
		var buried := 0
		var no_terrain := 0
		for w in cascade_verts_world:
			if w.y - cascade.global_position.y > 1.0:
				continue
			var ty := float(island._terrain_height(w.x, w.z))
			if ty == INF:
				no_terrain += 1
				continue
			var g := w.y - ty
			gaps.append(g)
			gap_min = minf(gap_min, g)
			gap_max = maxf(gap_max, g)
			if g > 0.12:
				floating += 1
			if g < -0.12:
				buried += 1
		print("AUD367_CASCADE_CONTACT bottom_verts=%d no_terrain=%d min_gap=%.4f max_gap=%.4f above_0p12=%d below_minus0p12=%d" % [
			gaps.size(), no_terrain, gap_min, gap_max, floating, buried,
		])

	# ---- Corridor and trail clearance.
	if cascade_verts_world.size() > 0 and cascade != null:
		var oy := cascade.global_position.y
		var min_x_low := 1e9
		var min_x_mid := 1e9
		var min_x_7 := 1e9
		var low_count := 0
		var mid_count := 0
		var below7_26 := 0
		var below8_36 := 0
		var under_max_h := -1e9
		var under_count := 0
		var zmin := 1e9
		var zmax := -1e9
		for w in cascade_verts_world:
			var h := w.y - oy
			zmin = minf(zmin, w.z)
			zmax = maxf(zmax, w.z)
			if absf(w.x) < 1.5:
				under_count += 1
				under_max_h = maxf(under_max_h, h)
			if absf(w.x) < 2.6 and h < 7.0:
				below7_26 += 1
			if absf(w.x) < 3.6 and h < 8.0:
				below8_36 += 1
			if h < 1.8:
				min_x_low = minf(min_x_low, absf(w.x))
				low_count += 1
			if h < 7.0:
				min_x_7 = minf(min_x_7, absf(w.x))
			if h >= 0.3 and h < 7.0:
				min_x_mid = minf(min_x_mid, absf(w.x))
				if absf(w.x) < 3.0:
					mid_count += 1
		print("AUD367_CORRIDOR zrange=(%.3f,%.3f) |x|_lt_2p6_below7=%d |x|_lt_3p0_0p3to7=%d |x|_lt_3p6_below8=%d" % [
			zmin, zmax, below7_26, mid_count, below8_36,
		])
		print("AUD367_CORRIDOR_CLEAR min_abs_x_h_lt_1p8=%.4f min_abs_x_h_lt_7=%.4f min_abs_x_0p3to7=%.4f low_verts=%d |x|_lt_1p5_verts=%d max_h_under_bridge=%.3f" % [
			min_x_low, min_x_7, min_x_mid, low_count, under_count, under_max_h,
		])
		# Real trail ribbon triangles.
		var trails_node := island.find_child("Trails", true, false) as MeshInstance3D
		var trail_tris := _tri_mesh_tris(trails_node)
		var min_trail_low := 1e9
		var min_trail_low_w := Vector3.ZERO
		var min_trail_any := 1e9
		for w in cascade_verts_world:
			var d := _min_dist_trail(w, trail_tris)
			if d < min_trail_any:
				min_trail_any = d
			if w.y - oy < 3.0 and d < min_trail_low:
				min_trail_low = d
				min_trail_low_w = w
		print("AUD367_CASCADE_TRAIL trail_tris=%d min_dist_low_h_lt_3=%.3f at=%s min_dist_any=%.3f" % [
			trail_tris.size(), min_trail_low, _v(min_trail_low_w, 3), min_trail_any,
		])

	# ---- Beats, pads, lanterns, find, wheel clearance and wheel occlusion.
	if cascade_verts_world.size() > 0:
		var targets: Array = []
		for key in ["stations", "puzzles", "friends", "secrets", "portals"]:
			for spec: Dictionary in def.get(key, []):
				var at_v = spec.get("at", null)
				if at_v != null:
					var av: Vector3 = AdventureContent.vec(at_v)
					targets.append(["%s:%s" % [key.trim_suffix("s"), String(spec.get("id", "?"))], av.x, av.z])
		for item: Array in EXTRA_BEATS:
			targets.append(item)
		var rows: Array = []
		for t in targets:
			var tx: float = float(t[1])
			var tz: float = float(t[2])
			var dmin := 1e9
			var dmin_low := 1e9
			for w in cascade_verts_world:
				var d := Vector2(w.x - tx, w.z - tz).length()
				if d < dmin:
					dmin = d
				if w.y - cascade.global_position.y < 3.0 and d < dmin_low:
					dmin_low = d
			rows.append([dmin, dmin_low, String(t[0])])
		rows.sort_custom(func(a, b): return a[0] < b[0])
		for i in mini(8, rows.size()):
			print("AUD367_CASCADE_NEAR %d %s dist_xz=%.3f low_h_lt_3=%.3f" % [i + 1, rows[i][2], rows[i][0], rows[i][1]])
		# Pads, lanterns, wheel from live nodes.
		for pad in island.find_children("BouncePad_*", "", true, false):
			if pad is Node3D:
				var p: Node3D = pad
				var d2 := 1e9
				var inside := 0
				for w in cascade_verts_world:
					var dd := Vector2(w.x - p.global_position.x, w.z - p.global_position.z).length()
					if dd < d2:
						d2 = dd
					if dd < 1.6:
						inside += 1
				print("AUD367_PAD name=%s pos=(%.2f,%.2f) cascade_min_xz=%.3f verts_inside_1p6=%d" % [
					String(p.name), p.global_position.x, p.global_position.z, d2, inside,
				])
		var zl = island.get("zone_lantern")
		if zl is Node3D:
			var zpos: Vector3 = (zl as Node3D).global_position
			var zd := 1e9
			for w in cascade_verts_world:
				zd = minf(zd, Vector2(w.x - zpos.x, w.z - zpos.z).length())
			print("AUD367_LANTERN kind=zone_lantern pos=%s cascade_min_xz=%.3f" % [_v(zpos, 3), zd])
		var rl = island.get("return_lantern")
		if rl is Node3D:
			var rpos: Vector3 = (rl as Node3D).global_position
			var rd := 1e9
			for w in cascade_verts_world:
				rd = minf(rd, Vector2(w.x - rpos.x, w.z - rpos.z).length())
			print("AUD367_LANTERN kind=return_lantern pos=%s cascade_min_xz=%.3f" % [_v(rpos, 3), rd])
		# Lip / ridge / apron / endpoints.
		for nm: String in ["FallsEdge", "FallsRidge", "FallsRidgeFoot", "FallsStepsMesh"]:
			var gn: Node = island.find_child(nm, true, false)
			if gn is MultiMeshInstance3D and (gn as MultiMeshInstance3D).multimesh != null:
				var mm: MultiMesh = (gn as MultiMeshInstance3D).multimesh
				var dmin2 := 1e9
				for i in mm.instance_count:
					var xf := mm.get_instance_transform(i)
					for w in cascade_verts_world:
						dmin2 = minf(dmin2, Vector2(w.x - xf.origin.x, w.z - xf.origin.z).length())
				print("AUD367_NEAR_NODE name=%s instances=%d cascade_min_xz=%.3f" % [nm, mm.instance_count, dmin2])
		# Wheel vertices and occlusion from arrival camera.
		var lm: Node3D = island.landmark
		var wheel := lm.find_child("FallsWheel", true, false) as Node3D
		var wheel_verts: Array[Vector3] = []
		if wheel != null:
			for m in wheel.find_children("*", "MeshInstance3D", true, false):
				var mi := m as MeshInstance3D
				if mi.mesh != null and mi.mesh.get_surface_count() > 0:
					var va: PackedVector3Array = mi.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
					var xf2 := mi.global_transform
					for v in va:
						wheel_verts.append(xf2 * v)
		var min_wheel3d := 1e9
		var min_wheel_xz := 1e9
		for wv in wheel_verts:
			min_wheel_xz = minf(min_wheel_xz, Vector2(wv.x, wv.z).length() - 14.0 if false else Vector2(wv.x - 0.0, wv.z - 14.0).length())
			for w in cascade_verts_world:
				min_wheel3d = minf(min_wheel3d, w.distance_to(wv))
		print("AUD367_WHEEL landmark_pos=%s wheel_meshes=%d wheel_verts=%d cascade_min_3d=%.3f min_xz_to_wheel_centre=%.3f cascade_zmax=%.3f" % [
			_v(lm.global_position, 4), wheel.find_children("*", "MeshInstance3D", true, false).size() if wheel != null else 0,
			wheel_verts.size(), min_wheel3d, min_wheel_xz, wmax.z,
		])
		# Arrival chase camera.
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
		# Actual highest vertices overall and per side.
		var top_any := cascade_verts_world[0]
		var top_l := cascade_verts_world[0]
		var top_r := cascade_verts_world[0]
		var have_l := false
		var have_r := false
		for w in cascade_verts_world:
			if w.y > top_any.y:
				top_any = w
			if w.x < -3.0 and (not have_l or w.y > top_l.y):
				top_l = w
				have_l = true
			if w.x > 3.0 and (not have_r or w.y > top_r.y):
				top_r = w
				have_r = true
		var p_any := cam.unproject_position(top_any)
		var p_l := cam.unproject_position(top_l)
		var p_r := cam.unproject_position(top_r)
		var nominal_top := Vector3(0.0, cascade.global_position.y + CASCADE_TOP * SCALE, CASCADE_CENTRE_Z)
		var nominal_l := Vector3(-CASCADE_WIDTH * 0.5 * SCALE, nominal_top.y - 2.4, CASCADE_CENTRE_Z)
		var nominal_r := Vector3(CASCADE_WIDTH * 0.5 * SCALE, nominal_top.y - 2.4, CASCADE_CENTRE_Z)
		var n_top := cam.unproject_position(nominal_top)
		var n_l := cam.unproject_position(nominal_l)
		var n_r := cam.unproject_position(nominal_r)
		print("AUD367_FRAME cam=%s view=%s" % [str(cam.global_position), str(view)])
		print("AUD367_ACTUAL top=%s screen=(%.1f,%.1f) in_frame=%s frustum=%s | left=%s screen=(%.1f,%.1f) in_frame=%s | right=%s screen=(%.1f,%.1f) in_frame=%s" % [
			_v(top_any, 3), p_any.x, p_any.y, str(p_any.x >= 0 and p_any.x <= view.x and p_any.y >= 0 and p_any.y <= view.y), str(cam.is_position_in_frustum(top_any)),
			_v(top_l, 3), p_l.x, p_l.y, str(p_l.x >= 0 and p_l.x <= view.x and p_l.y >= 0 and p_l.y <= view.y),
			_v(top_r, 3), p_r.x, p_r.y, str(p_r.x >= 0 and p_r.x <= view.x and p_r.y >= 0 and p_r.y <= view.y),
		])
		print("AUD367_NOMINAL top_screen=(%.1f,%.1f) left_screen=(%.1f,%.1f) right_screen=(%.1f,%.1f)" % [
			n_top.x, n_top.y, n_l.x, n_l.y, n_r.x, n_r.y,
		])
		print("AUD367_ACTUAL_DELTA top_vs_nominal=(%.1f,%.1f) left=(%.1f,%.1f) right=(%.1f,%.1f)" % [
			p_any.x - n_top.x, p_any.y - n_top.y, p_l.x - n_l.x, p_l.y - n_l.y, p_r.x - n_r.x, p_r.y - n_r.y,
		])
		# Wheel occlusion by cascade triangles from this camera (screen-space cull then 3D ray).
		var cascade_tris := _tri_mesh_tris(cascade_mi)
		var tri_scr: Array = []
		for tri in cascade_tris:
			var s0 := cam.unproject_position(tri[0])
			var s1 := cam.unproject_position(tri[1])
			var s2 := cam.unproject_position(tri[2])
			var bx0 := minf(s0.x, minf(s1.x, s2.x))
			var bx1 := maxf(s0.x, maxf(s1.x, s2.x))
			var by0 := minf(s0.y, minf(s1.y, s2.y))
			var by1 := maxf(s0.y, maxf(s1.y, s2.y))
			tri_scr.append([bx0, bx1, by0, by1, s0, s1, s2, tri])
		var occluded := 0
		var tested := 0
		for wv in wheel_verts:
			if cam.is_position_behind(wv):
				continue
			var dir := wv - cam.global_position
			if dir.length() < 0.01:
				continue
			var wp := cam.unproject_position(wv)
			tested += 1
			for ts in tri_scr:
				if wp.x < ts[0] - 1.0 or wp.x > ts[1] + 1.0 or wp.y < ts[2] - 1.0 or wp.y > ts[3] + 1.0:
					continue
				var d1: float = (wp.x - ts[4].x) * (ts[5].y - ts[4].y) - (wp.y - ts[4].y) * (ts[5].x - ts[4].x)
				var d2: float = (wp.x - ts[5].x) * (ts[6].y - ts[5].y) - (wp.y - ts[5].y) * (ts[6].x - ts[5].x)
				var d3: float = (wp.x - ts[6].x) * (ts[4].y - ts[6].y) - (wp.y - ts[6].y) * (ts[4].x - ts[6].x)
				if not ((d1 >= 0.0 and d2 >= 0.0 and d3 >= 0.0) or (d1 <= 0.0 and d2 <= 0.0 and d3 <= 0.0)):
					continue
				var tri2: Array = ts[7]
				var t: float = _ray_tri(cam.global_position, dir, tri2[0], tri2[1], tri2[2])
				if t > 0.001 and t < 0.999:
					occluded += 1
					break
		var wc := cam.unproject_position(Vector3(0.0, lm.global_position.y + 2.0, 14.0))
		print("AUD367_WHEEL_OCCLUSION wheel_verts=%d screen_samples=%d occluded_by_cascade=%d wheel_centre_screen=(%.1f,%.1f)" % [
			wheel_verts.size(), tested, occluded, wc.x, wc.y,
		])

	# ---- Plumes.
	var plumes := island.find_child("FallsSprayPlumes", true, false) as MultiMeshInstance3D
	if plumes != null and plumes.multimesh != null:
		var mm: MultiMesh = plumes.multimesh
		var origins: Array[String] = []
		var matched := 0
		var seed_matched := 0
		var rng := RandomNumberGenerator.new()
		rng.seed = 0x3661
		var max_basis_err := 0.0
		var max_origin_err := 0.0
		var min_ground_gap := 1e9
		var max_ground_gap := -1e9
		for i in mm.instance_count:
			var xf := mm.get_instance_transform(i)
			var sp: Array = SPOTS[i] if i < SPOTS.size() else [0.0, 0.0, 1.0]
			var sc: float = float(sp[2])
			var want_yaw := rng.randf() * TAU
			var want_sy := sc * rng.randf_range(0.94, 1.06)
			var want_basis := Basis(Vector3.UP, want_yaw).scaled(Vector3(sc, want_sy, sc))
			var want_y := float(island._dress_ground(float(sp[0]), float(sp[1]))) - 0.02
			var basis_err := (xf.basis.x - want_basis.x).length() + (xf.basis.y - want_basis.y).length() + (xf.basis.z - want_basis.z).length()
			var origin_err := Vector2(xf.origin.x - float(sp[0]), xf.origin.z - float(sp[1])).length() + absf(xf.origin.y - want_y)
			max_basis_err = maxf(max_basis_err, basis_err)
			max_origin_err = maxf(max_origin_err, origin_err)
			if basis_err < 0.001 and origin_err < 0.001:
				seed_matched += 1
			if Vector2(xf.origin.x - float(sp[0]), xf.origin.z - float(sp[1])).length() < 0.01 and absf(xf.basis.get_scale().x - sc) < 0.01:
				matched += 1
			origins.append("%d:(%.2f,%.3f,%.2f) scale=(%.2f,%.2f,%.2f) yaw=%.2f" % [
				i, xf.origin.x, xf.origin.y, xf.origin.z, xf.basis.get_scale().x, xf.basis.get_scale().y, xf.basis.get_scale().z, want_yaw,
			])
			var mesh_min_y := 1e9
			var pm: Mesh = mm.mesh
			if pm != null:
				for v in pm.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
					mesh_min_y = minf(mesh_min_y, (xf * (v as Vector3)).y)
				var ty := float(island._terrain_height(xf.origin.x, xf.origin.z))
				if ty != INF:
					min_ground_gap = minf(min_ground_gap, mesh_min_y - ty)
					max_ground_gap = maxf(max_ground_gap, mesh_min_y - ty)
		print("AUD367_PLUMES instances=%d spots_matched=%d seed_0x3661_matched=%d max_basis_err=%.5f max_origin_err=%.5f use_colors=%s mesh_tris=%d ground_gap_min=%.4f ground_gap_max=%.4f" % [
			mm.instance_count, matched, seed_matched, max_basis_err, max_origin_err, str(mm.use_colors),
			_tri_count(mm.mesh), min_ground_gap, max_ground_gap,
		])
		for line in origins:
			print("AUD367_PLUME " + line)
		# Targets and distances.
		var targets: Array = []
		for key in ["stations", "puzzles", "friends", "secrets", "portals"]:
			for spec: Dictionary in def.get(key, []):
				var at_v = spec.get("at", null)
				if at_v != null:
					var av: Vector3 = AdventureContent.vec(at_v)
					targets.append(["%s:%s" % [key.trim_suffix("s"), String(spec.get("id", "?"))], av.x, av.z])
		for item: Array in EXTRA_BEATS:
			targets.append(item)
		for pad in island.find_children("BouncePad_*", "", true, false):
			if pad is Node3D:
				targets.append([String(pad.name), (pad as Node3D).global_position.x, (pad as Node3D).global_position.z])
		var closest: Array = []
		for spot: Array in SPOTS:
			var sx: float = float(spot[0])
			var sz: float = float(spot[1])
			for t in targets:
				closest.append([Vector2(float(t[1]) - sx, float(t[2]) - sz).length(), String(t[0]), sx, sz])
		closest.sort_custom(func(a, b): return a[0] < b[0])
		for i in mini(8, closest.size()):
			print("AUD367_PLUME_NEAR %d %s spot=(%.1f,%.1f) dist=%.3f" % [i + 1, closest[i][1], closest[i][2], closest[i][3], closest[i][0]])
		# Trail clearance against actual ribbon and straight segments.
		var trails_node2 := island.find_child("Trails", true, false) as MeshInstance3D
		var trail_tris2 := _tri_mesh_tris(trails_node2)
		var plume_half := 0.847
		var rows_trail: Array = []
		for spot: Array in SPOTS:
			var sx: float = float(spot[0])
			var sz: float = float(spot[1])
			var sc: float = float(spot[2])
			var d_ribbon := _min_dist_trail(Vector3(sx, 0.0, sz), trail_tris2)
			var d_seg := 1e9
			for seg: Array in TRAILS:
				d_seg = minf(d_seg, _seg_dist(sx, sz, float(seg[0]), float(seg[1]), float(seg[2]), float(seg[3])))
			rows_trail.append([d_ribbon, d_seg, sx, sz, plume_half * sc])
		rows_trail.sort_custom(func(a, b): return a[0] < b[0])
		print("AUD367_PLUME_TRAIL nearest ribbon=%.3f at (%.1f,%.1f) edge_clear=%.3f" % [rows_trail[0][0], rows_trail[0][2], rows_trail[0][3], maxf(0.0, rows_trail[0][0] - rows_trail[0][4])])
		for i in mini(4, rows_trail.size()):
			print("AUD367_PLUME_TRAIL_ROW %d spot=(%.1f,%.1f) ribbon=%.3f straight=%.3f edge_clear=%.3f" % [
				i + 1, rows_trail[i][2], rows_trail[i][3], rows_trail[i][0], rows_trail[i][1], maxf(0.0, rows_trail[i][0] - rows_trail[i][4]),
			])
		# Cascade footprint clearance from plumes.
		if cascade_verts_world.size() > 0:
			for spot: Array in SPOTS:
				var sx: float = float(spot[0])
				var sz: float = float(spot[1])
				var dc := 1e9
				for w in cascade_verts_world:
					dc = minf(dc, Vector2(w.x - sx, w.z - sz).length())
				if dc < 6.0:
					print("AUD367_PLUME_CASCADE spot=(%.1f,%.1f) min_xz=%.3f" % [sx, sz, dc])
		# Unfiltered collision probes.
		var space := explorer.get_world_3d().direct_space_state
		var sphere := SphereShape3D.new()
		sphere.radius = 0.40
		var q := PhysicsShapeQueryParameters3D.new()
		q.shape = sphere
		q.collision_mask = 1
		q.exclude = [explorer.get_rid()]
		var probes := 0
		var hits_all := 0
		var hits_other := 0
		var hit_names: Array[String] = []
		for spot: Array in SPOTS:
			var sx: float = float(spot[0])
			var sz: float = float(spot[1])
			var gy: float = float(island._dress_ground(sx, sz))
			for h in [0.4, 1.0]:
				probes += 1
				q.transform = Transform3D(Basis(), Vector3(sx, gy + h, sz))
				var found := space.intersect_shape(q, 8)
				for hit in found:
					hits_all += 1
					var col: Node = hit["collider"]
					var cname := String(col.name)
					hit_names.append("%s@(%.1f,%.1f,%.1f)" % [cname, sx, sz, h])
					if not (cname.contains("Walkable") or cname.contains("Ground") or cname.contains("terrain")):
						hits_other += 1
		print("AUD367_PLUME_PROBES probes=%d hits_all=%d hits_non_terrain=%d radius=0.40 heights=0.4,1.0" % [probes, hits_all, hits_other])
		for line in hit_names.slice(0, 12):
			print("AUD367_PLUME_HIT " + line)

	# ---- Dress, kerb, colliders, landmark.
	var fd: Node = island.get("falls_dress")
	if fd != null:
		var batches := 0
		var pieces := 0
		var kerbs := 0
		var parts: Array[String] = []
		for child in fd.get_children():
			if String(child.name).to_lower().contains("kerb"):
				kerbs += 1
			var batch := child as MultiMeshInstance3D
			if batch != null and batch.multimesh != null:
				batches += 1
				pieces += batch.multimesh.instance_count
				parts.append("%s:%d" % [String(child.name), batch.multimesh.instance_count])
		parts.sort()
		print("AUD367_DRESS node=%s children=%d batches=%d pieces=%d kerb=%d %s" % [
			String(fd.name), fd.get_child_count(), batches, pieces, kerbs, ", ".join(parts),
		])
	print("AUD367_KERB_NODE_PRESENT=%s" % str(island.find_child("FallsDressKerb", true, false) != null))
	var colliders := _count_colliders(island)
	print("AUD367_COLLIDER_COUNT=%d" % colliders)
	var lm2: Node3D = island.landmark
	print("AUD367_WHEEL_FACTS pos=%s scale=%s wheel=%s rotor=%s bodies=%s target=%s wonder=%s" % [
		_v(lm2.global_position, 4), _v(lm2.scale, 4),
		str(lm2.find_child("FallsWheel", true, false) != null), str(lm2.find_child("WheelRotor", true, false) != null),
		str(lm2.find_children("*", "StaticBody3D", true, false).size()),
		str(island.get("landmark_target") is ZapTarget), str(island.get("wonder_line")),
	])
	print("AUD367_FIND_COUNT=%d" % (island.get("finds") as Array).size())
	var kf = island.get("fun_pass")
	if kf != null and kf.get("pickups") != null:
		print("AUD367_PICKUPS=%d" % (kf.pickups as Array).size())

	# ---- Walk tests: arrival forward, then under the bridge from the south.
	explorer.global_position = Vector3(0.0, float(island._ground_at(0.0, 30.0)) + 0.12, 30.0)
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
	print("AUD367_WALK_ARRIVAL start_z=%.2f end_z=%.2f walked=%.2f" % [start_z, explorer.global_position.z, start_z - explorer.global_position.z])
	# Under-bridge walk: start south of the bridge and walk north through it.
	var south_ground := float(island._ground_at(0.0, 8.0))
	explorer.global_position = Vector3(0.0, south_ground + 0.12, 8.0)
	explorer.velocity = Vector3.ZERO
	_aim_at(Vector3(0.0, float(island._ground_at(0.0, 14.0)) + 1.6, 14.0))
	await _seconds(0.4)
	_ensure_playing()
	var start_z2 := explorer.global_position.z
	_key(KEY_W, true)
	for i in 300:
		await physics_frame
		if explorer.global_position.z > 13.2:
			break
	_key(KEY_W, false)
	print("AUD367_WALK_BRIDGE start=(%.2f,%.2f,%.2f) end=(%.2f,%.2f,%.2f) crossed_bridge=%s" % [
		start_z2, south_ground, 8.0, explorer.global_position.z, explorer.global_position.y, explorer.global_position.x,
		str(explorer.global_position.z > 11.9),
	])
	print("AUD367_FRAME_DONE")
	_check(true, "367 frame and art measurements printed")
	_complete()

