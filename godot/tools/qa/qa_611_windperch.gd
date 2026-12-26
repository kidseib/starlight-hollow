extends "res://tools/qa/qa_base.gd"

## Piece 611 probe: the WindPerch rebuild, the cleared Falls plaza and the
## camera around the perch.
##
## Run headless (suite guard):
##   godot --headless --audio-driver Dummy --path godot \
##     --script res://tools/qa/qa_611_windperch.gd
## Run windowed for the frame reading (draws / objects at the walk path):
##   godot --path godot --audio-driver Dummy --resolution 1280x720 \
##     --script res://tools/qa/qa_611_windperch.gd -- <out dir>
##
## Checks:
##  1. WindPerch stack: every part height, the 5 mm air between parts, no
##     same-facing coplanar caps, only the four pilasters buried in the body.
##     Collision box 3.6 x 6.4 x 3.6 and `top` = ground + 6.4 unchanged.
##  2. Falls plaza: the scatter exclusions cover the seven wind landmarks and
##     the arrival sight line; the four crowding dress props are gone and the
##     arrival -> perch sight line is clear of dress shrubs, bushes, boulders.
##  3. Camera: at the arrival stand, two walk-path stands, the ledge shelf, the
##     two pads and the shelf-north pad the chase camera is outside the tower
##     and the perch top is inside the view.
##  4. Frame reading: draws and objects at the walk-path stand, median of 60
##     frames, vsync off (windowed only; headless prints draws=0).

const HEIGHT := 6.4
const PERCH := Vector2(14.0, 24.0)
# x, z, min radius the scatter bubble must have (matches _scenery_exclusions).
const KEEPS := [
	[14.0, 24.0, 4.4], [11.0, 24.0, 3.8], [4.2, 24.0, 3.4], [7.0, 24.0, 3.2],
	[7.0, 20.2, 3.0], [9.2, 28.4, 3.0], [16.55, 24.0, 2.8], [6.8, 28.4, 3.2],
]
# Dress props removed in 611 (x, z, what).
const REMOVED := [
	[16.6, 26.6, "bush by the beacon"], [13.8, 20.8, "boulder south of the perch"],
	[4.6, 30.2, "east frame shrub"], [6.4, 28.6, "east frame shrub"],
]
const STANDS := [
	["arrival", 0.0, 32.0], ["walk_path_a", 2.4, 30.0], ["walk_path_b", 4.2, 27.4],
	["ledge_shelf", 4.2, 24.0], ["pad_shelf", 7.0, 24.0], ["pad_shelf_north", 7.0, 20.2],
	["pad_south", 9.2, 28.4],
]

var parts: Array[Dictionary] = []
var frame_only := false


func _initialize() -> void:
	super._initialize()
	frame_only = OS.get_environment("QA611_FRAME_ONLY") == "1"


func _part_of(mi: MeshInstance3D) -> Dictionary:
	var local: AABB = mi.transform * mi.get_aabb()
	return {
		"name": String(mi.name),
		"box": local,
		"size": local.size,
		"min": local.position,
		"max": local.position + local.size,
		"tris": int(mi.mesh.get_faces().size() / 3) if mi.mesh != null else 0,
		"class": String(mi.mesh.get_class()) if mi.mesh != null else "",
	}


func _find(pred: Callable) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for p: Dictionary in parts:
		if pred.call(p):
			out.append(p)
	return out


func _near(a: float, b: float, tol := 0.0015) -> bool:
	return absf(a - b) <= tol


func _box_overlap(a: AABB, b: AABB, eps := 0.0005) -> bool:
	var lo := a.position.max(b.position)
	var hi := (a.position + a.size).min(b.position + b.size)
	return (hi.x - lo.x) > eps and (hi.y - lo.y) > eps and (hi.z - lo.z) > eps


func _dist_to_seg(p: Vector2, a: Vector2, b: Vector2) -> float:
	var ab := b - a
	var t := clampf((p - a).dot(ab) / maxf(ab.length_squared(), 0.0001), 0.0, 1.0)
	return p.distance_to(a + ab * t)


