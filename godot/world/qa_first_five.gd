class_name QaFirstFive
extends Node

## Ceilings a child would accept, not today's numbers. The veil must be under
## 2.5 s and press-to-control under 22 s; the measured 11.22b state (12.6 s and
## 34.8 s) fails both, on purpose, until the first-view set is actually cheap.
## Never raise these to make a run pass.
const WARMUP_BUDGET_MS := 2500
const CONTROL_BUDGET_MS := 22000
## Packaged first-five-minutes route. Unlike the editor captures under
## `tools/qa/`, this file is inside the export filter, so an exported EXE can
## run the real title, cold open, walking, zapping, the Meadow color lesson,
## its replay ring and a disk save/reload on the real GPU.
##
##   StarlightHollow.exe --qa-first-five --qa-out=<folder> --data-root=<folder>
##
## It writes `first_five.json` beside the run's logs and exits non-zero when a
## route check fails. Performance is reported separately so a route can be
## debugged without pretending a slow build passed.

var game
var explorer: Explorer
var out_dir := ""
var phase := "first-five"
var report_file := "first_five.json"
var route_budget := 240.0
var control_timeout := 45.0
var focus_window := false
var performance_gate := true
var sampling := false
var sample_started_ms := 0
var route_started_ms := 0
var current_stage := "boot"
var frames: Array[float] = []
var frame_at: Array[float] = []
var frame_process: Array[float] = []
var frame_physics: Array[float] = []
var frame_draws: Array[float] = []
var frame_setup: Array[float] = []
var stages: Array[Dictionary] = []
var events: Array[Dictionary] = []
var checks := 0
var failures := 0
var soft_locks := 0
var check_results: Array[Dictionary] = []
var narration_seen := 0
var last_checkpoint := 0
var last_caption := ""
var finished := false
var route_complete := false
var input_evidence_check := "The route reached the lesson with injected mouse and W input, with no fallback path"
var cold_open_lines: Array = []
var cold_open_cues: Array = []
var opening_lines: Array = []
var lesson_id := ""
var lesson_first_solved := false
var lesson_practice_started := false
var lesson_practice_solved := false
var lesson_reward_unchanged := false
var save_loaded := false
var reload_solved := false
var second_bud_visited := false
var second_ring_visited := false
var second_practice_started := false
var report_reward_counts: Dictionary = {}
var route_details: Dictionary = {}
var reload_transition_ms := 0
var turn_injections := 0
var pitch_injections := 0
## Radians the view turns for one injected WINDOW pixel at the live comfort
## sensitivity, read from the shipped tree once control arrives. Dividing by
## the bare `0.0027` step aims 20% long on a machine whose slider is not 1.0
## (piece 200); piece 247 points this at `Explorer.look_gain_per_pixel()`.
##
## One injected pixel is also scaled into the 1152x648 canvas before
## `Explorer._input` sees it, so that canvas gain is divided by the window's
## stretch scale here (piece 250): 0.001998 rad a pixel at a 1920-wide window,
## 0.003240 at canvas size. Without the division every turn under-turns by the
## window scale and the route needs more injections to reach the same heading.
var look_gain := 0.0
var look_scale := 1.0
var look_px_logged := 0
var look_fallbacks := 0
var move_fallbacks := 0
## A pitch the child's own view cannot show: the chase camera and the aim ray
## clamp it. Counted by name, never as a fallback, so `look_fallbacks` keeps
## meaning "an injection that did not arrive" (piece 250).
var pitch_ceilings := 0
var teleports := 0
var play_pressed := false
var spike_captured := false
var capture_spikes := true
## The visible-mesh set as it stood when the current stage began. A spike is
## always a first draw, so the honest question at the stall is "what was not on
## screen a second ago", not "what does the frame contain".
var stage_meshes := {}
var stage_materials := {}
var seed_mesh_cache: Array[MeshInstance3D] = []
var png_task := -1

## 261: a trustworthy per-frame trace. 260 could not trust `Performance.TIME_PROCESS`
## (it is a decaying average: it read 481.7 ms on a 144 ms frame), so the trace
## measures the frame itself with a clock: `frame_us` is the gap between two end
## probes a frame apart, and `script_us` is the span between a start probe at
## priority -1000 and an end probe at +1000, i.e. every `_process` in the frame.
## Whatever is left is raster, present or driver time, and the counters beside it
## say whether new geometry, a new resource or a texture upload arrived on that
## frame. Off unless `--qa-trace` is passed.
static var trace_on := false
static var marks: Array[Dictionary] = []
var trace_t: Array[float] = []
var trace_frame_us: Array[int] = []
var trace_script_us: Array[int] = []
var trace_draws: Array[float] = []
var trace_prims: Array[float] = []
var trace_objs: Array[float] = []
var trace_vmem: Array[float] = []
var trace_nodes: Array[float] = []
var trace_res: Array[float] = []
## 270: the last frame over 100 ms, held for one frame so its successor's time
## can be printed beside it.
var pending_row: Dictionary = {}
## 272: a watchdog thread that ticks every 10 ms whatever the main loop does. If
## it also loses the stall, the whole process stopped; if it keeps ticking, only
## the main loop was blocked. A thread writing to a file every tick would cost
## more than it measures, so it appends to memory under a mutex and the file is
## written once, at the end.
var watchdog: Thread = null
var watchdog_ticks: Array[int] = []
var watchdog_mutex := Mutex.new()
var watchdog_stop := false
var watchdog_started_usec := 0
## 273: entry and exit stamps of the idle callback, so the span inside `_process`
## and the span between two idle callbacks can be told apart on the stall frame.
var idle_entry_gap_ms := 0.0
var idle_inner_ms := 0.0
var idle_last_exit_usec := 0
## 275: two nodes at the ends of the process list. The first runs at priority
## -1000, the second at +1000, so the pair brackets every other script step, and
## the gap from the last one's exit to the next first one's entry is the span the
## engine keeps for itself — the present and swap.
class BracketStamp extends Node:
	var on_tick: Callable = Callable()
	func _process(_delta: float) -> void:
		if on_tick.is_valid():
			on_tick.call()

## 276: the engine's frame tail has three parts — build and submit the draw, swap
## and wait, and anything left before the next script step. The two rendering
## signals this build already has give the first two.
var tail_pre_usec := 0
var tail_post_usec := 0
var tail_render_ms := 0.0
var tail_swap_ms := 0.0
var tail_left_ms := 0.0


func _on_frame_pre_draw() -> void:
	var t := Time.get_ticks_usec()
	if tail_post_usec > 0:
		tail_swap_ms = float(t - tail_post_usec) / 1000.0
	tail_pre_usec = t


func _on_frame_post_draw() -> void:
	tail_post_usec = Time.get_ticks_usec()
	if tail_pre_usec > 0:
		tail_render_ms = float(tail_post_usec - tail_pre_usec) / 1000.0


var bracket_head_ms := 0.0
var bracket_tail_ms := 0.0
var bracket_first_usec := 0
var bracket_last_exit_usec := 0
var trace_setup: Array[float] = []
var trace_caption: Array[int] = []
var trace_voice: Array[String] = []
var trace_stage: Array[String] = []
var trace_marks: Array[String] = []
var trace_last_report := -1.0
var proc_last_usec := 0


## Leave a wall-clock mark from inside a subsystem, so a stall frame can be
## attributed from the call that paid it rather than from an engine average.
static func mark(name: String, started_usec: int) -> void:
	if not trace_on:
		return
	var ms := float(Time.get_ticks_usec() - started_usec) / 1000.0
	if ms < 0.8:
		return
	marks.append({"frame": Engine.get_process_frames(), "name": name, "ms": ms})
	print("PERF_MARK %s ms=%.2f frame=%d" % [name, ms, Engine.get_process_frames()])


## Two probes a frame apart: -1000 starts the clock, +1000 reads it and records
## the row, so the span covers every `_process` of the frame in between.
class FrameProbe:
	extends Node
	static var start_usec := 0
	var is_start := false
	var route: Node = null
	var last_usec := 0
	var primed := false

	func _process(_delta: float) -> void:
		var now := Time.get_ticks_usec()
		if is_start:
			start_usec = now
			return
		if not primed:
			primed = true
			last_usec = now
			return
		var frame_us := now - last_usec
		last_usec = now
		if route != null and route.has_method("trace_row"):
			route.trace_row(frame_us, now - start_usec)


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	game = get_parent()
	explorer = game.explorer if is_instance_valid(game) else null
	var all_args: Array = OS.get_cmdline_args()
	all_args.append_array(OS.get_cmdline_user_args())
	for arg in all_args:
		if arg.begins_with("--qa-out="):
			out_dir = arg.get_slice("=", 1)
		elif arg.begins_with("--qa-first-five-budget="):
			route_budget = clampf(float(arg.get_slice("=", 1)), 60.0, 600.0)
		elif arg.begins_with("--qa-new-beats-budget="):
			route_budget = clampf(float(arg.get_slice("=", 1)), 60.0, 900.0)
	if out_dir.is_empty():
		out_dir = StoragePaths.log_dir()
	# 259: the frame budget is only the child's budget while this route's window
	# owns the foreground. A window left behind another is throttled by the
	# desktop compositor: the same route then reports 115 fps with five 140 ms
	# frames instead of the 60 fps it plays at, and the beat gate reads the
	# throttling, not the game. The other routes already set this by hand; this
	# one now does too, and `--qa-first-five-no-focus` keeps the old case for an
	# A/B on one machine.
	focus_window = "--qa-first-five-no-focus" not in all_args
	if "--qa-trace" in all_args:
		trace_on = true
		# The spike screenshot reads the viewport back on the main thread, which
		# costs more than the stall it is meant to describe. Keep it out of a
		# trace run; `spike_frame.json` still comes from the ordinary runs.
		capture_spikes = false
		var start_probe := FrameProbe.new()
		start_probe.is_start = true
		start_probe.process_priority = -1000
		add_child(start_probe)
		var end_probe := FrameProbe.new()
		end_probe.route = self
		end_probe.process_priority = 1000
		add_child(end_probe)
	call_deferred("_run")


