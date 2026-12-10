extends "res://tools/qa/qa_base.gd"

## The pond rim from the real chase camera at the child's own height: the child
## stands on the bank above the pond and the camera looks down at the rim.
##
## Run: qa.ps1 -Scenario tools/qa/qa_pond_chase.gd

func _scenario() -> void:
	await _skip_cinematic()
	for i in 2400:
		if game.hud.get_node_or_null("FirstViewWarmupVeil") == null:
			break
		await _frames(1)
	if not await _go("meadow", false):
		_check(false, "the probe reaches the meadow")
		return
	await _seconds(1.5)
	var ex = game.explorer
	var meadow := _meadow()
	_check(meadow != null, "the meadow node is found")
	_check(ex.third_person, "third person is the default view")

	# Stand on the south bank, 4 m back from the water, facing the pond.
	var at := Vector3(-16.0, 0.0, 18.0)
	var ground: float = meadow.height_at(at.x, at.z)
	ex.global_position = Vector3(at.x, ground + 0.05, at.z)
	ex.velocity = Vector3.ZERO
	ex.rotation.y = 0.0
	ex.look_pitch = -0.30
	await _frames(40)
	_check(ex.is_on_floor(), "the child stands on the bank")
	_check(ex.camera_distance > 2.0, "the chase camera is behind the child (%.2f m)" % ex.camera_distance)
	await _capture("pond-rim-chase")

	# A second frame from the east bank, so the ring is seen from two sides.
	at = Vector3(-8.0, 0.0, 8.0)
	ground = meadow.height_at(at.x, at.z)
	ex.global_position = Vector3(at.x, ground + 0.05, at.z)
	ex.velocity = Vector3.ZERO
	ex.rotation.y = PI * 0.5
	ex.look_pitch = -0.28
	await _frames(40)
	_check(ex.is_on_floor(), "the child stands on the east bank")
	await _capture("pond-rim-chase-east")


func _meadow() -> Node:
	for node in game.find_children("*", "Node3D", true, false):
		if node.has_method("height_at"):
			return node
	return null
