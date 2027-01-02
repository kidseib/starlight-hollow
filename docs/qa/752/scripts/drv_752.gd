extends SceneTree
## Piece 752: parent driver for the hard-kill save tests. Headless.
##
##   kill    : for each kill point, spawn the game child (qa_752.gd seat), kill
##             it right after the seat / mid-delay / before the write / after
##             the write, read the disk, then boot the real game again and
##             report what it loaded and how the Grove stand came back.
##   corrupt : spawn a writer child (wri_752.gd) that writes the save in a loop;
##             kill it while the slot's temp file exists (inside the write);
##             read the disk, then boot the real game and show what it loads
##             and that it does not crash.
##
## Usage: Godot --headless --path godot --script res://tools/qa/drv_752.gd -- \
##          --qa-752-drv=<kill|corrupt> --qa-752-tag=<tag> --qa-752-root=<user://dir>

var tag := ""
var mode := ""
var root_dir := ""
var projects := ""
var shots := "user://qa752-shots"
var _catalog: AdventureContent = null


func _initialize() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--qa-752-drv="):
			mode = arg.get_slice("=", 1)
		elif arg.begins_with("--qa-752-tag="):
			tag = arg.get_slice("=", 1)
		elif arg.begins_with("--qa-752-root="):
			root_dir = arg.get_slice("=", 1)
	projects = ProjectSettings.globalize_path("res://")
	DirAccess.make_dir_recursive_absolute(root_dir)
	call_deferred("_run")


func _run() -> void:
	print("DRV752 tag=%s mode=%s root=%s" % [tag, mode, ProjectSettings.globalize_path(root_dir)])
	if mode == "kill":
		_run_kill()
	elif mode == "corrupt":
		_run_corrupt()
	quit(0)


func _child_env(base: String) -> void:
	OS.set_environment("STARLIGHT_QA_SAVE_BASE", base)
	OS.set_environment("STARLIGHT_QA_KEEP_SAVE", "1")


func _spawn(script: String, base: String, extra: Array) -> int:
	_child_env(base)
	var args: Array = ["--headless", "--audio-driver", "Dummy", "--qa-no-focus-pause", "--path", projects, "--script", script, "--"]
	args.append_array(extra)
	var pid := OS.create_process(OS.get_executable_path(), args)
	OS.set_environment("STARLIGHT_QA_SAVE_BASE", "")
	return pid


func _wait_exit(pid: int, max_ms: int) -> int:
	var until := Time.get_ticks_msec() + max_ms
	while OS.is_process_running(pid) and Time.get_ticks_msec() < until:
		OS.delay_usec(500)
	if OS.is_process_running(pid):
		OS.kill(pid)
		var stop := Time.get_ticks_msec() + 5000
		while OS.is_process_running(pid) and Time.get_ticks_msec() < stop:
			OS.delay_usec(500)
		return -1
	return OS.get_process_exit_code(pid)


func _clean(base: String) -> void:
	for suffix in ["-0.json", "-1.json", "-0.json.tmp", "-1.json.tmp", "-seat.jsonl", "-752.child", "-752.boot", ".wlog"]:
		DirAccess.remove_absolute(base + suffix)


func _kv(path: String) -> Dictionary:
	var out := {}
	for line in FileAccess.get_file_as_string(path).split("\n", false):
		var kv := line.split("=", true, 1)
		if kv.size() == 2:
			out[kv[0]] = kv[1]
	return out


func _disk(base: String) -> Dictionary:
	var out := {"slots": [], "tmp": [], "journal": "none"}
	for slot in 2:
		var p := "%s-%d.json" % [base, slot]
		var raw := FileAccess.get_file_as_string(p)
		if raw.is_empty():
			out.slots.append("%d:absent" % slot)
			continue
		var parser := JSON.new()
		if parser.parse(raw) != OK or not parser.data is Dictionary:
			out.slots.append("%d:INVALID(%dB)" % [slot, raw.length()])
			continue
		var d: Dictionary = parser.data
		var story: Variant = d.get("story", [])
		out.slots.append("%d:rev=%d,ver=%s,story=%d,roll=%s" % [slot, int(d.get("revision", -1)), str(d.get("version")),
			(story as Array).size() if story is Array else -1, str(story is Array and "roll-grove" in story)])
	for slot in 2:
		var t := "%s-%d.json.tmp" % [base, slot]
		if FileAccess.file_exists(t):
			out.tmp.append("%d:%dB" % [slot, FileAccess.get_file_as_bytes(t).size()])
	var j := base + "-seat.jsonl"
	if FileAccess.file_exists(j):
		var jraw := FileAccess.get_file_as_string(j)
		var ok_lines := 0
		var bad := 0
		var ids: Array = []
		for line in jraw.split("\n", false):
			var parser := JSON.new()
			if parser.parse(line) == OK and parser.data is Dictionary and parser.data.get("version") == 1:
				ok_lines += 1
				ids.append(str(parser.data.get("story")))
			else:
				bad += 1
		out.journal = "yes,%dB,lines=%d,ok=%d,bad=%d,ids=%s" % [jraw.length(), jraw.split("\n", false).size(), ok_lines, bad, str(ids)]
	return out


func _fmt(disk: Dictionary) -> String:
	return "slots=[%s] tmp=[%s] journal=[%s]" % [", ".join(disk.slots), ", ".join(disk.tmp), disk.journal]


## A fresh read of the save files in this process (no game boot): what the
## next run loads from disk before anything writes.
func _fresh_load(base: String) -> String:
	if _catalog == null:
		_catalog = AdventureContent.new()
	var save := AdventureSave.new(_catalog, base)
	return "checkpoint=%d story=%d roll=%s solved=%d stars=%d" % [save.checkpoint, save.story.size(),
		str(save.story.has("roll-grove")), save.solved.size(), save.stars.size()]


