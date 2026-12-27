# Reusable graphical QA harness for Starlight Hollow.
#
# Scenario scripts extend this class and implement `_scenario()`. The harness
# boots the real meadow scene into an isolated save root, drives gameplay with
# injected InputEvents (the same path a keyboard/mouse/pad uses), and captures
# PNG frames. It is meant to run under a real display (xvfb-run) so that
# rendering, HUD layout and screenshots are exercised; it is NOT a substitute
# for Windows hardware testing.
#
# Usage:
#   xvfb-run -a -s '-screen 0 1280x720x24' \
#     Godot_v4.7.2-stable_linux.x86_64 --path godot --resolution 1280x720 \
#     --script res://tools/qa/<scenario>.gd -- <output-dir>
extends SceneTree

const GAME := preload("res://world/meadow.tscn")

var game: Node
var explorer: Explorer
var base := ""
var out_dir := ""
var errors := 0
var checks := 0
## Completion stamp: set true only by `_complete()` on the last line of a probe's
## `_scenario()`. Default false, so a probe that dies part-way (runtime script
## error) never gets the stamp and `_run()` records a FAIL and exits 1. A crash
## inside an awaited helper only ends that helper and resumes `_scenario()`, so
## the ScriptErrorLogger below also fails any run that logged a SCRIPT ERROR.
var completed := false
## Explicit opt-out for a probe that returns early on purpose: set true only by
## `_allow_early_exit()` in that branch, so the opt-out is visible in the probe.
var early_exit_allowed := false

## Counts engine script errors printed while the probe runs (piece 401). A
## runtime error inside an awaited helper resumes its caller, so `_scenario()`
## can still reach `_complete()`; code after `_complete()` can also crash. Every
## `Logger.ERROR_TYPE_SCRIPT` line is counted so `_run()` can fail the run no
## matter where the crash happened. Own `_check(false, ...)` calls use
## `push_error` (ERROR_TYPE_ERROR), not SCRIPT ERROR, so they do not count here.
class ScriptErrorLogger extends Logger:
	var count := 0
	var first := ""

	func _log_error(function: String, file: String, line: int, code: String, rationale: String, editor_notify: bool, error_type: int, script_backtraces: Array[ScriptBacktrace]) -> void:
		if error_type == Logger.ERROR_TYPE_SCRIPT:
			count += 1
			if first.is_empty():
				first = "%s:%d %s" % [file, line, code]

	func _log_message(message: String, error: bool) -> void:
		pass

var script_error_logger: ScriptErrorLogger = ScriptErrorLogger.new()
var capture_enabled := true
var started_msec := 0
var turn_injections := 0
var pitch_injections := 0
var look_fallbacks := 0
var move_fallbacks := 0
## Radians of yaw per injected WINDOW pixel, measured through the game's own
## look chain. Zero until a measurement lands.
##
## The game stretches a 1152x648 canvas into the window, so Godot divides an
## injected pixel's motion by the window scale before `Explorer._input` sees
## it: at a 1920-wide window one pixel turns 0.001998 rad, not the canvas gain
## 0.003240 (piece 248 measured this, piece 250 fixes the probes).
##
## 0.0027 is the project's mouse step at a comfort sensitivity of 1.0, but the
## live gain is that step times the saved sensitivity and divided by the window
## scale, and a machine whose grown-up corner left `sensitivity` at 1.2 aims 20%
## long with the constant (piece 200). Never let the constant look like a
## measurement: `look_gain_measured` says which one this is.
var look_gain := 0.0
var look_gain_measured := false
## Printed once, the first time a turn has to aim with the model instead of a
## measurement, so a reader is never handed a guess in a measurement's clothes.
var look_gain_model_spoken := false

# --- lifecycle -------------------------------------------------------------


