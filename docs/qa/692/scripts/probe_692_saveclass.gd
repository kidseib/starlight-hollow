extends SceneTree

## Piece 692 audit probe (read-only): AdventureSave.write_delayed / write()
## semantics on the real AdventureSave class, no game scene.
## Cases: delayed write lands; plain write cancels a pending delayed write;
## two delayed writes collapse to one write; the file on disk is always valid
## JSON and no .tmp is left behind.
## Usage: --path godot --script <abs path>/probe_692_saveclass.gd -- <out dir>
## Prints QA692 lines.

var base := ""
var failures := 0
var checks := 0


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var dir := args[0] if args.size() > 0 else ProjectSettings.globalize_path("res://build/qa/692-class")
	DirAccess.make_dir_recursive_absolute(dir)
	base = dir.path_join("sc")
	_cleanup()
	_run.call_deferred()


func _cleanup() -> void:
	for slot in 2:
		for suffix in ["", ".tmp"]:
			DirAccess.remove_absolute("%s-%d.json%s" % [base, slot, suffix])


func _check(ok: bool, msg: String) -> void:
	checks += 1
	if not ok:
		failures += 1
	print("%s: %s" % ["PASS" if ok else "FAIL", msg])


func _disk() -> Dictionary:
	var best_rev := -1
	var best: Variant = null
	var valid := 0
	var tmp := 0
	var raw_slots := 0
	for slot in 2:
		var p := "%s-%d.json" % [base, slot]
		if FileAccess.file_exists(p + ".tmp"):
			tmp += 1
		var raw := FileAccess.get_file_as_string(p)
		if raw.is_empty():
			continue
		raw_slots += 1
		var parser := JSON.new()
		if parser.parse(raw) != OK:
			continue
		valid += 1
		if parser.data is Dictionary and int(parser.data.get("revision", -1)) > best_rev:
			best_rev = int(parser.data.revision)
			best = parser.data
	var flag := false
	if best != null:
		var story: Variant = best.get("story", [])
		flag = story is Array and "roll-grove" in story
	return {"rev": best_rev, "flag": flag, "valid": valid, "tmp": tmp, "slots": raw_slots}


func _wait(seconds: float) -> void:
	var until := Time.get_ticks_msec() + int(seconds * 1000.0)
	while Time.get_ticks_msec() < until:
		await process_frame


func _run() -> void:
	var content := AdventureContent.new()
	var save := AdventureSave.new(content, base)
	var d0 := _disk()
	_check(d0.rev == -1 and d0.slots == 0, "fresh base: no save file yet (slots %d)" % int(d0.slots))

	# Case 1: delayed write lands after the delay, not before.
	save.story["roll-grove"] = true
	save.write_delayed(0.5)
	_check(save.write_pending(), "1 delayed(0.5): write_pending() is true right after the call")
	await _wait(0.15)
	var d1 := _disk()
	_check(d1.rev == -1 and d1.tmp == 0 and d1.slots == 0, "1 at 0.15 s: file not written yet (rev %d, tmp %d)" % [d1.rev, int(d1.tmp)])
	await _wait(0.55)
	var d2 := _disk()
	_check(not save.write_pending() and d2.rev == 1 and d2.flag and d2.valid == 1 and d2.tmp == 0,
		"1 at 0.70 s: one valid save revision 1 with roll-grove, no tmp (rev %d flag %s valid %d tmp %d)" % [d2.rev, str(d2.flag), int(d2.valid), int(d2.tmp)])

	# Case 2: a plain write() cancels a pending delayed write (one write, not two).
	save.write_delayed(0.5)
	await _wait(0.15)
	_check(save.write_pending(), "2 delayed(0.5) pending at 0.15 s")
	save.write()
	var d3 := _disk()
	_check(not save.write_pending() and d3.rev == 2 and d3.flag and d3.valid == 2,
		"2 plain write(): pending false at once, revision 2 with roll-grove, both slots valid (rev %d flag %s valid %d)" % [d3.rev, str(d3.flag), int(d3.valid)])
	await _wait(0.7)
	var d4 := _disk()
	_check(d4.rev == 2 and d4.tmp == 0 and d4.valid == 2, "2 at +0.70 s: the cancelled timer wrote nothing (rev still %d, valid %d, tmp %d)" % [d4.rev, int(d4.valid), int(d4.tmp)])

	# Case 3: two delayed writes back to back collapse to one write (the later
	# timer wins; the earlier timer fires first, sees it was superseded, skips).
	save.write_delayed(0.25)
	await _wait(0.1)
	save.write_delayed(0.4)
	await _wait(0.2)
	var d5 := _disk()
	_check(save.write_pending() and d5.rev == 2, "3 first timer fired at 0.25 s but was superseded: still pending, rev still %d" % d5.rev)
	await _wait(0.35)
	var d6 := _disk()
	_check(not save.write_pending() and d6.rev == 3 and d6.flag and d6.valid == 2 and d6.tmp == 0,
		"3 second timer at 0.50 s: one write, revision 3, valid, no tmp (rev %d valid %d tmp %d)" % [d6.rev, int(d6.valid), int(d6.tmp)])

	# Case 4: the save is always a whole valid JSON file, both slots hold valid files.
	var d7 := _disk()
	_check(d7.valid == 2 and d7.tmp == 0, "after 3 writes: both slots valid JSON (%d), no tmp (%d)" % [int(d7.valid), int(d7.tmp)])
	# Case 5: a fresh save object reading the same base sees the flag from disk.
	var reread := AdventureSave.new(content, base)
	_check(bool(reread.story.get("roll-grove", false)) and reread.checkpoint == 3,
		"fresh AdventureSave on the same base reads roll-grove and checkpoint 3 (checkpoint %d)" % reread.checkpoint)

	print("QA692_SAVECLASS checks=%d failures=%d" % [checks, failures])
	_cleanup()
	quit(1 if failures > 0 else 0)
