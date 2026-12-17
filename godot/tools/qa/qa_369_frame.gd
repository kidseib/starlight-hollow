extends "res://tools/qa/qa_base.gd"

## Piece 369 audit: own independent measurements of the 368 Falls fix.
## Works unchanged on the 8583895 old extract and the new tree: every spot and
## every distance is read from the live runtime and the loaded GLB, not from a
## fixed spot table.
##  - cascade and plume node facts, placement, real bounds, terrain contact;
##  - vertex-colour classification of water/foam/spray vs dry rock/stone/moss;
##  - real bowed trail centrelines (mirror of IslandPaths.build) validated
##    against the actual Trails ribbon vertices; clearance of every water vertex
##    and every low cascade vertex;
##  - WheelPlinth collision box and wheel frame clearance; Last Drop secret
##    definition and nearest geometry;
##  - both shelf pads with 1.6 m beds and other beats;
##  - plumes: actual instances, seed 0x3661 reproduction, ground gap, bowed
##    trail clearance, footprint edge, pad beds, unfiltered sphere probes;
##  - wheel occlusion from arrival, arrival frame vertices, walk tests.
## Read-only; calls _complete() on its last line.

const PALETTE := [
	"#36565d", "#4c7276", "#7a9c98", "#8a8272", "#e4d5b8",
	"#4f7d52", "#7fa868", "#efd27a", "#fff0cf",
	"#2f8f9a", "#5dbdd0", "#a9e6ee", "#eefcff", "#c6eef5",
]
const WATER_FROM := 9
const CASCADE_CENTRE_Z := 11.6
const EXTRA_BEATS := [
	["shelf", 4.2, 24.0], ["wind-foot", 11.0, 24.0], ["perch", 14.0, 24.0],
	["wheel", 0.0, 14.0], ["lantern-at", 6.0, 27.0], ["spawn", 0.0, 32.0],
	["wind-shell-find", 24.0, 36.2], ["puff-log", -27.0, 3.0],
]
const BED := 1.6


func _r(v: float, d: int = 3) -> String:
	return ("%." + str(d) + "f") % v


func _v(v: Vector3, d: int = 3) -> String:
	return "%s,%s,%s" % [_r(v.x, d), _r(v.y, d), _r(v.z, d)]


func _srgb(hex: String) -> Color:
	var out: Array[float] = []
	for i in [1, 3, 5]:
		var v := float(hex.substr(i, 2).hex_to_int()) / 255.0
		out.append(v / 12.92 if v <= 0.04045 else pow((v + 0.055) / 1.055, 2.4))
	return Color(out[0], out[1], out[2])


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


func _route_centrelines(def: Dictionary) -> Array:
	# Mirror of IslandPaths.build / _ribbon exactly.
	var routes: Array = []
	var spawn: Array = def.get("spawn", [0, 0, 0])
	var spawn_at := Vector2(float(spawn[0]), float(spawn[2]))
	var landmark: Dictionary = def.get("landmark", {})
	var stops: Array[Vector2] = []
	if landmark.has("at"):
		var at: Array = landmark.at
		stops.append(Vector2(float(at[0]), float(at[2])))
	for spec: Dictionary in def.get("stations", []):
		var at2: Array = spec.get("at", [0, 0, 0])
		stops.append(Vector2(float(at2[0]), float(at2[2])))
	if not stops.is_empty():
		routes.append([spawn_at, stops[0]])
		for index in range(1, stops.size()):
			routes.append([stops[0], stops[index]])
	for spec: Dictionary in def.get("portals", []):
		var at3: Array = spec.get("at", [0, 0, 0])
		routes.append([spawn_at, Vector2(float(at3[0]), float(at3[2]))])
	for trail: Array in def.get("trails", []):
		routes.append([spawn_at, Vector2(float(trail[0]), float(trail[1]))])
	var out: Array = []
	for route: Array in routes:
		var from: Vector2 = route[0]
		var to: Vector2 = route[1]
		var span := from.distance_to(to)
		if span < 3.0:
			continue
		var direction := (to - from) / span
		var normal := Vector2(-direction.y, direction.x)
		var bow := sin(float(abs(hash(Vector2i(from.round()))) % 1000) * 0.0063) * minf(span * 0.12, 2.6)
		var steps := maxi(2, int(span / 1.1))
		var pts: Array[Vector2] = []
		for step in steps + 1:
			var t := float(step) / steps
			pts.append(from.lerp(to, t) + normal * bow * sin(t * PI))
		out.append({"from": from, "to": to, "pts": pts, "bow": bow})
	return out


func _route_dist(px: float, pz: float, routes: Array) -> Array:
	var best := 1.0e9
	var label := ""
	for r in routes:
		var pts: Array = r["pts"]
		for i in range(1, pts.size()):
			var a: Vector2 = pts[i - 1]
			var b: Vector2 = pts[i]
			var d := _seg_dist(px, pz, a.x, a.y, b.x, b.y)
			if d < best:
				best = d
				var f: Vector2 = r["from"]
				var t: Vector2 = r["to"]
				label = "(%.0f,%.0f)->(%.0f,%.0f)" % [f.x, f.y, t.x, t.y]
	return [best, label]