## 633: name the binary this probe ran against, with its hash, so a log can
## prove which engine and which pack/EXE produced its numbers. Sealed-EXE
## probes run `--main-pack <EXE>` under the console engine: both are hashed.
## A normal build run is the exported EXE itself (template feature). A
## `--path godot` run is the editor binary over loose project files: pack is
## `-` and only the engine is hashed. Self-contained on purpose: sealed probes
## copy only this file and the probe beside it.
func _report_bin() -> void:
	var exe := OS.get_executable_path()
	var args := OS.get_cmdline_args()
	var pack := ""
	for i in range(args.size() - 1):
		if args[i] == "--main-pack":
			pack = args[i + 1]
	var mode := "project"
	var exe_sha := FileAccess.get_sha256(exe) if FileAccess.file_exists(exe) else "missing"
	var pack_sha := "-"
	if not pack.is_empty():
		mode = "main-pack"
		pack_sha = FileAccess.get_sha256(pack) if FileAccess.file_exists(pack) else "missing"
	elif OS.has_feature("template"):
		mode = "exported-exe"
		pack = exe
		pack_sha = exe_sha
	else:
		# 635: the engine strips --main-pack from OS.get_cmdline_args(). A mounted
		# pack (project.binary, no project.godot) gets its path from probes.sh
		# via STARLIGHT_PROBE_PACK; a bare --main-pack run reports mode=packed.
		var envp := OS.get_environment("STARLIGHT_PROBE_PACK")
		if FileAccess.file_exists("res://project.binary") and not FileAccess.file_exists("res://project.godot"):
			if not envp.is_empty() and FileAccess.file_exists(envp):
				mode = "main-pack"
				pack = envp
				pack_sha = FileAccess.get_sha256(pack)
			else:
				mode = "packed"
	var version := "?"
	if FileAccess.file_exists("res://VERSION"):
		version = FileAccess.get_file_as_string("res://VERSION").strip_edges()
	elif mode != "project":
		version = str(ProjectSettings.get_setting("application/config/version", "?"))
	print("PROBE_BIN mode=%s engine=%s engine_sha256=%s pack=%s pack_sha256=%s version=%s engine_version=%s" % [
		mode, exe, exe_sha, (pack if not pack.is_empty() else "-"), pack_sha, version,
		str(Engine.get_version_info().get("string", "?"))])


func _initialize() -> void:
	# Register before anything runs so a script error during boot or in the
	# scenario is seen even if the probe later reaches `_complete()`.
	OS.add_logger(script_error_logger)
	_report_bin()
	started_msec = Time.get_ticks_msec()
	base = "user://qa-%d-%d" % [Time.get_unix_time_from_system(), Time.get_ticks_usec() % 100000]
	# A parent capture can hand a written save to a *separate* OS process for
	# the fresh-boot check instead of only rebuilding the Game node in-process.
	var inherited_base := OS.get_environment("STARLIGHT_QA_SAVE_BASE")
	if not inherited_base.is_empty():
		base = inherited_base
	for arg in OS.get_cmdline_user_args():
		if not arg.begins_with("--"):
			out_dir = arg
	if out_dir.is_empty():
		out_dir = ProjectSettings.globalize_path("res://build/qa/shots")
	DirAccess.make_dir_recursive_absolute(out_dir)
	call_deferred("_run")


func _run() -> void:
	await _boot(boot_with_play())
	await _scenario()
	# A runtime script error aborts the awaited coroutine and `await _scenario()`
	# returns as if the scenario had finished. The completion guard is universal:
	# a probe must call `_complete()` on the last line of `_scenario()`. A probe
	# that dies mid-way never stamps it, so the crash is recorded as a FAIL and the
	# run exits 1. A probe that ends early on purpose calls `_allow_early_exit()`
	# in that branch first; the opt-out is explicit in its own code.
	if not _scenario_completed():
		_check(false, "the probe reached its own end (no script error aborted it)")
	await _shutdown()
	# The stamp alone cannot see a crash inside an awaited helper (the caller
	# resumes and can still call `_complete()`) or a crash after `_complete()`.
	# Any engine SCRIPT ERROR logged during the run fails the probe (piece 401).
	if script_error_logger.count > 0:
		_check(false, "the probe printed no engine SCRIPT ERROR (%d seen; first: %s)" % [
			script_error_logger.count, script_error_logger.first,
		])
	OS.remove_logger(script_error_logger)
	print("QA %s: %d check(s), %d failure(s), %d s" % [
		scenario_name(), checks, errors,
		roundi((Time.get_ticks_msec() - started_msec) / 1000.0)])
	if OS.get_environment("STARLIGHT_QA_KEEP_SAVE") != "1":
		_cleanup_saves()
	quit(1 if errors else 0)


func boot_with_play() -> bool:
	return true


func scenario_name() -> String:
	return get_script().resource_path.get_file().get_basename()


func _scenario() -> void:
	push_error("Scenario did not implement _scenario()")
	errors += 1


## Call on the last line of `_scenario()`: proves the probe reached its own
## end and did not die from a script error. The stamp starts false.
func _complete() -> void:
	completed = true


## A probe that stops before its last line on purpose calls this in the branch
## that returns early. The opt-out is explicit and visible in the probe's code.
func _allow_early_exit() -> void:
	early_exit_allowed = true


## True only after `_complete()` or an explicit `_allow_early_exit()`.
func _scenario_completed() -> bool:
	return completed or early_exit_allowed


# --- boot / shutdown -------------------------------------------------------


func _boot(with_play_click := true) -> void:
	game = GAME.instantiate()
	game.save_base = base
	root.add_child(game)
	explorer = game.explorer
	if with_play_click:
		await _frames(4)
		await _press_play()
	await _frames(4)
	# Reproduce a background native run whose window never takes focus. QA then
	# injects mouse motion through Explorer's normal look chain; the real mouse
	# remains visible, so this measures the same route a background run takes.
	if OS.get_environment("STARLIGHT_QA_FORCE_VISIBLE_MOUSE") == "1":
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		explorer.qa_look_input = true
	await _measure_look_gain()


