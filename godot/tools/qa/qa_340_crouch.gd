extends "res://tools/qa/qa_base.gd"

## Piece 340: crouch action, pose, speed, return to stand, jump-out, prompts,
## touch/pad/keyboard bindings, and the three crouch-only pickups.
##
## Stills at 1280x720:
##   340-pose-standing / 340-pose-crouched  same chase camera, HUD hidden
##   340-crouch-meadow / -grove / -words     low cover, pickup, live prompt
##
##   qa.ps1 -Out build/qa/340/stills -Scenario tools/qa/qa_340_crouch.gd

const ZONES := ["meadow", "grove", "words"]
const TOUCH_RADIUS := 32.0
const PROMPT_TEXT := "Shift  Duck under"

var pose_scale_standing := Vector3.ONE
var pose_scale_crouched := Vector3.ONE


func _scenario() -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	root.size = Vector2i(1280, 720)
	await _skip_cinematic()
	await _wait_control()
	for i in 2400:
		if game.hud.get_node_or_null("FirstViewWarmupVeil") == null:
			break
		await _frames(1)
	await _seconds(0.5)
	_ensure_playing()
	game.progress.story["opening-lantern-ask"] = false
	game.progress.story["star-lantern-lit"] = true
	game.progress.story["star-wick"] = true
	game.progress.wishes = 1
	game.progress.write()
	await _seconds(0.4)
	_unlock_all()
	await _seconds(0.3)
	await _binding_checks()
	await _pose_and_motion_checks()
	_words_checks()
	for zone: String in ZONES:
		await _zone_pickup_checks(zone)
	print("CROUCH340_DONE poses=(%s,%s) zones=%d" % [
		str(pose_scale_standing), str(pose_scale_crouched), ZONES.size(),
	])
	_complete()


# --- bindings ---------------------------------------------------------------


