extends "res://tools/qa/qa_base.gd"

## Which bone is the right hand, and where is it in world space? Prints every
## bone whose name mentions a hand or an arm, with its global origin.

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
	var skeleton: Skeleton3D = ex.body_skeleton
	_note("BONES count=%d body_scale=%s skeleton_scale=%s" % [skeleton.get_bone_count(), str(ex.body.scale), str(skeleton.scale)])
	for index in skeleton.get_bone_count():
		var bone_name := skeleton.get_bone_name(index)
		var lower := bone_name.to_lower()
		if not (lower.contains("hand") or lower.contains("arm") or lower.contains("wrist")):
			continue
		var origin: Vector3 = skeleton.global_transform * skeleton.get_bone_global_pose(index).origin
		_note("BONE %d %s origin=%s" % [index, bone_name, str(origin)])
	_note("BODY at=%s" % str(ex.global_position))
	_check(true, "the bone list printed")