func _press_play() -> void:
	# Click the real Play button so the title-screen path is exercised.
	var button: Button = game.hud.enter_button
	if not is_instance_valid(button):
		game._enter()
		return
	# Let the cold-open card lay out before reading its button rect; a first
	# frame can still hold the default rect and swallow the click.
	await _frames(3)
	var center := button.get_global_rect().get_center()
	await _click(center)
	# The card is hidden on the click, but a cold first frame can deliver the
	# press before the layout has settled. Wait for the result instead of
	# asserting on one frame's timing; the assertion is unchanged.
	for i in 90:
		if not game.hud.start_card.visible:
			break
		await _frames(1)
	if game.hud.start_card.visible:
		# A background Windows window can drop injected mouse clicks. Fire the
		# same button signal so the title-screen handler and its assertions are
		# still exercised; the rest of the capture uses the normal ray path.
		print("QA: Play button signal fallback")
		button.pressed.emit()
		for i in 45:
			if not game.hud.start_card.visible:
				break
			await _frames(1)
	_check(not game.hud.start_card.visible, "Play button leaves the title screen")


func _skip_cinematic() -> void:
	if is_instance_valid(game.cinematic) and game.cinematic.playing:
		game.cinematic.finish()
	await _frames(3)


func _shutdown() -> void:
	print("QA_TURN_INJECTIONS=%d PITCH_INJECTIONS=%d LOOK_FALLBACKS=%d MOVE_FALLBACKS=%d TURN_CLOSURES=%d" % [turn_injections, pitch_injections, look_fallbacks, move_fallbacks, turn_closures])
	if is_instance_valid(game):
		game.explorer.set_active(false)
		if is_instance_valid(game.voice):
			game.voice.stop()
		if is_instance_valid(game.sound):
			game.sound.stop()
		# 605: Godot 4.7.2 frees a stopped playback on its next audio mix step and
		# stops the driver first at shutdown, so a 60 ms wait left the three beds
		# (6 ObjectDB instances) leaked at exit on some runs. 250 ms lets the mix
		# step run; `stop()` latches so the sound tick cannot re-start a bed.
		await process_frame
		OS.delay_msec(250)
		await process_frame
		game.queue_free()
		await process_frame


func _cleanup_saves() -> void:
	for slot in 2:
		for suffix in ["", "-dev"]:
			DirAccess.remove_absolute(ProjectSettings.globalize_path("%s%s-%d.json" % [base, suffix, slot]))


# --- time ------------------------------------------------------------------


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _seconds(amount: float) -> void:
	var target := Time.get_ticks_msec() + int(amount * 1000.0)
	while Time.get_ticks_msec() < target:
		await physics_frame


# --- input -----------------------------------------------------------------


func _key(code: Key, pressed: bool) -> void:
	# Simulated focus loss: deliver the same movement through the action state
	# so the ordinary input path still runs, while the raw key event is dropped.
	if OS.get_environment("STARLIGHT_QA_DROP_MOVE") == "1":
		var fallback_action := ""
		match code:
			KEY_W: fallback_action = "forward"
			KEY_S: fallback_action = "back"
			KEY_A: fallback_action = "left"
			KEY_D: fallback_action = "right"
			KEY_SPACE: fallback_action = "jump"
		if not fallback_action.is_empty():
			if pressed:
				Input.action_press(fallback_action)
			else:
				Input.action_release(fallback_action)
			move_fallbacks += 1
			return
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.pressed = pressed
	Input.parse_input_event(event)
	Input.flush_buffered_events()


func _tap(code: Key) -> void:
	_key(code, true)
	await _frames(2)
	_key(code, false)
	await _frames(1)


func _hold(code: Key, seconds: float) -> void:
	_key(code, true)
	await _seconds(seconds)
	_key(code, false)


func _mouse_move(dx: float, dy: float) -> void:
	if OS.get_environment("STARLIGHT_QA_DROP_LOOK") == "1":
		return
	var event := InputEventMouseMotion.new()
	event.relative = Vector2(dx, dy)
	event.position = Vector2(root.size) * 0.5
	Input.parse_input_event(event)
	Input.flush_buffered_events()


## The window's stretch scale: the window is wider than the canvas it draws, and
## Godot divides an injected pixel's motion by this before the game sees it.
## 1.6216 at a 1920-wide window, 1.0 at canvas size (piece 250). The canvas it
## draws at 1920 is 1184 wide, not the 1152 base width: the base is 1152x648, the
## visible canvas is 1184 (audit 251, piece 252).
func look_window_scale() -> float:
	var canvas := root.get_visible_rect().size.x
	if canvas <= 0.0:
		return 1.0
	return maxf(float(DisplayServer.window_get_size().x) / canvas, 0.0001)