func _run() -> void:
	await _seconds(0.8)
	_stage("title")
	var played := await _press_play()
	_check(played, "The packaged EXE leaves the title through the real Play button")
	if focus_window:
		# A windowed route that is left behind another window can be throttled by
		# the desktop compositor; its frame report then measures focus loss, not
		# the game. Bring this QA run's own window forward for the measured slice.
		DisplayServer.window_move_to_foreground()
		DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_ALWAYS_ON_TOP, true)
	var control := await _wait_for_control(control_timeout)
	_check(control, "The cold open hands control to the explorer")
	if is_instance_valid(game.cold_open):
		cold_open_lines = game.cold_open.line_ids.duplicate()
		cold_open_cues = game.cold_open.cues_seen.duplicate()
	if is_instance_valid(game.cinematic):
		opening_lines = game.cinematic.lines_spoken.duplicate()
	look_scale = _window_scale()
	var canvas_gain: float = explorer.look_gain_per_pixel() if is_instance_valid(explorer) else 0.0
	if canvas_gain <= 0.0:
		canvas_gain = Explorer.LOOK_STEP
	look_gain = canvas_gain / look_scale
	# `source=MODEL`: the step times the slider over the window scale, not a
	# 200 px injection. The `LOOK_TURN` lines below validate it in this same run.
	# No canvas number: it is the game's function, not a measurement (piece 252).
	print("FIRSTFIVE LOOK_GAIN per_px=%.6f source=MODEL window_scale=%.4f step=%.4f sensitivity=%.2f" % [
		look_gain, look_scale, Explorer.LOOK_STEP,
		explorer.sensitivity if is_instance_valid(explorer) else 0.0,
	])
	_check(game.cold_open.fired, "The packaged cold open fires before control")
	# 256: the Honey cold-open beat with its two lines and the tree snore was
	# retired on purpose in 175 (the story spine replaced it, and `opening_smoke`
	# asserts the shipped beat carries no content). This check still asked for
	# the retired lines, so it was red on every run since. It now asks for the
	# lines the opening really speaks before control: `catalog.cinematic`, which
	# `IntroCinematic.lines_spoken` records as they play.
	var authored_opening: Array = []
	if game.catalog.cinematic is Array:
		for row in game.catalog.cinematic:
			if row is Array and row.size() >= 2:
				authored_opening.append(str(row[0]))
	print("FIRSTFIVE OPENING spoken=%s authored=%s cold_open_lines=%s cues=%s" % [
		",".join(opening_lines), ",".join(authored_opening),
		",".join(cold_open_lines), ",".join(cold_open_cues)])
	_check(authored_opening.size() >= 2 and opening_lines.size() >= 2 \
		and opening_lines.slice(0, 2) == authored_opening.slice(0, 2),
		"The packaged opening plays its two authored lines before control")
	# The same beat's cue half: no cue is authored today, so this holds every cue
	# the content does author to the fact that it fired. It still fails on a cue
	# that is authored and silently dropped.
	_check(game.cold_open.cues_seen.size() == game.cold_open.cues.size(),
		"The packaged opening fires every cue it authors")
	_check(is_instance_valid(explorer) and explorer.active, "The explorer is active after the cold open")
	if not control:
		_check(false, "The route could not gain control; no interaction frames were measured")
		_finish()
		return

	# Everything below is the measured interaction slice. Start the clock after
	# the cinematic, because its separate opening capture owns that evidence.
	# Set the benchmark pacing before the warmups so the mode switch itself
	# cannot land on the first measured frame.
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	# Compile the first-view material, particle and whisk pipelines before the
	# measured slice. The product boot warmup normally covers this; the QA pass
	# is kept as a deterministic fallback for a build whose hidden viewport was
	# skipped. `--qa-first-five-no-prewarm` proves the product path alone.
	var run_args: Array = OS.get_cmdline_args()
	run_args.append_array(OS.get_cmdline_user_args())
	if "--qa-first-five-no-prewarm" not in run_args:
		await _prewarm_route_visuals()
	await _prewarm_input()
	# Let the one-frame material/particle/input warmup settle before the
	# measured interaction slice. The route itself still starts from control
	# and walks, but the first mouse-mode handoff is not a gameplay frame.
	await _seconds(1.2)
	route_started_ms = Time.get_ticks_msec()
	sample_started_ms = route_started_ms
	last_checkpoint = int(game.progress.checkpoint)
	last_caption = game.hud.caption.text if is_instance_valid(game.hud.caption) else ""
	if is_instance_valid(game.cinematic) and game.cinematic.playing:
		game.cinematic.finish()
		await _seconds(0.4)
	sampling = true
	if "--qa-bud-look" in OS.get_cmdline_args():
		await _bud_look_probe()
		return
	if "--qa-bud-approach" in OS.get_cmdline_args():
		await _bud_approach_probe()
		return
	await _route()
	sampling = false
	_check(look_fallbacks == 0 and move_fallbacks == 0, input_evidence_check)
	route_complete = failures == 0 and soft_locks == 0
	_finish()


func _route() -> void:
	await _route_opening()
	await _route_lesson()
	await _route_save_reload()


func _route_opening() -> void:
	_stage("first_control")
	var sapling: Node3D = game.opening.spark_sapling
	var spark: Node3D = game.opening.spark
	if not await _walk_checked(sapling.global_position + Vector3(0, 0, 2.2), 1.2, 30.0, "walk to the First Spark sapling"):
		return
	_check(game.opening.spark_hinted, "The sapling hint is earned by walking, not teleporting")
	if is_instance_valid(spark):
		await _turn_to(spark.global_position, 0.05)
		await _pitch_to(spark.global_position)
		await _frames(6)
		for attempt in 5:
			await _zap_at(spark.global_position)
			if game.progress.discoveries.has("meadow-first-spark"):
				break
	_check(game.progress.discoveries.has("meadow-first-spark"), "The route frees the First Spark with a real zap")

	_stage("mossy_vines")
	var tangle := _ground_at(-7.8, 15.2)
	if not await _walk_checked(tangle, 3.0, 40.0, "walk to Mossy's vines"):
		return
	await _tap(KEY_Q)
	_check(explorer.using_whisk, "Q switches to the Leafwhisk on the route")
	# 256: a whisk hold only fills on the nearest vine within 5.8 m of the
	# camera, and the three vines stand up to 1.7 m apart. A single 5 s hold from
	# one stand cleared one vine and left the other two 7.2 m from the camera,
	# where no hold counts, so the route could never finish the rescue. A child
	# ticks off each vine in turn; the route now walks to the nearest vine it has
	# not cleared while it holds.
	_key(KEY_E, true)
	for attempt in 6:
		if game.opening.tangles.is_empty():
			break
		var next: Node3D = null
		var nearest := INF
		for vine: Node3D in game.opening.tangles:
			if not is_instance_valid(vine):
				continue
			var away := vine.global_position.distance_to(explorer.global_position)
			if away < nearest:
				nearest = away
				next = vine
		if next == null:
			break
		await _walk_to(next.global_position, 1.2, 8.0)
		await _frames(90)
	_key(KEY_E, false)
	await _frames(10)
	print("FIRSTFIVE RESCUE ready=%s tangles=%d" % [str(game.opening.rescue_ready), game.opening.tangles.size()])
	_check(game.opening.rescue_ready, "Holding the Leafwhisk frees Mossy Puff on the route")
	# 509: the rescue puts the Leafwhisk away by itself, so the hand holds the
	# Starbolt the card asks for. Tap Q only if it is somehow still out.
	_check(not explorer.using_whisk, "The Leafwhisk is put away when Mossy Puff is free")
	if explorer.using_whisk:
		await _tap(KEY_Q)
	await _frames(150)
	var mossy: Vector3 = game.mossy_creature.global_position + Vector3.UP * 0.68
	if not await _walk_checked(mossy, 3.4, 30.0, "walk to Mossy Puff"):
		return
	for attempt in 6:
		await _zap_at(mossy)
		if game.progress.discoveries.has("meadow-sunbeam-mossy"):
			break
		mossy = game.mossy_creature.global_position + Vector3.UP * 0.68
		await _walk_to(mossy, 2.6, 8.0)
	_check(game.progress.discoveries.has("meadow-sunbeam-mossy"), "The route wakes the first sunbeam")

	_stage("floating_sunbeam")
	var trail := _ground_at(5.6, 13.2)
	if not await _walk_checked(trail, 1.4, 40.0, "walk to the floating trail sunbeam"):
		return
	await _turn_to(trail, 0.1)
	for attempt in 6:
		await _jump()
		await _frames(30)
		if game.progress.discoveries.has("meadow-sunbeam-trail"):
			break
		await _walk_to(trail, 0.9, 6.0)
	_check(game.progress.discoveries.has("meadow-sunbeam-trail"), "The route catches the floating sunbeam")

	_stage("golden_bud")
	var bud := _ground_at(MeadowWorld.STAR_TREE_X, MeadowWorld.STAR_TREE_Z + 4.9)
	if not await _walk_checked(bud + Vector3(0, 0, 1.0), 1.6, 40.0, "walk under the golden bud"):
		return
	var beam: Node3D = game.opening.beams.get("meadow-sunbeam-root")
	var bud_point: Vector3 = beam.global_position if is_instance_valid(beam) else bud + Vector3.UP * 6.2
	for attempt in 6:
		await _zap_at(bud_point)
		if game.progress.discoveries.has("meadow-sunbeam-root"):
			break
	_check(game.progress.discoveries.has("meadow-sunbeam-root"), "The route looks up and wakes the third sunbeam")
	_check(game.progress.opening_ready(), "Three sunbeams complete the opening on the route")
	_check(game.progress.sunbeam_count() == 3, "The route carries all three sunbeams")

	_stage("grove_arch")
	var arch: Node3D = null
	for portal: Node3D in game.island.portals:
		if String(portal.get_meta("destination", "")) == "grove":
			arch = portal
	if arch == null:
		_check(false, "Meadow has a Grove arch")
		return
	if not await _walk_checked(arch.global_position, 3.2, 40.0, "walk to the first gate"):
		return
	_check(not arch.get_meta("locked"), "The Grove arch is open at the end of the route")


