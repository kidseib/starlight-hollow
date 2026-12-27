extends "res://tools/qa/qa_base.gd"

## Piece 627: before/after stills for the three overhead places where the chase
## camera used to pass through or sit behind the object. Run with `--before`
## (the camera rule as it was at 626) or `--after` (the 627 rule: start-sphere
## overlap test in explorer.gd and the gate occluders in island_runtime.gd).
## The stills go to the out dir given on the command line.

const SPHERE_R := 0.22
const HEAD_H := 1.45
const CAM_OFFSET := Vector3(0.85, 1.8, 4.0)
const ORBIT_LIMIT := 0.9
const PITCH_LIMIT := 1.32
const AIM_REACH := 16.0
const POSES := [
	["bridge-gate", Vector3(-19.45, -1.90, 3.95), 2.75, -0.35],
	["market-lane", Vector3(4.20, -0.55, -1.40), 0.0, -0.90],
	["cove-arch", Vector3(-29.40, -1.25, -0.15), 0.0, 0.0],
]


func _scenario() -> void:
	var before := "--before" in OS.get_cmdline_user_args()
	await _skip_cinematic()
	await _wait_control()
	await _seconds(0.6)
	_ensure_playing()
	await _frames(10)
	var cam: Camera3D = explorer.camera
	# 627b: one extra --after shot at the Cove arch leg base, with the child where
	# the new leg-base collider stops it. The 627 pose (-29.40, -1.25, -0.15) is
	# 0.46 m from the leg axis, inside the 0.54 m collider, so the physics lifts
	# the teleported child onto the base top there. This shot has the feet on
	# the stop boundary (0.87 m from the axis), on the ground, facing the leg.
	var shots: Array = POSES.duplicate()
	if not before:
		shots.append(["cove-arch-stop", Vector3(-29.62, -1.25, -0.50), -2.57, 0.0])
	for p in shots:
		var tag := "before" if before else "after"
		var feet: Vector3 = p[1]
		var yaw: float = p[2]
		var pitch: float = p[3]
		explorer.set_physics_process(true)
		explorer.set_process(true)
		explorer.global_position = feet + Vector3(0, 0.05, 0)
		explorer.rotation.y = yaw
		explorer.look_pitch = pitch
		await _frames(20)
		if before:
			# The 626 rule: a concave cast that starts in contact reports no hit,
			# so only the cast from the head along the arm is considered.
			var head := explorer.global_position + Vector3(0, HEAD_H, 0)
			var offset: Vector3 = Basis(Vector3.RIGHT, clampf(pitch, -ORBIT_LIMIT, ORBIT_LIMIT)) * CAM_OFFSET
			var desired: Vector3 = head + Basis(Vector3.UP, explorer.rotation.y) * offset
			var space := explorer.get_world_3d().direct_space_state
			var q := PhysicsShapeQueryParameters3D.new()
			var sph := SphereShape3D.new()
			sph.radius = SPHERE_R
			q.shape = sph
			q.collision_mask = 1 | 128
			q.exclude = [explorer.get_rid()]
			q.transform = Transform3D(Basis(), head)
			q.motion = desired - head
			var cast := space.cast_motion(q)
			var safe := clampf(cast[0], 0.0, 1.0) if cast.size() > 0 else 1.0
			var target := head + (desired - head) * safe
			var gq := PhysicsRayQueryParameters3D.create(target + Vector3(0, 3.0, 0), target - Vector3(0, 6.0, 0), 1, [explorer.get_rid()])
			var gh := space.intersect_ray(gq)
			if not gh.is_empty():
				target.y = maxf(target.y, (gh.position as Vector3).y + 0.35)
			explorer.set_physics_process(false)
			explorer.set_process(false)
			# The fixed rule hides the body while the camera sits in the head (the
			# frames just before); the 626 arm at full length shows it.
			if is_instance_valid(explorer.body):
				explorer.body.visible = true
			var look: Vector3 = Basis(Vector3.UP, explorer.rotation.y) * Basis(Vector3.RIGHT, clampf(pitch, -PITCH_LIMIT, PITCH_LIMIT)) * Vector3(0, 0, -1)
			var focus: Vector3 = head + look * AIM_REACH
			cam.global_position = target
			if target.distance_to(focus) > 0.05:
				cam.look_at(focus, Vector3.UP)
			await _frames(4)
			print("STILL627 %s %s feet=%s cam=%s arm=%.2f safe=%.3f body=%s" % [p[0], tag, str(explorer.global_position), str(cam.global_position), cam.global_position.distance_to(head), safe, str(explorer.body.visible if is_instance_valid(explorer.body) else "n/a")])
			await _capture("627-%s-%s" % [p[0], tag])
		else:
			await _seconds(0.7)
			await _frames(4)
			var head2 := explorer.global_position + Vector3(0, HEAD_H, 0)
			print("STILL627 %s %s feet=%s cam=%s arm=%.2f body=%s" % [p[0], tag, str(explorer.global_position), str(cam.global_position), cam.global_position.distance_to(head2), str(explorer.body.visible if is_instance_valid(explorer.body) else "n/a")])
			await _capture("627-%s-%s" % [p[0], tag])
	explorer.set_physics_process(true)
	explorer.set_process(true)
	_complete()
