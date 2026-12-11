extends "res://tools/qa/qa_base.gd"

## Stills for the Falls ground pass (165), from the child's own camera.
##
## The default view is the 4 m chase camera, so every shot here is the frame a
## child plays in, at her height, not a free camera and not the eye. Four looks
## at the zone: the middle from the arrival, the worn steps, the wind column's
## foot, and one low shot of the ground at 2.6 m, which is the size a child sees
## a clump or a flower.
##
## Run windowed: the engine grab needs a real frame.

const OUT := "docs/qa/165-falls-look"


func _scenario() -> void:
	if DisplayServer.get_name() == "headless":
		_check(false, "the stills probe needs a window")
		return
	# Start the game the way a child does. Without this the explorer is never in
	# control, the chase camera stays at her eye, and every still is a lens with
	# no child and no 4 m of ground behind her.
	await _wait_control()
	if not await _go("falls", true):
		_check(false, "the probe reaches the Falls")
		return
	var island = game.island
	var ex = game.explorer
	await _seconds(1.6)
	var dress: Node3D = island.falls_dress
	_check(is_instance_valid(dress), "the Falls carries its ground dressing")
	var batches := 0
	var instances := 0
	if is_instance_valid(dress):
		for child in dress.get_children():
			var batch := child as MultiMeshInstance3D
			if batch == null or batch.multimesh == null:
				continue
			batches += 1
			instances += batch.multimesh.instance_count
	print("LOOK_DRESS batches=%d instances=%d" % [batches, instances])
	_check(batches >= 5, "the dressing is at least five batched draws (%d)" % batches)
	_check(instances >= 200, "the dressing has at least 200 pieces of ground (%d)" % instances)
	# No collider was added: every piece is decoration under one node, and none
	# of them is a body. This is the reason the walk in to the shelf is safe.
	var bodies := 0
	if is_instance_valid(dress):
		for item in dress.find_children("*", "CollisionObject3D", true, false):
			bodies += 1
	print("LOOK_DRESS bodies=%d" % bodies)
	_check(bodies == 0, "the dressing adds no collider (%d bodies)" % bodies)
	await _walk_clear(Vector3(4.2, 0.0, 29.0), Vector3(4.2, 0.0, 26.2))

	# 1. The middle, from where a child arrives. She stands at 29, not at the
	# spawn ring at 32: the chase camera needs 4 m behind her, and behind the
	# spawn the ground falls away, so a stand there photographs her eye, not the
	# view she plays in.
	await _stand(Vector2(0.0, 29.0))
	await _turn_to(Vector3(0.0, 1.0, 23.0), 0.04)
	await _seconds(1.0)
	await _capture("165-01-middle")
	print("LOOK_SHOT 165-01 stand=%s cam=%s third=%s blocked=%s" % [
		str(ex.global_position.round()), str(ex.camera.global_position.round()),
		str(ex.third_person), str(ex.camera_blocked),
	])

	# 2. The worn steps and the way up to the mill door.
	await _stand(Vector2(2.2, 27.4))
	await _turn_to(Vector3(0.0, 1.5, 22.0), 0.04)
	await _seconds(1.0)
	await _capture("165-02-steps")

	# 3. The wind column's foot: the marked ring, the flag stones and the posts,
	#    shot up the column's own axis so the perch's stone foot stays to the
	#    right of the frame and does not hide the ring.
	await _stand(Vector2(11.2, 28.4))
	await _turn_to(Vector3(11.0, 0.9, 24.0), 0.04)
	await _seconds(1.0)
	await _capture("165-03-wind-ring")

	# 4. The ground close up, 2.6 m in front of her boots.
	await _stand(Vector2(-1.8, 28.8))
	await _seconds(0.4)
	_aim_at(ex.global_position + Vector3(0, -1.05, 0) + (-ex.global_transform.basis.z) * 2.6)
	await _seconds(0.6)
	await _capture("165-04-ground-close")

	# 5. The bank, so the left side of the middle shows its stones and flowers.
	await _stand(Vector2(-0.4, 27.6))
	await _turn_to(Vector3(-5.6, 0.9, 25.4), 0.04)
	await _seconds(1.0)
	await _capture("165-05-bank")
	print("LOOK_STILLS out=%s shots=5" % OUT)


## Put her on the ground at a spot and clear the velocity, so the chase camera
## settles behind her before the frame is saved.
func _stand(at: Vector2) -> void:
	var ex = game.explorer
	ex.global_position = Vector3(at.x, game.island._ground_at(at.x, at.y) + 0.10, at.y)
	ex.velocity = Vector3.ZERO
	await _frames(6)


## Nothing but the terrain stands on the worn way in, at ankle and at waist
## height. A decoration that had a body would show up here first.
func _walk_clear(from: Vector3, to: Vector3) -> void:
	var space: PhysicsDirectSpaceState3D = game.island.get_world_3d().direct_space_state
	var blocked := 0
	for step in 8:
		var t := float(step) / 7.0
		var point := from.lerp(to, t)
		for height: float in [0.35, 1.05]:
			var query := PhysicsRayQueryParameters3D.create(
				Vector3(point.x, game.island._ground_at(point.x, point.z) + height, point.z),
				Vector3(point.x, game.island._ground_at(point.x, point.z) + height, point.z) + Vector3(0, 0, -0.12),
				1,
			)
			var hit := space.intersect_ray(query)
			if not hit.is_empty():
				blocked += 1
	print("LOOK_WALK samples=16 blocked=%d" % blocked)
	_check(blocked == 0, "the worn way in to the shelf is clear at ankle and waist height (%d blocked)" % blocked)
