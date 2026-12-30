extends "res://tools/qa/qa_base.gd"

## Piece 690a: clearance scan for the two unbuilt push-roll candidate sites,
## Peaks (peaks-roll) and Words (words-roll), from real colliders, the same way
## 688 scanned Grove (docs/qa/688/scripts/scan_roll.gd). Both rows are
## placed:false, so no stand exists in these zones; this records what stands at
## each site today: ground heights, every layer-1 body inside the trough
## corridor (lateral 2.5 m, 1 m past each end, up to 8 m high), every body in a
## 1.7 m box at the nook centre, and the distance from the trough segment to
## every listed station, puzzle, portal, secret, friend, landmark, hourglass
## bubble, ambient-life home, glide gap, trail and find.
## Prints lines tagged ROLLSCAN.

const SITES := [
	{"zone": "peaks", "id": "peaks-roll", "from": Vector2(-32.0, -22.0), "to": Vector2(-32.0, -13.0), "nook": Vector2(-34.4, -13.0)},
	{"zone": "words", "id": "words-roll", "from": Vector2(36.0, 2.0), "to": Vector2(36.0, -7.0), "nook": Vector2(38.2, -7.0)},
]


func _scenario() -> void:
	await _skip_cinematic()
	explorer.set_active(true)
	await _seconds(0.5)
	for site: Dictionary in SITES:
		await _scan(site)
	_complete()


func _load_zone(id: String) -> void:
	game._load_island(id)
	await _seconds(0.4)
	var until := Time.get_ticks_msec() + 30000
	while Time.get_ticks_msec() < until:
		if is_instance_valid(game.island) and game.island.id == id and explorer.active \
				and not bool(game.warmup_running) and not bool(game.travel_queued) \
				and game.find_child("LoadingSplash", true, false) == null:
			break
		await process_frame
	await _seconds(1.0)


