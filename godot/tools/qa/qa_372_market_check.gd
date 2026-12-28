extends "res://tools/qa/qa_base.gd"

## Piece 372: Market look pass checks (not a suite entry).
## Measures the new Market Lantern Spire and Market Spice Jars family against
## the real Meadow hub:
##   - node presence, one surface, vertex colours, material, no shadow
##   - spire placement (4.6, height_at, -1.4), scale 1.0, yaw 0, bounds and
##     ground contact from terrain height
##   - every spire vertex against the real PATHS polylines (8 routes) and the
##     built bowed worked-earth lane; walking band (0-3 m), pillar/shaft band
##     (within 0.62 m of the axis, 0-4.85 m) and overhead geometry measured
##     separately (>= 1.25 m for walking and pillar bands, overhead height
##     over the walk reported)
##   - every spire vertex against every existing collider box (0 inside)
##   - spire vs all 40 pickups, 3 pads, finds (including MarketFoundDrop),
##     pots, puffs, 6 portals, dark lantern, market bell, stalls, focal canopy
##   - spire occlusion from the arrival chase camera on PATH5 (15.0,-4.667) and
##     from the hub arrival camera (0,30) to every existing hub/market target
##   - every jar instance against real PATHS and the lane, outside every 1.6 m
##     pad bed, clear of pickups/finds/pots/puffs/colliders/hub pieces
##   - the decoration RNG seed 0x3721 reproduces the 16 MultiMesh transforms in
##     yaw-then-Y-scale draw order, and the wrong order does not match
##   - no new collider, Area3D, ZapTarget, light, script or shadow
##   - real input walks the child up the bowed lane from entry to canopy end;
##     each sample is measured against the lane polyline (max distance), the
##     real PATHS, the spire walking geometry, and solid collider boxes
##
##   qa.ps1 -Out build/qa/372-market-check -Scenario tools/qa/qa_372_market_check.gd

# 623c: the spire moved from the lane entry's shoulder (5.05, 0.25) to
# (4.6, -1.4) so it stands in the gap between the Cove and Grove name plates
# of the 170-06 boot camera (meadow_world.gd SPIRE_AT). New pin read from the
# built node (AUD372_SPIRE_NODE pos=4.6000,-0.6134,-1.9000 was the -1.9 trial;
# at this pin AUD372_SPIRE_NODE prints 4.6000, y, -1.4000). Position only.
const SPIRE_AT := Vector3(4.6, 0.0, -1.4)
# 623c: re-pinned PATH5 arrival-camera visibility, old value [] (nothing
# blocked at spire (5.05, 0.25)), new value ["pickup27"]: at spire (4.6,
# -1.4) the spire's base stands on the sightline from the PATH5 arrival
# camera (18.31, 0.80, -7.65) to pickup27 (-2.83, 1.48, 1.96). The pickup is
# visible from the worn path at 1.5 m and from the path's south leg (623c
# stills),
# so this one name is the measured expected exception; any other blocked
# pickup or target still fails. No tolerance changed.
# 641b: re-measured. The fun-pass pads moved with the re-routed trail: pad2 at
# (-3, 2) stood dead behind the spire from the same camera (pad2(4) hits; still
# docs/qa/641b/stills/arrival/641-arrival-path5.png) and pickup27 has moved to
# (19.65, 0.60, 1.87), off the arrival frame. The pad moved to the west shoulder
# of the same trail point in fun_pass.gd (_build_pads), so the measured hidden
# list from the PATH5 arrival camera is []; the expected list now reads [] and
# the check stays the same: any blocked pickup or target fails.
const ARRIVAL_HIDDEN_PICKUPS := []
const SPIRE_SCALE := 1.0
const SPOTS := [
	[5.5, -2.0, 0.66], [8.5, -2.0, 0.62], [3.5, -1.5, 0.64], [10.0, -3.5, 0.66],
	[3.0, 2.0, 0.60], [13.0, 1.5, 0.66], [12.5, 3.5, 0.60], [14.2, 5.5, 0.64],
	[14.5, 7.6, 0.62], [15.2, 10.0, 0.66], [14.6, 12.2, 0.60], [11.5, 16.2, 0.64],
	[9.5, 13.8, 0.66], [8.0, 14.5, 0.62], [16.5, 5.8, 0.62], [10.5, 15.6, 0.64],
]
const SPICE_SEED := 0x3721
const LANE := [
	Vector2(6.95, 1.35), Vector2(7.55, 2.35), Vector2(8.2, 3.4), Vector2(8.85, 4.55),
	Vector2(9.2, 5.65), Vector2(9.08, 6.85), Vector2(8.62, 8.05), Vector2(7.9, 9.25),
	Vector2(7.18, 10.25), Vector2(6.98, 10.85),
]
# Real-input steering points along the bowed lane. Existing stall posts/counters
# pinch the lane edge; these points stay within 0.70 m of the lane centreline
# while passing the stall0 corner on its open side and the pavilion post on its
# west side (all measured against LANE below, not an x-range).
const WALK_WP := [
	Vector2(6.95, 1.35), Vector2(8.0, 2.35), Vector2(8.45, 3.4), Vector2(8.85, 4.55),
	Vector2(8.95, 5.65), Vector2(8.38, 6.85), Vector2(8.22, 8.05), Vector2(7.65, 9.25),
	Vector2(7.18, 10.25), Vector2(7.0, 10.85),
]
const PATH_CLEAR := 1.25
const PAD_BED := 1.6
const PAD_RADIUS := 0.66
const PICKUP_R := 0.45
const STONE_CIRCLE := Vector2(-13.0, 20.0)
const STONE_RADIUS := 3.8
const ARRIVAL := Vector2(15.0, -4.666667)
const HUB_ARRIVAL := Vector2(0.0, 30.0)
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


func _lane_dist(px: float, pz: float) -> Array:
	var best := 1.0e9
	var label := ""
	for i in range(LANE.size() - 1):
		var d := _seg_dist(px, pz, LANE[i], LANE[i + 1])
		if d < best:
			best = d
			label = "lane[%d-%d]" % [i, i + 1]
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


## 633: extra data for an exact jar-vs-collider measurement (see `_jar_col_gap`).
## A BoxShape3D keeps its own half extents and inverse transform so a yaw-only
## box is measured as the oriented box it is, not as its world AABB. FunPickup
## boxes are children of a bobbing, spinning pick-up node (fun_pass.gd
## _process: rotation.y += delta * 1.2 or 0.75, y = base + sin * 0.11), so
## their world AABB changes every frame; they are flagged `anim` and measured
## by their worst case over any yaw instead (a fixed number for the same tree).
func _shape_extra(cs: CollisionShape3D, path: String) -> Dictionary:
	var sh := cs.shape
	if sh is BoxShape3D:
		var xf: Transform3D = cs.global_transform
		var up: Vector3 = xf.basis.y.normalized()
		return {
			"box": true,
			"yaw_only": absf(up.dot(Vector3.UP)) >= 0.9999,
			"inv": xf.affine_inverse(),
			"half": Vector2((sh as BoxShape3D).size.x * 0.5, (sh as BoxShape3D).size.z * 0.5),
			"half_y": (sh as BoxShape3D).size.y * 0.5,
			"anim": path.contains("/FunPass/") and path.contains("FunPickup"),
		}
	return {}


