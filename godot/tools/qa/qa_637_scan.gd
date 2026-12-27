extends "res://tools/qa/qa_base.gd"

## Piece 637 scan: print the Words plateau, its rim outline and colliders near
## the old sky lantern ground point (-38, -38), so the new plinth point can be
## chosen on measured ground.

var rim: PackedVector2Array = PackedVector2Array()


func _travel_to(id: String) -> bool:
	game.progress.zone = id
	game.progress.write()
	game._travel(id)
	for i in 900:
		await _frames(1)
		if is_instance_valid(game.island) and game.island.id == id and not game.travel_queued:
			break
	await _seconds(0.8)
	_ensure_playing()
	await _frames(8)
	return is_instance_valid(game.island) and game.island.id == id


func _inside(p: Vector2) -> bool:
	var inside := false
	var j := rim.size() - 1
	for i in rim.size():
		var a := rim[i]
		var b := rim[j]
		if ((a.y > p.y) != (b.y > p.y)) and p.x < (b.x - a.x) * (p.y - a.y) / (b.y - a.y) + a.x:
			inside = not inside
		j = i
	return inside


func _rim_gap(p: Vector2) -> float:
	var nearest := 999.0
	for i in rim.size():
		var a := rim[i]
		var b := rim[(i + 1) % rim.size()]
		var q := Geometry2D.get_closest_point_to_segment(p, a, b)
		nearest = minf(nearest, p.distance_to(q))
	return nearest


func _colliders(center: Vector3, radius: float) -> Array:
	var shape := SphereShape3D.new()
	shape.radius = radius
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = shape
	query.transform = Transform3D(Basis.IDENTITY, center)
	query.collision_mask = 0xFFFFFFFF
	query.collide_with_bodies = true
	query.collide_with_areas = false
	var hits: Array = []
	for hit: Dictionary in game.get_world_3d().direct_space_state.intersect_shape(query, 24):
		var collider: Object = hit.get("collider")
		if collider is Node3D:
			var layer := 0
			if collider is CollisionObject3D:
				layer = (collider as CollisionObject3D).collision_layer
			var label := "%s (L%d)" % [str((collider as Node3D).get_path()).replace("/root/", ""), layer]
			if not hits.has(label):
				hits.append(label)
	return hits


func _scenario() -> void:
	await _skip_cinematic()
	await _seconds(0.6)
	_ensure_playing()
	if not await _travel_to("words"):
		_check(false, "the probe travels to Words")
		return
	rim = game.island.rim_outline
	var old_dest := Vector2(-38.0, -38.0)
	print("SCAN637 rim_points=%d old_dest_inside=%s old_dest_rim_gap=%.2f" % [rim.size(), str(_inside(old_dest)), _rim_gap(old_dest)])
	# Rim points near the old spot, in order around the lip.
	for p: Vector2 in rim:
		if p.distance_to(old_dest) < 14.0:
			print("SCAN637 rimpt %s d_old=%.2f" % [str(p.round()), p.distance_to(old_dest)])
	# Ground grid and inside/gap for candidates.
	for z in range(-36, -24, 2):
		var line := "SCAN637 grid z=%d:" % z
		for x in range(-42, -28, 2):
			var p := Vector2(float(x), float(z))
			line += " x%d h=%.2f%s" % [x, game.island._ground_at(float(x), float(z)), "i" if _inside(p) and _rim_gap(p) > 1.2 else ("." if _inside(p) else "o")]
		print(line)
	for cand: Vector2 in [Vector2(-35, -31), Vector2(-34, -30), Vector2(-34, -29), Vector2(-33, -29), Vector2(-32, -28), Vector2(-35, -30), Vector2(-36, -31), Vector2(-33, -31)]:
		var gy: float = game.island._ground_at(cand.x, cand.y)
		var wy: float = game.world.height_at(cand.x, cand.y)
		var hits := _colliders(Vector3(cand.x, gy + 0.9, cand.y), 2.6)
		print("SCAN637 cand %s inside=%s rim_gap=%.2f ground=%.2f world_h=%.2f d_old=%.2f colliders=%s" % [str(cand.round()), str(_inside(cand)), _rim_gap(cand), gy, wy, cand.distance_to(old_dest), str(hits)])
	_complete()