func _find_route(routes: Array, ax: float, az: float, bx: float, bz: float) -> Dictionary:
	for r in routes:
		var f: Vector2 = r["from"]
		var t: Vector2 = r["to"]
		if f.distance_to(Vector2(ax, az)) < 0.1 and t.distance_to(Vector2(bx, bz)) < 0.1:
			return r
	return {}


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

	# ---- 1. New nodes: classes, tris, scripts, shadows, materials, colliders.
	var added := 0
	for nm: String in ["FallsTwinCascade", "FallsSprayPlumes"]:
		var node: Node = island.find_child(nm, true, false)
		if node == null:
			print("AUD369_NEW name=%s missing=true" % nm)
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
		print("AUD369_NEW name=%s class=%s parent=%s mesh_nodes=%d instances=%d surfaces=%d tris_total=%d vertex_colors=%s material=%s cast_shadow=%s scripts=%d colliders=%d zaps=%d lights=%d" % [
			nm, node.get_class(), String(node.get_parent().name), mesh_nodes, inst, surf, tris, str(cols_ok), str(mat_ok), shadow,
			(1 if node.get_script() != null else 0) + _sub_script_count(node),
			_count_colliders(node), node.find_children("*", "ZapTarget", true, false).size(),
			node.find_children("*", "Light3D", true, false).size(),
		])
	print("AUD369_LEDGER new_tris=%d" % added)

	# ---- 2. Cascade placement, bounds, palette classification, contact.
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
	var cw: Array[Vector3] = []
	var cwater: Array[Vector3] = []
	var cdry := 0
	var wmin := Vector3(1e9, 1e9, 1e9)
	var wmax := Vector3(-1e9, -1e9, -1e9)
	var interp_raw := 0.0
	var interp_lin := 0.0
	var dry_lin: Array[Color] = []
	var water_lin: Array[Color] = []
	for hex in PALETTE:
		var ci := _srgb(hex)
		if PALETTE.find(hex) >= WATER_FROM:
			water_lin.append(ci)
		else:
			dry_lin.append(ci)
	if cascade != null and cascade_mi != null and cascade_mi.mesh != null:
		var arr := cascade_mi.mesh.surface_get_arrays(0)
		var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var cols = arr[Mesh.ARRAY_COLOR]
		var xf := cascade_mi.global_transform
		for i in verts.size():
			var w: Vector3 = xf * verts[i]
			cw.append(w)
			wmin = Vector3(minf(wmin.x, w.x), minf(wmin.y, w.y), minf(wmin.z, w.z))
			wmax = Vector3(maxf(wmax.x, w.x), maxf(wmax.y, w.y), maxf(wmax.z, w.z))
			if cols != null and i < cols.size():
				var c: Color = cols[i]
				# nearest palette colour under raw sRGB/255 and under linear values
				var d_raw := 1e9
				var d_lin := 1e9
				var best_lin_idx := 0
				var all_lin: Array = []
				all_lin.append_array(dry_lin)
				all_lin.append_array(water_lin)
				for pi in all_lin.size():
					var pc: Color = all_lin[pi]
					var hex2: String = PALETTE[pi]
					var rawc := Color8(hex2.substr(1, 2).hex_to_int(), hex2.substr(3, 2).hex_to_int(), hex2.substr(5, 2).hex_to_int())
					d_raw = minf(d_raw, absf(c.r - rawc.r) + absf(c.g - rawc.g) + absf(c.b - rawc.b))
					var dl := absf(c.r - pc.r) + absf(c.g - pc.g) + absf(c.b - pc.b)
					if dl < d_lin:
						d_lin = dl
						best_lin_idx = pi
				interp_raw = maxf(interp_raw, d_raw)
				interp_lin = maxf(interp_lin, d_lin)
				if best_lin_idx >= WATER_FROM:
					cwater.append(w)
				else:
					cdry += 1
	if cascade != null:
		print("AUD369_CASCADE pos=%s rot=%s scale=%s origin_ground_ray=%.4f terrain=%.4f dress=%.4f foot=%.4f" % [
			_v(cascade.global_position, 4), _v(cascade.rotation, 4), _v(cascade.scale, 4),
			ground_origin, terrain_origin, dress_origin, cascade.global_position.y - ground_origin,
		])
		var bb := AABB(wmin, wmax - wmin)
		print("AUD369_CASCADE_BOUNDS real_verts=%d min=%s max=%s size=%s top_above_origin=%.4f" % [
			cw.size(), _v(wmin, 4), _v(wmax, 4), _v(bb.size, 4), wmax.y - cascade.global_position.y,
		])
		print("AUD369_PALETTE verts=%d water=%d dry=%d max_pal_error_raw=%.5f max_pal_error_linear=%.5f" % [
			cw.size(), cwater.size(), cdry, interp_raw, interp_lin,
		])
		# Ground contact on every vertex in the bottom 1.0 m.
		var gap_min := 1e9
		var gap_max := -1e9
		var bottom := 0
		var floating := 0
		var buried := 0
		var no_terrain := 0
		var band_min := 1e9
		var band_max := -1e9
		var band_n := 0
		for w in cw:
			var h := w.y - cascade.global_position.y
			if h > 1.0:
				continue
			bottom += 1
			var ty := float(island._terrain_height(w.x, w.z))
			if ty == INF:
				no_terrain += 1
				continue
			var g := w.y - ty
			gap_min = minf(gap_min, g)
			gap_max = maxf(gap_max, g)
			if h < 0.02:
				band_n += 1
				band_min = minf(band_min, g)
				band_max = maxf(band_max, g)
			if g > 0.12:
				floating += 1
			if g < -0.12:
				buried += 1
		print("AUD369_CASCADE_CONTACT bottom_verts_h_lt_1=%d no_terrain=%d min_gap=%.4f max_gap=%.4f above0p12=%d below_minus0p12=%d | bottom_band_h_lt_0p02 n=%d gap=%.4f..%.4f" % [
			bottom, no_terrain, gap_min, gap_max, floating, buried, band_n, band_min, band_max,
		])

	# ---- 3. Bowed trail centrelines validated against the actual ribbon.
	var routes := _route_centrelines(def)
	var east_route := _find_route(routes, 0.0, 14.0, 16.0, 15.0)
	var west_route := _find_route(routes, 0.0, 14.0, -17.0, 17.0)
	print("AUD369_ROUTES count=%d east_bow=%.3f west_bow=%.3f" % [routes.size(), float(east_route.get("bow", 0.0)), float(west_route.get("bow", 0.0))])
	var trails_node := island.find_child("Trails", true, false) as MeshInstance3D
	if trails_node != null and trails_node.mesh != null:
		var rv: PackedVector3Array = trails_node.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		var rxf := trails_node.global_transform
		var rw: Array[Vector3] = []
		for v in rv:
			rw.append(rxf * v)
		var worst := 0.0
		var samples := 0
		var worst_label := ""
		for r in routes:
			var pts: Array = r["pts"]
			var f: Vector2 = r["from"]
			var t2: Vector2 = r["to"]
			for p in pts:
				samples += 1
				var best := 1e9
				for vert in rw:
					best = minf(best, Vector2(vert.x - p.x, vert.z - p.y).length())
				if best > worst:
					worst = best
					worst_label = "(%.0f,%.0f)->(%.0f,%.0f)" % [f.x, f.y, t2.x, t2.y]
		print("AUD369_RIBBON_MATCH ribbon_verts=%d centre_samples=%d max_centre_to_ribbon_vertex=%.4f at %s" % [rw.size(), samples, worst, worst_label])
	var east_only: Array = [east_route] if not east_route.is_empty() else []
	var west_only: Array = [west_route] if not west_route.is_empty() else []

	# ---- 4. Cascade vs bowed trails, corridor, plinth, wheel, Last Drop.
	var oy := cascade.global_position.y if cascade != null else 0.0
	if cw.size() > 0:
		var min_x_low := 1e9
		var min_x_7 := 1e9
		var min_x_mid := 1e9
		var below7_26 := 0
		var mid_30 := 0
		var low_count := 0
		var under_min_h := 1e9
		for w in cw:
			var h := w.y - oy
			var ax := absf(w.x)
			if ax < 2.6 and h < 7.0:
				below7_26 += 1
			if ax < 3.0 and h >= 0.3 and h < 7.0:
				mid_30 += 1
			if h < 7.0:
				min_x_7 = minf(min_x_7, ax)
			if h < 1.8:
				min_x_low = minf(min_x_low, ax)
				low_count += 1
			if h >= 0.3 and h < 7.0:
				min_x_mid = minf(min_x_mid, ax)
			if ax < 1.5 and h > 7.0:
				under_min_h = minf(under_min_h, h)
		print("AUD369_CORRIDOR |x|lt2p6_below7=%d |x|lt3p0_0p3to7=%d min_abs_x_any=%s min_abs_x_h_lt7=%.4f low_min_h_lt1p8=%.4f min_abs_x_0p3to7=%.4f bridge_underside_h=%.3f low_verts=%d" % [
			below7_26, mid_30, _r(min_x_7, 4), min_x_7, min_x_low, min_x_mid, under_min_h, low_count,
		])
		# Water clearance on bowed routes.
		var w_east_min := 1e9
		var w_west_min := 1e9
		var w_east_bad := 0
		var w_west_bad := 0
		var w_east_at := Vector3.ZERO
		var w_west_at := Vector3.ZERO
		for w in cwater:
			var de: float = _route_dist(w.x, w.z, east_only)[0] if not east_only.is_empty() else 1e9
			var dw: float = _route_dist(w.x, w.z, west_only)[0] if not west_only.is_empty() else 1e9
			if de < w_east_min:
				w_east_min = de
				w_east_at = w
			if dw < w_west_min:
				w_west_min = dw
				w_west_at = w
			if de < 1.25:
				w_east_bad += 1
			if dw < 1.25:
				w_west_bad += 1
		print("AUD369_WATER_TRAIL water_verts=%d east_bad=%d east_min=%.3f at=%s west_bad=%d west_min=%.3f at=%s" % [
			cwater.size(), w_east_bad, w_east_min, _v(w_east_at, 3), w_west_bad, w_west_min, _v(w_west_at, 3),
		])
		var low_east_min := 1e9
		var low_west_min := 1e9
		var low_east_bad := 0
		var low_west_bad := 0
		var low_east_at := Vector3.ZERO
		var low_west_at := Vector3.ZERO
		var low_n := 0
		for w in cw:
			if w.y - oy > 2.5:
				continue
			low_n += 1
			var de2: float = _route_dist(w.x, w.z, east_only)[0] if not east_only.is_empty() else 1e9
			var dw2: float = _route_dist(w.x, w.z, west_only)[0] if not west_only.is_empty() else 1e9
			if de2 < low_east_min:
				low_east_min = de2
				low_east_at = w
			if dw2 < low_west_min:
				low_west_min = dw2
				low_west_at = w
			if de2 < 1.25:
				low_east_bad += 1
			if dw2 < 1.25:
				low_west_bad += 1
		print("AUD369_LOW_TRAIL low_verts_h_le2p5=%d low_east_bad=%d min=%.3f at=%s | low_west_bad=%d min=%.3f at=%s" % [
			low_n, low_east_bad, low_east_min, _v(low_east_at, 3), low_west_bad, low_west_min, _v(low_west_at, 3),
		])
		# Low water against all 7 routes; all-vertex nearest route.
		var lw_bad := 0
		var lw_min := 1e9
		var lw_label := ""
		var lw_at := Vector3.ZERO
		for w in cwater:
			if w.y - oy > 2.5:
				continue
			var res: Array = _route_dist(w.x, w.z, routes)
			if float(res[0]) < lw_min:
				lw_min = float(res[0])
				lw_label = str(res[1])
				lw_at = w
			if float(res[0]) < 1.25:
				lw_bad += 1
		var all_min := 1e9
		var all_low_min := 1e9
		var all_low_at := Vector3.ZERO
		for w in cw:
			var res2: Array = _route_dist(w.x, w.z, routes)
			all_min = minf(all_min, float(res2[0]))
			if w.y - oy <= 2.5 and float(res2[0]) < all_low_min:
				all_low_min = float(res2[0])
				all_low_at = w
		print("AUD369_WATER_ALL low_water_bad=%d min=%.3f at=%s route=%s | all_cascade_nearest_route_any=%.3f lowest_route_min=%.3f at=%s" % [
			lw_bad, lw_min, _v(lw_at, 3), lw_label, all_min, all_low_min, _v(all_low_at, 3),
		])
		# Overhang above the east lane (any height) and below-5 m minimum.
		if not east_only.is_empty():
			var over_n := 0
			var over_hmin := 1e9
			var over_hmax := -1e9
			var over_dist := 1e9
			var below5_min := 1e9
			for w in cw:
				var h2 := w.y - oy
				if h2 < 5.0:
					var d5: float = _route_dist(w.x, w.z, east_only)[0]
					below5_min = minf(below5_min, d5)
			for w in cw:
				var h3 := w.y - oy
				if h3 < 7.0:
					continue
				var d7: float = _route_dist(w.x, w.z, east_only)[0]
				if d7 < 1.25:
					over_n += 1
					over_hmin = minf(over_hmin, h3)
					over_hmax = maxf(over_hmax, h3)
					over_dist = minf(over_dist, d7)
			print("AUD369_EAST_OVERHANG below5m_min=%.3f verts_ge7m_within_1p25=%d h_range=%.2f..%.2f min_dist=%.3f" % [
				below5_min, over_n, over_hmin if over_n > 0 else -1.0, over_hmax if over_n > 0 else -1.0, over_dist,
			])
		# Pool extents (low water x>0 east, x<0 west; world z).
		if cwater.size() > 0:
			var e_xmin := 1e9
			var e_xmax := -1e9
			var e_zmin := 1e9
			var e_zmax := -1e9
			var w_xmin := 1e9
			var w_xmax := -1e9
			var w_zmin := 1e9
			var w_zmax := -1e9
			for w in cwater:
				if w.y - oy > 2.5:
					continue
				if w.x > 0.0:
					e_xmin = minf(e_xmin, w.x)
					e_xmax = maxf(e_xmax, w.x)
					e_zmin = minf(e_zmin, w.z)
					e_zmax = maxf(e_zmax, w.z)
				else:
					w_xmin = minf(w_xmin, w.x)
					w_xmax = maxf(w_xmax, w.x)
					w_zmin = minf(w_zmin, w.z)
					w_zmax = maxf(w_zmax, w.z)
			print("AUD369_POOLS low_water_east x=%.2f..%.2f z=%.2f..%.2f | west x=%.2f..%.2f z=%.2f..%.2f" % [
				e_xmin, e_xmax, e_zmin, e_zmax, w_xmin, w_xmax, w_zmin, w_zmax,
			])
		# Wheel plinth collision box.
		var lm: Node3D = island.landmark
		if lm != null:
			var plinth := lm.find_child("WheelPlinth", true, false) as StaticBody3D
			var inside_all := -1
			var plo := Vector3.ZERO
			var phi := Vector3.ZERO
			if plinth != null:
				inside_all = 0
				for cs in plinth.get_children():
					if cs is CollisionShape3D:
						var cl := cs as CollisionShape3D
						var shape = cl.shape
						var xfc := cl.global_transform
						var amin := Vector3(1e9, 1e9, 1e9)
						var amax := Vector3(-1e9, -1e9, -1e9)
						var ext := Vector3.ONE
						if shape is BoxShape3D:
							ext = (shape as BoxShape3D).size
						for corner in [Vector3(-0.5, -0.5, -0.5), Vector3(0.5, -0.5, -0.5), Vector3(-0.5, 0.5, -0.5), Vector3(0.5, 0.5, -0.5), Vector3(-0.5, -0.5, 0.5), Vector3(0.5, -0.5, 0.5), Vector3(-0.5, 0.5, 0.5), Vector3(0.5, 0.5, 0.5)]:
							var wc: Vector3 = xfc * (corner * ext)
							amin = Vector3(minf(amin.x, wc.x), minf(amin.y, wc.y), minf(amin.z, wc.z))
							amax = Vector3(maxf(amax.x, wc.x), maxf(amax.y, wc.y), maxf(amax.z, wc.z))
						plo = amin
						phi = amax
						var ins := 0
						var ins_water := 0
						for w in cw:
							if w.x >= amin.x and w.x <= amax.x and w.y >= amin.y and w.y <= amax.y and w.z >= amin.z and w.z <= amax.z:
								ins += 1
						for w in cwater:
							if w.x >= amin.x and w.x <= amax.x and w.y >= amin.y and w.y <= amax.y and w.z >= amin.z and w.z <= amax.z:
								ins_water += 1
						print("AUD369_PLINTH shape=%s aabb=[%s..%s] cascade_inside=%d water_inside=%d" % [shape.get_class(), _v(amin, 4), _v(amax, 4), ins, ins_water])
						inside_all += ins
			print("AUD369_PLINTH_TOTAL cascade_inside=%d" % inside_all)
			# Wheel frame clearance (all Frame_* mesh vertices vs all water verts).
			var wheel := lm.find_child("FallsWheel", true, false) as Node3D
			if wheel != null:
				var frame_min := 1e9
				var frame_pair_w := Vector3.ZERO
				var frame_pair_f := Vector3.ZERO
				var frame_mesh := ""
				var frame_verts := 0
				var frame_wmin := Vector3(1e9, 1e9, 1e9)
				var frame_wmax := Vector3(-1e9, -1e9, -1e9)
				for m in wheel.find_children("Frame_*", "MeshInstance3D", true, false):
					var mi := m as MeshInstance3D
					if mi.mesh == null or mi.mesh.get_surface_count() == 0:
						continue
					var va: PackedVector3Array = mi.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
					var xfm := mi.global_transform
					for v in va:
						var fw: Vector3 = xfm * v
						frame_verts += 1
						frame_wmin = Vector3(minf(frame_wmin.x, fw.x), minf(frame_wmin.y, fw.y), minf(frame_wmin.z, fw.z))
						frame_wmax = Vector3(maxf(frame_wmax.x, fw.x), maxf(frame_wmax.y, fw.y), maxf(frame_wmax.z, fw.z))
						for w in cwater:
							var d3 := w.distance_to(fw)
							if d3 < frame_min:
								frame_min = d3
								frame_pair_w = w
								frame_pair_f = fw
								frame_mesh = String(mi.name)
				var all_min_wheel := 1e9
				var all_pair_c := Vector3.ZERO
				var all_pair_m := Vector3.ZERO
				var all_mesh := ""
				for m in wheel.find_children("*", "MeshInstance3D", true, false):
					var mi2 := m as MeshInstance3D
					if mi2.mesh == null or mi2.mesh.get_surface_count() == 0:
						continue
					var va2: PackedVector3Array = mi2.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
					var xfm2 := mi2.global_transform
					for v in va2:
						var wv: Vector3 = xfm2 * v
						for w in cw:
							var dd := w.distance_to(wv)
							if dd < all_min_wheel:
								all_min_wheel = dd
								all_pair_c = w
								all_pair_m = wv
								all_mesh = String(mi2.name)
				print("AUD369_WHEEL_FRAME frame_verts=%d frame_aabb=[%s..%s] water_min_3d=%.4f water_vert=%s frame_vert=%s frame_mesh=%s any_cascade_min_3d=%.4f cascade=%s wheel=%s wheel_mesh=%s" % [
					frame_verts, _v(frame_wmin, 3), _v(frame_wmax, 3), frame_min, _v(frame_pair_w, 4), _v(frame_pair_f, 4), frame_mesh,
					all_min_wheel, _v(all_pair_c, 4), _v(all_pair_m, 4), all_mesh,
				])
		# Last Drop secret definition + nearest geometry.
		var ld := Vector3(3.0, 0.212, 13.2)
		var ld_id := ""
		for spec: Dictionary in def.get("secrets", []):
			var sid := str(spec.get("id", ""))
			if sid.contains("last") or sid.contains("drop"):
				ld_id = sid
				ld = AdventureContent.vec(spec.at)
		var ld_any := 1e9
		var ld_low := 1e9
		var ld_ground := 1e9
		var ld_any_w := Vector3.ZERO
		var ld_low_w := Vector3.ZERO
		var ld_ground_w := Vector3.ZERO
		var ld_near := 0
		for w in cw:
			var dl := Vector2(w.x - ld.x, w.z - ld.z).length()
			if dl < ld_any:
				ld_any = dl
				ld_any_w = w
			if w.y - oy <= 2.5 and dl < ld_low:
				ld_low = dl
				ld_low_w = w
			if w.y - oy < 0.15 and dl < ld_ground:
				ld_ground = dl
				ld_ground_w = w
			if dl < 0.5 and w.y - oy <= 2.5:
				ld_near += 1
		var ld_ty := float(island._terrain_height(ld.x, ld.z))
		print("AUD369_LASTDROP id=%s at=%s ground=%.4f any=%.3f vert=%s h=%.3f | low=%.3f vert=%s world_y=%.3f | ground=%.3f vert=%s world_y=%.3f | low_verts_within_0p5=%d" % [
			ld_id, _v(ld, 3), ld_ty, ld_any, _v(ld_any_w, 3), ld_any_w.y - oy,
			ld_low, _v(ld_low_w, 3), ld_low_w.y, ld_ground, _v(ld_ground_w, 3), ld_ground_w.y, ld_near,
		])

	# ---- 5. Beats, pads with 1.6 m beds.
	var targets: Array = []
	for key in ["stations", "puzzles", "friends", "secrets", "portals"]:
		for spec: Dictionary in def.get(key, []):
			var at_v = spec.get("at", null)
			if at_v != null:
				var av: Vector3 = AdventureContent.vec(at_v)
				targets.append(["%s:%s" % [key.trim_suffix("s"), String(spec.get("id", "?"))], av.x, av.z])
	for item: Array in EXTRA_BEATS:
		targets.append(item)
	if cw.size() > 0:
		var rows: Array = []
		for t in targets:
			var tx: float = float(t[1])
			var tz: float = float(t[2])
			var dmin := 1e9
			for w in cw:
				dmin = minf(dmin, Vector2(w.x - tx, w.z - tz).length())
			rows.append([dmin, String(t[0])])
		rows.sort_custom(func(a, b): return a[0] < b[0])
		for i in mini(8, rows.size()):
			print("AUD369_CASCADE_NEAR %d %s dist_xz=%.3f" % [i + 1, rows[i][1], rows[i][0]])
	for pad in island.find_children("BouncePad_*", "", true, false):
		if pad is Node3D:
			var p: Node3D = pad
			var d2 := 1e9
			var inside := 0
			for w in cw:
				var dd := Vector2(w.x - p.global_position.x, w.z - p.global_position.z).length()
				d2 = minf(d2, dd)
				if dd < BED:
					inside += 1
			print("AUD369_PAD name=%s pos=(%.2f,%.2f) cascade_min_xz=%.3f cascade_verts_inside_1p6=%d" % [
				String(p.name), p.global_position.x, p.global_position.z, d2, inside,
			])

	# ---- 6. Plumes: actual transforms, seed, ground contact, clearance.
	var plumes := island.find_child("FallsSprayPlumes", true, false) as MultiMeshInstance3D
	if plumes != null and plumes.multimesh != null:
		var mm: MultiMesh = plumes.multimesh
		var rng := RandomNumberGenerator.new()
		rng.seed = 0x3661
		var rng_b := RandomNumberGenerator.new()
		rng_b.seed = 0x3661
		var seed_matched := 0
		var seed_matched_b := 0
		var max_basis_err := 0.0
		var max_basis_err_b := 0.0
		var max_origin_err := 0.0
		var gap_min := 1e9
		var gap_max := -1e9
		var mesh_radius := 0.0
		if mm.mesh != null:
			for v in mm.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
				mesh_radius = maxf(mesh_radius, Vector2((v as Vector3).x, (v as Vector3).z).length())
		var inst_origins: Array[Vector3] = []
		var inst_radius: Array[float] = []
		var spots_found: Array[String] = []
		for i in mm.instance_count:
			var xf := mm.get_instance_transform(i)
			var sc := xf.basis.get_scale().x
			# Order A: yaw first, then Y scale. Order B: Y scale first, then yaw.
			var want_sy_b := sc * rng_b.randf_range(0.94, 1.06)
			var want_yaw_b := rng_b.randf() * TAU
			var want_basis_b := Basis(Vector3.UP, want_yaw_b).scaled(Vector3(sc, want_sy_b, sc))
			var be_b := (xf.basis.x - want_basis_b.x).length() + (xf.basis.y - want_basis_b.y).length() + (xf.basis.z - want_basis_b.z).length()
			max_basis_err_b = maxf(max_basis_err_b, be_b)
			if be_b < 0.001:
				seed_matched_b += 1
			var want_yaw := rng.randf() * TAU
			var want_sy := sc * rng.randf_range(0.94, 1.06)
			var want_basis := Basis(Vector3.UP, want_yaw).scaled(Vector3(sc, want_sy, sc))
			var want_y := float(island._dress_ground(xf.origin.x, xf.origin.z)) - 0.02
			var be := (xf.basis.x - want_basis.x).length() + (xf.basis.y - want_basis.y).length() + (xf.basis.z - want_basis.z).length()
			var oe := absf(xf.origin.y - want_y)
			max_basis_err = maxf(max_basis_err, be)
			max_origin_err = maxf(max_origin_err, oe)
			if be < 0.001 and oe < 0.001:
				seed_matched += 1
			inst_origins.append(xf.origin)
			inst_radius.append(mesh_radius * sc)
			spots_found.append("(%.1f,%.1f)x%.2f" % [xf.origin.x, xf.origin.z, sc])
			if mm.mesh != null:
				var mesh_min_y := 1e9
				for v in mm.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
					mesh_min_y = minf(mesh_min_y, (xf * (v as Vector3)).y)
				var ty := float(island._terrain_height(xf.origin.x, xf.origin.z))
				if ty != INF:
					gap_min = minf(gap_min, mesh_min_y - ty)
					gap_max = maxf(gap_max, mesh_min_y - ty)
		print("AUD369_PLUMES instances=%d mesh_tris=%d mesh_radius=%.4f use_colors=%s cast_shadow=%s seed_0x3661_yaw_first=%d(err=%.5f) seed_0x3661_yscale_first=%d(err=%.5f) max_origin_err=%.5f ground_gap=%.4f..%.4f" % [
			mm.instance_count, _tri_count(mm.mesh), mesh_radius, str(mm.use_colors), str(plumes.cast_shadow), seed_matched, max_basis_err, seed_matched_b, max_basis_err_b, max_origin_err, gap_min, gap_max,
		])
		print("AUD369_PLUME_SPOTS " + " ".join(spots_found))
		# Per-plume route and beat distances.
		var best_t := 1e9
		var best_t_i := -1
		var best_t_route := ""
		var best_edge := 1e9
		var best_edge_i := -1
		var rows2: Array = []
		for i in inst_origins.size():
			var o := inst_origins[i]
			var res: Array = _route_dist(o.x, o.z, routes)
			rows2.append([res[0], i, str(res[1]), mesh_radius * plumes.multimesh.get_instance_transform(i).basis.get_scale().x])
			if float(res[0]) < best_t:
				best_t = float(res[0])
				best_t_i = i
				best_t_route = str(res[1])
			var edge := float(res[0]) - mesh_radius * plumes.multimesh.get_instance_transform(i).basis.get_scale().x
			if edge < best_edge:
				best_edge = edge
				best_edge_i = i
		rows2.sort_custom(func(a, b): return a[0] < b[0])
		print("AUD369_PLUME_TRAIL nearest_centre=%.3f at %s instance=%d route=%s | nearest_footprint_edge=%.3f instance=%d" % [
			best_t, spots_found[best_t_i], best_t_i, best_t_route, best_edge, best_edge_i,
		])
		for i in mini(6, rows2.size()):
			print("AUD369_PLUME_TRAIL_ROW %d spot=%s centre=%.3f edge_to_centre=%.3f radius=%.3f route=%s" % [i + 1, spots_found[rows2[i][1]], rows2[i][0], rows2[i][0] - rows2[i][3], rows2[i][3], rows2[i][2]])
		var near_best := 1e9
		var near_label := ""
		var near_i := -1
		var pad_n_min := 1e9
		var pad_s_min := 1e9
		var pad_n_i := -1
		var pad_s_i := -1
		for i in inst_origins.size():
			var o := inst_origins[i]
			for t in targets:
				var d := Vector2(float(t[1]) - o.x, float(t[2]) - o.z).length()
				if d < near_best:
					near_best = d
					near_label = str(t[0])
					near_i = i
			var dn := Vector2(7.0, 20.2).distance_to(Vector2(o.x, o.z))
			var ds := Vector2(7.0, 24.0).distance_to(Vector2(o.x, o.z))
			if dn < pad_n_min:
				pad_n_min = dn
				pad_n_i = i
			if ds < pad_s_min:
				pad_s_min = ds
				pad_s_i = i
		print("AUD369_PLUME_NEAR nearest_beat=%.3f (%s) at %s | pad_north=%.3f at %s (footprint-to-bed %.3f) | pad_south=%.3f at %s (footprint-to-bed %.3f)" % [
			near_best, near_label, spots_found[near_i],
			pad_n_min, spots_found[pad_n_i], pad_n_min - inst_radius[pad_n_i] - BED,
			pad_s_min, spots_found[pad_s_i], pad_s_min - inst_radius[pad_s_i] - BED,
		])
		if cw.size() > 0:
			var c_near := 1e9
			var c_near_i := -1
			for i in inst_origins.size():
				var o := inst_origins[i]
				for w in cw:
					var dc := Vector2(w.x - o.x, w.z - o.z).length()
					if dc < c_near:
						c_near = dc
						c_near_i = i
			print("AUD369_PLUME_CASCADE nearest_centre_xz=%.3f at %s" % [c_near, spots_found[c_near_i]])
		# Unfiltered collision sphere probes.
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
		var names: Array[String] = []
		for i in inst_origins.size():
			var o := inst_origins[i]
			var gy := float(island._dress_ground(o.x, o.z))
			for h in [0.4, 1.0]:
				probes += 1
				q.transform = Transform3D(Basis(), Vector3(o.x, gy + h, o.z))
				for hit in space.intersect_shape(q, 8):
					hits_all += 1
					var cname := String(hit["collider"].name)
					names.append("%s@(%.1f,%.1f,%.1f)" % [cname, o.x, o.z, h])
					if not (cname.contains("Walkable") or cname.contains("Ground") or cname.contains("terrain")):
						hits_other += 1
		print("AUD369_PLUME_PROBES probes=%d hits_all=%d hits_non_terrain=%d radius=0.40 heights=0.4,1.0" % [probes, hits_all, hits_other])
		var seen_names := {}
		for n in names:
			seen_names[n.split("@")[0]] = true
		print("AUD369_PLUME_HIT_NAMES " + ", ".join(seen_names.keys()))

	# ---- 7. Wheel occlusion from arrival, arrival frame, dress, colliders.
	if cw.size() > 0 and cascade != null and cascade_mi != null:
		var lm2: Node3D = island.landmark
		var wheel2 := lm2.find_child("FallsWheel", true, false) as Node3D
		var wheel_verts: Array[Vector3] = []
		if wheel2 != null:
			for m in wheel2.find_children("*", "MeshInstance3D", true, false):
				var mi := m as MeshInstance3D
				if mi.mesh != null and mi.mesh.get_surface_count() > 0:
					var va: PackedVector3Array = mi.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
					var xf2 := mi.global_transform
					for v in va:
						wheel_verts.append(xf2 * v)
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
		var top_any := cw[0]
		var top_l := cw[0]
		var top_r := cw[0]
		var have_l := false
		var have_r := false
		for w in cw:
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
		print("AUD369_FRAME cam=%s view=%s top=%s screen=(%.1f,%.1f) | left=%s screen=(%.1f,%.1f) | right=%s screen=(%.1f,%.1f)" % [
			_v(cam.global_position, 3), str(view), _v(top_any, 3), p_any.x, p_any.y,
			_v(top_l, 3), p_l.x, p_l.y, _v(top_r, 3), p_r.x, p_r.y,
		])
		var cascade_tris := _tri_mesh_tris(cascade_mi)
		var tri_scr: Array = []
		for tri in cascade_tris:
			var s0 := cam.unproject_position(tri[0])
			var s1 := cam.unproject_position(tri[1])
			var s2 := cam.unproject_position(tri[2])
			tri_scr.append([minf(s0.x, minf(s1.x, s2.x)), maxf(s0.x, maxf(s1.x, s2.x)), minf(s0.y, minf(s1.y, s2.y)), maxf(s0.y, maxf(s1.y, s2.y)), s0, s1, s2, tri])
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
				var t3: float = _ray_tri(cam.global_position, dir, tri2[0], tri2[1], tri2[2])
				if t3 > 0.001 and t3 < 0.999:
					occluded += 1
					break
		var wc := cam.unproject_position(Vector3(0.0, lm2.global_position.y + 2.0, 14.0))
		print("AUD369_WHEEL_OCCLUSION wheel_verts=%d screen_samples=%d occluded_by_cascade=%d wheel_centre_screen=(%.1f,%.1f)" % [
			wheel_verts.size(), tested, occluded, wc.x, wc.y,
		])

	# ---- 8. Dress, colliders, landmark, finds, pickups.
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
		print("AUD369_DRESS children=%d batches=%d pieces=%d kerb=%d %s" % [fd.get_child_count(), batches, pieces, kerbs, ", ".join(parts)])
	var col_count := _count_colliders(island)
	print("AUD369_COLLIDERS count=%d kerb_node_present=%s" % [col_count, str(island.find_child("FallsDressKerb", true, false) != null)])
	var lm3: Node3D = island.landmark
	print("AUD369_LANDMARK pos=%s wheel_meshes=%d bodies=%d target=%s wonder=%s" % [
		_v(lm3.global_position, 4),
		lm3.find_child("FallsWheel", true, false).find_children("*", "MeshInstance3D", true, false).size() if lm3.find_child("FallsWheel", true, false) != null else 0,
		lm3.find_children("*", "StaticBody3D", true, false).size(),
		str(island.get("landmark_target") is ZapTarget), str(island.get("wonder_line")),
	])
	var finds: Array = island.get("finds")
	if finds != null and not finds.is_empty() and finds[0] is Node3D:
		print("AUD369_FIND count=%d pos=%s" % [finds.size(), _v((finds[0] as Node3D).global_position, 4)])
	var fun = island.get("fun_pass")
	if fun != null and fun.get("pickups") != null:
		print("AUD369_PICKUPS count=%d" % (fun.pickups as Array).size())
	else:
		print("AUD369_PICKUPS count=0 fun_pass=%s" % str(fun != null))

	# ---- 9. Walk tests: arrival forward and under the bridge from the south.
	var island2: Node3D = game.island
	explorer.global_position = Vector3(0.0, float(island2._ground_at(0.0, 30.0)) + 0.12, 30.0)
	explorer.velocity = Vector3.ZERO
	_aim_at(Vector3(0.0, float(island2._ground_at(0.0, 14.0)) + 3.4, 14.0))
	await _seconds(0.4)
	_ensure_playing()
	_key(KEY_W, true)
	var start_z := explorer.global_position.z
	for i in 240:
		await physics_frame
		if explorer.global_position.z < 26.0:
			break
	_key(KEY_W, false)
	print("AUD369_WALK_ARRIVAL start_z=%.2f end_z=%.2f walked=%.2f" % [start_z, explorer.global_position.z, start_z - explorer.global_position.z])
	var south_ground := float(island2._ground_at(0.0, 8.0))
	explorer.global_position = Vector3(0.0, south_ground + 0.12, 8.0)
	explorer.velocity = Vector3.ZERO
	_aim_at(Vector3(0.0, float(island2._ground_at(0.0, 14.0)) + 1.6, 14.0))
	await _seconds(0.4)
	_ensure_playing()
	_key(KEY_W, true)
	for i in 300:
		await physics_frame
		if explorer.global_position.z > 13.2:
			break
	_key(KEY_W, false)
	print("AUD369_WALK_BRIDGE start=(0.0,%.2f,8.00) end=(%.2f,%.2f,%.2f) crossed_bridge=%s" % [
		south_ground + 0.12, explorer.global_position.x, explorer.global_position.y, explorer.global_position.z,
		str(explorer.global_position.z > 11.9),
	])
	# East-trail walk: stand at the wheel and walk east along the trail to falls-add direction.
	var east_target := Vector3(8.0, 0.0, 14.4)
	var g_e := float(island2._ground_at(3.0, 14.2))
	explorer.global_position = Vector3(3.0, g_e + 0.12, 14.2)
	explorer.velocity = Vector3.ZERO
	_aim_at(Vector3(8.0, float(island2._ground_at(8.0, 14.4)) + 0.6, 14.4))
	await _seconds(0.4)
	_ensure_playing()
	_key(KEY_W, true)
	for i in 300:
		await physics_frame
		if explorer.global_position.x > 7.5:
			break
	_key(KEY_W, false)
	print("AUD369_WALK_EAST start=(3.00,%.2f,14.20) end=(%.2f,%.2f,%.2f)" % [
		g_e + 0.12, explorer.global_position.x, explorer.global_position.y, explorer.global_position.z,
	])
	print("AUD369_FRAME_DONE")
	_check(true, "369 frame and art measurements printed")
	_complete()
