extends "res://tools/qa/qa_base.gd"

## Piece 636 diagnostic: reproduce the qa_opening_loop Words walk to the sky
## lantern waypoints and report what stops the walker: steering or geometry.
## It walks with the same real input helper, then at the stop point prints the
## ground profile along the line to the waypoint and the colliders in a fan in
## front of the child.

const POINTS := [Vector3(-12, 0, 12), Vector3(-34, 0, -16), Vector3(-38, 0, -35)]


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


func _colliders_in_box(center: Vector3, size: Vector3) -> Array:
	var shape := BoxShape3D.new()
	shape.size = size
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
			var node := collider as Node3D
			var layer := 0
			if collider is CollisionObject3D:
				layer = (collider as CollisionObject3D).collision_layer
			hits.append("%s (layer %d)" % [str(node.get_path()).replace("/root/", ""), layer])
	return hits


func _scenario() -> void:
	await _skip_cinematic()
	await _seconds(0.6)
	_ensure_playing()
	if not await _travel_to("words"):
		_check(false, "the probe travels to Words")
		return
	_check(game.island.id == "words", "the probe is in Words")
	# Rim geometry vs the sky lantern trigger (within 5.0 m of DEST (-38,-38)).
	var dest := Vector2(-38.0, -38.0)
	var rim: PackedVector2Array = PackedVector2Array()
	if game.island.get("rim_outline") != null:
		rim = game.island.rim_outline
	var nearest := 999.0
	var nearest_at := Vector2.ZERO
	for p: Vector2 in rim:
		var d := p.distance_to(dest)
		if d < nearest:
			nearest = d
			nearest_at = p
	# Point in polygon on the rim lip.
	var inside := false
	var j := rim.size() - 1
	for i in rim.size():
		var a := rim[i]
		var b := rim[j]
		if ((a.y > dest.y) != (b.y > dest.y)) and dest.x < (b.x - a.x) * (dest.y - a.y) / (b.y - a.y) + a.x:
			inside = not inside
		j = i
	print("WORDS636 rim points=%d nearest_to_lantern=%.2f at=%s dest_inside_rim=%s rim_walls=%s lantern_gap_needed=5.0" % [rim.size(), nearest, str(nearest_at.round()), str(inside), str(game.island.get("rim_walls"))])
	_check(nearest > 0.0, "the Words rim outline is readable (%d points, nearest %.2f m to the lantern)" % [rim.size(), nearest])
	var points: Array[Vector3] = []
	for p: Vector3 in POINTS:
		points.append(Vector3(p.x, game.island._ground_at(p.x, p.z), p.z))
	# Start from the first waypoint like the opening loop does after the arch.
	explorer.global_position = points[0] + Vector3.UP * 0.1
	explorer.velocity = Vector3.ZERO
	await _frames(10)
	for i in range(1, points.size()):
		var from := explorer.global_position
		var ok: bool = await _walk_to(points[i], 1.8, 55.0)
		var now := explorer.global_position
		print("WORDS636 leg=%d target=%s ok=%s pos=%s ground=%.2f" % [i, str(points[i].round()), str(ok), str(now.round()), now.y])
		if not ok:
			# Ground profile along the straight line from the stop point to the target.
			var flat := Vector2(points[i].x - now.x, points[i].z - now.z)
			var dist := flat.length()
			var dir := flat / maxf(dist, 0.001)
			var profile: Array[String] = []
			for step in range(0, int(dist) + 1):
				var at := Vector2(now.x + dir.x * step, now.z + dir.y * step)
				profile.append("%dm:%.2f" % [step, game.island._ground_at(at.x, at.y)])
			print("WORDS636 ground_profile dist=%.1f %s" % [dist, " ".join(profile)])
			# Tall obstacle scan: a box at chest height in front of the child.
			for reach in [1.2, 2.2, 3.5, 5.0]:
				var at := Vector3(now.x + dir.x * reach, now.y + 0.9, now.z + dir.y * reach)
				var hits := _colliders_in_box(at, Vector3(1.4, 1.8, 1.4))
				print("WORDS636 box reach=%.1f at=%s hits=%s" % [reach, str(at.round()), str(hits)])
			# Straight ray from the eye toward the target at chest height.
			var eye := now + Vector3.UP * 0.9
			var aim := Vector3(points[i].x, now.y + 0.9, points[i].z)
			var ray := PhysicsRayQueryParameters3D.create(eye, aim, 0xFFFFFFFF)
			var hit: Dictionary = game.get_world_3d().direct_space_state.intersect_ray(ray)
			if hit.is_empty():
				print("WORDS636 ray eye_to_target clear")
			else:
				var c: Object = hit.get("collider")
				var name := str((c as Node).get_path()).replace("/root/", "") if c is Node else str(c)
				print("WORDS636 ray eye_to_target hit=%s at=%s dist=%.2f" % [name, str((hit.position as Vector3).round()), eye.distance_to(hit.position)])
			# Is there a clear line on either side (steering test)? Sample 8 directions.
			for angle in [0.0, 0.5, -0.5, 1.0, -1.0, 1.6, -1.6]:
				var a: float = atan2(dir.x, dir.y) + angle
				var side := Vector3(sin(a), 0.0, cos(a))
				var walkable := true
				for step in range(1, 7):
					var at := now + side * float(step)
					var gap: float = game.island._ground_at(at.x, at.z) - game.island._ground_at(now.x, now.z)
					if absf(gap) > 1.2 and step < 4:
						walkable = false
				print("WORDS636 side angle=%.1f walkable_first4m=%s" % [angle, str(walkable)])
	await _complete()
