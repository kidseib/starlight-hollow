extends "res://tools/qa/qa_base.gd"

## Piece 368: Falls fix checks (updated from 366 with real bowed trail
## centrelines, plinth/frame clearance, Last Drop and real arrival vertices).
## New twin cascade landmark and spray-plume family present and well formed,
## old pale cube kerb gone, nothing added that
## collides, lights, zaps, scripts or casts a shadow, the counting wheel
## landmark untouched, the corridor under the bridge and the trail clear, plumes
## clear of beats, off the worn way, clear of colliders, the cascade top in the
## arrival frame, and real input still walks forward from the arrival stand.
##
##   qa.ps1 -Out build/qa/366-falls-check -Scenario tools/qa/qa_366_falls_check.gd

const NEW_NODES := ["FallsTwinCascade", "FallsSprayPlumes"]
# 441 look cut: seven plumes, every one at its old spot.
const SPOTS := [
	[-12.0, 21.6, 1.00], [12.4, 10.2, 0.95], [-11.8, 8.6, 0.95],
	[18.8, 12.8, 1.00], [10.4, 31.6, 0.90], [-8.2, 31.2, 0.95], [27.6, 8.2, 0.95],
]
const CASCADE_SCALE := 0.92
# Measured GLB bounds at scale 1.0: x -11.347..11.297, y -0.350..11.625,
# z -3.647..3.047 (22.644 m wide, 11.975 m tall, 6.693 m deep).
const CASCADE_CENTRE_Z := 11.6
const PLUME_WIDTH := 1.694
const PLUME_HEIGHT := 1.565
const WONDER := ["landmark-falls", "This wheel once counted every drop of the falls. Listen to it turn."]
const EXTRA_BEATS := [
	["pad-shelf-south", 7.0, 24.0], ["pad-shelf-north", 7.0, 20.2], ["pad-trail", 9.2, 28.4],
	["shelf", 4.2, 24.0], ["wind-foot", 11.0, 24.0], ["perch", 14.0, 24.0],
	["wheel", 0.0, 14.0], ["lantern", 6.0, 27.0], ["spawn", 0.0, 32.0],
	["wind-shell-find", 24.0, 36.2], ["puff-log", -27.0, 3.0],
]
# Bowed trail centrelines are rebuilt from the zone definition exactly as
# IslandPaths.build does (same hash bow per route). 368 checks the real bowed
# routes, not straight segments.
const TRAIL_CLEAR := 1.4
const TRAIL_CLEAR_STRICT := 1.25
const PLUME_FOOT_RADIUS := 0.887
const WHEEL_FRAME_CLEAR := 0.15
const LAST_DROP := Vector2(3.0, 13.2)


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
	# Mirrors IslandPaths.build: spawn->landmark, landmark->each station,
	# spawn->each portal, spawn->each definition trail, with the same bow.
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
		var pts: Array = r.pts
		for i in range(1, pts.size()):
			var a: Vector2 = pts[i - 1]
			var b: Vector2 = pts[i]
			var d := _seg_dist(px, pz, a.x, a.y, b.x, b.y)
			if d < best:
				best = d
				label = "(%.0f,%.0f)->(%.0f,%.0f)" % [r.from.x, r.from.y, r.to.x, r.to.y]
	return [best, label]


func _srgb(hex: String) -> Color:
	var out: Array[float] = []
	for i in [1, 3, 5]:
		var v := float(hex.substr(i, 2).hex_to_int()) / 255.0
		out.append(v / 12.92 if v <= 0.04045 else pow((v + 0.055) / 1.055, 2.4))
	return Color(out[0], out[1], out[2])


