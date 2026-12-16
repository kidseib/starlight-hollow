extends "res://tools/qa/qa_base.gd"

## Piece 367 audit: follow-up detail measurements for the 366 Falls art.
##  - plume seed 0x3661: actual transforms vs both RNG call orders;
##  - cascade ground contact in bands with terrain samples around the footprint;
##  - actual bowed trail ribbon centreline distance for every plume and for
##    cascade geometry (pool/trail overlap check);
##  - cascade vs counting wheel: nearest pair, per-mesh distance, wheel collision
##    body boxes, wheel screen AABB;
##  - cascade vs the Last Drop secret at (3, 0.212, 13.2).
## Read-only; calls _complete() on its last line.

const SPOTS := [
	[-12.8, 19.4, 1.00], [12.4, 10.2, 0.95], [-11.8, 8.6, 0.95], [11.6, 6.4, 0.90],
	[-15.6, 21.6, 0.95], [18.8, 12.8, 1.00], [5.8, 17.4, 0.90], [-6.8, 22.4, 0.95],
	[10.4, 31.6, 0.90], [-8.2, 31.2, 0.95], [-16.2, 29.4, 0.95], [14.8, 33.0, 0.90],
	[-13.2, 2.6, 1.00], [5.2, -17.8, 0.90], [-13.8, -15.6, 0.95], [27.6, 8.2, 0.95],
]


func _r(v: float, d: int = 3) -> String:
	return ("%." + str(d) + "f") % v


func _v(v: Vector3, d: int = 3) -> String:
	return "%s,%s,%s" % [_r(v.x, d), _r(v.y, d), _r(v.z, d)]


func _point_seg_dist2(px: float, pz: float, ax: float, az: float, bx: float, bz: float) -> float:
	var dx := bx - ax
	var dz := bz - az
	var len2 := dx * dx + dz * dz
	if len2 < 0.0001:
		return Vector2(px - ax, pz - az).length()
	var t := clampf(((px - ax) * dx + (pz - az) * dz) / len2, 0.0, 1.0)
	return Vector2(px - (ax + dx * t), pz - (az + dz * t)).length()


func _route_centrelines(def: Dictionary) -> Array:
	# Mirrors IslandPaths.build: (spawn->landmark, landmark->each station,
	# spawn->each portal, spawn->each definition trail), with the same bow.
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