func _route_lesson() -> void:
	_stage("physical_lesson")
	var lesson: LessonStation = null
	for candidate: LessonStation in game.island.lessons:
		if candidate.definition.id == "meadow-color":
			lesson = candidate
			break
	_check(lesson != null, "The Meadow color physical lesson is in the world")
	if lesson == null:
		return
	lesson_id = lesson.definition.id
	var approach := lesson.to_global(Vector3(2.4, 0.35, 3.6))
	if not await _walk_checked(approach, 1.5, 35.0, "walk to the physical lesson"):
		return
	while lesson.watching:
		await _frames(1)
	if lesson.carrying >= 0:
		lesson._reset_physical()
	var index := _answer_index(lesson)
	_check(index >= 0, "The physical lesson shows its spoken answer")
	if index < 0:
		return
	var page_before: int = int(game.progress.pages.get(lesson_id, 0))
	var solved_before: int = game.progress.solved.size()
	var stars_before: int = game.progress.stars.size()
	var discoveries_before: int = game.progress.discoveries.size()
	var practice_page_before: int = page_before
	var practice_solved_before: int = solved_before
	var practice_stars_before: int = stars_before
	_stage("physical_carry")
	var stone := lesson.item_nodes[index].global_position
	if not await _walk_checked(stone + Vector3(0, 0, 0.2), 0.72, 20.0, "walk to the answer stone"):
		return
	await _frames(4)
	_check(lesson.carrying == index, "Walking to the answer stone picks up the spoken answer")
	if not await _walk_checked(lesson.fixture.global_position + Vector3(0, 0.15, 1.1), 0.45, 15.0, "carry the answer to the hollow"):
		return
	await _frames(4)
	_report_hollow("solve", lesson, index)
	lesson_first_solved = lesson.solved
	_check(lesson_first_solved, "The physical lesson is solved on foot")
	_check(game.progress.solved.has(lesson_id), "The physical lesson writes its save flag")
	_check(lesson.practice_ring.visible, "The solved board wears its gold replay ring")
	practice_page_before = int(game.progress.pages.get(lesson_id, 0))
	practice_solved_before = game.progress.solved.size()
	practice_stars_before = game.progress.stars.size()
	_stage("replay_ring")
	await _turn_to(lesson.center_target.global_position, 0.06)
	await _pitch_to(lesson.center_target.global_position)
	await _frames(3)
	for attempt in 3:
		await _zap_at(lesson.center_target.global_position)
		if lesson.practice:
			break
	lesson_practice_started = lesson.practice
	_check(lesson_practice_started, "Zapping the gold-ringed sign starts practice")
	_check(not lesson.solved and not lesson.practice_ring.visible, "Practice re-arms the board and hides its ring")
	if not lesson_practice_started:
		return
	_stage("practice_carry")
	var practice_index := _answer_index(lesson)
	if practice_index < 0:
		_check(false, "Practice keeps the spoken answer")
		return
	if lesson.carrying >= 0:
		lesson._reset_physical()
	var practice_stone := lesson.item_nodes[practice_index].global_position
	if not await _walk_checked(practice_stone + Vector3(0, 0, 0.2), 0.72, 20.0, "walk to the practice answer stone"):
		return
	await _frames(4)
	_check(lesson.carrying == practice_index, "Practice accepts the answer on foot")
	if not await _walk_checked(lesson.fixture.global_position + Vector3(0, 0.15, 1.1), 0.45, 15.0, "carry the practice answer to the hollow"):
		return
	await _frames(4)
	_report_hollow("practice", lesson, practice_index)
	lesson_practice_solved = lesson.solved and not lesson.practice
	_check(lesson_practice_solved, "The replay round is solved on foot")
	_check(lesson.practice_ring.visible, "The replay ring returns after practice")
	# An incidental hidden discovery may trigger while the route carries the
	# practice stone; that is a real find, not a replay payout. The lesson's own
	# rewards are the page, solved-id count and star count.
	lesson_reward_unchanged = (
		int(game.progress.pages.get(lesson_id, 0)) == practice_page_before
		and game.progress.solved.size() == practice_solved_before
		and game.progress.stars.size() == practice_stars_before
	)
	_check(lesson_reward_unchanged, "Practice pays no second page or star")
	report_reward_counts = {
		"pages_before": practice_page_before,
		"pages_after": int(game.progress.pages.get(lesson_id, 0)),
		"solved_before": practice_solved_before,
		"solved_after": game.progress.solved.size(),
		"stars_before": practice_stars_before,
		"stars_after": game.progress.stars.size(),
		"discoveries_before": discoveries_before,
		"discoveries_after": game.progress.discoveries.size(),
	}
	_check(lesson.practice_rounds >= 1, "The replay round is counted as practice, not a first solve")


func _route_save_reload() -> void:
	_stage("save_reload")
	var before_checkpoint: int = int(game.progress.checkpoint)
	game.progress.write()
	await _frames(3)
	var loaded := AdventureSave.new(game.catalog, game.save_base)
	save_loaded = loaded.solved.has(lesson_id) and loaded.checkpoint > before_checkpoint
	_check(save_loaded, "The physical lesson survives a disk reload")
	_check(loaded.discoveries.has("meadow-first-spark"), "The First Spark survives the same disk reload")
	# Prove this is a real load, not the live state already being solved. Remove
	# the lesson from the live object without writing, then re-own the game with
	# the save that came back from disk and rebuild the island from that object.
	game.progress.solved.erase(lesson_id)
	game.progress = loaded
	if is_instance_valid(game.hud):
		game.hud.save = loaded
	# The explicit reload is a load transition, not an interaction frame. Stop
	# sampling so its world rebuild is reported separately instead of hiding a
	# real gameplay stall inside a known loading cost.
	sampling = false
	var reload_started := Time.get_ticks_msec()
	game._travel("meadow")
	reload_transition_ms = Time.get_ticks_msec() - reload_started
	_stage("reload_transition")
	await _seconds(1.2)
	_check(is_instance_valid(game.island) and game.island.id == "meadow", "The save reload rebuilds Sunbeam Meadow")
	_check(explorer.active, "The explorer still has control after the reload")
	var reloaded_lesson: LessonStation = null
	for candidate: LessonStation in game.island.lessons:
		if candidate.definition.id == lesson_id:
			reloaded_lesson = candidate
			break
	reload_solved = reloaded_lesson != null and reloaded_lesson.solved and reloaded_lesson.practice_ring.visible
	_check(reload_solved, "The reloaded board is still solved and still offers its replay ring")
	# The first five minutes only pass the golden bud and the replay ring once.
	# Walk back over both with sampling on, and take the ring into a second
	# practice round, so a first-use cost that merely moved to the second visit
	# shows up in the stored buckets instead of being assumed gone.
	sampling = true
	_stage("second_pass_bud")
	# Return to the bud from a second approach angle: the first look is from the
	# south, this one from the southeast diagonal, and it deliberately takes the
	# up-look again so a view-dependent first-draw cost cannot hide behind the
	# first angle's warm. If the diagonal is blocked, fall back to the south point
	# rather than turning a route convenience into a false failure.
	second_bud_visited = await _walk_to(_ground_at(3.8, 7.8), 2.2, 45.0)
	if not second_bud_visited:
		second_bud_visited = await _walk_to(_ground_at(MeadowWorld.STAR_TREE_X, MeadowWorld.STAR_TREE_Z + 4.5) + Vector3(0, 0, 1.4), 2.2, 45.0)
	var second_bud: Node3D = game.opening.beams.get("meadow-sunbeam-root")
	if second_bud_visited and is_instance_valid(second_bud):
		await _turn_to(second_bud.global_position, 0.08)
		await _pitch_to(second_bud.global_position)
		await _frames(3)
	_stage("second_pass_ring")
	second_ring_visited = reloaded_lesson != null and await _walk_to(
		reloaded_lesson.to_global(Vector3(2.4, 0.35, 3.6)), 1.6, 35.0)
	if second_ring_visited:
		await _turn_to(reloaded_lesson.center_target.global_position, 0.06)
		await _pitch_to(reloaded_lesson.center_target.global_position)
		await _frames(3)
		for attempt in 3:
			await _zap_at(reloaded_lesson.center_target.global_position)
			if reloaded_lesson.practice:
				break
		second_practice_started = reloaded_lesson.practice
	sampling = false
	_stage("route_complete")


func _prewarm_input() -> void:
	# The first Input.mouse_mode=VISIBLE and the first injected mouse/key events
	# otherwise land on the route's first sampled frame as a one-off 20-31 ms
	# OS handoff. Exercise the same input path before sampling and restore the
	# exact camera/player pose afterward.
	var original_position := explorer.global_position
	var original_yaw := explorer.rotation.y
	var original_pitch := explorer.camera.rotation.x
	explorer.qa_look_input = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_mouse_move(1.0, 1.0)
	_mouse_move(-1.0, -1.0)
	_key(KEY_W, true)
	await _frames(3)
	_key(KEY_W, false)
	_key(KEY_E, true)
	await _frames(2)
	_key(KEY_E, false)
	_key(KEY_Q, true)
	await _frames(2)
	_key(KEY_Q, false)
	await _frames(2)
	# Restore the Starbolt; the route's first deliberate Q must be the switch to
	# the Leafwhisk, not a switch away from it.
	_key(KEY_Q, true)
	await _frames(2)
	_key(KEY_Q, false)
	await _frames(10)
	explorer.global_position = original_position
	explorer.rotation.y = original_yaw
	explorer.camera.rotation.x = original_pitch
	await _frames(3)


