# 647c hand check: a FunPass orb directly behind the child and a lantern ahead.
# Third person and first person, one press each. Prints only; not a suite probe.
# Run: Godot --headless --audio-driver Dummy --qa-no-focus-pause --path godot \
#        --script <this file>
extends "res://tools/qa/qa_base.gd"

var _lantern_zaps := [0]
var _orb_zaps := [0]


func _look_dir_of(ex) -> Vector3:
	return Basis(Vector3.UP, ex.rotation.y) * Basis(Vector3.RIGHT, clampf(ex.look_pitch, -1.32, 1.32)) * Vector3(0, 0, -1)


func _aim_at(point: Vector3) -> void:
	var eye: Vector3 = explorer.camera.global_position
	if explorer.third_person:
		eye = explorer.global_position + Vector3(0, 1.45, 0)
	var offset := point - eye
	explorer.rotation.y = atan2(-offset.x, -offset.z)
	explorer.look_pitch = atan2(offset.y, Vector2(offset.x, offset.z).length())
	explorer.camera.rotation.x = explorer.look_pitch


func _cam_ray_hit(span: float) -> Object:
	var cam: Camera3D = explorer.camera
	var fwd: Vector3 = -cam.global_basis.z
	var q := PhysicsRayQueryParameters3D.create(cam.global_position, cam.global_position + fwd * span, 3, [explorer.get_rid()])
	var hit: Dictionary = explorer.get_world_3d().direct_space_state.intersect_ray(q)
	return hit.get("collider")


func _stand_at(x: float, z: float) -> void:
	var space: PhysicsDirectSpaceState3D = explorer.get_world_3d().direct_space_state
	var query := PhysicsRayQueryParameters3D.new()
	query.from = Vector3(x, 90.0, z)
	query.to = Vector3(x, -90.0, z)
	query.collision_mask = 1
	var hit: Dictionary = space.intersect_ray(query)
	var y: float = float(hit.position.y) + 0.06 if not hit.is_empty() else 0.0
	explorer.global_position = Vector3(x, y, z)
	explorer.velocity = Vector3.ZERO
	for i in 90:
		await physics_frame
		if explorer.is_on_floor():
			break
	await _frames(6)