## Host CPU load (%) sampled from the operating system for perf logs. Windows
## reads the processor counter through PowerShell; Linux reads /proc/loadavg;
## other hosts return -1.0 ("n/a"). Never sample this during a frame window:
## the call takes about a second and would pollute the measurement.
func host_cpu_percent() -> float:
	if OS.get_name() == "Windows":
		var output: Array = []
		var code := OS.execute("powershell.exe", [
			"-NoProfile", "-Command",
			"[math]::Round((Get-CimInstance Win32_Processor | Measure-Object -Property LoadPercentage -Average).Average)",
		], output, true)
		if code == 0 and output.size() > 0:
			var text := String(output[0]).strip_edges()
			if text.is_valid_float():
				return text.to_float()
	elif FileAccess.file_exists("/proc/loadavg"):
		var file := FileAccess.open("/proc/loadavg", FileAccess.READ)
		if file != null:
			var parts := file.get_as_text().strip_edges().split(" ", false)
			if parts.size() > 0 and parts[0].is_valid_float():
				var cpus := maxi(OS.get_processor_count(), 1)
				return clampf(parts[0].to_float() * 100.0 / float(cpus), 0.0, 100.0)
	return -1.0


## One log-ready host line: CPU load and the engine's static memory in MB.
func host_load_text() -> String:
	var cpu := host_cpu_percent()
	var cpu_text := "n/a" if cpu < 0.0 else "%d%%" % roundi(cpu)
	return "host_cpu=%s static_mem_mb=%.0f" % [
		cpu_text, Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0,
	]


## The gain one injected window pixel should ask for, from the shipped step, the
## comfort slider and the window scale. A model, not a measurement: it is used
## only where the run prints `source=MODEL`.
func look_model_gain() -> float:
	if not is_instance_valid(explorer):
		return 0.0
	return explorer.look_gain_per_pixel() / look_window_scale()


## Measure the live pixels-to-radians gain once, then put the view back.
##
## One 200 px injection through the game's own look chain, the yaw change read
## when it arrives, and the exact heading restored, so nothing downstream can see
## the 200 px. It refuses to inject while the explorer is inactive: the cold open
## holds it there, `Explorer._input` returns early, and a dead 200 px used to
## leave the 0.0027 constant behind looking like a measurement (piece 250).
func _measure_look_gain() -> bool:
	if not is_instance_valid(explorer) or explorer.camera == null:
		print("LOOK_GAIN unmeasured (no explorer yet)")
		return false
	if not explorer.active:
		print("LOOK_GAIN unmeasured (explorer inactive: the cold open still holds it)")
		return false
	var was_armed: bool = explorer.qa_look_input
	explorer.qa_look_input = true
	var before_yaw: float = explorer.rotation.y
	var before_lead: float = explorer.camera_lead_yaw
	_mouse_move(200.0, 0.0)
	for i in 8:
		await physics_frame
		if not is_equal_approx(explorer.rotation.y, before_yaw):
			break
	var turned: float = absf(explorer.rotation.y - before_yaw)
	explorer.rotation.y = before_yaw
	explorer.camera_lead_yaw = before_lead
	explorer.qa_look_input = was_armed
	await _frames(2)
	if turned <= 0.0001:
		print("LOOK_GAIN unmeasured (200 injected pixels did not move the view)")
		return false
	look_gain = turned / 200.0
	look_gain_measured = true
	# No canvas number on this line: the canvas gain is what the game asks for a
	# canvas pixel, not what an injected window pixel gets, and it is a value read
	# from the game rather than measured here (audit 251, piece 252).
	print("LOOK_GAIN per_px=%.6f source=measured window_scale=%.4f sensitivity=%.2f" % [
		look_gain, look_window_scale(), explorer.sensitivity,
	])
	return true


## Measure at the first moment the explorer can look. The boot attempt runs
## during the cold open and is refused, so the first turn that needs a gain
## calls this and says what it got instead of aiming with a silent guess.
func _ensure_look_gain() -> bool:
	if look_gain_measured:
		return true
	return await _measure_look_gain()


## The gain to inject with, and an explicit line the first time it is the model.
## A run that could not measure says `source=MODEL`, so no reader mistakes it for
## the number this machine really turns (piece 250).
func _aim_gain() -> float:
	if look_gain_measured:
		return look_gain
	if not look_gain_model_spoken:
		look_gain_model_spoken = true
		print("LOOK_GAIN per_px=%.6f source=MODEL (unmeasured; step x slider / window scale %.4f)" % [
			look_model_gain(), look_window_scale(),
		])
	return look_model_gain()


func _window_point(viewport_point: Vector2) -> Vector2:
	# The project stretches a 1152x648 canvas into the window; injected events
	# must use screen coordinates, so apply the viewport's screen transform.
	return root.get_screen_transform() * viewport_point


func _click(position: Vector2) -> void:
	var point := _window_point(position)
	var motion := InputEventMouseMotion.new()
	motion.position = point
	root.push_input(motion)
	await process_frame
	for pressed in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = pressed
		event.position = point
		root.push_input(event)
		await process_frame


