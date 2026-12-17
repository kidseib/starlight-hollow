extends "res://tools/qa/qa_base.gd"

## Piece 369 audit: follow-up detail measurements of the 368 Falls fix.
##  - palette counts and side extents of water/foam vertices;
##  - per-mesh distance of the cascade to the counting wheel (water and any);
##  - per-body cascade vertices inside every wheel collision body;
##  - clearance along sampled points of the real bowed east/west trails;
##  - cascade ground contact bands and terrain samples;
##  - plume raw transforms (origin/scale/yaw) vs fixed spot lists.
## Works unchanged on the old 8583895 extract and the new tree.
## Read-only; calls _complete() on its last line.

const PALETTE := [
	"#36565d", "#4c7276", "#7a9c98", "#8a8272", "#e4d5b8",
	"#4f7d52", "#7fa868", "#efd27a", "#fff0cf",
	"#2f8f9a", "#5dbdd0", "#a9e6ee", "#eefcff", "#c6eef5",
]
const WATER_FROM := 9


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


func _seg_dist(px: float, pz: float, ax: float, az: float, bx: float, bz: float) -> float:
	var dx := bx - ax
	var dz := bz - az
	var len2 := dx * dx + dz * dz
	if len2 < 0.0001:
		return Vector2(px - ax, pz - az).length()
	var t := clampf(((px - ax) * dx + (pz - az) * dz) / len2, 0.0, 1.0)
	return Vector2(px - (ax + dx * t), pz - (az + dz * t)).length()