func _prewarm_route_visuals() -> void:
	var original_position := explorer.global_position
	var original_yaw := explorer.rotation.y
	var original_pitch := explorer.camera.rotation.x
	# Opening, sun-clock and lesson props are hidden before the third sunbeam.
	# Making every Node3D visible for this warmup compiles their first-view
	# pipelines without changing collision, monitoring or save state.
	var hidden: Array[Dictionary] = []
	for node: Node in game.find_children("*", "Node3D", true, false):
		var spatial := node as Node3D
		if spatial == null or spatial.is_visible_in_tree():
			continue
		hidden.append({"node": spatial, "visible": spatial.visible})
		spatial.visible = true
	# Warm the caption label at both sizes the HUD uses, including punctuation
	# that only appears in a line the route has not reached yet.
	var caption_was: bool = game.hud.caption_card.visible
	var caption_label_was: bool = game.hud.caption.visible
	var caption_text: String = game.hud.caption.text
	var caption_time_was: float = game.hud.caption_time
	var warm_text := "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789 .,!?'\"-:;()… "
	warm_text = warm_text.repeat(2)
	game.hud.say(warm_text, 1.0)
	for size in [22, 26]:
		game.hud.caption.add_theme_font_size_override("font_size", size)
		# Park the card somewhere visible for a real draw, not just a text set.
		game.hud.caption_card.visible = true
		game.hud.caption.visible = true
		await get_tree().process_frame
		await get_tree().physics_frame
	game.hud.caption.text = caption_text
	game.hud.caption_time = caption_time_was
	game.hud.caption_card.visible = caption_was
	game.hud.caption.visible = caption_label_was
	if not caption_was:
		game.hud.caption_card.hide()
	var points: Array[Vector3] = [original_position]
	if is_instance_valid(game.opening.spark_sapling):
		points.append(game.opening.spark_sapling.global_position + Vector3(0, 0, 4))
	if not game.opening.tangles.is_empty():
		points.append(game.opening.tangles[0].global_position + Vector3(0, 0, 4))
	for beam: Node3D in game.opening.beams.values():
		points.append(beam.global_position + Vector3(0, 0, 4))
	for lesson: LessonStation in game.island.lessons:
		points.append(lesson.to_global(Vector3(0, 0, 8)))
	if is_instance_valid(game.sun_clock):
		points.append(game.sun_clock.global_position + Vector3(0, 0, 7))
	if is_instance_valid(game.island.honey):
		points.append(game.island.honey.global_position + Vector3(0, 0, 4))
	var whisk_was := explorer.using_whisk
	if not whisk_was:
		explorer._switch_tool()
		await _frames(2)
	for point: Vector3 in points:
		explorer.global_position = point + Vector3.UP * 0.05
		for angle in [0.0, PI * 0.5, PI, PI * 1.5]:
			explorer.rotation.y = original_yaw + angle
			explorer.camera.rotation.x = 0.0
			await get_tree().process_frame
			await get_tree().physics_frame
	for row: Dictionary in hidden:
		var spatial: Node3D = row.node
		spatial.visible = bool(row.visible)
	if not whisk_was:
		explorer._switch_tool()
	# Build the bolt, celebration and effect meshes once without touching the
	# route state. The celebration emitter is reused by every solve.
	await game.warm_effects(explorer)
	await _frames(30)
	if is_instance_valid(game.celebration):
		game.celebration.emitting = false
	explorer.global_position = original_position
	explorer.rotation.y = original_yaw
	explorer.camera.rotation.x = original_pitch
	await _frames(24)


## A focused first-look probe: stand where the route stands under the golden
## bud and look up, sampling only that view. It exists because a rare packaged
## stall at this exact camera pose was missed by the full route's sample.
func _bud_look_probe() -> void:
	var bud: Node3D = game.opening.beams.get("meadow-sunbeam-root")
	if not is_instance_valid(bud):
		print("BUD_LOOK: missing bud")
		get_tree().quit(1)
		return
	explorer.global_position = _ground_at(MeadowWorld.STAR_TREE_X, MeadowWorld.STAR_TREE_Z + 4.5) + Vector3(0, 0.05, 1.4)
	await _turn_to(bud.global_position, 0.05)
	await _pitch_to(bud.global_position)
	await _frames(2)
	frames.clear()
	frame_at.clear()
	frame_process.clear()
	frame_physics.clear()
	frame_draws.clear()
	sample_started_ms = Time.get_ticks_msec()
	sampling = true
	await _seconds(4.0)
	sampling = false
	var sorted := frames.duplicate()
	sorted.sort()
	var max_ms: float = sorted[sorted.size() - 1] * 1000.0 if not sorted.is_empty() else 0.0
	var worst: Array[Dictionary] = []
	for i in frames.size():
		worst.append({"at": frame_at[i], "ms": frames[i] * 1000.0, "draws": frame_draws[i], "process_ms": frame_process[i], "physics_ms": frame_physics[i]})
	worst.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a.ms) > float(b.ms))
	var over := 0
	for value in frames:
		if value * 1000.0 > 22.2:
			over += 1
	DirAccess.make_dir_recursive_absolute(out_dir)
	var file := FileAccess.open(out_dir.path_join("bud_look.json"), FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify({"frames": frames.size(), "max_ms": max_ms, "over_budget": over, "worst": worst.slice(0, 10)}))
		file.close()
	print("BUD_LOOK: frames=%d max=%.2f over=%d draws=%.0f" % [frames.size(), max_ms, over, frame_draws.max() if not frame_draws.is_empty() else 0.0])
	get_tree().quit(0)


## Walk the real route segment from the floating trail to the golden bud with
## sampling on, then take the up-look. This reproduces the approach/turn view
## that the static pose probe missed and costs roughly twenty seconds.
func _bud_approach_probe() -> void:
	var bud: Node3D = game.opening.beams.get("meadow-sunbeam-root")
	if not is_instance_valid(bud):
		print("BUD_APPROACH: missing bud")
		get_tree().quit(1)
		return
	explorer.global_position = _ground_at(5.6, 13.2) + Vector3(0, 0.05, 0)
	await _frames(3)
	frames.clear()
	frame_at.clear()
	frame_process.clear()
	frame_physics.clear()
	frame_draws.clear()
	sample_started_ms = Time.get_ticks_msec()
	sampling = true
	await _turn_to(bud.global_position, 0.08)
	var arrived: bool = await _walk_to(_ground_at(MeadowWorld.STAR_TREE_X, MeadowWorld.STAR_TREE_Z + 4.9) + Vector3(0, 0, 1.0), 1.6, 40.0)
	await _turn_to(bud.global_position, 0.05)
	await _pitch_to(bud.global_position)
	await _seconds(1.5)
	sampling = false
	var sorted := frames.duplicate()
	sorted.sort()
	var max_ms: float = sorted[sorted.size() - 1] * 1000.0 if not sorted.is_empty() else 0.0
	var worst: Array[Dictionary] = []
	for i in frames.size():
		worst.append({"at": frame_at[i], "ms": frames[i] * 1000.0, "draws": frame_draws[i], "process_ms": frame_process[i], "physics_ms": frame_physics[i]})
	worst.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a.ms) > float(b.ms))
	var over := 0
	for value in frames:
		if value * 1000.0 > 22.2:
			over += 1
	DirAccess.make_dir_recursive_absolute(out_dir)
	var file := FileAccess.open(out_dir.path_join("bud_approach.json"), FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify({"arrived": arrived, "frames": frames.size(), "max_ms": max_ms, "over_budget": over, "worst": worst.slice(0, 12)}))
		file.close()
	print("BUD_APPROACH: frames=%d max=%.2f over=%d draws=%.0f arrived=%s" % [frames.size(), max_ms, over, frame_draws.max() if not frame_draws.is_empty() else 0.0, str(arrived)])
	get_tree().quit(0)


func _answer_index(lesson: LessonStation) -> int:
	for answer: String in lesson.definition.answers:
		for i in lesson.choices.size():
			if String(lesson.choices[i].key) == answer:
				return i
	return -1


func _press_play() -> bool:
	# Click the real Play button. No signal or _enter() fallback: a dead button
	# must fail the packaged proof rather than silently starting the game.
	if not is_instance_valid(game) or not is_instance_valid(game.hud):
		return false
	var button: Button = game.hud.enter_button
	if not is_instance_valid(button) or not button.is_visible_in_tree():
		return false
	if game.entered or not game.hud.start_card.visible:
		return false
	play_pressed = false
	if not button.pressed.is_connected(_on_play_button):
		button.pressed.connect(_on_play_button)
	await _frames(3)
	for attempt in 5:
		await _click(button.get_global_rect().get_center())
		for i in 60:
			if play_pressed and (
				game.entered
				or (is_instance_valid(game.cinematic) and game.cinematic.playing)
				or not game.hud.start_card.visible
			):
				return true
			await _frames(1)
		await _frames(2)
	return false


func _on_play_button() -> void:
	play_pressed = true


func _wait_for_control(timeout: float) -> bool:
	var deadline := Time.get_ticks_msec() + int(timeout * 1000.0)
	while Time.get_ticks_msec() < deadline:
		if game.entered and is_instance_valid(explorer) and explorer.active:
			return true
		await _frames(1)
	return false


func _click(position: Vector2) -> void:
	var point := get_tree().root.get_screen_transform() * position
	var motion := InputEventMouseMotion.new()
	motion.position = point
	get_tree().root.push_input(motion)
	await get_tree().process_frame
	for pressed in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = pressed
		event.position = point
		get_tree().root.push_input(event)
		await get_tree().process_frame


func _stage(name: String) -> void:
	current_stage = name
	var at := 0.0
	if route_started_ms > 0:
		at = (Time.get_ticks_msec() - sample_started_ms) / 1000.0 if sampling else (Time.get_ticks_msec() - route_started_ms) / 1000.0
	stages.append({"stage": name, "at": at, "checkpoint": int(game.progress.checkpoint) if is_instance_valid(game) else 0})
	if sampling:
		_seed_stage_meshes()


func _seed_stage_meshes() -> void:
	stage_meshes.clear()
	stage_materials.clear()
	if not is_instance_valid(game):
		return
	# Frustum-aware on purpose: a stall is almost always the first frame that
	# *rasterizes* a mesh, and the tallest props sit above the frame while
	# `is_visible_in_tree()` is already true. Comparing in-tree visibility alone
	# reported zero new geometry on a 135 ms first-look frame.
	var seed_camera: Camera3D = explorer.camera if is_instance_valid(explorer) else null
	# The same walk over 2,760 nodes on every stage edge was adding its own cost
	# to frames the probe then judges. Cache the mesh list once instead.
	if seed_mesh_cache.is_empty():
		for node: Node in game.find_children("*", "MeshInstance3D", true, false):
			var cached := node as MeshInstance3D
			if cached != null:
				seed_mesh_cache.append(cached)
	for mesh: MeshInstance3D in seed_mesh_cache:
		# 400: a reload frees the old island's meshes; a cached node that is out
		# of the tree has no global transform, so ask that before reading it.
		if not is_instance_valid(mesh) or not mesh.is_inside_tree() or not mesh.is_visible_in_tree():
			continue
		if seed_camera != null and not seed_camera.is_position_in_frustum(mesh.global_position):
			continue
		stage_meshes[mesh.get_instance_id()] = true
		var material: Material = mesh.material_override
		if material == null and mesh.mesh != null and mesh.mesh.get_surface_count() > 0:
			material = mesh.get_active_material(0)
		if material != null:
			stage_materials[material.get_instance_id()] = true