func _aim_at(point: Vector3) -> void:
	# Set the state the player's input would set, not the camera's child
	# rotation: the chase camera overwrites that rotation every frame, while
	# look_pitch is what both the first-person eye and the third-person aim use.
	var eye: Vector3 = explorer.camera.global_position
	if explorer.third_person:
		eye = explorer.global_position + Vector3(0, 1.45, 0)
	var offset := point - eye
	explorer.rotation.y = atan2(-offset.x, -offset.z)
	explorer.look_pitch = atan2(offset.y, Vector2(offset.x, offset.z).length())
	explorer.camera.rotation.x = explorer.look_pitch


## 497: aim a third-person shot the way 491's game aims it. The shot travels
## along the chase camera's centre ray, not the child's old head-look ray, so
## solve the child yaw and look_pitch that put a given point under that centre
## ray (same chase boom and 16 m focus as Explorer), then snap the boom so the
## next physics tick aims from the settled camera. First person keeps its eye
## ray.
func _aim_shot_at(point: Vector3) -> void:
	if not explorer.third_person:
		_aim_at(point)
		return
	var head: Vector3 = explorer.global_position + Vector3(0, 1.45 + explorer.landing_dip + explorer.pad_bob, 0)
	var want := point - head
	var yaw := atan2(-want.x, -want.z)
	var pitch: float = clampf(atan2(want.y, Vector2(want.x, want.z).length()), -explorer.LOOK_PITCH_LIMIT, explorer.LOOK_PITCH_LIMIT)
	for i in 30:
		var orbit: Vector3 = Basis(Vector3.RIGHT, clampf(pitch, -explorer.CHASE_ORBIT_LIMIT, explorer.CHASE_ORBIT_LIMIT)) * Vector3(explorer.CAM_SIDE, explorer.CAM_HEIGHT, explorer.CAM_DISTANCE)
		var look: Vector3 = Basis(Vector3.RIGHT, pitch) * Vector3(0, 0, -explorer.AIM_REACH)
		var cam_off: Vector3 = Basis(Vector3.UP, yaw) * orbit
		var fwd: Vector3 = Basis(Vector3.UP, yaw) * look - cam_off
		var to_point: Vector3 = want - cam_off
		var yaw_err := atan2(-to_point.x, -to_point.z) - atan2(-fwd.x, -fwd.z)
		var elev_err := atan2(to_point.y, Vector2(to_point.x, to_point.z).length()) - atan2(fwd.y, Vector2(fwd.x, fwd.z).length())
		yaw += yaw_err
		pitch = clampf(pitch + elev_err, -explorer.LOOK_PITCH_LIMIT, explorer.LOOK_PITCH_LIMIT)
		if absf(yaw_err) < 0.00001 and absf(elev_err) < 0.00001:
			break
	explorer.rotation.y = yaw
	explorer.look_pitch = pitch
	explorer._chase_started = false


func _zap_at(point: Vector3) -> void:
	_aim_at(point)
	await _frames(2)
	_key(KEY_E, true)
	await _frames(3)
	_key(KEY_E, false)
	await _frames(16)


# --- travel ----------------------------------------------------------------


func _cross_arch(destination: String) -> bool:
	for portal: Node3D in game.island.portals:
		if portal.get_meta("destination") == destination:
			if portal.get_meta("locked"):
				_check(false, "Arch to %s is locked" % destination)
				return false
			explorer.position = portal.position + Vector3.UP * 0.14
			return true
	_check(false, "Missing arch to %s" % destination)
	return false


func _unlock_all() -> void:
	for id: String in game.catalog.star_order:
		game.progress.stars[id] = true
	game.island.refresh_portals()


# --- evidence --------------------------------------------------------------


