# Piece 517 probe: after Play from the title screen with a save whose opening is
# already done (three sunbeams lit), which camera does the viewport actually
# show, and does that camera follow the child and turn with look input?
#
# Run once per land from a fresh scratch folder (never the real user:// data):
#   qa.ps1 -Out build/qa/517-probe-meadow -Scenario tools/qa/qa_517_camera.gd
#     -Env @("STARLIGHT_QA_SAVE_BASE=C:/.../run-meadow/save",
#            "QA517_LAND=meadow", "QA517_FIXTURE=C:/.../fixtures/meadow-0.json")
# The fixture is copied to `<save_base>-0.json` before the game boots.
extends "res://tools/qa/qa_base.gd"

var land := "meadow"
var title_cam_before: Camera3D


func boot_with_play() -> bool:
	# This probe presses Play itself, after reading the title camera.
	return false


func _initialize() -> void:
	super._initialize()
	land = OS.get_environment("QA517_LAND")
	var fixture := OS.get_environment("QA517_FIXTURE")
	var dst := base + "-0.json"
	if fixture.is_empty():
		push_error("QA517_FIXTURE is empty")
		return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(base).get_base_dir())
	var copied := DirAccess.copy_absolute(fixture, ProjectSettings.globalize_path(dst))
	print("P517 %s fixture=%s dst=%s copy=%d base=%s" % [land, fixture, dst, copied, base])


func _cam_name(cam: Camera3D) -> String:
	if cam == null:
		return "<null>"
	if cam == explorer.camera:
		return "child"
	if is_instance_valid(game.cinematic) and cam == game.cinematic.camera:
		return "title"
	return str(cam.get_path())


func _active() -> Camera3D:
	return game.get_viewport().get_camera_3d()


func _fmt(v: Vector3) -> String:
	return "(%.2f,%.2f,%.2f)" % [v.x, v.y, v.z]


func _look_test(tag: String, pixels: float) -> bool:
	var cam := _active()
	var yaw0: float = explorer.rotation.y
	var fwd0: Vector3 = -cam.global_basis.z
	_mouse_move(pixels, 0.0)
	for i in 12:
		await physics_frame
		if absf(explorer.rotation.y - yaw0) > 0.01:
			break
	await _frames(2)
	var cam2 := _active()
	var yaw1: float = explorer.rotation.y
	var fwd1: Vector3 = -cam2.global_basis.z
	var yaw_delta := absf(yaw1 - yaw0)
	var view_delta := fwd0.angle_to(fwd1)
	var same_cam := cam2 == cam
	print("P517 %s LOOK_%s pixels=%.0f same_cam=%s active=%s mouse_mode=%d yaw_delta=%.4f view_delta=%.4f" % [
		land, tag, pixels, str(same_cam), _cam_name(cam2), int(Input.mouse_mode), yaw_delta, view_delta,
	])
	_check(same_cam and cam2 == explorer.camera, "%s LOOK_%s: the shown camera is the child's camera" % [land, tag])
	_check(yaw_delta > 0.05, "%s LOOK_%s: look input turns the child (yaw %.3f -> %.3f)" % [land, tag, yaw0, yaw1])
	_check(view_delta > 0.05, "%s LOOK_%s: the shown camera's view turns (%.4f rad)" % [land, tag, view_delta])
	return same_cam and yaw_delta > 0.05 and view_delta > 0.05


func _walk_test(tag: String, seconds: float) -> bool:
	var cam := _active()
	var p0: Vector3 = explorer.global_position
	var c0: Vector3 = cam.global_position
	_key(KEY_W, true)
	await _seconds(seconds)
	_key(KEY_W, false)
	await _frames(4)
	var cam2 := _active()
	var p1: Vector3 = explorer.global_position
	var c1: Vector3 = cam2.global_position
	var child_d := p0.distance_to(p1)
	var cam_d := c0.distance_to(c1)
	var gap := p1.distance_to(c1)
	var same_cam := cam2 == cam
	print("P517 %s WALK_%s sec=%.2f same_cam=%s active=%s child=%s->%s moved=%.2f cam=%s->%s moved=%.2f gap=%.2f" % [
		land, tag, seconds, str(same_cam), _cam_name(cam2), _fmt(p0), _fmt(p1), child_d,
		_fmt(c0), _fmt(c1), cam_d, gap,
	])
	_check(same_cam and cam2 == explorer.camera, "%s WALK_%s: the shown camera is the child's camera" % [land, tag])
	_check(child_d > 0.3, "%s WALK_%s: the child walks (%.2f m)" % [land, tag, child_d])
	_check(cam_d > 0.3, "%s WALK_%s: the shown camera moves with the child (%.2f m)" % [land, tag, cam_d])
	_check(gap < 9.0, "%s WALK_%s: the shown camera stays at chase distance (%.2f m)" % [land, tag, gap])
	return same_cam and child_d > 0.3 and cam_d > 0.3 and gap < 9.0


