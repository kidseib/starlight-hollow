extends "res://tools/qa/qa_base.gd"

## Piece 388: Grove arrival speech probe (fresh save).
##
## One natural run from the title card to Letterleaf Grove: the real Play
## button, the same opening route as qa_380_flow.gd / qa_386_flow.gd to the
## Meadow lantern and the Grove arch, then the walk to the Grove storybook
## wick. No debug shortcut, no teleport, no injected save. A watcher samples
## the HUD caption every frame and records every line that starts and how long
## it stays, with its clip id and clip length, plus the pending queue depth.
##
## Checks the 388 design call: story lines win, a cue that meets a story line
## is dropped rather than queued, the queue holds at most one pending line, and
## a line whose moment has passed is dropped rather than played late.
##
## 603: the first poll that sees a new caption can be late. A line can start
## inside the long travel/build frame (the leaving line, or the arrival line
## when the leaving line ends during the build), and the probe's watcher only
## polls on a frame. At that first poll the voice clip is already part way
## through, and `voice.get_playback_position()` gives the time played before
## the poll. The row keeps that as `pre_roll_ms` and `shown_ms` includes it, so
## a clip that plays whole is not called cut because its first frame was late.
## `observed_ms` keeps the poll-to-poll time alone.
##
## Not in run_suite.sh. Stills: 388-01-grove-arrival, 388-02-grove-approach,
## 388-03-grove-wick-take.

var watch
var rows: Array = []
var play_ticks := 0
var arrival_s := -1.0
var wick_take_s := -1.0


func boot_with_play() -> bool:
	# This probe presses the real Play button itself.
	return false


func _initialize() -> void:
	super._initialize()
	StoragePaths.configure_test_root(base.path_join("root"))


func _ground_at(x: float, z: float) -> Vector3:
	return Vector3(x, game.world.height_at(x, z), z)


func _ground_now(x: float, z: float) -> Vector3:
	var y := 0.0
	if is_instance_valid(game) and is_instance_valid(game.island):
		y = float(game.island._ground_at(x, z))
	return Vector3(x, y, z)


func _stamp() -> float:
	return float(Time.get_ticks_msec() - play_ticks) / 1000.0 if play_ticks > 0 else -1.0


## Aim with injected mouse motion, not a direct rotation setter.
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


## A still that never changes gameplay state.
func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	if image == null:
		print("SPEECH388 shot=%s failed=no_image" % name)
		return
	var path := out_dir.path_join(name + ".png")
	var err := image.save_png(path)
	print("SPEECH388 shot=%s size=%dx%d err=%d since_play_s=%.2f" % [
		name, image.get_width(), image.get_height(), err, _stamp(),
	])


func _wait_caption_text(prefix: String, timeout_s: float) -> bool:
	var deadline := Time.get_ticks_msec() + int(timeout_s * 1000.0)
	while Time.get_ticks_msec() < deadline:
		await process_frame
		if is_instance_valid(game.hud) and float(game.hud.caption_time) > 0.0 and str(game.hud.caption.text).begins_with(prefix):
			return true
	return false


func _is_cue_name(clip: String) -> bool:
	if clip == "":
		return false
	return clip == "hour-hint" or clip == "opening-lantern-wick-near" or clip == "opening-lantern-grove" \
		or clip.begins_with("event-") or clip.begins_with("secret-") or clip.begins_with("honey-")


class Speech388Watch:
	extends Node
	var probe
	var last_cap := ""
	var row: Dictionary = {}
	var row_start_s := 0.0
	var wick_seen := false
	var track_queue := false
	var queue_depth := -1
	var queue_max := 0
	var queue_max_at := -1.0

	func _process(_delta: float) -> void:
		if probe == null or not is_instance_valid(probe.game):
			return
		probe.poll(self)


