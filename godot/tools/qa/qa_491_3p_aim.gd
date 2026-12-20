# Piece 491 guard: third-person shots land under the centre reticle, the line of
# sight stops a shot on the blocking surface, the reticle is drawn and changes
# state, and first person plus pad/touch keep their old paths.
#
# Windowed entry: the reticle checks read the drawn frame at 1280x720.
#   qa.ps1 -Scenario tools/qa/qa_491_3p_aim.gd
extends "res://tools/qa/qa_base.gd"

var _fire_count := 0
var _fire_point := Vector3.ZERO
var _fire_target: ZapTarget
var _fire_collider: Object
var _target_zaps := [0]
var _target: ZapTarget
var _slab: StaticBody3D
var _clear_px := Color.BLACK
var _blocked_px := Color.BLACK
var _empty_px := Color.BLACK
var _fp_px := Color.BLACK


func _on_fired() -> void:
	_fire_count += 1
	_fire_point = explorer.aim_point
	_fire_target = explorer.current_target
	_fire_collider = explorer.aim.get_collider()


func _ray(from: Vector3, to: Vector3) -> Dictionary:
	var space: PhysicsDirectSpaceState3D = explorer.get_world_3d().direct_space_state
	return space.intersect_ray(PhysicsRayQueryParameters3D.create(from, to, 3, [explorer.get_rid()]))


func _screen_center() -> Vector2:
	return Vector2(game.hud.size) * 0.5


## Synthetic events reach _input in canvas coordinates; window pixels are the
## canvas scaled by the window/canvas ratio (qabase piece 250).
func _to_canvas(pos: Vector2) -> Vector2:
	return pos * (Vector2(root.size) / Vector2(game.hud.size))


func _color_gap(a: Color, b: Color) -> float:
	return Vector3(a.r - b.r, a.g - b.g, a.b - b.b).length()


func _shot_out(tag: String) -> void:
	print("AIM491 SHOT %s count=%d point=%s target=%s collider=%s aim_point=%s aim_screen=%s centre=%s aim_blocked=%s locked=%s" % [
		tag, _fire_count, str(_fire_point), str(_fire_target), str(_fire_collider),
		str(explorer.aim_point), str(explorer.camera.unproject_position(_fire_point).round()),
		str(_screen_center().round()), str(explorer.aim_blocked), str(explorer.aim_locked),
	])


func _add_target(at: Vector3, label: String) -> ZapTarget:
	var z := ZapTarget.new(Vector3(0.8, 0.8, 0.8))
	z.name = label
	game.add_child(z)
	z.global_position = at
	_target_zaps = [0]
	z.zapped.connect(func() -> void: _target_zaps[0] += 1)
	_target = z
	return z


func _free_target() -> void:
	if is_instance_valid(_target):
		_target.queue_free()
	_target = null


func _center_pixel() -> Color:
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	if img == null:
		return Color.BLACK
	return img.get_pixelv(Vector2i(img.get_size()) / 2)


func _reticle(tag: String) -> void:
	var hud = game.hud
	var state: String = hud.third_reticle_state()
	print("AIM491 RETICLE %s state=%s drawn_state=%s draws=%d state_hud=%s centre=%s" % [
		tag, state, str(hud.last_third_reticle_state), hud.third_reticle_draws,
		str(Vector2(hud.size) * 0.5), str(_screen_center()),
	])