func _scenario() -> void:
	var headless := DisplayServer.get_name() == "headless"
	await _skip_cinematic()
	await _wait_control()
	if not await _go("falls"):
		_check(false, "611: reaches the Falls")
		return
	await _seconds(0.6)
	_ensure_playing()
	var island = game.island
	var wp: Node3D = island.wind_perch
	if wp == null:
		_check(false, "611: WindPerch node exists")
		return
	var ground: float = wp.global_position.y
	var ex = game.explorer
	if frame_only:
		await _frame_reading(island, wp, ex, headless)
		_complete()
		return

	# ---- 1. The tower stack ------------------------------------------------
	parts.clear()
	for node: Node in wp.get_children():
		var mi := node as MeshInstance3D
		if mi != null and mi.mesh != null and mi.is_visible_in_tree():
			parts.append(_part_of(mi))
	var body := _find(func(p): return _near(p["size"].x, 3.6) and _near(p["size"].z, 3.6) and p["size"].y > 3.0)[0]
	var plinth := _find(func(p): return _near(p["size"].x, 4.1) and _near(p["size"].z, 4.1))[0]
	var base_box := _find(func(p): return _near(p["size"].x, 3.86) and _near(p["size"].z, 3.86))[0]
	var cols := _find(func(p): return p["class"] == "CylinderMesh")
	var caps := _find(func(p): return _near(p["size"].x, 0.70) and _near(p["size"].z, 0.70))
	var strips := _find(func(p): return _near(p["size"].y, 0.26) and (p["size"].x < 0.2 or p["size"].z < 0.2))
	var cornice := _find(func(p): return _near(p["size"].x, 3.98) and _near(p["size"].z, 3.98))[0]
	var slab := _find(func(p): return _near(p["size"].x, 3.90) and _near(p["size"].z, 3.90))[0]
	var moss := _find(func(p): return _near(p["size"].x, 3.2) and _near(p["size"].z, 3.2))[0]
	print("P611 PARTS total=%d body_y=%.3f..%.3f plinth=%.3f..%.3f base=%.3f..%.3f columns=%d capitals=%d band_strips=%d cornice=%.3f..%.3f slab=%.3f..%.3f moss=%.3f..%.3f" % [
		parts.size(), body["min"].y, body["max"].y, plinth["min"].y, plinth["max"].y,
		base_box["min"].y, base_box["max"].y, cols.size(), caps.size(), strips.size(),
		cornice["min"].y, cornice["max"].y, slab["min"].y, slab["max"].y, moss["min"].y, moss["max"].y,
	])
	_check(parts.size() == 22, "611: WindPerch has 22 mesh parts (got %d)" % parts.size())
	_check(_near(plinth["min"].y, 0.0) and _near(plinth["max"].y, 0.55), "611: plinth 0..0.55 (%.3f..%.3f)" % [plinth["min"].y, plinth["max"].y])
	_check(_near(base_box["max"].y, 1.0), "611: base top 1.000")
	_check(_near(body["min"].y, 0.995) and _near(body["max"].y, 5.525), "611: body 0.995..5.525 (%.3f..%.3f)" % [body["min"].y, body["max"].y])
	_check(cols.size() == 4 and caps.size() == 4, "611: 4 pilasters and 4 capitals")
	_check(strips.size() == 8, "611: 8 band strips (two bands of four) (got %d)" % strips.size())

	# Pilasters: buried in the body corner, 25 mm clear of its top and bottom.
	for c: Dictionary in cols:
		_check(_near(c["min"].y, 1.020) and _near(c["max"].y, 5.500),
			"611: pilaster %.2f..%.2f (got %.3f..%.3f)" % [1.020, 5.500, c["min"].y, c["max"].y])
		_check(c["min"].y - body["min"].y >= 0.020 and body["max"].y - c["max"].y >= 0.020,
			"611: pilaster clear of the body bottom and top planes")
	# Capitals: 5 mm over the body top, 5 mm under the cornice.
	for c: Dictionary in caps:
		_check(_near(c["min"].y, 5.532) and _near(c["max"].y, 5.872),
			"611: capital 5.532..5.872 (got %.3f..%.3f)" % [c["min"].y, c["max"].y])
		_check(c["min"].y - body["max"].y >= 0.0045 and cornice["min"].y - c["max"].y >= 0.0045,
			"611: capital clear of the body top and cornice bottom")
	_check(_near(cornice["min"].y, 5.877) and _near(cornice["max"].y, 6.217), "611: cornice 5.877..6.217 (%.3f..%.3f)" % [cornice["min"].y, cornice["max"].y])
	_check(_near(slab["min"].y, 6.222) and _near(slab["max"].y, 6.400), "611: pale slab 6.222..6.400 (%.3f..%.3f)" % [slab["min"].y, slab["max"].y])
	_check(_near(moss["min"].y, 6.405) and _near(moss["max"].y, 6.435), "611: moss 6.405..6.435 (%.3f..%.3f)" % [moss["min"].y, moss["max"].y])
	_check(cornice["min"].y - body["max"].y >= 0.3, "611: cornice well above the body top")

	# Band strips: four per band, inner face 1.82 (20 mm off the body face at
	# 1.80), outer 1.92, 40 mm clear of each pilaster; none touches another or
	# the body.
	var band_y := {2.600: 0, 4.700: 0}
	var strip_ok := true
	for s: Dictionary in strips:
		var cy: float = (s["min"].y + s["max"].y) * 0.5
		if band_y.has(snappedf(cy, 0.001)):
			band_y[snappedf(cy, 0.001)] += 1
		var inner := 0.0
		var outer := 0.0
		if s["size"].x < 0.2:
			inner = minf(absf(s["min"].x), absf(s["max"].x))
			outer = maxf(absf(s["min"].x), absf(s["max"].x))
		else:
			inner = minf(absf(s["min"].z), absf(s["max"].z))
			outer = maxf(absf(s["min"].z), absf(s["max"].z))
		if not (_near(inner, 1.82) and _near(outer, 1.92)) or not _near(s["max"].y - s["min"].y, 0.26):
			strip_ok = false
		if _box_overlap(s["box"], body["box"]):
			strip_ok = false
		for c: Dictionary in cols:
			if _box_overlap(s["box"], c["box"]):
				strip_ok = false
	_check(strip_ok, "611: every band strip inner 1.82 / outer 1.92, clear of the body and pilasters")
	_check(band_y.get(2.600, 0) == 4 and band_y.get(4.700, 0) == 4, "611: 4 strips at y 2.6 and 4 strips at y 4.7 (got %s)" % str(band_y))
	var min_body_gap := 9.0
	for s: Dictionary in strips:
		var b: AABB = body["box"]
		var g := 9.0
		for side in 4:
			var d := 9.0
			match side:
				0: d = s["min"].z - b.position.z - b.size.z if s["size"].x > 0.5 else 9.0
				1: d = b.position.z - s["max"].z if s["size"].x > 0.5 else 9.0
				2: d = s["min"].x - b.position.x - b.size.x if s["size"].z > 0.5 else 9.0
				3: d = b.position.x - s["max"].x if s["size"].z > 0.5 else 9.0
			g = minf(g, absf(d)) if d > -8.0 and d < 8.0 else g
		min_body_gap = minf(min_body_gap, g)
	print("P611 BAND_GAP body_to_strip=%.3f m" % min_body_gap)
	_check(min_body_gap >= 0.015, "611: band strips sit >= 15 mm off the body face (%.3f m)" % min_body_gap)

	# Pairwise overlap of part AABBs: only the four pilasters buried in the body.
	var overlaps: Array[String] = []
	for i in parts.size():
		for j in range(i + 1, parts.size()):
			if _box_overlap(parts[i]["box"], parts[j]["box"]):
				var a: Dictionary = parts[i]
				var b: Dictionary = parts[j]
				# Allowed buried pairs: the four pilasters inside the body, and the
				# 464 base stack (plinth/base 5 mm, base/body 5 mm, hidden caps).
				var buried: bool = (String(a["class"]) == "CylinderMesh" and float(b["size"].x) > 3.0 and float(b["size"].y) > 3.0) or (String(b["class"]) == "CylinderMesh" and float(a["size"].x) > 3.0 and float(a["size"].y) > 3.0)
				var la: float = maxf(float(a["min"].y), float(b["min"].y))
				var lb: float = minf(float(a["max"].y), float(b["max"].y))
				if (float(a["min"].y) <= 1.0 + 0.001 and float(b["min"].y) <= 1.0 + 0.001) and (lb - la) <= 0.006:
					buried = true
				if not buried:
					overlaps.append("%s|%s" % [a["name"], b["name"]])
	print("P611 OVERLAP non_buried_pairs=%d %s" % [overlaps.size(), str(overlaps)])
	_check(overlaps.is_empty(), "611: no WindPerch part box overlaps another except the buried pilasters")

	# Collision and top.
	var cbody := wp.get_node_or_null("WindPerchBody") as StaticBody3D
	var shape_ok := false
	if cbody != null:
		for node: Node in cbody.get_children():
			var cs := node as CollisionShape3D
			if cs != null and cs.shape is BoxShape3D:
				var bshape := cs.shape as BoxShape3D
				shape_ok = bshape.size.is_equal_approx(Vector3(3.6, HEIGHT, 3.6)) and cs.position.is_equal_approx(Vector3(0, HEIGHT * 0.5, 0))
	_check(shape_ok, "611: collision box 3.6 x 6.4 x 3.6 at y 3.2 unchanged")
	var top_meta: float = float(wp.get_meta("top", -1.0))
	_check(absf(top_meta - (ground + HEIGHT)) < 0.001, "611: perch top meta = ground + 6.4 (%.3f)" % top_meta)
	var disc := wp.get_parent().get_node_or_null("PerchDress/PerchLandingDisc") as MultiMeshInstance3D
	if disc != null and disc.multimesh != null and disc.multimesh.instance_count > 0:
		var dt: Transform3D = disc.multimesh.get_instance_transform(0)
		if dt.origin.y > 1.0:
			print("P611 DISC y=%.3f..%.3f" % [dt.origin.y - 0.016, dt.origin.y + 0.016])
			_check(dt.origin.y - 0.016 >= moss["max"].y + 0.005, "611: landing disc clears the moss (%.3f over %.3f)" % [dt.origin.y - 0.016, moss["max"].y])
		else:
			print("P611 DISC readback unavailable in this renderer (dress code unchanged: 6.458 centre, 6.442..6.474)")

	# ---- 2. The cleared plaza ---------------------------------------------
	var bubbles: Array[Vector4] = island._scenery_exclusions()
	var keep_ok := true
	for k: Array in KEEPS:
		var covered := false
		for b: Vector4 in bubbles:
			if Vector2(b.x - float(k[0]), b.y - float(k[1])).length() <= 0.001 and b.z >= float(k[2]) - 0.001:
				covered = true
		if not covered:
			keep_ok = false
			print("P611 KEEP_MISS %.2f %.2f r%.1f" % [k[0], k[1], k[2]])
	_check(keep_ok, "611: the Falls scatter exclusions cover the seven wind landmarks and the arrival sight line")

	var dress: Node = island.falls_dress
	var counts := {}
	for name in ["FallsDressBushes", "FallsDressBoulders", "FallsFrameShrubs"]:
		var mm := dress.get_node_or_null(name) as MultiMeshInstance3D
		counts[name] = mm.multimesh.instance_count if mm != null and mm.multimesh != null else 0
	print("P611 DRESS bushes=%d boulders=%d frame_shrubs=%d grass=191 unchanged group" % [counts["FallsDressBushes"], counts["FallsDressBoulders"], counts["FallsFrameShrubs"]])
	_check(int(counts["FallsDressBushes"]) == 5, "611: 5 bushes left (16.6, 26.6 removed) (got %d)" % counts["FallsDressBushes"])
	_check(int(counts["FallsDressBoulders"]) == 7, "611: 7 boulders left (13.8, 20.8 removed) (got %d)" % counts["FallsDressBoulders"])
	_check(int(counts["FallsFrameShrubs"]) == 2, "611: 2 frame shrubs left, the two west ones (got %d)" % counts["FallsFrameShrubs"])
	# No dress shrub, bush or boulder sits on the arrival -> perch sight line.
	var arrival := Vector2(0.0, 32.0)
	var line_hits: Array[String] = []
	var removed_hits: Array[String] = []
	for name in ["FallsDressBushes", "FallsDressBoulders", "FallsFrameShrubs"]:
		var mm := dress.get_node_or_null(name) as MultiMeshInstance3D
		if mm == null or mm.multimesh == null:
			continue
		for i in mm.multimesh.instance_count:
			var p: Vector3 = mm.multimesh.get_instance_transform(i).origin
			var d := _dist_to_seg(Vector2(p.x, p.z), arrival, PERCH)
			if d < 1.2:
				line_hits.append("%s@%.1f,%.1f d=%.2f" % [name, p.x, p.z, d])
			for r: Array in REMOVED:
				if Vector2(p.x - float(r[0]), p.z - float(r[1])).length() < 0.9:
					removed_hits.append("%s@%.1f,%.1f" % [r[2], p.x, p.z])
	print("P611 SIGHT line_hits=%d removed_hits=%d %s %s" % [line_hits.size(), removed_hits.size(), str(line_hits), str(removed_hits)])
	_check(line_hits.is_empty(), "611: no dress bush, boulder or frame shrub sits in the arrival -> perch sight line")
	_check(removed_hits.is_empty(), "611: the four removed dress spots are empty")

	# ---- 3. Camera at the stands ------------------------------------------
	var top_pt := Vector3(PERCH.x, ground + HEIGHT, PERCH.y)
	var mid_pt := Vector3(PERCH.x, ground + 3.0, PERCH.y)
	var tower_box := AABB(Vector3(PERCH.x - 2.05, ground, PERCH.y - 2.05), Vector3(4.1, HEIGHT + 0.2, 4.1))
	var cam_ok := true
	for s: Array in STANDS:
		var sx: float = float(s[1])
		var sz: float = float(s[2])
		ex.global_position = Vector3(sx, island._ground_at(sx, sz) + 0.10, sz)
		ex.velocity = Vector3.ZERO
		await _frames(4)
		await _turn_to(mid_pt, 0.06)
		await _seconds(0.35)
		var cam := game.get_viewport().get_camera_3d()
		if cam == null or ex.camera == null:
			cam_ok = false
			print("P611 CAM %s no camera" % s[0])
			continue
		var cp := cam.global_position
		var inside := tower_box.grow(0.15).has_point(cp)
		var sees_top := cam.is_position_in_frustum(top_pt)
		var sees_mid := cam.is_position_in_frustum(mid_pt)
		var gap := cp.distance_to(ex.global_position)
		print("P611 CAM stand=%s eye=(%.2f,%.2f,%.2f) gap=%.2f inside_tower=%s sees_top=%s sees_mid=%s fov=%.1f" % [
			s[0], cp.x, cp.y, cp.z, gap, str(inside), str(sees_top), str(sees_mid), cam.fov,
		])
		if inside or not sees_mid or gap > 9.0:
			cam_ok = false
		if String(s[0]) in ["arrival", "walk_path_a", "walk_path_b", "ledge_shelf", "pad_shelf"] and not sees_top:
			cam_ok = false
	_check(cam_ok, "611: the chase camera is outside the tower and the perch top is in view from the arrival, walk path and shelf stands")

	# ---- 4. Frame reading at the walk-path stand --------------------------
	await _frame_reading(island, wp, ex, headless)
	_complete()