func _is_water(c: Color, water: Array, dry: Array) -> bool:
	var wd := 1.0e9
	for w: Color in water:
		wd = minf(wd, absf(c.r - w.r) + absf(c.g - w.g) + absf(c.b - w.b))
	var dd := 1.0e9
	for d: Color in dry:
		dd = minf(dd, absf(c.r - d.r) + absf(c.g - d.g) + absf(c.b - d.b))
	return wd < dd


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
	var definition: Dictionary = island.definition

	# 1. New nodes and their shape.
	for nm: String in NEW_NODES:
		_check(island.find_child(nm, true, false) != null, "%s exists" % nm)
	var cascade := island.find_child("FallsTwinCascade", true, false) as Node3D
	var plumes := island.find_child("FallsSprayPlumes", true, false) as MultiMeshInstance3D
	_check(plumes != null and plumes.multimesh != null and plumes.multimesh.instance_count == SPOTS.size(),
		"FallsSprayPlumes has %d instances (got %s)" % [SPOTS.size(), "missing" if plumes == null or plumes.multimesh == null else str(plumes.multimesh.instance_count)])
	_check(plumes != null and plumes.multimesh != null and plumes.multimesh.mesh != null and plumes.multimesh.mesh.get_surface_count() == 1,
		"FallsSprayPlumes uses one-surface mesh")
	_check(plumes != null and plumes.multimesh != null and not plumes.multimesh.use_colors,
		"FallsSprayPlumes takes its colours from vertex colours")

	# 2. Cascade model and placement.
	var cascade_bb := AABB()
	if cascade != null:
		var meshes: Array = []
		if cascade is MeshInstance3D:
			meshes.append(cascade)
		meshes.append_array(cascade.find_children("*", "MeshInstance3D", true, false))
		_check(meshes.size() == 1, "FallsTwinCascade is one vertex-colour mesh (%d mesh nodes)" % meshes.size())
		if meshes.size() >= 1:
			var mi := meshes[0] as MeshInstance3D
			_check(mi.mesh != null and mi.mesh.get_surface_count() == 1, "FallsTwinCascade has one surface")
			if mi.mesh != null and mi.mesh.get_surface_count() == 1:
				var cols = mi.mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR]
				_check(cols != null and cols.size() > 0, "FallsTwinCascade carries vertex colours")
			_check(mi.material_override != null, "FallsTwinCascade uses the runtime vertex-colour material")
			cascade_bb = mi.global_transform * mi.mesh.get_aabb()
		var ground_at := float(island._ground_at(0.0, CASCADE_CENTRE_Z))
		_check(Vector2(cascade.global_position.x, cascade.global_position.z).distance_to(Vector2(0.0, CASCADE_CENTRE_Z)) < 0.01 and absf(cascade.global_position.y - ground_at) < 0.01,
			"FallsTwinCascade sits on the ground at (0, %.1f) (y %.4f, ground %.4f)" % [CASCADE_CENTRE_Z, cascade.global_position.y, ground_at])
		_check(absf(cascade.scale.x - CASCADE_SCALE) < 0.001 and absf(cascade.scale.y - CASCADE_SCALE) < 0.001 and absf(cascade.scale.z - CASCADE_SCALE) < 0.001,
			"FallsTwinCascade is scaled %.2f" % CASCADE_SCALE)
		_check(cascade_bb.size.x > 20.0 and cascade_bb.size.y > 10.5,
			"FallsTwinCascade measures about %.2f m wide and %.2f m tall" % [cascade_bb.size.x, cascade_bb.size.y])
		var foot := cascade.global_position.y - ground_at
		_check(absf(foot) <= 0.02, "FallsTwinCascade origin sits at its ground (%.4f m)" % foot)
	if plumes != null and plumes.multimesh != null and plumes.multimesh.mesh != null:
		var pmesh := plumes.multimesh.mesh
		if pmesh.get_surface_count() == 1:
			var pcols = pmesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR]
			_check(pcols != null and pcols.size() > 0, "falls-spray-plume.glb carries vertex colours")
		var pbb := pmesh.get_aabb()
		_check(pbb.size.y > PLUME_HEIGHT - 0.08 and pbb.size.y < PLUME_HEIGHT + 0.08 and pbb.size.x > PLUME_WIDTH - 0.08 and pbb.size.x < PLUME_WIDTH + 0.08,
			"spray plume measures %.2f m wide and %.2f m tall" % [pbb.size.x, pbb.size.y])
		var placed := 0
		for i in mini(plumes.multimesh.instance_count, SPOTS.size()):
			var xf := plumes.multimesh.get_instance_transform(i)
			var spot: Array = SPOTS[i]
			if Vector2(xf.origin.x - float(spot[0]), xf.origin.z - float(spot[1])).length() < 0.01 and absf(xf.basis.get_scale().x - float(spot[2])) < 0.01:
				placed += 1
		_check(placed == SPOTS.size(), "all %d spray plumes stand at their fixed spots (%d matched)" % [SPOTS.size(), placed])

	# 3. The duplicated pale cube kerb is gone; the rest of the dress is intact.
	_check(island.find_child("FallsDressKerb", true, false) == null, "the pale cube kerb node is gone")
	var fd: Node = island.get("falls_dress")
	if fd != null:
		var kerbs := 0
		var batches := 0
		var pieces := 0
		for child in fd.get_children():
			if String(child.name).to_lower().contains("kerb"):
				kerbs += 1
			var batch := child as MultiMeshInstance3D
			if batch != null and batch.multimesh != null:
				batches += 1
				pieces += batch.multimesh.instance_count
		_check(batches == 8 and pieces == 259 and kerbs == 0,
			"FallsDress keeps its 8 families cut to 259 pieces (was 514) and no kerb (%d batches, %d pieces, %d kerb)" % [batches, pieces, kerbs])
		_check(fd.get_child_count() == 10, "FallsDress keeps its apron body and mill pool (%d children)" % fd.get_child_count())

	# 4. Nothing new collides, lights, zaps, scripts or casts a shadow.
	for nm: String in NEW_NODES:
		var node: Node = island.find_child(nm, true, false)
		if node == null:
			continue
		var bodies: int = _count_colliders(node)
		var zaps: int = node.find_children("*", "ZapTarget", true, false).size()
		var lights: int = node.find_children("*", "Light3D", true, false).size()
		var scripts: int = 0
		if node.get_script() != null:
			scripts += 1
		for sn in node.find_children("*", "", true, false):
			if sn.get_script() != null:
				scripts += 1
		_check(bodies == 0, "%s adds no collider" % nm)
		_check(zaps == 0, "%s adds no ZapTarget" % nm)
		_check(lights == 0, "%s adds no light" % nm)
		_check(scripts == 0, "%s adds no script" % nm)
	var shadow_nodes: Array = []
	for nm: String in NEW_NODES:
		var holder: Node = island.find_child(nm, true, false)
		if holder == null:
			continue
		if holder is GeometryInstance3D:
			shadow_nodes.append(holder)
		shadow_nodes.append_array(holder.find_children("*", "GeometryInstance3D", true, false))
	var no_shadow := true
	for g in shadow_nodes:
		var gi := g as GeometryInstance3D
		if gi != null and gi.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
			no_shadow = false
	_check(shadow_nodes.size() == 2 and no_shadow, "both new geometry nodes cast no shadow (%d checked)" % shadow_nodes.size())

	# 5. The wheel landmark is untouched.
	var lm: Node3D = island.landmark
	_check(lm != null and Vector2(lm.global_position.x, lm.global_position.z).distance_to(Vector2(0.0, 14.0)) < 0.01,
		"the counting wheel landmark stays at (0, 14)")
	var wheel := lm.find_child("FallsWheel", true, false) as Node3D
	_check(wheel != null and lm.find_child("WheelRotor", true, false) != null, "the authored FallsWheel keeps its rotor")
	var owned := true
	var body_names: Array[String] = []
	for b in lm.find_children("*", "StaticBody3D", true, false):
		body_names.append(String(b.name))
	body_names.sort()
	var expected_bodies := ["WheelDisc", "WheelGantryL", "WheelGantryR", "WheelPierL", "WheelPierR", "WheelPlinth"]
	var kept_bodies := 0
	for want: String in expected_bodies:
		if body_names.has(want):
			kept_bodies += 1
	_check(kept_bodies == 6, "the six wheel collision bodies stay owned by the landmark (%s)" % ",".join(body_names))
	_check(island.landmark_target is ZapTarget and island.wonder_line == WONDER,
		"the wheel keeps its ray target and spoken wonder")
	_check(definition.stations.size() == 5 and definition.puzzles.size() == 6 and definition.secrets.size() == 4 and definition.friends.size() == 3 and definition.portals.size() == 1,
		"the zone keeps 5 stations, 6 puzzle entries, 4 secrets, 3 friends and 1 portal (got %d/%d/%d/%d/%d)" % [definition.stations.size(), definition.puzzles.size(), definition.secrets.size(), definition.friends.size(), definition.portals.size()])
	var find_node: Node3D = null
	var finds: Array = island.get("finds")
	if finds != null and not finds.is_empty():
		find_node = finds[0] as Node3D
	_check(find_node != null and Vector2(find_node.global_position.x, find_node.global_position.z).distance_to(Vector2(24.0, 36.2)) < 0.05,
		"the wind-shell find stays at (24, 36.2) (%s)" % ("missing" if find_node == null else "%.3f, %.3f" % [find_node.global_position.x, find_node.global_position.z]))
	# 441 look cut: the Falls apron is halved from 54 slabs to 24, and each slab owns
	# one shape in FallsApronBody, so the island carries 158 colliders (was 188).
	var colliders := _count_colliders(island)
	_check(colliders == 158, "the island keeps its 158 colliders after the 30 apron slabs cut (%d, was 188)" % colliders)

	# 6. The cascade leaves the centre corridor open under the bridge.
	var cascade_mesh: Mesh = null
	if cascade != null:
		var cmeshes: Array = cascade.find_children("*", "MeshInstance3D", true, false)
		if cascade is MeshInstance3D:
			cmeshes.append(cascade)
		if not cmeshes.is_empty():
			cascade_mesh = (cmeshes[0] as MeshInstance3D).mesh
	var corridor_low := 0
	var corridor_mid := 0
	var corridor_min_x := 999.0
	if cascade_mesh != null and cascade != null:
		var xform := cascade.global_transform
		var verts = cascade_mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		for v in verts:
			var w: Vector3 = xform * (v as Vector3)
			var ax := absf(w.x)
			if ax < corridor_min_x:
				corridor_min_x = ax
			if ax < 2.6 and w.y - cascade.global_position.y < 7.0:
				corridor_low += 1
			if ax < 3.0 and w.y - cascade.global_position.y > 0.30 and w.y - cascade.global_position.y < 7.0:
				corridor_mid += 1
	print("AUD366_CORRIDOR min_abs_x=%.3f below_2p6=%d mid_air_under_3p0=%d" % [corridor_min_x, corridor_low, corridor_mid])
	_check(corridor_low == 0, "no cascade vertex enters the centre corridor |x| < 2.6 m (%d, nearest %.2f m)" % [corridor_low, corridor_min_x])
	# 6b. Real bowed trail clearance (368), using IslandPaths routes.
	var routes := _route_centrelines(definition)
	var east_route: Dictionary = {}
	var west_route: Dictionary = {}
	for r in routes:
		var rf: Vector2 = r.from
		var rt: Vector2 = r.to
		if rf.distance_to(Vector2(0.0, 14.0)) < 0.1 and rt.distance_to(Vector2(16.0, 15.0)) < 0.1:
			east_route = r
		if rf.distance_to(Vector2(0.0, 14.0)) < 0.1 and rt.distance_to(Vector2(-17.0, 17.0)) < 0.1:
			west_route = r
	var east_routes: Array = [east_route]
	var west_routes: Array = [west_route]
	print("AUD366_ROUTES count=%d east_bow=%.3f west_bow=%.3f" % [routes.size(), float(east_route.get("bow", 0.0)), float(west_route.get("bow", 0.0))])
	var casc_w: Array[Vector3] = []
	var casc_water: Array[Vector3] = []
	var casc_oy := cascade.global_position.y if cascade != null else 0.0
	if cascade_mesh != null and cascade != null:
		var xf_c: Transform3D = cascade.global_transform
		var carr := cascade_mesh.surface_get_arrays(0)
		var cvlist = carr[Mesh.ARRAY_VERTEX]
		var cclist = carr[Mesh.ARRAY_COLOR]
		var water_pal: Array = [_srgb("#2f8f9a"), _srgb("#5dbdd0"), _srgb("#a9e6ee"), _srgb("#eefcff"), _srgb("#c6eef5")]
		var dry_pal: Array = [_srgb("#36565d"), _srgb("#4c7276"), _srgb("#7a9c98"), _srgb("#8a8272"), _srgb("#e4d5b8"), _srgb("#4f7d52"), _srgb("#7fa868"), _srgb("#efd27a"), _srgb("#fff0cf")]
		for i in cvlist.size():
			var w: Vector3 = xf_c * (cvlist[i] as Vector3)
			casc_w.append(w)
			if cclist != null and i < cclist.size() and _is_water(cclist[i] as Color, water_pal, dry_pal):
				casc_water.append(w)
	print("AUD366_WATER cascade_verts=%d water_verts=%d" % [casc_w.size(), casc_water.size()])
	var east_water_bad := 0
	var west_water_bad := 0
	var east_water_min := 999.0
	var west_water_min := 999.0
	var low_east_bad := 0
	var low_west_bad := 0
	var low_east_min := 999.0
	var low_west_min := 999.0
	var low_water_all_bad := 0
	var low_water_all_min := 999.0
	var low_water_route := ""
	for w in casc_water:
		var de: float = _route_dist(w.x, w.z, east_routes)[0]
		var dw: float = _route_dist(w.x, w.z, west_routes)[0]
		east_water_min = minf(east_water_min, de)
		west_water_min = minf(west_water_min, dw)
		if de < TRAIL_CLEAR_STRICT:
			east_water_bad += 1
		if dw < TRAIL_CLEAR_STRICT:
			west_water_bad += 1
		if w.y - casc_oy <= 2.5:
			var allres: Array = _route_dist(w.x, w.z, routes)
			if float(allres[0]) < low_water_all_min:
				low_water_all_min = float(allres[0])
				low_water_route = str(allres[1])
			if float(allres[0]) < TRAIL_CLEAR_STRICT:
				low_water_all_bad += 1
	for w in casc_w:
		if w.y - casc_oy <= 2.5:
			var de2: float = _route_dist(w.x, w.z, east_routes)[0]
			var dw2: float = _route_dist(w.x, w.z, west_routes)[0]
			low_east_min = minf(low_east_min, de2)
			low_west_min = minf(low_west_min, dw2)
			if de2 < TRAIL_CLEAR_STRICT:
				low_east_bad += 1
			if dw2 < TRAIL_CLEAR_STRICT:
				low_west_bad += 1
	print("AUD366_CLEARANCE water_east=%d(%.3f) water_west=%d(%.3f) low_east=%d(%.3f) low_west=%d(%.3f) low_water_all=%d(%.3f %s)" % [
		east_water_bad, east_water_min, west_water_bad, west_water_min, low_east_bad, low_east_min, low_west_bad, low_west_min, low_water_all_bad, low_water_all_min, low_water_route,
	])
	_check(east_water_bad == 0, "no water or spray vertex lies within %.2f m of the bowed east trail centreline (%d, nearest %.3f m)" % [TRAIL_CLEAR_STRICT, east_water_bad, east_water_min])
	_check(west_water_bad == 0, "no water or spray vertex lies within %.2f m of the bowed west trail centreline (%d, nearest %.3f m)" % [TRAIL_CLEAR_STRICT, west_water_bad, west_water_min])
	_check(low_east_bad == 0 and low_west_bad == 0, "every cascade vertex below 2.5 m clears the bowed east and west trail centrelines by %.2f m (east %d, nearest %.3f; west %d, nearest %.3f)" % [TRAIL_CLEAR_STRICT, low_east_bad, low_east_min, low_west_bad, low_west_min])
	_check(low_water_all_bad == 0, "every water or spray vertex below 2.5 m clears all %d bowed trail centrelines by %.2f m (%d, nearest %.3f m on %s)" % [routes.size(), TRAIL_CLEAR_STRICT, low_water_all_bad, low_water_all_min, low_water_route])

	# 6c. Wheel plinth and frame clearance, Last Drop untouched (368).
	var corners := [Vector3(-0.5, -0.5, -0.5), Vector3(0.5, -0.5, -0.5), Vector3(-0.5, 0.5, -0.5), Vector3(0.5, 0.5, -0.5), Vector3(-0.5, -0.5, 0.5), Vector3(0.5, -0.5, 0.5), Vector3(-0.5, 0.5, 0.5), Vector3(0.5, 0.5, 0.5)]
	var plinth_inside := -1
	var plinth_lo := Vector3.ZERO
	var plinth_hi := Vector3.ZERO
	if lm != null and casc_w.size() > 0:
		var plinth_body := lm.find_child("WheelPlinth", true, false) as StaticBody3D
		plinth_inside = 0
		if plinth_body != null:
			for cs in plinth_body.get_children():
				if cs is CollisionShape3D:
					var cl := cs as CollisionShape3D
					var shape = cl.shape
					var xfc2: Transform3D = cl.global_transform
					var amin := Vector3(1e9, 1e9, 1e9)
					var amax := Vector3(-1e9, -1e9, -1e9)
					var ext := Vector3.ONE
					if shape is BoxShape3D:
						ext = (shape as BoxShape3D).size
					for corner: Vector3 in corners:
						var wc2: Vector3 = xfc2 * (corner * ext)
						amin = Vector3(minf(amin.x, wc2.x), minf(amin.y, wc2.y), minf(amin.z, wc2.z))
						amax = Vector3(maxf(amax.x, wc2.x), maxf(amax.y, wc2.y), maxf(amax.z, wc2.z))
					plinth_lo = amin
					plinth_hi = amax
					for w in casc_w:
						if w.x >= amin.x and w.x <= amax.x and w.y >= amin.y and w.y <= amax.y and w.z >= amin.z and w.z <= amax.z:
							plinth_inside += 1
	print("AUD366_PLINTH aabb=(%.3f,%.3f,%.3f)..(%.3f,%.3f,%.3f) inside=%d" % [plinth_lo.x, plinth_lo.y, plinth_lo.z, plinth_hi.x, plinth_hi.y, plinth_hi.z, plinth_inside])
	_check(plinth_inside == 0, "every cascade vertex stays outside the WheelPlinth collision box (%d inside)" % plinth_inside)
	var frame_min := 999.0
	var frame_n := 0
	var frame_water := 0
	if lm != null:
		var frame_w: Array[Vector3] = []
		var wheel2 := lm.find_child("FallsWheel", true, false) as Node3D
		if wheel2 != null:
			for m in wheel2.find_children("Frame_*", "MeshInstance3D", true, false):
				var mi2 := m as MeshInstance3D
				if mi2.mesh == null or mi2.mesh.get_surface_count() == 0:
					continue
				var va = mi2.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
				var xfm: Transform3D = mi2.global_transform
				for v in va:
					frame_w.append(xfm * (v as Vector3))
		var near_water: Array[Vector3] = []
		for w in casc_water:
			if Vector2(w.x, w.z - 14.0).length() <= 4.0:
				near_water.append(w)
		frame_water = near_water.size()
		for w in near_water:
			for fw in frame_w:
				var d3 := w.distance_to(fw)
				if d3 < frame_min:
					frame_min = d3
		frame_n = frame_w.size()
	print("AUD366_WHEELFRAME frame_verts=%d water_near=%d min_3d=%.3f" % [frame_n, frame_water, frame_min])
	_check(frame_water > 0 and frame_n > 0 and frame_min >= WHEEL_FRAME_CLEAR, "every water or foam vertex near the wheel stays at least %.2f m from the wheel frame (nearest %.3f m, %d frame verts, %d water verts within 4 m)" % [WHEEL_FRAME_CLEAR, frame_min, frame_n, frame_water])
	var ld_any := 999.0
	var ld_low := 999.0
	var ld_ground := 999.0
	for w in casc_w:
		var dl := Vector2(w.x - LAST_DROP.x, w.z - LAST_DROP.y).length()
		ld_any = minf(ld_any, dl)
		if w.y - casc_oy <= 2.5:
			ld_low = minf(ld_low, dl)
		if w.y - casc_oy < 0.15:
			ld_ground = minf(ld_ground, dl)
	print("AUD366_LASTDROP any=%.3f low=%.3f ground=%.3f" % [ld_any, ld_low, ld_ground])
	_check(ld_low >= 1.0 and ld_ground >= 1.0, "the Last Drop secret at (3, 13.2) is not touched by low or ground cascade geometry (nearest low %.3f m, ground %.3f m, any height %.3f m; was 0.153 any / 0.325 ground)" % [ld_low, ld_ground, ld_any])
	var lastdrop_at := Vector3.INF
	for spec: Dictionary in definition.secrets:
		if str(spec.get("id", "")) == "falls-lastdrop":
			lastdrop_at = AdventureContent.vec(spec.at)
	_check(absf(lastdrop_at.x - LAST_DROP.x) < 0.01 and absf(lastdrop_at.z - LAST_DROP.y) < 0.01, "the Last Drop secret definition stays at (3, 13.2)")

	# 7. Spray plumes: clear of beats, trails and colliders.
	var space := explorer.get_world_3d().direct_space_state
	var sphere := SphereShape3D.new()
	sphere.radius = 0.40
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = sphere
	q.collision_mask = 1
	q.exclude = [explorer.get_rid()]
	var targets: Array = []
	for spec: Dictionary in definition.stations:
		targets.append(["station:" + str(spec.id), AdventureContent.vec(spec.at)])
	for spec: Dictionary in definition.puzzles:
		targets.append(["puzzle:" + str(spec.id), AdventureContent.vec(spec.at)])
	for spec: Dictionary in definition.friends:
		targets.append(["friend:" + str(spec.id), AdventureContent.vec(spec.at)])
	for spec: Dictionary in definition.secrets:
		targets.append(["secret:" + str(spec.id), AdventureContent.vec(spec.at)])
	for spec: Dictionary in definition.portals:
		targets.append(["portal", AdventureContent.vec(spec.at)])
	for item: Array in EXTRA_BEATS:
		targets.append(item)
	var near_best := 999.0
	var near_label := ""
	var trail_min := 999.0
	var trail_spot := ""
	var trail_label := ""
	var trail_edge_min := 999.0
	var pad_min := 999.0
	var pad_label := ""
	for spot: Array in SPOTS:
		var sx: float = float(spot[0])
		var sz: float = float(spot[1])
		var sscale: float = float(spot[2])
		for t: Array in targets:
			var tx := 0.0
			var tz := 0.0
			if t[1] is Vector3:
				tx = (t[1] as Vector3).x
				tz = (t[1] as Vector3).z
			else:
				tx = float(t[1])
				tz = float(t[2])
			var d := Vector2(tx - sx, tz - sz).length()
			if d < near_best:
				near_best = d
				near_label = str(t[0])
		for r in routes:
			var td: float = _route_dist(sx, sz, [r])[0]
			if td < trail_min:
				trail_min = td
				trail_spot = "(%.1f, %.1f)" % [sx, sz]
				var rfrom: Vector2 = r.from
				var rto: Vector2 = r.to
				trail_label = "(%.0f,%.0f)->(%.0f,%.0f)" % [rfrom.x, rfrom.y, rto.x, rto.y]
			trail_edge_min = minf(trail_edge_min, td - PLUME_FOOT_RADIUS * sscale)
		var pad_n := Vector2(7.0, 20.2).distance_to(Vector2(sx, sz))
		var pad_s := Vector2(7.0, 24.0).distance_to(Vector2(sx, sz))
		if pad_n < pad_min:
			pad_min = pad_n
			pad_label = "pad-shelf-north from (%.1f, %.1f)" % [sx, sz]
		if pad_s < pad_min:
			pad_min = pad_s
			pad_label = "pad-shelf-south from (%.1f, %.1f)" % [sx, sz]
	print("AUD366_PLUME trail_min=%.3f at %s on %s edge_min=%.3f pad_min=%.3f (%s)" % [trail_min, trail_spot, trail_label, trail_edge_min, pad_min, pad_label])
	_check(near_best >= 2.0, "nearest spray plume to any beat, find, secret, pad or spawn is %.2f m (%s, needs 2.0)" % [near_best, near_label])
	_check(trail_min >= TRAIL_CLEAR_STRICT, "nearest spray plume centre to any bowed worn trail centreline is %.2f m at %s on %s (needs %.2f)" % [trail_min, trail_spot, trail_label, TRAIL_CLEAR_STRICT])
	_check(trail_edge_min >= TRAIL_CLEAR_STRICT, "nearest spray plume footprint edge is %.2f m from any bowed trail centreline (needs %.2f; exact max horizontal radius %.3f x scale)" % [trail_edge_min, TRAIL_CLEAR_STRICT, PLUME_FOOT_RADIUS])
	_check(pad_min >= 3.0, "nearest spray plume centre to either shelf pad is %.2f m (%s, needs 3.0; 1.6 m clear bed)" % [pad_min, pad_label])
	var off_way := true
	for spot: Array in SPOTS:
		var sx: float = float(spot[0])
		var sz: float = float(spot[1])
		if absf(sx) < 3.0 and sz > 14.0 and sz < 33.5:
			off_way = false
		if absf(sx) > 1.2 and absf(sx) < 3.4 and sz > 26.5 and sz < 32.3:
			off_way = false
	_check(off_way, "every spray plume stands clear of the arrival way and apron")
	var hits := 0
	var probes := 0
	for spot: Array in SPOTS:
		var sx: float = float(spot[0])
		var sz: float = float(spot[1])
		var gy := float(island._dress_ground(sx, sz))
		for h in [0.4, 1.0]:
			q.transform = Transform3D(Basis(), Vector3(sx, gy + h, sz))
			probes += 1
			var found := space.intersect_shape(q, 4)
			for hit in found:
				var col: Node = hit["collider"]
				var nm := str(col.name)
				print("AUD366_PLUMEHIT spot=(%.1f,%.1f) h=%.1f %s" % [sx, sz, h, nm])
				if nm.contains("Walkable") or nm.contains("Ground") or nm.contains("terrain"):
					continue
				hits += 1
	_check(hits == 0, "no spray plume overlaps a collider (hits %d, %d probes)" % [hits, probes])

	# 8. The cascade crest is in the arrival chase-camera frame.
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
	# Use the real highest vertex and the real cliff-top vertices on each side
	# (|x| > 3 m), not nominal bounds (368).
	var top_world := Vector3(0.0, -1.0, CASCADE_CENTRE_Z)
	var left_world := Vector3(-3.0, -1.0, CASCADE_CENTRE_Z)
	var right_world := Vector3(3.0, -1.0, CASCADE_CENTRE_Z)
	var hi_y := -1.0e9
	var lo_y := -1.0e9
	var ro_y := -1.0e9
	if cascade != null and cascade_mesh != null:
		var xf_f: Transform3D = cascade.global_transform
		var fverts = cascade_mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		for v in fverts:
			var wf: Vector3 = xf_f * (v as Vector3)
			if wf.y > hi_y:
				hi_y = wf.y
				top_world = wf
			if wf.x < -3.0 and wf.y > lo_y:
				lo_y = wf.y
				left_world = wf
			if wf.x > 3.0 and wf.y > ro_y:
				ro_y = wf.y
				right_world = wf
	var top_at := cam.unproject_position(top_world)
	var left_at := cam.unproject_position(left_world)
	var right_at := cam.unproject_position(right_world)
	print("AUD366_FRAME world top=%s left=%s right=%s" % [str(top_world.snapped(Vector3.ONE * 0.01)), str(left_world.snapped(Vector3.ONE * 0.01)), str(right_world.snapped(Vector3.ONE * 0.01))])
	print("AUD366_CHECK cam=%s view=%s top=(%.1f, %.1f) left=(%.1f, %.1f) right=(%.1f, %.1f) cascade_bb=%s" % [
		str(cam.global_position.round()), str(view.round()), top_at.x, top_at.y, left_at.x, left_at.y, right_at.x, right_at.y,
		str(cascade_bb.size.snapped(Vector3.ONE * 0.01)),
	])
	_check(cam.is_position_in_frustum(top_world), "the cascade crest is inside the arrival camera frustum")
	_check(top_at.x > 8.0 and top_at.x < view.x - 8.0 and top_at.y > 4.0 and top_at.y < view.y - 8.0,
		"the cascade crest is inside the arrival frame with margin (x %.1f, y %.1f of %dx%d)" % [top_at.x, top_at.y, int(view.x), int(view.y)])
	_check(cam.is_position_in_frustum(left_world) and cam.is_position_in_frustum(right_world),
		"both cascade cliff tops are inside the arrival camera frustum")
	_check(left_at.x > 4.0 and left_at.x < view.x - 4.0 and left_at.y > 4.0 and left_at.y < view.y - 4.0 and right_at.x > 4.0 and right_at.x < view.x - 4.0 and right_at.y > 4.0 and right_at.y < view.y - 4.0,
		"both cascade cliff tops are inside the arrival frame with margin (left %.1f, %.1f; right %.1f, %.1f of %dx%d)" % [left_at.x, left_at.y, right_at.x, right_at.y, int(view.x), int(view.y)])

	# 9. Real input still walks forward from the arrival stand.
	explorer.global_position = Vector3(0.0, stand_ground + 0.12, 30.0)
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
	var walked := start_z - explorer.global_position.z
	_check(explorer.global_position.z < 27.0, "holding forward walks the child toward the wheel (z %.2f -> %.2f, %.1f m)" % [start_z, explorer.global_position.z, walked])
	print("AUD366_CHECK_DONE plumes=%d nearest=%.2f(%s) trail=%.2f edge=%.2f pad=%.2f water_east=%d(%.2f) water_west=%d(%.2f) low_water=%d(%.2f) plinth=%d frame=%.3f ld_low=%.3f probes=%d colliders=%d checks=%d errors=%d" % [SPOTS.size(), near_best, near_label, trail_min, trail_edge_min, pad_min, east_water_bad, east_water_min, west_water_bad, west_water_min, low_water_all_bad, low_water_all_min, plinth_inside, frame_min, ld_low, probes, colliders, checks, errors])
	_complete()