## Called by the end probe once per frame while the trace is on.
func trace_row(frame_us: int, script_us: int) -> void:
	if not trace_on:
		return
	var at := (Time.get_ticks_msec() - sample_started_ms) / 1000.0 if sampling else -1.0
	var i := Engine.get_process_frames()
	var names := ""
	for row: Dictionary in marks:
		if int(row.get("frame", -1)) == i:
			names += ("|" if not names.is_empty() else "") + "%s:%.1f" % [str(row.get("name", "")), float(row.get("ms", 0.0))]
	if marks.size() > 600:
		marks = marks.filter(func(row: Dictionary) -> bool: return int(row.get("frame", 0)) >= i - 4)
	trace_t.append(at)
	trace_frame_us.append(frame_us)
	trace_script_us.append(script_us)
	trace_draws.append(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
	trace_prims.append(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
	trace_objs.append(Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME))
	trace_vmem.append(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0)
	trace_nodes.append(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
	trace_res.append(Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT))
	trace_setup.append(RenderingServer.get_frame_setup_time_cpu())
	trace_caption.append(game.hud.caption.text.length() if is_instance_valid(game) and is_instance_valid(game.hud) else 0)
	trace_voice.append(_voice_id())
	trace_stage.append(current_stage)
	trace_marks.append(names)
	# 270: a frame over 100 ms is printed with the frame before it and the frame
	# after it, and with the deltas that say whether anything was created on it.
	# The next frame's time is not known yet, so the row waits one frame.
	var ms := float(frame_us) / 1000.0
	if pending_row.size() > 0:
		pending_row["next_ms"] = ms
		_print_wide(pending_row)
		pending_row = {}
	if ms > 100.0 and sampling:
		pending_row = {
			"at": at, "ms": ms, "script": float(script_us) / 1000.0,
			"draws": int(trace_draws[-1]),
			"draw_delta": int(trace_draws[-1]) - (int(trace_draws[-2]) if trace_draws.size() > 1 else 0),
			"prims": int(trace_prims[-1]), "objs": int(trace_objs[-1]),
			"vmem": trace_vmem[-1],
			"vmem_delta": trace_vmem[-1] - (trace_vmem[-2] if trace_vmem.size() > 1 else 0.0),
			"nodes": int(trace_nodes[-1]),
			"node_delta": int(trace_nodes[-1]) - (int(trace_nodes[-2]) if trace_nodes.size() > 1 else 0),
			"res": int(trace_res[-1]),
			"res_delta": int(trace_res[-1]) - (int(trace_res[-2]) if trace_res.size() > 1 else 0),
			"setup": trace_setup[-1], "caption": int(trace_caption[-1]),
			"caption_prev": int(trace_caption[-2]) if trace_caption.size() > 1 else 0,
			"voice": trace_voice[-1], "stage": current_stage,
			"prev_ms": float(trace_frame_us[-2]) / 1000.0 if trace_frame_us.size() > 1 else 0.0,
			"marks": names,
			"idle_in": idle_inner_ms, "idle_gap": idle_entry_gap_ms,
			"brk_head": bracket_head_ms, "brk_tail": bracket_tail_ms,
			"tail_render": tail_render_ms, "tail_swap": tail_swap_ms, "tail_left": tail_left_ms,
			"nav": Performance.get_monitor(Performance.TIME_NAVIGATION_PROCESS) * 1000.0,
			"physobj": Performance.get_monitor(Performance.PHYSICS_3D_ACTIVE_OBJECTS),
			"pairs": Performance.get_monitor(Performance.PHYSICS_3D_COLLISION_PAIRS),
		}
	if trace_on:
		_watchdog_start()
	if ms > 40.0 and sampling:
		# The row is already recorded, so this print cannot change its number.
		# It is rate-limited because console writes on Windows are slow enough
		# to spoil the frame after a stall.
		var since := at - trace_last_report
		if since > 0.4:
			trace_last_report = at
			# 269: the caption stack beside the frame, so a stall can be read instead
			# of guessed: the length before this frame, the voice clip that is playing,
			# and whether the card is up.
			var caption_prev := int(trace_caption[-2]) if trace_caption.size() > 1 else 0
			var card_up := false
			if is_instance_valid(game) and is_instance_valid(game.hud) and game.hud.caption_card != null:
				card_up = game.hud.caption_card.visible
			print("TRACE_SLOW at=%.2f ms=%.1f script=%.1f draws=%d prims=%d objs=%d vmem=%.1fMB nodes=%d res=%d setup=%.2f caption=%d caption_prev=%d voice=%s card=%s marks=%s stage=%s" % [
				at, ms, float(script_us) / 1000.0,
				int(trace_draws[-1]), int(trace_prims[-1]), int(trace_objs[-1]), trace_vmem[-1],
				int(trace_nodes[-1]), int(trace_res[-1]), trace_setup[-1], trace_caption[-1],
				caption_prev, trace_voice[-1] if not trace_voice[-1].is_empty() else "-",
				str(card_up), names if not names.is_empty() else "-", current_stage])
			if ms > 90.0:
				_report_fresh_geometry("TRACE_NEW")


func _voice_id() -> String:
	if not is_instance_valid(game):
		return ""
	var player: Variant = game.get("voice")
	if player is AudioStreamPlayer and player.playing and player.stream != null:
		return player.stream.resource_path.get_file()
	return ""


func _write_trace() -> void:
	if not trace_on or trace_frame_us.is_empty():
		return
	DirAccess.make_dir_recursive_absolute(out_dir)
	var path := out_dir.path_join("frame_trace.csv")
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return
	file.store_string("at,frame_ms,script_ms,draws,prims,objs,vmem_mb,nodes,res,setup_ms,caption,voice,stage,marks\n")
	for i in trace_frame_us.size():
		file.store_string("%.3f,%.2f,%.2f,%d,%d,%d,%.1f,%d,%d,%.3f,%d,%s,%s,%s\n" % [
			trace_t[i], float(trace_frame_us[i]) / 1000.0, float(trace_script_us[i]) / 1000.0,
			int(trace_draws[i]), int(trace_prims[i]), int(trace_objs[i]), trace_vmem[i],
			int(trace_nodes[i]), int(trace_res[i]), trace_setup[i], trace_caption[i],
			trace_voice[i], trace_stage[i], trace_marks[i]])
	file.close()
	print("TRACE_WRITTEN rows=%d path=%s" % [trace_frame_us.size(), path])
	# 272: the whole trace is written, so the watchdog can stop and dump its gaps.
	_watchdog_stop()


func _process(delta: float) -> void:
	# 273: the span inside this idle callback and the span between it and the last
	# one. The engine's own process timer counts the first; if the second is where
	# the second goes, the block sits outside every step.
	var entry_usec := Time.get_ticks_usec()
	if idle_last_exit_usec > 0:
		idle_entry_gap_ms = float(entry_usec - idle_last_exit_usec) / 1000.0
	if finished or not sampling:
		idle_last_exit_usec = Time.get_ticks_usec()
		return
	var elapsed := (Time.get_ticks_msec() - sample_started_ms) / 1000.0
	if trace_on:
		# The engine's `delta` and the wall clock are two different numbers, and
		# 261 needs to know when they disagree: a stall that only exists in one of
		# them is a reading, not a stall.
		var now_usec := Time.get_ticks_usec()
		if proc_last_usec > 0:
			var wall_ms := float(now_usec - proc_last_usec) / 1000.0
			if absf(wall_ms - delta * 1000.0) > 20.0:
				print("TRACE_MISMATCH at=%.3f delta_ms=%.1f wall_ms=%.1f stage=%s" % [elapsed, delta * 1000.0, wall_ms, current_stage])
		proc_last_usec = now_usec
	frames.append(delta)
	frame_at.append(elapsed)
	frame_process.append(Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0)
	frame_physics.append(Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0)
	frame_draws.append(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
	frame_setup.append(RenderingServer.get_frame_setup_time_cpu())
	if capture_spikes and not spike_captured and delta * 1000.0 > 22.2:
		spike_captured = true
		_capture_spike(elapsed)
	# Narration playback is logged by the same NarrationLog the developer console
	# reads, so a slow frame can be tied to a line without adding a new signal.
	while narration_seen < NarrationLog.events.size():
		var event: Dictionary = NarrationLog.events[narration_seen]
		narration_seen += 1
		if str(event.get("status", "")) == "playing":
			events.append({
				"kind": "voice",
				"id": str(event.get("id", "")),
				"at": (int(event.get("time", 0)) - sample_started_ms) / 1000.0,
			})
	if is_instance_valid(game) and int(game.progress.checkpoint) != last_checkpoint:
		last_checkpoint = int(game.progress.checkpoint)
		events.append({"kind": "save", "checkpoint": last_checkpoint, "at": elapsed})
	if is_instance_valid(game.hud) and is_instance_valid(game.hud.caption):
		var caption: String = game.hud.caption.text
		if not caption.is_empty() and caption != last_caption:
			last_caption = caption
			events.append({"kind": "caption", "text": caption.left(70), "at": elapsed})
	if elapsed > route_budget:
		_check(false, "The packaged route exceeded its %.0f s budget" % route_budget)
		sampling = false
		_finish()


	idle_inner_ms = float(Time.get_ticks_usec() - entry_usec) / 1000.0
	idle_last_exit_usec = Time.get_ticks_usec()


## Save the first over-budget frame's view so the owning content can be named
## rather than guessed. The readback happens after the frame is drawn.
func _capture_spike(elapsed: float) -> void:
	await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	if image == null:
		return
	DirAccess.make_dir_recursive_absolute(out_dir)
	# Saving a 1280x720 PNG on the main thread cost a 365 ms process sample on
	# the frame after the spike, which made the report look like a second stall.
	# The image is RefCounted; save it on a worker and keep the measured frame
	# counters untouched.
	var png_path := out_dir.path_join("spike_frame.png")
	# Keep the task id so `_finish` can join it. A worker still writing the PNG
	# when the process quits crashed the packaged run on exit (exit 139).
	png_task = WorkerThreadPool.add_task(func() -> void: image.save_png(png_path))
	var center_hit := ""
	var origin := explorer.camera.global_position
	var endpoint := origin - explorer.camera.global_transform.basis.z * 80.0
	var query := PhysicsRayQueryParameters3D.create(origin, endpoint, 1)
	var hit := explorer.get_world_3d().direct_space_state.intersect_ray(query)
	if not hit.is_empty():
		var collider: Node = hit.get("collider")
		if collider != null:
			center_hit = str(collider.get_path())
	var details := {
		"at": elapsed,
		"stage": _stage_at(elapsed),
		"frame_ms": frames[-1] * 1000.0 if not frames.is_empty() else 0.0,
		"process_ms": Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0,
		"physics_ms": Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0,
		"setup_cpu_ms": RenderingServer.get_frame_setup_time_cpu(),
		"player": [explorer.global_position.x, explorer.global_position.y, explorer.global_position.z],
		"camera_rotation": [explorer.camera.rotation.x, explorer.camera.rotation.y, explorer.camera.rotation.z],
		"prompt": game.hud.prompt_text,
		"goal": game.hud.adventure_goal,
		"center_hit": center_hit,
		"draws": Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
	}
	var file := FileAccess.open(out_dir.path_join("spike_frame.json"), FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify(details, "  "))
		file.close()
	print("SPIKE_FRAME: %s" % JSON.stringify(details))
	_report_fresh_geometry()


## 270: one line per frame over 100 ms, with everything that can be read about
## it: the clock, the frame before and after, the deltas that say whether a
## resource, a node or video memory was created on it, and the caption stack.
## Godot 4.7.2 exposes no pipeline-compilation monitor (checked: neither
## `RENDER_PIPELINE_COMPILATIONS_CANVAS` nor `..._SKETCH` exists in this build),
## so a shader compile can only be inferred from video memory and setup time.
func _bracket_head() -> void:
	var t := Time.get_ticks_usec()
	if bracket_last_exit_usec > 0:
		bracket_tail_ms = float(t - bracket_last_exit_usec) / 1000.0
	if tail_pre_usec > 0:
		tail_left_ms = float(t - tail_pre_usec) / 1000.0
	bracket_first_usec = t


func _bracket_tail() -> void:
	bracket_last_exit_usec = Time.get_ticks_usec()
	if bracket_first_usec > 0:
		bracket_head_ms = float(bracket_last_exit_usec - bracket_first_usec) / 1000.0


func _watchdog_start() -> void:
	if is_instance_valid(watchdog):
		return
	var head := BracketStamp.new()
	head.name = "QaBracketHead"
	head.process_priority = -1000
	head.on_tick = _bracket_head
	add_child(head)
	var tail := BracketStamp.new()
	tail.name = "QaBracketTail"
	tail.process_priority = 1000
	tail.on_tick = _bracket_tail
	add_child(tail)
	# 276: the two rendering signals split what the bracket only bounded.
	RenderingServer.frame_pre_draw.connect(_on_frame_pre_draw)
	RenderingServer.frame_post_draw.connect(_on_frame_post_draw)
	watchdog_started_usec = Time.get_ticks_usec()
	watchdog = Thread.new()
	watchdog.start(_watchdog_loop)
	print("WATCHDOG started tick_ms=10 unix_ms=%d" % int(Time.get_unix_time_from_system() * 1000.0))


func _watchdog_loop() -> void:
	while not watchdog_stop:
		var t := Time.get_ticks_usec()
		watchdog_mutex.lock()
		watchdog_ticks.append(t)
		watchdog_mutex.unlock()
		OS.delay_msec(10)


## The ticks between two moments, and the largest gap inside them, in ms.
func _watchdog_span(from_usec: int, to_usec: int) -> Dictionary:
	var gap_ms := 0.0
	var gap_at := 0.0
	var count := 0
	var prev := 0
	watchdog_mutex.lock()
	for t: int in watchdog_ticks:
		if t < from_usec or t > to_usec:
			if t > to_usec:
				break
			continue
		count += 1
		if prev > 0:
			var d := float(t - prev) / 1000.0
			if d > gap_ms:
				gap_ms = d
				gap_at = float(t - watchdog_started_usec) / 1000000.0
		prev = t
	watchdog_mutex.unlock()
	return {"ticks": count, "gap_ms": gap_ms, "gap_at": gap_at}


func _watchdog_stop() -> void:
	if not is_instance_valid(watchdog):
		return
	watchdog_stop = true
	watchdog.wait_to_finish()
	watchdog = null
	var prev := 0
	watchdog_mutex.lock()
	for t: int in watchdog_ticks:
		if prev > 0:
			var d := float(t - prev) / 1000.0
			if d > 200.0:
				print("WATCHDOG gap_ms=%.1f at=%.3f" % [d, float(t - watchdog_started_usec) / 1000000.0])
		prev = t
	watchdog_mutex.unlock()
	print("WATCHDOG stopped ticks=%d" % watchdog_ticks.size())


func _print_wide(row: Dictionary) -> void:
	var voice_playing := false
	var voice_paused := false
	var card_up := false
	var caption_time := 0.0
	var say_ms := 0.0
	if is_instance_valid(game) and is_instance_valid(game.hud):
		var hud = game.hud
		card_up = hud.caption_card != null and hud.caption_card.visible
		caption_time = hud.caption_time
		say_ms = hud.last_say_ms
	if is_instance_valid(game) and is_instance_valid(game.voice):
		voice_playing = game.voice.playing
		voice_paused = game.voice.stream_paused
	# 272: was the whole process stopped, or only the main loop? The watchdog ticks
	# from its own thread, so its gaps answer that for the two seconds around this
	# frame.
	# 273: the monitors the engine keeps beside the stamps.
	var phys := Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0
	var proc := Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0
	var span_from := watchdog_started_usec + int((float(row.get("at", 0.0)) - 1.0) * 1000000.0)
	var span_to := watchdog_started_usec + int((float(row.get("at", 0.0)) + 1.5) * 1000000.0)
	var span := _watchdog_span(span_from, span_to) if watchdog_started_usec > 0 else {"ticks": 0, "gap_ms": 0.0, "gap_at": 0.0}
	print("WIDE at=%.2f ms=%.1f prev_ms=%.1f next_ms=%.1f tail_render_ms=%.1f tail_swap_ms=%.1f tail_left_ms=%.1f setup_ms=%.2f brk_head_ms=%.1f brk_tail_ms=%.1f unaccounted_ms=%.1f idle_in_ms=%.2f idle_gap_ms=%.1f mon_phys=%.2f mon_proc=%.2f mon_nav=%.2f physobj=%d pairs=%d wd_ticks=%d wd_gap_ms=%.1f wd_gap_at=%.3f frames_drawn=%d script=%.1f draws=%d draw_delta=%d prims=%d objs=%d vmem=%.1fMB vmem_delta=%.2f nodes=%d node_delta=%d res=%d res_delta=%d setup=%.2f caption=%d caption_prev=%d say_ms=%.2f voice=%s voice_playing=%s voice_paused=%s card=%s caption_time=%.2f stage=%s marks=%s" % [
		float(row.get("at", -1.0)), float(row.get("ms", 0.0)), float(row.get("prev_ms", 0.0)),
		float(row.get("next_ms", -1.0)), float(row.get("tail_render", 0.0)), float(row.get("tail_swap", 0.0)),
		float(row.get("tail_left", 0.0)), float(row.get("setup", 0.0)),
		float(row.get("brk_head", 0.0)), float(row.get("brk_tail", 0.0)),
		float(row.get("ms", 0.0)) - (float(row.get("idle_in", 0.0)) + phys + proc),
		float(row.get("idle_in", 0.0)), float(row.get("idle_gap", 0.0)),
		phys, proc, float(row.get("nav", 0.0)), int(row.get("physobj", 0)), int(row.get("pairs", 0)),
		int(span.get("ticks", 0)), float(span.get("gap_ms", 0.0)),
		float(span.get("gap_at", 0.0)), Engine.get_frames_drawn(),
		float(row.get("script", 0.0)),
		int(row.get("draws", 0)), int(row.get("draw_delta", 0)), int(row.get("prims", 0)), int(row.get("objs", 0)),
		float(row.get("vmem", 0.0)), float(row.get("vmem_delta", 0.0)),
		int(row.get("nodes", 0)), int(row.get("node_delta", 0)),
		int(row.get("res", 0)), int(row.get("res_delta", 0)), float(row.get("setup", 0.0)),
		int(row.get("caption", 0)), int(row.get("caption_prev", 0)), say_ms,
		str(row.get("voice", "")) if not str(row.get("voice", "")).is_empty() else "-",
		str(voice_playing), str(voice_paused), str(card_up), caption_time,
		str(row.get("stage", "")), str(row.get("marks", "")) if not str(row.get("marks", "")).is_empty() else "-"])


## Name the meshes and materials that were not on screen when this stage began.
## Without this the spike can only be attributed by guessing, which is how 11.22
## spent two passes on the wrong object.
func _report_fresh_geometry(prefix := "SPIKE_NEW") -> void:
	var fresh_meshes: Array[String] = []
	var fresh_materials: Array[String] = []
	var probe_camera: Camera3D = explorer.camera if is_instance_valid(explorer) else null
	for node: Node in game.find_children("*", "MeshInstance3D", true, false):
		var mesh := node as MeshInstance3D
		if mesh == null or not mesh.is_visible_in_tree():
			continue
		if probe_camera != null and not probe_camera.is_position_in_frustum(mesh.global_position):
			continue
		if not stage_meshes.has(mesh.get_instance_id()):
			fresh_meshes.append(str(mesh.get_path()))
		var material: Material = mesh.material_override
		if material == null and mesh.mesh != null and mesh.mesh.get_surface_count() > 0:
			material = mesh.get_active_material(0)
		if material != null and not stage_materials.has(material.get_instance_id()):
			fresh_materials.append(str(mesh.get_path()))
	print("%s_MESHES count=%d %s" % [prefix, fresh_meshes.size(), ", ".join(fresh_meshes.slice(0, 10))])
	print("%s_MATERIALS count=%d %s" % [prefix, fresh_materials.size(), ", ".join(fresh_materials.slice(0, 10))])
	# 263: the first ten paths only say what came first in tree order, which is
	# not where the weight is. Count the fresh meshes by the group they live in
	# and the render variants they ask the driver for, so a stall can be owned by
	# a subtree instead of by "the world".
	var by_group := {}
	for path: String in fresh_meshes:
		var parts := path.split("/")
		# 264: five parts, not four. Four stops at the zone's runtime node and
		# pools every station in the zone into one line, which is how 263 could
		# name the zone but not the station.
		var key := "/".join(parts.slice(0, 5)) if parts.size() >= 5 else path
		by_group[key] = int(by_group.get(key, 0)) + 1
	var ranked_groups: Array = []
	for key: String in by_group:
		ranked_groups.append([int(by_group[key]), key])
	ranked_groups.sort_custom(func(a: Array, b: Array) -> bool: return int(a[0]) > int(b[0]))
	var group_text: Array[String] = []
	for i in mini(ranked_groups.size(), 6):
		group_text.append("%s=%d" % [String(ranked_groups[i][1]), int(ranked_groups[i][0])])
	print("%s_BY %s" % [prefix, ", ".join(group_text)])
	var variants := {}
	for path: String in fresh_materials:
		var item := game.get_node_or_null(NodePath(path)) as MeshInstance3D
		if item == null or item.mesh == null or item.mesh.get_surface_count() == 0:
			continue
		var material: Material = item.get_active_material(0)
		var variant := material.get_class() if material != null else "none"
		if material is ShaderMaterial and (material as ShaderMaterial).shader != null:
			variant += ":" + (material as ShaderMaterial).shader.resource_path.get_file()
		elif material is BaseMaterial3D:
			var base := material as BaseMaterial3D
			variant += ":%d:%d:%d:%d:%d" % [base.transparency, base.cull_mode, base.shading_mode,
				int(base.emission_enabled), int(base.albedo_texture != null)]
		# 400: only an ArrayMesh has surface_get_format; primitives keep fmt0
		# (same guard as piece 355 in qa_draw_groups.gd).
		var format: int = 0
		if item.mesh is ArrayMesh and item.mesh.get_surface_count() > 0:
			format = item.mesh.surface_get_format(0)
		variant += ":fmt%d" % format
		variants[variant] = true
	print("%s_VARIANTS count=%d" % [prefix, variants.size()])


func _finish() -> void:
	if finished:
		return
	finished = true
	sampling = false
	_write_trace()
	if png_task >= 0:
		WorkerThreadPool.wait_for_task_completion(png_task)
		png_task = -1
	if focus_window:
		DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_ALWAYS_ON_TOP, false)
	var sorted := frames.duplicate()
	sorted.sort()
	var total := 0.0
	for value in frames:
		total += value
	var mean := total / float(frames.size()) if not frames.is_empty() else 0.0
	var worst: Array[Dictionary] = []
	for i in frames.size():
		worst.append({
			"at": frame_at[i],
			"ms": frames[i] * 1000.0,
			"process_ms": frame_process[i],
			"physics_ms": frame_physics[i],
			"setup_cpu_ms": frame_setup[i],
			"draws": frame_draws[i],
			"stage": _stage_at(frame_at[i]),
			"near": _events_near(frame_at[i]),
		})
	worst.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a.ms) > float(b.ms))
	var max_ms: float = sorted[sorted.size() - 1] * 1000.0 if not sorted.is_empty() else 0.0
	var mean_fps: float = 1.0 / mean if mean > 0.0 else 0.0
	# The playtest gate accepts rare scene-transition hitches; what it forbids is
	# a repeatable cadence. Mean 75 fps and a p95 inside the 45 fps budget stay
	# the pass/fail line. Up to one frame in a thousand may exceed the budget: a
	# full campaign crosses seven zone loads, and counting those isolated spikes
	# as a cadence would fail an otherwise 119 fps route. The worst frames are
	# still reported per stage, and the p95 still proves the sustained cadence.
	var over_budget := 0
	var over_15 := 0
	var over_12 := 0
	for value in frames:
		var ms := value * 1000.0
		if ms > 22.2:
			over_budget += 1
		if ms > 15.0:
			over_15 += 1
		if ms > 12.0:
			over_12 += 1
	var stage_max := {}
	var beat_frames: Array[float] = []
	var beat_over_budget := 0
	for i in frames.size():
		var key := _stage_at(frame_at[i])
		var ms := frames[i] * 1000.0
		stage_max[key] = maxf(float(stage_max.get(key, 0.0)), ms)
		if key in ["golden_bud", "grove_arch", "physical_lesson", "physical_carry", "replay_ring", "practice_carry", "second_pass_ring", "second_pass_bud", "mossy_vines"]:
			beat_frames.append(frames[i])
			if ms > 22.2:
				beat_over_budget += 1
	# Per-beat maxima as a map, which is what the field name has always promised.
	# It shipped as a single float, so a reader looking up `mossy_vines` in it
	# found nothing and could not see where a spike landed.
	var beat_stage_max := {}
	var beat_max := 0.0
	for beat in ["golden_bud", "grove_arch", "physical_lesson", "physical_carry", "replay_ring", "practice_carry", "second_pass_ring", "second_pass_bud", "mossy_vines"]:
		var beat_ms := float(stage_max.get(beat, 0.0))
		beat_stage_max[beat] = beat_ms
		beat_max = maxf(beat_max, beat_ms)
	beat_frames.sort()
	var beat_p95 := _pick(beat_frames, 0.95) * 1000.0 if not beat_frames.is_empty() else 0.0
	# Owner rule: a single one-off hitch is tolerable, a repeatable one is not.
	# p95 alone hid the repeatable golden-bud pair (137/134 ms) because two
	# frames cannot move a p95. Count over-budget frames inside the measured
	# beats as well: two or more at the same beats is a cadence, not a one-off.
	var beat_gate_pass := beat_p95 <= 22.2 and beat_over_budget <= 1
	var over_budget_limit := maxi(3, int(ceil(frames.size() * 0.001)))
	# The handoff used to be gated by nobody: a 14.6 s near-black veil measured
	# in 11.22 never failed a run. These are ceilings, not targets: the veil
	# should be 2.5 s and the whole press-to-control handoff 20 s, but a run that
	# grows past the ceiling fails instead of passing silently.
	var warmup_ms: int = int(game.warmup_ms) if is_instance_valid(game) else -1
	var control_ms: int = int(game.time_to_control_ms) if is_instance_valid(game) else -1
	var handoff_pass := warmup_ms >= 0 and warmup_ms <= WARMUP_BUDGET_MS and control_ms >= 0 and control_ms <= CONTROL_BUDGET_MS
	_check(handoff_pass, "Handoff: veil %d ms (ceiling %d), press to control %d ms (ceiling %d)" % [warmup_ms, WARMUP_BUDGET_MS, control_ms, CONTROL_BUDGET_MS])
	var performance_pass: bool = mean_fps >= 75.0 and _pick(sorted, 0.95) * 1000.0 <= 22.2 and over_budget <= over_budget_limit and beat_gate_pass and handoff_pass
	var report := {
		"version": str(ProjectSettings.get_setting("application/config/version", "")),
		"engine": Engine.get_version_info().string,
		"adapter": RenderingServer.get_video_adapter_name(),
		"vendor": RenderingServer.get_video_adapter_vendor(),
		"phase": phase,
		"window_width": DisplayServer.window_get_size().x,
		"window_height": DisplayServer.window_get_size().y,
		# 258: the window is not the pixels the 3D pass draws. `stretch/mode` is
		# `canvas_items`, so the root viewport is the base 1152x648 canvas and the
		# window is a scale of it. Two window sizes are therefore not two render
		# sizes, and a veil number without this pair beside it cannot be blamed on
		# resolution.
		"render_width": int(get_tree().root.get_visible_rect().size.x),
		"render_height": int(get_tree().root.get_visible_rect().size.y),
		"mode": "windowed" if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_WINDOWED else str(DisplayServer.window_get_mode()),
		# 259: a frame budget taken in a background window is not the child's
		# budget, so every report says whether this run held the foreground.
		"focus_window": focus_window,
		"vsync_mode": DisplayServer.window_get_vsync_mode(),
		"engine_max_fps": Engine.max_fps,
		"route_complete": route_complete,
		"checks": checks,
		"check_results": check_results,
		"failures": failures,
		"soft_locks": soft_locks,
		"turn_injections": turn_injections,
		"pitch_injections": pitch_injections,
		"look_fallbacks": look_fallbacks,
		"pitch_ceilings": pitch_ceilings,
		"move_fallbacks": move_fallbacks,
		"teleports": teleports,
		"play_pressed": play_pressed,
		"cold_open_lines": cold_open_lines,
		"cold_open_cues": cold_open_cues,
		"opening_lines": opening_lines,
		"lesson_id": lesson_id,
		"lesson_first_solved": lesson_first_solved,
		"practice_started": lesson_practice_started,
		"practice_solved": lesson_practice_solved,
		"practice_reward_unchanged": lesson_reward_unchanged,
		"save_loaded": save_loaded,
		"reload_solved": reload_solved,
		"second_pass": {
			"bud_visited": second_bud_visited,
			"ring_visited": second_ring_visited,
			"practice_started": second_practice_started,
		},
		"reload_transition_ms": reload_transition_ms,
		"reward_counts": report_reward_counts,
		"route_details": route_details,
		"stages": stages,
		"voice_events": events.filter(func(event: Dictionary) -> bool: return event.kind == "voice"),
		"save_events": events.filter(func(event: Dictionary) -> bool: return event.kind == "save"),
		"caption_events": events.filter(func(event: Dictionary) -> bool: return event.kind == "caption"),
		"frames": frames.size(),
		"seconds": frame_at[frame_at.size() - 1] if not frame_at.is_empty() else 0.0,
		"fps_mean": mean_fps,
		"frame_ms_mean": mean * 1000.0,
		"frame_ms_median": _pick(sorted, 0.50) * 1000.0,
		"frame_ms_p95": _pick(sorted, 0.95) * 1000.0,
		"frame_ms_p99": _pick(sorted, 0.99) * 1000.0,
		"frame_ms_max": max_ms,
		"frames_over_budget": over_budget,
		"frames_over_15ms": over_15,
		"frames_over_12ms": over_12,
		"stage_max_ms": stage_max,
		"beat_stage_max_ms": beat_stage_max,
		"beat_max_ms": beat_max,
		"cache": game.qa_cache if is_instance_valid(game) else {},
		"warmup_ms": warmup_ms,
		"time_to_control_ms": control_ms,
		"warmup_budget_ms": WARMUP_BUDGET_MS,
		"control_budget_ms": CONTROL_BUDGET_MS,
		"handoff_pass": handoff_pass,
		"beat_p95_ms": beat_p95,
		"beat_frames_over_budget": beat_over_budget,
		"beat_repeat_spikes": beat_over_budget > 1,
		"beat_gate_pass": beat_gate_pass,
		"worst_fps": 1000.0 / max_ms if max_ms > 0.0 else 0.0,
		"performance_pass": performance_pass,
		"frame_ms_worst": worst.slice(0, mini(12, worst.size())),
		"draw_calls_mean": _mean(frame_draws),
		"draw_calls_max": _max(frame_draws),
		"process_ms_mean": _mean(frame_process),
		"physics_ms_mean": _mean(frame_physics),
		"memory_static_bytes": OS.get_static_memory_usage(),
		"video_memory_bytes": Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED),
		"node_count": Performance.get_monitor(Performance.OBJECT_NODE_COUNT),
		"data_root": StoragePaths.root(),
	}
	DirAccess.make_dir_recursive_absolute(out_dir)
	var path := out_dir.path_join(report_file)
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify(report, "  "))
		file.close()
	print("ROUTE_REPORT: %s" % JSON.stringify(report))
	print("ROUTE_REPORT: report written to %s" % path)
	get_tree().quit(0 if route_complete and failures == 0 and soft_locks == 0 and (performance_pass or not performance_gate) else 1)