func _binding_checks() -> void:
	var action := "crouch"
	_check(InputMap.has_action(action), "The input map has a crouch action")
	if not InputMap.has_action(action):
		return
	var keys: Array = []
	var pads: Array = []
	for event in InputMap.action_get_events(action):
		if event is InputEventKey:
			var key := event as InputEventKey
			keys.append(key.physical_keycode if key.physical_keycode != 0 else key.keycode)
		elif event is InputEventJoypadButton:
			pads.append((event as InputEventJoypadButton).button_index)
	print("CROUCH340_BINDING action=%s keys=%s pads=%s" % [action, str(keys), str(pads)])
	_check(keys.has(KEY_SHIFT), "Crouch is bound to Shift on the keyboard (%s)" % str(keys))
	_check(pads.has(JOY_BUTTON_DPAD_DOWN), "Crouch is bound to D-pad down on the pad (%s)" % str(pads))
	# Existing 13 actions stay in the map.
	var existing := ["left", "right", "forward", "back", "jump", "zap", "puff", "tool",
		"view", "replay", "codex", "pause", "start"]
	var missing: Array = []
	for name in existing:
		if not InputMap.has_action(name):
			missing.append(name)
	_check(missing.is_empty(), "The existing 13 input actions are unchanged (%s)" % str(missing))

	# Keyboard: a real Shift key event through Input.parse_input_event.
	_key(KEY_SHIFT, true)
	await _frames(12)
	_check(explorer.crouching, "Holding Shift (keyboard binding) crouches")
	_check(explorer.crouch_blend > 0.8, "Crouch blend is nearly full after 12 frames (%.2f)" % explorer.crouch_blend)
	_check(explorer.body.scale.y < explorer.body_base_scale.y * 0.75,
		"Holding Shift lowers the body visibly (scale y %.3f)" % explorer.body.scale.y)
	print("CROUCH340_DEVICE device=keyboard engaged=%s blend=%.2f scale_y=%.3f" % [
		str(explorer.crouching), explorer.crouch_blend, explorer.body.scale.y,
	])
	_key(KEY_SHIFT, false)
	await _frames(14)
	_check(not explorer.crouching, "Releasing Shift stands the child back up")
	_check(explorer.crouch_blend <= 0.01, "Crouch blend returns to zero (%.3f)" % explorer.crouch_blend)

	# Pad: a real D-pad down event through Input.parse_input_event.
	_pad_button(JOY_BUTTON_DPAD_DOWN, true)
	await _frames(12)
	_check(explorer.crouching, "Holding D-pad down (pad binding) crouches")
	print("CROUCH340_DEVICE device=pad button=%d engaged=%s blend=%.2f pad_active=%s" % [
		JOY_BUTTON_DPAD_DOWN, str(explorer.crouching), explorer.crouch_blend, str(game.hud.pad_active),
	])
	_check(game.hud.pad_active, "The pad event also switches the HUD to pad words")
	_check(game.hud._device_words(PROMPT_TEXT) == "D↓  Duck under",
		"Pad words show the D-pad down icon (%s)" % game.hud._device_words(PROMPT_TEXT))
	_pad_button(JOY_BUTTON_DPAD_DOWN, false)
	await _frames(14)
	_check(not explorer.crouching, "Releasing D-pad down stands the child back up")

	# Touch: a real ScreenTouch at the drawn crouch button.
	var spots := explorer.controls()
	var crouch_at: Vector2 = spots.crouch
	var min_gap := 1.0e9
	var nearest := ""
	for name in spots:
		if String(name) == "crouch":
			continue
		var gap: float = crouch_at.distance_to(Vector2(spots[name]))
		if gap < min_gap:
			min_gap = gap
			nearest = String(name)
	print("CROUCH340_TOUCH at=%s radius=%.0f puff=%s gap_puff=%.1f nearest=%s gap=%.1f" % [
		str(crouch_at.round()), TOUCH_RADIUS, str(Vector2(spots.puff).round()),
		crouch_at.distance_to(Vector2(spots.puff)), nearest, min_gap,
	])
	_check(crouch_at.distance_to(Vector2(spots.puff)) > TOUCH_RADIUS + 36.0,
		"The crouch button does not cover the puff button (gap %.1f m/px)" % crouch_at.distance_to(Vector2(spots.puff)))
	_check(min_gap > TOUCH_RADIUS + 31.0,
		"The crouch button clears every other control (nearest %s, gap %.1f)" % [nearest, min_gap])
	var third_before: bool = explorer.third_person
	var touch_at := _window_point(crouch_at)
	var down := InputEventScreenTouch.new()
	down.index = 0
	down.position = touch_at
	down.pressed = true
	Input.parse_input_event(down)
	await _frames(12)
	_check(explorer.crouching, "Holding the touch crouch button crouches")
	_check(explorer.crouch_finger == 0, "The touch crouch finger is tracked (%d)" % explorer.crouch_finger)
	_check(explorer.third_person == third_before, "The touch crouch press does not switch the view")
	print("CROUCH340_DEVICE device=touch pos=%s engaged=%s blend=%.2f finger=%d" % [
		str(crouch_at.round()), str(explorer.crouching), explorer.crouch_blend, explorer.crouch_finger,
	])
	var up := InputEventScreenTouch.new()
	up.index = 0
	up.position = touch_at
	up.pressed = false
	Input.parse_input_event(up)
	await _frames(14)
	_check(not explorer.crouching, "Lifting the finger stands the child back up")
	_check(explorer.crouch_finger == -1, "No touch crouch finger is left down")
	# Return the HUD to the keyboard wording for the prompt checks.
	explorer.touch_mode = false
	game.hud.pad_active = false
	await _frames(2)


func _pad_button(index: int, pressed: bool) -> void:
	var event := InputEventJoypadButton.new()
	event.button_index = index
	event.pressed = pressed
	Input.parse_input_event(event)
	Input.flush_buffered_events()


# --- pose, speed, jump, return ---------------------------------------------