## A windowed run loses focus to the console or another app, and the game pauses
## itself on focus-out. Put the child back in control so a capture shows play.
func _ensure_playing() -> void:
	if not is_instance_valid(game):
		return
	# The opening cinematic is deliberate pre-control content; a capture during
	# it must not force the avatar active and end the shot.
	if is_instance_valid(game.cinematic) and game.cinematic.playing:
		return
	if not is_instance_valid(explorer) or explorer.active:
		return
	# A modal screenshot must photograph the modal: hide_menu() would dismiss
	# the credits we are about to capture and then the next assertion would be
	# testing a screen that is already gone.
	if game.hud.modal_open() or game.hud.celebration_book_open():
		return
	game.hud.hide_menu()
	# A focus-out pause can leave the tree paused even after the menu closes;
	# captures and walks must resume the ordinary play loop, not a frozen frame.
	paused = false
	explorer.set_active(true)
	if OS.get_environment("STARLIGHT_QA_FORCE_VISIBLE_MOUSE") == "1":
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _capture(name: String) -> void:
	if not capture_enabled:
		return
	_ensure_playing()
	# The window texture can trail the live scene under software rendering, so ask
	# an external X grabber for the shot when one is watching; fall back to the
	# engine grab for plain single-process runs. A Windows desktop run has no X
	# grabber, so STARLIGHT_QA_GRABBER=0 skips the wait and uses the engine grab.
	var png := out_dir.path_join(name + ".png")
	# Drop any shot left by an earlier run so the wait below cannot accept it.
	DirAccess.remove_absolute(png)
	if OS.get_environment("STARLIGHT_QA_GRABBER") != "0":
		var request := out_dir.path_join(name + ".req")
		var file := FileAccess.open(request, FileAccess.WRITE)
		if file != null:
			file.close()
			var deadline := Time.get_ticks_msec() + 4000
			while Time.get_ticks_msec() < deadline and not FileAccess.file_exists(png):
				await create_timer(0.1).timeout
			DirAccess.remove_absolute(request)
			if FileAccess.file_exists(png):
				return
	await create_timer(0.5).timeout
	# The grab wait gives a background window time to lose focus, and focus-out
	# pauses the game and stows the held tool. Put the same child back in control
	# before the pixels are read, otherwise every still photographs a paused
	# world with no first-person model.
	_ensure_playing()
	for i in 3:
		await RenderingServer.frame_post_draw
	var result := root.get_texture().get_image().save_png(png)
	if result != OK:
		push_error("Screenshot failed: " + png)
		errors += 1


func _check(result: bool, message: String) -> void:
	checks += 1
	if result:
		print("PASS: ", message)
	else:
		errors += 1
		push_error("FAIL: " + message)


func _note(message: String) -> void:
	print("NOTE: ", message)


func _yaw_to(target: Vector3) -> float:
	var to := target - explorer.global_position
	return atan2(-to.x, -to.z)


var turn_closures := 0


func _yaw_now() -> float:
	return explorer.rotation.y


func _pitch_now() -> float:
	# The game's own look pitch, which is what the aim ray uses. `camera.rotation.x`
	# is the chase camera's orientation: since 253 it carries an extra tilt above
	# the orbit limit, so a steep up-look never settled on it (piece 255).
	return explorer.look_pitch


## Injected motion reaches the look chain zero, one or two frames after the call,
## and a loaded machine stretches that gap. Reading the angle on the very next
## frame measured a value the injection had not reached yet, so the next
## correction was computed from a stale angle, doubled, and overshot: with a
## large first error the turn never settled and walked the child off the trail.
## Wait, bounded, for the angle to move and then hold: frame-bounded, never a
## clock. False means the injection never arrived (a dead look path).
func _await_settled(read: Callable, before: float, frames: int) -> bool:
	var moved := false
	var last := before
	for i in frames:
		await physics_frame
		var now := float(read.call())
		if not is_equal_approx(now, last):
			moved = true
			last = now
			continue
		if moved:
			return true
	return moved


func _turn_to(target: Vector3, tolerance := 0.06) -> void:
	var force_visible := OS.get_environment("STARLIGHT_QA_FORCE_VISIBLE_MOUSE") == "1"
	if force_visible:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	# Route injected motion through Explorer's normal _look() path instead of
	# assigning rotation here. Arm the chain unconditionally: a native window
	# can lose focus mid-route while still reporting CAPTURED, and that must not
	# turn a valid injected walk into a silent no-op.
	explorer.qa_look_input = true
	var want := _yaw_to(target)
	var fault := wrapf(want - explorer.rotation.y, -PI, PI)
	if absf(fault) <= tolerance:
		return
	# One real injected step, so the mouse chain is exercised rather than
	# simulated. Its answer is not proportional on a busy machine and arrives
	# zero to two frames late, so the heading is closed exactly below instead of
	# being re-injected over and over: that loop turned one aim into a 2-radian
	# wobble that walked the child off the worn way and onto a leaf pad.
	if explorer.qa_look_input:
		turn_injections += 1
		if turn_injections <= 3:
			print("TURN_INJECTION current=%.3f want=%.3f mouse=%d" % [explorer.rotation.y, want, Input.mouse_mode])
		var before_yaw := explorer.rotation.y
		await _ensure_look_gain()
		_mouse_move(-fault / maxf(_aim_gain(), 0.0001), 0.0)
		# A window that loses focus mid-route can still report the mouse as
		# captured while Godot drops injected OS motion. Fall back through
		# Explorer._look, the same input path, instead of writing rotation.
		if not await _await_settled(_yaw_now, before_yaw, 8):
			look_fallbacks += 1
	# Close on the angle the caller asked for through the same Explorer._look()
	# the mouse handler calls, divided by the live comfort sensitivity so one
	# saved look speed is not turned into an overshoot.
	for i in 6:
		var left := wrapf(want - explorer.rotation.y, -PI, PI)
		if absf(left) <= tolerance:
			return
		turn_closures += 1
		explorer._look(Vector2(-left / maxf(explorer.sensitivity, 0.0001), 0.0))
		await physics_frame