## 633: horizontal gap from a jar's circular footprint (radius `rad` at
## (px, pz), jar spanning world y `jar_lo..jar_hi`) to one collider shape.
## Negative = overlap. A collider whose height range does not meet the jar's
## range cannot touch it and is skipped (it never counted in `col_hits`
## either). A yaw-only BoxShape3D is measured exactly in its own frame; an
## animated FunPickup box is measured by its swept worst case over all yaws
## (centre distance - half diagonal - rad), so the number is the same on every
## run and every spin phase, and a real overlap still gives a negative gap.
## Every other shape keeps the AABB footprint measure.
func _jar_col_gap(px: float, pz: float, rad: float, jar_lo: float, jar_hi: float, col: Dictionary) -> float:
	if col.mx.y <= jar_lo or col.mn.y >= jar_hi:
		return 1.0e9
	var extra: Dictionary = col.get("extra", {})
	if not extra.is_empty() and bool(extra.get("box", false)) and bool(extra.get("yaw_only", false)):
		var half: Vector2 = extra.half
		if bool(extra.get("anim", false)):
			var c: Vector3 = col.at
			return Vector2(px - c.x, pz - c.z).length() - rad - sqrt(half.x * half.x + half.y * half.y)
		var inv: Transform3D = extra.inv
		var lp: Vector3 = inv * Vector3(px, float(col.at.y), pz)
		var qx := clampf(lp.x, -half.x, half.x)
		var qz := clampf(lp.z, -half.y, half.y)
		return Vector2(lp.x - qx, lp.z - qz).length() - rad
	return _aabb_overlap_xz_dist(px, pz, rad, col.mn, col.mx)


