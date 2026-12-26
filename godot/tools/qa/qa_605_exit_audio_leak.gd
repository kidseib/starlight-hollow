extends SceneTree

## 605: the intermittent `ObjectDB instances were leaked at exit` warning (six
## audio objects: sound.eater, sound.music, sound.ambient and their playbacks).
##
## The guard boots the real Meadow headless N times in a row, each run a
## separate process. The child closes the way a player's window close does:
## `NOTIFICATION_WM_CLOSE_REQUEST` to the game, then a fallback quit 2.5 s later
## so the same child still ends on a tree where the close handler does not quit.
## Before 605 that fallback quit leaves the three beds playing and the engine
## prints the warning (exit race in 4.7.2, piece 604). After 605 the game's close
## path stops the beds, lets one mix step pass and quits, and the warning is gone.
##
## The parent merges the child's stderr into the captured output (OS.execute
## read_stderr), looks for `ObjectDB instances were leaked at exit`, and prints
## per run: exit code, leak=true/false, bytes of the warning block, the warning
## line and the following `at: cleanup` line, and the run time.
##
##   qa.ps1 -Out build/qa/<fresh-dir> -Scenario tools/qa/qa_605_exit_audio_leak.gd
##   run_suite.sh entry `exit_audio` (headless, default 12 runs)
##
## Runs override: env STARLIGHT_Q605_RUNS (e.g. 30). Child mode is selected by
## env STARLIGHT_Q605_CHILD=1 and is never set in the parent's own environment.

const MARKER := "ObjectDB instances were leaked at exit"
const DEFAULT_RUNS := 12

var checks := 0
var failures := 0
var started_msec := 0


func _initialize() -> void:
	started_msec = Time.get_ticks_msec()
	if OS.get_environment("STARLIGHT_Q605_CHILD") == "1":
		call_deferred("_child")
	else:
		call_deferred("_parent")


func _check(ok: bool, message: String) -> void:
	checks += 1
	if ok:
		print("PASS: ", message)
	else:
		failures += 1
		print("FAIL: ", message)


# --- child: one boot of the real game, closed like a window close -----------


func _child() -> void:
	var game: Node = load("res://world/meadow.tscn").instantiate()
	game.save_base = "user://q605-child-%d-%d" % [Time.get_unix_time_from_system(), Time.get_ticks_usec() % 100000]
	root.add_child(game)
	await create_timer(2.0).timeout
	var beds := 0
	if is_instance_valid(game.sound):
		for player: AudioStreamPlayer in [game.sound.music, game.sound.ambient, game.sound.eater]:
			if is_instance_valid(player) and player.playing:
				beds += 1
	print("Q605_CHILD booted beds_playing=%d" % beds)
	game.notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
	# Fallback: on a tree whose close handler does not quit, the child still
	# ends here with the beds playing, which is the old quit path.
	await create_timer(2.5).timeout
	print("Q605_CHILD fallback_quit")
	quit(0)


# --- parent: N child boots, stderr captured, leak counted -------------------


func _parent() -> void:
	var runs := DEFAULT_RUNS
	var env_runs := OS.get_environment("STARLIGHT_Q605_RUNS")
	if env_runs.is_valid_int() and int(env_runs) > 0:
		runs = int(env_runs)
	var engine := OS.get_executable_path()
	var project := ProjectSettings.globalize_path("res://")
	var args := [
		"--headless", "--audio-driver", "Dummy", "--path", project,
		"--script", "res://tools/qa/qa_605_exit_audio_leak.gd",
	]
	OS.set_environment("STARLIGHT_Q605_CHILD", "1")
	var leaks := 0
	var booted := 0
	var clean_exits := 0
	var run_ms: Array[int] = []
	var results: Array[String] = []
	for i in runs:
		var output: Array = []
		var t0 := Time.get_ticks_msec()
		var code := OS.execute(engine, args, output, true)
		var ms := Time.get_ticks_msec() - t0
		run_ms.append(ms)
		var text := "\n".join(PackedStringArray(output))
		var saw_boot := text.contains("Q605_CHILD booted beds_playing=3")
		if saw_boot:
			booted += 1
		if code == 0:
			clean_exits += 1
		var leak_lines := text.split("\n")
		var warning := ""
		var at_line := ""
		var leak := false
		for li in leak_lines.size():
			if leak_lines[li].contains(MARKER):
				leak = true
				# Keep the raw line text (minus the trailing CR) so the byte count
				# is the warning block as the engine printed it, indent included.
				warning = leak_lines[li].trim_suffix("\r")
				if li + 1 < leak_lines.size():
					at_line = leak_lines[li + 1].trim_suffix("\r")
				break
		var bytes := 0
		if leak:
			leaks += 1
			bytes = (warning + "\r\n" + at_line + "\r\n").to_utf8_buffer().size()
		var line := "Q605 run=%d exit=%d leak=%s bytes=%d ms=%d" % [i + 1, code, str(leak), bytes, ms]
		if leak:
			line += " warning=[%s] at=[%s]" % [warning.strip_edges(), at_line.strip_edges()]
		results.append(line)
		print(line)
	OS.set_environment("STARLIGHT_Q605_CHILD", "0")
	var sorted_ms := run_ms.duplicate()
	sorted_ms.sort()
	var median: int = int(sorted_ms[sorted_ms.size() / 2]) if not sorted_ms.is_empty() else 0
	print("Q605_SUMMARY runs=%d leaks=%d booted=%d clean_exits=%d median_ms=%d" % [
		runs, leaks, booted, clean_exits, median,
	])
	_check(booted == runs, "every boot run reached the game with all three audio beds playing (%d of %d)" % [booted, runs])
	_check(clean_exits == runs, "every boot run exited 0 (%d of %d)" % [clean_exits, runs])
	_check(leaks == 0, "no boot run printed the exit audio leak warning (%d of %d leaked)" % [leaks, runs])
	# Same child shape as the other probes: a QA summary line with a failure count.
	print("QA qa_605_exit_audio_leak: %d check(s), %d failure(s), %d s" % [
		checks, failures, roundi((Time.get_ticks_msec() - started_msec) / 1000.0),
	])
	quit(1 if failures else 0)