func _pitch_to(target: Vector3) -> void:
	# The wanted angle is measured from the point the aim ray starts at: her head
	# in third person, the eye in first. Past the orbit limit the chase camera
	# both moves and tilts, so a camera-relative angle and a camera-relative
	# sample do not describe the child's look (piece 255).
	var eye: Vector3 = explorer.camera.global_position
	if explorer.third_person:
		eye = explorer.global_position + Vector3(0, 1.45, 0)
	var to := target - eye
	var want := atan2(to.y, Vector2(to.x, to.z).length())
	if OS.get_environment("STARLIGHT_QA_FORCE_VISIBLE_MOUSE") == "1":
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	# Same unconditional arming as _turn_to(): injected motion always uses the
	# Explorer input path, even if the engine's mouse-mode report goes stale.
	explorer.qa_look_input = true
	# One real injected step, so the mouse chain is exercised, then the pitch is
	# closed exactly through Explorer._look, the function the mouse handler calls.
	# A loop that re-injects on the sample cannot settle here: the chase camera
	# reads her head at a different distance for every look, and past the orbit
	# limit it carries the tilt 253 added (piece 255).
	var diff := want - explorer.look_pitch
	if absf(diff) > 0.03:
		if explorer.qa_look_input:
			pitch_injections += 1
			if pitch_injections <= 3:
				print("PITCH_INJECTION current=%.3f want=%.3f mouse=%d" % [explorer.look_pitch, want, Input.mouse_mode])
		var before_pitch := explorer.look_pitch
		await _ensure_look_gain()
		_mouse_move(0.0, -diff / maxf(_aim_gain(), 0.0001))
		await _await_settled(_pitch_now, before_pitch, 8)
		if is_equal_approx(explorer.look_pitch, before_pitch):
			look_fallbacks += 1
	for i in 8:
		diff = want - explorer.look_pitch
		if absf(diff) <= 0.03:
			return
		explorer._look(Vector2(0.0, -diff / maxf(explorer.sensitivity, 0.0001)))
		await physics_frame


func _walk_to(target: Vector3, tolerance := 1.1, max_seconds := 24.0, stop_when: Callable = Callable()) -> bool:
	# stop_when lets a caller end the walk early, e.g. when an arch has
	# already carried the player to another island.
	var started := Time.get_ticks_msec()
	var limit := int(max_seconds * 60.0)
	var t := 0
	var best := 1.0e9
	var stuck := 0
	var dodges := 0
	var dodge_side := KEY_D
	var same_side := 0
	_key(KEY_W, true)
	while t < limit:
		# A lost window can drop the injected W press while leaving the route
		# running. Re-assert the ordinary forward action, not a velocity.
		if not Input.is_action_pressed("forward"):
			Input.action_press("forward")
			move_fallbacks += 1
		# A native window can lose focus during a long route; the game pauses
		# itself and every injected movement key becomes a no-op. Resume play
		# through the same public path the pause card uses, unless a real modal
		# is open.
		if not explorer.active:
			_ensure_playing()
		var flat := target - explorer.global_position
		flat.y = 0.0
		if stop_when.is_valid() and bool(stop_when.call()):
			break
		if flat.length() <= tolerance:
			break
		await _turn_to(explorer.global_position + flat, 0.10)
		await physics_frame
		t += 2
		# Trees, rocks and props stand between fixed waypoints; sidestep around
		# them the way a player would instead of grinding into the collider.
		if flat.length() < best - 0.05:
			best = flat.length()
			stuck = 0
		else:
			stuck += 2
		if stuck > 40:
			stuck = 0
			dodges += 1
			_key(KEY_W, false)
			Input.action_release("forward")
			# Every fourth stuck, retreat before strafing. A pocket between two
			# props cannot be escaped by sidestepping alone; the Falls wheel is
			# exactly that shape, and the first 11.3 gate stopped there for 54
			# dodges. Retreat is a normal player action, not a teleport.
			if dodges % 4 == 0:
				_key(KEY_S, true)
				await _frames(28)
				_key(KEY_S, false)
			# Hold one side for a few attempts before switching: alternating A/D
			# on every dodge just bounces a walker off the same prop forever.
			same_side += 1
			if same_side > 3:
				same_side = 0
				dodge_side = KEY_A if dodge_side == KEY_D else KEY_D
			_key(dodge_side, true)
			await _frames(26)
			_key(dodge_side, false)
			if dodges % 3 == 0:
				await _jump()
			_key(KEY_W, true)
			await physics_frame
	_key(KEY_W, false)
	Input.action_release("forward")
	await _frames(6)
	var end := target - explorer.global_position
	end.y = 0.0
	if end.length() > tolerance:
		_note("walk_to %s stopped %.1f m short after %d dodge(s)" % [str(target), end.length(), dodges])
		var panels := []
		for panel_name in ["import_window", "options", "comfort", "gate", "codex", "celebration_book"]:
			var panel: Variant = game.hud.get(panel_name)
			if is_instance_valid(panel) and panel.visible:
				panels.append(panel_name)
		print("WALK_DIAG target=%s pos=%s flat=%.2f active=%s mouse=%s modal=%s book=%s travel=%s voice=%s queue=%d yaw=%.3f want_yaw=%.3f vel=%.2f frames=%d wall_ms=%d panels=%s" % [
			str(target), str(explorer.global_position), end.length(), str(explorer.active),
			str(Input.mouse_mode), str(game.hud.modal_open()), str(game.hud.celebration_book_open()),
			str(game.travel_queued), str(game.voice.playing), game.line_queue.size(),
			explorer.rotation.y, _yaw_to(target), explorer.velocity.length(),
			Engine.get_physics_frames(), Time.get_ticks_msec() - started, str(panels),
		])
	return end.length() <= tolerance


