# Branch-only probe for iteration 151: walks the opening in third person and
# proves the body plays the right clip at each real state, the chase camera
# stays out of geometry, and the view toggle is safe in the air.
#
#   Godot_v4.7.2-stable_win64_console.exe --headless --path godot \
#     --script res://tools/qa/qa_third_person.gd
extends "res://tools/qa/qa_base.gd"

var _probe: SphereShape3D


func _scenario() -> void:
	_probe = SphereShape3D.new()
	_probe.radius = 0.18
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
	await _frames(6)
	_check(ex.third_person, "third person is the default view")
	_check(ex.body.visible, "the body shows in third person")
	_check(not ex.blaster.visible, "the blaster view model is hidden in third person")
	_check(ex.current_clip == "idle", "the body idles at spawn (%s)" % ex.current_clip)
	_check(_camera_inside() == false, "the camera starts outside geometry")
	var head: Vector3 = ex.global_position + Vector3(0, 1.45, 0)
	var dist: float = ex.camera.global_position.distance_to(head)
	_check(dist > 4.2 and dist < 4.7, "the camera sits about 4.45 m from the head (%.2f m)" % dist)
	var local: Vector3 = ex.global_transform.affine_inverse() * ex.camera.global_position
	_check(local.x > 0.5 and local.x < 1.2, "the camera is offset to the side (%.2f m)" % local.x)
	_check(local.z > 3.6 and local.z < 4.4, "the camera is 4 m behind (%.2f m)" % local.z)
	_check(local.y > 2.9 and local.y < 3.6, "the camera is 1.8 m above the head (%.2f m)" % local.y)
	var arm: int = ex.body_skeleton.find_bone("upper_arm.L")
	print("BODY idle anim=%s playing=%s speed=%.2f arm=%s" % [ex.body_player.current_animation, str(ex.body_player.is_playing()), ex.body_player.get_playing_speed(), str(ex.body_skeleton.get_bone_pose_rotation(arm))])

	# Run.
	Input.action_press("forward")
	await _frames(8)
	var moving_arm: Quaternion = ex.body_skeleton.get_bone_pose_rotation(arm)
	_check(ex.current_clip == "run", "running plays the run clip (%s)" % ex.current_clip)
	_check(ex.body_player.is_playing(), "the run clip loops instead of stopping (playing %s)" % str(ex.body_player.is_playing()))
	_check(moving_arm != Quaternion.IDENTITY, "the skeleton follows the run clip (%s)" % str(moving_arm))
	_check(ex.body_player.speed_scale > 0.9, "the run plays at full speed (%.2f)" % ex.body_player.speed_scale)
	var run_hits: int = await _watch(20)
	Input.action_release("forward")
	_check(run_hits == 0, "the camera stayed out of geometry while running (%d hits)" % run_hits)
	await _frames(12)

	# Jump, fall, land. The measurements below are the first-person-tuned
	# numbers read from the chase camera: apex, air time, framing and hits.
	var jump_from: float = ex.global_position.y
	var jump_apex: float = jump_from
	var jump_frames := 0
	var jump_near := 99.0
	var jump_far := 0.0
	var apex_screen := Vector2.ZERO
	_key(KEY_SPACE, true)
	await _frames(3)
	_check(ex.current_clip == "jump_up", "the jump plays jump_up (%s)" % ex.current_clip)
	_key(KEY_SPACE, false)
	var saw_fall := false
	for i in 140:
		await physics_frame
		jump_frames = i
		jump_near = minf(jump_near, ex.camera_distance)
		jump_far = maxf(jump_far, ex.camera_distance)
		if ex.global_position.y > jump_apex:
			jump_apex = ex.global_position.y
			apex_screen = _body_screen()
		if ex.current_clip == "fall":
			saw_fall = true
		if ex.is_on_floor() and i > 8:
			break
	var view := Vector2(root.size)
	print("RETUNE jump apex=%.2f air=%.2fs camera=%.2f..%.2f body=%s" % [jump_apex - jump_from, jump_frames / 60.0, jump_near, jump_far, str(apex_screen.round())])
	# Screen framing needs a drawn viewport; the headless suite has none.
	if DisplayServer.get_name() != "headless":
		_check(apex_screen.x > view.x * 0.1 and apex_screen.x < view.x * 0.9 \
			and apex_screen.y > view.y * 0.1 and apex_screen.y < view.y * 0.9,
			"the jump keeps the body on screen (%s of %s)" % [str(apex_screen.round()), str(view)])
	_check(saw_fall, "the descent plays fall")
	for i in 60:
		await physics_frame
		if ex.is_on_floor():
			break
	await _frames(2)
	print("LAND clip=%s floor=%s vy=%.2f timer=%.2f y=%.2f" % [ex.current_clip, str(ex.is_on_floor()), ex.velocity.y, ex.land_timer, ex.global_position.y])
	_check(ex.current_clip == "land", "the landing plays land (%s)" % ex.current_clip)
	await _seconds(0.6)

	# Glide: jump and hold.
	_key(KEY_SPACE, true)
	var saw_glide := false
	for i in 120:
		await physics_frame
		if ex.gliding:
			saw_glide = true
			break
	_check(saw_glide and ex.current_clip == "glide", "the held jump glides and plays glide (%s)" % ex.current_clip)
	var glide_y: float = ex.global_position.y
	var glide_screen := _body_screen()
	await _seconds(0.5)
	var glide_rate: float = (glide_y - ex.global_position.y) / 0.5
	print("RETUNE glide rate=%.2f m/s camera=%.2f body=%s" % [glide_rate, ex.camera_distance, str(glide_screen.round())])
	_check(glide_rate > 0.2 and glide_rate < 4.0, "the glide descends at %.2f m/s" % glide_rate)
	if DisplayServer.get_name() != "headless":
		_check(glide_screen.x > view.x * 0.1 and glide_screen.x < view.x * 0.9,
			"the glide keeps the body on screen (%s)" % str(glide_screen.round()))
	var glide_hits: int = await _watch(20)
	_check(glide_hits == 0, "the camera stayed out of geometry while gliding (%d hits)" % glide_hits)
	_key(KEY_SPACE, false)
	for i in 180:
		await physics_frame
		if ex.is_on_floor():
			break
	await _seconds(0.5)

	# Grab and pull up at the Falls ledge.
	game._travel("falls")
	await _seconds(3.0)
	await _frames(20)
	var shelf = game.island.ledge
	_check(shelf != null, "the Falls carries its ledge shelf")
	if shelf != null:
		print("RETUNE ledge base=%.2f lip_above_base=%.2f" % [ex.global_position.y, shelf.top - ex.global_position.y])
		print("LEDGE start=%s" % str(ex.global_position.round()))
		var first: bool = await _walk_to(Vector3(4.2, 0.0, 32.2), 1.2, 18.0)
		print("LEDGE walk1=%s at=%s" % [str(first), str(ex.global_position.round())])
		var second: bool = await _walk_to(Vector3(4.2, 0.0, 28.6), 0.5, 12.0)
		print("LEDGE walk2=%s at=%s" % [str(second), str(ex.global_position.round())])
		_key(KEY_W, true)
		for i in 600:
			var flat: Vector3 = Vector3(4.2, 0.0, 25.4) - ex.global_position
			flat.y = 0.0
			if flat.length() <= 0.8:
				break
			await _turn_to(ex.global_position + flat, 0.10)
			await physics_frame
			if i % 30 == 0:
				print("WALK3 i=%d at=%s yaw=%.2f vel=%.2f" % [i, str(ex.global_position.round()), ex.rotation.y, ex.velocity.length()])
		_key(KEY_W, false)
		Input.action_release("forward")
		print("LEDGE walk3 at=%s" % str(ex.global_position.round()))
		# A jump taken while she is still turning cannot catch the lip. `_turn_to`
		# gives up silently once its 16 frames are spent, and on the busy suite run
		# of 186 it left her 2.45 rad off the shelf, so the press went sideways and
		# four checks came down with it (docs/qa/186-suite.md). This is 174's rule
		# for the walk legs applied to the turn: no action while the heading is
		# still wrong. The turn is retried in bounded attempts, the heading is
		# printed per attempt, and the settled heading is asserted, so a failure
		# here names the heading instead of hiding behind the catch.
		# The turn is applied through `Explorer._look`, the game's own look path and
		# the same fallback `_turn_to` uses, with the wanted angle divided by the
		# live sensitivity. That makes the heading one deterministic step per frame
		# instead of a mouse-injection loop that can oscillate: in 186 the injected
		# route read 2.19, 2.02, 2.36, 0.57, 0.21, 0.03 rad over six attempts.
		var lip_point: Vector3 = shelf.global_position + Vector3.UP * 1.2
		var heading_error := 9.0
		var turn_frames := 0
		for attempt in 8:
			var diff := wrapf(_yaw_to(lip_point) - ex.rotation.y, -PI, PI)
			heading_error = absf(diff)
			if heading_error <= 0.03:
				break
			turn_frames += 1
			ex._look(Vector2(-diff / maxf(ex.sensitivity, 0.0001), 0.0))
			await physics_frame
		print("LEDGE face frames=%d error=%.3f yaw=%.2f at=%s" % [turn_frames, heading_error, ex.rotation.y, str(ex.global_position.round())])
		_check(heading_error < 0.12, "the child faces the lip before the press (%.2f rad)" % heading_error)
		for i in 120:
			await physics_frame
			if ex.is_on_floor():
				break
		var pre_grab: float = ex.global_position.y
		print("RETUNE ledge lip=%.2f above_stand=%.2f at=%s" % [shelf.top, shelf.top - pre_grab, str(ex.global_position.round())])
		_check(shelf.top - pre_grab > 2.5 and shelf.top - pre_grab < 5.0,
			"the lip is %.2f m above the grab stand" % (shelf.top - pre_grab))
		print("LEDGE at=%s reach=%s grab=%d yaw=%.2f" % [str(ex.global_position.round()), str(shelf.can_reach(ex.global_position)), ex.grab_state, ex.rotation.y])
		Input.action_press("forward")
		await _frames(5)
		var rumble_before: int = ex.rumble_events
		_key(KEY_SPACE, true)
		var saw_grab := false
		var saw_pull := false
		var ledge_hits := 0
		for i in 150:
			await physics_frame
			if ex.current_clip == "grab":
				saw_grab = true
			if ex.current_clip == "pull_up":
				saw_pull = true
			if _camera_inside():
				ledge_hits += 1
			if saw_pull and ex.grab_state == 0:
				break
		_key(KEY_SPACE, false)
		Input.action_release("forward")
		_check(saw_grab, "the lip catch plays grab")
		_check(saw_pull, "the pull plays pull_up")
		_check(ex.rumble_events > rumble_before, "the lip catch rumbles (%d -> %d)" % [rumble_before, ex.rumble_events])
		_check(ex.global_position.y > shelf.top - 0.2,
			"the child ends on top (%.2f vs %.2f)" % [ex.global_position.y, shelf.top])
		_check(ledge_hits == 0, "the camera stayed out of geometry at the ledge (%d hits)" % ledge_hits)
		# The third-person aim: the ray starts clear of the body and finds the
		# stone the child is standing next to.
		var stone: ZapTarget = null
		for n: Node in game.find_children("*", "ZapTarget", true, false):
			var z := n as ZapTarget
			if z != null and z.global_position.distance_to(ex.global_position) < 3.5:
				stone = z
				break
		_check(stone != null, "the ledge carries a zap target within reach")
		if stone != null:
			# The near stone sits under the lip: its 3.4 m collider tops out
			# 0.01 m below the ledge top, so the old 0.9 down-clamp grazed that
			# top corner and a truthful look reaches the ledge body first. This
			# check is about the third-person aim, so it aims at a clean target
			# in front of her; the ledge occlusion is measured in the note
			# (piece 253).
			var aim_probe := ZapTarget.new(Vector3(0.6, 0.6, 0.6))
			aim_probe.name = "AimProbe"
			game.add_child(aim_probe)
			var ahead: Vector3 = Basis(Vector3.UP, ex.rotation.y) * Vector3(0, 0, -1)
			aim_probe.global_position = ex.global_position + ahead * 2.6 + Vector3.UP * 1.2
			await _frames(2)
			_aim_at(aim_probe.global_position)
			await _frames(3)
			print("AIM clean=%s at=%s stand=%s look=%.3f hit=%s" % [aim_probe.name, str(aim_probe.global_position), str(ex.global_position), ex.look_pitch, str(ex.aim.get_collider())])
			_check(ex.current_target == aim_probe, "the third-person aim finds a clean target beside the ledge (%s)" % str(ex.current_target))
			aim_probe.queue_free()
			await _frames(2)
			# The aim assist must cast along the aim ray in both views, not around the
			# chase camera. A clean target floats 10 m out and up, clear of the ledge
			# art, so the near-miss band can be measured by number.
			var clean := ZapTarget.new(Vector3(0.4, 0.4, 0.4))
			clean.name = "AssistProbe"
			game.add_child(clean)
			var eye: Vector3 = ex.global_position + Vector3(0, 1.45, 0)
			var up_ahead: Vector3 = Basis(Vector3.UP, ex.rotation.y) * Basis(Vector3.RIGHT, 0.6) * Vector3(0, 0, -1)
			clean.global_position = eye + up_ahead * 10.0
			await _frames(2)
			var side := Basis(Vector3.UP, ex.rotation.y) * Vector3.RIGHT
			_aim_at(clean.global_position)
			await _frames(2)
			print("ASSIST clean=%s eye=%s aim_hit=%s target=%s" % [str(clean.global_position.round()), str(ex.global_position.round()), str(ex.aim.get_collider()), str(ex.current_target)])
			var third_band: float = await _assist_band(clean, side)
			_check(third_band > 0.25, "third person helps a near miss (%.2f m band)" % third_band)
			_key(KEY_V, true)
			await _frames(2)
			_key(KEY_V, false)
			await _frames(3)
			var first_band: float = await _assist_band(clean, side)
			_check(first_band > 0.25, "first person helps a near miss (%.2f m band)" % first_band)
			print("ASSIST band third=%.2f first=%.2f" % [third_band, first_band])
			_check(absf(third_band - first_band) <= 0.10,
				"both views help to the same offset (%.2f vs %.2f m)" % [third_band, first_band])
			_key(KEY_V, true)
			await _frames(2)
			_key(KEY_V, false)
			await _frames(3)
			clean.queue_free()
			ex.pending_zap = false
			ex.aim_assist = true
			await _frames(2)

			# Fully blocked chase camera: a slab 0.35 m along the camera line stops
			# the sphere cast in the head. The camera must hold its last good
			# rotation, not call look_at with a zero-length direction.
			var head_now: Vector3 = ex.global_position + Vector3(0, 1.45, 0)
			var line: Vector3 = (ex.camera.global_position - head_now).normalized()
			var slab := StaticBody3D.new()
			slab.collision_layer = 1
			slab.collision_mask = 0
			var slab_shape := CollisionShape3D.new()
			var slab_box := BoxShape3D.new()
			slab_box.size = Vector3(6, 6, 0.2)
			slab_shape.shape = slab_box
			slab.add_child(slab_shape)
			game.add_child(slab)
			slab.global_transform = Transform3D(Basis.looking_at(-line, Vector3.UP), head_now + line * 0.35)
			ex.set_physics_process(false)
			await _frames(2)
			var before: Vector3 = ex.camera.global_rotation
			ex._chase_started = false
			ex._update_chase_camera(0.016)
			var blocked: bool = ex.camera_blocked
			var blocked_distance: float = ex.camera_distance
			var held: bool = ex.camera.global_rotation.is_equal_approx(before)
			var basis: Basis = ex.camera.global_basis
			var sane: bool = basis.x.length() > 0.99 and basis.y.length() > 0.99 and basis.z.length() > 0.99 \
				and not is_nan(basis.x.x) and not is_nan(basis.y.y) and not is_nan(basis.z.z)
			var body_hidden: bool = not ex.body.visible
			print("BLOCKED distance=%.2f blocked=%s held=%s" % [blocked_distance, str(blocked), str(held)])
			_check(blocked and blocked_distance < 0.25,
				"a fully blocked camera sits on the head (%.2f m, blocked %s)" % [blocked_distance, str(blocked)])
			_check(held, "the blocked camera holds its last good rotation")
			_check(sane, "the blocked camera keeps a sane basis")
			_check(body_hidden, "the body hides while the camera is fully blocked")
			slab.queue_free()
			ex.set_physics_process(true)
			ex._chase_started = false
			await _frames(3)

			_aim_at(stone.global_position)
			await _frames(3)
			_key(KEY_E, true)
			await _frames(3)
			_key(KEY_E, false)
			await _seconds(0.4)
	await _seconds(0.5)

	# The toggle, on the ground and in the air.
	var was_third: bool = ex.third_person
	_key(KEY_V, true)
	await _frames(2)
	_key(KEY_V, false)
	await _frames(3)
	_check(not ex.third_person, "V switches to first person")
	_check(not ex.body.visible and ex.blaster.visible, "first person hides the body and shows the blaster")
	_key(KEY_V, true)
	await _frames(2)
	_key(KEY_V, false)
	await _frames(3)
	_check(ex.third_person and not ex.blaster.visible, "V returns to third person")
	_check(ex.body.visible or ex.camera_distance <= ex.CAM_MIN_BODY, "the body shows again when the camera has room")
	_check(ex.third_person == was_third, "the toggle returns to where it started")

	_key(KEY_SPACE, true)
	await _frames(6)
	_key(KEY_V, true)
	await _frames(2)
	_key(KEY_V, false)
	await _frames(2)
	_check(not ex.third_person, "the view toggles mid-jump")
	_key(KEY_V, true)
	await _frames(2)
	_key(KEY_V, false)
	await _frames(2)
	_check(ex.third_person, "and back mid-jump, with the jump still running")
	_key(KEY_SPACE, false)
	await _seconds(1.4)


