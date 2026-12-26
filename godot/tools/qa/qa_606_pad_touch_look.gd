# Piece 606 guard: measure the look rate of a full gamepad stick, a touch drag
# and a mouse move at the comfort default, and keep the 594 mouse gain while
# holding pad and touch in the 2-3 rad/s comfort band.
#
#   Before 606, 594 raised the default Look sensitivity 1.0 -> 2.0. `_look()`
#   applies the slider to every look input, so the mouse doubled (as intended)
#   and the pad and touch doubled with it: full stick 2.1 -> 4.2 rad/s, touch
#   0.005 -> 0.010 rad/px.
#
#   This probe boots a new profile (no saved comfort settings), so the default
#   is the shipped one, and measures each input 3 times:
#     - mouse: injected window pixels through the real InputEventMouseMotion
#       chain (the 594 gain must stay at or above 0.25 deg/px);
#     - pad: the same per-physics-tick `_look(full_stick * delta * 2.1)` call
#       the game makes when a pad is connected (no pad is attached here, so
#       `Input.get_connected_joypads()` is empty and `_stick` returns full
#       stick (1, 0); the call site is the game's own);
#     - touch: real InputEventScreenTouch + InputEventScreenDrag events over a
#       known pixel distance through the game's touch look handler.
#   It prints rad/s, rad/px and the ratios, and checks:
#     - default sensitivity is still 2.0 and LOOK_STEP still 0.0027;
#     - full-stick pad rate is 2.0-3.0 rad/s (and a full turn takes 1.5-2.5 s
#       at the 2-3 rad/s band: 360 deg / rate);
#     - touch drag is back at the pre-594 0.005 rad/px, not 0.010;
#     - the comfort slider still scales pad look (sensitivity 3.0 is 1.5x the
#       default, 1.0 is 0.5x);
#     - mouse keeps the 594 gain (>= 0.25 deg/px).
#   qa.ps1 -Out build/qa/606 -Scenario tools/qa/qa_606_pad_touch_look.gd
extends "res://tools/qa/qa_base.gd"

const SAVE := "{\"arbor\":0,\"bundles\":{\"dust\":0,\"mote\":0,\"petal\":0},\"collected\":[\"meadow:9\",\"meadow:1\",\"meadow:4\"],\"difficulty\":\"auto\",\"discoveries\":[\"meadow-sunbeam-mossy\"],\"ended\":false,\"gates\":[],\"gifts\":{\"dust\":0,\"mote\":0,\"petal\":0},\"grotto\":false,\"hours\":{},\"lantern_ways\":[\"peaks\",\"cove\",\"grove\"],\"learning\":{\"letters\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"memory\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"numbers\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"patterns\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"time\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"words\":{\"attempts\":0,\"firstTry\":0,\"misses\":0}},\"legacy_bonus\":0,\"orbs\":[],\"pages\":{},\"placed\":[],\"profile\":\"dev\",\"quest_items\":[],\"quests\":[],\"return_lights\":[],\"revision\":40,\"shards\":[],\"solved\":[],\"stars\":[],\"story\":[\"opening-lantern-ask\",\"story-open-told\",\"mossy-home\",\"story-grove-arrive\",\"star-lantern-lit\",\"star-planted\"],\"story_pages\":[],\"upgrades\":[],\"version\":1,\"wishes\":0,\"zone\":\"meadow\"}"

const REPEATS := 3
const PAD_FRAMES := 30
const DRAG_FRAMES := 30
const DRAG_STEP_PX := 12.0
const MOUSE_FRAMES := 30
const MOUSE_STEP_PX := 12.0
const PAD_BASE_RATE := 2.1
const OLD_TOUCH_GAIN := 0.005

var saved_settings := ""
var had_settings := false


func _initialize() -> void:
	super._initialize()
	# New profile: start with no saved comfort settings at all, and put the
	# machine's dev settings back at the end of the run.
	var path := ProjectSettings.globalize_path(StoragePaths.settings_path("dev"))
	had_settings = FileAccess.file_exists(path)
	if had_settings:
		var old := FileAccess.open(path, FileAccess.READ)
		if old != null:
			saved_settings = old.get_as_text()
			old.close()
	DirAccess.remove_absolute(path)
	var dst := base + "-0.json"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(base).get_base_dir())
	var f := FileAccess.open(ProjectSettings.globalize_path(dst), FileAccess.WRITE)
	f.store_string(SAVE)
	f.close()


