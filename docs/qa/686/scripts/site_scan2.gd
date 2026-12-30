extends "res://tools/qa/qa_base.gd"

## Piece 686: clearance strip for the chosen glide gap footprint in Grove
## (take-off near (-16.5, -10), landing terrace out to about (-35, -10)).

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
	var space := explorer.get_world_3d().direct_space_state
	var shape := SphereShape3D.new()
	shape.radius = 2.0
	for x in range(-42, -2, 2):
		for z in [-11, -10, -9]:
			var ray := PhysicsRayQueryParameters3D.create(Vector3(x, 80.0, z), Vector3(x, -40.0, z), 1)
			var hit_g := space.intersect_ray(ray)
			var h: float = float(hit_g.position.y) if not hit_g.is_empty() else 0.0
			var names: Array[String] = []
			for lift in [1.2, 3.0, 4.6]:
				var q := PhysicsShapeQueryParameters3D.new()
				q.shape = shape
				q.transform = Transform3D(Basis(), Vector3(x, h + lift, z))
				q.collision_mask = 1
				q.collide_with_bodies = true
				q.collide_with_areas = false
				for hit in space.intersect_shape(q, 16):
					var c = hit.collider
					if c == null or c.name == "Walkable_col":
						continue
					var p: Vector3 = c.global_position if c is Node3D else Vector3.ZERO
					var tag := "%s@%.1f,%.1f,%.1f" % [c.name, p.x, p.y, p.z]
					if not names.has(tag):
						names.append(tag)
			if not names.is_empty():
				print("STRIP x=%d z=%d h=%.2f %s" % [x, z, h, " ".join(names).substr(0, 200)])
	print("STRIP done")
	_complete()
