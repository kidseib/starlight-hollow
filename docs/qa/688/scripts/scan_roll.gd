extends "res://tools/qa/qa_base.gd"

## Piece 688: clearance scan for the Grove push-roll stand, from real colliders.
## Candidate: trough line (34, 4) -> (34, -5), ring at (34, -5), nook at
## (36.6, -5). Prints ground heights, every layer-1 body inside the corridor
## box, and distances to every listed thing.

const FROM := Vector2(34.0, 4.0)
const TO := Vector2(34.0, -5.0)
const NOOK := Vector2(36.6, -5.0)


func _scenario() -> void:
	await _skip_cinematic()
	explorer.set_active(true)
	await _seconds(0.5)
	game._load_island("grove")
	var until := Time.get_ticks_msec() + 30000
	while Time.get_ticks_msec() < until:
		if is_instance_valid(game.island) and game.island.id == "grove" and explorer.active \
				and not bool(game.travel_queued) and game.find_child("LoadingSplash", true, false) == null:
			break
		await process_frame
	await _seconds(1.0)
	print("ROLLSCAN island=%s" % str(game.island.id))
	var space := explorer.get_world_3d().direct_space_state
	var def: Dictionary = game.island.definition
	# Ground along the trough line (ray on layer 1, and terrain only on layer 4).
	var lo := 999.0
	var hi := -999.0
	var line := ""
	for k in 10:
		var p := FROM.lerp(TO, float(k) / 9.0)
		var ray := PhysicsRayQueryParameters3D.create(Vector3(p.x, 80.0, p.y), Vector3(p.x, -40.0, p.y), 1)
		var hit := space.intersect_ray(ray)
		var y: float = float(hit.position.y) if not hit.is_empty() else 0.0
		lo = minf(lo, y)
		hi = maxf(hi, y)
		line += "%.2f " % y
	print("ROLLSCAN ground_along_trough: %s(min=%.2f max=%.2f diff=%.2f)" % [line, lo, hi, hi - lo])
	for at: Vector2 in [FROM, TO, NOOK]:
		var ray := PhysicsRayQueryParameters3D.create(Vector3(at.x, 80.0, at.y), Vector3(at.x, -40.0, at.y), 1)
		var hit := space.intersect_ray(ray)
		print("ROLLSCAN ground at (%.1f, %.1f) = %.2f" % [at.x, at.y, float(hit.position.y) if not hit.is_empty() else 0.0])
	# Corridor box, layer 1: x 32.0..38.6, z -6.4..5.4, up to 8 m high.
	var box := BoxShape3D.new()
	var centre := Vector3(35.3, 3.0, -0.5)
	box.size = Vector3(7.2, 6.0, 12.4)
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
		var tag := "%s@(%.1f,%.1f,%.1f)" % [c.name, p.x, p.y, p.z]
		if not seen.has(tag):
			seen[tag] = true
	var names: Array[String] = []
	for tag: String in seen:
		names.append(tag)
	names.sort()
	print("ROLLSCAN corridor_bodies=%d %s" % [names.size(), " ".join(names).substr(0, 600)])
	# Layers 2 (ZapTarget) and 16 (bank) and 128 (camera) in the corridor too.
	for mask in [2, 16, 128]:
		var qq := PhysicsShapeQueryParameters3D.new()
		qq.shape = box
		qq.transform = Transform3D(Basis(), centre)
		qq.collision_mask = mask
		qq.collide_with_bodies = true
		var hits := space.intersect_shape(qq, 32)
		var tags: Array[String] = []
		for hit in hits:
			var c = hit.collider
			if c != null and c is Node3D:
				tags.append("%s@(%.1f,%.1f,%.1f)" % [c.name, c.global_position.x, c.global_position.y, c.global_position.z])
		print("ROLLSCAN corridor_mask%d=%d %s" % [mask, hits.size(), " ".join(tags).substr(0, 300)])
	# Distances to everything listed in the zone.
	var ring := Vector3(TO.x, 0.0, TO.y)
	var nook := Vector3(NOOK.x, 0.0, NOOK.y)
	var mid := Vector3((FROM.x + TO.x) * 0.5, 0.0, (FROM.y + TO.y) * 0.5)
	var rows: Array[String] = []
	for spec: Dictionary in def.portals:
		if spec.has("at"):
			rows.append("portal %s (%.1f)" % [str(spec.get("to", spec.get("destination", "?"))), _d(spec, mid)])
	for spec: Dictionary in def.stations + def.puzzles:
		if spec.has("at"):
			rows.append("%s %s (%.1f)" % ["station" if def.stations.has(spec) else "puzzle", str(spec.get("id", "?")), _d(spec, mid)])
	for spec: Dictionary in def.secrets:
		if spec.has("at"):
			rows.append("secret %s (%.1f)" % [str(spec.get("id", "?")), _d(spec, mid)])
	for spec: Dictionary in def.friends:
		if spec.has("at"):
			rows.append("friend %s (%.1f)" % [str(spec.get("id", "?")), _d(spec, mid)])
	var landmark: Dictionary = def.get("landmark", {})
	if landmark.has("at"):
		rows.append("landmark %s (%.1f)" % [str(landmark.get("id", "?")), _d(landmark, mid)])
	var hour_at: Vector3 = IslandHour.stand_position(def)
	rows.append("hourglass (%.1f,%.1f,%.1f) d=%.1f" % [hour_at.x, hour_at.y, hour_at.z, _flat(hour_at, mid)])
	print("ROLLSCAN distances_from_mid: %s" % " | ".join(rows))
	if is_instance_valid(game.island.ambient_life):
		var al = game.island.ambient_life
		var near := 999.0
		for list in [al._hare_home, al._bird_home]:
			for h: Vector3 in list:
				near = minf(near, _flat(h, mid))
				near = minf(near, _flat(h, nook))
		print("ROLLSCAN nearest_ambient_home=%.1f m (homes hares=%d birds=%d)" % [near, al._hare_home.size(), al._bird_home.size()])
	var gaps := root.get_tree().get_nodes_in_group("glide_gaps")
	for g in gaps:
		print("ROLLSCAN glide_gap at (%.1f,%.1f,%.1f) d_mid=%.1f" % [g.global_position.x, g.global_position.y, g.global_position.z, _flat(g.global_position, mid)])
	for f in game.island.finds:
		if is_instance_valid(f):
			print("ROLLSCAN find at (%.1f,%.1f,%.1f) d_mid=%.1f" % [f.global_position.x, f.global_position.y, f.global_position.z, _flat(f.global_position, mid)])
	var spawn := AdventureContent.vec(def.spawn)
	var centre2 := AdventureContent.vec(def.center)
	print("ROLLSCAN spawn_to_ring=%.1f m spawn_to_mid=%.1f m centre_to_mid=%.1f m" % [_flat(spawn, ring), _flat(spawn, mid), _flat(centre2, mid)])
	# Is the stand in the arrival view? Forward from spawn toward centre.
	var fwd := (centre2 - spawn)
	fwd.y = 0.0
	fwd = fwd.normalized()
	var to_mid := mid - spawn
	to_mid.y = 0.0
	print("ROLLSCAN arrival_angle_to_mid=%.1f deg, dist=%.1f m" % [rad_to_deg(acos(clampf(fwd.normalized().dot(to_mid.normalized()), -1.0, 1.0))), to_mid.length()])
	_complete()


func _flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


func _d(spec: Dictionary, at: Vector3) -> float:
	var arr: Array = spec.at
	return Vector2(float(arr[0]) - at.x, float(arr[2]) - at.z).length()
