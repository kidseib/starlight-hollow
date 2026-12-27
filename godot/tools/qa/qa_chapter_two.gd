extends "res://tools/qa/qa_base.gd"

## Chapter 2 on its own, from the Meadow spawn.
##
## The opening-loop probe already measures chapter 1 honestly; its return walk
## across the whole Words island is a second, unrelated route that kept timing
## out, so chapter 2 never ran. This harness starts where chapter 2 lives: the
## Meadow spawn, a save where chapter 1 is already done. It changes nothing in
## the shipped game — it writes the same story flags a returning child has.
##
## It proves four things in one cold run:
##   1. before chapter 1 is done, the lantern neither asks nor accepts a zap;
##   2. the ask appears in words, then a *different* hint names the button;
##   3. a real zap pays off, and one still shows the lit post and the first
##      sleeping lantern awake together;
##   4. the flag reaches disk, a reload keeps it, and the ask does not re-fire.

class PayoffProbe:
	extends Node
	var watching := false
	var last_usec := 0
	var lantern: Node
	var samples: Array[Dictionary] = []
	var prev_paid := false
	var first_paid_ms := -1.0

	func _process(_delta: float) -> void:
		if not watching:
			last_usec = 0
			return
		var now := Time.get_ticks_usec()
		if last_usec > 0:
			# Same rule as chapter 1's probe: the sample remembers whether the
			# lantern was already paid on that frame, and only paid frames are
			# counted. The walk-up frames are a different cost.
			var ms := float(now - last_usec) / 1000.0
			var paid_now: bool = is_instance_valid(lantern) and bool(lantern.paid)
			samples.append({"ms": ms, "paid": paid_now})
			# 637: the first paid sample is the payoff frame itself (the frame
			# the hold finishes and paid flips), named so its number is known
			# even when it is under budget.
			if paid_now and not prev_paid:
				first_paid_ms = ms
			prev_paid = paid_now
			if ms > 22.2 and paid_now:
				print("CHAPTER2_OVER ms=%.2f waking=%s t=%d" % [ms, str(lantern.get("waking")), Time.get_ticks_msec()])
		last_usec = now

	func mark() -> void:
		samples.clear()
		prev_paid = false
		first_paid_ms = -1.0
		last_usec = Time.get_ticks_usec()
		watching = true

	func paid_max() -> float:
		var worst := 0.0
		for sample in samples:
			if bool(sample.paid):
				worst = maxf(worst, float(sample.ms))
		return worst

	func paid_over() -> int:
		var count := 0
		for sample in samples:
			if bool(sample.paid) and float(sample.ms) > 22.2:
				count += 1
		return count

	func paid_samples() -> int:
		var count := 0
		for sample in samples:
			if bool(sample.paid):
				count += 1
		return count


var lantern: Node3D
var probe: PayoffProbe
var route_start := 0
var gate_done_seconds := -1.0
var ask_queued_seconds := -1.0
var ask_seconds := -1.0
var hint_seconds := -1.0
var payoff_seconds := -1.0
var interactions := 0
var fun_before := 0


var control_ok := false