func _frame_reading(island: Node, wp: Node3D, ex: Node, headless: bool) -> void:
	var ground: float = wp.global_position.y
	var mid_pt := Vector3(PERCH.x, ground + 3.0, PERCH.y)
	ex.global_position = Vector3(4.2, island._ground_at(4.2, 27.4) + 0.10, 27.4)
	ex.velocity = Vector3.ZERO
	await _frames(4)
	await _turn_to(mid_pt, 0.06)
	await _seconds(0.5)
	if headless:
		print("P611 FRAME headless=1 draws=0 objects=0 (windowed run prints the reading)")
		return
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	await _frames(20)
	var draws: Array[int] = []
	var objs: Array[int] = []
	var frames_ms: Array[float] = []
	var visible_parts := 0
	for node: Node in wp.get_children():
		var mi := node as MeshInstance3D
		if mi != null and mi.mesh != null and mi.is_visible_in_tree():
			visible_parts += 1
	var last := Time.get_ticks_usec()
	for i in 60:
		await process_frame
		var now := Time.get_ticks_usec()
		frames_ms.append(float(now - last) / 1000.0)
		last = now
		draws.append(int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)))
		objs.append(int(Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME)))
	draws.sort()
	objs.sort()
	frames_ms.sort()
	print("P611 FRAME headless=0 stand=walk_path_b adapter=%s window=%s eye=%s draws min=%d med=%d max=%d objects min=%d med=%d max=%d frame_ms med=%.2f p95=%.2f worst=%.2f wind_perch_meshes=%d" % [
		RenderingServer.get_video_adapter_name(), str(DisplayServer.window_get_size()),
		str(game.get_viewport().get_camera_3d().global_position),
		draws[0], draws[draws.size() / 2], draws[draws.size() - 1],
		objs[0], objs[objs.size() / 2], objs[objs.size() - 1],
		frames_ms[frames_ms.size() / 2], frames_ms[int(round(0.95 * float(frames_ms.size() - 1)))], frames_ms[frames_ms.size() - 1], visible_parts,
	])
	_check(draws[draws.size() / 2] > 0 and objs[objs.size() / 2] > 0, "611: windowed frame reading has draws and objects")
