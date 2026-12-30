extends "res://tools/qa/qa_base.gd"

## Piece 692 audit probe (read-only): the 690d delayed save on the seat.
## Calls RollStand._seat() (the exact method tick() calls at the ring) in the
## Grove and then drives one save path, chosen by QA692_CASE:
##   delayed  - wait for the 1.5 s timer, read the disk before and after
##   zone     - travel to meadow 0.3 s after the seat (travel calls write())
##   plain    - call progress.write() 0.2 s after the seat (a later save)
##   second   - call _seat() twice more within 1.5 s
##   quit_early - send NOTIFICATION_WM_CLOSE_REQUEST 0.2 s after the seat
##   quit_late  - send it 1.8 s after the seat
## Prints QA692_SAVE lines. The shell runner reads the save files after exit.

const FLAG := "roll-grove"

var stand = null
var case_name := "delayed"


func _force_play() -> void:
	if is_instance_valid(game.cinematic) and game.cinematic.playing:
		game.cinematic.finish()
	game.hud.hide_menu()
	explorer.set_active(true)


func _settle() -> void:
	if is_instance_valid(game.cinematic) and game.cinematic.playing:
		game.cinematic.finish()
	for i in 300:
		if explorer.active:
			break
		_force_play()
		await _frames(2)
	_force_play()
	for i in 120:
		if explorer.is_on_floor() and explorer.velocity.length() < 0.6:
			break
		await _frames(2)


func _goto_grove() -> void:
	game._load_island("grove")
	await _seconds(0.4)
	var until := Time.get_ticks_msec() + 30000
	while Time.get_ticks_msec() < until:
		if is_instance_valid(game.island) and game.island.id == "grove" and explorer.active and game.find_child("LoadingSplash", true, false) == null:
			break
		await process_frame
	await _seconds(0.5)
	_force_play()
	stand = root.get_tree().get_first_node_in_group("roll_stands")


func _disk() -> Dictionary:
	var best_rev := -1
	var best: Variant = null
	var valid := 0
	var tmp := 0
	for slot in 2:
		var p := "%s-%d.json" % [game.save_base, slot]
		if FileAccess.file_exists(p + ".tmp"):
			tmp += 1
		var raw := FileAccess.get_file_as_string(p)
		if raw.is_empty():
			continue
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
		flag = story is Array and FLAG in story
	return {"rev": best_rev, "flag": flag, "valid": valid, "tmp": tmp, "pending": game.progress.write_pending()}


func _line(tag: String, d: Dictionary, extra := "") -> void:
	print("QA692_SAVE case=%s %s rev=%d flag=%s valid=%d tmp=%d pending=%s %s" % [
		case_name, tag, int(d.rev), str(d.flag), int(d.valid), int(d.tmp), str(d.pending), extra])


