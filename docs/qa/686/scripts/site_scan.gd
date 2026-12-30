extends "res://tools/qa/qa_base.gd"

## Piece 686: pick a clear site in Letterleaf Grove for the glide gap.
## Prints terrain height and nearby layer-1 bodies for a grid of candidates.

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
	print("SITE island=%s" % str(game.island.id))
	var space := explorer.get_world_3d().direct_space_state
	var shape := SphereShape3D.new()
	shape.radius = 5.5
	for x in range(-30, 31, 10):
		for z in range(-30, 31, 10):
			var ray := PhysicsRayQueryParameters3D.create(Vector3(x, 80.0, z), Vector3(x, -40.0, z), 1)
			var hit_g := space.intersect_ray(ray)
			var h: float = float(hit_g.position.y) if not hit_g.is_empty() else 0.0
			var q := PhysicsShapeQueryParameters3D.new()
			q.shape = shape
			q.transform = Transform3D(Basis(), Vector3(x, h + 3.5, z))
			q.collision_mask = 1
			q.collide_with_bodies = true
			q.collide_with_areas = false
			var hits := space.intersect_shape(q, 24)
			var names: Array[String] = []
			for hit in hits:
				var c = hit.collider
				if c == null:
					continue
				var p: Vector3 = c.global_position if c is Node3D else Vector3.ZERO
				names.append("%s@%.0f,%.0f" % [c.name, p.x, p.z])
			print("SITE x=%d z=%d h=%.2f n=%d %s" % [x, z, h, hits.size(), " ".join(names).substr(0, 180)])
	_complete()
