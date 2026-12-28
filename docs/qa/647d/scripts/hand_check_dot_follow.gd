# 647d hand check: the shot's answer follows the reticle dot.
#   1. third person: reticle in the sky 12 degrees above a target -> press -> no zap;
#   2. third person: reticle 1.8 m beside a target -> press -> no zap;
#   3. third person: reticle on a lantern ahead, a FunPass orb 1.55 m behind her
#      head -> press -> the lantern zaps, the orb is left alone;
#   4. first person: the same sky and beside presses, then on a target -> zaps.
# Prints only; not a suite probe. Run: Godot --headless --audio-driver Dummy
#   --qa-no-focus-pause --path godot --script <this file>
extends "res://tools/qa/qa_base.gd"

const SKY_DEG := 12.0
const BESIDE_M := 1.8

var _zaps := {}


func _aim_at(point: Vector3) -> void:
	var eye: Vector3 = explorer.camera.global_position
	if explorer.third_person:
		eye = explorer.global_position + Vector3(0, 1.45, 0)
	var offset := point - eye
	explorer.rotation.y = atan2(-offset.x, -offset.z)
	explorer.look_pitch = atan2(offset.y, Vector2(offset.x, offset.z).length())
	explorer.camera.rotation.x = explorer.look_pitch


## Third person: nudge yaw and pitch the way a player aims until the camera
## centre ray passes through `point`.
func _reticle_to(point: Vector3) -> int:
	_aim_at(point)
	await _frames(3)
	var steps := 0
	for it in 24:
		steps = it
		var cam: Camera3D = explorer.camera
		var cf: Vector3 = -cam.global_basis.z
		var to_p: Vector3 = (point - cam.global_position).normalized()
		var dyaw: float = wrapf(atan2(-to_p.x, -to_p.z) - atan2(-cf.x, -cf.z), -PI, PI)
		var dpitch: float = asin(clampf(to_p.y, -1.0, 1.0)) - asin(clampf(cf.y, -1.0, 1.0))
		if absf(dyaw) < 0.001 and absf(dpitch) < 0.001:
			break
		explorer.rotation.y += dyaw
		explorer.look_pitch = clampf(explorer.look_pitch + dpitch, -1.32, 1.32)
		await _frames(2)
	return steps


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


func _make(name_: String, box: float, at: Vector3) -> ZapTarget:
	var t := ZapTarget.new(Vector3(box, box, box))
	t.name = name_
	game.add_child(t)
	t.global_position = at
	_zaps[name_] = 0
	t.zapped.connect(func() -> void: _zaps[name_] += 1)
	return t


func _press() -> void:
	explorer.pending_zap = true
	await _frames(4)
	explorer.pending_zap = false


func _settle() -> void:
	explorer.pending_zap = false
	await _seconds(0.6)
	await _frames(4)