func _stage_at(at: float) -> String:
	var name := "boot"
	for row: Dictionary in stages:
		if float(row.get("at", 0.0)) <= at:
			name = str(row.get("stage", name))
	return name


func _events_near(at: float) -> Array:
	var near: Array = []
	for event: Dictionary in events:
		if absf(float(event.get("at", -100.0)) - at) <= 0.45:
			near.append(event)
			if near.size() >= 4:
				break
	return near


func _pick(sorted: Array[float], fraction: float) -> float:
	if sorted.is_empty():
		return 0.0
	var index := clampi(int(round(fraction * float(sorted.size() - 1))), 0, sorted.size() - 1)
	return sorted[index]


func _mean(values: Array[float]) -> float:
	if values.is_empty():
		return 0.0
	var total := 0.0
	for value in values:
		total += value
	return total / float(values.size())


func _max(values: Array[float]) -> float:
	var best := 0.0
	for value in values:
		best = maxf(best, value)
	return best


func _frames(count: int) -> void:
	for i in count:
		await get_tree().physics_frame


func _seconds(amount: float) -> void:
	var target := Time.get_ticks_msec() + int(amount * 1000.0)
	while Time.get_ticks_msec() < target:
		await get_tree().physics_frame


func _key(code: Key, pressed: bool) -> void:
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