func _pose_and_motion_checks() -> void:
	_ensure_playing()
	if not explorer.third_person:
		explorer.toggle_view()
	explorer.global_position = game.spawn.origin + Vector3.UP * 0.08
	explorer.velocity = Vector3.ZERO
	explorer.rotation.y = 0.0
	await _frames(24)
	_check(explorer.is_on_floor(), "The pose check starts on the ground")

	# Standing vs crouched stills from the same chase camera, HUD hidden.
	game.hud.visible = false
	await _frames(6)
	pose_scale_standing = explorer.body.scale / explorer.body_base_scale
	await _capture("340-pose-standing")
	_check_still("340-pose-standing")
	_key(KEY_SHIFT, true)
	await _frames(16)
	_check(explorer.crouching, "The pose still holds a full crouch")
	pose_scale_crouched = explorer.body.scale / explorer.body_base_scale
	print("CROUCH340_POSE blend=%.2f standing=(%.3f,%.3f,%.3f) crouched=(%.3f,%.3f,%.3f) eye_drop=%.2f" % [
		explorer.crouch_blend, pose_scale_standing.x, pose_scale_standing.y, pose_scale_standing.z,
		pose_scale_crouched.x, pose_scale_crouched.y, pose_scale_crouched.z, Explorer.CROUCH_EYE_DROP,
	])
	_check(absf(pose_scale_crouched.y - 0.62) < 0.02,
		"Crouched body is 0.62x tall (%.3f)" % pose_scale_crouched.y)
	_check(absf(pose_scale_crouched.x - 1.10) < 0.02,
		"Crouched body is 1.10x wide (%.3f)" % pose_scale_crouched.x)
	_check(pose_scale_crouched.y < pose_scale_standing.y * 0.7,
		"Crouch visibly lowers the body (%.3f vs %.3f)" % [pose_scale_crouched.y, pose_scale_standing.y])
	await _capture("340-pose-crouched")
	_check_still("340-pose-crouched")
	game.hud.visible = true
	_key(KEY_SHIFT, false)
	await _frames(16)
	# Count frames to return to standing from a held crouch.
	_key(KEY_SHIFT, true)
	await _frames(16)
	_check(explorer.crouching, "Crouch engages again for the return check")
	var press_frame := 0
	_key(KEY_SHIFT, false)
	while press_frame < 40 and explorer.crouch_blend > 0.001:
		await physics_frame
		press_frame += 1
	_check(press_frame <= 12, "Crouch returns to standing in %d frames (0.12 s blend)" % press_frame)
	_check(not explorer.crouching and is_equal_approx(explorer.body.scale.y, explorer.body_base_scale.y),
		"Body scale returns to standing (%.3f)" % explorer.body.scale.y)
	print("CROUCH340_RETURN frames=%d blend=%.3f scale_y=%.3f" % [
		press_frame, explorer.crouch_blend, explorer.body.scale.y,
	])

	# Speed: max horizontal speed while walking for 0.35 s, standing vs crouched.
	var stand_speed := await _walk_speed(false)
	await _frames(20)
	var crouch_speed := await _walk_speed(true)
	await _frames(20)
	var ratio := crouch_speed / maxf(stand_speed, 0.001)
	print("CROUCH340_SPEED standing=%.2f crouched=%.2f ratio=%.2f expected=%.2f" % [
		stand_speed, crouch_speed, ratio, Explorer.CROUCH_SPEED_MULT,
	])
	_check(stand_speed > 5.8, "Standing walk reaches the normal walk speed (%.2f m/s)" % stand_speed)
	_check(crouch_speed < stand_speed * 0.8 and crouch_speed > stand_speed * 0.6,
		"Crouched walk is slightly slower (%.2f m/s, %.2f of standing)" % [crouch_speed, ratio])
	_check(absf(ratio - 0.70) < 0.06, "Crouched walk is about 0.70x (%.2f)" % ratio)
	_check(not explorer.crouching, "The child is standing after the speed trials")

	# Jump out of a crouch is a normal jump and stands her up in the air.
	explorer.global_position = game.spawn.origin + Vector3.UP * 0.08
	explorer.velocity = Vector3.ZERO
	await _frames(20)
	_key(KEY_SPACE, true)
	await physics_frame
	var stand_jump_vy: float = explorer.velocity.y
	_key(KEY_SPACE, false)
	await _wait_landed(120)
	explorer.global_position = game.spawn.origin + Vector3.UP * 0.08
	explorer.velocity = Vector3.ZERO
	await _frames(20)
	_key(KEY_SHIFT, true)
	await _frames(14)
	_check(explorer.crouching, "Crouch engages before the jump")
	_key(KEY_SPACE, true)
	await physics_frame
	var crouch_jump_vy: float = explorer.velocity.y
	await _frames(2)
	_check(not explorer.crouching, "Jumping out of a crouch stands her up at once")
	_key(KEY_SPACE, false)
	_key(KEY_SHIFT, false)
	await _wait_landed(120)
	print("CROUCH340_JUMP standing_vy=%.2f crouched_vy=%.2f landed=%s crouching=%s" % [
		stand_jump_vy, crouch_jump_vy, str(explorer.is_on_floor()), str(explorer.crouching),
	])
	_check(stand_jump_vy > 6.5 and crouch_jump_vy > 6.5, "Both jumps leave the ground with a normal jump speed")
	_check(absf(crouch_jump_vy - stand_jump_vy) < 0.3,
		"A crouched jump has the same takeoff speed as a standing jump (%.2f vs %.2f)" % [crouch_jump_vy, stand_jump_vy])
	_check(explorer.is_on_floor(), "The crouched jump lands normally")
	await _frames(10)