func poll(w: Speech388Watch) -> void:
	if not is_instance_valid(game) or not is_instance_valid(game.hud):
		return
	var hud = game.hud
	var now_s := _stamp()
	var cap := str(hud.caption.text) if is_instance_valid(hud.caption) else ""
	if cap != w.last_cap:
		if w.last_cap != "" and not w.row.is_empty():
			var observed_ms := int(round((now_s - w.row_start_s) * 1000.0))
			w.row["observed_ms"] = observed_ms
			w.row["shown_ms"] = observed_ms + int(w.row.get("pre_roll_ms", 0))
			print("SPEECH388 ev=end since_play_s=%.2f shown_ms=%d observed_ms=%d pre_roll_ms=%d clip_len_ms=%d clip=%s" % [
				now_s, int(w.row.shown_ms), observed_ms, int(w.row.get("pre_roll_ms", 0)), int(w.row.clip_len_ms), str(w.row.clip),
			])
		w.last_cap = cap
		if cap != "":
			var clip: String = str(game._voice_stream_id()) if game.has_method("_voice_stream_id") else ""
			var clip_len_ms := 0
			if not clip.is_empty() and is_instance_valid(game.catalog):
				var stream: AudioStream = game.catalog.clip(clip)
				if stream != null:
					clip_len_ms = int(round(stream.get_length() * 1000.0))
			# 603: time this clip already played before the first poll that saw
			# it. Non-zero when the line started inside a blocked travel frame.
			var pre_roll_ms := 0
			if not clip.is_empty() and is_instance_valid(game.voice) and game.voice.playing and game.voice.stream != null:
				var playing_id := str(game.voice.stream.resource_path.get_file().get_basename())
				if playing_id == clip:
					pre_roll_ms = int(round(game.voice.get_playback_position() * 1000.0))
			w.row = {"clip": clip, "cap": cap, "start_s": now_s, "shown_ms": -1, "clip_len_ms": clip_len_ms, "pre_roll_ms": pre_roll_ms}
			w.row_start_s = now_s
			rows.append(w.row)
			print("SPEECH388 ev=start since_play_s=%.2f clip=%s clip_len_ms=%d voice=%s pre_roll_ms=%d words=%d text=%s" % [
				now_s, clip, clip_len_ms, str(is_instance_valid(game.voice) and game.voice.playing),
				pre_roll_ms, cap.strip_edges().split(" ", false).size(), cap,
			])
	if arrival_s < 0.0 and is_instance_valid(game.island) and str(game.island.id) == "grove" and not game.travel_queued:
		arrival_s = now_s
		w.track_queue = true
		print("SPEECH388 ev=arrival since_play_s=%.2f zone=grove" % now_s)
	if is_instance_valid(game.star_lantern) and bool(game.star_lantern.carrying) and not w.wick_seen:
		w.wick_seen = true
		wick_take_s = now_s
		print("SPEECH388 ev=wick since_play_s=%.2f carrying=true" % now_s)
	if w.track_queue and is_instance_valid(game.island):
		var pending := 1 if (game.queued_recording is Array and not game.queued_recording.is_empty()) else 0
		var depth := int(game.line_queue.size()) + pending
		if depth != w.queue_depth:
			w.queue_depth = depth
			print("SPEECH388 ev=queue since_play_s=%.2f depth=%d line_queue=%d pending=%d playing_clip=%s" % [
				now_s, depth, int(game.line_queue.size()), pending,
				str(game._voice_stream_id()) if game.has_method("_voice_stream_id") else "",
			])
		if depth > w.queue_max:
			w.queue_max = depth
			w.queue_max_at = now_s


func _first_start(clip: String, after_s := -1.0) -> Dictionary:
	for row in rows:
		if str(row.get("clip", "")) == clip and float(row.get("start_s", -1.0)) >= after_s:
			return row
	return {}


func _wait_clip_start(clip: String, after_s: float, timeout_s: float) -> Dictionary:
	var deadline := Time.get_ticks_msec() + int(timeout_s * 1000.0)
	while Time.get_ticks_msec() < deadline:
		var row := _first_start(clip, after_s)
		if not row.is_empty():
			return row
		await process_frame
	return {}


