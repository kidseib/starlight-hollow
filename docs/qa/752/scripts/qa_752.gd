extends "res://tools/qa/qa_base.gd"

## Piece 752: hard-kill save durability probe, child modes (driven by drv_752.gd).
##
##   --qa-752-child=seat  boot the real game, go to the Grove, call the roll
##                        stand's seat (the same call tick() makes at the ring),
##                        write a sidecar with the seat time and keep running
##                        until the parent kills the process.
##   --qa-752-child=read  boot the real game on the save base, go to the Grove
##                        and report what the save held and how the stand came
##                        back (the next-boot read).
##
## Needs STARLIGHT_QA_SAVE_BASE (the save base) and STARLIGHT_QA_KEEP_SAVE=1.

const FLAG := "roll-grove"

var stand = null
var child_mode := ""


func _scenario() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--qa-752-child="):
			child_mode = arg.get_slice("=", 1)
	if child_mode == "seat":
		await _seat_child()
		_allow_early_exit()
		return
	if child_mode == "read":
		await _read_child()
		_complete()
		return
	_check(false, "qa_752 is a child probe; run drv_752.gd")
	_complete()


func _force_play() -> void:
	if is_instance_valid(game.cinematic) and game.cinematic.playing:
		game.cinematic.finish()
	game.hud.hide_menu()
	paused = false
	explorer.set_active(true)


func _settle() -> void:
	await _skip_cinematic()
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
	explorer.velocity = Vector3.ZERO
	for i in 8:
		await physics_frame


func _zone_ready(zone: String) -> bool:
	return is_instance_valid(game.island) and game.island.id == zone and explorer.active \
			and not bool(game.warmup_running) and not bool(game.travel_queued) \
			and (DisplayServer.get_name() == "headless" or bool(game.get("warmup_done"))) \
			and game.find_child("LoadingSplash", true, false) == null


func _goto_zone(zone: String) -> bool:
	game._load_island(zone)
	await _seconds(0.4)
	var until := Time.get_ticks_msec() + 30000
	var steady := 0
	while Time.get_ticks_msec() < until:
		var now := Time.get_ticks_msec()
		if _zone_ready(zone):
			if steady == 0:
				steady = now
			elif now - steady >= 1500:
				break
		else:
			steady = 0
		await process_frame
	await _seconds(0.5)
	_force_play()
	return is_instance_valid(game.island) and game.island.id == zone and explorer.active


func _seat_child() -> void:
	await _settle()
	await _goto_zone("grove")
	stand = root.get_tree().get_first_node_in_group("roll_stands")
	if stand == null:
		print("SEAT752 no roll stand in the Grove")
		return
	var save_base := str(game.save_base)
	var t0 := Time.get_ticks_usec()
	stand._seat()
	var seat_us := Time.get_ticks_usec() - t0
	var done_unix := Time.get_unix_time_from_system()
	var journal_exists := FileAccess.file_exists(save_base + "-seat.jsonl")
	var journal_text := FileAccess.get_file_as_string(save_base + "-seat.jsonl").strip_edges() if journal_exists else ""
	var f := FileAccess.open(save_base + "-752.child", FileAccess.WRITE)
	if f != null:
		f.store_line("seat_call_ms=%.3f" % (float(seat_us) / 1000.0))
		f.store_line("seat_done_unix=%.3f" % done_unix)
		f.store_line("flag_memory=%s" % str(bool(game.progress.story.get(FLAG, false))))
		f.store_line("pending=%s" % str(game.progress.write_pending()))
		f.store_line("journal_exists=%s" % str(journal_exists))
		f.store_line("journal_text=%s" % journal_text)
		f.close()
	print("SEAT752 seat_call_ms=%.3f flag_memory=%s pending=%s journal=%s journal_text=[%s]" % [
		float(seat_us) / 1000.0, str(bool(game.progress.story.get(FLAG, false))),
		str(game.progress.write_pending()), str(journal_exists), journal_text])
	# Keep running until the parent kills this process.
	while true:
		await process_frame


func _read_child() -> void:
	# What the boot loaded, before anything in this run writes.
	var load_ckpt := int(game.progress.checkpoint)
	var load_story: int = int(game.progress.story.size())
	var load_flag := bool(game.progress.story.get(FLAG, false))
	var load_journal := FileAccess.file_exists(str(game.save_base) + "-seat.jsonl")
	print("LOAD752 checkpoint=%d story=%d roll=%s journal=%s" % [load_ckpt, load_story, str(load_flag), str(load_journal)])
	await _settle()
	await _goto_zone("grove")
	stand = root.get_tree().get_first_node_in_group("roll_stands")
	var save_base := str(game.save_base)
	var flag := bool(game.progress.story.get(FLAG, false))
	var homed := is_instance_valid(stand) and bool(stand.homed)
	var lit := is_instance_valid(stand) and bool(stand.lit)
	var slots: Array = []
	for slot in 2:
		var p := "%s-%d.json" % [save_base, slot]
		var raw := FileAccess.get_file_as_string(p)
		var parser := JSON.new()
		if raw.is_empty() or parser.parse(raw) != OK or not parser.data is Dictionary:
			slots.append("%d:invalid" % slot)
		else:
			var d: Dictionary = parser.data
			var st: Variant = d.get("story", [])
			slots.append("%d:rev=%d,story=%d" % [slot, int(d.get("revision", -1)), (st as Array).size() if st is Array else -1])
	var journal := FileAccess.file_exists(save_base + "-seat.jsonl")
	var tmp := FileAccess.file_exists(save_base + "-0.json.tmp") or FileAccess.file_exists(save_base + "-1.json.tmp")
	print("BOOT752 flag=%s stand_homed=%s stand_lit=%s checkpoint=%d story=%d stars=%d solved=%d journal=%s tmp=%s slots=[%s] pending=%s" % [
		str(flag), str(homed), str(lit), int(game.progress.checkpoint), game.progress.story.size(),
		game.progress.stars.size(), game.progress.solved.size(), str(journal), str(tmp), ", ".join(slots),
		str(game.progress.write_pending())])
	_check(is_instance_valid(stand), "The Grove roll stand is in the world on the next boot")
	_check(homed == flag and lit == flag, "The next boot's stand matches the loaded roll-grove flag (flag %s, homed %s, lit %s)" % [
		str(flag), str(homed), str(lit)])