func _wait_landed(max_frames: int) -> void:
	for i in max_frames:
		await physics_frame
		if explorer.is_on_floor() and i > 2:
			return


func _walk_speed(crouched: bool) -> float:
	explorer.global_position = game.spawn.origin + Vector3.UP * 0.08
	explorer.velocity = Vector3.ZERO
	explorer.rotation.y = 0.0
	if crouched:
		_key(KEY_SHIFT, true)
	await _frames(10)
	var top := 0.0
	_key(KEY_W, true)
	for i in 22:
		await physics_frame
		top = maxf(top, Vector2(explorer.velocity.x, explorer.velocity.z).length())
	_key(KEY_W, false)
	if crouched:
		_key(KEY_SHIFT, false)
	await _frames(4)
	return top


# --- prompt words -----------------------------------------------------------


func _words_checks() -> void:
	game.hud.pad_active = false
	explorer.touch_mode = false
	var keyboard: String = game.hud._device_words(PROMPT_TEXT)
	game.hud.pad_active = true
	var pad: String = game.hud._device_words(PROMPT_TEXT)
	game.hud.pad_active = false
	explorer.touch_mode = true
	var touch: String = game.hud._device_words(PROMPT_TEXT)
	explorer.touch_mode = false
	print("CROUCH340_WORDS keyboard='%s' pad='%s' touch='%s'" % [keyboard, pad, touch])
	_check(keyboard == PROMPT_TEXT, "Keyboard prompt is plain words (%s)" % keyboard)
	_check(pad == "D↓  Duck under", "Pad prompt shows D-pad down (%s)" % pad)
	_check(touch == "▼  Duck under", "Touch prompt shows the touch arrow (%s)" % touch)


# --- the three crouch pickups ----------------------------------------------


