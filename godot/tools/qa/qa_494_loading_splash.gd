extends SceneTree

## Piece 494 guard: the loading splash is present at launch, shows the real title
## and a loading hint, advances while the game loads, and is gone when the game
## is ready, fading out into the first game frame.
##
## Runs windowed (the warm-up sweep only runs for a real display). Section A
## checks the splash's own layout at 16:9, 16:10, 4:3 and a small window with the
## real fonts. Section B boots the real game through the real Play button, reads
## the splash on the handover veil, measures its draw cost, and records three
## stills into <out>/qa_494_loading_splash.png, qa_494_splash_mid.png and
## qa_494_game_first.png:
##   launch  - the splash on its first painted frames (foreground fading in)
##   mid     - one moment later in the load (foreground full, pips lighting)
##   first   - the first clear game frame after the splash faded out
##
## Usage: Godot --audio-driver Dummy --resolution 1280x720 --path godot
##        --script res://tools/qa/qa_494_loading_splash.gd -- <out-dir>

const GAME := preload("res://world/meadow.tscn")
const SPLASH := preload("res://ui/loading_splash.gd")
const TITLE := "Starlight Hollow: A Learning Adventure"

var out_dir := ""
var errors := 0
var checks := 0
var started_msec := 0
var game: Node


func _initialize() -> void:
	started_msec = Time.get_ticks_msec()
	for arg in OS.get_cmdline_user_args():
		if not arg.begins_with("--"):
			out_dir = arg
	if out_dir.is_empty():
		out_dir = ProjectSettings.globalize_path("res://build/qa/494")
	DirAccess.make_dir_recursive_absolute(out_dir)
	call_deferred("_run")


func _check(ok: bool, what: String) -> void:
	checks += 1
	if ok:
		print("PASS %s" % what)
	else:
		errors += 1
		print("FAIL %s" % what)


func _frames(count: int) -> void:
	for i in count:
		await process_frame


func _shot(file_name: String) -> void:
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	if image != null:
		image.save_png(out_dir.path_join(file_name))