func _mouse_move(dx: float, dy: float) -> void:
	var event := InputEventMouseMotion.new()
	event.relative = Vector2(dx, dy)
	event.position = Vector2(get_tree().root.size) * 0.5
	Input.parse_input_event(event)
	Input.flush_buffered_events()


func _yaw_to(target: Vector3) -> float:
	var to := target - explorer.global_position
	return atan2(-to.x, -to.z)


## The window's stretch scale: Godot divides an injected pixel's motion by this
## before `Explorer._input` sees it, so one pixel turns the canvas gain over this
## number, not the canvas gain itself (piece 250).
func _window_scale() -> float:
	var canvas := float(get_tree().root.get_visible_rect().size.x)
	return maxf(float(DisplayServer.window_get_size().x) / maxf(canvas, 1.0), 0.0001)


func _turn_to(target: Vector3, tolerance := 0.06) -> void:
	explorer.qa_look_input = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var want := _yaw_to(target)
	for i in 16:
		var diff := wrapf(want - explorer.rotation.y, -PI, PI)
		if absf(diff) <= tolerance:
			return
		turn_injections += 1
		var before_yaw := explorer.rotation.y
		var px := -diff / maxf(look_gain, 0.0001)
		_mouse_move(px, 0.0)
		await get_tree().physics_frame
		var turned := wrapf(explorer.rotation.y - before_yaw, -PI, PI)
		if look_px_logged < 3:
			look_px_logged += 1
			print("FIRSTFIVE LOOK_TURN px=%.2f expect=%.6f measured=%.6f window_scale=%.4f" % [
				px, diff, turned, look_scale,
			])
		if is_equal_approx(explorer.rotation.y, before_yaw):
			look_fallbacks += 1
			break


