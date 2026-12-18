extends "res://tools/qa/qa_base.gd"

## Piece 382: opening speech order probe (fresh save).
##
## Reproduces the four remaining opening speech collisions on the old tree and
## measures them after the fix:
##   (a) Meadow zone lantern lit, then a sunbeam zap within 2.5 s (injected aim
##       and zap input), on a fresh game; the forced sunbeam line must not cut
##       "One lantern back. The Grove way is open now."
##   (b) third sunbeam `collect()`: `opening-three` must play before the Grove
##       Arch guide line.
##   (c) First Spark line, then the Leafwhisk rescue hint at +3.5 s and vine
##       rescue at +7.59 s: the spark line must not be cut by the hint.
##   (d) Honey mouth quip with "Two sunbeams!" 0.39 s later: in the opening ar
##       a Honey quip must not start only to be cut after a fragment.
##
## Caption timeline lines are `SPEECH382 ev=start|end ...` with wall-clock ms
## from harness start. Not part of run_suite.sh.

var watch: SpeechWatch
var timeline: Array = []


class SpeechWatch:
	extends Node
	var probe
	var last_cap := ""
	var since_ms := 0
	var last_clip := ""
	var starts := 0
	var ends := 0

	func _process(_delta: float) -> void:
		if probe == null or not is_instance_valid(probe.game) or not is_instance_valid(probe.game.hud):
			return
		var cap := str(probe.game.hud.caption.text)
		if cap == last_cap:
			return
		var now := Time.get_ticks_msec()
		if last_cap != "":
			ends += 1
			var row := {"kind": "end", "cap": last_cap, "ms": now - since_ms, "at": now}
			probe.timeline.append(row)
			print("SPEECH382 ev=end at_ms=%d shown_ms=%d clip=%s text=%s" % [now, now - since_ms, last_clip, last_cap])
		last_cap = cap
		since_ms = now
		if cap != "":
			starts += 1
			var stream: AudioStream = probe.game.voice.stream if is_instance_valid(probe.game.voice) else null
			last_clip = stream.resource_path.get_file().get_basename() if stream != null else ""
			var row := {"kind": "start", "cap": cap, "ms": 0, "at": now, "clip": last_clip}
			probe.timeline.append(row)
			print("SPEECH382 ev=start at_ms=%d clip=%s text=%s" % [now, last_clip, cap])

	func reset() -> void:
		last_cap = ""
		since_ms = 0
		last_clip = ""


func _initialize() -> void:
	super._initialize()
	StoragePaths.configure_test_root(base.path_join("root"))


func _ground_at(x: float, z: float) -> Vector3:
	return Vector3(x, game.world.height_at(x, z), z)


func _real_zap_at(point: Vector3) -> void:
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


func _wait_caption(prefix: String, timeout_s: float) -> bool:
	var deadline := Time.get_ticks_msec() + int(timeout_s * 1000.0)
	while Time.get_ticks_msec() < deadline:
		await process_frame
		if is_instance_valid(game.hud) and str(game.hud.caption.text).begins_with(prefix):
			return true
	return false


func _wait_silent(timeout_s: float) -> bool:
	var deadline := Time.get_ticks_msec() + int(timeout_s * 1000.0)
	while Time.get_ticks_msec() < deadline:
		await process_frame
		if not game.voice.playing and game.line_queue.is_empty() and game.queued_recording.is_empty():
			return true
	return false


func _wait_voice_gap(timeout_s: float, gap_ms := 350) -> void:
	var deadline := Time.get_ticks_msec() + int(timeout_s * 1000.0)
	var quiet_since := -1
	while Time.get_ticks_msec() < deadline:
		await process_frame
		if game.voice.playing:
			quiet_since = -1
		elif quiet_since < 0:
			quiet_since = Time.get_ticks_msec()
		elif Time.get_ticks_msec() - quiet_since >= gap_ms:
			return


func _fresh_game(tag: String) -> void:
	if is_instance_valid(game):
		game.explorer.set_active(false)
		game.voice.stop()
		game.queue_free()
		await process_frame
		await process_frame
	game = GAME.instantiate()
	game.save_base = "user://qa-382-%s-%d" % [tag, Time.get_ticks_usec()]
	root.add_child(game)
	explorer = game.explorer
	await _frames(4)
	await _press_play()
	await _frames(4)
	await _skip_cinematic()
	var guard := 0
	while guard < 1200 and not explorer.active:
		await physics_frame
		guard += 1
	_check(explorer.active, "control after the skipped cinematic (%s)" % tag)
	if is_instance_valid(watch):
		watch.reset()
	timeline.clear()


