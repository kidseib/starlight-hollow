extends "res://tools/qa/qa_base.gd"

## The Falls after the 171 look pass, from the child's own chase camera.
##
## Three frames: where she arrives and the whole middle reads; the play distance
## a few steps in, at her height, which is the size the new flag apron is seen
## at; and the shelf top looking down, where the apron's line and the worn way
## cross the zone. Also reads both ground dresses out of the live scene, because
## the draw count of the Peaks dress was recorded nowhere before this pass.
##
## Run windowed: the engine grab needs a real frame.

const OUT := "docs/qa/171-falls-look-2"


func _scenario() -> void:
	if DisplayServer.get_name() == "headless":
		_check(false, "the stills probe needs a window")
		return
	await _wait_control()
	if not await _go("falls", true):
		_check(false, "the probe reaches the Falls")
		return
	var island = game.island
	var ex = game.explorer
	await _seconds(1.6)
	var falls := _dress_count(island.falls_dress)
	print("DRESS_DRAWS falls=%d pieces=%d" % [int(falls[0]), int(falls[1])])
	_check(int(falls[0]) > 0, "the Falls dress is batched (%d draws)" % int(falls[0]))
	_check(int(falls[1]) > 200, "the Falls dress carries its ground (%d pieces)" % int(falls[1]))
	var bodies := 0
	if is_instance_valid(island.falls_dress):
		for item in island.falls_dress.find_children("*", "CollisionObject3D", true, false):
			bodies += 1
	print("DRESS_BODIES falls=%d" % bodies)
	# 184 gave the path apron its own body, so the dress carries exactly one
	# collider and it is the paving; the planting still adds none.
	_check(bodies == 1, "the Falls dress carries only the apron body (%d bodies)" % bodies)

	# 1. Where she arrives: the middle, the worn way and the new apron.
	await _stand(Vector2(0.0, 31.2))
	await _turn_to(Vector3(0.0, 1.1, 24.0), 0.04)
	await _seconds(1.0)
	await _capture("171-01-arrival-wide")
	print("DRESS_SHOT 171-01 stand=%s cam=%s chase=%s" % [
		str(ex.global_position.round()), str(ex.camera.global_position.round()), str(ex.third_person),
	])

	# 2. Play distance, walking in: the apron at the size a child reads it.
	await _stand(Vector2(2.4, 28.8))
	await _turn_to(Vector3(2.2, 1.0, 24.6), 0.04)
	await _seconds(1.0)
	await _capture("171-02-play-distance")
	print("DRESS_SHOT 171-02 stand=%s cam=%s" % [
		str(ex.global_position.round()), str(ex.camera.global_position.round()),
	])

	# 3. From the shelf top, looking down over the way in: the apron, the kerb
	#    and the drifts, which is the frame that says whether the middle has a
	#    line through it or is still one sheet.
	var top: float = float(island.ledge.top) if is_instance_valid(island.ledge) else 3.19
	ex.global_position = Vector3(4.2, island._ground_at(4.2, 24.0) + top + 0.10, 24.0)
	ex.velocity = Vector3.ZERO
	await _frames(6)
	_aim_at(Vector3(1.2, 0.6, 30.2))
	await _seconds(1.0)
	await _capture("171-03-shelf-down")
	print("DRESS_SHOT 171-03 stand=%s cam=%s top=%.2f" % [
		str(ex.global_position.round()), str(ex.camera.global_position.round()), top,
	])

	# The Peaks dress lives in another zone, so the draw count has to be read
	# there. Nothing about it is changed by this pass.
	if await _go("peaks", true):
		await _seconds(1.0)
		var peaks := _dress_count(game.island.peaks_dress)
		print("DRESS_DRAWS peaks=%d pieces=%d" % [int(peaks[0]), int(peaks[1])])
		_check(int(peaks[0]) > 0, "the Peaks dress is batched (%d draws)" % int(peaks[0]))
	else:
		_check(false, "the probe reaches the Peaks to read its dress")
	print("DRESS_STILLS out=%s shots=3" % OUT)


func _stand(at: Vector2) -> void:
	var ex = game.explorer
	ex.global_position = Vector3(at.x, game.island._ground_at(at.x, at.y) + 0.10, at.y)
	ex.velocity = Vector3.ZERO
	await _frames(6)


## Draws and pieces of one dress node: each `MultiMeshInstance3D` child is one
## draw call, whatever its instance count.
func _dress_count(dress: Node3D) -> Array:
	if not is_instance_valid(dress):
		return [0, 0]
	var draws := 0
	var pieces := 0
	for child in dress.get_children():
		var batch := child as MultiMeshInstance3D
		if batch == null or batch.multimesh == null:
			continue
		draws += 1
		pieces += batch.multimesh.instance_count
	return [draws, pieces]