func _wait_veil() -> void:
	for i in 2400:
		if not is_instance_valid(game.hud) or game.hud.get_node_or_null("FirstViewWarmupVeil") == null:
			return
		await _frames(1)


# Same per-tick call the game makes for a connected pad at full right stick:
# `_look(_stick(joy[0], RIGHT_X, RIGHT_Y) * delta * 2.1)` in `_physics_process`.
# The turn is summed step by step (angle_difference) so a turn past a half turn
# cannot wrap and read short.
func _measure_pad() -> Dictionary:
	var yaw0: float = explorer.rotation.y
	var lead0: float = explorer.camera_lead_yaw
	# The game's own pad call-site scale (piece 606 added PAD_LOOK_SCALE; on a
	# pre-606 tree it is absent and the old doubling is what gets measured).
	var pad_scale := 1.0
	var consts: Dictionary = explorer.get_script().get_script_constant_map()
	if consts.has("PAD_LOOK_SCALE"):
		pad_scale = float(consts["PAD_LOOK_SCALE"])
	var sum_delta := 0.0
	var turned := 0.0
	var prev: float = yaw0
	var wall0 := Time.get_ticks_usec()
	for i in PAD_FRAMES:
		await physics_frame
		var dt: float = explorer.get_physics_process_delta_time()
		explorer._look(Vector2(1.0 * dt * PAD_BASE_RATE * pad_scale, 0.0))
		sum_delta += dt
		var now: float = explorer.rotation.y
		turned += absf(angle_difference(prev, now))
		prev = now
	var wall := (Time.get_ticks_usec() - wall0) / 1000000.0
	explorer.rotation.y = yaw0
	explorer.camera_lead_yaw = lead0
	await _frames(2)
	return {"turned": turned, "seconds": sum_delta, "wall": wall, "pad_scale": pad_scale}


func _measure_touch() -> Dictionary:
	var yaw0: float = explorer.rotation.y
	var lead0: float = explorer.camera_lead_yaw
	var grace0: bool = explorer.look_capture_grace
	explorer.look_capture_grace = false
	var canvas := Vector2(game.hud.size)
	var look_spot := Vector2(canvas.x * 0.42, canvas.y * 0.55)
	var at := _window_point(look_spot)
	explorer.touch_mode = false
	var down := InputEventScreenTouch.new()
	down.index = 4
	down.position = at
	down.pressed = true
	Input.parse_input_event(down)
	Input.flush_buffered_events()
	await _frames(2)
	yaw0 = explorer.rotation.y
	lead0 = explorer.camera_lead_yaw
	var injected_px := 0.0
	var turned := 0.0
	var prev: float = yaw0
	var wall0 := Time.get_ticks_usec()
	for i in DRAG_FRAMES:
		var step := Vector2(DRAG_STEP_PX, 0.0)
		var drag := InputEventScreenDrag.new()
		drag.index = 4
		drag.position = at + step * (i + 1)
		drag.relative = step
		Input.parse_input_event(drag)
		Input.flush_buffered_events()
		injected_px += step.length()
		await physics_frame
		var now: float = explorer.rotation.y
		turned += absf(angle_difference(prev, now))
		prev = now
	var wall := (Time.get_ticks_usec() - wall0) / 1000000.0
	var up := InputEventScreenTouch.new()
	up.index = 4
	up.position = at + Vector2(DRAG_STEP_PX, 0.0) * DRAG_FRAMES
	up.pressed = false
	Input.parse_input_event(up)
	Input.flush_buffered_events()
	await _frames(2)
	explorer.rotation.y = yaw0
	explorer.camera_lead_yaw = lead0
	explorer.look_capture_grace = grace0
	explorer.look_finger = -1
	explorer.move_finger = -1
	explorer.touch_mode = false
	await _frames(2)
	return {"turned": turned, "px": injected_px, "wall": wall}