## 633: true when world point `wv` is strictly inside the collider shape
## (same shapes as `_jar_col_gap`; yaw-only boxes exact, animated FunPickup
## boxes by their swept worst case, other shapes by their world AABB).
func _point_inside_col(wv: Vector3, col: Dictionary) -> bool:
	var extra: Dictionary = col.get("extra", {})
	if not extra.is_empty() and bool(extra.get("box", false)) and bool(extra.get("yaw_only", false)):
		var half: Vector2 = extra.half
		var lp: Vector3 = (extra.inv as Transform3D) * wv
		if absf(lp.y) >= float(extra.half_y):
			return false
		if bool(extra.get("anim", false)):
			return Vector2(lp.x, lp.z).length() < sqrt(half.x * half.x + half.y * half.y)
		return absf(lp.x) < half.x and absf(lp.z) < half.y
	return wv.x > col.mn.x and wv.x < col.mx.x and wv.y > col.mn.y and wv.y < col.mx.y and wv.z > col.mn.z and wv.z < col.mx.z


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
	# 633: read the finished scene. The meadow build schedules its camera occluders
	# deferred and re-checks them after 0.5 s; reading earlier let the spire's
	# CameraOccluder be missing in some runs (bodies=0/1/2 on the same tree).
	if is_instance_valid(game.island) and game.island.has_method("await_scene_settled"):
		await game.island.await_scene_settled()
	var island: Node3D = game.island
	var world: Node3D = game.world
	_check(island.id == "meadow", "the probe is in the Meadow hub (island=%s)" % island.id)
	var spire := world.find_child("MarketLanternSpire", false, false) as Node3D
	var jars := world.find_child("MarketSpiceJars", false, false) as MultiMeshInstance3D
	_check(spire != null, "MarketLanternSpire exists under game.world")
	_check(jars != null and jars.multimesh != null, "MarketSpiceJars exists under game.world")

	var cols: Array = []
	var stack: Array = [game]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		if cur is CollisionShape3D:
			var info := _shape_aabb(cur as CollisionShape3D)
			if not info.is_empty():
				var mn0: Vector3 = info[0]
				var mx0: Vector3 = info[1]
				var sz := mx0 - mn0
				if sz.x < 40.0 and sz.z < 40.0 and sz.y < 12.0:
					var cpath := String(cur.get_path())
					cols.append({"mn": mn0, "mx": mx0, "kind": info[2], "owner": info[3], "layer": info[4], "path": cpath, "at": (cur as CollisionShape3D).global_position, "extra": _shape_extra(cur as CollisionShape3D, cpath)})
		for ch in cur.get_children():
			stack.append(ch)
	print("AUD372_COLLIDERS scanned=%d" % cols.size())

	# ---- 1. Spire shape, material and placement -------------------------------
	var spire_verts: Array[Vector3] = []
	var spire_local: Array[Vector3] = []
	var spire_tris: Array = []
	var spire_ok := false
	var spire_local_mn := Vector3.ZERO
	var spire_local_mx := Vector3.ZERO
	var expect_y: float = float(world.height_at(SPIRE_AT.x, SPIRE_AT.z))
	if spire != null:
		var meshes: Array = []
		if spire is MeshInstance3D:
			meshes.append(spire)
		meshes.append_array(spire.find_children("*", "MeshInstance3D", true, false))
		_check(meshes.size() == 1, "MarketLanternSpire is one mesh node (%d found)" % meshes.size())
		if meshes.size() >= 1:
			var mi := meshes[0] as MeshInstance3D
			_check(mi.mesh != null and mi.mesh.get_surface_count() == 1, "MarketLanternSpire has one surface")
			_check(mi.material_override is StandardMaterial3D, "MarketLanternSpire uses the runtime vertex-colour material")
			if mi.material_override is StandardMaterial3D:
				var mat := mi.material_override as StandardMaterial3D
				_check(mat.vertex_color_use_as_albedo and mat.albedo_color == Color.WHITE, "spire material reads vertex colours as albedo")
				_check(absf(mat.roughness - 0.88) < 0.001 and absf(mat.metallic_specular - 0.10) < 0.001
					and mat.rim_enabled and absf(mat.rim - 0.10) < 0.001 and absf(mat.rim_tint - 0.40) < 0.001,
					"spire material matches the zone look-pass material (roughness 0.88, spec 0.10, rim 0.10/0.40)")
			_check(mi.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, "MarketLanternSpire casts no shadow")
			if mi.mesh != null and mi.mesh.get_surface_count() == 1:
				var arrays := mi.mesh.surface_get_arrays(0)
				var cols_arr = arrays[Mesh.ARRAY_COLOR]
				_check(cols_arr != null and cols_arr.size() > 0, "market-lantern-spire.glb carries vertex colours (%d entries)" % (0 if cols_arr == null else cols_arr.size()))
				var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
				var idx: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
				var xf := mi.global_transform
				var lmn := Vector3(1e9, 1e9, 1e9)
				var lmx := Vector3(-1e9, -1e9, -1e9)
				for v in verts:
					spire_local.append(v)
					spire_verts.append(xf * v)
					lmn = Vector3(minf(lmn.x, v.x), minf(lmn.y, v.y), minf(lmn.z, v.z))
					lmx = Vector3(maxf(lmx.x, v.x), maxf(lmx.y, v.y), maxf(lmx.z, v.z))
				spire_local_mn = lmn
				spire_local_mx = lmx
				for i in range(0, idx.size(), 3):
					spire_tris.append([spire_verts[idx[i]], spire_verts[idx[i + 1]], spire_verts[idx[i + 2]]])
				spire_ok = true
				var wmn := Vector3(1e9, 1e9, 1e9)
				var wmx := Vector3(-1e9, -1e9, -1e9)
				for wv in spire_verts:
					wmn = Vector3(minf(wmn.x, wv.x), minf(wmn.y, wv.y), minf(wmn.z, wv.z))
					wmx = Vector3(maxf(wmx.x, wv.x), maxf(wmx.y, wv.y), maxf(wmx.z, wv.z))
				print("AUD372_SPIRE verts=%d tris=%d colours=%d local_bb=[%s..%s] local_size=(%.3f,%.3f,%.3f) world_bb=[%s..%s] world_h=%.3f" % [
					verts.size(), spire_tris.size(), cols_arr.size() if cols_arr != null else 0,
					_v(lmn), _v(lmx), lmx.x - lmn.x, lmx.y - lmn.y, lmx.z - lmn.z,
					_v(wmn), _v(wmx), wmx.y - wmn.y])
		print("AUD372_SPIRE_NODE pos=%s scale=%s yaw=%.4f children=%d surface_material=%s" % [
			_v(spire.global_position, 4), _v(spire.global_transform.basis.get_scale(), 4), spire.rotation.y,
			spire.get_child_count(),
			"null" if (meshes.size() >= 1 and (meshes[0] as MeshInstance3D).material_override == null) else "set"])
		_check(Vector2(spire.global_position.x, spire.global_position.z).distance_to(Vector2(SPIRE_AT.x, SPIRE_AT.z)) < 0.0005
			and absf(spire.global_position.y - expect_y) < 0.0005,
			"MarketLanternSpire is at (4.6, %.4f, -1.4)" % expect_y)
		_check(spire.scale.distance_to(Vector3.ONE * SPIRE_SCALE) < 0.0005 and absf(spire.rotation.y) < 0.0005,
			"MarketLanternSpire scale is 1.0 and yaw 0")

	if spire_ok:
		# Ground contact: the octagonal base bottom ring (min local y) against
		# terrain height at each vertex and at the origin.
		var gmin := 1.0e9
		var gmax := -1.0e9
		var gsum := 0.0
		var n := 0
		for i in spire_verts.size():
			if spire_local[i].y <= spire_local_mn.y + 0.001:
				var g: float = float(world.height_at(spire_verts[i].x, spire_verts[i].z))
				var gap: float = spire_verts[i].y - g
				gmin = minf(gmin, gap)
				gmax = maxf(gmax, gap)
				gsum += gap
				n += 1
		print("AUD372_GROUND spire_y=%.4f height_at=%.4f origin_gap=%.4f bottom_local_y=%.3f bottom_verts=%d base_gap_min=%.4f mean=%.4f max=%.4f" % [
			spire.global_position.y, expect_y, spire.global_position.y - expect_y, spire_local_mn.y, n, gmin, gsum / maxf(float(n), 1.0), gmax])
		_check(n >= 8 and gmin > -0.30 and gmax < 0.03,
			"the spire base meets the terrain (bottom gap %.4f..%.4f m over %d bottom vertices, origin on height_at)" % [gmin, gmax, n])

	# ---- 2. Spire vertices vs real PATHS, the lane, and colliders -------------
	if spire_ok:
		var all_min := 1.0e9
		var all_label := ""
		var walk_min := 1.0e9
		var walk_label := ""
		var shaft_min := 1.0e9
		var shaft_label := ""
		var lane_walk_min := 1.0e9
		var lane_walk_label := ""
		var lane_shaft_min := 1.0e9
		var lane_shaft_label := ""
		var lane_all_min := 1.0e9
		var lane_all_label := ""
		var walk_bad := 0
		var shaft_bad := 0
		var lane_walk_bad := 0
		var lane_shaft_bad := 0
		var overhead := 1.0e9
		var overhead_label := ""
		var lane_overhead := 1.0e9
		var lane_overhead_label := ""
		var pillar_verts := 0
		for i in spire_verts.size():
			var wv := spire_verts[i]
			var ly := spire_local[i].y
			var axis_r := Vector2(wv.x - SPIRE_AT.x, wv.z - SPIRE_AT.z).length()
			var pd := _path_dist(wv.x, wv.z)
			var ld := _lane_dist(wv.x, wv.z)
			if float(pd[0]) < all_min:
				all_min = float(pd[0])
				all_label = str(pd[1])
			if float(ld[0]) < lane_all_min:
				lane_all_min = float(ld[0])
				lane_all_label = str(ld[1])
			if ly < 3.0:
				if float(pd[0]) < walk_min:
					walk_min = float(pd[0])
					walk_label = "%s at (%.2f,%.2f,%.2f)" % [str(pd[1]), wv.x, wv.y, wv.z]
				if float(pd[0]) < PATH_CLEAR:
					walk_bad += 1
				if float(ld[0]) < lane_walk_min:
					lane_walk_min = float(ld[0])
					lane_walk_label = "%s at (%s)" % [str(ld[1]), _v(wv)]
				if float(ld[0]) < PATH_CLEAR:
					lane_walk_bad += 1
			# Pillar/shaft: the base, plinth, shaft, rings, collars and diamond
			# medallions (all within 0.62 m of the vertical axis, up to 4.85 m).
			if ly <= 4.85 and axis_r <= 0.62:
				pillar_verts += 1
				if float(pd[0]) < shaft_min:
					shaft_min = float(pd[0])
					shaft_label = "%s at (%s)" % [str(pd[1]), _v(wv)]
				if float(pd[0]) < PATH_CLEAR:
					shaft_bad += 1
				if float(ld[0]) < lane_shaft_min:
					lane_shaft_min = float(ld[0])
					lane_shaft_label = "%s at (%s)" % [str(ld[1]), _v(wv)]
				if float(ld[0]) < PATH_CLEAR:
					lane_shaft_bad += 1
			if float(pd[0]) < PATH_CLEAR:
				if ly < overhead:
					overhead = ly
					overhead_label = "%s at (%s)" % [str(pd[1]), _v(wv)]
			if float(ld[0]) < PATH_CLEAR:
				if ly < lane_overhead:
					lane_overhead = ly
					lane_overhead_label = "%s at (%s)" % [str(ld[1]), _v(wv)]
		print("AUD372_SPIRE_PATH real_all_min=%.4f(%s) real_walk_min=%.4f(%s) real_walk_under1.25=%d real_pillar_min=%.4f(%s) real_pillar_under1.25=%d overhead_lowest_above_base=%.3f(%s)" % [
			all_min, all_label, walk_min, walk_label, walk_bad, shaft_min, shaft_label, shaft_bad, overhead, overhead_label])
		print("AUD372_SPIRE_LANE lane_all_min=%.4f(%s) lane_walk_min=%.4f(%s) lane_walk_under1.25=%d lane_pillar_min=%.4f(%s) lane_pillar_under1.25=%d pillar_verts=%d lane_overhead_lowest_above_base=%.3f(%s)" % [
			lane_all_min, lane_all_label, lane_walk_min, lane_walk_label, lane_walk_bad,
			lane_shaft_min, lane_shaft_label, lane_shaft_bad, pillar_verts, lane_overhead, lane_overhead_label])
		_check(walk_bad == 0 and walk_min >= PATH_CLEAR,
			"every spire vertex in the 0-3 m walking band is at least 1.25 m from the real PATHS centrelines (nearest %.3f m at %s)" % [walk_min, walk_label])
		_check(shaft_bad == 0 and shaft_min >= PATH_CLEAR,
			"the spire pillar and shaft (within 0.62 m of the axis, 0-4.85 m, %d vertices) reach no closer than 1.25 m to the real PATHS centrelines (nearest %.3f m at %s)" % [pillar_verts, shaft_min, shaft_label])
		_check(lane_walk_bad == 0 and lane_walk_min >= PATH_CLEAR,
			"every spire vertex in the 0-3 m walking band is at least 1.25 m from the bowed lane centreline (nearest %.3f m at %s)" % [lane_walk_min, lane_walk_label])
		_check(lane_shaft_bad == 0 and lane_shaft_min >= PATH_CLEAR,
			"the spire pillar and shaft reach no closer than 1.25 m to the bowed lane centreline (nearest %.3f m at %s)" % [lane_shaft_min, lane_shaft_label])
		_check(overhead >= 4.0,
			"all spire geometry within 1.25 m of a real PATHS centreline is overhead, at least %.3f m above the base (%s)" % [overhead, overhead_label])
		_check(lane_overhead >= 4.0,
			"all spire geometry within 1.25 m of the bowed lane centreline is overhead, at least %.3f m above the base (%s)" % [lane_overhead, lane_overhead_label])

	if spire_ok:
		var inside := 0
		var inside_labels := {}
		var near := 1.0e9
		var near_label := ""
		for wv in spire_verts:
			for col: Dictionary in cols:
				var mn: Vector3 = col.mn
				var mx: Vector3 = col.mx
				if wv.x >= mn.x and wv.x <= mx.x and wv.y >= mn.y and wv.y <= mx.y and wv.z >= mn.z and wv.z <= mx.z:
					inside += 1
					inside_labels["%s:%s" % [col.owner, col.kind]] = true
				var d := _point_aabb_dist(wv, mn, mx)
				if d < near:
					near = d
					near_label = "%s:%s" % [col.owner, col.kind]
		print("AUD372_SPIRE_COL inside=%d nearest=%.4f(%s) labels=%s" % [inside, near, near_label, str(inside_labels.keys())])
		_check(inside == 0, "no spire vertex is inside any existing collider box (nearest %.4f m from %s)" % [near, near_label])
		for key in ["VillageStall", "MarketFocal", "MoonMarket", "Curio", "PopPad", "FunPickup", "MeadowSunGate"]:
			var near_k := 1.0e9
			var label_k := ""
			for col: Dictionary in cols:
				if String(col.owner).contains(key):
					for wv in spire_verts:
						var dk := _point_aabb_dist(wv, col.mn, col.mx)
						if dk < near_k:
							near_k = dk
							label_k = "%s:%s" % [col.owner, col.kind]
			if near_k < 1.0e8:
				print("AUD372_SPIRE_KEYCOL %s nearest=%.4f(%s)" % [key, near_k, label_k])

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
	var lantern_pos: Vector3 = lantern.global_position if lantern != null else Vector3(-8.5, 0, 10.5)
	var bell_pos: Vector3 = bell.global_position if bell != null else Vector3(5.3, 2.4, 6.2)
	var stall_centres: Array[Vector3] = []
	for spec: Dictionary in VillageStalls.STALLS:
		var at: Vector2 = spec.at
		stall_centres.append(Vector3(at.x, float(world.height_at(at.x, at.y)) + 1.2, at.y))
	var focal_at := Vector3(6.95, float(world.height_at(6.95, 10.9)) + 2.0, 10.9)
	var moon_market = game.find_child("MoonMarket", true, false) as Node3D
	var moon_pos: Vector3 = moon_market.global_position if moon_market != null else Vector3(11.0, -0.489, 10.0)
	print("AUD372_HUB pickups=%d pads=%d pots=%d puffs=%d finds=%d portals=%d stalls=%d lantern=%s bell=%s moon=%s" % [
		pickups.size(), pads.size(), pots.size(), puffs.size(), finds.size(), portals.size(), stall_centres.size(),
		_v(lantern_pos, 2), _v(bell_pos, 2), _v(moon_pos, 2)])

	var spire_low_verts: Array[Vector3] = []
	if spire_ok:
		for i in spire_verts.size():
			if spire_local[i].y < 3.0:
				spire_low_verts.append(spire_verts[i])
	if spire_ok:
		var pk_min := 1.0e9
		var pk_label := ""
		var pk_low_min := 1.0e9
		var pk_low_label := ""
		for i in pickups.size():
			var p := pickups[i]
			var p3 := p + Vector3(0, 0.45, 0)
			for wv in spire_verts:
				var d := wv.distance_to(p3)
				if d < pk_min:
					pk_min = d
					pk_label = "pickup%d" % i
			for wv in spire_low_verts:
				var d2 := Vector2(wv.x, wv.z).distance_to(Vector2(p.x, p.z))
				if d2 < pk_low_min:
					pk_low_min = d2
					pk_low_label = "pickup%d" % i
		var pad_min := 1.0e9
		var pad_low_i := -1
		var pad_centre_min := 1.0e9
		for i in pads.size():
			var p := pads[i]
			for wv in spire_low_verts:
				var d3 := Vector2(wv.x, wv.z).distance_to(Vector2(p.x, p.z))
				pad_centre_min = minf(pad_centre_min, d3)
				if d3 - PAD_RADIUS < pad_min:
					pad_min = d3 - PAD_RADIUS
					pad_low_i = i
		var find_min := 1.0e9
		var find_label := ""
		for f: Dictionary in finds:
			var fp: Vector3 = f.pos
			for wv in spire_verts:
				var d4 := Vector2(wv.x, wv.z).distance_to(Vector2(fp.x, fp.z))
				if d4 < find_min:
					find_min = d4
					find_label = str(f.name)
		var circ_min := 1.0e9
		var lant_min := 1.0e9
		var bell_min := 1.0e9
		var stall_min := 1.0e9
		var stall_label := ""
		for wv in spire_low_verts:
			circ_min = minf(circ_min, Vector2(wv.x, wv.z).distance_to(STONE_CIRCLE))
			lant_min = minf(lant_min, Vector2(wv.x, wv.z).distance_to(Vector2(lantern_pos.x, lantern_pos.z)))
			bell_min = minf(bell_min, Vector2(wv.x, wv.z).distance_to(Vector2(bell_pos.x, bell_pos.z)))
		for i in stall_centres.size():
			for wv in spire_low_verts:
				var ds := Vector2(wv.x, wv.z).distance_to(Vector2(stall_centres[i].x, stall_centres[i].z))
				if ds < stall_min:
					stall_min = ds
					stall_label = "stall%d" % i
		var focal_min := 1.0e9
		var moon_min := 1.0e9
		for wv in spire_low_verts:
			focal_min = minf(focal_min, Vector2(wv.x, wv.z).distance_to(Vector2(focal_at.x, focal_at.z)))
			moon_min = minf(moon_min, Vector2(wv.x, wv.z).distance_to(Vector2(moon_pos.x, moon_pos.z)))
		print("AUD372_SPIRE_CLEAR pickup_3d=%.3f(%s) pickup_low_h=%.3f(%s) pad_disc_clear=%.3f(centre %.3f, pad%d) find=%.3f(%s) stone_circle=%.3f dark_lantern=%.3f bell=%.3f stall_centre=%.3f(%s) focal=%.3f moon_market=%.3f" % [
			pk_min, pk_label, pk_low_min, pk_low_label, pad_min, pad_centre_min, pad_low_i, find_min, find_label,
			circ_min, lant_min, bell_min, stall_min, stall_label, focal_min, moon_min])
		_check(pk_min > PICKUP_R, "the spire keeps clear of every pickup (nearest 3D %.2f m to %s, low-band horizontal %.2f m)" % [pk_min, pk_label, pk_low_min])
		_check(pad_min > 0.05, "the spire keeps clear of every pad disc in the walking band (nearest %.3f m beyond the 0.66 m radius, pad%d)" % [pad_min, pad_low_i])
		_check(find_min > 1.0, "the spire keeps clear of every find including MarketFoundDrop (nearest %.2f m to %s)" % [find_min, find_label])
		_check(circ_min > STONE_RADIUS, "the spire keeps clear of the stone circle (%.2f m from its centre)" % circ_min)
		_check(lant_min > 1.5, "the spire keeps clear of the dark lantern (%.2f m)" % lant_min)
		_check(bell_min > 1.5, "the spire keeps clear of the market bell (%.2f m)" % bell_min)

	# ---- 4. Bodies, area, light, ZapTarget, script, shadow ---------------------
	# 627c: the spire half of this check used to read "MarketLanternSpire adds no
	# collider, Area3D, ZapTarget, light or script" and demanded zero
	# CollisionShape3D under the spire. It was written in piece 372 when the
	# spire had none; piece 541 added the camera occluder (layer 128) and 627b
	# the play footprint (layer 1, r 0.480, h 0.460), so the old demand can
	# never pass again. Re-pinned to today's intent: exactly two bodies under
	# the spire, the play footprint on layer 1 (cylinder r 0.480, h 0.460, axis
	# up, base on the ground at the spire's own origin, centred on its axis)
	# and the camera occluder on layer 128, and no other body, Area3D,
	# ZapTarget, light or script. MarketSpiceJars keeps the old wording.
	for nm in ["MarketLanternSpire", "MarketSpiceJars"]:
		var node: Node = world.find_child(nm, false, false)
		if node == null:
			continue
		var bodies: int = node.find_children("*", "CollisionShape3D", true, false).size()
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
		print("AUD372_NEW %s bodies=%d areas=%d zaps=%d lights=%d scripts=%d geoms=%d no_shadow=%s" % [
			nm, bodies, areas, zaps, lights, scripts, geoms.size(), str(no_shadow)])
		if nm == "MarketLanternSpire":
			# 627c: count shapes per layer and check the two bodies the spire carries today.
			var shapes: Array = node.find_children("*", "CollisionShape3D", true, false)
			var per_layer: Dictionary = {}
			var body_set: Dictionary = {}
			var play_ok := false
			var cam_ok := false
			var play_desc := "none"
			var cam_desc := "none"
			var spire_origin: Vector3 = (node as Node3D).global_position
			for sc in shapes:
				var cs := sc as CollisionShape3D
				var par: Node = cs.get_parent()
				if not (par is StaticBody3D) or cs.shape == null:
					continue
				var body := par as StaticBody3D
				body_set[body] = true
				per_layer[body.collision_layer] = int(per_layer.get(body.collision_layer, 0)) + 1
				if body.get_script() != null:
					continue
				if body.collision_layer == 1 and body.collision_mask == 0 and cs.shape is CylinderShape3D:
					var cyl := cs.shape as CylinderShape3D
					var up: Vector3 = cs.global_transform.basis.y.normalized()
					var bottom_gap: float = cs.global_position.y - cyl.height * 0.5 - spire_origin.y
					var axis_xy: float = Vector2(cs.global_position.x - spire_origin.x, cs.global_position.z - spire_origin.z).length()
					play_desc = "%s %s r=%.3f h=%.3f centre=%s bottom_gap=%.4f axis_xy=%.4f up_dot=%.4f" % [
						body.name, cs.shape.get_class(), cyl.radius, cyl.height, _v(cs.global_position), bottom_gap, axis_xy, up.dot(Vector3.UP)]
					play_ok = absf(cyl.radius - 0.480) <= 0.0005 and absf(cyl.height - 0.460) <= 0.0005 and absf(bottom_gap) <= 0.005 and axis_xy <= 0.005 and up.dot(Vector3.UP) >= 0.9999
				elif body.collision_layer == 128 and body.collision_mask == 0 and not (cs.shape is CylinderShape3D):
					cam_desc = "%s %s" % [body.name, cs.shape.get_class()]
					cam_ok = true
			var l1: int = int(per_layer.get(1, 0))
			var l128: int = int(per_layer.get(128, 0))
			var other_layers := 0
			for k in per_layer:
				if int(k) != 1 and int(k) != 128:
					other_layers += int(per_layer[k])
			print("AUD372_SPIRE_BODIES shapes=%d bodies=%d layer1_shapes=%d layer128_shapes=%d other_layer_shapes=%d play=[%s] cam=[%s] areas=%d zaps=%d lights=%d scripts=%d" % [
				shapes.size(), body_set.size(), l1, l128, other_layers, play_desc, cam_desc, areas, zaps, lights, scripts])
			_check(shapes.size() == 2 and body_set.size() == 2 and l1 == 1 and l128 == 1 and other_layers == 0 and play_ok and cam_ok and areas == 0 and zaps == 0 and lights == 0 and scripts == 0,
				"MarketLanternSpire has exactly two bodies: one play footprint on layer 1 (cylinder r 0.480, h 0.460, base on the ground) and one camera occluder on layer 128, and no other body, Area3D, ZapTarget, light or script")
		else:
			_check(bodies == 0 and areas == 0 and zaps == 0 and lights == 0 and scripts == 0,
				"%s adds no collider, Area3D, ZapTarget, light or script" % nm)
		_check(not geoms.is_empty() and no_shadow, "%s geometry casts no shadow (%d nodes)" % [nm, geoms.size()])

	# ---- 5. Spice jar family, fixed spots and RNG seed ------------------------
	var jar_verts: Array[Vector3] = []
	var jar_foot := 0.0
	var jar_top := -1.0e9
	var jar_bottom := 1.0e9
	var jars_ok := false
	if jars != null and jars.multimesh != null and jars.multimesh.mesh != null:
		var mm := jars.multimesh
		_check(mm.instance_count == SPOTS.size(), "MarketSpiceJars has %d instances (got %d)" % [SPOTS.size(), mm.instance_count])
		_check(mm.mesh.get_surface_count() == 1, "market-spice-jar.glb has one surface")
		_check(not mm.use_colors, "MarketSpiceJars takes its colours from vertex colours")
		_check(jars.material_override is StandardMaterial3D, "MarketSpiceJars uses the runtime vertex-colour material")
		if jars.material_override is StandardMaterial3D:
			var jmat := jars.material_override as StandardMaterial3D
			_check(jmat.vertex_color_use_as_albedo and absf(jmat.roughness - 0.88) < 0.001,
				"jar material reads vertex colours as albedo at roughness 0.88")
		var dm := mm.mesh
		var dcols = dm.surface_get_arrays(0)[Mesh.ARRAY_COLOR]
		_check(dcols != null and dcols.size() > 0, "market-spice-jar.glb carries vertex colours")
		var dverts: PackedVector3Array = dm.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		for v in dverts:
			jar_verts.append(v)
			jar_foot = maxf(jar_foot, Vector2(v.x, v.z).length())
			jar_top = maxf(jar_top, v.y)
			jar_bottom = minf(jar_bottom, v.y)
		print("AUD372_JAR_MESH verts=%d foot_radius=%.3f height=%.3f bottom_y=%.3f" % [dverts.size(), jar_foot, jar_top, jar_bottom])
		jars_ok = true
		var matches := 0
		var path_min := 1.0e9
		var path_min_i := -1
		var path_bad := 0
		var lane_min := 1.0e9
		var lane_min_i := -1
		var lane_bad := 0
		var pad_min := 1.0e9
		var pad_min_i := -1
		var pick_min := 1.0e9
		var pick_min_i := -1
		var find_min2 := 1.0e9
		var find_min2_i := -1
		var col_min := 1.0e9
		var col_min_i := -1
		var col_min_label := "none"
		var col_hits := 0
		var vo_inside := 0
		var vo_labels := {}
		var hub_min := 1.0e9
		var hub_label := ""
		var ground_max := 0.0
		var bottom_gap_min := 1.0e9
		var bottom_gap_max := -1.0e9
		var rng_good := RandomNumberGenerator.new()
		rng_good.seed = SPICE_SEED
		var rng_wrong := RandomNumberGenerator.new()
		rng_wrong.seed = SPICE_SEED
		var seed_ok := 0
		var seed_worst := 0.0
		var wrong_ok := 0
		var wrong_worst := 0.0
		for i in mm.instance_count:
			var xf := mm.get_instance_transform(i)
			var px := xf.origin.x
			var pz := xf.origin.z
			var sc := xf.basis.get_scale().x
			var foot := jar_foot * sc
			if i < SPOTS.size():
				var spot: Array = SPOTS[i]
				if Vector2(px - float(spot[0]), pz - float(spot[1])).length() < 0.01 and absf(sc - float(spot[2])) < 0.001:
					matches += 1
				# RNG seed test: the runtime draws yaw first, then the Y scale.
				var yaw_g: float = rng_good.randf() * TAU
				var ysf_g: float = rng_good.randf_range(0.92, 1.08)
				var basis_g := Basis(Vector3.UP, yaw_g).scaled(Vector3(sc, sc * ysf_g, sc))
				var origin_g := Vector3(float(spot[0]), float(world.height_at(float(spot[0]), float(spot[1]))) - 0.02, float(spot[1]))
				var err_g := maxf(_max_basis_diff(xf.basis, basis_g), xf.origin.distance_to(origin_g))
				seed_worst = maxf(seed_worst, err_g)
				if err_g < 0.0005:
					seed_ok += 1
				# Wrong draw order: Y scale first, then yaw.
				var ysf_w: float = rng_wrong.randf_range(0.92, 1.08)
				var yaw_w: float = rng_wrong.randf() * TAU
				var basis_w := Basis(Vector3.UP, yaw_w).scaled(Vector3(sc, sc * ysf_w, sc))
				var err_w := maxf(_max_basis_diff(xf.basis, basis_w), xf.origin.distance_to(origin_g))
				wrong_worst = maxf(wrong_worst, err_w)
				if err_w < 0.0005:
					wrong_ok += 1
			var pd := _path_dist(px, pz)
			var edge: float = float(pd[0]) - foot
			if edge < path_min:
				path_min = edge
				path_min_i = i
			if edge < PATH_CLEAR:
				path_bad += 1
			var ld := _lane_dist(px, pz)
			var ledge: float = float(ld[0]) - foot
			if ledge < lane_min:
				lane_min = ledge
				lane_min_i = i
			if ledge < PATH_CLEAR:
				lane_bad += 1
			for p in pads:
				var bed: float = Vector2(px, pz).distance_to(Vector2(p.x, p.z)) - foot - PAD_BED
				if bed < pad_min:
					pad_min = bed
					pad_min_i = i
			for j in pickups.size():
				var pk_clear: float = Vector2(px, pz).distance_to(Vector2(pickups[j].x, pickups[j].z)) - foot - PICKUP_R
				if pk_clear < pick_min:
					pick_min = pk_clear
					pick_min_i = j
			for j in finds.size():
				var fp: Vector3 = finds[j].pos
				var fd: float = Vector2(px, pz).distance_to(Vector2(fp.x, fp.z)) - foot
				if fd < find_min2:
					find_min2 = fd
					find_min2_i = j
			for col: Dictionary in cols:
				var dc: float = _jar_col_gap(px, pz, foot, xf.origin.y, xf.origin.y + jar_top * sc, col)
				if dc < col_min:
					col_min = dc
					col_min_i = i
					col_min_label = "%s:%s @ %s" % [col.owner, col.kind, String(col.path).replace("/root/SunbeamMeadow/", "")]
				if dc < 0.08:
					print("AUD372_JAR_NEAR i=%d gap=%.4f owner=%s kind=%s layer=%d path=%s shape_at=%s mn=(%.4f,%.4f,%.4f) mx=(%.4f,%.4f,%.4f)" % [
						i, dc, col.owner, col.kind, int(col.layer), String(col.path), _v(col.at, 4), col.mn.x, col.mn.y, col.mn.z, col.mx.x, col.mx.y, col.mx.z])
				if dc < 0.0 and xf.origin.y < col.mx.y and xf.origin.y + jar_top * sc > col.mn.y:
					col_hits += 1
					print("AUD372_JAR_COL i=%d pos=(%.2f,%.2f) scale=%.2f owner=%s mn=(%.2f,%.2f,%.2f) mx=(%.2f,%.2f,%.2f) gap=%.3f" % [
						i, px, pz, sc, col.owner, col.mn.x, col.mn.y, col.mn.z, col.mx.x, col.mx.y, col.mx.z, dc])
			# Actual jar vertices against every collider shape.
			for v in jar_verts:
				var wv: Vector3 = xf * v
				for col: Dictionary in cols:
					if _point_inside_col(wv, col):
						vo_inside += 1
						vo_labels["%s:%s" % [col.owner, col.kind]] = true
			var d_lantern := Vector2(px, pz).distance_to(Vector2(lantern_pos.x, lantern_pos.z)) - foot
			var d_circle := Vector2(px, pz).distance_to(STONE_CIRCLE) - STONE_RADIUS - foot
			var d_spawn := Vector2(px, pz).distance_to(HUB_ARRIVAL) - foot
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
			var gx: float = float(world.height_at(px, pz))
			ground_max = maxf(ground_max, absf(xf.origin.y - (gx - 0.02)))
			var bgap: float = (xf.origin.y + jar_bottom * sc) - gx
			bottom_gap_min = minf(bottom_gap_min, bgap)
			bottom_gap_max = maxf(bottom_gap_max, bgap)
		print("AUD372_RNG seed=0x%x yaw_first=%d/%d max_err=%.6f wrong_order=%d/%d min_wrong_err=%.4f" % [
			SPICE_SEED, seed_ok, SPOTS.size(), seed_worst, wrong_ok, SPOTS.size(), wrong_worst])
		print("AUD372_JAR_NEAREST gap=%.4f i=%d %s" % [col_min, col_min_i, col_min_label])
		print("AUD372_JAR placed=%d path_min=%.3f(i%d) path_under1.25=%d lane_min=%.3f(i%d) lane_under1.25=%d pad_bed_min=%.3f(i%d) pickup_min=%.3f(i%d) find_min=%.3f(i%d) collider_foot_min=%.3f(i%d) collider_hits=%d jar_verts_inside=%d labels=%s hub_min=%.3f(%s) y_err_max=%.4f bottom_gap=[%.4f..%.4f]" % [
			matches, path_min, path_min_i, path_bad, lane_min, lane_min_i, lane_bad, pad_min, pad_min_i, pick_min, pick_min_i,
			find_min2, find_min2_i, col_min, col_min_i, col_hits, vo_inside, str(vo_labels.keys()), hub_min, hub_label,
			ground_max, bottom_gap_min, bottom_gap_max])
		_check(matches == SPOTS.size(), "all %d jars stand at their fixed spots and scales (%d matched)" % [SPOTS.size(), matches])
		_check(seed_ok == SPOTS.size(), "seed 0x3721 with yaw-then-Y-scale draw order reproduces all %d MultiMesh transforms (%d matched, worst basis/origin error %.6f)" % [SPOTS.size(), seed_ok, seed_worst])
		_check(wrong_ok == 0, "the reverse Y-scale-then-yaw draw order does not reproduce the transforms (%d/%d matched, closest error %.4f)" % [wrong_ok, SPOTS.size(), wrong_worst])
		_check(path_bad == 0 and path_min >= PATH_CLEAR, "every jar footprint is at least 1.25 m from the real PATHS centrelines (nearest edge %.2f m, instance %d)" % [path_min, path_min_i])
		_check(lane_bad == 0 and lane_min >= PATH_CLEAR, "every jar footprint is at least 1.25 m from the bowed lane centreline (nearest edge %.2f m, instance %d)" % [lane_min, lane_min_i])
		_check(pad_min > 0.0, "every jar is outside every 1.6 m pad bed (nearest gap %.2f m, instance %d)" % [pad_min, pad_min_i])
		_check(pick_min > 0.0 and find_min2 > 0.0, "every jar clears every pickup and find (pickup %.2f m at instance %d, find %.2f m at instance %d)" % [pick_min, pick_min_i, find_min2, find_min2_i])
		_check(col_hits == 0 and vo_inside == 0 and col_min >= 0.0, "no jar overlaps or puts a vertex inside any collider box (nearest footprint gap %.2f m at instance %d, %d vertices inside)" % [col_min, col_min_i, vo_inside])
		_check(hub_min > 0.0, "no jar overlaps the dark lantern, stone circle, bell, portal, spawn, pot or puff (nearest %.2f m to %s)" % [hub_min, hub_label])
		_check(ground_max < 0.0005, "every jar is placed at height_at - 0.02 (max error %.5f m)" % ground_max)
		_check(bottom_gap_min > -0.06 and bottom_gap_max < 0.02, "every jar base meets the terrain (bottom gap %.4f..%.4f m)" % [bottom_gap_min, bottom_gap_max])

	# ---- 6. Arrival view: framing and occlusion -------------------------------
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
	print("AUD372_CAM arrival_path=%s cam=%s child=%s" % [str(ARRIVAL), _v(cam.global_position), _v(explorer.global_position)])
	if spire_ok:
		var sx0 := 1.0e9
		var sx1 := -1.0e9
		var sy0 := 1.0e9
		var sy1 := -1.0e9
		var in_frustum := 0
		for wv in spire_verts:
			if cam.is_position_in_frustum(wv):
				in_frustum += 1
			var sp := cam.unproject_position(wv)
			sx0 = minf(sx0, sp.x)
			sx1 = maxf(sx1, sp.x)
			sy0 = minf(sy0, sp.y)
			sy1 = maxf(sy1, sp.y)
		print("AUD372_FRAME spire_verts_in_frustum=%d/%d screen=[%.1f..%.1f]x[%.1f..%.1f] cover_w=%.3f cover_h=%.3f" % [
			in_frustum, spire_verts.size(), sx0, sx1, sy0, sy1, (sx1 - sx0) / WIDTH, (sy1 - sy0) / HEIGHT])
		_check(in_frustum == spire_verts.size(), "every spire vertex is inside the arrival camera frustum (%d/%d)" % [in_frustum, spire_verts.size()])
		_check(sx0 > 2.0 and sx1 < WIDTH - 2.0 and sy0 > 2.0 and sy1 < HEIGHT - 2.0,
			"the whole spire sits inside the arrival frame (x %.0f..%.0f, y %.0f..%.0f of %dx%d)" % [sx0, sx1, sy0, sy1, WIDTH, HEIGHT])
		_check((sx1 - sx0) / WIDTH >= 0.05 and (sy1 - sy0) / HEIGHT >= 0.20,
			"the spire reads as a tall shape in the arrival frame (%.0f%% wide, %.0f%% tall)" % [(sx1 - sx0) / WIDTH * 100.0, (sy1 - sy0) / HEIGHT * 100.0])

	# Occlusion targets from both arrival cameras.
	var targets: Array = []
	targets.append(["dark_lantern", Vector3(lantern_pos.x, lantern_pos.y + 0.8, lantern_pos.z)])
	targets.append(["stone_circle_centre", Vector3(STONE_CIRCLE.x, float(world.height_at(STONE_CIRCLE.x, STONE_CIRCLE.y)) + 1.4, STONE_CIRCLE.y)])
	targets.append(["market_bell", bell_pos + Vector3(0, 0.1, 0)])
	for f: Dictionary in finds:
		var fp: Vector3 = f.pos
		targets.append(["find_" + str(f.name), Vector3(fp.x, fp.y + 0.5, fp.z)])
	for i in portals.size():
		targets.append(["portal%d" % i, portals[i] + Vector3(0, 2.2, 0)])
	for i in pads.size():
		targets.append(["pad%d" % i, pads[i] + Vector3(0, 0.5, 0)])
	for i in pickups.size():
		targets.append(["pickup%d" % i, pickups[i] + Vector3(0, 0.45, 0)])
	for i in stall_centres.size():
		targets.append(["stall%d" % i, stall_centres[i]])
	targets.append(["focal_canopy", focal_at])
	targets.append(["moon_market", moon_pos + Vector3(0, 1.5, 0)])
	targets.append(["sun_gate_centre", Vector3(0.55, float(world.height_at(0.55, 14.2)) + 4.0, 14.2)])
	# 641b: the trunk moved from (0, 5.4) to (-8, -5) (MeadowWorld.STAR_TREE_X/Z).
	targets.append(["star_tree_trunk", Vector3(MeadowWorld.STAR_TREE_X, float(world.height_at(MeadowWorld.STAR_TREE_X, MeadowWorld.STAR_TREE_Z)) + 2.0, MeadowWorld.STAR_TREE_Z)])
	for i in LANE.size():
		targets.append(["lane%d" % i, Vector3(LANE[i].x, float(world.height_at(LANE[i].x, LANE[i].y)) + 0.15, LANE[i].y)])
	for wp in [[1.1, 11.0], [1.8, 14.0], [0.8, 17.0], [0.0, 8.0], [0.0, 5.0]]:
		targets.append(["hub_way_z%d" % int(wp[1]), Vector3(float(wp[0]), float(world.height_at(float(wp[0]), float(wp[1]))) + 0.15, float(wp[1]))])

	var blocked: Array = []
	var blocked_pickups := 0
	var blocked_names: Array = []
	var cam_arr := cam.global_position
	for t: Array in targets:
		var nm: String = str(t[0])
		var tp: Vector3 = t[1]
		var hits := 0
		if spire_ok:
			hits = _tri_count_block(cam_arr, tp, spire_tris)
		if hits > 0:
			blocked.append("%s(%d)" % [nm, hits])
			blocked_names.append(nm)
			if nm.begins_with("pickup"):
				blocked_pickups += 1
		if nm in ["dark_lantern", "stone_circle_centre", "market_bell", "focal_canopy", "moon_market", "sun_gate_centre", "star_tree_trunk"] or nm.begins_with("find_") or nm.begins_with("stall"):
			_check(hits == 0, "the spire does not hide or block %s from the PATH5 arrival camera (hits=%d)" % [nm, hits])
		if nm.begins_with("pad") or nm.begins_with("portal") or nm.begins_with("lane") or nm.begins_with("hub_way"):
			_check(hits == 0, "the spire does not hide or block %s from the PATH5 arrival camera (hits=%d)" % [nm, hits])
	print("AUD372_OCCLUSION_ARRIVAL targets=%d blocked=%d blocked_pickups=%d list=%s" % [targets.size(), blocked.size(), blocked_pickups, str(blocked)])
	print("AUD372_OCCLUSION_ARRIVAL_EXPECTED hidden=%s measured_now=%s" % [str(ARRIVAL_HIDDEN_PICKUPS), str(blocked_names)])
	blocked_names.sort()
	var measured_hidden: Array = ARRIVAL_HIDDEN_PICKUPS.duplicate()
	measured_hidden.sort()
	_check(blocked_names == measured_hidden and blocked_pickups == ARRIVAL_HIDDEN_PICKUPS.size(),
		"the PATH5 arrival camera loses only the measured pickups behind the spire (measured %s, got %s)" % [str(ARRIVAL_HIDDEN_PICKUPS), str(blocked_names)])

	# Second camera: the real hub arrival stand (0, 30).
	var hub_g: float = float(island._ground_at(HUB_ARRIVAL.x, HUB_ARRIVAL.y))
	var look_hub := Vector3(0.55, float(island._ground_at(0.55, 12.0)) + 5.6, 12.0)
	explorer.global_position = Vector3(HUB_ARRIVAL.x, hub_g + 0.12, HUB_ARRIVAL.y)
	explorer.velocity = Vector3.ZERO
	_aim_at(look_hub)
	await _seconds(0.8)
	explorer.camera.make_current()
	await _frames(12)
	var hub_cam: Camera3D = explorer.camera
	var blocked_hub: Array = []
	var blocked_hub_pickups := 0
	for t: Array in targets:
		var nm: String = str(t[0])
		var tp: Vector3 = t[1]
		var hits := 0
		if spire_ok:
			hits = _tri_count_block(hub_cam.global_position, tp, spire_tris)
		if hits > 0:
			blocked_hub.append("%s(%d)" % [nm, hits])
			if nm.begins_with("pickup"):
				blocked_hub_pickups += 1
	print("AUD372_OCCLUSION_HUB cam=%s targets=%d blocked=%d blocked_pickups=%d list=%s" % [
		_v(hub_cam.global_position), targets.size(), blocked_hub.size(), blocked_hub_pickups, str(blocked_hub)])
	_check(blocked_hub.is_empty(), "the spire does not hide any hub or market target from the hub arrival camera (0,30): %d of %d blocked" % [blocked_hub.size(), targets.size()])
	_check(blocked_hub_pickups == 0, "the spire does not hide any pickup from the hub arrival camera (0,30)")

	# ---- 7. Real input walks the bowed lane from entry to canopy end ---------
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
	var walk_frames := 0
	var reached := false
	for i in 1800:
		await physics_frame
		var pos := explorer.global_position
		samples.append(pos)
		walk_frames += 1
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
	var path_worst := 0.0
	var solid_inside := 0
	var pickup_trigger := 0
	var spire_low_worst := 1.0e9
	var spire_axis_worst := 1.0e9
	for si in samples.size():
		var sp := samples[si]
		var ld := _lane_dist(sp.x, sp.z)
		if float(ld[0]) > lane_worst:
			lane_worst = float(ld[0])
			lane_worst_i = si
		var pd := _path_dist(sp.x, sp.z)
		path_worst = maxf(path_worst, float(pd[0]))
		spire_axis_worst = minf(spire_axis_worst, Vector2(sp.x, sp.z).distance_to(Vector2(SPIRE_AT.x, SPIRE_AT.z)))
		for wv in spire_low_verts:
			spire_low_worst = minf(spire_low_worst, Vector2(sp.x, sp.z).distance_to(Vector2(wv.x, wv.z)))
		for col: Dictionary in cols:
			if sp.x > col.mn.x + 0.02 and sp.x < col.mx.x - 0.02 and sp.z > col.mn.z + 0.02 and sp.z < col.mx.z - 0.02 and sp.y > col.mn.y and sp.y + 0.9 < col.mx.y:
				if int(col.layer) & 1:
					solid_inside += 1
				elif int(col.layer) & 2:
					pickup_trigger += 1
	print("AUD372_WALK start=%s end=%s frames=%d reached_end=%s lane_worst=%.3f(sample %d) path_worst=%.3f solid_inside=%d pickup_trigger_samples=%d spire_axis_min=%.3f spire_low_min=%.3f end_ground_gap=%.3f" % [
		_v(samples[0], 2), _v(end_pos, 2), walk_frames, str(reached), lane_worst, lane_worst_i, path_worst,
		solid_inside, pickup_trigger, spire_axis_worst, spire_low_worst,
		end_pos.y - float(world.height_at(end_pos.x, end_pos.z))])
	_check(reached and Vector2(end_pos.x, end_pos.z).distance_to(WALK_WP[WALK_WP.size() - 1]) < 0.8,
		"holding forward with steering walks the child up the bowed lane from entry to the canopy end (%s -> %s)" % [str(WALK_WP[0]), _v(end_pos, 2)])
	_check(lane_worst <= 0.8, "every walk sample stays within 0.8 m of the bowed lane centreline (worst %.3f m at sample %d)" % [lane_worst, lane_worst_i])
	_check(solid_inside == 0, "the walk enters no solid collider box at any sample (%d solid hits)" % solid_inside)
	_check(spire_low_worst > PATH_CLEAR, "the real walk never comes closer than 1.25 m to the spire's 0-3 m geometry (nearest %.3f m)" % spire_low_worst)

	print("AUD372_CHECK_DONE spire_ok=%s jars_ok=%s path_clear=%.2f colliders=%d pickups=%d pads=%d finds=%d portals=%d checks=%d errors=%d" % [
		str(spire_ok), str(jars_ok), PATH_CLEAR, cols.size(), pickups.size(), pads.size(), finds.size(), portals.size(), checks, errors])
	_complete()
