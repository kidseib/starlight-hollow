extends "res://tools/qa/qa_base.gd"

## Stills and safety checks for the Peaks field pass (166) and the perch the wind
## column pays, from the child's own camera.
##
## The default view is the 4 m chase camera, so every shot is the frame a child
## plays in, at her height. Three looks at the Peaks (arrival, the left flank, the
## ground close) and two at the perch (from the ground, and the view from the top,
## which is the reward the climb buys).
##
## The perch checks are the point of the run: she lands on the cap, she stands on
## it, she can walk off it, and she is not trapped at the bottom. The dressing adds
## no collider, so these must behave exactly as they did in 162.
##
## Run windowed: the engine grab needs a real frame.

const OUT := "docs/qa/166-peaks-look"
const PEAKS_STAND := Vector3(0.0, 0.0, 31.2)
const PEAKS_LOOK := Vector3(0.0, 1.4, 12.0)
const PERCH := Vector3(14.0, 0.0, 24.0)
const PERCH_HEIGHT := 6.4

var perch_top := 0.0


func _scenario() -> void:
	if DisplayServer.get_name() == "headless":
		_check(false, "the stills probe needs a window")
		return
	await _wait_control()
	# 1. The Peaks field, from where a child arrives.
	if not await _go("peaks", true):
		_check(false, "the probe reaches the Peaks")
		return
	await _seconds(1.8)
	var island = game.island
	var ex = game.explorer
	var dress: Node3D = island.peaks_dress
	_check(is_instance_valid(dress), "the Peaks carries its field dressing")
	var batches := 0
	var instances := 0
	if is_instance_valid(dress):
		for child in dress.get_children():
			var batch := child as MultiMeshInstance3D
			if batch == null or batch.multimesh == null:
				continue
			batches += 1
			instances += batch.multimesh.instance_count
	print("LOOK_DRESS zone=peaks batches=%d instances=%d" % [batches, instances])
	_check(batches >= 5, "the Peaks dressing is at least five batched draws (%d)" % batches)
	_check(instances >= 200, "the Peaks dressing has at least 200 pieces of ground (%d)" % instances)
	var bodies := 0
	if is_instance_valid(dress):
		for item in dress.find_children("*", "CollisionObject3D", true, false):
			bodies += 1
	print("LOOK_DRESS zone=peaks bodies=%d" % bodies)
	_check(bodies == 0, "the Peaks dressing adds no collider (%d bodies)" % bodies)

	await _stand(Vector2(PEAKS_STAND.x, PEAKS_STAND.z))
	await _turn_to(PEAKS_LOOK, 0.04)
	await _seconds(1.0)
	await _capture("166-01-peaks-field")

	# 2. The left flank, where the snow and the ice stand.
	await _stand(Vector2(-7.0, 30.0))
	await _turn_to(Vector3(-14.0, 1.0, 24.0), 0.04)
	await _seconds(1.0)
	await _capture("166-02-peaks-flank")

	# 3. The ground close up, 2.6 m in front of her boots: the size a child sees a
	#    snow patch or a shard at.
	await _stand(Vector2(-4.6, 28.8))
	await _seconds(0.4)
	_aim_at(ex.global_position + Vector3(0, -1.05, 0) + (-ex.global_transform.basis.z) * 2.6)
	await _seconds(0.6)
	await _capture("166-03-peaks-ground")

	# 4. The perch, from the ground in the Falls, and the perch's own counts.
	if not await _go("falls", true):
		_check(false, "the probe reaches the Falls for the perch")
		return
	await _seconds(1.8)
	island = game.island
	ex = game.explorer
	var perch: Node3D = island.wind_perch
	_check(is_instance_valid(perch), "the Falls carries the wind perch")
	perch_top = float(perch.get_meta("top", PERCH_HEIGHT)) if is_instance_valid(perch) else PERCH_HEIGHT
	var perch_dress: Node3D = island.perch_dress
	_check(is_instance_valid(perch_dress), "the perch carries its dressing")
	var perch_bodies := 0
	if is_instance_valid(perch_dress):
		for item in perch_dress.find_children("*", "CollisionObject3D", true, false):
			perch_bodies += 1
	print("LOOK_PERCH top=%.2f ground=%.2f bodies=%d" % [perch_top, float(perch.get_meta("top", 0.0)) - PERCH_HEIGHT, perch_bodies])
	_check(perch_bodies == 0, "the perch dressing adds no collider (%d bodies)" % perch_bodies)

	# Nine metres off and aimed at the cap's lip, not at the foot: a stand 4 m away
	# with the target below her eye pitched the camera at the grass and the tower
	# was a cut corner of the frame.
	await _stand(Vector2(6.8, 30.8))
	_aim_at(Vector3(PERCH.x, perch_top + 0.4, PERCH.z))
	await _seconds(1.6)
	await _capture("166-04-perch-from-ground")

	# 5. Landing, standing, and the view from the top.
	ex.global_position = Vector3(PERCH.x, perch_top + 2.2, PERCH.z)
	ex.velocity = Vector3.ZERO
	await _seconds(1.4)
	var landed := float(ex.global_position.y)
	print("LOOK_PERCH landed=%.2f top=%.2f dy=%+.2f floor=%s" % [landed, perch_top, landed - perch_top, str(ex.is_on_floor())])
	_check(absf(landed - perch_top) < 0.35, "she lands on the perch cap (%.2f against %.2f)" % [landed, perch_top])
	_check(ex.is_on_floor(), "she stands on the perch cap")
	# The view she earns: stand at the west lip and look out at her own eye height.
	# Aimed down at the ground, the chase camera rose above her head and the shot
	# was a plan of the cap, not the Falls.
	ex.global_position = Vector3(PERCH.x - 0.95, perch_top + 0.05, PERCH.z)
	ex.velocity = Vector3.ZERO
	await _frames(6)
	_aim_at(Vector3(0.0, perch_top - 1.3, 25.6))
	await _seconds(2.2)
	await _capture("166-05-view-from-perch")
	print("LOOK_SHOT 166-05 stand=%s cam=%s blocked=%s" % [
		str(ex.global_position.round()), str(ex.camera.global_position.round()), str(ex.camera_blocked),
	])

	# 6. Walking off. She leaves the cap under her own forward input and reaches
	#    the ground, then she can walk on: a drop she cannot leave would show here.
	await _turn_to(Vector3(PERCH.x + 3.0, 1.0, PERCH.z), 0.04)
	await _seconds(0.4)
	var before: Vector3 = ex.global_position
	await _hold(KEY_W, 2.4)
	await _seconds(1.0)
	var after: Vector3 = ex.global_position
	var ground_below: float = island._ground_at(after.x, after.z)
	print("LOOK_PERCH walkoff from=%s to=%s ground=%.2f dropped=%.2f floor=%s" % [
		str(before.round()), str(after.round()), ground_below, before.y - after.y, str(ex.is_on_floor()),
	])
	_check(after.y < perch_top - 2.0, "she leaves the cap when she walks off (%.2f from %.2f)" % [after.y, before.y])
	_check(after.y < ground_below + 1.2, "she comes down to the ground, not into a pocket (%.2f against %.2f)" % [after.y, ground_below])
	var away: Vector3 = ex.global_position
	await _hold(KEY_W, 1.2)
	await _seconds(0.4)
	var moved := Vector2(ex.global_position.x - away.x, ex.global_position.z - away.z).length()
	print("LOOK_PERCH free walk=%.2f" % moved)
	_check(moved > 0.6, "she can walk away from the foot of the perch (%.2f m)" % moved)
	# The way in is the wind column's mouth and the air between it and the cap.
	# Nothing new stands in it: no collider was added, so the probes here are the
	# record, not the proof.
	_clear_air(Vector3(11.4, perch_top + 0.9, 24.0), Vector3(PERCH.x - 0.9, perch_top + 0.9, PERCH.z))
	_clear_air(Vector3(11.0, 1.0, 24.0), Vector3(11.0, perch_top + 1.2, 24.0))
	print("LOOK_STILLS out=%s shots=5" % OUT)


## Put her on the ground at a spot and clear the velocity, so the chase camera
## settles behind her before the frame is saved.
func _stand(at: Vector2) -> void:
	var ex = game.explorer
	ex.global_position = Vector3(at.x, game.island._ground_at(at.x, at.y) + 0.10, at.y)
	ex.velocity = Vector3.ZERO
	await _frames(6)


func _clear_air(from: Vector3, to: Vector3) -> void:
	var space: PhysicsDirectSpaceState3D = game.island.get_world_3d().direct_space_state
	var query := PhysicsRayQueryParameters3D.create(from, to, 1)
	var hit := space.intersect_ray(query)
	print("LOOK_AIR from=%s to=%s blocked=%s" % [str(from.round()), str(to.round()), str(not hit.is_empty())])
	_check(hit.is_empty(), "the air between the wind column and the perch cap is clear")