func _run() -> void:
	# --- A: settings, layout and behaviour of the splash on its own ----------
	var boot_image := str(ProjectSettings.get_setting("application/boot_splash/image", ""))
	_check(boot_image == "res://assets/loading_splash_sky.png",
		"engine boot picture is the splash night sky (got %s)" % boot_image)
	_check(ResourceLoader.exists(boot_image), "boot picture file exists")
	var boot_size := Vector2i.ZERO
	if ResourceLoader.exists(boot_image):
		var tex: Texture2D = load(boot_image) as Texture2D
		if tex != null:
			boot_size = tex.get_size()
	_check(boot_size.x > 0 and boot_size.y > 0 and boot_size.x <= 1280,
		"boot picture is small (%dx%d)" % [boot_size.x, boot_size.y])
	var probe: Control = SPLASH.new()
	_check(str(probe.get("title_text")) == TITLE, "title constant is \"Starlight Hollow: A Learning Adventure\"")
	_check(not str(probe.get("lead_text")).is_empty(), "lead line exists (what the child will do)")
	_check(not str(probe.get("hint_text")).is_empty(), "loading hint text exists (%s)" % str(probe.get("hint_text")))
	var fits_report := ""
	var all_fit := true
	for row in [[1280, 720, "16:9"], [1280, 800, "16:10"], [1024, 768, "4:3"], [960, 540, "small 16:9"], [800, 450, "small window 800x450"], [640, 480, "small 4:3"]]:
		var w: float = row[0]
		var h: float = row[1]
		var ok: bool = probe.call("fits_in", w, h)
		all_fit = all_fit and ok
		fits_report += " %s=%s" % [str(row[2]), "ok" if ok else "OVERFLOW"]
	_check(all_fit, "title, lead, hint and tip fit with real fonts at 16:9, 16:10, 4:3 and small windows (%s)" % fits_report.strip_edges())
	var tip_a := str(probe.call("_next_tip"))
	var tip_b := str(probe.call("_next_tip"))
	_check(tip_a != tip_b, "the tip rotates between launches (%s -> %s)" % [tip_a, tip_b])
	probe.free()

	# --- B: the real launch path ---------------------------------------------
	game = GAME.instantiate()
	game.save_base = "user://qa-494-%d" % (Time.get_ticks_usec() % 100000)
	root.add_child(game)
	await _frames(4)
	var button: Button = game.hud.enter_button
	if is_instance_valid(button):
		button.pressed.emit()
	else:
		game._enter()

	var picture: Control = null
	var veil: Node = null
	# 521: the fresh-save cold open runs for about 4.4 s on the wall clock
	# before the warm-up builds the veil, so a fixed frame count is a timing
	# guess: 300 frames at 60 Hz was 5.0 s, but on a fast window (no vsync or a
	# high-refresh display) the same 300 frames ended in about 2 s and never saw
	# the veil (the 520 suite run 2 flake). Wait on real time for the node itself.
	var launch_wait_started := Time.get_ticks_msec()
	while Time.get_ticks_msec() - launch_wait_started < 15000:
		await process_frame
		veil = game.hud.get_node_or_null("FirstViewWarmupVeil")
		if veil != null:
			picture = veil.get_node_or_null("LoadingSplash")
		if picture != null:
			break
	_check(veil != null and picture != null, "splash present at launch: LoadingSplash on FirstViewWarmupVeil")
	var launch_clock := -1.0
	if picture == null:
		_finish()
		return
	launch_clock = float(picture.get("clock"))
	_check(launch_clock < 0.35, "splash is seen at launch (clock %.2f s after it appeared)" % launch_clock)
	_check(str(picture.get("title_text")) == TITLE, "splash title reads the full game title")
	_check(not str(picture.get("hint_text")).is_empty(), "splash carry a loading hint")
	_check(not str(picture.get("lead_text")).is_empty(), "splash carries the lead line")
	var tips: Array = picture.get_script().get_script_constant_map().get("TIPS", [])
	_check(str(picture.get("tip_text")) in tips, "splash carries a rotating tip (%s)" % str(picture.get("tip_text")))
	_check(picture.is_visible_in_tree() and picture.size.x > 100.0 and picture.size.y > 100.0,
		"splash covers the window (%dx%d)" % [int(picture.size.x), int(picture.size.y)])
	var appear_early: float = float(picture.call("appear"))
	await _frames(2)
	await _shot("qa_494_loading_splash.png")

	# Watch the load frame by frame: fade-in, stage pips, draw cost.
	var draws_start := int(picture.get("draws"))
	var draw_usec_sum := 0
	var draw_usec_count := 0
	var draw_usec_max := 0
	var part_sum := {"sky": 0, "stars": 0, "hills": 0, "tree": 0, "motes": 0, "progress": 0, "words": 0}
	var appear_max := appear_early
	var saw_stage_progress := false
	var stages_first := int(picture.get("stages"))
	var frames_watched := 0
	var mid_shot := false
	while is_instance_valid(picture) and not bool(picture.get("fade_out_started")) and frames_watched < 3600:
		var usec := int(picture.get("last_draw_usec"))
		if usec > 0:
			draw_usec_sum += usec
			draw_usec_count += 1
			draw_usec_max = maxi(draw_usec_max, usec)
			for key in part_sum.keys():
				part_sum[key] = int(part_sum[key]) + int(picture.get("usec_" + key))
		var a: float = float(picture.call("appear"))
		appear_max = maxf(appear_max, a)
		if int(picture.get("stages")) > stages_first:
			saw_stage_progress = true
		if not mid_shot and a >= 0.995 and float(picture.get("clock")) >= 0.45:
			mid_shot = true
			await _shot("qa_494_splash_mid.png")
		frames_watched += 1
		await process_frame
	if not mid_shot and is_instance_valid(picture) and bool(picture.get("fade_out_started")):
		mid_shot = true
		await _shot("qa_494_splash_mid.png")
	var clock_at_fade := float(picture.get("clock")) if is_instance_valid(picture) else -1.0
	var fade_started := is_instance_valid(picture) and bool(picture.get("fade_out_started"))
	_check(appear_early < 0.75 and appear_max >= 0.999,
		"foreground fades in over the night sky (appear %.2f at first sight -> %.2f)" % [appear_early, appear_max])
	_check(saw_stage_progress, "loading hint follows the real load (warm stage pips advanced)")
	_check(frames_watched > 1, "splash stayed up through the load (%d frames watched)" % frames_watched)
	_check(fade_started, "splash starts its fade-out when the warm-up sweep ends")
	var fade_wall_start := Time.get_ticks_msec()
	var alpha_samples: Array[float] = []
	while is_instance_valid(picture) and camera_free_check(veil):
		alpha_samples.append(float(picture.call("fade_alpha")))
		await process_frame
		if Time.get_ticks_msec() - fade_wall_start > 4000:
			break
	var fade_ms := Time.get_ticks_msec() - fade_wall_start
	var veil_after = game.hud.get_node_or_null("FirstViewWarmupVeil")
	_check(veil_after == null, "splash and veil are gone once the game is ready")
	_check(alpha_samples.size() >= 2 and alpha_samples[0] > alpha_samples[alpha_samples.size() - 1] and alpha_samples[alpha_samples.size() - 1] < 0.35,
		"fade-out moves alpha down over %d samples (%.2f -> %.2f)" % [alpha_samples.size(), alpha_samples[0] if alpha_samples.size() > 0 else -1.0, alpha_samples[alpha_samples.size() - 1] if alpha_samples.size() > 0 else -1.0])
	_check(fade_ms >= 400 and fade_ms <= 1500, "fade-out into the first game frame lasts about 0.6 s (measured %d ms)" % fade_ms)
	await _frames(3)
	_check(game.explorer != null and game.warmup_done, "the warm-up finished and the child has the game after the splash fades")
	await _shot("qa_494_game_first.png")
	var avg_usec := 0.0
	if draw_usec_count > 0:
		avg_usec = float(draw_usec_sum) / float(draw_usec_count)
	var parts := ""
	if draw_usec_count > 0:
		for key in part_sum.keys():
			parts += " %s=%.0f" % [key, float(part_sum[key]) / float(draw_usec_count)]
	print("QA_494_SPLASH frames=%d draws=%d draw_usec_avg=%.1f draw_usec_max=%d fade_out_ms=%d clock_at_fade=%.2f mid_shot=%s parts_avg_usec:%s stills=%s" % [
		frames_watched, draw_usec_count, avg_usec, draw_usec_max, fade_ms, clock_at_fade, str(mid_shot), parts, out_dir,
	])
	_finish()


func camera_free_check(veil_node: Node) -> bool:
	return veil_node != null and is_instance_valid(veil_node)


func _finish() -> void:
	if is_instance_valid(game):
		game.queue_free()
		await process_frame
	print("QA qa_494_loading_splash: %d check(s), %d failure(s), %d s" % [checks, errors, roundi((Time.get_ticks_msec() - started_msec) / 1000.0)])
	quit(1 if errors else 0)
