extends Node

## Packaged proof for the two new ways to move (162, built for the handheld in
## 164). It runs inside the exported game, not the editor.
##
##   StarlightHollow.exe --qa-move-toys --qa-out=<folder> --data-root=<folder>
##       --qa-no-focus-pause --resolution 1920x1080 --audio-driver Dummy
##
## It enters play in the Meadow, travels to Tallybrook Falls in the shipped pack,
## prints the live input map the binary binds, shows that the three leaf pads and
## the wind column exist there, measures one pad launch and one wind climb, and
## saves a still of the shelf pad and of the child riding the wind through the
## game's own viewport. It writes no progress: point --data-root at a throwaway
## folder. `world/` is used, not `tools/`, because the export preset excludes
## tools/* and tests/*.

var game: Node
var out_dir := ""
var stills: Array[String] = []
var checks := 0
var failures := 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for arg in OS.get_cmdline_args():
		if arg.begins_with("--qa-out="):
			out_dir = arg.get_slice("=", 1)
	await get_tree().create_timer(0.8).timeout
	_run()


func _check(ok: bool, what: String) -> void:
	checks += 1
	if ok:
		print("PASS %s" % what)
	else:
		failures += 1
		print("FAIL %s" % what)


func _frames(count: int) -> void:
	for i in count:
		await get_tree().process_frame


func _seconds(value: float) -> void:
	await get_tree().create_timer(value).timeout


## The live action map of the exported binary: keyboard and pad, read from the
## running process rather than from the source file.
func _print_input_map() -> void:
	for action in ["jump", "view", "zap", "tool", "pause", "start", "forward", "left"]:
		if not InputMap.has_action(action):
			print("INPUT action=%s missing" % action)
			_check(false, "the exported binary binds %s" % action)
			continue
		var keys: Array[String] = []
		var pad_buttons: Array[String] = []
		for event in InputMap.action_get_events(action):
			if event is InputEventKey:
				keys.append(OS.get_keycode_string((event as InputEventKey).physical_keycode))
			elif event is InputEventJoypadButton:
				pad_buttons.append(str((event as InputEventJoypadButton).button_index))
			elif event is InputEventJoypadMotion:
				var motion := event as InputEventJoypadMotion
				pad_buttons.append("axis%d:%+.0f" % [motion.axis, motion.axis_value])
			elif event is InputEventMouseButton:
				keys.append("mouse%d" % (event as InputEventMouseButton).button_index)
		print("INPUT action=%s keys=%s pad=%s" % [action, str(keys), str(pad_buttons)])
	if InputMap.has_action("jump"):
		var pad_jump := false
		for event in InputMap.action_get_events("jump"):
			if event is InputEventJoypadButton and (event as InputEventJoypadButton).button_index == JOY_BUTTON_A:
				pad_jump = true
		_check(pad_jump, "the exported binary binds jump to the pad's A button (the wind needs the hold)")
	if InputMap.has_action("view"):
		var pad_view := false
		for event in InputMap.action_get_events("view"):
			if event is InputEventJoypadButton:
				pad_view = true
		_check(pad_view, "the exported binary binds the view toggle to a pad button")


