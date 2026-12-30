extends "res://tools/qa/qa_base.gd"

## Piece 689a: clearance scan around the Grove glide gap for the rebuilt jump
## chain. Grid of ground heights and layer-1 bodies (sphere r 1.5 at three
## lifts above the ground) over x in [-60, 24], z in [-44, 24], step 2 m.
## Prints only cells with a body other than Walkable_col.

const GAP_AT := Vector2(-18.0, -10.0)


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
	shape.radius = 1.5
	var hits := 0
	for x in range(-60, 26, 2):
		for z in range(-44, 26, 2):
			var ray := PhysicsRayQueryParameters3D.create(Vector3(x, 80.0, z), Vector3(x, -40.0, z), 1)
			var hit_g := space.intersect_ray(ray)
			var h: float = float(hit_g.position.y) if not hit_g.is_empty() else -999.0
			if h < -900.0:
				print("CLIMBSCAN x=%d z=%d noground" % [x, z])
				continue
			var names: Array[String] = []
			for lift in [1.0, 2.6, 4.3]:
				var q := PhysicsShapeQueryParameters3D.new()
				q.shape = shape
				q.transform = Transform3D(Basis(), Vector3(x, h + lift, z))
				q.collision_mask = 1
				q.collide_with_bodies = true
				q.collide_with_areas = false
				for hit in space.intersect_shape(q, 24):
					var c = hit.collider
					if c == null or c.name == "Walkable_col":
						continue
					var p: Vector3 = c.global_position if c is Node3D else Vector3.ZERO
					var tag := "%s@%.1f,%.1f,%.1f" % [c.name, p.x, p.y, p.z]
					if not names.has(tag):
						names.append(tag)
			if not names.is_empty():
				hits += 1
				print("CLIMBSCAN x=%d z=%d h=%.2f %s" % [x, z, h, " ".join(names).substr(0, 220)])
	print("CLIMBSCAN done gap_at=%s gap_body=%s cells_with_body=%d" % [str(GAP_AT), str(game.island.get("glide_gap") != null), hits])
	# Ground heights along the gap axis and two side lines through the ledge.
	for z in [-10]:
		var line := ""
		for x in range(-40, 24, 2):
			var ray := PhysicsRayQueryParameters3D.create(Vector3(x, 80.0, z), Vector3(x, -40.0, z), 1)
			var hit := space.intersect_ray(ray)
			line += "%.2f " % (float(hit.position.y) if not hit.is_empty() else -99.0)
		print("CLIMBSCAN ground z=%d x=-40..22: %s" % [z, line])
	for x in [-18, -14, -10]:
		var line := ""
		for z in range(-40, 24, 2):
			var ray := PhysicsRayQueryParameters3D.create(Vector3(x, 80.0, z), Vector3(x, -40.0, z), 1)
			var hit := space.intersect_ray(ray)
			line += "%.2f " % (float(hit.position.y) if not hit.is_empty() else -99.0)
		print("CLIMBSCAN ground x=%d z=-40..22: %s" % [x, line])
	_complete()