func _scenario() -> void:
	# Title screen: the wide title camera is current and the save is the fixture.
	for i in 12:
		if is_instance_valid(game.cinematic):
			break
		await frames_passed(1)
	await _frames(6)
	title_cam_before = _active()
	var title_cam: Camera3D = game.cinematic.camera if is_instance_valid(game.cinematic) else null
	print("P517 %s TITLE zone=%s opening_ready=%s sunbeams=%d active=%s is_title=%s is_child=%s start_card=%s" % [
		land, game.progress.zone, str(game.progress.opening_ready()), game.progress.sunbeam_count(),
		_cam_name(title_cam_before), str(title_cam_before == title_cam), str(title_cam_before == explorer.camera),
		str(game.hud.start_card.visible),
	])
	_check(game.progress.zone == land, "%s TITLE: the save loaded in the requested land (%s)" % [land, game.progress.zone])
	_check(game.progress.opening_ready(), "%s TITLE: the fixture's opening is ready (cold open is skipped)" % land)
	_check(title_cam_before == title_cam, "%s TITLE: the title camera is current before Play" % land)
	_check(game.cinematic.playing == false, "%s TITLE: the cold open is not playing before Play" % land)

	# Real Play button.
	await _press_play()
	# Warm-up owns the handoff to control; wait until it has finished.
	for i in 1500:
		if game.entered and not game.warmup_running:
			break
		await physics_frame
	await _frames(6)
	var after := _active()
	print("P517 %s AFTER_PLAY entered=%s active_flag=%s warmup_running=%s active_cam=%s child_active=%s child_third_person=%s veil=%s" % [
		land, str(game.entered), str(explorer.active), str(game.warmup_running), _cam_name(after),
		str(explorer.active), str(explorer.third_person),
		str(game.hud.get_node_or_null("FirstViewWarmupVeil") != null),
	])
	_check(game.entered, "%s AFTER_PLAY: Play entered the world" % land)
	_check(explorer.active, "%s AFTER_PLAY: the child is in control" % land)
	_check(after == explorer.camera, "%s AFTER_PLAY: the shown camera is the child's camera (got %s)" % [land, _cam_name(after)])
	_check(explorer.camera.current, "%s AFTER_PLAY: the child's camera is flagged current" % land)
	_check(not (is_instance_valid(title_cam) and title_cam.current), "%s AFTER_PLAY: the title camera is no longer current" % land)

	# Look and walk on the camera whose picture is shown.
	explorer.qa_look_input = true
	await _frames(2)
	await _look_test("AFTER_PLAY", 140.0)
	await _walk_test("AFTER_PLAY", 1.0)
	await _walk_test("AFTER_PLAY2", 0.6)
	await _look_test("AFTER_PLAY_TURN", -90.0)

	# The screenshot is taken from the same viewport the camera check reads.
	await RenderingServer.frame_post_draw
	var shot := out_dir.path_join("p517-%s-after-play.png" % land)
	var img := root.get_texture().get_image()
	if img != null:
		img.save_png(shot)
		print("P517 %s SHOT %s" % [land, shot])

	# Pause and "Keep exploring": the child's camera must stay current.
	await _tap(KEY_ESCAPE)
	await _frames(4)
	print("P517 %s PAUSE start_card=%s child_active=%s active_cam=%s" % [
		land, str(game.hud.start_card.visible), str(explorer.active), _cam_name(_active()),
	])
	_check(game.hud.start_card.visible, "%s PAUSE: Escape opens the pause card" % land)
	_check(not explorer.active, "%s PAUSE: the child is not in control while paused" % land)
	await _press_enter_resume()
	await _frames(6)
	print("P517 %s RESUME start_card=%s child_active=%s active_cam=%s" % [
		land, str(game.hud.start_card.visible), str(explorer.active), _cam_name(_active()),
	])
	_check(not game.hud.start_card.visible, "%s RESUME: Keep exploring closes the pause card" % land)
	_check(explorer.active, "%s RESUME: the child is back in control" % land)
	_check(_active() == explorer.camera, "%s RESUME: the shown camera is still the child's camera (got %s)" % [land, _cam_name(_active())])
	explorer.qa_look_input = true
	await _frames(2)
	await _look_test("RESUME", 110.0)
	await _walk_test("RESUME", 0.6)
	_complete()


func frames_passed(_count: int) -> void:
	await process_frame


func _press_enter_resume() -> void:
	# The pause card focuses its "Keep exploring" button; Enter presses it.
	await _tap(KEY_ENTER)
	for i in 90:
		if not game.hud.start_card.visible:
			return
		await process_frame
	# Fallback: click the button the same way the Play click is made.
	var button: Button = game.hud.enter_button
	if is_instance_valid(button) and game.hud.start_card.visible:
		await _click(button.get_global_rect().get_center())