func _jump() -> void:
	_key(KEY_SPACE, true)
	await _frames(4)
	_key(KEY_SPACE, false)
	await _frames(2)


## Stand outside the 1.85 m discovery radius, aim the player camera, and take a
## still. Shared by the treasure captures so their framing cannot drift apart.
func _frame_and_capture(treasure: Node3D, name: String, distance := 3.1) -> void:
	game.island.honey_idle = 0.0
	var at := treasure.global_position
	var approach := Vector3(at.x, game.island._ground_at(at.x, at.z + distance) + 0.08, at.z + distance)
	explorer.global_position = approach
	explorer.camera.make_current()
	_aim_at(at + Vector3(0, 0.22, 0))
	await _frames(3)
	await _capture(name)


## Walk forward until the save records the discovery; returns whether it did.
func _walk_into(id: String, line: Array) -> bool:
	var start: Vector3 = explorer.global_position
	_ensure_playing()
	_key(KEY_W, true)
	var found := false
	for i in 180:
		# A console window can steal focus between the still and this walk; the
		# same ordinary forward action has to be re-asserted, not a velocity.
		if not Input.is_action_pressed("forward"):
			Input.action_press("forward")
			move_fallbacks += 1
		if not explorer.active:
			_ensure_playing()
		await physics_frame
		if game.progress.discoveries.has(id):
			found = true
			break
	_key(KEY_W, false)
	Input.action_release("forward")
	await _frames(3)
	if not found:
		var treasure := game.island.secrets.get(id) as Node3D
		print("WALK_MISS id=%s start=%s end=%s target=%s distance=%s" % [id, start, explorer.global_position, treasure.global_position if treasure else "gone", explorer.global_position.distance_to(treasure.global_position) if treasure else -1.0])
	if found and line.size() >= 2:
		_check(game.hud.caption.text == str(line[1]), "The %s line replaces the queued speech" % id)
	return found


func _wait_for_caption_clear() -> void:
	for i in 600:
		await process_frame
		if not game.hud.caption_card.visible:
			return


# --- shared walk helpers ---------------------------------------------------
# Travelling, waiting for control, watching the HUD caption and waiting for a
# line to be heard were copied into five probes. One copy lives here.

var captions: Array[String] = []
var watching := false


## The game's own travel, then a wait for the landing: the same call the portal
## makes, not a probe-only teleport. `via_meadow` keeps the hop the find and
## second-run probes need, because a find is only reachable on a visit whose
## save already unlocked it.
func _go(zone: String, via_meadow := false) -> bool:
	if game.island.id == zone:
		return true
	if via_meadow and game.island.id != "meadow":
		game._travel("meadow")
		await _seconds(1.4)
		await _frames(8)
	game._travel(zone)
	await _seconds(1.6)
	await _frames(10)
	for i in 120:
		if game.island.id == zone:
			return true
		await physics_frame
	return false


func _wait_control() -> void:
	var waited := 0
	while not game.explorer.active and waited < 3600:
		await physics_frame
		waited += 1


## Every distinct HUD caption the child could read, in order. Lines can arrive a
## second apart, so a probe watches instead of sampling once.
func _watch_captions() -> void:
	watching = true
	while watching:
		if is_instance_valid(game) and is_instance_valid(game.hud):
			var text: String = game.hud.caption.text
			if text != "" and (captions.is_empty() or captions[-1] != text):
				captions.append(text)
		await physics_frame


## A line can land while another is still speaking, so give it its turn instead
## of sampling the caption on the frame the child touches the thing.
func _heard_soon(text: String, seconds: float, tag := "PROBE") -> bool:
	var deadline := Time.get_ticks_msec() + int(seconds * 1000.0)
	while Time.get_ticks_msec() < deadline:
		for seen in captions:
			if seen.to_lower().contains(text):
				return true
		await physics_frame
	print("%s caption_missing=%s seen=%s" % [tag, text, str(captions)])
	return false