func _start_row(cap: String, after_ms: int) -> Dictionary:
	for row in timeline:
		if str(row.get("kind", "")) == "start" and str(row.get("cap", "")) == cap and int(row.get("at", 0)) >= after_ms:
			return row
	return {}


func _end_row_for(start: Dictionary) -> Dictionary:
	if start.is_empty():
		return {}
	var at := int(start.get("at", 0))
	for row in timeline:
		if str(row.get("kind", "")) == "end" and int(row.get("at", 0)) > at and str(row.get("cap", "")) == str(start.get("cap", "")):
			return row
	return {}


func _segment_duration_ms(cap: String, after_ms: int, fallback_end_ms: int) -> int:
	var start := _start_row(cap, after_ms)
	if start.is_empty():
		return -1
	var end := _end_row_for(start)
	if end.is_empty():
		return fallback_end_ms - int(start.get("at", 0))
	return int(end.get("at", 0)) - int(start.get("at", 0))


func _scenario() -> void:
	watch = SpeechWatch.new()
	watch.probe = self
	watch.name = "Speech382Watch"
	root.add_child(watch)

	# ====================================================================
	# Scenario 1: (c) spark vs Leafwhisk hint, (d) Honey quip, (b) third sunbeam
	# ====================================================================
	await _skip_cinematic()
	var guard := 0
	while guard < 1200 and not explorer.active:
		await physics_frame
		guard += 1
	_check(explorer.active, "control after the skipped cinematic (scenario 1)")
	watch.reset()
	timeline.clear()

	var got_three := await _wait_caption("The way north is shut", 3.0)
	_check(got_three, "story-open-three is on the channel at control")
	var opening = game.opening
	var t0 := Time.get_ticks_msec()

	# (c) Spark line, hint at +3.5 s, rescue signal at +7.59 s (the 380 flow's
	# 7.36 -> 10.87 -> 14.95 order).
	opening.spark_target.zap()
	# 396: the First Spark line is a story line and now parks behind the playing
	# story-open-three line instead of cutting it; it starts when that story
	# line ends (4.17 s clip), so wait up to 8 s for the caption.
	var c_spark := await _wait_caption("A little spark sneezed", 8.0)
	_check(c_spark, "(c) the First Spark line starts from a real zap")
	var spark_start := Time.get_ticks_msec()
	while Time.get_ticks_msec() - spark_start < 3500:
		await process_frame
	opening.rescue_hint.emit()
	await _seconds(0.25)
	var cap_c := str(game.hud.caption.text)
	print("MEASURE382 c_after_hint=%s" % cap_c.left(60))
	var c_hint_did_cut := cap_c.begins_with("The Leafwhisk!")
	while Time.get_ticks_msec() - t0 < 7590:
		await process_frame
	opening.rescue_cleared.emit()
	var c_rescue: bool = await _wait_caption("Mossy Puff is free", 12.0)
	_check(c_rescue, "(c) the rescue line reaches the channel")
	await _seconds(0.20)
	var c_spark_ms := _segment_duration_ms("A little spark sneezed itself loose! It zipped up to the Star Tree. I think it likes you.", 0, Time.get_ticks_msec())
	var c_hint_ms := _segment_duration_ms("The Leafwhisk! Hold zap near leaves and they will swirl right up.", 0, Time.get_ticks_msec())
	print("MEASURE382 c_spark_shown_ms=%d hint_cuts_spark=%s hint_shown_ms=%d" % [c_spark_ms, str(c_hint_did_cut), c_hint_ms])
	_check(c_hint_did_cut == false and c_spark_ms >= 5300, "(c) the First Spark line is not cut by the Leafwhisk hint")

	# Wait for the rescue line and any old queued story lines to finish.
	await _wait_voice_gap(16.0)
	await _seconds(0.10)

	# (d) Honey quip, then "Two sunbeams!" 0.39 s later (real Honey quip path).
	var honey = game.island.honey
	await _frames(2)
	var quip_enabled_now: bool = bool(honey.quip_enabled)
	var cap_before_quip := str(game.hud.caption.text)
	honey.quip("meadow", true)
	var d_quip_start_at := -1
	var d_quip_cap := cap_before_quip
	for i in 8:
		await process_frame
		var now_cap := str(game.hud.caption.text)
		if now_cap != cap_before_quip:
			d_quip_start_at = Time.get_ticks_msec()
			d_quip_cap = now_cap
			break
	var d_quip_started := d_quip_start_at >= 0
	await _seconds(0.39)
	game.opening.found.emit("meadow-sunbeam-trail", opening.line_for("meadow-sunbeam-trail"))
	var d_two := await _wait_caption("Two sunbeams!", 2.0)
	_check(d_two, "(d) the Two sunbeams line starts from the sunbeam reward")
	await _seconds(0.25)
	var d_quip_ms := _segment_duration_ms(d_quip_cap, d_quip_start_at - 120, Time.get_ticks_msec()) if d_quip_started else 0
	print("MEASURE382 d_quip_enabled=%s started=%s shown_ms=%d text=%s" % [str(quip_enabled_now), str(d_quip_started), d_quip_ms, d_quip_cap.left(60)])
	_check((not d_quip_started) or d_quip_ms >= 2500, "(d) no Honey quip is cut after a fragment in the opening arc")

	# Wait for the Two sunbeams line and any old queued lines to finish.
	await _wait_voice_gap(16.0)

	# Complete the remaining sunbeams through the real collect() path: the third
	# one emits found (opening-three) then completed (Grove Arch guide).
	for id in ["meadow-sunbeam-mossy", "meadow-sunbeam-trail"]:
		game.progress.discoveries[id] = true
	var b_after := Time.get_ticks_msec()
	opening.collect("meadow-sunbeam-root")
	var b_three := await _wait_caption("Three sunbeams!", 2.0)
	_check(b_three, "(b) the third-sunbeam line opening-three starts from collect()")
	var b_three_start := Time.get_ticks_msec()
	var b_guide: bool = await _wait_caption("The Grove Arch is awake!", 8.0)
	_check(b_guide, "(b) the Grove Arch guide line reaches the channel")
	await _seconds(0.20)
	var b_three_ms := _segment_duration_ms("Three sunbeams! The Star Tree is waking up. Look at all those lights!", b_after, Time.get_ticks_msec())
	print("MEASURE382 b_opening_three_shown_ms=%s" % str(b_three_ms))
	_check(b_three_ms >= 4500, "(b) opening-three survives before the Grove Arch guide line")
	await _seconds(0.20)

	# ====================================================================
	# Scenario 2: (a) lantern first, then a sunbeam zap within 2.5 s
	# ====================================================================
	await _fresh_game("lantern-first")
	var quiet := await _wait_silent(26.0)
	_check(quiet, "(a) the cold-open queue is quiet before the lantern scenario")
	var opening2 = game.opening
	var bud: Node3D = opening2.beams.get("meadow-sunbeam-root")
	_check(bud != null, "(a) the golden bud is present")
	var bud_point := _ground_at(0.0, 4.0)
	if bud != null:
		bud_point = bud.global_position
	var arrived: bool = await _walk_to(_ground_at(0.0, 4.0) + Vector3(0, 0, 5.0), 1.6, 30.0)
	print("SPEECH382 a_walk_arrived=%s pos=%s" % [str(arrived), str(explorer.global_position)])
	await _turn_to(bud_point, 0.06)
	await _pitch_to(bud_point)
	await _frames(6)
	# Let any queued spark hint finish (walking near the sapling queues one).
	await _wait_voice_gap(8.0, 800)
	var lantern = game.island.zone_lantern
	_check(lantern != null and not lantern.is_lantern_lit(), "(a) the Meadow lantern starts dark")
	await _frames(2)
	watch.reset()
	timeline.clear()
	var a_started := Time.get_ticks_msec()
	lantern._pay()
	await _frames(2)
	var lantern_on := str(game.hud.caption.text).begins_with("One lantern back")
	_check(lantern_on, "(a) lighting the Meadow lantern starts its line")
	await _seconds(0.55)
	await _real_zap_at(bud_point)
	var a_bud_got: bool = game.progress.discoveries.has("meadow-sunbeam-root")
	var a_delay := float(Time.get_ticks_msec() - a_started) / 1000.0
	var a_three: bool = await _wait_caption("Three sunbeams!", 6.0)
	_check(a_bud_got, "(a) the injected zap wakes the golden bud sunbeam")
	_check(a_three, "(a) the sunbeam reward line reaches the channel")
	await _seconds(0.25)
	var a_lantern_ms := _segment_duration_ms("One lantern back. The Grove way is open now.", a_started, Time.get_ticks_msec())
	print("MEASURE382 a_lantern_shown_ms=%s sunbeam_zap_since_lantern_s=%.2f bud=%s" % [str(a_lantern_ms), a_delay, str(a_bud_got)])
	_check(a_lantern_ms >= 3300, "(a) the lantern line survives the sunbeam zap within 2.5 s")
	_complete()
