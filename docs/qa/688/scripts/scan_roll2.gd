extends "res://tools/qa/qa_base.gd"

## Piece 688: what is the one body in the candidate corridor, and where exactly?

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
	shape.radius = 1.6
	for x in range(28, 43, 2):
		for z in range(-11, 9, 2):
			var ray := PhysicsRayQueryParameters3D.create(Vector3(x, 80.0, z), Vector3(x, -40.0, z), 1)
			var hg := space.intersect_ray(ray)
			var h: float = float(hg.position.y) if not hg.is_empty() else 0.0
			var q := PhysicsShapeQueryParameters3D.new()
			q.shape = shape
			q.transform = Transform3D(Basis(), Vector3(x, h + 1.0, z))
			q.collision_mask = 1
			q.collide_with_bodies = true
			var tags: Array[String] = []
			for hit in space.intersect_shape(q, 16):
				var c = hit.collider
				if c == null or c.name == "Walkable_col" or not (c is Node3D):
					continue
				var extra := ""
				for ch in c.get_children():
					if ch is CollisionShape3D and ch.shape is BoxShape3D:
						extra = "box%.1fx%.1fx%.1f" % [ch.shape.size.x, ch.shape.size.y, ch.shape.size.z]
					elif ch is CollisionShape3D and ch.shape is CylinderShape3D:
						extra = "cylr%.2fh%.1f" % [ch.shape.radius, ch.shape.height]
					elif ch is CollisionShape3D and ch.shape is CapsuleShape3D:
						extra = "capr%.2fh%.1f" % [ch.shape.radius, ch.shape.height]
				var p: Vector3 = c.global_position
				var tag := "%s%s@(%.1f,%.1f,%.1f)%s" % [c.name, "/" + str(c.get_parent().name) if c.get_parent() != null else "", p.x, p.y, p.z, extra]
				if not tags.has(tag):
					tags.append(tag)
			if not tags.is_empty():
				print("GRID x=%d z=%d h=%.2f %s" % [x, z, h, " ".join(tags).substr(0, 180)])
	_complete()
