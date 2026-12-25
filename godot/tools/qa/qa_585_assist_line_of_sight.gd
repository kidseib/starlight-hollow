# Piece 585 guard (aim through scenery):
#   585: the near-miss assist may run when the centre ray is blocked, but only
#   an assist target with a clear camera-to-target line of sight is accepted.
#   With a plain ZapTarget 5 m ahead (no named pill):
#     1. control: reticle on the target, one press zaps it;
#     2. an unmarked 1.9 m cube on the camera-to-target line 0.8 m in front of
#        it: the centre ray meets the cube, the assist cone still reaches the
#        target, the camera-to-target line is blocked, so a press leaves it
#        unzapped;
#     3. an unmarked 1.0 m cube in the same place: same result (no size rule);
#     4. a marked 1.4 m small prop (group "named_small_scenery") in the same
#        place: the line of sight ignores it, so the assist target is accepted
#        and one press zaps it.
#   Named small props (the `Click` pill) are covered by qa_556_d33_small_solid
#   and qa_585_aim_through_scenery.
#   godot --headless --path godot --script res://tools/qa/qa_585_assist_line_of_sight.gd -- <out>
extends "res://tools/qa/qa_base.gd"

var _zaps := [0]


func _clear_pending() -> void:
	explorer.pending_zap = false
	explorer.zap_buffer = 0.0


func _box_body(size: Vector3, at: Vector3, body_name: String, marked: bool) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = body_name
	body.collision_layer = 1
	body.collision_mask = 0
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	shape.shape = box
	body.add_child(shape)
	game.add_child(body)
	body.global_position = at
	if marked:
		body.add_to_group("named_small_scenery")
	return body


func _remove(body: Node) -> void:
	if is_instance_valid(body):
		body.queue_free()


func _tap_zap() -> void:
	_key(KEY_E, true)
	await _frames(3)
	_key(KEY_E, false)
	await _frames(14)


func _cname(col: Object) -> String:
	if col == null:
		return "none"
	if col is Node:
		return str(col.name)
	return str(col)


func _blocker_at(target_pos: Vector3) -> Vector3:
	var cam: Vector3 = explorer.camera.global_position
	var t: float = 0.8 / target_pos.distance_to(cam)
	return target_pos.lerp(cam, t)


