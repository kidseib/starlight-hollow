extends "res://tools/qa/qa_base.gd"

## Stills for the Words glade pass (167), from the child's own camera.
##
## The default view is the 4 m chase camera, so every shot is the frame a child
## plays in at dusk. Four looks: the arrival, the left flank with the kerb and the
## straw, the ground close up at 2.6 m, and the right flank with the coral bushes
## and the page stones.
##
## Run windowed: the engine grab needs a real frame.

const OUT := "docs/qa/167-words-look"


func _scenario() -> void:
	if DisplayServer.get_name() == "headless":
		_check(false, "the stills probe needs a window")
		return
	await _wait_control()
	if not await _go("words", true):
		_check(false, "the probe reaches the Words glade")
		return
	await _seconds(1.8)
	var island = game.island
	var ex = game.explorer
	var dress: Node3D = island.words_dress
	_check(is_instance_valid(dress), "the glade carries its dress")
	var batches := 0
	var instances := 0
	if is_instance_valid(dress):
		for child in dress.get_children():
			var batch := child as MultiMeshInstance3D
			if batch == null or batch.multimesh == null:
				continue
			batches += 1
			instances += batch.multimesh.instance_count
	print("LOOK_DRESS zone=words batches=%d instances=%d" % [batches, instances])
	_check(batches >= 5, "the glade dressing is at least five batched draws (%d)" % batches)
	_check(instances >= 200, "the glade dressing has at least 200 pieces of ground (%d)" % instances)
	var bodies := 0
	if is_instance_valid(dress):
		for item in dress.find_children("*", "CollisionObject3D", true, false):
			bodies += 1
	print("LOOK_DRESS zone=words bodies=%d" % bodies)
	_check(bodies == 0, "the glade dressing adds no collider (%d bodies)" % bodies)
	# The worn way in stays clear at ankle and waist height: no piece of the dress
	# has a body, and this is the record of it on the path a child walks.
	_walk_clear(Vector3(0.0, 0.0, 26.0), Vector3(0.0, 0.0, 33.0))

	# 1. The arrival, down the middle of the glade.
	await _stand(Vector2(0.0, 31.2))
	_aim_at(Vector3(0.0, 1.2, 12.0))
	await _seconds(1.2)
	await _capture("167-01-words-arrival")

	# 2. The left flank: the kerb line, the straw drifts and the coral bushes.
	await _stand(Vector2(-4.2, 29.6))
	_aim_at(Vector3(-11.0, 1.4, 25.0))
	await _seconds(1.2)
	await _capture("167-02-words-flank")

	# 3. The ground close up, 2.6 m in front of her boots.
	await _stand(Vector2(-4.6, 28.8))
	await _seconds(0.4)
	_aim_at(ex.global_position + Vector3(0, -1.05, 0) + (-ex.global_transform.basis.z) * 2.6)
	await _seconds(0.8)
	await _capture("167-03-words-ground")

	# 4. The right flank with the page stones standing in the field.
	await _stand(Vector2(6.2, 30.4))
	_aim_at(Vector3(14.0, 2.0, 26.0))
	await _seconds(1.2)
	await _capture("167-04-words-page-stones")
	print("LOOK_STILLS out=%s shots=4" % OUT)


func _stand(at: Vector2) -> void:
	var ex = game.explorer
	ex.global_position = Vector3(at.x, game.island._ground_at(at.x, at.y) + 0.10, at.y)
	ex.velocity = Vector3.ZERO
	await _frames(6)


func _walk_clear(from: Vector3, to: Vector3) -> void:
	var space: PhysicsDirectSpaceState3D = game.island.get_world_3d().direct_space_state
	var blocked := 0
	for step in 8:
		var t := float(step) / 7.0
		var point := from.lerp(to, t)
		for height: float in [0.35, 1.05]:
			var ground: float = game.island._ground_at(point.x, point.z)
			var query := PhysicsRayQueryParameters3D.create(
				Vector3(point.x, ground + height, point.z),
				Vector3(point.x, ground + height, point.z) + Vector3(0, 0, -0.12),
				1,
			)
			if not space.intersect_ray(query).is_empty():
				blocked += 1
	print("LOOK_WALK samples=16 blocked=%d" % blocked)
	_check(blocked == 0, "the worn way in is clear at ankle and waist height (%d blocked)" % blocked)
