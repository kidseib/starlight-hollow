# 647f hand check: the sleepy ending card at the Page Puff story stand (Words),
# third person, on the ordinary approach, aimed the way a player aims: the
# reticle dot is put on the card by nudging yaw and pitch on the real camera,
# then the game's own target tick is read and a press is made.
# Headless or windowed (1200x690, 1280x720). Not a suite probe.
# Run: Godot [--headless|--resolution WxH] --audio-driver Dummy --qa-no-focus-pause
#        --path godot --script <this file>
extends SceneTree

const GAME := preload("res://world/meadow.tscn")

var game
var explorer
var base := "user://hand-sleepy-%d" % Time.get_ticks_usec()
var errors := 0
var checks := 0
var _zapped := [0]


func _initialize() -> void:
	call_deferred("_run")


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _check(ok: bool, label: String) -> void:
	checks += 1
	if ok:
		print("PASS: ", label)
	else:
		errors += 1
		printerr("FAIL: ", label)


func _cname(col: Object) -> String:
	if col == null:
		return "none"
	return col.name if not col.name.is_empty() else str(col)


func _cam_ray_hit(span: float) -> Object:
	var cam: Camera3D = explorer.camera
	var fwd: Vector3 = -cam.global_basis.z
	var q := PhysicsRayQueryParameters3D.create(cam.global_position, cam.global_position + fwd * span, 3, [explorer.get_rid()])
	var hit: Dictionary = explorer.get_world_3d().direct_space_state.intersect_ray(q)
	return hit.get("collider")


func _aim_at(point: Vector3) -> void:
	var eye: Vector3 = explorer.global_position + Vector3(0, 1.45, 0)
	var offset := point - eye
	explorer.rotation.y = atan2(-offset.x, -offset.z)
	explorer.look_pitch = atan2(offset.y, Vector2(offset.x, offset.z).length())


## Turn yaw and pitch so the chase camera centre ray passes through `point`,
## the way a player turns the look: the same steady-state boom the game uses
## (qa_base._aim_shot_at), then let the camera settle and the game's own target
## tick run. Returns the final off-axis distance in metres (negative = the
## solved look point was behind the camera).
func _look_through_camera(point: Vector3) -> float:
	# Start with the look line on the card, then close the loop on the real
	# camera: measure the angle from the settled camera forward to the card,
	# add it to yaw and pitch, let the camera settle, repeat. A player does the
	# same: turn the look until the dot is on the thing.
	var head: Vector3 = explorer.global_position + Vector3(0, 1.45, 0)
	var want: Vector3 = point - head
	_aim_at(point)
	await _frames(2)
	var off := -1.0
	for it in 44:
		await _frames(24)
		var cam: Camera3D = explorer.camera
		var cf: Vector3 = -cam.global_basis.z
		var to_p: Vector3 = (point - cam.global_position).normalized()
		var dyaw: float = wrapf(atan2(-to_p.x, -to_p.z) - atan2(-cf.x, -cf.z), -PI, PI)
		var dpitch: float = asin(clampf(to_p.y, -1.0, 1.0)) - asin(clampf(cf.y, -1.0, 1.0))
		var dist: float = (point - cam.global_position).dot(cf)
		off = ((point - cam.global_position) - cf * dist).length()
		if dist > 0.0 and off < 0.01:
			print("HAND647F loop it=%d off=%.4f dyaw=%.4f dpitch=%.4f" % [it, off, dyaw, dpitch])
			return off
		explorer.rotation.y += dyaw
		explorer.look_pitch = clampf(explorer.look_pitch + dpitch, -explorer.LOOK_PITCH_LIMIT, explorer.LOOK_PITCH_LIMIT)
		explorer._chase_started = false
		if it >= 38:
			print("HAND647F loop it=%d off=%.4f dyaw=%.4f dpitch=%.4f pitch=%.3f cam=%s" % [it, off, dyaw, dpitch, explorer.look_pitch, str(cam.global_position.round())])
	return off


