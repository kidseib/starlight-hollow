# Piece 520 probe: does the view heading stay put when the child comes back from
# the pause card ("Keep exploring")?
#
# The pause card hands the pointer back: mouse_mode goes VISIBLE -> CAPTURED.
# When the pointer is grabbed again from the off-centre "Keep exploring" button,
# the engine's re-capture motion event carries the jump from the button to the
# capture point, and Explorer._input applied it as look; D2 (piece 519) saw the
# view swing about a quarter turn in first person.
#
# This probe does what a child does: Esc -> pause card -> pointer parked on the
# "Keep exploring" button -> press it (the real pause-resume path), then sends
# the first motion event after the pointer is grabbed again (360 px right, 40 px
# down: the pointer re-capture jump) through the game's normal captured-mouse
# path and reads the shown camera yaw and pitch before the pause and after the
# resume. Both must change by less than 0.02 rad. It runs in third person and
# first person. A later small move proves look still turns the view after the
# dropped delta.
#
# Run once per land from a fresh scratch save base (never the real user:// data):
#   qa.ps1 -Out build/qa/520-before-grove -Scenario tools/qa/qa_520_resume_look.gd
#     -Env @("STARLIGHT_QA_SAVE_BASE=C:/.../run-grove/save",
#            "QA520_LAND=grove", "QA520_FIXTURE=C:/.../grove-0.json")
# The fixture is the 514 walk save with `zone` set to the land and three
# sunbeams lit (opening ready), copied to `<save_base>-0.json` before boot.
# With no QA520_FIXTURE the probe boots a fresh save through the normal Play
# click and stays in the land the save loads.
extends "res://tools/qa/qa_base.gd"

const JUMP_PX := Vector2(360.0, -40.0)
const CHECK_TURN_PX := -140.0
const LIMIT_RAD := 0.02

var land := "grove"
var fixture_used := false


func boot_with_play() -> bool:
	# This probe presses Play itself, the way piece 517's probe does.
	return false


func _initialize() -> void:
	super._initialize()
	land = OS.get_environment("QA520_LAND")
	if land.is_empty():
		land = "grove"
	var fixture := OS.get_environment("QA520_FIXTURE")
	if fixture.is_empty():
		return
	var dst := base + "-0.json"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(base).get_base_dir())
	var copied := DirAccess.copy_absolute(fixture, ProjectSettings.globalize_path(dst))
	fixture_used = copied == OK
	print("P520 %s fixture=%s dst=%s copy=%d base=%s" % [land, fixture, dst, copied, base])


func frames_passed(_count: int) -> void:
	await process_frame


func _press_enter_resume() -> void:
	# The pause card focuses its "Keep exploring" button; Enter presses it.
	await _tap(KEY_ENTER)
	for i in 90:
		if not game.hud.start_card.visible:
			return
		await process_frame
	var button: Button = game.hud.enter_button
	if is_instance_valid(button) and game.hud.start_card.visible:
		await _click(button.get_global_rect().get_center())


func _cam() -> Camera3D:
	return game.get_viewport().get_camera_3d()


func _view_angles() -> Vector2:
	# Shown camera forward (-Z) as yaw and pitch, radians.
	var fwd: Vector3 = -_cam().global_basis.z
	return Vector2(atan2(-fwd.x, -fwd.z), asin(clampf(fwd.y, -1.0, 1.0)))


func _wrap(a: float) -> float:
	return wrapf(a, -PI, PI)