func _scenario() -> void:
	# --- launch -> title ---------------------------------------------------
	var guard := 0
	while guard < 3600:
		await process_frame
		guard += 1
		if is_instance_valid(game) and is_instance_valid(game.hud) and is_instance_valid(game.hud.start_card):
			if game.hud.start_card.visible and game.hud.enter_button.is_visible_in_tree():
				break
	watch = Speech388Watch.new()
	watch.probe = self
	watch.name = "Speech388Watch"
	root.add_child(watch)
	await _frames(30)

	# --- title -> play (real Play button click) ----------------------------
	await _press_play()
	play_ticks = int(game.play_started_ms)
	if play_ticks <= 0:
		play_ticks = Time.get_ticks_msec()
	print("SPEECH388 beat=play since_play_s=0.00")

	# --- play -> first control (cinematic not skipped) ----------------------
	guard = 0
	while guard < 1800:
		await physics_frame
		guard += 1
		if is_instance_valid(explorer) and explorer.active:
			break
	print("SPEECH388 beat=control since_play_s=%.2f time_to_control_ms=%d active=%s" % [
		_stamp(), int(game.time_to_control_ms), str(explorer.active),
	])
	_check(explorer.active, "The opening cinematic hands control to the explorer")
	await _wait_caption_text("The way north is shut", 3.0)

	# --- opening route (same shortest route as qa_386_flow.gd, no glide) ----
	var opening = game.opening
	var sapling: Node3D = opening.spark_sapling
	var spark: Node3D = opening.spark
	await _walk_to(sapling.global_position + Vector3(0, 0, 2.2), 1.2, 30.0)
	if is_instance_valid(spark):
		for attempt in 5:
			await _real_zap_at(spark.global_position)
			if game.progress.discoveries.has("meadow-first-spark"):
				break
	_check(game.progress.discoveries.has("meadow-first-spark"), "The First Spark is freed with a real zap")

	var tangle := _ground_at(-7.8, 15.2)
	await _walk_to(tangle, 2.2, 40.0)
	await _frames(20)
	await _tap(KEY_Q)
	await _frames(3)
	_check(explorer.using_whisk, "Q switches to the Leafwhisk")
	var guard2 := 0
	while not opening.rescue_ready and guard2 < 12:
		guard2 += 1
		if opening.tangles.is_empty():
			break
		var vine_node: Node3D = opening.tangles[0]
		await _walk_to(vine_node.global_position, 1.5, 10.0)
		await _turn_to(vine_node.global_position, 0.15)
		_key(KEY_E, true)
		var before: int = opening.tangles.size()
		var inner := 0
		while inner < 150 and not opening.rescue_ready and opening.tangles.size() == before:
			await physics_frame
			inner += 1
		_key(KEY_E, false)
		await _frames(4)
	await _frames(10)
	print("SPEECH388 route=rescue ready=%s attempts=%d" % [str(opening.rescue_ready), guard2])
	_check(opening.rescue_ready, "Holding the Leafwhisk frees Mossy Puff")
	# 589: piece 509 puts the Leafwhisk away when the rescue ends; tap Q only if
	# some build leaves it in hand (588 fixed the same stale tap in the routes).
	_check(not explorer.using_whisk, "The Leafwhisk is put away when the rescue ends")
	if explorer.using_whisk:
		await _tap(KEY_Q)
	await _frames(150)
	var mossy: Vector3 = game.mossy_creature.global_position + Vector3.UP * 0.68
	await _walk_to(mossy, 3.4, 30.0)
	for attempt in 6:
		mossy = game.mossy_creature.global_position + Vector3.UP * 0.68
		await _real_zap_at(mossy)
		if game.progress.discoveries.has("meadow-sunbeam-mossy"):
			break
		await _walk_to(mossy, 2.6, 8.0)
	_check(game.progress.discoveries.has("meadow-sunbeam-mossy"), "The route wakes the first sunbeam")

	var trail := _ground_at(5.6, 13.2)
	await _walk_to(trail, 1.4, 40.0)
	await _turn_to(trail, 0.1)
	for attempt in 6:
		await _jump()
		await _frames(30)
		if game.progress.discoveries.has("meadow-sunbeam-trail"):
			break
		await _walk_to(trail, 0.9, 6.0)
	_check(game.progress.discoveries.has("meadow-sunbeam-trail"), "The route catches the floating sunbeam")

	var bud := _ground_at(0.0, 4.0)
	await _walk_to(bud + Vector3(0, 0, 5.0), 1.6, 40.0)
	var beam: Node3D = opening.beams.get("meadow-sunbeam-root")
	var bud_point: Vector3 = beam.global_position if is_instance_valid(beam) else bud + Vector3.UP * 6.2
	await _turn_to(bud_point, 0.06)
	await _pitch_to(bud_point)
	await _frames(6)
	for attempt in 6:
		await _real_zap_at(bud_point)
		if game.progress.discoveries.has("meadow-sunbeam-root"):
			break
	_check(game.progress.discoveries.has("meadow-sunbeam-root"), "The route looks up and wakes the third sunbeam")
	_check(game.progress.opening_ready(), "Three sunbeams complete the opening on the route")
	print("SPEECH388 beat=opening_ready since_play_s=%.2f sunbeams=%d" % [_stamp(), game.progress.sunbeam_count()])
	await _seconds(1.2)

	# --- the first lantern (Meadow zone lantern) ---------------------------
	var lantern = game.island.zone_lantern
	if not is_instance_valid(lantern):
		_check(false, "The Meadow carries its first lantern")
		_complete()
		return
	var lat: Vector3 = lantern.global_position
	var toward_spawn := Vector3(0.0, 0.0, 30.0) - lat
	toward_spawn.y = 0.0
	toward_spawn = toward_spawn.normalized()
	await _walk_to(lat + toward_spawn * 3.0, 1.0, 60.0)
	var lamp_point: Vector3 = lat + Vector3(0, 1.72, 0)
	# 589: since 491 the third-person shot follows the chase camera centre ray;
	# aim the shot the way the game aims it, then hold a real E (same fix as 588).
	_aim_shot_at(lamp_point)
	await _frames(10)
	_key(KEY_E, true)
	guard = 0
	while guard < 180 and not lantern.is_lantern_lit():
		await physics_frame
		guard += 1
	_key(KEY_E, false)
	await _frames(14)
	_check(lantern.is_lantern_lit(), "The first lantern catches on a real held zap")

	# --- the Grove portal ---------------------------------------------------
	var arch: Node3D = null
	for portal: Node3D in game.island.portals:
		if String(portal.get_meta("destination", "")) == "grove":
			arch = portal
	if arch == null:
		_check(false, "Meadow has a Grove portal")
		_complete()
		return
	# Wait out the speech that the lantern lit (382 order) and walk to the arch.
	await _seconds(1.6)
	await _walk_to(arch.global_position + toward_spawn * 5.8, 1.2, 25.0)
	await _walk_to(arch.global_position, 1.4, 14.0, func() -> bool: return game.travel_queued or str(game.island.id) != "meadow")
	guard = 0
	while guard < 1800:
		await process_frame
		guard += 1
		if str(game.island.id) == "grove" and not game.travel_queued:
			break
	print("SPEECH388 beat=grove_arrive since_play_s=%.2f zone=%s" % [_stamp(), str(game.island.id)])
	_check(str(game.island.id) == "grove", "The Grove portal arrives in Letterleaf Grove")
	guard = 0
	while guard < 900:
		await process_frame
		guard += 1
		if game.travel_veil == null:
			break
	await _seconds(1.0)
	await _shot("388-01-grove-arrival")
	print("SPEECH388 beat=grove_ready since_play_s=%.2f pos=%s cap=[%s] clip=%s prompt=[%s] hint=[%s]" % [
		_stamp(), str(explorer.global_position), str(game.hud.caption.text), str(game._voice_stream_id()),
		str(game.hud.prompt_text), str(game.hud.hint_text),
	])

	# --- Grove: the storybook wick -----------------------------------------
	var star = game.star_lantern
	var wick: Node3D = star.wick_root if is_instance_valid(star) else null
	if not is_instance_valid(wick):
		_check(false, "The Grove storybook wick exists")
		_complete()
		return
	var wpos: Vector3 = wick.global_position
	print("SPEECH388 route=wick at=(%.2f,%.2f,%.2f) from=%s" % [wpos.x, wpos.y, wpos.z, str(explorer.global_position)])
	# Walk up to the storybook from the south, the way the arrival path faces.
	await _walk_to(_ground_now(wpos.x - 1.2, wpos.z + 8.5), 0.8, 40.0)
	await _turn_to(wpos, 0.06)
	await _pitch_to(wpos)
	await _frames(8)
	await _shot("388-02-grove-approach")
	print("SPEECH388 beat=approach since_play_s=%.2f pos=%s cap=[%s] clip=%s" % [
		_stamp(), str(explorer.global_position), str(game.hud.caption.text), str(game._voice_stream_id()),
	])
	await _walk_to(_ground_now(wpos.x, wpos.z + 1.9), 0.35, 12.0, func() -> bool: return bool(star.carrying) or bool(game.progress.story.get("star-wick", false)))
	var got_wick: bool = bool(star.carrying) or bool(game.progress.story.get("star-wick", false))
	print("SPEECH388 route=wick_taken got=%s since_play_s=%.2f pos=%s" % [str(got_wick), _stamp(), str(explorer.global_position)])
	_check(got_wick, "Walking to the Grove storybook takes the star wick")
	var wt := await _wait_clip_start("opening-lantern-wick-take", arrival_s - 0.5, 12.0)
	await _seconds(1.2)
	await _shot("388-03-grove-wick-take")
	print("SPEECH388 beat=wick_take_speech since_play_s=%.2f started=%s cap=[%s] clip=%s" % [
		_stamp(), str(not wt.is_empty()), str(game.hud.caption.text), str(game._voice_stream_id()),
	])
	await _seconds(5.2)
	watch.track_queue = false

	# --- measurements and checks --------------------------------------------
	var end_s := _stamp()
	for row in rows:
		if int(row.get("shown_ms", -1)) < 0:
			row["shown_ms"] = int(round((end_s - float(row.get("start_s", end_s))) * 1000.0))
	for row in rows:
		print("SPEECH388 row clip=%s start_s=%.2f shown_ms=%d observed_ms=%d pre_roll_ms=%d len_ms=%d cap=[%s]" % [
			str(row.clip), float(row.start_s), int(row.shown_ms), int(row.get("observed_ms", row.shown_ms)),
			int(row.get("pre_roll_ms", 0)), int(row.clip_len_ms), str(row.cap),
		])
	var tol := 180
	var olg := _first_start("opening-lantern-grove", arrival_s - 0.5)
	var sga := _first_start("story-grove-arrive", arrival_s - 0.5)
	var hh := _first_start("hour-hint", arrival_s - 0.5)
	var wn := _first_start("opening-lantern-wick-near", arrival_s - 0.5)
	var wt_row := _first_start("opening-lantern-wick-take", arrival_s - 0.5)
	var sga_shown := int(sga.get("shown_ms", -1))
	var sga_len := int(sga.get("clip_len_ms", 6169))
	var sga_whole: bool = not sga.is_empty() and sga_shown >= sga_len - tol
	var olg_whole: bool = not olg.is_empty() and int(olg.get("shown_ms", -1)) >= int(olg.get("clip_len_ms", 0)) - tol
	var olg_superseded: bool = olg.is_empty() and sga_whole
	var hh_whole: bool = hh.is_empty() or int(hh.get("shown_ms", -1)) >= int(hh.get("clip_len_ms", 0)) - tol
	var wn_late: bool = not wn.is_empty() and float(wn.get("start_s", 0.0)) > wick_take_s + 0.05
	var wt_delay: float = (float(wt_row.get("start_s", 0.0)) - wick_take_s) if not wt_row.is_empty() else 999.0
	var wt_whole: bool = not wt_row.is_empty() and int(wt_row.get("shown_ms", -1)) >= int(wt_row.get("clip_len_ms", 0)) - tol
	var cut_cues: Array = []
	for row in rows:
		if float(row.start_s) >= arrival_s - 0.05 and _is_cue_name(str(row.clip)) and int(row.shown_ms) < int(row.clip_len_ms) - tol:
			cut_cues.append("%s(%d/%d)" % [str(row.clip), int(row.shown_ms), int(row.clip_len_ms)])
	print("MEASURE388 arrival_s=%.2f wick_take_s=%.2f opening_lantern_grove_started=%s shown_ms=%d whole=%s superseded=%s story_grove_arrive_start_s=%.2f shown_ms=%d len_ms=%d hour_hint_started=%s shown_ms=%d wick_near_started=%s start_s=%.2f shown_ms=%d wick_take_start_s=%.2f delay_s=%.2f shown_ms=%d len_ms=%d queue_max=%d queue_max_at_s=%.2f cut_cues=%s" % [
		arrival_s, wick_take_s, str(not olg.is_empty()), int(olg.get("shown_ms", -1)), str(olg_whole), str(olg_superseded),
		float(sga.get("start_s", -1.0)), sga_shown, sga_len,
		str(not hh.is_empty()), int(hh.get("shown_ms", -1)),
		str(not wn.is_empty()), float(wn.get("start_s", -1.0)), int(wn.get("shown_ms", -1)),
		float(wt_row.get("start_s", -1.0)), wt_delay, int(wt_row.get("shown_ms", -1)), int(wt_row.get("clip_len_ms", -1)),
		int(watch.queue_max), float(watch.queue_max_at), ",".join(cut_cues),
	])
	_check(olg_whole or olg_superseded, "opening-lantern-grove is heard whole, or is dropped in favour of a story-grove-arrive that plays whole (olg started=%s shown=%d ms, story-grove-arrive whole=%s)" % [
		str(not olg.is_empty()), int(olg.get("shown_ms", -1)), str(sga_whole),
	])
	_check(sga_whole, "story-grove-arrive is heard whole at the Grove (shown %d of %d ms)" % [sga_shown, sga_len])
	_check(hh_whole, "hour-hint is heard whole or dropped, never cut (started=%s shown=%d ms)" % [str(not hh.is_empty()), int(hh.get("shown_ms", -1))])
	_check(not wn_late, "opening-lantern-wick-near does not play after the wick is taken (started=%s start_s=%.2f wick_s=%.2f)" % [
		str(not wn.is_empty()), float(wn.get("start_s", -1.0)), wick_take_s,
	])
	_check(wt_delay >= -0.05 and wt_delay <= 2.5, "opening-lantern-wick-take starts within 2.5 s of the pickup (%.2f s)" % wt_delay)
	_check(wt_whole, "opening-lantern-wick-take is heard whole (shown %d of %d ms)" % [int(wt_row.get("shown_ms", -1)), int(wt_row.get("clip_len_ms", -1))])
	_check(cut_cues.is_empty(), "No hint or chatter cue is cut short at the Grove (%s)" % ",".join(cut_cues))
	_check(int(watch.queue_max) <= 1, "At most one pending line at the Grove (max queue depth %d at %.2f s)" % [int(watch.queue_max), float(watch.queue_max_at)])
	_complete()