func _scenario() -> void:
	await _skip_cinematic()
	for i in 2400:
		if not is_instance_valid(game.hud) or game.hud.get_node_or_null("FirstViewWarmupVeil") == null:
			break
		await _frames(1)
	await _seconds(0.6)
	_ensure_playing()
	await _frames(8)
	_clear_pending()
	explorer.third_person = true
	explorer.using_whisk = false
	explorer._apply_view()
	explorer._chase_started = false
	await _frames(4)
	var yaw0: float = explorer.rotation.y
	var fwd: Vector3 = Basis(Vector3.UP, yaw0) * Vector3(0, 0, -1)
	var base: Vector3 = explorer.global_position
	var spot := base + fwd * 5.0
	var ground_y: float = game.island._ground_at(spot.x, spot.z)
	var target := ZapTarget.new(Vector3(1.5, 2.0, 1.5))
	target.name = "QA585Target"
	game.add_child(target)
	target.global_position = Vector3(spot.x, ground_y + 1.6, spot.z)
	target.zapped.connect(func() -> void: _zaps[0] += 1)
	await _frames(2)
	var target_pos: Vector3 = target.global_position

	# 1. Control: reticle on the target, one press zaps it.
	_clear_pending()
	_aim_shot_at(target_pos)
	await _frames(26)
	print("P585 control ray=%s target_now=%s" % [_cname(explorer.aim.get_collider()), str(explorer.current_target == target)])
	_check(explorer.aim.get_collider() == target and explorer.current_target == target, "585 control: the reticle on the target aims at it (%s)" % _cname(explorer.aim.get_collider()))
	await _tap_zap()
	print("P585 control press zaps=%d" % _zaps[0])
	_check(_zaps[0] == 1, "585 control: one press with the reticle on the target zaps it (zaps=%d)" % _zaps[0])
	_clear_pending()
	_zaps[0] = 0

	# 2. Unmarked 1.9 m cube on the camera-to-target line, 0.8 m in front.
	var cube19 := _box_body(Vector3(1.9, 1.9, 1.9), _blocker_at(target_pos), "QA585Cube19", false)
	_clear_pending()
	_aim_shot_at(target_pos)
	await _frames(26)
	var los2: bool = explorer._named_line_of_sight(target)
	var assist2: bool = explorer._assist_target() == target
	print("P585 cube1.9 ray=%s blocked=%s target_now=%s los=%s assist=%s" % [
		_cname(explorer.aim.get_collider()), str(explorer.aim_blocked),
		str(explorer.current_target == target), str(los2), str(assist2)])
	_check(explorer.aim.get_collider() == cube19, "585 cube1.9: the centre ray meets the unmarked cube first (%s)" % _cname(explorer.aim.get_collider()))
	_check(explorer.aim_blocked, "585 cube1.9: the centre ray is blocked by the cube")
	_check(not los2, "585 cube1.9: the camera-to-target line is blocked by the cube")
	_check(assist2, "585 cube1.9: the assist cone still reaches the target behind the cube")
	_check(explorer.current_target != target, "585 cube1.9: the target behind the cube is not the current aim target")
	await _tap_zap()
	print("P585 cube1.9 press zaps=%d target_now=%s blocked=%s los=%s buffer=%.3f" % [_zaps[0], str(explorer.current_target == target), str(explorer.aim_blocked), str(explorer._named_line_of_sight(target)), explorer.zap_buffer])
	_check(_zaps[0] == 0, "585 cube1.9: a press through the unmarked 1.9 m cube zaps nothing (zaps=%d)" % _zaps[0])
	_clear_pending()
	_remove(cube19)
	await _frames(12)
	_clear_pending()

	# 3. Unmarked 1.0 m cube in the same place: no size rule.
	var cube10 := _box_body(Vector3(1.0, 1.0, 1.0), _blocker_at(target_pos), "QA585Cube10", false)
	_clear_pending()
	_aim_shot_at(target_pos)
	await _frames(26)
	var los3: bool = explorer._named_line_of_sight(target)
	var assist3: bool = explorer._assist_target() == target
	print("P585 cube1.0 ray=%s blocked=%s target_now=%s los=%s assist=%s" % [
		_cname(explorer.aim.get_collider()), str(explorer.aim_blocked),
		str(explorer.current_target == target), str(los3), str(assist3)])
	_check(explorer.aim.get_collider() == cube10, "585 cube1.0: the centre ray meets the unmarked cube first (%s)" % _cname(explorer.aim.get_collider()))
	_check(explorer.aim_blocked, "585 cube1.0: the centre ray is blocked by the cube")
	_check(not los3, "585 cube1.0: the camera-to-target line is blocked by the cube")
	_check(assist3, "585 cube1.0: the assist cone still reaches the target behind the cube")
	_check(explorer.current_target != target, "585 cube1.0: the target behind the cube is not the current aim target")
	await _tap_zap()
	print("P585 cube1.0 press zaps=%d target_now=%s blocked=%s los=%s buffer=%.3f" % [_zaps[0], str(explorer.current_target == target), str(explorer.aim_blocked), str(explorer._named_line_of_sight(target)), explorer.zap_buffer])
	_check(_zaps[0] == 0, "585 cube1.0: a press through the unmarked 1.0 m cube zaps nothing (zaps=%d)" % _zaps[0])
	_clear_pending()
	_remove(cube10)
	await _frames(12)
	_clear_pending()

	# 4. Marked 1.4 m small prop in the same place: line of sight ignores it.
	var marked := _box_body(Vector3(1.4, 1.4, 0.4), _blocker_at(target_pos), "QA585Marked", true)
	_clear_pending()
	_aim_shot_at(target_pos)
	await _frames(26)
	var los4: bool = explorer._named_line_of_sight(target)
	var assist4: bool = explorer._assist_target() == target
	print("P585 marked ray=%s blocked=%s target_now=%s los=%s assist=%s" % [
		_cname(explorer.aim.get_collider()), str(explorer.aim_blocked),
		str(explorer.current_target == target), str(los4), str(assist4)])
	_check(explorer.aim.get_collider() == marked, "585 marked: the centre ray meets the marked prop first (%s)" % _cname(explorer.aim.get_collider()))
	_check(explorer.aim_blocked, "585 marked: the centre ray is blocked by the marked prop")
	_check(los4, "585 marked: the camera-to-target line ignores the marked small prop")
	_check(assist4, "585 marked: the assist cone reaches the target behind the marked prop")
	await _tap_zap()
	print("P585 marked press zaps=%d" % _zaps[0])
	_check(_zaps[0] == 1, "585 marked: a blocked centre ray with a marked small prop still zaps on one press (zaps=%d)" % _zaps[0])
	_clear_pending()
	_remove(marked)
	_complete()
