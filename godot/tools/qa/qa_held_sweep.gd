extends "res://tools/qa/qa_base.gd"

## Placement sweep for the held Starbolt: six rotations in the right hand, one
## still each, so the grip can be chosen by eye instead of by guess.
##
## Run: qa.ps1 -Scenario tools/qa/qa_held_sweep.gd

const VARIANTS := [
	[0.0, 0.0, 0.0],
	[0.0, 90.0, 0.0],
	[0.0, -90.0, 0.0],
	[-90.0, 0.0, 0.0],
	[0.0, 0.0, 90.0],
	[0.0, 180.0, 0.0],
]


func _scenario() -> void:
	await _skip_cinematic()
	for i in 2400:
		if game.hud.get_node_or_null("FirstViewWarmupVeil") == null:
			break
		await _frames(1)
	var ex = game.explorer
	for i in 120:
		if ex.is_on_floor():
			break
		await physics_frame
	await _frames(8)
	var prop: Node3D = ex.held_blaster
	_check(prop != null, "the child carries a held Starbolt")
	if prop == null:
		return
	prop.visible = true
	_note("SWEEP bone=%s prop_scale=%s" % [ex.held_blaster_bone.bone_name, str(prop.scale)])
	for index in VARIANTS.size():
		var angles: Array = VARIANTS[index]
		prop.rotation = Vector3(deg_to_rad(angles[0]), deg_to_rad(angles[1]), deg_to_rad(angles[2]))
		await _frames(4)
		var box := _bounds(prop)
		_note("SWEEP %d rot=%s size=%s at=%s" % [index, str(angles), str(box.size), str(prop.global_position)])
		await _capture("sweep-%d" % index)


func _bounds(root: Node3D) -> AABB:
	var box := AABB()
	var first := true
	for node in root.find_children("*", "MeshInstance3D", true, false):
		var mesh := node as MeshInstance3D
		if mesh == null or mesh.mesh == null:
			continue
		var local := mesh.global_transform * mesh.get_aabb()
		box = local if first else box.merge(local)
		first = false
	return box