func _zone_pickup_checks(zone: String) -> void:
	var ok := await _go(zone)
	if not ok:
		_check(false, "crouch340 travels to %s" % zone)
		return
	await _seconds(0.45)
	_ensure_playing()
	game.hud.pad_active = false
	explorer.touch_mode = false
	var fun = game.island.get("fun_pass")
	if not is_instance_valid(fun):
		_check(false, "crouch340 %s has a FunPass layer" % zone)
		return
	var found: Array = []
	var walk_in := 0
	var elevated := 0
	var cover_nodes: Array = []
	for i: int in fun.pickups.size():
		var item: Dictionary = fun.pickups[i]
		if bool(item.walk_in):
			walk_in += 1
		else:
			elevated += 1
		if bool(item.get("crouch_only", false)):
			found.append(i)
	print("CROUCH340_INVENTORY zone=%s total=%d walk_in=%d elevated=%d crouch_only=%d covers=%d" % [
		zone, fun.pickups.size(), walk_in, elevated, found.size(), fun.covers.size(),
	])
	# 441: the Meadow look cut keeps 24 route pickups; Grove and Words keep 40.
	var want_total := 24 if zone == "meadow" else 40
	var want_walk := 19 if zone == "meadow" else 32
	var want_elevated := 5 if zone == "meadow" else 8
	_check(fun.pickups.size() == want_total, "crouch340 %s keeps %d pickups" % [zone, want_total])
	_check(walk_in == want_walk and elevated == want_elevated,
		"crouch340 %s keeps %d walk-in and %d elevated (crouch pickup stays in walk-in)" % [zone, want_walk, want_elevated])
	_check(found.size() == 1, "crouch340 %s has exactly one crouch-only pickup (%s)" % [zone, str(found)])
	_check(fun.covers.size() == 1, "crouch340 %s builds one low cover for it" % zone)
	if found.is_empty():
		return
	var index: int = int(found[0])
	var item: Dictionary = fun.pickups[index]
	var node: Node3D = item.node
	var base: Vector3 = item.base
	var ground := float(fun._ground_at(base.x, base.z))
	var lift := base.y - ground
	_check(bool(item.walk_in), "crouch340 %s crouch pickup stays a walk-in pickup" % zone)
	_check(absf(lift - 0.43) < 0.06, "crouch340 %s crouch pickup is lowered under the cover (lift %.2f m)" % [zone, lift])
	_check(bool(item.crouch_only), "crouch340 %s pickup is flagged crouch_only" % zone)
	if not fun.covers.is_empty():
		cover_nodes.append(fun.covers[0])
	var cover: Node3D = cover_nodes[0] if not cover_nodes.is_empty() else null
	_check(cover != null and cover.global_position.distance_to(Vector3(base.x, ground, base.z)) < 0.2,
		"crouch340 %s low cover sits over the crouch pickup" % zone)
	# Roof underside is 0.88 m above the ground and the orb top stays under it.
	var roof_ok := false
	if cover != null:
		var boxes := 0
		var min_y := 1.0e9
		var max_y := -1.0e9
		var floor_y: float = cover.global_position.y
		for child in cover.find_children("*", "MeshInstance3D", true, false):
			boxes += 1
			var mesh := child as MeshInstance3D
			if mesh != null and mesh.mesh != null:
				var box := mesh.mesh.get_aabb()
				for corner in 8:
					var world: Vector3 = mesh.global_transform * box.get_endpoint(corner)
					min_y = minf(min_y, world.y - floor_y)
					max_y = maxf(max_y, world.y - floor_y)
		roof_ok = boxes >= 5 and min_y >= -0.02 and max_y <= 1.06 and max_y >= 0.88
		print("CROUCH340_COVER zone=%s meshes=%d height=%.2f..%.2f" % [zone, boxes, min_y, max_y])
	_check(roof_ok, "crouch340 %s cover is low: roof about 1.0 m, open between posts" % zone)
	# Put the child in front of it, check the live prompt and take the still.
	var stand := await _prompt_stand(fun, base, ground)
	_check(stand != Vector3.ZERO, "crouch340 %s has a clear stand with the crouch prompt" % zone)
	if stand == Vector3.ZERO:
		return
	explorer.global_position = Vector3(stand.x, stand.y + 0.12, stand.z)
	explorer.velocity = Vector3.ZERO
	_ensure_playing()
	await _frames(10)
	_aim_at(Vector3(base.x, base.y - 0.10, base.z))
	await _frames(4)
	game._update_prompt()
	await _frames(2)
	_check(game.hud.prompt_text == PROMPT_TEXT,
		"crouch340 %s prompt reads plain words (%s)" % [zone, game.hud.prompt_text])
	await _zone_still(zone, base, ground, cover)
	# Standing take must fail, by walking into it and by a zap hit.
	var inter0: int = int(fun.interactions)
	explorer.global_position = Vector3(base.x, ground + 0.12, base.z)
	explorer.velocity = Vector3.ZERO
	await _frames(12)
	_check(explorer.is_on_floor() and not explorer.crouching, "crouch340 %s standing on the pickup spot" % zone)
	await _frames(20)
	_check(not bool(item.taken) and int(fun.interactions) == inter0,
		"crouch340 %s standing walk-in does not take the crouch pickup" % zone)
	if is_instance_valid(item.target):
		item.target.zap()
	await _frames(8)
	_check(not bool(item.taken) and int(fun.interactions) == inter0,
		"crouch340 %s a standing zap hit does not take the crouch pickup" % zone)
	print("CROUCH340_STAND zone=%s node=%s taken=%s interactions=%d" % [
		zone, String(node.name), str(bool(item.taken)), int(fun.interactions) - inter0,
	])
	# Crouched take succeeds on the same spot.
	var y_before: float = node.global_position.y
	_key(KEY_SHIFT, true)
	var take_frames := 0
	while take_frames < 30 and not bool(item.taken):
		await physics_frame
		take_frames += 1
	_check(explorer.crouching and bool(item.taken),
		"crouch340 %s crouched take succeeds (frame %d)" % [zone, take_frames])
	var peak := y_before
	for i in 40:
		await physics_frame
		if is_instance_valid(node):
			peak = maxf(peak, node.global_position.y)
	var hidden := not bool(node.visible)
	_key(KEY_SHIFT, false)
	await _frames(8)
	print("CROUCH340_TAKE zone=%s node=%s index=%d frames=%d taken=%s interactions_gain=%d rise=%.2f hidden=%s" % [
		zone, String(node.name), index, take_frames, str(bool(item.taken)),
		int(fun.interactions) - inter0, peak - y_before, str(hidden),
	])
	_check(hidden and peak - y_before >= 0.80,
		"crouch340 %s crouched take pops cleanly (rise %.2f, hidden=%s)" % [zone, peak - y_before, str(hidden)])
	await _seconds(0.2)


