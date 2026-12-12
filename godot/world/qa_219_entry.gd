extends Node

## Piece 219: what a child feels when the Words zone loads, measured inside the
## exported game, not in the editor.
##
##   StarlightHollow.exe --qa-219-entry --qa-out=<folder> --data-root=<folder>
##       --resolution 1920x1050 --audio-driver Dummy --qa-no-focus-pause
##       [--qa-tag=cold] [--qa-rounds=2]
##
## With `STARLIGHT_QA_ENTRY_LOG=1` every frame of every entry is written to
## `entry-<tag>.csv`: its own delta in ms, the wall-clock offset from that
## entry's travel call, the frame's draw calls and whether the child had control.
## Without the variable nothing is written and only the summary lines print.
##
## An entry is the call a portal makes: `game._travel("words")` on a fresh save.
## Round 2 goes home to the Meadow and enters again, so a cold first entry can be
## read beside one whose shaders and meshes are already paid for.
##
## The wall-clock offset of the first recorded frame is the freeze: the main loop
## stops while the island builds and its view is drawn the first time, so no
## `_process` runs and no engine delta can hold it. That is why the table records
## both `t_ms` (measured) and `dt_ms` (the engine's own delta, which is small even
## when the loop was blocked).
##
## `world/` is used, not `tools/`, because the export preset excludes tools/*
## and tests/*.

const TAIL_FRAMES := 120

var game: Node
var out_dir := ""
var tag := "entry"
var log_on := false
var rounds := 1
var round := 0
var via := "direct"
var target := "words"

var recording := false
var frame := 0
var t0_usec := 0
var rows := PackedStringArray()
var first_frame_ms := -1.0
var worst_ms := 0.0
var over45 := 0
var over100 := 0
var run_ms := 0.0
var longest_run_ms := 0.0
var tail := 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for arg in OS.get_cmdline_args():
		if arg.begins_with("--qa-out="):
			out_dir = arg.get_slice("=", 1)
		if arg.begins_with("--qa-tag="):
			tag = arg.get_slice("=", 1)
		if arg.begins_with("--qa-rounds="):
			rounds = int(arg.get_slice("=", 1))
		if arg.begins_with("--qa-via="):
			via = arg.get_slice("=", 1)
		if arg.begins_with("--qa-zone="):
			target = arg.get_slice("=", 1)
	log_on = OS.get_environment("STARLIGHT_QA_ENTRY_LOG") == "1"
	# A watchdog: a stuck run must not hold a window open forever.
	get_tree().create_timer(240.0).timeout.connect(func() -> void:
		print("ENTRY219 ok=false reason=watchdog")
		get_tree().quit(9)
	)
	await get_tree().create_timer(0.8).timeout
	_run()


func _process(delta: float) -> void:
	if not recording:
		return
	var dt := delta * 1000.0
	var t_ms := (Time.get_ticks_usec() - t0_usec) / 1000.0
	var active: bool = is_instance_valid(game) and is_instance_valid(game.explorer) and game.explorer.active
	frame += 1
	if first_frame_ms < 0.0:
		first_frame_ms = t_ms
	if dt > worst_ms:
		worst_ms = dt
	if dt > 45.0:
		over45 += 1
		run_ms += dt
		if run_ms > longest_run_ms:
			longest_run_ms = run_ms
		if dt > 100.0:
			over100 += 1
	else:
		run_ms = 0.0
	if log_on:
		var draws := int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
		rows.append("%d,%.3f,%.3f,%d,%d" % [frame, t_ms, dt, draws, 1 if active else 0])
	tail += 1
	if tail >= TAIL_FRAMES:
		recording = false


func _seconds(value: float) -> void:
	await get_tree().create_timer(value).timeout


func _measure(label: String) -> void:
	round += 1
	frame = 0
	t0_usec = Time.get_ticks_usec()
	first_frame_ms = -1.0
	worst_ms = 0.0
	over45 = 0
	over100 = 0
	run_ms = 0.0
	longest_run_ms = 0.0
	tail = 0
	rows = PackedStringArray()
	recording = true
	# `direct` calls the island build the way a probe does; `portal` uses the
	# call a child's walk into the arch makes, veil and all.
	if via == "portal":
		game._request_travel(target)
	else:
		game._travel(target)
	var build_ms := (Time.get_ticks_usec() - t0_usec) / 1000.0
	var wait_until := Time.get_ticks_msec() + 30000
	while recording and Time.get_ticks_msec() < wait_until:
		await get_tree().process_frame
	var total_ms := (Time.get_ticks_usec() - t0_usec) / 1000.0
	print("ENTRY219 round=%d label=%s zone=%s asked=%s build_ms=%.1f first_frame_ms=%.1f worst_ms=%.1f over45=%d over100=%d frozen_ms=%.1f frames=%d total_ms=%.1f" % [
		round, label, str(game.island.id), target, build_ms, first_frame_ms, worst_ms, over45, over100,
		longest_run_ms, frame, total_ms])
	if log_on:
		var path := out_dir.path_join("entry-%s-r%d.csv" % [tag, round])
		var f := FileAccess.open(path, FileAccess.WRITE)
		if f:
			f.store_line("frame,t_ms,dt_ms,draws,active")
			for row in rows:
				f.store_line(row)
			f.close()
			print("ENTRY219 csv=%s rows=%d" % [path, rows.size()])
		else:
			print("ENTRY219 csv_failed=%s" % path)


func _run() -> void:
	game = get_parent()
	if not is_instance_valid(game):
		print("ENTRY219 ok=false reason=no_game")
		get_tree().quit(1)
		return
	if is_instance_valid(game.cinematic) and game.cinematic.playing:
		game.cinematic.finish()
	await _seconds(0.8)
	if game.has_method("_begin_play"):
		game._begin_play()
	var deadline := Time.get_ticks_msec() + 60000
	while is_instance_valid(game.explorer) and not game.explorer.active and Time.get_ticks_msec() < deadline:
		await get_tree().process_frame
	if not (is_instance_valid(game.explorer) and game.explorer.active):
		print("ENTRY219 ok=false reason=no_control_at_boot")
		get_tree().quit(2)
		return
	await _seconds(2.0)
	var warm: bool = OS.get_environment("STARLIGHT_QA_NO_FAR_WARM") != "1"
	print("ENTRY219 start=%s zone=%s warm=%s log=%s rounds=%d" % [
		str(game.explorer.position.snapped(Vector3.ONE * 0.1)), str(game.island.id), str(warm), str(log_on), rounds])
	for i in rounds:
		await _measure("r%d" % (i + 1))
		if i + 1 < rounds:
			await _seconds(1.0)
			game._travel("meadow")
			await _seconds(1.0)
	print("ENTRY219 ok=true")
	get_tree().quit(0)