## The outer edge (metres at the target) of the band where the direct ray misses
## and the aim assist still catches it. Scans 5 cm steps from the middle out.
func _assist_band(target: ZapTarget, side: Vector3) -> float:
	var edge := -1.0
	var d := 0.02
	while d <= 1.20:
		# The direct ray with the assist off: no help, no zap.
		explorer.aim_assist = false
		explorer.pending_zap = false
		_aim_at(target.global_position + side * d)
		await _frames(2)
		var direct: bool = explorer.current_target == target
		# The assist runs only on the frame the zap flag is set, and that frame
		# consumes the flag. Measure inside that one frame.
		explorer.aim_assist = true
		explorer.pending_zap = true
		await _frames(1)
		var assisted: bool = explorer.current_target == target
		explorer.pending_zap = false
		if not direct:
			if assisted:
				edge = d
			elif edge > 0.0:
				break
		d += 0.02
	explorer.aim_assist = true
	return edge


func _body_screen() -> Vector2:
	if not is_instance_valid(explorer) or explorer.camera == null:
		return Vector2.ZERO
	return explorer.camera.unproject_position(explorer.global_position + Vector3(0, 1.0, 0))


func _camera_inside() -> bool:
	if not is_instance_valid(explorer) or explorer.camera == null:
		return false
	var space := explorer.get_world_3d().direct_space_state
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = _probe
	query.collision_mask = 1
	query.collide_with_areas = false
	query.collide_with_bodies = true
	query.transform = Transform3D(Basis(), explorer.camera.global_position)
	query.exclude = [explorer.get_rid()]
	return not space.intersect_shape(query, 1).is_empty()


func _watch(frames: int) -> int:
	var hits := 0
	for i in frames:
		await physics_frame
		if _camera_inside():
			hits += 1
	return hits