func _scan(site: Dictionary) -> void:
	var zone: String = site.zone
	var a: Vector2 = site.from
	var b: Vector2 = site.to
	var nook2: Vector2 = site.nook
	await _load_zone(zone)
	print("ROLLSCAN zone=%s row=%s loaded=%s" % [zone, site.id, str(is_instance_valid(game.island) and game.island.id == zone)])
	var def: Dictionary = game.island.definition
	var space: PhysicsDirectSpaceState3D = explorer.get_world_3d().direct_space_state
	var lo := 999.0
	var hi := -999.0
	var line := ""
	for k in 10:
		var p := a.lerp(b, float(k) / 9.0)
		var ray := PhysicsRayQueryParameters3D.create(Vector3(p.x, 80.0, p.y), Vector3(p.x, -40.0, p.y), 1)
		var hit := space.intersect_ray(ray)
		var y: float = float(hit.position.y) if not hit.is_empty() else 0.0
		lo = minf(lo, y)
		hi = maxf(hi, y)
		line += "%.2f " % y
	print("ROLLSCAN zone=%s ground_along_trough: %s(min=%.2f max=%.2f diff=%.2f)" % [zone, line, lo, hi, hi - lo])
	for at: Vector2 in [a, b, nook2]:
		var ray := PhysicsRayQueryParameters3D.create(Vector3(at.x, 80.0, at.y), Vector3(at.x, -40.0, at.y), 1)
		var hit := space.intersect_ray(ray)
		print("ROLLSCAN zone=%s ground at (%.1f, %.1f) = %.2f" % [zone, at.x, at.y, float(hit.position.y) if not hit.is_empty() else 0.0])
	# Corridor box: the trough segment grown 2.5 m to each side and 1.0 m past
	# each end, 0.0..8.0 m above the lower ground end, layer 1.
	var mid := (a + b) * 0.5
	var along := (b - a)
	var length := along.length()
	var dirn := along / length
	var across := Vector2(-dirn.y, dirn.x)
	var box := BoxShape3D.new()
	# Both candidate troughs run along z (dir [0, 1] and [0, -1]).
	box.size = Vector3(5.0, 8.0, length + 2.0) if absf(dirn.y) > 0.9 else Vector3(length + 2.0, 8.0, 5.0)
	var centre := Vector3(mid.x, lo + 4.0, mid.y)
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = box
	q.transform = Transform3D(Basis(), centre)
	q.collision_mask = 1
	q.collide_with_bodies = true
	q.collide_with_areas = false
	var seen := {}
	for hit in space.intersect_shape(q, 64):
		var c = hit.collider
		if c == null or c.name == "Walkable_col" or not (c is Node3D):
			continue
		var p: Vector3 = c.global_position
		var extra := ""
		for ch in c.get_children():
			if ch is CollisionShape3D and ch.shape is BoxShape3D:
				extra = " box%.1fx%.1fx%.1f" % [ch.shape.size.x, ch.shape.size.y, ch.shape.size.z]
			elif ch is CollisionShape3D and ch.shape is CylinderShape3D:
				extra = " cylr%.2fh%.1f" % [ch.shape.radius, ch.shape.height]
			elif ch is CollisionShape3D and ch.shape is SphereShape3D:
				extra = " sphr%.2f" % ch.shape.radius
		var tag := "%s@(%.1f,%.1f,%.1f)%s" % [c.name, p.x, p.y, p.z, extra]
		if not seen.has(tag):
			seen[tag] = true
	var names: Array[String] = []
	for tag: String in seen:
		names.append(tag)
	names.sort()
	print("ROLLSCAN zone=%s corridor_bodies=%d %s" % [zone, names.size(), " | ".join(names).substr(0, 700)])
	# The nook box (1.7 x 1.7 m, 0..2.4 m high), layer 1.
	var nbox := BoxShape3D.new()
	nbox.size = Vector3(1.7, 2.4, 1.7)
	var nq := PhysicsShapeQueryParameters3D.new()
	nq.shape = nbox
	nq.transform = Transform3D(Basis(), Vector3(nook2.x, lo + 1.2, nook2.y))
	nq.collision_mask = 1
	nq.collide_with_bodies = true
	var nseen := {}
	for hit in space.intersect_shape(nq, 64):
		var c = hit.collider
		if c == null or c.name == "Walkable_col" or not (c is Node3D):
			continue
		var p: Vector3 = c.global_position
		nseen["%s@(%.1f,%.1f,%.1f)" % [c.name, p.x, p.y, p.z]] = true
	var nnames: Array[String] = []
	for tag: String in nseen:
		nnames.append(tag)
	nnames.sort()
	print("ROLLSCAN zone=%s nook_bodies=%d %s" % [zone, nnames.size(), " | ".join(nnames).substr(0, 500)])
	# Distances from the whole trough segment.
	var nearest_station := 999.0
	var station_name := ""
	for spec: Dictionary in def.stations + def.puzzles:
		if spec.has("at"):
			var arr: Array = spec.at
			var d := _seg(Vector3(float(arr[0]), 0.0, float(arr[2])), a, b)
			if d < nearest_station:
				nearest_station = d
				station_name = String(spec.get("id", "?"))
	var nearest_portal := 999.0
	for spec: Dictionary in def.portals:
		if spec.has("at"):
			var arr: Array = spec.at
			nearest_portal = minf(nearest_portal, _seg(Vector3(float(arr[0]), 0.0, float(arr[2])), a, b))
	var nearest_secret := 999.0
	var secret_name := ""
	for spec: Dictionary in def.secrets:
		if spec.has("at"):
			var arr: Array = spec.at
			var d := _seg(Vector3(float(arr[0]), 0.0, float(arr[2])), a, b)
			if d < nearest_secret:
				nearest_secret = d
				secret_name = String(spec.get("id", "?"))
	var nearest_friend := 999.0
	for spec: Dictionary in def.friends:
		if spec.has("at"):
			var arr: Array = spec.at
			nearest_friend = minf(nearest_friend, _seg(Vector3(float(arr[0]), 0.0, float(arr[2])), a, b))
	var nearest_landmark := 999.0
	var landmark: Dictionary = def.get("landmark", {})
	if landmark.has("at"):
		var arr: Array = landmark.at
		nearest_landmark = _seg(Vector3(float(arr[0]), 0.0, float(arr[2])), a, b)
	var nearest_trail := 999.0
	var trails: Array = def.get("trails", [])
	for t in trails:
		if not (t is Array) or t.size() < 2:
			continue
		if t[0] is Array:
			for i in t.size() - 1:
				nearest_trail = minf(nearest_trail, _seg_to_seg(Vector2(float(t[i][0]), float(t[i][1])), Vector2(float(t[i + 1][0]), float(t[i + 1][1])), a, b))
		else:
			nearest_trail = minf(nearest_trail, _seg(Vector3(float(t[0]), 0.0, float(t[1])), a, b))
	var d_hour := _seg(IslandHour.stand_position(def), a, b)
	var nearest_home := 999.0
	if is_instance_valid(game.island.ambient_life):
		var al = game.island.ambient_life
		for list in [al._hare_home, al._bird_home]:
			for h: Vector3 in list:
				nearest_home = minf(nearest_home, _seg(h, a, b))
	var nearest_gap := 999.0
	for g in root.get_tree().get_nodes_in_group("glide_gaps"):
		nearest_gap = minf(nearest_gap, _seg(g.global_position, a, b))
	var nearest_find := 999.0
	for f in game.island.finds:
		if is_instance_valid(f):
			nearest_find = minf(nearest_find, _seg(f.global_position, a, b))
	print("ROLLSCAN zone=%s segment_from=(%.1f,%.1f) to=(%.1f,%.1f) nook=(%.1f,%.1f) length=%.1f dist_nook=%.2f" % [
		zone, a.x, a.y, b.x, b.y, nook2.x, nook2.y, length, _flat2(nook2, b)])
	print("ROLLSCAN zone=%s barred station=%.2f (%s, bar>=8) portal=%.2f (bar>=6) secret=%.2f (%s, bar>=10.5) friend=%.2f landmark=%.2f trail=%.2f (bar>=3) find=%.2f (bar>=6? see notes)" % [
		zone, nearest_station, station_name, nearest_portal, nearest_secret, secret_name, nearest_friend, nearest_landmark, nearest_trail, nearest_find])
	print("ROLLSCAN zone=%s barred glide_gap=%.2f (bar>=6) ambient_home=%.2f (bar>=4) hourglass=%.2f (bar>=4)" % [zone, nearest_gap, nearest_home, d_hour])
	print("ROLLSCAN zone=%s all_ok=%s" % [zone, str(nearest_station >= 8.0 and nearest_portal >= 6.0 and nearest_secret >= 10.5 \
			and nearest_gap >= 6.0 and nearest_home >= 4.0 and d_hour >= 4.0 and nearest_trail >= 3.0)])