func _run() -> void:
	var vp: Vector2 = root.get_visible_rect().size
	var win: Vector2 = Vector2(DisplayServer.window_get_size()) if DisplayServer.get_name() != "headless" else Vector2.ZERO
	print("HAND647F display=%s viewport=%s window=%s" % [DisplayServer.get_name(), str(vp.round()), str(win.round())])
	game = GAME.instantiate()
	game.save_base = base
	root.add_child(game)
	explorer = game.explorer
	await _frames(5)
	game._enter()
	await _frames(4)
	explorer.reduced_motion = false
	game._travel("words")
	await _frames(14)
	var story := game.island.page_story as PagePuffStory
	_check(game.island.id == "words" and story != null and story.name == "PagePuffStory", "the Words island has the Page Puff story stand")
	if story == null:
		_finish()
		return
	var mossy := story.targets[PagePuffStory.MOSSY] as ZapTarget
	var starry := story.targets[PagePuffStory.STARRY] as ZapTarget
	_check(mossy != null and starry != null and mossy.collision_layer == 2, "the two ending cards are ordinary layer-2 targets")
	if mossy == null:
		_finish()
		return
	# The ordinary approach, exactly as island_hours_smoke stands: 2.4 m south of
	# the stand, in third person (the game default).
	explorer.third_person = true
	explorer._apply_view()
	explorer._chase_started = false
	explorer.global_position = story.global_position + story.global_transform.basis.z * 2.4 + Vector3(0, 0.08, 0)
	explorer.velocity = Vector3.ZERO
	explorer.rotation.y = 0.0
	explorer.look_pitch = 0.0
	mossy.zapped.connect(func() -> void: _zapped[0] += 1)
	await _frames(20)
	var head: Vector3 = explorer.global_position + Vector3(0, 1.45, 0)
	var cam0: Vector3 = explorer.camera.global_position
	print("HAND647F stand=%s mossy=%s starry=%s child=%s head=%s cam=%s third=%s" % [
		str(story.global_position.round()), str(mossy.global_position.round()), str(starry.global_position.round()),
		str(explorer.global_position.round()), str(head.round()), str(cam0.round()), str(explorer.third_person)])
	# Third person: turn the look so the reticle dot is on the sleepy card, the
	# way a player aims, and let the game's own target tick run.
	var steps := await _look_through_camera(mossy.global_position)
	await _frames(6)
	var cam: Camera3D = explorer.camera
	var cam_fwd: Vector3 = -cam.global_basis.z
	var dist: float = (mossy.global_position - cam.global_position).dot(cam_fwd)
	var off_axis: float = ((mossy.global_position - cam.global_position) - cam_fwd * dist).length()
	var screen: Vector2 = cam.unproject_position(mossy.global_position)
	var in_view: bool = not cam.is_position_behind(mossy.global_position) and screen.x >= 0.0 and screen.y >= 0.0 and screen.x <= vp.x and screen.y <= vp.y
	var reticle: String = game.hud.third_reticle_state()
	var pill: String = str(game.hud.prompt_text)
	print("HAND647F reticle_to_card steps=%d look_pitch=%.3f yaw=%.3f dot_off_axis=%.3f canvas=%s on_screen=%s in_frustum=%s" % [
		steps, explorer.look_pitch, explorer.rotation.y, off_axis, str(screen.round()), str(in_view), str(cam.is_position_in_frustum(mossy.global_position))])
	print("HAND647F game aim_hit=%s current=%s aim_blocked=%s reticle=%s pill='%s' cam_ray_hit=%s" % [
		_cname(explorer.aim.get_collider()), _cname(explorer.current_target), str(explorer.aim_blocked), reticle, pill, _cname(_cam_ray_hit(16.0))])
	_check(off_axis < 0.02, "the reticle dot is on the sleepy card (off axis %.3f m)" % off_axis)
	_check(in_view and cam.is_position_in_frustum(mossy.global_position), "the sleepy ending card is on screen from the ordinary approach")
	_check(_cam_ray_hit(16.0) == mossy, "the camera centre ray hits the sleepy card")
	_check(explorer.aim.get_collider() == mossy, "the shot ray from her head hits the sleepy card")
	_check(explorer.current_target == mossy and not explorer.aim_blocked, "the game's target is the sleepy card and the shot is not blocked")
	_check(mossy.visible and story.cards[PagePuffStory.MOSSY].visible, "the sleepy ending card shows")
	# A press from the player path.
	explorer.pending_zap = true
	await _frames(4)
	explorer.pending_zap = false
	var deadline := Time.get_ticks_msec() + 6000
	while Time.get_ticks_msec() < deadline and story.chosen_id != PagePuffStory.MOSSY:
		await physics_frame
	await _frames(6)
	print("HAND647F press zapped=%d chosen='%s' page_visible=%s ending_visible=%s zaps_left_layer=%d" % [
		_zapped[0], story.chosen_id, str(story.page.visible), str(story.mossy_tableau.visible or story.page_mossy.visible), mossy.collision_layer])
	_check(_zapped[0] == 1 and story.chosen_id == PagePuffStory.MOSSY, "one press with the dot on the card picks the sleepy ending")
	_check(story.page.visible and story.page_mossy.visible, "the sleepy ending is shown in the world after the press")
	_check(not story.cards[PagePuffStory.MOSSY].visible and not story.cards[PagePuffStory.STARRY].visible, "both choice cards leave the stand after the choice")
	_finish()


func _finish() -> void:
	print("QA hand_check_sleepy_card: %d check(s), %d failure(s)" % [checks, errors])
	quit(1 if errors > 0 else 0)