func _scenario() -> void:
	await _wait_control()
	if not control_ok:
		return
	# 637: this probe drives the keyboard and mouse path (KEY_E hold, mouse
	# look). A host that reports a touchscreen boots the explorer in touch mode,
	# where a key hold does not zap; pin the desktop mode like qa_340 and
	# qa_opening_loop do.
	explorer.touch_mode = false
	# One clock from the moment the child can move: the gate proof below is part
	# of the cold start, and is reported separately rather than hidden.
	route_start = Time.get_ticks_msec()
	# A second process launching against the save the first one left: the only
	# test that matches what a child does when they come back after quitting.
	if OS.get_environment("STARLIGHT_QA_RESUME") == "1":
		await _resume_check()
		return
	lantern = game.meadow_return_lantern
	if not is_instance_valid(lantern):
		_check(false, "Meadow builds the chapter 2 lantern")
		return
	# The product default, kept honest if an earlier run left captions off.
	game.hud.captions_enabled = true
	fun_before = int(game.island.fun_pass.interactions) if is_instance_valid(game.island) and is_instance_valid(game.island.fun_pass) else 0

	# 1. The gate. Spawn is ~8.9 m from the post, inside the ask radius, so a
	# child who never finishes chapter 1 must stand here and get nothing.
	# Walk right up to a shut gate: this is the strongest form of the rule.
	var gated_at := lantern.global_position + Vector3(1.3, 0.0, 1.7)
	gated_at.y = game.island._ground_at(gated_at.x, gated_at.z)
	await _walk_to(gated_at, 1.4, 25.0)
	await _seconds(3.0)
	_check(not bool(lantern.asked_once), "Before chapter 1 the lantern does not ask, even standing at it")
	_check(lantern.target == null, "Before chapter 1 the little lantern has no live zap target")
	_check(not bool(game.progress.story.get("star-lantern-lit", false)), "A cold run must start on a fresh save base: this one already has chapter 1 done (set STARLIGHT_QA_SAVE_BASE to a new value, or unset STARLIGHT_QA_KEEP_SAVE)")
	await _capture("chapter2-gated")

	# 2. A returning child: chapter 1 is done on the save, so the arc opens.
	game.progress.story["star-lantern-lit"] = true
	game.progress.story["star-wick"] = true
	game.progress.write()
	game.star_lantern.refresh_island(game.island)
	game.star_lantern._apply_lit()
	gate_done_seconds = (Time.get_ticks_msec() - route_start) / 1000.0
	probe = PayoffProbe.new()
	probe.lantern = lantern
	root.add_child(probe)

	# Walk in like a child: the post is 8.9 m from spawn, just outside the ask
	# radius, so the ask has to be earned by approaching rather than handed over.
	# Stand back far enough that the post is a prop, not a wall of light: the
	# first pass shot from 1.6 m and the lit paper filled a third of the frame.
	var near := lantern.global_position + Vector3(2.8, 0.0, 3.4)
	near.y = game.island._ground_at(near.x, near.z)
	await _walk_to(near, 1.6, 25.0)
	# Every spoken line is a shipped clip. If one is missing the game is silent
	# on the most important beat, so the harness asks for the file itself.
	for clip_id: String in ["meadow-return-ask", "meadow-return-hint", "meadow-return-lit"]:
		_check(ResourceLoader.exists("res://assets/adventure_voice/%s.ogg" % clip_id), "The baked clip %s ships with the build" % clip_id)
	for i in 300:
		if bool(lantern.asked_once):
			break
		await _frames(1)
	if not bool(lantern.asked_once):
		_check(false, "With chapter 1 done the little lantern asks on approach")
		return
	interactions += 1
	# `asked_once` flips when the ask fires and enters the queue; the caption can
	# still be holding the opening's line, so the two times differ and both are
	# recorded. The hint's own dwell starts at the fire, not at the caption.
	ask_queued_seconds = (Time.get_ticks_msec() - route_start) / 1000.0
	# The opening's own line can still be on the caption when the ask is queued
	# behind it. Wait for the ask to hold the caption, then time and shoot it.
	var ask_caption := ""
	for i in 1500:
		ask_caption = str(game.hud.caption.text)
		if ask_caption.to_lower().contains("little lantern"):
			break
		await _frames(1)
	ask_seconds = (Time.get_ticks_msec() - route_start) / 1000.0
	var ask_visible: bool = game.hud.caption_card.visible and ask_caption.to_lower().contains("little lantern")
	_check(ask_visible, "The ask is visible in words (caption='%s')" % ask_caption)
	var voice_was_playing := false
	for i in 90:
		if game.voice.playing:
			voice_was_playing = true
			break
		await _frames(1)
	_check(voice_was_playing, "The ask is actually spoken, not only captioned")
	await _capture("chapter2-ask")

	# 3. The hint has to arrive by itself and escalate, not repeat.
	for i in 1200:
		if bool(lantern.hinted_once):
			break
		await _frames(1)
	if not bool(lantern.hinted_once):
		_check(false, "Standing still escalates to the hint")
		return
	var hint_caption := ""
	for i in 1500:
		hint_caption = str(game.hud.caption.text)
		if hint_caption.to_lower().contains("hold e"):
			break
		await _frames(1)
	hint_seconds = (Time.get_ticks_msec() - route_start) / 1000.0
	interactions += 1
	_check(hint_caption.to_lower().contains("hold e"), "The hint names the key and the verb (caption='%s')" % hint_caption)
	_check(not hint_caption.to_lower().contains("climb up to the sleeping one"), "The hint is not the ask repeated")
	await _capture("chapter2-hint")

	# 4. The verb is hold, not a tap, and the payoff is the flame travelling.
	var paper: Vector3 = lantern.global_position + Vector3(0.58, 1.78, 0)
	probe.mark()
	var aimed := false
	for attempt in 8:
		await _aim_at(paper)
		if lantern.target != null and explorer.aim.is_colliding() and explorer.aim.get_collider() == lantern.target:
			aimed = true
			break
	_check(aimed, "The paper sits on the real aim ray")
	_key(KEY_E, true)
	await _seconds(0.45)
	_check(not bool(lantern.paid) and float(lantern.hold) > 0.25, "A tap does not pay it: holding is a different verb (hold=%.2f)" % float(lantern.hold))
	# The same flag touch and pad set, not a keyboard-only read of the action.
	_check(bool(explorer.zap_held()), "The hold reads the shared zap input (explorer.zap_held)")
	_key(KEY_E, false)
	await _seconds(0.5)
	_check(not bool(lantern.paid) and float(lantern.hold) < 0.5, "Releasing early cools the hold instead of leaving it primed (hold=%.2f)" % float(lantern.hold))
	_key(KEY_E, true)
	for i in 300:
		if bool(lantern.paid):
			break
		await _frames(1)
	_key(KEY_E, false)
	if not bool(lantern.paid):
		_check(false, "Holding on the little lantern pays it off")
		return
	payoff_seconds = (Time.get_ticks_msec() - route_start) / 1000.0
	interactions += 2
	_check(is_instance_valid(lantern.mote) and bool(lantern.mote.visible), "The flame leaves the post on the paid frame")
	# No still of the flight: at four metres the departing spark is a dot, and a
	# picture that does not show the thing would be worse evidence than none. The
	# journey is asserted by position and by the wake on arrival instead.
	await _seconds(0.9)
	if is_instance_valid(lantern.mote) and is_instance_valid(game.star_lantern) and game.star_lantern.next_wants.get_child_count() > 0:
		var target_pt: Vector3 = game.star_lantern.next_wants.get_child(0).global_position
		var travelled: float = lantern.mote.global_position.distance_to(target_pt)
		var started: float = (lantern.global_position + Vector3(0.58, 1.78, 0)).distance_to(target_pt)
		_check(bool(lantern.mote.visible) and travelled < started - 15.0, "The flame is in the air, closing on the sleeper (%.1f m left)" % travelled)
	var sky_awake := false
	var sky_point := Vector3.ZERO
	if is_instance_valid(game.star_lantern) and is_instance_valid(game.star_lantern.next_wants) and game.star_lantern.next_wants.get_child_count() > 0:
		var first: Node3D = game.star_lantern.next_wants.get_child(0)
		sky_point = first.global_position
		# The wake is the flame arriving, not the button: wait for the flight.
		for i in 300:
			if first.has_meta("awake"):
				break
			await _frames(1)
		sky_awake = first.has_meta("awake")
	_check(sky_awake, "The flame lands and wakes the first sleeping return lantern")
	_check(game.progress.story.get("meadow-return-lit", false), "The payoff writes its own story flag")
	_check(_latest_disk_story().has("meadow-return-lit"), "The payoff reaches the disk checkpoint")

	# One still that has to hold both halves: the lit post in front, the first
	# sleeper awake above it. Aim between them and assert both project on screen.
	var mid := (paper + sky_point) * 0.5
	await _turn_to(mid, 0.05)
	await _pitch_to(mid)
	await _seconds(0.3)
	var camera := explorer.camera
	var post_screen := camera.unproject_position(paper)
	var sky_screen := camera.unproject_position(sky_point)
	var rect := camera.get_viewport().get_visible_rect()
	var both_on_screen: bool = rect.has_point(post_screen) and rect.has_point(sky_screen) and not camera.is_position_behind(sky_point)
	_check(both_on_screen, "The payoff still holds the lit post and the sky lantern (post %s, sky %s)" % [str(post_screen.round()), str(sky_screen.round())])
	await _capture("chapter2-payoff")
	# The payoff window ends here, exactly like chapter 1's: the frames after the
	# reveal, not the walk that follows it.
	probe.watching = false

	# A second, wider look at the sleeper itself: step back onto the open path so
	# a tree canopy cannot stand between the camera and the thing that changed.
	# The walk to the wide view is its own window: first draws of the wider
	# meadow belong to the walk, and reporting them as a payoff frame would be
	# the same mistake this project keeps catching.
	var wide_probe := PayoffProbe.new()
	wide_probe.lantern = lantern
	root.add_child(wide_probe)
	wide_probe.mark()
	var wide := lantern.global_position + Vector3(7.5, 0.0, 7.5)
	wide.y = game.island._ground_at(wide.x, wide.z)
	await _walk_to(wide, 2.0, 25.0)
	await _turn_to(sky_point, 0.05)
	await _pitch_to(sky_point)
	await _seconds(0.3)
	var sky_hit := PhysicsRayQueryParameters3D.create(camera.global_position, sky_point, 1)
	var sky_block: Dictionary = game.get_world_3d().direct_space_state.intersect_ray(sky_hit)
	var sky_clear: bool = sky_block.is_empty()
	var sky_on_screen: bool = rect.has_point(camera.unproject_position(sky_point)) and not camera.is_position_behind(sky_point)
	print("CHAPTER2_SKY point=%s screen=%s dist=%.1f post=%s" % [str(sky_point.round()), str(camera.unproject_position(sky_point).round()), camera.global_position.distance_to(sky_point), str(paper.round())])
	_check(sky_on_screen, "The first sleeper is on the camera in the wide still") 
	_check(sky_clear, "The first sleeper is not hidden behind scenery from the wide still")
	_check(bool(lantern.paid), "The lit post stays lit for the wide still")
	await _capture("chapter2-payoff-sky")
	wide_probe.watching = false
	print("CHAPTER2_WIDE max=%.2f over=%d samples=%d (walk to the wide view, reported apart from the payoff)" % [wide_probe.paid_max(), wide_probe.paid_over(), wide_probe.paid_samples()])

	# 5. Reload: same save file, a fresh lantern node. It must arrive lit, must
	# not ask again, and must not expose a second zap.
	var reload := AdventureSave.new(game.catalog, str(game.save_base) + "-qa-ch2-reload")
	reload.story["meadow-return-lit"] = true
	reload.story["star-lantern-lit"] = true
	reload.write()
	var again := AdventureSave.new(game.catalog, str(game.save_base) + "-qa-ch2-reload")
	_check(bool(again.story.get("meadow-return-lit", false)), "A reload keeps meadow-return-lit instead of losing it")
	var fresh: Node3D = preload("res://world/adventure/meadow_lantern.gd").new()
	fresh.name = "ReloadedReturnLantern"
	# setup before add_child: `_ready` reads the save, and it needs the game ref.
	fresh.setup(game, explorer, game.star_lantern)
	root.add_child(fresh)
	await _frames(3)
	_check(bool(fresh.paid), "A reloaded lantern arrives already paid")
	_check(not bool(fresh.asked_once), "A reloaded lantern does not ask a second time")
	_check(fresh.target == null, "A reloaded lantern has no second zap target")
	fresh.queue_free()
	for slot in 2:
		var path := "%s-%d.json" % [str(game.save_base) + "-qa-ch2-reload", slot]
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)
	# The moment after the payoff: stand back so the lit post is a thing in the
	# world, not a detail at the edge of the frame.
	await _seconds(0.4)
	await _capture("chapter2-after")

	var fun: int = int(game.island.fun_pass.interactions) - fun_before if is_instance_valid(game.island) and is_instance_valid(game.island.fun_pass) else 0
	var total := interactions + fun
	var per_minute := 0.0 if payoff_seconds <= 0.0 else float(total) * 60.0 / payoff_seconds
	print("CHAPTER2_LEDGER ask=%.1f hint=%.1f payoff=%.1f gap_ask_hint=%.1f gap_hint_payoff=%.1f interactions=%d fun=%d per_minute=%.1f paid_frame=%.2f payoff_frame_max=%.2f payoff_over=%d paid_samples=%d" % [
		ask_seconds, hint_seconds, payoff_seconds, hint_seconds - ask_seconds, payoff_seconds - hint_seconds,
		total, fun, per_minute, probe.first_paid_ms, probe.paid_max(), probe.paid_over(), probe.paid_samples(),
	])
	_check(payoff_seconds < 120.0, "The chapter 2 route reaches its payoff inside two minutes (%.1f s)" % payoff_seconds)
	_check(probe.paid_over() == 0, "The chapter 2 payoff has no frame over budget (max %.1f ms over %d paid frames)" % [probe.paid_max(), probe.paid_samples()])
	_check(total >= 3, "The chapter 2 route contains real interactions (%d)" % total)
	print("CHAPTER2_CLOCK control_to_gate_end=%.1f s ask_queued=%.1f s ask_shown=%.1f s hint=%.1f s payoff=%.1f s" % [gate_done_seconds, ask_queued_seconds, ask_seconds, hint_seconds, payoff_seconds])
	print("CHAPTER2_RETURNING (chapter 1 already done, from that moment): ask_queued=%.1f s ask_shown=%.1f s hint=%.1f s payoff=%.1f s" % [ask_queued_seconds - gate_done_seconds, ask_seconds - gate_done_seconds, hint_seconds - gate_done_seconds, payoff_seconds - gate_done_seconds])
	# 637: stamp the probe's own end, like qa_first_fifteen and qa_opening_loop;
	# it never called this, so the base guard always added a false red.
	_complete()