func _flat2(p: Vector2, q: Vector2) -> float:
	return (p - q).length()


func _seg(at: Vector3, a: Vector2, b: Vector2) -> float:
	var p := Vector2(at.x, at.z)
	var ab := b - a
	var t := clampf((p - a).dot(ab) / ab.length_squared(), 0.0, 1.0)
	return (p - (a + ab * t)).length()


func _seg_to_seg(p1: Vector2, p2: Vector2, a: Vector2, b: Vector2) -> float:
	var best := minf(minf(_seg(Vector3(p1.x, 0.0, p1.y), a, b), _seg(Vector3(p2.x, 0.0, p2.y), a, b)),
			minf(_seg(Vector3(a.x, 0.0, a.y), p1, p2), _seg(Vector3(b.x, 0.0, b.y), p1, p2)))
	# Proper crossing check.
	var d1 := (p2 - p1).cross(a - p1)
	var d2 := (p2 - p1).cross(b - p1)
	var d3 := (b - a).cross(p1 - a)
	var d4 := (b - a).cross(p2 - a)
	if ((d1 > 0.0 and d2 < 0.0) or (d1 < 0.0 and d2 > 0.0)) and ((d3 > 0.0 and d4 < 0.0) or (d3 < 0.0 and d4 > 0.0)):
		return 0.0
	return best
