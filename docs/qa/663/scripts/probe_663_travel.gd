# Piece 663: the story ending's travel cancel, from Hollow to Meadow.
#
# T1: ending-probe shape. 7 lantern flags are lit, the child is in the Hollow,
#     the channel is quiet, then the real last zone lantern is paid (lit ->
#     `moss-light-hollow` 3.615 s -> relit_beat -> `_begin_story_ending`).
# T2: the same, with a real line recorded right after the lantern line starts
#     (it queues behind `moss-light-hollow` in line_queue). At 4.5 s
#     `_run_story_ending` calls `_travel("meadow", true)`, which runs
#     `_cancel_narration`. Does it cut the line that is playing?
#
# Run (headless or windowed):
#   Godot --path godot [--headless] --audio-driver Dummy --qa-no-focus-pause \
#     --script docs/qa/663/scripts/probe_663_travel.gd -- <out-dir>
extends "res://tools/qa/qa_base.gd"

const BOLT := ["call-site-73fe2768", "The Starbolt. Zap a sign, a friend or a crystal."]


func _scenario() -> void:
	await _wait_control()
	_skip_cinematic()
	await _frames(4)
	await _quiet(20.0)
	for id: String in game.catalog.star_order:
		game.progress.stars[id] = true
	game.progress.ended = false
	if not is_instance_valid(game.island) or game.island.id != "meadow":
		game._travel("meadow")
		await _frames(12)
	await _quiet(10.0)
	var t1: Dictionary = await _travel_case("T1", false)
	var t2: Dictionary = await _travel_case("T2", true)
	_check(not t1.cut, "T1: the travel cuts no line (cut=%s clip=%s at=%.2fs pos=%.2f)" % [str(t1.cut), str(t1.clip), float(t1.at), float(t1.pos)])
	if t2.cut:
		print("PROBE663_TRAVEL T2 CUT: the travel cancel cut %s at %.2f s (position %.2f s of %.2f s, %.0f ms left) queued=%s" % [
			str(t2.clip), float(t2.at), float(t2.pos), float(t2.length), maxf(0.0, (float(t2.length) - float(t2.pos)) * 1000.0), str(t2.queued)])
	else:
		print("PROBE663_TRAVEL T2 NO CUT: travel at=%.2f voice playing before=%s clip=%s" % [float(t2.at), str(t2.was_playing), str(t2.clip)])
_check(not t2.cut, "T2: the travel cuts no line queued behind the last lantern line (cut=%s clip=%s at=%.2fs pos=%.2f/%.2f)" % [str(t2.cut), str(t2.clip), float(t2.at), float(t2.pos), float(t2.length)])
	_complete()