func _scenario() -> void:
	await _skip_cinematic()
	for i in 2400:
		if game.hud.get_node_or_null("FirstViewWarmupVeil") == null:
			break
		await _frames(1)
	await _seconds(0.4)
	_ensure_playing()
	var ex: Explorer = explorer
	var hud = game.hud
	ex.set_active(true)
	ex.third_person = true
	ex._apply_view()
	ex.zap_fired.connect(_on_fired)
	var view := Vector2(root.size)
	print("AIM491 VIEW window=%s hud=%s quality=%s" % [str(view.round()), str(hud.size.round()), str(hud.quality)])
	var centre: Vector2 = _screen_center()

	# --- 1. Stand in an open spot in third person, facing open air. -----------
	var fun = game.island.fun_pass
	var anchor: Vector3 = fun.pickups[0].node.global_position if fun != null and not fun.pickups.is_empty() else Vector3(-15.2, 3.0, 6.5)
	var stand := Vector3(anchor.x + 3.0, 0.0, anchor.z + 4.0)
	stand.y = game.island._ground_at(stand.x, stand.z) + 0.08
	ex.global_position = stand
	ex.velocity = Vector3.ZERO
	ex.rotation.y = atan2(-(anchor.x - stand.x), -(anchor.z - stand.z))
	ex.look_pitch = 0.08
	await _seconds(0.9)
	await _frames(6)
	_check(ex.third_person and ex.body.visible, "third person is the view under test")

	# Put a target on the camera's centre ray 2 m past the child: under the
	# screen centre, well above the child's old head-look line and off the held
	# tool's screen position.
	var cam: Camera3D = ex.camera
	var cam_fwd: Vector3 = -cam.global_basis.z
	var head: Vector3 = ex.global_position + Vector3(0, 1.45, 0)
	var along: float = maxf((head - cam.global_position).dot(cam_fwd), 0.0) + 2.0
	var target_pos: Vector3 = cam.global_position + cam_fwd * along
	var clear_hit := _ray(cam.global_position, target_pos)
	_check(clear_hit.is_empty(), "the camera centre line is clear before the target is placed (%s)" % str(clear_hit.get("collider", "-")))
	var target := _add_target(target_pos, "Aim491Target")
	await _frames(8)
	await _frames(4)
	var cam_aim: Vector3 = ex.aim_point
	var collider: Object = ex.aim.get_collider()
	var aim_screen: Vector2 = cam.unproject_position(cam_aim)
	var centre_err: float = aim_screen.distance_to(centre)
	var gun_screen: Vector2 = cam.unproject_position(ex.held_blaster.global_position)
	var gun_off: float = gun_screen.distance_to(centre)
	var locked: bool = ex.current_target == target and collider == target and ex.aim_locked and not ex.aim_blocked
	# The old third-person ray (piece 490 and earlier): from the head, 0.45 m
	# out, along the child's look, 16 m. This is the "before" hit point.
	var look_dir: Vector3 = ex._look_dir()
	var old_start: Vector3 = head + look_dir * 0.45
	var old_hit := _ray(old_start, old_start + look_dir * ex.AIM_REACH)
	var old_point: Vector3 = old_hit.position if not old_hit.is_empty() else old_start + look_dir * ex.AIM_REACH
	var old_gap: float = old_point.distance_to(cam_aim)
	var muzzle: Vector3 = ex._muzzle_point()
	var gun_forward: Vector3 = (ex.held_blaster.global_basis * Vector3(0, 0, -1)).normalized()
	var gun_to_aim: Vector3 = (cam_aim - muzzle).normalized()
	var gun_angle: float = gun_forward.angle_to(gun_to_aim)
	var arm_angle := 0.0
	if ex.body_skeleton != null:
		var upper: Vector3 = ex.body_skeleton.global_transform * ex.body_skeleton.get_bone_global_pose(ex.body_skeleton.find_bone("upper_arm.R")).origin
		var hand: Vector3 = ex.body_skeleton.global_transform * ex.body_skeleton.get_bone_global_pose(ex.body_skeleton.find_bone("hand.R")).origin
		arm_angle = (hand - upper).normalized().angle_to((cam_aim - upper).normalized())
	var target_screen: Vector2 = cam.unproject_position(target_pos)
	print("AIM491 BEFORE old_ray_hit=%s old_ray_collider=%s old_to_after=%.2f m | camera_aim=%s screen_err=%.2f px target_screen=%s" % [
		str(old_point), str(old_hit.get("collider", "-")), old_gap, str(cam_aim), centre_err, str(target_screen.round()),
	])
	print("AIM491 AFTER hit_collider=%s locked=%s gun_screen=%s gun_off=%s px gun_to_aim_angle=%.4f rad arm_to_aim_angle=%.4f rad" % [
		str(collider), str(locked), str(gun_screen.round()), str(roundi(gun_off)), gun_angle, arm_angle,
	])
	_check(locked, "the target is under the camera ray through the middle of the screen")
	_check(centre_err <= 1.5, "the camera aim point projects on the screen centre (%.2f px off)" % centre_err)
	_check(gun_off >= 40.0, "the target sits off the centre of the gun model on screen (%.0f px)" % gun_off)
	_check(old_gap >= 0.5, "the old head-look ray would hit %.2f m away from the camera aim point" % old_gap)
	_check(gun_angle <= 0.06, "the held Starbolt points at the camera aim point (%.4f rad)" % gun_angle)
	_check(arm_angle <= 0.12, "the right arm points along the same line (%.4f rad)" % arm_angle)

	# --- 2. Reticle clear state, on screen, and drawn pixels. ------------------
	var draws_before: int = hud.third_reticle_draws
	await _frames(5)
	_reticle("clear")
	_check(hud.third_reticle_state() == "clear" and hud.last_third_reticle_state == "clear", "the third-person reticle shows clear when a target is under the dot")
	_check(hud.third_reticle_draws > draws_before, "the third-person reticle is drawn while playing (%d frames)" % (hud.third_reticle_draws - draws_before))
	var hud_centre: Vector2 = _screen_center()
	_check(hud_centre.distance_to(centre) <= 1.0 and Rect2(Vector2.ZERO, Vector2(hud.size)).has_point(hud_centre), "the reticle centre is on screen at the middle (%s of %s)" % [str(hud_centre.round()), str(hud.size.round())])
	_clear_px = await _center_pixel()
	print("AIM491 PIXEL clear=%s" % str(_clear_px))

	# Fire: the shot must land at the camera aim point on the target.
	_fire_count = 0
	ex.pending_zap = true
	await _frames(2)
	_shot_out("clear")
	_check(_fire_count == 1, "one shot is fired (%d)" % _fire_count)
	_check(_fire_target == target and _target_zaps[0] == 1, "the shot zaps the target under the screen centre")
	_check(_fire_point.distance_to(cam_aim) <= 0.06, "the shot lands at the camera aim point (%.3f m from it)" % _fire_point.distance_to(cam_aim))
	_check(_fire_point.distance_to(old_point) >= 0.5, "the shot lands %.2f m away from the old head-look hit point" % _fire_point.distance_to(old_point))

	# --- 3. Line blocked: a slab between the child and the target. -------------
	_slab = StaticBody3D.new()
	_slab.name = "Aim491Blocker"
	_slab.collision_layer = 1
	_slab.collision_mask = 0
	var slab_shape := CollisionShape3D.new()
	var slab_box := BoxShape3D.new()
	slab_box.size = Vector3(2.4, 2.4, 0.15)
	slab_shape.shape = slab_box
	_slab.add_child(slab_shape)
	game.add_child(_slab)
	var slab_at: Vector3 = cam.global_position + cam_fwd * (along - 1.0)
	_slab.global_transform = Transform3D(Basis.looking_at(cam_fwd, Vector3.UP), slab_at)
	await _frames(8)
	var blocked_aim: Vector3 = ex.aim_point
	var slab_hit_dist: float = absf((blocked_aim - slab_at).dot(cam_fwd))
	print("AIM491 BLOCK slab=%s aim=%s hit_on_slab=%.3f m target_still=%s" % [
		str(slab_at.round()), str(blocked_aim.round()), slab_hit_dist, str(ex.current_target),
	])
	_check(ex.current_target == null and ex.aim_blocked, "the blocking slab stops the camera ray before the target")
	_check(blocked_aim.distance_to(cam_aim) >= 0.5, "the blocked aim point is on the slab, %.2f m before the target" % blocked_aim.distance_to(cam_aim))
	_reticle("blocked")
	_check(hud.third_reticle_state() == "blocked" and hud.last_third_reticle_state == "blocked", "the reticle changes to blocked when scenery stops the line")
	_blocked_px = await _center_pixel()
	print("AIM491 PIXEL blocked=%s delta=%.3f" % [str(_blocked_px), _color_gap(_blocked_px, _clear_px)])
	_check(_color_gap(_blocked_px, _clear_px) > 0.10, "the drawn reticle changes its centre pixels when blocked (%.3f RGB distance)" % _color_gap(_blocked_px, _clear_px))
	# Fire while blocked: the shot stops on the slab at the camera ray hit point.
	var zaps_before: int = _target_zaps[0]
	_fire_count = 0
	ex.pending_zap = true
	await _frames(2)
	_shot_out("blocked")
	_check(_fire_count == 1 and _target_zaps[0] == zaps_before, "a blocked shot does not zap the target behind the slab")
	_check(_fire_point.distance_to(blocked_aim) <= 0.06, "the blocked shot lands on the slab at the camera ray hit point (%.3f m from it)" % _fire_point.distance_to(blocked_aim))
	_slab.queue_free()
	_slab = null
	await _frames(8)
	_check(hud.third_reticle_state() == "clear" and ex.current_target == target and not ex.aim_blocked, "the reticle returns to clear when the slab is gone")

	# --- 4. Nothing in range: look up at open sky. -----------------------------
	ex.look_pitch = 1.25
	await _frames(8)
	_reticle("empty")
	_check(hud.third_reticle_state() == "empty" and ex.current_target == null and not ex.aim_blocked, "the reticle shows empty when nothing is in range (state %s)" % hud.third_reticle_state())
	_empty_px = await _center_pixel()
	print("AIM491 PIXEL empty=%s delta=%.3f" % [str(_empty_px), _color_gap(_empty_px, _clear_px)])
	_check(_color_gap(_empty_px, _clear_px) > 0.10, "the empty reticle pixels differ from the clear ones (%.3f RGB distance)" % _color_gap(_empty_px, _clear_px))
	ex.look_pitch = 0.08
	await _frames(6)
	_free_target()
	await _frames(4)

	# --- 5. First person is unchanged. -----------------------------------------
	_key(KEY_V, true)
	await _frames(2)
	_key(KEY_V, false)
	await _frames(5)
	_check(not ex.third_person, "V switches to first person")
	_check(ex.aim.position.is_zero_approx() and ex.aim.rotation.is_zero_approx() and ex.aim.target_position.is_equal_approx(Vector3(0, 0, -ex.AIM_REACH)),
		"first person keeps the local aim ray (pos %s, len %.1f)" % [str(ex.aim.position), ex.aim.target_position.length()])
	_check(hud.third_reticle_state() == "hidden", "the third-person reticle is not drawn in first person (state %s)" % hud.third_reticle_state())
	var fp_cam: Camera3D = ex.camera
	var fp_fwd: Vector3 = -fp_cam.global_basis.z
	var fp_point: Vector3 = fp_cam.global_position + fp_fwd * 8.0
	var fp_target := _add_target(fp_point, "Aim491FpTarget")
	await _frames(8)
	var fp_aim: Vector3 = ex.aim_point
	var fp_locked: bool = ex.current_target == fp_target
	var fp_screen_err: float = fp_cam.unproject_position(fp_aim).distance_to(centre)
	var fp_cam_angle: float = (fp_aim - fp_cam.global_position).normalized().angle_to(fp_fwd)
	print("AIM491 FP aim_collider=%s target=%s point=%s screen_err=%.2f px cam_angle=%.4f rad reticle=%s" % [
		str(ex.aim.get_collider()), str(ex.current_target), str(fp_aim), fp_screen_err, fp_cam_angle, hud.third_reticle_state(),
	])
	_check(fp_locked, "first person still locks the target under its own camera ray")
	_check(fp_screen_err <= 1.5 and fp_cam_angle <= 0.03, "first person aim is still the camera forward ray (%.2f px, %.4f rad)" % [fp_screen_err, fp_cam_angle])
	_fire_count = 0
	ex.pending_zap = true
	await _frames(2)
	_shot_out("first-person")
	_check(_fire_count == 1 and _fire_target == fp_target and _target_zaps[0] == 1, "first person fire still zaps the target")
	_check(_fire_point.distance_to(fp_aim) <= 0.06, "first person shot still lands at its aim hit point (%.3f m)" % _fire_point.distance_to(fp_aim))
	_fp_px = await _center_pixel()
	print("AIM491 PIXEL first_person=%s" % str(_fp_px))
	_check(_fp_px.r > 0.65 and _fp_px.g > 0.55, "the first-person aim dot is still drawn warm at the centre (%s)" % str(_fp_px))
	_free_target()
	_key(KEY_V, true)
	await _frames(2)
	_key(KEY_V, false)
	await _frames(5)
	_check(ex.third_person, "V returns to third person")

	# --- 6. Pad and touch firing/aiming use the same paths. --------------------
	# Pad: the mapped X button is the zap action; right-stick look calls _look.
	var pad_mapped := false
	for ev: InputEvent in InputMap.action_get_events("zap"):
		if ev is InputEventJoypadButton and (ev as InputEventJoypadButton).button_index == JOY_BUTTON_X:
			pad_mapped = true
	_check(pad_mapped, "the pad X button is still mapped to zap")
	var look_before := Vector2(ex.rotation.y, ex.look_pitch)
	ex._look(Vector2(0.04, 0.0))
	await _frames(4)
	_check(absf(ex.rotation.y - look_before.x) > 0.001, "the look path the pad stick calls still turns the view")
	await _frames(4)
	ex.look_pitch = 0.08
	await _frames(6)
	var pad_cam: Camera3D = ex.camera
	var pad_fwd: Vector3 = -pad_cam.global_basis.z
	var pad_head: Vector3 = ex.global_position + Vector3(0, 1.45, 0)
	var pad_along: float = maxf((pad_head - pad_cam.global_position).dot(pad_fwd), 0.0) + 2.0
	var pad_target := _add_target(pad_cam.global_position + pad_fwd * pad_along, "Aim491PadTarget")
	await _frames(8)
	var pad_aim: Vector3 = ex.aim_point
	var pad_locked: bool = ex.current_target == pad_target
	_fire_count = 0
	var pad_down := InputEventJoypadButton.new()
	pad_down.button_index = JOY_BUTTON_X
	pad_down.pressed = true
	Input.parse_input_event(pad_down)
	Input.flush_buffered_events()
	await _frames(2)
	var pad_up := InputEventJoypadButton.new()
	pad_up.button_index = JOY_BUTTON_X
	pad_up.pressed = false
	Input.parse_input_event(pad_up)
	Input.flush_buffered_events()
	await _frames(2)
	_shot_out("pad")
	print("AIM491 PAD locked=%s zaps=%d" % [str(pad_locked), _target_zaps[0]])
	_check(pad_locked and _fire_count == 1 and _target_zaps[0] == 1, "the pad X press fires and zaps the target under the reticle")
	_check(_fire_point.distance_to(pad_aim) <= 0.06, "the pad shot lands at the camera aim point (%.3f m)" % _fire_point.distance_to(pad_aim))
	_free_target()
	await _frames(4)

	# Touch: drag looks, tapping the zap control fires.
	ex.touch_mode = false
	var spots: Dictionary = ex.controls()
	var canvas := Vector2(hud.size)
	var touch_scale := Vector2(root.size) / canvas
	var look_spot := Vector2(canvas.x * 0.42, canvas.y * 0.55)
	var touch_down := InputEventScreenTouch.new()
	touch_down.index = 4
	touch_down.position = look_spot * touch_scale
	touch_down.pressed = true
	Input.parse_input_event(touch_down)
	Input.flush_buffered_events()
	await _frames(2)
	var drag := InputEventScreenDrag.new()
	drag.index = 4
	drag.position = (look_spot + Vector2(30, -8)) * touch_scale
	drag.relative = Vector2(30, -8) * touch_scale
	Input.parse_input_event(drag)
	Input.flush_buffered_events()
	await _frames(3)
	var touch_up := InputEventScreenTouch.new()
	touch_up.index = 4
	touch_up.position = (look_spot + Vector2(30, -8)) * touch_scale
	touch_up.pressed = false
	Input.parse_input_event(touch_up)
	Input.flush_buffered_events()
	await _frames(3)
	_check(ex.touch_mode and absf(ex.rotation.y - look_before.x) > 0.001, "touch drag looks and turns the view (touch_mode %s)" % str(ex.touch_mode))
	await _frames(4)
	var tc_cam: Camera3D = ex.camera
	var tc_fwd: Vector3 = -tc_cam.global_basis.z
	var tc_head: Vector3 = ex.global_position + Vector3(0, 1.45, 0)
	var tc_along: float = maxf((tc_head - tc_cam.global_position).dot(tc_fwd), 0.0) + 2.0
	var touch_target := _add_target(tc_cam.global_position + tc_fwd * tc_along, "Aim491TouchTarget")
	await _frames(8)
	var touch_aim: Vector3 = ex.aim_point
	var touch_locked: bool = ex.current_target == touch_target
	_fire_count = 0
	var zap_spot: Vector2 = ex.controls().zap
	var zap_window: Vector2 = zap_spot * touch_scale
	var tap := InputEventScreenTouch.new()
	tap.index = 5
	tap.position = zap_window
	tap.pressed = true
	Input.parse_input_event(tap)
	Input.flush_buffered_events()
	await _frames(2)
	var tap_up := InputEventScreenTouch.new()
	tap_up.index = 5
	tap_up.position = zap_window
	tap_up.pressed = false
	Input.parse_input_event(tap_up)
	Input.flush_buffered_events()
	await _frames(2)
	_shot_out("touch")
	print("AIM491 TOUCH locked=%s zaps=%d spot=%s" % [str(touch_locked), _target_zaps[0], str(zap_spot.round())])
	_check(touch_locked and _fire_count == 1 and _target_zaps[0] == 1, "tapping the touch zap control fires and zaps the target under the reticle")
	_check(_fire_point.distance_to(touch_aim) <= 0.06, "the touch shot lands at the camera aim point (%.3f m)" % _fire_point.distance_to(touch_aim))
	_free_target()
	_complete()