func _centreline_dist(px: float, pz: float, routes: Array) -> Array:
	var best := 1.0e9
	var label := ""
	for r in routes:
		var pts: Array = r.pts
		for i in range(1, pts.size()):
			var a: Vector2 = pts[i - 1]
			var b: Vector2 = pts[i]
			var d := _point_seg_dist2(px, pz, a.x, a.y, b.x, b.y)
			if d < best:
				best = d
				label = "(%.0f,%.0f)->(%.0f,%.0f)" % [r.from.x, r.from.y, r.to.x, r.to.y]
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

	# ---- 1. Plume seed call-order check.
	var plumes := island.find_child("FallsSprayPlumes", true, false) as MultiMeshInstance3D
	if plumes != null and plumes.multimesh != null:
		var mm: MultiMesh = plumes.multimesh
		var rng_a := RandomNumberGenerator.new()
		rng_a.seed = 0x3661
		var rng_b := RandomNumberGenerator.new()
		rng_b.seed = 0x3661
		var matches_a := 0
		var matches_b := 0
		var err_a := 0.0
		var err_b := 0.0
		var raw_yaw := 0.0
		var raw_sy := 0.0
		for i in mm.instance_count:
			var xf := mm.get_instance_transform(i)
			var sp: Array = SPOTS[i]
			var sc: float = float(sp[2])
			# Order A: randf (yaw) first, then randf_range (y).
			var ya := rng_a.randf() * TAU
			var sya := sc * rng_a.randf_range(0.94, 1.06)
			var ba := Basis(Vector3.UP, ya).scaled(Vector3(sc, sya, sc))
			var ea := (xf.basis.x - ba.x).length() + (xf.basis.y - ba.y).length() + (xf.basis.z - ba.z).length()
			err_a = maxf(err_a, ea)
			if ea < 0.001:
				matches_a += 1
			# Order B: randf_range (y) first, then randf (yaw).
			var syb := sc * rng_b.randf_range(0.94, 1.06)
			var yb := rng_b.randf() * TAU
			var bb := Basis(Vector3.UP, yb).scaled(Vector3(sc, syb, sc))
			var eb := (xf.basis.x - bb.x).length() + (xf.basis.y - bb.y).length() + (xf.basis.z - bb.z).length()
			err_b = maxf(err_b, eb)
			if eb < 0.001:
				matches_b += 1
			if i == 0:
				raw_yaw = ya
				raw_sy = sya
				print("AUD367_SEED0 actual_basis.x=%s y=%s z=%s scale=%s euler_y=%.4f | orderA yaw=%.4f sy=%.4f b.x=%s b.y=%s b.z=%s | orderB yaw=%.4f sy=%.4f" % [
					_v(xf.basis.x, 4), _v(xf.basis.y, 4), _v(xf.basis.z, 4), _v(xf.basis.get_scale(), 4), xf.basis.get_euler().y,
					raw_yaw, raw_sy, _v(ba.x, 4), _v(ba.y, 4), _v(ba.z, 4), yb, syb,
				])
		print("AUD367_SEED orderA_yaw_first_matches=%d/16 max_err=%.5f orderB_range_first_matches=%d/16 max_err=%.5f" % [
			matches_a, err_a, matches_b, err_b,
		])

	# ---- 2. Cascade contact bands and terrain samples.
	var cascade := island.find_child("FallsTwinCascade", true, false) as Node3D
	var cascade_mi: MeshInstance3D = null
	if cascade != null:
		var found := cascade.find_children("*", "MeshInstance3D", true, false)
		if cascade is MeshInstance3D:
			cascade_mi = cascade as MeshInstance3D
		elif found.size() > 0:
			cascade_mi = found[0] as MeshInstance3D
	var cw: Array[Vector3] = []
	if cascade != null and cascade_mi != null and cascade_mi.mesh != null:
		var xf := cascade_mi.global_transform
		for v in cascade_mi.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
			cw.append(xf * (v as Vector3))
	var oy := cascade.global_position.y if cascade != null else 0.0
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
			var worst := Vector3.ZERO
			var worst_g := -1e9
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
				if g > worst_g:
					worst_g = g
					worst = w
			print("AUD367_CONTACT_BAND h=[%.2f,%.2f) n=%d gap_min=%.4f gap_max=%.4f above0p12=%d below-0p12=%d worst=%s terrain=%.3f" % [
				lo, hi, n, gmin, gmax, above, below, _v(worst, 3), float(island._terrain_height(worst.x, worst.z)),
			])
		# Terrain variation over the footprint and key points.
		var tmin := 1e9
		var tmax := -1e9
		var tx_min := 0.0
		var tz_min := 0.0
		for gx in 21:
			for gz in 8:
				var x := -10.5 + float(gx) * 1.05
				var z := 8.1 + float(gz) * 0.9
				var ty := float(island._terrain_height(x, z))
				if ty == INF:
					continue
				if ty < tmin:
					tmin = ty
					tx_min = x
					tz_min = z
				tmax = maxf(tmax, ty)
		var keys := [
			["origin", 0.0, 11.6], ["left_cliff", -7.36, 11.6], ["right_cliff", 7.36, 11.6],
			["left_pool", -4.6, 13.78], ["right_pool", 4.6, 13.78],
			["left_inner_ground", -2.9, 12.9], ["right_inner_ground", 2.9, 13.2],
			["behind_bridge", 0.0, 10.4], ["front_bridge", 0.0, 13.0],
		]
		var klines: Array[String] = []
		for k in keys:
			var ty2 := float(island._terrain_height(float(k[1]), float(k[2])))
			klines.append("%s(%.2f,%.2f)=%.3f" % [k[0], k[1], k[2], ty2])
		print("AUD367_CASCADE_GROUND footprint_terrain_min=%.3f@(%.1f,%.1f) max=%.3f range=%.3f | %s" % [
			tmin, tx_min, tz_min, tmax, tmax - tmin, " ".join(klines),
		])
		# Lowest 60 vertices gap summary.
		var sorted := cw.duplicate()
		sorted.sort_custom(func(a, b): return a.y < b.y)
		var lows: Array[String] = []
		for i in mini(8, sorted.size()):
			var w: Vector3 = sorted[i]
			lows.append("(%.2f,%.3f,%.2f)gap=%.3f" % [w.x, w.y, w.z, w.y - float(island._terrain_height(w.x, w.z))])
		print("AUD367_CASCADE_LOW8 " + " ".join(lows))

	# ---- 3. Actual bowed trail centreline distances.
	var routes := _route_centrelines(def)
	print("AUD367_ROUTES count=%d" % routes.size())
	for r in routes:
		print("AUD367_ROUTE from=(%.1f,%.1f) to=(%.1f,%.1f) bow=%.3f" % [r.from.x, r.from.y, r.to.x, r.to.y, r.bow])
	if plumes != null and plumes.multimesh != null:
		var rows: Array = []
		for i in SPOTS.size():
			var sp: Array = SPOTS[i]
			var res: Array = _centreline_dist(float(sp[0]), float(sp[1]), routes)
			rows.append([res[0], float(sp[0]), float(sp[1]), float(sp[2]), res[1]])
		rows.sort_custom(func(a, b): return a[0] < b[0])
		for i in 6:
			print("AUD367_PLUME_CENTRE %d spot=(%.1f,%.1f) centre_dist=%.3f edge_minus_1p25=%.3f edge_minus_1p37=%.3f plume_edge_gap=%.3f route=%s" % [
				i + 1, rows[i][1], rows[i][2], rows[i][0], rows[i][0] - 1.25, rows[i][0] - 1.37,
				rows[i][0] - 1.37 - 0.847 * rows[i][3], rows[i][4],
			])
	if cw.size() > 0:
		var low_n := 0
		var within_core := 0
		var within_edge := 0
		var min_d := 1e9
		var min_w := Vector3.ZERO
		var worst_d := 0.0
		var worst_w := Vector3.ZERO
		for w in cw:
			if w.y - oy > 2.5:
				continue
			low_n += 1
			var res: Array = _centreline_dist(w.x, w.z, routes)
			var d: float = res[0]
			if d < min_d:
				min_d = d
				min_w = w
			if d < 1.25:
				within_edge += 1
			if d < 0.88:
				within_core += 1
			if 1.25 - d > worst_d:
				worst_d = 1.25 - d
				worst_w = w
		print("AUD367_CASCADE_TRAIL_CENTRE low_verts=%d min_dist=%.3f at=%s h_above_origin=%.3f within_1p25=%d within_0p88=%d max_penetration=%.3f at=%s" % [
			low_n, min_d, _v(min_w, 3), min_w.y - oy, within_edge, within_core, worst_d, _v(worst_w, 3),
		])

	# ---- 4. Cascade vs counting wheel.
	var lm: Node3D = island.landmark
	var wheel := lm.find_child("FallsWheel", true, false) as Node3D
	if wheel != null and cw.size() > 0:
		var best_d := 1e9
		var best_c := Vector3.ZERO
		var best_w := Vector3.ZERO
		var best_mesh := ""
		var per_mesh: Array[String] = []
		for m in wheel.find_children("*", "MeshInstance3D", true, false):
			var mi := m as MeshInstance3D
			if mi.mesh == null or mi.mesh.get_surface_count() == 0:
				continue
			var va: PackedVector3Array = mi.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
			var xf2 := mi.global_transform
			var md := 1e9
			var mc := Vector3.ZERO
			var mw := Vector3.ZERO
			var wmin := Vector3(1e9, 1e9, 1e9)
			var wmax := Vector3(-1e9, -1e9, -1e9)
			for v in va:
				var wv: Vector3 = xf2 * v
				wmin = Vector3(minf(wmin.x, wv.x), minf(wmin.y, wv.y), minf(wmin.z, wv.z))
				wmax = Vector3(maxf(wmax.x, wv.x), maxf(wmax.y, wv.y), maxf(wmax.z, wv.z))
				for c in cw:
					var d := c.distance_to(wv)
					if d < md:
						md = d
						mc = c
						mw = wv
			if md < best_d:
				best_d = md
				best_c = mc
				best_w = mw
				best_mesh = String(mi.name)
			per_mesh.append("%s:d=%.3f aabb=[%s..%s]" % [String(mi.name), md, _v(wmin, 2), _v(wmax, 2)])
		print("AUD367_WHEEL_PAIR min_3d=%.4f cascade=%s wheel=%s wheel_mesh=%s" % [best_d, _v(best_c, 4), _v(best_w, 4), best_mesh])
		for line in per_mesh:
			print("AUD367_WHEEL_MESH " + line)
		# Wheel collision bodies: AABB world and cascade vertices inside.
		for b in lm.find_children("*", "StaticBody3D", true, false):
			var body := b as StaticBody3D
			for cs in body.get_children():
				if cs is CollisionShape3D:
					var shape := (cs as CollisionShape3D).shape
					var xfc := (cs as CollisionShape3D).global_transform
					var amin := Vector3(1e9, 1e9, 1e9)
					var amax := Vector3(-1e9, -1e9, -1e9)
					for corner in [Vector3(-0.5, -0.5, -0.5), Vector3(0.5, -0.5, -0.5), Vector3(-0.5, 0.5, -0.5), Vector3(0.5, 0.5, -0.5), Vector3(-0.5, -0.5, 0.5), Vector3(0.5, -0.5, 0.5), Vector3(-0.5, 0.5, 0.5), Vector3(0.5, 0.5, 0.5)]:
						var ext := Vector3.ONE
						if shape is BoxShape3D:
							ext = (shape as BoxShape3D).size
						elif shape is CylinderShape3D:
							var cy := shape as CylinderShape3D
							ext = Vector3(cy.radius * 2.0, cy.height, cy.radius * 2.0)
						elif shape is SphereShape3D:
							var sp2 := shape as SphereShape3D
							ext = Vector3.ONE * sp2.radius * 2.0
						var wc2: Vector3 = xfc * (corner * ext)
						amin = Vector3(minf(amin.x, wc2.x), minf(amin.y, wc2.y), minf(amin.z, wc2.z))
						amax = Vector3(maxf(amax.x, wc2.x), maxf(amax.y, wc2.y), maxf(amax.z, wc2.z))
					var inside := 0
					for c in cw:
						if c.x >= amin.x and c.x <= amax.x and c.y >= amin.y and c.y <= amax.y and c.z >= amin.z and c.z <= amax.z:
							inside += 1
					print("AUD367_WHEEL_BODY body=%s shape=%s aabb=[%s..%s] cascade_verts_inside=%d" % [
						String(body.name), shape.get_class() if shape != null else "null", _v(amin, 3), _v(amax, 3), inside,
					])

	# ---- 5. Last Drop secret at (3, 0.212, 13.2).
	if cw.size() > 0:
		var sec_x := 3.0
		var sec_z := 13.2
		var best2 := 1e9
		var bw := Vector3.ZERO
		var near_count := 0
		for w in cw:
			var d := Vector2(w.x - sec_x, w.z - sec_z).length()
			if d < best2:
				best2 = d
				bw = w
			if d < 0.5 and w.y - oy < 2.0:
				near_count += 1
		var sground := float(island._terrain_height(sec_x, sec_z))
		print("AUD367_LASTDROP secret=(%.2f,0.212,%.2f) ground=%.4f cascade_nearest_xz=%.3f vert=%s h_above_origin=%.3f vert_above_ground=%.3f low_verts_within_0p5=%d" % [
			sec_x, sec_z, sground, best2, _v(bw, 3), bw.y - oy, bw.y - sground, near_count,
		])

	print("AUD367_DETAIL_DONE")
	_check(true, "367 detail measurements printed")
	_complete()