func _travel_case(tag: String, queue_behind: bool) -> Dictionary:
	game._cancel_narration("probe663")
	game.story_ending_active = false
	game.entered = true
	if is_instance_valid(game.hud):
		game.hud.hide_menu()
	game.explorer.set_active(true)
	game.progress.story.erase("story-ending")
	for zone_id: String in ["meadow", "grove", "falls", "peaks", "words", "cove"]:
		game.progress.story["lantern-" + zone_id] = true
	game.progress.story.erase("lantern-hollow")
	game.progress.ended = false
	if not is_instance_valid(game.island) or game.island.id != "hollow":
		game._travel("hollow")
		await _frames(12)
	await _quiet(20.0)
	game._cancel_narration("probe663")
	await _quiet(10.0)
	game.story_ending_plays = 0
	var lantern = game.island.zone_lantern
	print("PROBE663_TRAVEL %s pre lantern_ok=%s lit=%d zone=%s voice=%s clip=%s queued=%s line=%s" % [
		tag, str(is_instance_valid(lantern) and lantern.zone == "hollow"), game.progress.story_lantern_count(),
		game.island.id, str(game.voice.playing), _clip_name(), _line_ids(game.queued_recording), _line_ids(game.line_queue)])
	NarrationLog.events.clear()
	lantern._pay()
	await _frames(1)
	print("PROBE663_TRAVEL %s paid voice=%s clip=%s playing_len=%.2f queued=%s line=%s ending=%s" % [
		tag, str(game.voice.playing), _clip_name(), _clip_len(), _line_ids(game.queued_recording), _line_ids(game.line_queue), str(game.story_ending_active)])
	if queue_behind:
		game._queue_or_record(BOLT.duplicate())
		print("PROBE663_TRAVEL %s queued_behind voice=%s clip=%s queued=%s line=%s" % [
			tag, str(game.voice.playing), _clip_name(), _line_ids(game.queued_recording), _line_ids(game.line_queue)])
	var start := Time.get_ticks_msec()
	var until := start + 7500
	var last := ""
	var last_playing := false
	var last_clip := ""
	var last_pos := 0.0
	var last_len := 0.0
	var result := {"cut": false, "clip": "", "at": -1.0, "pos": 0.0, "length": 0.0, "was_playing": false, "queued": ""}
	var arrived_at := -1.0
	while Time.get_ticks_msec() < until:
		var key := "zone=%s voice=%s clip=%s queued=%s line=%s cut=%s ending=%s" % [
			game.island.id if is_instance_valid(game.island) else "-", str(game.voice.playing), _clip_name(),
			_line_ids(game.queued_recording), _line_ids(game.line_queue), _line_ids(game.cut_line), str(game.story_ending_active)]
		if key != last:
			last = key
			print("PROBE663_TRAVEL %s t=%.2f %s" % [tag, float(Time.get_ticks_msec() - start) / 1000.0, key])
		if is_instance_valid(game.island) and game.island.id == "hollow":
			last_playing = game.voice.playing
			last_clip = _clip_name()
			last_pos = game.voice.get_playback_position() if game.voice.playing else 0.0
			last_len = _clip_len()
		elif arrived_at < 0.0:
			arrived_at = float(Time.get_ticks_msec() - start) / 1000.0
			# A line is cut only when the clip still had more than 150 ms to run.
			var cut_now: bool = last_playing and last_pos < last_len - 0.15
			result = {"cut": cut_now, "clip": last_clip, "at": arrived_at, "pos": last_pos, "length": last_len, "was_playing": last_playing, "queued": _line_ids(game.line_queue)}
			print("PROBE663_TRAVEL %s TRAVEL at=%.2f before(voice=%s clip=%s pos=%.2f len=%.2f) after(voice=%s clip=%s queued=%s line=%s)" % [
				tag, arrived_at, str(last_playing), last_clip, last_pos, last_len,
				str(game.voice.playing), _clip_name(), _line_ids(game.queued_recording), _line_ids(game.line_queue)])
		elif Time.get_ticks_msec() - start > int((arrived_at + 1.0) * 1000.0):
			break
		await physics_frame
	print("PROBE663_TRAVEL %s played=%s" % [tag, str(_played_ids())])
	var fin := Time.get_ticks_msec() + 40000
	while Time.get_ticks_msec() < fin and game.story_ending_active:
		await physics_frame
	await _frames(2)
	return result


func _quiet(max_seconds: float) -> void:
	var until := Time.get_ticks_msec() + int(max_seconds * 1000.0)
	while Time.get_ticks_msec() < until:
		if is_instance_valid(game) and not game.voice.playing and game.line_queue.is_empty() and game.queued_recording.is_empty() and game.cut_line.is_empty():
			break
		await physics_frame
	await _frames(2)


func _line_ids(v: Variant) -> String:
	if not (v is Array) or (v as Array).is_empty():
		return "[]"
	var a: Array = v
	if a[0] is Array:
		var parts: Array[String] = []
		for item in a:
			if item is Array and not item.is_empty():
				parts.append(str(item[0]))
		return str(parts)
	return "[%s]" % str(a[0])


func _clip_name() -> String:
	if game.voice != null and game.voice.stream != null:
		return game.voice.stream.resource_path.get_file().get_basename()
	return ""


func _clip_len() -> float:
	if game.voice != null and game.voice.stream != null:
		return game.voice.stream.get_length()
	return 0.0


func _played_ids() -> Array[String]:
	var out: Array[String] = []
	for ev in NarrationLog.events:
		if str(ev.get("status", "")) == "playing":
			out.append(str(ev.get("id", "")))
	return out