func _prompt_stand(fun, base: Vector3, ground: float) -> Vector3:
	for radius: float in [2.7, 2.3, 3.0, 2.0]:
		for i in 24:
			var angle := TAU * float(i) / 24.0
			var x: float = base.x + cos(angle) * radius
			var z: float = base.z + sin(angle) * radius
			var g := float(fun._ground_at(x, z))
			var terrain := float(GroundProbe.height(game.island, x, z, g))
			if absf(g - terrain) > 0.25 or absf(g - ground) > 0.9:
				continue
			if _near_portal_spot(x, z, 3.0):
				continue
			if not _line_clear(Vector3(x, g + 1.42, z), Vector3(base.x, base.y - 0.05, base.z)):
				continue
			explorer.global_position = Vector3(x, g + 0.12, z)
			explorer.velocity = Vector3.ZERO
			_ensure_playing()
			await _frames(8)
			if not explorer.is_on_floor():
				continue
			_aim_at(Vector3(base.x, base.y - 0.10, base.z))
			await _frames(4)
			game._update_prompt()
			await _frames(2)
			if game.hud.prompt_text == PROMPT_TEXT:
				return Vector3(x, g, z)
	return Vector3.ZERO


func _near_portal_spot(x: float, z: float, radius: float) -> bool:
	for portal in game.island.portals:
		var p: Vector3 = portal.global_position
		if Vector2(x - p.x, z - p.z).length() < radius:
			return true
	return false


func _line_clear(from: Vector3, to: Vector3) -> bool:
	var space := explorer.get_world_3d().direct_space_state
	if space == null:
		return true
	var query := PhysicsRayQueryParameters3D.create(from, to, 1)
	var hit := space.intersect_ray(query)
	if hit.is_empty():
		return true
	return from.distance_to(hit.position) >= from.distance_to(to) - 0.25


func _zone_still(zone: String, base: Vector3, ground: float, cover: Node3D) -> void:
	var tag := "340-crouch-%s" % zone
	var away: Vector3 = explorer.global_position - Vector3(base.x, ground, base.z)
	away.y = 0.0
	if away.length() < 0.1:
		away = Vector3(0.0, 0.0, 1.0)
	away = away.normalized()
	var side := Vector3(-away.z, 0.0, away.x)
	var cam := Camera3D.new()
	cam.fov = 70.0
	cam.far = 310.0
	game.add_child(cam)
	var centre := Vector3(base.x, ground + 0.45, base.z)
	cam.global_position = centre + away * 1.5 + side * 1.9 + Vector3.UP * 1.15
	cam.look_at(centre, Vector3.UP)
	cam.make_current()
	await _frames(8)
	await _capture(tag)
	print("CROUCH340_STILL name=%s cover=%s prompt='%s'" % [tag, str(cover != null), game.hud.prompt_text])
	_check_still(tag)
	cam.queue_free()
	if is_instance_valid(explorer.camera):
		explorer.camera.make_current()
	await _frames(4)


func _check_still(tag: String) -> void:
	var path := out_dir.path_join(tag + ".png")
	var img: Image = Image.load_from_file(path) if FileAccess.file_exists(path) else null
	var size := img.get_size() if img != null else Vector2i.ZERO
	_check(size == Vector2i(1280, 720), "crouch340 %s still is 1280x720 (%s)" % [tag, str(size)])