func _scenario() -> void:
	await _skip_cinematic()
	for i in 2400:
		if game.hud.get_node_or_null("FirstViewWarmupVeil") == null:
			break
		await _frames(1)
	await _seconds(0.5)
	_ensure_playing()
	var ex = explorer
	game._travel("grove")
	await _seconds(3.0)
	await _frames(20)
	ex.third_person = true
	ex._apply_view()
	ex._chase_started = false
	var puff := game.island.find_child("SqueakPuff1", true, false) as Node3D
	var puff_target_pos := Vector3(26.13506, 0.515295, 13.20668)
	if puff != null:
		for ch in puff.get_children():
			if ch is ZapTarget:
				puff_target_pos = ch.global_position
	await _stand_at(puff_target_pos.x + 0.5, puff_target_pos.z)
	# yaw so she looks toward -x (the way qa_third_person's steep-down look leaves it)
	ex.rotation.y = PI * 0.5
	ex.look_pitch = 0.0
	var fun = game.island.fun_pass
	var orb_node: Node3D = null
	var orb_target: ZapTarget = null
	if fun != null:
		for pk in fun.pickups:
			var n: Node3D = pk.node
			if n != null and n.name == "FunPickup26":
				orb_node = n
	if orb_node != null:
		for ch in orb_node.get_children():
			if ch is ZapTarget:
				orb_target = ch
	_check(orb_node != null and orb_target != null, "the Grove orb FunPickup26 is there")
	if orb_node == null or orb_target == null:
		_complete()
		return
	orb_target.zapped.connect(func() -> void: _orb_zaps[0] += 1)
	# Wait for the orb's bob to reach its top (it rises and falls +-0.11 m), so
	# a camera ray behind her back passes through it as it did in qa_third_person.
	await _frames(4)
	var orb_hi := -1.0e9
	for i in 150:
		await physics_frame
		orb_hi = maxf(orb_hi, orb_target.global_position.y)
	for i in 150:
		await physics_frame
		if orb_target.global_position.y >= orb_hi - 0.02:
			break
	await _frames(1)
	var head: Vector3 = ex.global_position + Vector3(0, 1.45, 0)
	var behind: float = (orb_target.global_position - head).dot(_look_dir_of(ex))
	print("HAND647C orb=%s orb_y=%.2f behind_dot=%.2f (negative = behind her back) head=%s" % [
		str(orb_target.global_position.round()), orb_target.global_position.y, behind, str(head.round())])
	# The lantern: the clean-target spot of qa_third_person, 10 m out and up 0.6 rad.
	var up_ahead: Vector3 = Basis(Vector3.UP, ex.rotation.y) * Basis(Vector3.RIGHT, 0.6) * Vector3(0, 0, -1)
	var lantern := ZapTarget.new(Vector3(0.4, 0.4, 0.4))
	lantern.name = "HandCheckLantern"
	game.add_child(lantern)
	lantern.global_position = head + up_ahead * 10.0
	lantern.zapped.connect(func() -> void: _lantern_zaps[0] += 1)
	await _frames(4)
	# --- third person: put the reticle (the screen centre) on the lantern, the way
	# a player aims: nudge yaw and pitch until the camera centre ray hits it.
	_aim_at(lantern.global_position)
	await _frames(3)
	var steps := 0
	for it in 14:
		steps = it
		var cam: Camera3D = ex.camera
		var cf: Vector3 = -cam.global_basis.z
		var to_l: Vector3 = (lantern.global_position - cam.global_position).normalized()
		var dyaw: float = wrapf(atan2(-to_l.x, -to_l.z) - atan2(-cf.x, -cf.z), -PI, PI)
		var dpitch: float = asin(clampf(to_l.y, -1.0, 1.0)) - asin(clampf(cf.y, -1.0, 1.0))
		if absf(dyaw) < 0.002 and absf(dpitch) < 0.002:
			break
		ex.rotation.y += dyaw
		ex.look_pitch = clampf(ex.look_pitch + dpitch, -1.32, 1.32)
		await _frames(2)
	print("HAND647C 3P reticle on lantern after %d steps look_pitch=%.3f yaw=%.3f" % [steps, ex.look_pitch, ex.rotation.y])
	await _frames(3)
	var cam_hit: Object = _cam_ray_hit(16.0)
	print("HAND647C 3P before aim_hit=%s current=%s cam_ray_hit=%s lantern_zaps=%d orb_zaps=%d" % [
		str(ex.aim.get_collider()), str(ex.current_target), str(cam_hit), _lantern_zaps[0], _orb_zaps[0]])
	ex.pending_zap = true
	await _frames(3)
	print("HAND647C 3P press lantern_zaps=%d orb_zaps=%d orb_still_in=%s current=%s" % [
		_lantern_zaps[0], _orb_zaps[0], str(fun.pickups.has(orb_target.get_parent().get_parent()) or orb_node.is_inside_tree()), str(ex.current_target)])
	_check(_lantern_zaps[0] == 1, "third person: the lantern ahead took the zap (%d)" % _lantern_zaps[0])
	_check(_orb_zaps[0] == 0, "third person: the orb behind her back was left alone (%d zaps)" % _orb_zaps[0])
	# --- first person
	ex.toggle_view()
	await _frames(8)
	_aim_at(lantern.global_position)
	await _frames(3)
	print("HAND647C 1P before aim_hit=%s current=%s third=%s lantern_zaps=%d orb_zaps=%d" % [
		str(ex.aim.get_collider()), str(ex.current_target), str(ex.third_person), _lantern_zaps[0], _orb_zaps[0]])
	ex.pending_zap = true
	await _frames(3)
	print("HAND647C 1P press lantern_zaps=%d orb_zaps=%d current=%s" % [
		_lantern_zaps[0], _orb_zaps[0], str(ex.current_target)])
	_check(_lantern_zaps[0] == 2, "first person: the lantern ahead took the zap (%d)" % _lantern_zaps[0])
	_check(_orb_zaps[0] == 0, "first person: the orb behind her back was left alone (%d zaps)" % _orb_zaps[0])
	ex.toggle_view()
	lantern.queue_free()
	ex.pending_zap = false
	await _frames(2)
	_complete()