func _scenario() -> void:
	case_name = OS.get_environment("QA692_CASE")
	if case_name.is_empty():
		case_name = "delayed"
	await _settle()
	await _goto_grove()
	_check(stand != null, "Grove roll stand found")
	if stand == null:
		_complete()
		return
	if case_name == "zone_control":
		# Control: no seat at all. Travel to meadow and watch which writes happen.
		await _seconds(0.3)
		_line("before", _disk())
		var c0 := Time.get_ticks_msec()
		game._travel("meadow")
		var cd1 := _disk()
		_line("after_travel", cd1, "travel_ms=%d" % (Time.get_ticks_msec() - c0))
		var crev: int = int(cd1.rev)
		var ct := Time.get_ticks_msec()
		while Time.get_ticks_msec() - ct < 2500:
			await process_frame
			var cd := _disk()
			if int(cd.rev) != crev and crev == int(cd1.rev):
				_line("later_write_seen", cd, "ms_after_travel=%d" % (Time.get_ticks_msec() - ct))
			crev = int(cd.rev)
		var cend := _disk()
		_line("2.5s_after_travel", cend)
		_check(not cend.flag and not cend.pending and cend.tmp == 0, "zone_control (no seat): no roll-grove flag anywhere, travel writes happen anyway (rev %d)" % int(cend.rev))
		_complete()
		return
	_check(not stand.homed and not game.progress.write_pending(), "before the seat: stand not homed, no pending write")
	_line("before", _disk())
	stand._seat()
	var after := _disk()
	_line("after_seat", after, "memory_flag=%s lit_count=%d" % [str(game.progress.story.get(FLAG, false)), stand.lit_count])
	_check(bool(game.progress.story.get(FLAG, false)) and stand.homed and stand.lit_count == 1, "seat: flag in memory, stand homed, lit_count 1")
	_check(after.pending, "seat: a delayed write is pending right after _seat()")
	match case_name:
		"delayed":
			await _seconds(0.3)
			_line("at_030s", _disk())
			while game.progress.write_pending():
				await process_frame
			await _seconds(0.1)
			var d1 := _disk()
			_line("after_timer", d1)
			_check(d1.flag and not d1.pending and d1.tmp == 0, "delayed: timer landed the flag on disk, no tmp")
		"zone":
			await _seconds(0.3)
			_line("at_030s", _disk())
			var t0 := Time.get_ticks_msec()
			game._travel("meadow")
			var d1 := _disk()
			_line("after_travel", d1, "travel_ms=%d zone=%s" % [Time.get_ticks_msec() - t0, str(game.progress.zone)])
			_check(d1.flag and not d1.pending, "zone: travel's own write put the flag on disk and cancelled the pending timer")
			var rev1: int = int(d1.rev)
			var t1 := Time.get_ticks_msec()
			var changed_ms := -1
			while Time.get_ticks_msec() - t1 < 2500:
				await process_frame
				var dp := _disk()
				if int(dp.rev) != rev1 and changed_ms < 0:
					changed_ms = Time.get_ticks_msec() - t1
					_line("later_write_seen", dp, "ms_after_travel=%d" % changed_ms)
			var d2 := _disk()
			_line("2.5s_after_travel", d2, "rev_changed_after_ms=%d pending=%s" % [changed_ms, str(d2.pending)])
			_check(d2.flag and not d2.pending and d2.tmp == 0 and d2.valid == 2, "%s: flag on disk after the travel and 2.5 s later, no tmp (rev %d)" % [case_name, int(d2.rev)])
		"plain":
			await _seconds(0.2)
			game.progress.write()
			var d1 := _disk()
			_line("after_plain_write", d1)
			_check(d1.flag and not d1.pending, "plain: a later plain write() stored the flag and cancelled the timer")
			var rev1: int = int(d1.rev)
			await _seconds(1.8)
			var d2 := _disk()
			_line("1.8s_after_plain", d2, "rev_unchanged=%s" % str(d2.rev == rev1))
			_check(d2.flag and d2.rev == rev1 and d2.tmp == 0, "plain: cancelled timer did not write a second time (rev still %d)" % rev1)
		"second":
			await _seconds(0.2)
			stand._seat()
			await _seconds(0.2)
			stand._seat()
			var d0 := _disk()
			_line("after_two_more_seats", d0)
			_check(stand.lit_count == 1, "second: a second and third _seat() do nothing (lit_count %d)" % stand.lit_count)
			while game.progress.write_pending():
				await process_frame
			await _seconds(0.1)
			var d1 := _disk()
			_line("after_timer", d1)
			_check(d1.flag and not d1.pending and d1.tmp == 0, "second: one delayed write landed the flag, no tmp")
		"quit_early":
			await _seconds(0.2)
			_line("before_close", _disk())
			print("QA692_SAVE case=quit_early sending NOTIFICATION_WM_CLOSE_REQUEST 0.2 s after the seat")
			game.notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
			await _seconds(3.0)
			print("QA692_SAVE case=quit_early still alive after 3.0 s (close did not quit)")
			_allow_early_exit()
		"quit_late":
			await _seconds(1.8)
			_line("before_close", _disk())
			print("QA692_SAVE case=quit_late sending NOTIFICATION_WM_CLOSE_REQUEST 1.8 s after the seat")
			game.notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
			await _seconds(3.0)
			print("QA692_SAVE case=quit_late still alive after 3.0 s (close did not quit)")
			_allow_early_exit()
		_:
			_check(false, "unknown QA692_CASE %s" % case_name)
	_complete()