## Second boot on the save the first run left behind (STARLIGHT_QA_RESUME=1).
func _resume_check() -> void:
	lantern = game.meadow_return_lantern
	if not is_instance_valid(lantern):
		_check(false, "A resumed boot builds the chapter 2 lantern")
		return
	await _seconds(2.0)
	_check(bool(game.progress.story.get("star-lantern-lit", false)), "A resumed save still has chapter 1 done")
	_check(bool(game.progress.story.get("meadow-return-lit", false)), "A resumed save still has the second payoff")
	_check(bool(lantern.paid), "A resumed boot arrives with the lantern already paid")
	_check(not bool(lantern.asked_once), "A resumed boot does not ask the second question again")
	_check(lantern.target == null, "A resumed boot exposes no second zap target")
	var sky_awake := false
	if is_instance_valid(game.star_lantern) and is_instance_valid(game.star_lantern.next_wants) and game.star_lantern.next_wants.get_child_count() > 0:
		sky_awake = game.star_lantern.next_wants.get_child(0).has_meta("awake")
	_check(sky_awake, "A resumed boot keeps the first sleeper awake")
	var paper: Vector3 = lantern.global_position + Vector3(0.58, 1.78, 0)
	await _turn_to(paper, 0.06)
	await _pitch_to(paper)
	await _seconds(0.3)
	await _capture("chapter2-resumed")
	print("CHAPTER2_RESUME paid=%s asked=%s target=%s sky_awake=%s" % [str(lantern.paid), str(lantern.asked_once), str(lantern.target == null), str(sky_awake)])