func _pitch_to(target: Vector3) -> void:
	explorer.qa_look_input = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	# Aim from the eye the aim ray uses: the head in third person, not the chase
	# camera four metres behind it. A pitch taken from the camera is much
	# shallower than the ray's, so the probe under-aimed every high target and
	# only freed the First Spark before by accident, when the pitch pinned at the
	# view's limit sat close to the real angle (piece 250).
	var eye: Vector3 = explorer.global_position + Vector3(0, 1.45, 0) if explorer.third_person else explorer.camera.global_position
	var to := target - eye
	var want := atan2(to.y, Vector2(to.x, to.z).length())
	var moved := false
	for i in 16:
		# `look_pitch` is the pitch the look input writes and the aim ray reads.
		# `camera.rotation.x` is the chase camera's own angle: it saturates, so a
		# loop watching it drove `look_pitch` to its limit and then could never
		# correct, and every later pitch in the route inherited the pinned value
		# (piece 250). One wrong quantity produced the whole fallback count.
		var diff := want - explorer.look_pitch
		if absf(diff) <= 0.03:
			return
		pitch_injections += 1
		var before_pitch: float = explorer.look_pitch
		var px := -diff / maxf(look_gain, 0.0001)
		_mouse_move(0.0, px)
		await get_tree().physics_frame
		var now_pitch: float = explorer.look_pitch
		if look_px_logged < 3:
			look_px_logged += 1
			print("FIRSTFIVE LOOK_PITCH px=%.2f expect=%.6f measured=%.6f camera=%.4f window_scale=%.4f" % [
				px, diff, now_pitch - before_pitch, explorer.camera.rotation.x, look_scale,
			])
		if not is_equal_approx(now_pitch, before_pitch):
			moved = true
			continue
		# The chase camera and the aim ray both clamp the pitch to what the view
		# can show (`explorer.gd` clamps `look_pitch` before the chase offset and
		# before the aim ray). A view that answered an earlier injection and now
		# stops has reached that ceiling: the ask is out of reach, the input path
		# is alive, and the child walks on. That is not a fallback (piece 250).
		if moved and explorer.active and absf(want) > absf(now_pitch):
			pitch_ceilings += 1
			if pitch_ceilings <= 3:
				print("FIRSTFIVE PITCH_CEILING at=%.4f want=%.4f stage=%s" % [
					now_pitch, want, current_stage,
				])
		else:
			look_fallbacks += 1
		break


func _walk_to(target: Vector3, tolerance := 1.1, max_seconds := 24.0) -> bool:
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
		if not Input.is_action_pressed("forward"):
			move_fallbacks += 1
		var flat := target - explorer.global_position
		flat.y = 0.0
		if flat.length() <= tolerance:
			break
		await _turn_to(explorer.global_position + flat, 0.10)
		await get_tree().physics_frame
		t += 2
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
			if dodges % 4 == 0:
				_key(KEY_S, true)
				await _frames(28)
				_key(KEY_S, false)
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
			await get_tree().physics_frame
	_key(KEY_W, false)
	Input.action_release("forward")
	await _frames(6)
	var end := target - explorer.global_position
	end.y = 0.0
	return end.length() <= tolerance


## 683: prints where the child stopped beside the carry hollow, the hollow's
## flat distance and the deposit reach the game uses (lesson_station.gd
## _tick_carry: reach 1.35 m). Diagnostic only; changes nothing.
func _report_hollow(tag: String, lesson: LessonStation, index: int) -> void:
	var at := explorer.global_position
	var hollow := lesson.fixture.global_position
	var flat := Vector2(at.x - hollow.x, at.z - hollow.z).length()
	var stone := hollow
	if index >= 0 and index < lesson.item_nodes.size():
		stone = lesson.item_nodes[index].global_position
	var gap := Vector2(stone.x - hollow.x, stone.z - hollow.z).length()
	var reach := "1.35"
	var consts: Dictionary = (LessonStation as Script).get_script_constant_map()
	if consts.has("DEPOSIT_REACH"):
		reach = "%.2f" % float(consts["DEPOSIT_REACH"])
	print("ROUTE_HOLLOW step=%s dist=%.3f dy=%.2f reach=%s answer=%d carrying=%d solved=%s practice=%s child=(%.2f, %.2f) hollow=(%.2f, %.2f) stone=(%.2f, %.2f) hollow_to_stone=%.2f lesson=%s" % [tag, flat, absf(at.y - hollow.y), reach, index, lesson.carrying, str(lesson.solved), str(lesson.practice), at.x, at.z, hollow.x, hollow.z, stone.x, stone.z, gap, lesson_id])


func _walk_checked(target: Vector3, tolerance: float, max_seconds: float, label: String) -> bool:
	var arrived := await _walk_to(target, tolerance, max_seconds)
	_check(arrived, label)
	if not arrived:
		soft_locks += 1
	return arrived


func _jump() -> void:
	_key(KEY_SPACE, true)
	await _frames(4)
	_key(KEY_SPACE, false)
	await _frames(2)


func _zap_at(point: Vector3) -> void:
	# Prove the ordinary look-then-zap path: injected mouse motion through
	# Explorer._look, then the E action.
	for attempt in 3:
		await _turn_to(point, 0.02)
		await _pitch_to(point)
		var forward := -explorer.camera.global_transform.basis.z
		var want := (point - explorer.camera.global_position).normalized()
		if forward.dot(want) > 0.995:
			break
		await _frames(2)
	await _frames(2)
	_key(KEY_E, true)
	await _frames(3)
	_key(KEY_E, false)
	await _frames(16)


func _ground_at(x: float, z: float) -> Vector3:
	return Vector3(x, game.world.height_at(x, z), z)


func _check(result: bool, message: String) -> void:
	checks += 1
	check_results.append({"name": message, "result": result})
	if result:
		print("PASS: ", message)
	else:
		failures += 1
		print("FAIL: ", message)