func _run() -> void:
	print("TOYS_EXPORT engine=%s version=%s renderer=%s adapter=%s window=%s data=%s" % [
		Engine.get_version_info().string,
		str(ProjectSettings.get_setting("application/config/version", "")),
		RenderingServer.get_current_rendering_method(),
		RenderingServer.get_video_adapter_name(),
		str(DisplayServer.window_get_size()),
		StoragePaths.root(),
	])
	_check(is_instance_valid(game), "the exported build boots its own game scene")
	if not is_instance_valid(game):
		print("TOYS_EXPORT ok=false checks=%d failures=%d" % [checks, failures])
		get_tree().quit(1)
		return
	_print_input_map()
	if is_instance_valid(game.cinematic) and game.cinematic.playing:
		game.cinematic.finish()
	await _seconds(0.8)
	if game.has_method("_begin_play"):
		game._begin_play()
	await _seconds(0.6)
	# A windowed boot finishes the cold open behind its veil, so wait for real
	# control before anything is measured or photographed: without this the pad
	# still is the veil and nothing fires.
	var deadline := Time.get_ticks_msec() + 60000
	while is_instance_valid(game.explorer) and not game.explorer.active and Time.get_ticks_msec() < deadline:
		await get_tree().process_frame
	var in_control: bool = is_instance_valid(game.explorer) and game.explorer.active
	_check(in_control, "the exported build hands the child control (active=%s)" % str(in_control))
	if is_instance_valid(game.explorer):
		game.explorer.set_active(true)
	await _frames(30)
	_check(is_instance_valid(game.island) and game.island.id == "meadow", "the exported build reaches the Meadow")
	# The Falls, timed: this is the world build of the island in the shipped pack.
	var started := Time.get_ticks_msec()
	game._travel("falls")
	var build_ms := Time.get_ticks_msec() - started
	await _seconds(1.0)
	var island = game.island
	_check(is_instance_valid(island) and island.id == "falls", "the exported build reaches Tallybrook Falls")
	if not is_instance_valid(island) or island.id != "falls":
		print("TOYS_EXPORT ok=false checks=%d failures=%d" % [checks, failures])
		get_tree().quit(2)
		return
	print("TOYS_EXPORT falls_build_ms=%d" % build_ms)
	var pads: Array = island.bounce_pads
	_check(pads.size() == 3, "the shipped Falls carries three leaf pads (%d)" % pads.size())
	var column: Node3D = island.wind
	_check(is_instance_valid(column), "the shipped Falls carries the wind column")
	if pads.is_empty() or not is_instance_valid(column):
		print("TOYS_EXPORT ok=false checks=%d failures=%d" % [checks, failures])
		get_tree().quit(3)
		return
	var ex = game.explorer
	var pad: Node3D = pads[0]
	var shelf = island.ledge
	var ground := float(pad.ground)
	# 1. The shelf pad where it stands, close enough to read: a fixed camera 3.8 m
	# east and 3.2 m south of it, looking at the leaf bed with the stone shelf
	# beside it. This is the framing the 162 still was judged on, but this run is
	# the exported EXE.
	var pad_cam := Camera3D.new()
	pad_cam.fov = 70.0
	pad_cam.far = 310.0
	game.add_child(pad_cam)
	pad_cam.global_position = Vector3(pad.position.x + 3.8, ground + 1.9, pad.position.z + 3.2)
	pad_cam.look_at(Vector3(pad.position.x - 0.8, ground + 0.5, pad.position.z + 0.3), Vector3.UP)
	pad_cam.make_current()
	await _frames(8)
	await _still("164-01-shelf-pad-exported")
	print("TOYS_PAD_VIEW pad=%s shelf=%s cam=%s" % [
		str(pad.position), str(shelf.position), str(pad_cam.global_position.round()),
	])
	pad_cam.queue_free()
	ex.camera.make_current()
	# 2. One pad launch, measured in the shipped build: stand on the pad and let
	# it fire by itself, the way a child's landing does.
	var launches_before: int = ex.pad_launches
	ex.global_position = Vector3(pad.position.x, ground + 0.12, pad.position.z)
	ex.velocity = Vector3.ZERO
	var before: float = ex.global_position.y
	var peak := before
	for i in 90:
		await get_tree().physics_frame
		peak = maxf(peak, ex.global_position.y)
	print("TOYS_PAD_EXPORT pad=%s ground=%.2f before=%.2f peak=%.2f rise=%.2f launches=%d" % [
		str(pad.position), ground, before, peak, peak - before, ex.pad_launches - launches_before,
	])
	_check(ex.pad_launches - launches_before == 1, "the shipped pad fires once on one landing")
	_check(peak - before > 3.0, "the shipped pad throws her far above a jump (%.2f m)" % (peak - before))
	# 3. The wind: glide into the column and climb, then a still from behind at
	# the chase camera's own offset.
	var base_y := float(column.base_y)
	ex.third_person = true
	if ex.has_method("_apply_view"):
		ex._apply_view()
	ex.velocity = Vector3(0, -1.35, 0)
	ex.global_position = Vector3(column.position.x, base_y + 1.4, column.position.z)
	ex.gliding = true
	ex.glide_time = 1.0
	ex.set_active(true)
	Input.action_press("jump")
	var ride_start: float = ex.global_position.y
	await _seconds(1.0)
	var after_one: float = ex.global_position.y
	var held_one: bool = ex.in_wind
	await _seconds(0.6)
	var ride_y: float = ex.global_position.y
	var held: bool = ex.in_wind
	print("TOYS_WIND_EXPORT column=%s base=%.2f cap=%.2f start=%.2f one_s=%.2f ride=%.2f climb=%.2f caught=%d lift=%.2f" % [
		str(column.position), base_y, float(column.cap_y), ride_start, after_one, ride_y,
		ride_y - ride_start, ex.wind_catches, float(column.LIFT_SPEED),
	])
	_check(held_one and held, "the shipped wind holds her inside the column")
	_check(ride_y - ride_start > 2.0, "the shipped wind lifts her (%.2f m in 1.6 s)" % (ride_y - ride_start))
	var cam := Camera3D.new()
	cam.fov = 70.0
	cam.far = 310.0
	game.add_child(cam)
	cam.global_position = ex.global_position + Vector3(0.85, 1.8, 4.0)
	cam.look_at(ex.global_position + Vector3(0, 1.2, 0), Vector3.UP)
	cam.make_current()
	await _frames(3)
	await _still("164-02-wind-ride-exported")
	cam.queue_free()
	ex.camera.make_current()
	# Above its cap the wind lets go by design, so the cap is what keeps her in
	# the world: sample the whole rest of the hold and never go above it.
	var peak_y: float = ride_y
	for i in 90:
		await get_tree().physics_frame
		peak_y = maxf(peak_y, ex.global_position.y)
	_check(peak_y <= float(column.cap_y) + 0.10, "the shipped wind stops at its cap (peak %.2f, cap %.2f)" % [peak_y, float(column.cap_y)])
	Input.action_release("jump")
	await _frames(4)
	_check(ex.wind_releases >= 1, "the shipped wind lets go cleanly (%d releases)" % ex.wind_releases)
	print("TOYS_EXPORT ok=%s checks=%d failures=%d stills=%s out=%s" % [
		str(failures == 0), checks, failures, str(stills), out_dir,
	])
	await _seconds(0.2)
	get_tree().quit(0 if failures == 0 else 4)


func _still(name: String) -> void:
	if DisplayServer.get_name() == "headless":
		print("TOYS_STILL skipped name=%s reason=headless" % name)
		return
	var dir := out_dir
	if dir.is_empty():
		dir = StoragePaths.log_dir()
	DirAccess.make_dir_recursive_absolute(dir)
	var png := dir.path_join(name + ".png")
	DirAccess.remove_absolute(png)
	for i in 3:
		await RenderingServer.frame_post_draw
	var image := game.get_viewport().get_texture().get_image()
	if image == null:
		_check(false, "the still %s was captured" % name)
		return
	if image.save_png(png) == OK:
		stills.append(png)
		print("TOYS_STILL name=%s size=%dx%d bytes=%d" % [name, image.get_width(), image.get_height(), FileAccess.get_file_as_bytes(png).size()])
	else:
		_check(false, "the still %s was captured" % name)
