# Piece 591: is the start of the game playable after the opening cinematic?
# A person-equivalent test: click Play, see the cold open start, press Enter
# once the way a player skips it, then poll for the state the game really
# reaches (the cinematic has ended and the explorer is in control) with a named
# cap of CONTROL_CAP_FRAMES = 1800 physics frames (30 s at 60 Hz). It also
# records the old 10-frame snapshot (inactive, pointer visible) so the timing
# difference is visible. At control it checks the explorer is active, the
# pointer is captured, the shown camera is the explorer's camera, and a real
# mouse motion through the captured-pointer path turns the view (yaw delta).
#
#   powershell -NoProfile -ExecutionPolicy Bypass -File tools/qa/windows/qa.ps1 \
#     -Out build/qa/591/start -Scenario tools/qa/qa_591_start_control.gd
extends "res://tools/qa/qa_base.gd"

const CONTROL_CAP_FRAMES := 1800  # 30 s at 60 Hz: generous, named cap
const CAPTURE_JUMP_PX := Vector2(360.0, -40.0)
const LOOK_PROBE_PX := 140.0


func boot_with_play() -> bool:
	# The probe clicks the real Play button itself, the way a player does.
	return false


func _view_yaw() -> float:
	var cam := game.get_viewport().get_camera_3d()
	if cam == null:
		return 0.0
	var fwd: Vector3 = -cam.global_basis.z
	return atan2(-fwd.x, -fwd.z)


func _scenario() -> void:
	# Title card up, then a real Play click.
	for i in 30:
		if is_instance_valid(game.hud) and is_instance_valid(game.hud.start_card) and game.hud.start_card.visible:
			break
		await _frames(1)
	await _press_play()
	await _frames(6)
	var cin_playing: bool = is_instance_valid(game.cinematic) and game.cinematic.playing
	print("P591 play title_card=%s cinematic_playing=%s active=%s mouse_mode=%d" % [
		str(game.hud.start_card.visible), str(cin_playing), str(explorer.active), int(Input.mouse_mode),
	])
	_check(cin_playing, "Play starts the opening cinematic on a fresh save")
	# Press Enter once, the way a player skips the cold open.
	await _tap(KEY_ENTER)
	# The old probe read the state 10 frames after Enter. Keep that snapshot as
	# evidence of the timing, not as the verdict.
	await _frames(10)
	print("P591 snapshot10 frames=10 active=%s mouse_mode=%d cinematic_playing=%s entered=%s" % [
		str(explorer.active), int(Input.mouse_mode),
		str(is_instance_valid(game.cinematic) and game.cinematic.playing), str(game.entered),
	])
	# Poll for the state the game really reaches: cinematic ended and the
	# explorer in control. Cap: CONTROL_CAP_FRAMES = 1800 physics frames
	# (30 s at 60 Hz).
	var frames := 0
	var started := Time.get_ticks_msec()
	while frames < CONTROL_CAP_FRAMES:
		await physics_frame
		frames += 1
		if not (is_instance_valid(game.cinematic) and game.cinematic.playing) and explorer.active:
			break
	var waited_ms := Time.get_ticks_msec() - started
	var at_control: bool = explorer.active and not (is_instance_valid(game.cinematic) and game.cinematic.playing)
	print("P591 control frames_after_enter=%d waited_ms=%d cap_frames=%d active=%s mouse_mode=%d cinematic_playing=%s entered=%s third_person=%s camera_is_explorer=%s" % [
		frames, waited_ms, CONTROL_CAP_FRAMES, str(explorer.active), int(Input.mouse_mode),
		str(is_instance_valid(game.cinematic) and game.cinematic.playing), str(game.entered),
		str(explorer.third_person), str(game.get_viewport().get_camera_3d() == explorer.camera),
	])
	_check(at_control, "The opening cinematic ends and the explorer becomes active within %d frames (%d frames, %d ms)" % [CONTROL_CAP_FRAMES, frames, waited_ms])
	_check(explorer.active, "Explorer becomes active after the opening cinematic")
	_check(Input.mouse_mode == Input.MOUSE_MODE_CAPTURED, "Mouse is captured for looking (mode %d)" % int(Input.mouse_mode))
	_check(game.get_viewport().get_camera_3d() == explorer.camera, "The shown camera is the explorer's camera")
	# A real mouse motion through the captured-pointer path (qa_look_input off).
	# The first move after a capture is the pointer jump, dropped by piece 520's
	# capture grace; the second move is an ordinary look and must turn the view.
	var child_yaw0: float = explorer.rotation.y
	var view_yaw0 := _view_yaw()
	_mouse_move(CAPTURE_JUMP_PX.x, CAPTURE_JUMP_PX.y)
	await _frames(4)
	_mouse_move(LOOK_PROBE_PX, 0.0)
	await _frames(8)
	var child_delta := absf(wrapf(explorer.rotation.y - child_yaw0, -PI, PI))
	var view_delta := absf(wrapf(_view_yaw() - view_yaw0, -PI, PI))
	print("P591 look px=%.0f child_yaw_delta=%.4f view_yaw_delta=%.4f mouse_mode=%d qa_look_input=%s grace=%s" % [
		LOOK_PROBE_PX, child_delta, view_delta, int(Input.mouse_mode),
		str(explorer.qa_look_input), str(explorer.get("look_capture_grace")),
	])
	_check(child_delta > 0.05 and view_delta > 0.05, "A real mouse motion turns the view at first control (child %.4f rad, view %.4f rad)" % [child_delta, view_delta])
	_complete()