func _route_centrelines(def: Dictionary) -> Array:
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
	var cascade := island.find_child("FallsTwinCascade", true, false) as Node3D
	var cascade_mi: MeshInstance3D = null
	if cascade != null:
		if cascade is MeshInstance3D:
			cascade_mi = cascade as MeshInstance3D
		else:
			var found := cascade.find_children("*", "MeshInstance3D", true, false)
			if found.size() > 0:
				cascade_mi = found[0] as MeshInstance3D
	var cw: Array[Vector3] = []
	var cwater: Array[Vector3] = []
	var pal_count: Array[int] = []
	for i in PALETTE.size():
		pal_count.append(0)
	var lin: Array[Color] = []
	for hex in PALETTE:
		lin.append(_srgb(hex))
	if cascade != null and cascade_mi != null and cascade_mi.mesh != null:
		var arr := cascade_mi.mesh.surface_get_arrays(0)
		var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var cols = arr[Mesh.ARRAY_COLOR]
		var xf := cascade_mi.global_transform
		for i in verts.size():
			var w: Vector3 = xf * verts[i]
			cw.append(w)
			if cols != null and i < cols.size():
				var c: Color = cols[i]
				var best := 1e9
				var bi := 0
				for pi in lin.size():
					var dl := absf(c.r - lin[pi].r) + absf(c.g - lin[pi].g) + absf(c.b - lin[pi].b)
					if dl < best:
						best = dl
						bi = pi
				pal_count[bi] += 1
				if bi >= WATER_FROM:
					cwater.append(w)
	var oy := cascade.global_position.y if cascade != null else 0.0
	print("AUD369_PALETTE_COUNTS " + " ".join(PackedStringArray(range(PALETTE.size()).map(func(i): return "%s=%d" % [PALETTE[i], pal_count[i]]))))

	# ---- Exact vertex-to-polyline clearance on every bowed route.
	var routes := _route_centrelines(def)
	if cw.size() > 0:
		for r in routes:
			var f: Vector2 = r["from"]
			var t: Vector2 = r["to"]
			var label := "(%.0f,%.0f)->(%.0f,%.0f)" % [f.x, f.y, t.x, t.y]
			var only: Array = [r]
			var min_any := 1e9
			var min_water := 1e9
			var min_low := 1e9
			var at_any := Vector3.ZERO
			var at_water := Vector3.ZERO
			var at_low := Vector3.ZERO
			var near_any := 0
			var near_visible := 0
			var near_low_visible := 0
			var near_hmin := 1e9
			var near_hmax := -1e9
			for w in cw:
				var d: float = _route_dist(w.x, w.z, only)[0]
				if d < min_any:
					min_any = d
					at_any = w
				if w.y - oy <= 2.5 and d < min_low:
					min_low = d
					at_low = w
				if d < 1.25:
					near_any += 1
					var ty := float(island._terrain_height(w.x, w.z))
					if w.y - ty > -0.02:
						near_visible += 1
						if w.y - oy <= 2.5:
							near_low_visible += 1
						near_hmin = minf(near_hmin, w.y - oy)
						near_hmax = maxf(near_hmax, w.y - oy)
			for w in cwater:
				var d2: float = _route_dist(w.x, w.z, only)[0]
				if d2 < min_water:
					min_water = d2
					at_water = w
			print("AUD369_LANE_ROUTE %s any_min=%.3f at=%s | water_min=%.3f at=%s | low_h_le2p5_min=%.3f at=%s | within_1p25_any=%d visible_above_terrain=%d low_visible=%d h_range=%.2f..%.2f" % [
				label, min_any, _v(at_any, 3), min_water, _v(at_water, 3), min_low, _v(at_low, 3), near_any, near_visible, near_low_visible,
				near_hmin if near_visible > 0 else -1.0, near_hmax if near_visible > 0 else -1.0,
			])

	# ---- Per-mesh wheel distance.
	var lm: Node3D = island.landmark
	var wheel := lm.find_child("FallsWheel", true, false) as Node3D
	if wheel != null and cw.size() > 0:
		for m in wheel.find_children("*", "MeshInstance3D", true, false):
			var mi := m as MeshInstance3D
			if mi.mesh == null or mi.mesh.get_surface_count() == 0:
				continue
			var va: PackedVector3Array = mi.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
			var xfm := mi.global_transform
			var md_any := 1e9
			var md_water := 1e9
			for v in va:
				var wv: Vector3 = xfm * v
				for w in cw:
					var d := w.distance_to(wv)
					if d < md_any:
						md_any = d
				for w in cwater:
					var d2 := w.distance_to(wv)
					if d2 < md_water:
						md_water = d2
			print("AUD369_WHEEL_MESH %s any_min3d=%.4f water_min3d=%.4f" % [String(mi.name), md_any, md_water])
	if lm != null and cw.size() > 0:
		for b in lm.find_children("*", "StaticBody3D", true, false):
			var body := b as StaticBody3D
			for cs in body.get_children():
				if cs is CollisionShape3D:
					var cl := cs as CollisionShape3D
					var shape = cl.shape
					var xfc := cl.global_transform
					var amin := Vector3(1e9, 1e9, 1e9)
					var amax := Vector3(-1e9, -1e9, -1e9)
					var ext := Vector3.ONE
					if shape is BoxShape3D:
						ext = (shape as BoxShape3D).size
					elif shape is CylinderShape3D:
						var cy := shape as CylinderShape3D
						ext = Vector3(cy.radius * 2.0, cy.height, cy.radius * 2.0)
					elif shape is SphereShape3D:
						ext = Vector3.ONE * (shape as SphereShape3D).radius * 2.0
					for corner in [Vector3(-0.5, -0.5, -0.5), Vector3(0.5, -0.5, -0.5), Vector3(-0.5, 0.5, -0.5), Vector3(0.5, 0.5, -0.5), Vector3(-0.5, -0.5, 0.5), Vector3(0.5, -0.5, 0.5), Vector3(-0.5, 0.5, 0.5), Vector3(0.5, 0.5, 0.5)]:
						var wc: Vector3 = xfc * (corner * ext)
						amin = Vector3(minf(amin.x, wc.x), minf(amin.y, wc.y), minf(amin.z, wc.z))
						amax = Vector3(maxf(amax.x, wc.x), maxf(amax.y, wc.y), maxf(amax.z, wc.z))
					var ins := 0
					var ins_w := 0
					for w in cw:
						if w.x >= amin.x and w.x <= amax.x and w.y >= amin.y and w.y <= amax.y and w.z >= amin.z and w.z <= amax.z:
							ins += 1
					for w in cwater:
						if w.x >= amin.x and w.x <= amax.x and w.y >= amin.y and w.y <= amax.y and w.z >= amin.z and w.z <= amax.z:
							ins_w += 1
					print("AUD369_WHEEL_BODY body=%s shape=%s aabb=[%s..%s] cascade_inside=%d water_inside=%d" % [
						String(body.name), shape.get_class() if shape != null else "null", _v(amin, 3), _v(amax, 3), ins, ins_w,
					])

	# ---- Ground contact bands and terrain samples.
	if cw.size() > 0:
		var bands := [[-0.5, 0.02], [0.02, 0.15], [0.15, 0.35], [0.35, 0.75], [0.75, 1.2]]
		for band in bands:
			var lo: float = band[0]
			var hi: float = band[1]
			var n := 0
			var gmin := 1e9
			var gmax := -1e9
			var above := 0
			var below := 0
			for w in cw:
				var h := w.y - oy
				if h < lo or h >= hi:
					continue
				var ty := float(island._terrain_height(w.x, w.z))
				if ty == INF:
					continue
				var g := w.y - ty
				n += 1
				gmin = minf(gmin, g)
				gmax = maxf(gmax, g)
				if g > 0.12:
					above += 1
				if g < -0.12:
					below += 1
			print("AUD369_CONTACT_BAND h=[%.2f,%.2f) n=%d gap_min=%.4f gap_max=%.4f above0p12=%d below-0p12=%d" % [lo, hi, n, gmin, gmax, above, below])
		var tmin := 1e9
		var tmax := -1e9
		for gx in 21:
			for gz in 8:
				var ty2 := float(island._terrain_height(-10.5 + float(gx) * 1.05, 8.1 + float(gz) * 0.9))
				if ty2 == INF:
					continue
				tmin = minf(tmin, ty2)
				tmax = maxf(tmax, ty2)
		var keys := [["origin", 0.0, 11.6], ["east_cliff", 7.36, 11.6], ["west_cliff", -7.36, 11.6], ["east_pool", 4.9, 12.7], ["west_pool", -4.9, 13.5]]
		var kl: Array[String] = []
		for k in keys:
			kl.append("%s(%.2f,%.2f)=%.3f" % [k[0], k[1], k[2], float(island._terrain_height(float(k[1]), float(k[2])))])
		print("AUD369_FOOTPRINT_TERRAIN min=%.3f max=%.3f range=%.3f | %s" % [tmin, tmax, tmax - tmin, " ".join(kl)])

	# ---- Plume raw instances vs both spot lists.
	var plumes := island.find_child("FallsSprayPlumes", true, false) as MultiMeshInstance3D
	if plumes != null and plumes.multimesh != null:
		var mm: MultiMesh = plumes.multimesh
		var old_spots := [[-12.8, 19.4, 1.00], [12.4, 10.2, 0.95], [-11.8, 8.6, 0.95], [11.6, 6.4, 0.90], [-15.6, 21.6, 0.95], [18.8, 12.8, 1.00], [5.8, 17.4, 0.90], [-6.8, 22.4, 0.95], [10.4, 31.6, 0.90], [-8.2, 31.2, 0.95], [-16.2, 29.4, 0.95], [14.8, 33.0, 0.90], [-13.2, 2.6, 1.00], [5.2, -17.8, 0.90], [-13.8, -15.6, 0.95], [27.6, 8.2, 0.95]]
		var new_spots := [[-12.0, 21.6, 1.00], [12.4, 10.2, 0.95], [-11.8, 8.6, 0.95], [11.6, 6.4, 0.90], [-15.6, 21.6, 0.95], [18.8, 12.8, 1.00], [5.8, 17.4, 0.90], [-6.8, 22.4, 0.95], [10.4, 31.6, 0.90], [-8.2, 31.2, 0.95], [-16.2, 29.4, 0.95], [14.8, 33.0, 0.90], [-13.2, 2.6, 1.00], [5.2, -17.8, 0.90], [-13.8, -15.6, 0.95], [27.6, 8.2, 0.95]]
		var match_old := 0
		var match_new := 0
		for i in mm.instance_count:
			var xf := mm.get_instance_transform(i)
			var sc := xf.basis.get_scale().x
			if i < old_spots.size() and Vector2(xf.origin.x - float(old_spots[i][0]), xf.origin.z - float(old_spots[i][1])).length() < 0.01 and absf(sc - float(old_spots[i][2])) < 0.01:
				match_old += 1
			if i < new_spots.size() and Vector2(xf.origin.x - float(new_spots[i][0]), xf.origin.z - float(new_spots[i][1])).length() < 0.01 and absf(sc - float(new_spots[i][2])) < 0.01:
				match_new += 1
		print("AUD369_PLUME_SPOTLIST instances=%d match_old_list=%d match_new_list=%d" % [mm.instance_count, match_old, match_new])
		for i in mini(2, mm.instance_count):
			var xf2 := mm.get_instance_transform(i)
			print("AUD369_PLUME_RAW i=%d origin=%s scale=%s yaw=%.4f" % [i, _v(xf2.origin, 4), _v(xf2.basis.get_scale(), 4), xf2.basis.get_euler().y])
	print("AUD369_DETAIL_DONE")
	_check(true, "369 detail measurements printed")
	_complete()