func _boot_read(base: String) -> Dictionary:
	_child_env(base)
	var args: Array = ["--headless", "--audio-driver", "Dummy", "--qa-no-focus-pause", "--path", projects,
		"--script", "res://tools/qa/qa_752.gd", "--", "--qa-752-child=read", shots]
	var out: Array = []
	var code := OS.execute(OS.get_executable_path(), args, out, true)
	OS.set_environment("STARLIGHT_QA_SAVE_BASE", "")
	var load_line := ""
	var boot := ""
	var qa := ""
	var script_errors := 0
	for chunk in out:
		for line in str(chunk).split("\n"):
			var l := line.strip_edges()
			if l.begins_with("LOAD752"):
				load_line = l
			elif l.begins_with("BOOT752"):
				boot = l
			elif l.begins_with("QA qa_752"):
				qa = l
			elif l.find("SCRIPT ERROR") >= 0:
				script_errors += 1
	return {"code": code, "load": load_line, "boot": boot, "qa": qa, "script_errors": script_errors}


func _run_kill() -> void:
	var points := [["right_after_sit", 0], ["mid_delay", 750], ["before_write", 1450], ["after_write", 1750]]
	for p in points:
		var point: String = p[0]
		var base: String = root_dir.path_join(point).path_join("progress")
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(base.get_base_dir()))
		_clean(base)
		var child := base + "-752.child"
		var pid := _spawn("res://tools/qa/qa_752.gd", base, ["--qa-752-child=seat", shots])
		var until := Time.get_ticks_msec() + 90000
		while pid > 0 and OS.is_process_running(pid) and not FileAccess.file_exists(child) and Time.get_ticks_msec() < until:
			OS.delay_usec(200)
		if pid <= 0 or not OS.is_process_running(pid) or not FileAccess.file_exists(child):
			if pid > 0 and OS.is_process_running(pid):
				OS.kill(pid)
				_wait_exit(pid, 5000)
			print("KILL752 tag=%s point=%s result=CHILD_DID_NOT_SEAT exit=%s" % [tag, point, str(OS.get_process_exit_code(pid) if pid > 0 else -1)])
			continue
		var side := _kv(child)
		var seat_done := float(side.get("seat_done_unix", "0"))
		# Both processes read the system wall clock, so the delay after the
		# seat is the same clock in the child and in the driver.
		while Time.get_unix_time_from_system() < seat_done + float(p[1]) / 1000.0:
			OS.delay_usec(200)
		OS.kill(pid)
		var kill_after := int(round((Time.get_unix_time_from_system() - seat_done) * 1000.0))
		_wait_exit(pid, 5000)
		print("KILL752 tag=%s point=%s planned_ms=%d seat_call_ms=%s kill_after_seat_ms=%d seat_flag_memory=%s pending_at_seat=%s journal_at_seat=%s journal_at_seat_text=[%s]" % [
			tag, point, int(p[1]), side.get("seat_call_ms", "?"), kill_after,
			side.get("flag_memory", "?"), side.get("pending", "?"), side.get("journal_exists", "?"), side.get("journal_text", "?")])
		print("KILL752 tag=%s point=%s disk_after_kill=%s fresh_load=[%s]" % [tag, point, _fmt(_disk(base)), _fresh_load(base)])
		var boot := _boot_read(base)
		print("KILL752 tag=%s point=%s next_boot_exit=%d load=[%s] boot=[%s] qa=[%s] script_errors=%d" % [
			tag, point, int(boot.code), boot.load, boot.boot, boot.qa, int(boot.script_errors)])
		_clean(base)


func _run_corrupt() -> void:
	for run in 8:
		var base: String = root_dir.path_join("write-%d" % run).path_join("progress")
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(base.get_base_dir()))
		_clean(base)
		var wlog := base + ".wlog"
		var pid := _spawn("res://tools/qa/wri_752.gd", base, ["--qa-752-writer=" + base, "--qa-752-log=" + wlog])
		var until := Time.get_ticks_msec() + 20000
		while OS.is_process_running(pid) and (not FileAccess.file_exists(wlog) or FileAccess.get_file_as_string(wlog).find("done") < 0) and Time.get_ticks_msec() < until:
			OS.delay_usec(200)
		var caught := false
		var t0 := Time.get_ticks_msec()
		while OS.is_process_running(pid) and not caught and Time.get_ticks_msec() - t0 < 20000:
			if FileAccess.file_exists(base + "-0.json.tmp") or FileAccess.file_exists(base + "-1.json.tmp"):
				OS.kill(pid)
				caught = true
			else:
				OS.delay_usec(100)
		if not caught and OS.is_process_running(pid):
			OS.kill(pid)
		_wait_exit(pid, 5000)
		var last_done := ""
		for line in FileAccess.get_file_as_string(wlog).split("\n", false):
			if line.begins_with("done"):
				last_done = line
		print("CORRUPT752 tag=%s run=%d saw_tmp_before_kill=%s last_done=[%s] disk=%s fresh_load=[%s]" % [tag, run, str(caught), last_done, _fmt(_disk(base)), _fresh_load(base)])
		var boot := _boot_read(base)
		print("CORRUPT752 tag=%s run=%d next_boot_exit=%d load=[%s] boot=[%s] qa=[%s] script_errors=%d" % [
			tag, run, int(boot.code), boot.load, boot.boot, boot.qa, int(boot.script_errors)])
		_clean(base)