func _wait_control() -> void:
	for i in 120:
		await _frames(1)
	if is_instance_valid(game.cinematic) and game.cinematic.playing:
		await _tap(KEY_ENTER)
	for i in 1200:
		if explorer.active:
			break
		await _frames(1)
	control_ok = explorer.active
	_check(control_ok, "The cold open hands control to the explorer")


func _aim_at(point: Vector3) -> void:
	# 637: the old copy aimed the child's head with _turn_to/_pitch_to and then
	# read the camera's forward. In the default third-person view the game aims
	# along the chase camera's centre ray (explorer.gd, piece 491), which starts
	# 4 m behind, 1.8 m up and 0.85 m to the side of the head; a head aim leaves
	# that ray off the paper. Solve the shot the way 497 does (qa_base
	# `_aim_shot_at`) and let the chase camera snap onto it. First person keeps
	# the head aim.
	for attempt in 3:
		if explorer.third_person:
			_aim_shot_at(point)
		else:
			await _turn_to(point, 0.02)
			await _pitch_to(point)
		for i in 6:
			await physics_frame
		var forward := -explorer.camera.global_transform.basis.z
		var want := (point - explorer.camera.global_position).normalized()
		var dot := forward.dot(want)
		var aim_hit := explorer.aim.is_colliding() and explorer.aim.get_collider() != null
		print("AIM2 third_person=%s attempt=%d dot=%.4f aim_hit=%s collider=%s" % [
			str(explorer.third_person), attempt + 1, dot, str(aim_hit),
			str(explorer.aim.get_collider().name) if aim_hit else "-",
		])
		if dot > 0.995:
			break
	await _frames(2)


func _latest_disk_story() -> Array:
	var best_revision := -1
	var best_story: Array = []
	for slot in 2:
		var path := "%s-%d.json" % [str(game.progress.base), slot]
		var raw := FileAccess.get_file_as_string(path)
		if raw.is_empty():
			continue
		var parser := JSON.new()
		if parser.parse(raw) != OK or not parser.data is Dictionary:
			continue
		var data: Dictionary = parser.data
		var revision := int(data.get("revision", -1))
		var story: Variant = data.get("story", [])
		if revision > best_revision and story is Array:
			best_revision = revision
			best_story = story
	return best_story