func _measure_mouse() -> Dictionary:
	var yaw0: float = explorer.rotation.y
	var lead0: float = explorer.camera_lead_yaw
	var grace0: bool = explorer.look_capture_grace
	var armed0: bool = explorer.qa_look_input
	explorer.look_capture_grace = false
	explorer.qa_look_input = true
	var injected_px := 0.0
	var turned := 0.0
	var prev: float = yaw0
	var wall0 := Time.get_ticks_usec()
	for i in MOUSE_FRAMES:
		_mouse_move(MOUSE_STEP_PX, 0.0)
		injected_px += MOUSE_STEP_PX
		await physics_frame
		var now: float = explorer.rotation.y
		turned += absf(angle_difference(prev, now))
		prev = now
	var wall := (Time.get_ticks_usec() - wall0) / 1000000.0
	explorer.rotation.y = yaw0
	explorer.camera_lead_yaw = lead0
	explorer.look_capture_grace = grace0
	explorer.qa_look_input = armed0
	await _frames(2)
	return {"turned": turned, "px": injected_px, "wall": wall}


func _range_text(values: Array[float]) -> String:
	return "%.3f..%.3f" % [values.min(), values.max()]


func _scenario() -> void:
	await _skip_cinematic()
	await _wait_veil()
	await _seconds(0.5)
	_ensure_playing()
	await _frames(12)
	var sens: float = explorer.sensitivity
	print("P606 SETUP sensitivity=%.3f default=%.2f look_step=%.4f window_scale=%.4f surface=%s" % [
		sens, 2.0, Explorer.LOOK_STEP, look_window_scale(), DisplayServer.get_name(),
	])
	_check(is_equal_approx(sens, 2.0),
		"606 look: a new profile's Look sensitivity default is still 2.0 (got %.2f)" % sens)
	_check(is_equal_approx(Explorer.LOOK_STEP, 0.0027),
		"606 look: the shipped mouse step is still 0.0027 rad (%.4f)" % Explorer.LOOK_STEP)

	# Mouse: the 594 default gain through the real injected mouse chain, plus a
	# timed move at 12 window px per 60 Hz frame.
	var measured: bool = await _measure_look_gain()
	var gain_deg_px: float = rad_to_deg(look_gain)
	print("P606 MOUSE gain source=measured rad_per_px=%.6f deg_per_px=%.4f window_scale=%.4f sensitivity=%.2f" % [
		look_gain, gain_deg_px, look_window_scale(), explorer.sensitivity,
	])
	_check(measured and look_gain > 0.0, "606 look: the mouse gain was measured through the real mouse chain")
	_check(measured and gain_deg_px >= 0.25,
		"606 look: the mouse keeps the 594 gain, at least 0.25 deg/px (got %.4f)" % gain_deg_px)
	var mouse_rates: Array[float] = []
	var mouse_px_gains: Array[float] = []
	for r in REPEATS:
		var m: Dictionary = await _measure_mouse()
		var rate: float = float(m.turned) / maxf(float(m.wall), 0.0001)
		var px_gain: float = float(m.turned) / float(m.px)
		mouse_rates.append(rate)
		mouse_px_gains.append(px_gain)
		print("P606 MOUSE run=%d turned=%.4f rad px=%.0f wall_s=%.4f rate=%.3f rad/s rad_per_px=%.6f deg_per_px=%.4f" % [
			r + 1, m.turned, m.px, m.wall, rate, px_gain, rad_to_deg(px_gain),
		])
	var mouse_rate: float = mouse_rates[0]
	var mouse_px_gain: float = mouse_px_gains[0]

	# Pad: full right stick through the game's per-tick look call.
	var pad_rates: Array[float] = []
	for r in REPEATS:
		var p: Dictionary = await _measure_pad()
		var rate: float = float(p.turned) / maxf(float(p.seconds), 0.0001)
		pad_rates.append(rate)
		var wall_rate: float = float(p.turned) / maxf(float(p.wall), 0.0001)
		print("P606 PAD run=%d turned=%.4f rad physics_s=%.4f wall_s=%.4f rate=%.3f rad/s wall_rate=%.3f sec360=%.3f pad_scale=%.2f" % [
			r + 1, p.turned, p.seconds, p.wall, rate, wall_rate, TAU / rate, p.get("pad_scale", 1.0),
		])
	var pad_rate: float = pad_rates[0]

	# Touch: real screen drag events across a known pixel distance.
	var touch_rates: Array[float] = []
	var touch_px_gains: Array[float] = []
	for r in REPEATS:
		var t: Dictionary = await _measure_touch()
		var px_gain: float = float(t.turned) / float(t.px)
		var rate: float = float(t.turned) / maxf(float(t.wall), 0.0001)
		touch_px_gains.append(px_gain)
		touch_rates.append(rate)
		print("P606 TOUCH run=%d turned=%.4f rad px=%.0f wall_s=%.4f rad_per_px=%.6f rate=%.3f rad/s touch_mode=%s" % [
			r + 1, t.turned, t.px, t.wall, px_gain, rate, str(explorer.touch_mode),
		])
	var touch_px_gain: float = touch_px_gains[0]
	var touch_rate: float = touch_rates[0]

	var pad_ok: bool = float(pad_rates.min()) >= 2.0 and float(pad_rates.max()) <= 3.0
	print("P606 SUMMARY sensitivity=%.2f pad_rad_s=%s (360=%.3f..%.3f s) mouse_rad_s=%s mouse_deg_px=%.4f touch_rad_px=%s touch_rad_s=%s" % [
		sens, _range_text(pad_rates), TAU / pad_rates.max(), TAU / pad_rates.min(),
		_range_text(mouse_rates), gain_deg_px, _range_text(touch_px_gains), _range_text(touch_rates),
	])
	print("P606 RATIOS pad_per_mouse_rate=%.3f touch_per_mouse_px=%.3f pad_per_touch_rate=%.3f" % [
		pad_rate / maxf(mouse_rate, 0.0001),
		touch_px_gain / maxf(mouse_px_gain, 0.000001),
		pad_rate / maxf(touch_rate, 0.0001),
	])
	_check(pad_ok,
		"606 look: full-stick pad look is in the 2-3 rad/s comfort band (measured %.3f..%.3f rad/s; old-doubled 4.2)" % [
			pad_rates.min(), pad_rates.max(),
		])
	# The game's touch gain is 0.005 rad per canvas pixel; an injected window
	# pixel is divided by the window stretch scale (measured mouse gain shows
	# the same division), so the pre-594 default in this window is
	# 0.005 / window_scale rad per injected pixel.
	var touch_expect: float = OLD_TOUCH_GAIN / look_window_scale()
	print("P606 TOUCH expected_pre594_window_rad_px=%.6f (0.005 / window_scale %.4f)" % [
		touch_expect, look_window_scale(),
	])
	_check(touch_px_gains.max() <= touch_expect * 1.06 and touch_px_gains.min() >= touch_expect * 0.94,
		"606 look: touch drag is back near the pre-594 gain (%.6f rad per injected px in this window; measured %.6f..%.6f; old-doubled 0.009)" % [
			touch_expect, touch_px_gains.min(), touch_px_gains.max(),
		])
	# The comfort slider still scales pad look (and touch through the same _look).
	explorer.sensitivity = 3.0
	var high: Dictionary = await _measure_pad()
	var high_rate: float = float(high.turned) / maxf(float(high.seconds), 0.0001)
	explorer.sensitivity = 1.0
	var low: Dictionary = await _measure_pad()
	var low_rate: float = float(low.turned) / maxf(float(low.seconds), 0.0001)
	explorer.sensitivity = sens
	print("P606 SLIDER sens3_rate=%.3f sens1_rate=%.3f default_rate=%.3f ratio3=%.3f ratio1=%.3f" % [
		high_rate, low_rate, pad_rate, high_rate / maxf(pad_rate, 0.0001), low_rate / maxf(pad_rate, 0.0001),
	])
	_check(absf(high_rate / maxf(pad_rate, 0.0001) - 1.5) <= 0.02,
		"606 look: the comfort slider still scales pad look (3.0 gives 1.5x the default %.3f rad/s; got %.3f)" % [pad_rate, high_rate])
	_check(absf(low_rate / maxf(pad_rate, 0.0001) - 0.5) <= 0.02,
		"606 look: the comfort slider still scales pad look (1.0 gives 0.5x the default %.3f rad/s; got %.3f)" % [pad_rate, low_rate])
	await _frames(2)
	var path := ProjectSettings.globalize_path(StoragePaths.settings_path("dev"))
	if had_settings:
		var old := FileAccess.open(path, FileAccess.WRITE)
		if old != null:
			old.store_string(saved_settings)
			old.close()
	else:
		DirAccess.remove_absolute(path)
	_complete()
