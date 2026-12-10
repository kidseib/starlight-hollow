extends "res://tools/qa/qa_base.gd"

## Prints what the grip maths needs: the right arm bone points in world space and
## each held prop's own bounds in its local space.
##
## Run: qa.ps1 -Scenario tools/qa/qa_hold_dump.gd

func _scenario() -> void:
	await _skip_cinematic()
	for i in 2400:
		if game.hud.get_node_or_null("FirstViewWarmupVeil") == null:
			break
		await _frames(1)
	await _seconds(1.0)
	var ex = game.explorer
	_check(ex.body_skeleton != null, "the body skeleton is found")
	var sk: Skeleton3D = ex.body_skeleton
	for bone_name in ["upper_arm.R", "forearm.R", "hand.R"]:
		var i := sk.find_bone(bone_name)
		if i < 0:
			print("HOLD_BONE %s missing" % bone_name)
			continue
		var xf := sk.global_transform * sk.get_bone_global_pose(i)
		print("HOLD_BONE %s origin=%s x=%s y=%s z=%s" % [
			bone_name, str(xf.origin), str(xf.basis.x), str(xf.basis.y), str(xf.basis.z)])
	var hand := sk.find_bone("hand.R")
	for prop: Node3D in [ex.held_blaster, ex.held_whisk]:
		if prop == null:
			continue
		var box := AABB()
		var first := true
		for part in prop.find_children("*", "MeshInstance3D", true, false):
			var item := part as MeshInstance3D
			if item.mesh == null:
				continue
			var one: AABB = item.mesh.get_aabb()
			one.position *= item.transform.basis.get_scale()
			one.size *= item.transform.basis.get_scale()
			one.position += item.transform.origin
			box = one if first else box.merge(one)
			first = false
		print("HOLD_PROP %s scale=%s local_aabb_pos=%s size=%s" % [
			prop.name, str(prop.scale), str(box.position), str(box.size)])
		if hand >= 0:
			var xf := sk.global_transform * sk.get_bone_global_pose(hand)
			print("HOLD_GAP %s to_hand=%.3f" % [prop.name, prop.global_position.distance_to(xf.origin)])
	_check(true, "the dump is written")