func _ahead(yaw: float, up_rad: float, dist: float, head: Vector3) -> Vector3:
	return head + Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, up_rad) * Vector3(0, 0, -1) * dist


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
	ex.rotation.y = PI * 0.5
	ex.look_pitch = 0.0
	var fun = game.island.fun_pass
	var orb_target: ZapTarget = null
	if fun != null:
		for pk in fun.pickups:
			var n: Node3D = pk.node
			if n != null and n.name == "FunPickup26":
				for ch in n.get_children():
					if ch is ZapTarget:
						orb_target = ch
	_check(orb_target != null, "the Grove orb FunPickup26 is there")
	if orb_target == null:
		_complete()
		return
	_zaps["orb"] = 0
	orb_target.zapped.connect(func() -> void: _zaps["orb"] += 1)
	await _frames(6)
	var yaw: float = ex.rotation.y
	var head: Vector3 = ex.global_position + Vector3(0, 1.45, 0)
	var behind: float = (orb_target.global_position - head).dot(Basis(Vector3.UP, yaw) * Vector3(0, 0, -1))
	print("HAND647D orb=%s behind_dot=%.2f (negative = behind her back) head=%s" % [str(orb_target.global_position.round()), behind, str(head.round())])
	# Targets 10 m out in open air (the qa_third_person clean spot, 0.6 rad up, and
	# two spots near it so each case has its own target).
	var sky_seed := _make("HandSkySeed", 0.5, _ahead(yaw, 0.7, 10.0, head))
	var beside_post := _make("HandBesidePost", 0.5, _ahead(yaw, 0.35, 10.0, head))
	var lantern := _make("HandLantern", 0.4, _ahead(yaw, 0.6, 10.0, head))
	await _frames(4)
	var right: Vector3 = Basis(Vector3.UP, yaw) * Vector3(1, 0, 0)
	# Direction from the head to the sky seed: the sky point is 12 degrees above it.
	var to_seed: Vector3 = (sky_seed.global_position - head).normalized()
	var sky_point: Vector3 = head + Basis(right.cross(-to_seed).normalized() * -1.0, deg_to_rad(SKY_DEG)) * to_seed * 10.0
	var beside_point: Vector3 = beside_post.global_position + right * BESIDE_M
	# --- 3P 1: sky 12 degrees above the sky seed
	var st := await _reticle_to(sky_point)
	await _frames(4)
	print("HAND647D 3P sky-reticle steps=%d cam_hit=%s aim_hit=%s current=%s zaps=%d" % [st, str(_cam_ray_hit(16.0)), str(ex.aim.get_collider()), str(ex.current_target), _zaps["HandSkySeed"]])
	_check(ex.aim.get_collider() != sky_seed, "3P sky: the shot ray does not touch the seed 12 degrees below the dot (ray=%s)" % str(ex.aim.get_collider()))
	_check(ex.current_target == null, "3P sky: the aim target is empty (target=%s)" % str(ex.current_target))
	await _press()
	print("HAND647D 3P sky press seed_zaps=%d lantern_zaps=%d beside_zaps=%d orb_zaps=%d" % [_zaps["HandSkySeed"], _zaps["HandLantern"], _zaps["HandBesidePost"], _zaps["orb"]])
	_check(_zaps["HandSkySeed"] == 0 and _zaps["HandLantern"] == 0 and _zaps["HandBesidePost"] == 0, "3P sky: a press at empty sky zaps nothing")
	await _settle()
	# --- 3P 2: 1.8 m beside the beside post
	st = await _reticle_to(beside_point)
	await _frames(4)
	print("HAND647D 3P beside-reticle steps=%d cam_hit=%s aim_hit=%s current=%s" % [st, str(_cam_ray_hit(16.0)), str(ex.aim.get_collider()), str(ex.current_target)])
	_check(ex.aim.get_collider() != beside_post, "3P beside: the shot ray does not touch the post 1.8 m beside the dot (ray=%s)" % str(ex.aim.get_collider()))
	await _press()
	print("HAND647D 3P beside press post_zaps=%d lantern_zaps=%d sky_zaps=%d orb_zaps=%d" % [_zaps["HandBesidePost"], _zaps["HandLantern"], _zaps["HandSkySeed"], _zaps["orb"]])
	_check(_zaps["HandBesidePost"] == 0 and _zaps["HandLantern"] == 0 and _zaps["HandSkySeed"] == 0, "3P beside: a press beside a target zaps nothing")
	await _settle()
	# --- 3P 3: reticle on the lantern with the orb behind her back
	st = await _reticle_to(lantern.global_position)
	await _frames(4)
	print("HAND647D 3P lantern-reticle steps=%d cam_hit=%s aim_hit=%s current=%s orb_behind_dot=%.2f" % [st, str(_cam_ray_hit(16.0)), str(ex.aim.get_collider()), str(ex.current_target), (orb_target.global_position - head).dot(-to_seed * 0 + Basis(Vector3.UP, ex.rotation.y) * Vector3(0, 0, -1))])
	await _press()
	print("HAND647D 3P lantern press lantern_zaps=%d orb_zaps=%d orb_still_there=%s" % [_zaps["HandLantern"], _zaps["orb"], str(orb_target.is_inside_tree())])
	_check(_zaps["HandLantern"] == 1, "3P lantern: the lantern ahead took the zap (%d)" % _zaps["HandLantern"])
	_check(_zaps["orb"] == 0, "3P lantern: the orb behind her back was left alone (%d zaps)" % _zaps["orb"])
	await _settle()
	# --- First person, same two targets still standing (sky seed and beside post, 0 zaps)
	ex.toggle_view()
	await _frames(10)
	var eye: Vector3 = ex.camera.global_position
	var fp_sky: Vector3 = eye + Basis(right.cross(-to_seed).normalized() * -1.0, deg_to_rad(SKY_DEG)) * to_seed * 10.0
	_aim_at(fp_sky)
	await _frames(4)
	print("HAND647D 1P sky-reticle cam_hit=%s aim_hit=%s current=%s third=%s" % [str(_cam_ray_hit(16.0)), str(ex.aim.get_collider()), str(ex.current_target), str(ex.third_person)])
	await _press()
	print("HAND647D 1P sky press seed_zaps=%d orb_zaps=%d" % [_zaps["HandSkySeed"], _zaps["orb"]])
	_check(_zaps["HandSkySeed"] == 0, "1P sky: a press at empty sky above the seed zaps nothing (%d)" % _zaps["HandSkySeed"])
	await _settle()
	_aim_at(beside_post.global_position + right * BESIDE_M)
	await _frames(4)
	print("HAND647D 1P beside-reticle aim_hit=%s current=%s" % [str(ex.aim.get_collider()), str(ex.current_target)])
	await _press()
	print("HAND647D 1P beside press post_zaps=%d seed_zaps=%d" % [_zaps["HandBesidePost"], _zaps["HandSkySeed"]])
	_check(_zaps["HandBesidePost"] == 0, "1P beside: a press beside the post zaps nothing (%d)" % _zaps["HandBesidePost"])
	await _settle()
	_aim_at(sky_seed.global_position)
	await _frames(4)
	print("HAND647D 1P on-reticle aim_hit=%s current=%s" % [str(ex.aim.get_collider()), str(ex.current_target)])
	await _press()
	print("HAND647D 1P on-reticle press seed_zaps=%d orb_zaps=%d" % [_zaps["HandSkySeed"], _zaps["orb"]])
	_check(_zaps["HandSkySeed"] == 1, "1P on-reticle: a press on the seed zaps it once (%d)" % _zaps["HandSkySeed"])
	ex.toggle_view()
	await _frames(4)
	_complete()