func _pause_resume_jump(tag: String, expect_first_person: bool) -> void:
	# Freeze the heading the child had before the pause card.
	await _frames(4)
	var cam0 := _view_angles()
	var yaw0: float = explorer.rotation.y
	var pitch0: float = explorer.look_pitch
	var mode_before := int(Input.mouse_mode)

	await _tap(KEY_ESCAPE)
	await _frames(4)
	var card_open: bool = game.hud.start_card.visible
	var inactive: bool = not explorer.active
	var mode_paused := int(Input.mouse_mode)
	print("P520 %s %s PAUSE card=%s child_active=%s mouse_mode=%d->%d third_person=%s" % [
		land, tag, str(card_open), str(explorer.active), mode_before, mode_paused, str(explorer.third_person),
	])
	_check(card_open, "%s %s PAUSE: Escape opens the pause card" % [land, tag])
	_check(inactive, "%s %s PAUSE: the child is not in control while paused" % [land, tag])

	# Park the pointer on the "Keep exploring" button, the way a click leaves it
	# there, then press it.
	var button: Button = game.hud.enter_button
	var btn_canvas := Vector2.ZERO
	if is_instance_valid(button):
		btn_canvas = button.get_global_rect().get_center()
	Input.warp_mouse(btn_canvas)
	await _frames(3)
	var warp_pos := game.get_viewport().get_mouse_position()
	# Resume through the button press (Enter or click, same HUD signal).
	await _press_enter_resume()
	var waited := 0
	while not explorer.active and waited < 120:
		await physics_frame
		waited += 1
	# The re-capture jump: the first real motion event after the pointer is
	# grabbed again (360 px right, 40 px down: the size of the jump from the
	# off-centre button to the capture point). Injected through the game's normal
	# mouse path: qa_look_input stays off, so this is the captured-pointer branch
	# Explorer._input uses for a real mouse. Without the fix this swings the view
	# (measured 1.05 rad yaw before); with it, the first delta is dropped.
	var grace_before := str(explorer.get("look_capture_grace"))
	_mouse_move(JUMP_PX.x, JUMP_PX.y)
	await _frames(10)
	var mode_resumed := int(Input.mouse_mode)
	var cam1 := _view_angles()
	var yaw1: float = explorer.rotation.y
	var pitch1: float = explorer.look_pitch
	var dyaw := absf(_wrap(cam1.x - cam0.x))
	var dpitch := absf(cam1.y - cam0.y)
	var cdyaw := absf(_wrap(yaw1 - yaw0))
	var cdpitch := absf(pitch1 - pitch0)
	print("P520 %s %s RESUME card=%s child_active=%s mouse_mode=%d third_person=%s waited_frames=%d button=%s warp_mouse=%s grace_before_jump=%s" % [
		land, tag, str(game.hud.start_card.visible), str(explorer.active), mode_resumed, str(explorer.third_person),
		waited, str(btn_canvas), str(warp_pos), grace_before,
	])
	_check(not game.hud.start_card.visible, "%s %s RESUME: Keep exploring closes the pause card" % [land, tag])
	_check(explorer.active, "%s %s RESUME: the child is back in control" % [land, tag])
	_check(mode_resumed == int(Input.MOUSE_MODE_CAPTURED), "%s %s RESUME: the pointer is captured again (mode %d)" % [land, tag, mode_resumed])
	_check(explorer.third_person != expect_first_person, "%s %s RESUME: in the expected view (third_person=%s)" % [land, tag, str(explorer.third_person)])
	print("P520 %s %s JUMP px=(%.0f,%.0f) cam_yaw %.4f->%.4f (d=%.4f) cam_pitch %.4f->%.4f (d=%.4f) child_yaw_d=%.4f child_pitch_d=%.4f limit=%.2f" % [
		land, tag, JUMP_PX.x, JUMP_PX.y, cam0.x, cam1.x, dyaw, cam0.y, cam1.y, dpitch, cdyaw, cdpitch, LIMIT_RAD,
	])
	_check(dyaw < LIMIT_RAD, "%s %s: the shown camera yaw changes < %.2f rad on resume (%.4f)" % [land, tag, LIMIT_RAD, dyaw])
	_check(dpitch < LIMIT_RAD, "%s %s: the shown camera pitch changes < %.2f rad on resume (%.4f)" % [land, tag, LIMIT_RAD, dpitch])
	_check(cdyaw < LIMIT_RAD and cdpitch < LIMIT_RAD, "%s %s: child heading and look pitch unchanged on resume (%.4f, %.4f)" % [land, tag, cdyaw, cdpitch])

	# Look must still turn on the normal captured path after the resume.
	var before_turn := _view_angles()
	_mouse_move(CHECK_TURN_PX, 0.0)
	await _frames(10)
	var after_turn := _view_angles()
	var turn := absf(_wrap(after_turn.x - before_turn.x))
	print("P520 %s %s LOOK_AFTER px=%.0f cam_yaw_delta=%.4f" % [land, tag, CHECK_TURN_PX, turn])
	_check(turn > 0.05, "%s %s: look still turns the view after resume (%.4f rad)" % [land, tag, turn])


func _scenario() -> void:
	for i in 30:
		if is_instance_valid(game.cinematic):
			break
		await frames_passed(1)
	await _frames(6)
	print("P520 %s TITLE zone=%s opening_ready=%s fixture=%s card=%s" % [
		land, game.progress.zone, str(game.progress.opening_ready()), str(fixture_used), str(game.hud.start_card.visible),
	])
	if fixture_used:
		_check(game.progress.zone == land, "%s TITLE: fixture loaded in the requested land (%s)" % [land, game.progress.zone])
	await _press_play()
	for i in 1500:
		if game.entered and not game.warmup_running:
			break
		await physics_frame
	await _frames(8)
	print("P520 %s AFTER_PLAY land=%s entered=%s child_active=%s third_person=%s mouse_mode=%d" % [
		land, game.island.id, str(game.entered), str(explorer.active), str(explorer.third_person), int(Input.mouse_mode),
	])
	_check(game.entered and explorer.active, "%s AFTER_PLAY: Play entered the world and the child is in control" % land)
	if fixture_used:
		_check(game.island.id == land, "%s AFTER_PLAY: the world is %s (got %s)" % [land, land, game.island.id])

	# Third person: Esc -> Keep exploring -> pointer re-capture.
	if not explorer.third_person:
		explorer.toggle_view()
		await _frames(6)
	await _pause_resume_jump("THIRD", false)

	# First person: same route.
	explorer.toggle_view()
	await _frames(8)
	await _pause_resume_jump("FIRST", true)

	await RenderingServer.frame_post_draw
	var shot := out_dir.path_join("p520-%s-after-resume.png" % land)
	var img := root.get_texture().get_image()
	if img != null:
		img.save_png(shot)
		print("P520 %s SHOT %s" % [land, shot])
	_complete()
