extends SceneTree

## 11.16 character-beat proof. The seven shipped beats are exercised once in a
## single save: Honey's nest, Wick's bench, Page Puff's ending, the two
## star-gated return props, and the new Bramble Puff / Snow Puff beats. Every
## page count is checked before and after a second trigger, and the two new
## beats are solved by walking into range, aiming and pressing the real E key.

const GAME := preload("res://world/meadow.tscn")
const PAGE_IDS := [
	AdventureSave.STORY_PAGE_HONEY_NEST,
	AdventureSave.STORY_PAGE_WICK_BENCH,
	AdventureSave.STORY_PAGE_GROVE_MOSSY,
	AdventureSave.STORY_PAGE_FALLS_FLIGHT,
	AdventureSave.STORY_PAGE_COVE_REVIEW,
	AdventureSave.STORY_PAGE_GROVE_BRAMBLE_NAP,
	AdventureSave.STORY_PAGE_PEAKS_WARM_INSIDE,
]

var game
var errors := 0
var base := "user://character-beats-%d" % Time.get_ticks_usec()
var mouse_look_moves := 0
var mouse_look_fallbacks := 0
## Radians of yaw per injected WINDOW pixel. Zero until a measurement lands: a
## constant here aims long because the saved slider and the window scale both
## move the live gain, and an unmeasured constant that reads like a measurement
## is worse than no number (pieces 200, 252). A run that cannot measure prints
## `LOOK_GAIN unmeasured` and then names the model it aims with.
var look_gain := 0.0
var look_gain_measured := false
var look_gain_model_spoken := false


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	game = GAME.instantiate()
	game.save_base = base
	root.add_child(game)
	await _frames(6)
	game._enter()
	await _frames(5)
	if is_instance_valid(game.cinematic) and game.cinematic.playing:
		game.cinematic.finish()
	# This guard tests page awards and precise zaps, not the camera; run it in
	# the first-person rig it was written on. qa_third_person.gd covers the
	# third-person aim and the toggle.
	if game.explorer.third_person:
		game.explorer.toggle_view()
		await _frames(3)
	await _measure_look_gain()
	await _wake_meadow()
	for page_id: String in PAGE_IDS:
		_check(AdventureSave.STORY_PAGE_IDS.has(page_id), "%s is an allow-listed Story page" % page_id)
	_check(AdventureSave.STORY_PAGE_IDS.has(AdventureSave.STORY_PAGE_GROVE_STARRY),
		"Page Puff's alternate ending is still allow-listed")
	_check(PAGE_IDS.size() == 7, "The beat inventory names seven beats")

	# Honey's nest: first zap pays once, second zap only retells.
	_check(game.honey_nest_target != null, "Honey's nest has its ordinary target")
	game.honey_nest_target.zap()
	await _frames(3)
	_check(game.progress.story_pages.has(AdventureSave.STORY_PAGE_HONEY_NEST), "Honey's nest pays its page")
	var count: int = game.progress.story_pages.size()
	game.honey_nest_target.zap()
	await _frames(2)
	_check(game.progress.story_pages.size() == count, "Honey's nest pays no second page")

	# Wick's bench in the Falls.
	game._travel("falls")
	await _frames(12)
	var bench: WickBench = game.island.wick_bench
	_check(bench != null and bench.target != null, "Wick's bench is built in the Falls")
	if bench != null:
		bench.target.zap()
		await _frames(2)
		_check(game.progress.story_pages.has(AdventureSave.STORY_PAGE_WICK_BENCH), "Wick's bench pays its page")
		count = game.progress.story_pages.size()
		bench.target.zap()
		await _frames(2)
		_check(game.progress.story_pages.size() == count, "Wick's bench pays no second page")

	# Page Puff's ending: one chosen page, and the choice cannot pay twice.
	game._travel("words")
	await _frames(12)
	var puff: PagePuffStory = game.island.page_story
	_check(puff != null and puff.targets.has(PagePuffStory.MOSSY), "Page Puff's two cards are built")
	if puff != null:
		puff.targets[PagePuffStory.MOSSY].zap()
		await _frames(2)
		_check(game.progress.story_pages.has(PagePuffStory.MOSSY), "Page Puff pays the chosen ending once")
		count = game.progress.story_pages.size()
		puff.targets[PagePuffStory.MOSSY].zap()
		puff.replay_target.zap()
		await _frames(2)
		_check(game.progress.story_pages.size() == count, "Retelling Page Puff pays no second page")

	# Bramble Puff: real approach, aim and E.
	game._travel("grove")
	await _frames(12)
	var grove_beat: CharacterBeat = game.island.character_beat
	_check(grove_beat != null and grove_beat.zone == "grove", "Bramble Puff's beat is built in the Grove")
	if grove_beat != null:
		_check(not grove_beat.earned and game.progress.story_pages.size() == 3, "The Grove beat starts unread")
		await _use_beat(grove_beat)
		_check(game.progress.story_pages.has(AdventureSave.STORY_PAGE_GROVE_BRAMBLE_NAP), "Bramble Puff pays its page")
		_check(grove_beat.sign.text == "THE THOROUGH NAP", "Bramble Puff's sign records the read beat")
		count = game.progress.story_pages.size()
		await _use_beat(grove_beat)
		_check(game.progress.story_pages.size() == count, "Bramble Puff pays no second page")
		_check(grove_beat.earned, "Bramble Puff stays earned")

	# Snow Puff: the same real surface, on the Peaks.
	game._travel("peaks")
	await _frames(12)
	var peaks_beat: CharacterBeat = game.island.character_beat
	_check(peaks_beat != null and peaks_beat.zone == "peaks", "Snow Puff's beat is built on the Peaks")
	if peaks_beat != null:
		await _use_beat(peaks_beat)
		_check(game.progress.story_pages.has(AdventureSave.STORY_PAGE_PEAKS_WARM_INSIDE), "Snow Puff pays its page")
		count = game.progress.story_pages.size()
		await _use_beat(peaks_beat)
		_check(game.progress.story_pages.size() == count, "Snow Puff pays no second page")

	# The two star-gated return beats. Earning the star in-session is not enough:
	# a rebuilt island that already carries the star is what builds the prop.
	game.progress.stars["falls"] = true
	game._travel("falls")
	await _frames(12)
	var flight: IslandKeepsake = game.island.keepsake
	_check(flight != null, "The Falls test flight appears when the saved star is present")
	if flight != null:
		await _use_target(flight.target)
		_check(game.progress.story_pages.has(AdventureSave.STORY_PAGE_FALLS_FLIGHT), "The test flight pays its page")
		count = game.progress.story_pages.size()
		flight.target.zap()
		await _frames(2)
		_check(game.progress.story_pages.size() == count, "The test flight pays no second page")
	game.progress.stars["cove"] = true
	game._travel("cove")
	await _frames(12)
	var review: IslandKeepsake = game.island.keepsake
	_check(review != null, "The Cove review stand appears when the saved star is present")
	if review != null:
		await _use_target(review.target)
		_check(game.progress.story_pages.has(AdventureSave.STORY_PAGE_COVE_REVIEW), "The review stand pays its page")
		count = game.progress.story_pages.size()
		review.target.zap()
		await _frames(2)
		_check(game.progress.story_pages.size() == count, "The review stand pays no second page")

	_check(game.progress.story_pages.size() == 7, "All seven beats paid exactly once (%d pages)" % game.progress.story_pages.size())
	var saved := AdventureSave.new(game.catalog, base)
	for page_id: String in PAGE_IDS:
		_check(saved.story_pages.has(page_id), "A reload keeps %s" % page_id)

	# A later island build sees the saved pages and restores the beat without a
	# second payment. This is the save-state trigger, not an in-memory flag.
	game._travel("grove")
	await _frames(12)
	var restored: CharacterBeat = game.island.character_beat
	_check(restored != null and restored.earned, "A rebuilt Grove restores Bramble Puff's earned state")
	count = game.progress.story_pages.size()
	if restored != null:
		await _use_beat(restored)
		_check(game.progress.story_pages.size() == count, "A restored Grove beat never pays twice")

	var preview := CharacterBeat.warm_preview(game, game.catalog)
	_check(preview.get_child_count() == 2, "Both character beats render in the covered warmup")
	preview.queue_free()
	await _frames(1)

	await _stop()
	_check(mouse_look_moves > 0, "The injected mouse-motion path moved the view")
	print("Character beats smoke: %d failure(s), mouse look moves=%d fallbacks=%d" % [errors, mouse_look_moves, mouse_look_fallbacks])
	quit(1 if errors else 0)


## The new beats are reached by walking, not by writing the final camera spot.
## Start outside range on the ordinary approach, hold forward through the real
## Explorer physics, then aim and press E. The keepsake targets keep the older
## direct-approach helper because their star-gated props are tested separately.
func _use_beat(beat: CharacterBeat) -> void:
	var target := beat.target
	var player: Explorer = game.explorer
	player.set_active(true)
	var forward := -target.global_transform.basis.z
	forward.y = 0
	if forward.length() < 0.01:
		forward = Vector3.FORWARD
	forward = forward.normalized()
	player.position = target.global_position + forward * 8.0
	await _frames(8)
	await _aim_at(target.global_position)
	var before := player.global_position
	Input.action_press("forward")
	for i in 180:
		await physics_frame
		if player.global_position.distance_to(target.global_position) < 5.2:
			break
	Input.action_release("forward")
	await _frames(5)
	_check(before.distance_to(player.global_position) > 1.0,
		"%s is reached by real walking, not a camera write" % beat.zone)
	_check(player.global_position.distance_to(target.global_position) < 6.0,
		"%s is inside the ordinary interaction range after the walk" % beat.zone)
	await _aim_at(target.global_position)
	_key(KEY_E, true)
	await _frames(3)
	_key(KEY_E, false)
	await _frames(17)


## One injected mouse motion, through the same event path the measurement and
## the aim both read, so a gain measured here is the gain this test aims with.
func _mouse_move(dx: float, dy: float) -> void:
	var motion := InputEventMouseMotion.new()
	motion.relative = Vector2(dx, dy)
	motion.position = Vector2(root.size) * 0.5
	root.push_input(motion)


## The window's stretch scale: Godot divides an injected pixel's motion by this
## before `Explorer._input` sees it, so the gain to aim with is the canvas gain
## over this number (piece 252).
func _window_scale() -> float:
	var canvas := float(root.get_visible_rect().size.x)
	return maxf(float(DisplayServer.window_get_size().x) / maxf(canvas, 1.0), 0.0001)


## Measure the live pixels-to-radians gain once, then put the view back. A run
## whose injection moves nothing says so and leaves `look_gain` at 0; it never
## prints the constant in a measurement's clothes (piece 252).
func _measure_look_gain() -> void:
	var player: Explorer = game.explorer
	player.qa_look_input = true
	# A windowed run can drop the first injection while the window is still
	# settling, so try three times before saying the view did not move.
	var turned := 0.0
	for attempt in 3:
		var before_yaw: float = player.rotation.y
		var before_lead: float = player.camera_lead_yaw
		_mouse_move(200.0, 0.0)
		for i in 8:
			await physics_frame
			if not is_equal_approx(player.rotation.y, before_yaw):
				break
		turned = absf(player.rotation.y - before_yaw)
		player.rotation.y = before_yaw
		player.camera_lead_yaw = before_lead
		await _frames(2)
		if turned > 0.0001:
			break
	if turned <= 0.0001:
		print("LOOK_GAIN unmeasured (200 injected pixels did not move the view, 3 attempts)")
		return
	look_gain = turned / 200.0
	look_gain_measured = true
	print("LOOK_GAIN per_px=%.6f source=measured sensitivity=%.2f" % [look_gain, player.sensitivity])


## The gain to inject with. The model is used only behind a printed marker, so a
## reader is never handed a guess that looks like a measurement.
func _aim_gain() -> float:
	if look_gain_measured:
		return look_gain
	var model := 0.0
	if is_instance_valid(game) and is_instance_valid(game.explorer):
		model = game.explorer.look_gain_per_pixel() / _window_scale()
	if not look_gain_model_spoken:
		look_gain_model_spoken = true
		print("LOOK_GAIN per_px=%.6f source=MODEL (unmeasured; step x slider / window scale %.4f)" % [
			model, _window_scale(),
		])
	return model


func _aim_at(point: Vector3) -> void:
	# Move the view through the same mouse-motion path a player uses; qa_look_input
	# keeps that path live even when a headless window has no captured mouse.
	var player: Explorer = game.explorer
	player.qa_look_input = true
	var gain := _aim_gain()
	var offset := point - player.global_position
	var want_yaw := atan2(-offset.x, -offset.z)
	for i in 16:
		var diff := wrapf(want_yaw - player.rotation.y, -PI, PI)
		if absf(diff) <= 0.04:
			break
		var before_yaw := player.rotation.y
		_mouse_move(-diff / maxf(gain, 0.0001), 0.0)
		await physics_frame
		if is_equal_approx(player.rotation.y, before_yaw):
			if absf(wrapf(want_yaw - player.rotation.y, -PI, PI)) > 0.04:
				mouse_look_fallbacks += 1
				player._look(Vector2(-diff / maxf(player.sensitivity, 0.0001), 0.0))
				await physics_frame
		else:
			mouse_look_moves += 1
	var yaw_left := wrapf(want_yaw - player.rotation.y, -PI, PI)
	if absf(yaw_left) > 0.04:
		player._look(Vector2(-yaw_left / maxf(player.sensitivity, 0.0001), 0.0))
		await physics_frame
	# Pitch is look_pitch, the state the look input sets. The chase camera
	# rewrites camera.rotation.x every physics frame, so that child rotation is
	# not a state either view can be aimed with.
	var camera_offset := point - (player.global_position + Vector3(0, 1.45, 0))
	var want_pitch := atan2(camera_offset.y, Vector2(camera_offset.x, camera_offset.z).length())
	for i in 16:
		var diff := want_pitch - player.look_pitch
		if absf(diff) <= 0.03:
			break
		var before_pitch := player.look_pitch
		_mouse_move(0.0, -diff / maxf(gain, 0.0001))
		await physics_frame
		if is_equal_approx(player.look_pitch, before_pitch):
			if absf(want_pitch - player.look_pitch) > 0.03:
				mouse_look_fallbacks += 1
				player._look(Vector2(0.0, -diff / maxf(player.sensitivity, 0.0001)))
				await physics_frame
		else:
			mouse_look_moves += 1
	var pitch_left := want_pitch - player.look_pitch
	if absf(pitch_left) > 0.03:
		player._look(Vector2(0.0, -pitch_left / maxf(player.sensitivity, 0.0001)))
		await physics_frame


func _use_target(target: ZapTarget) -> void:
	var player: Explorer = game.explorer
	player.set_active(true)
	var forward := -target.global_transform.basis.z
	forward.y = 0
	if forward.length() < 0.01:
		forward = Vector3.FORWARD
	forward = forward.normalized()
	player.position = target.global_position + forward * 5.2
	await _frames(7)
	await _aim_at(target.global_position)
	_key(KEY_E, true)
	await _frames(3)
	_key(KEY_E, false)
	await _frames(17)


func _wake_meadow() -> void:
	game.opening.rescue_ready = true
	for beam: String in ["meadow-sunbeam-mossy", "meadow-sunbeam-trail", "meadow-sunbeam-root"]:
		game.opening.collect(beam)
	game._set_opening_visibility()
	await _frames(6)


func _key(code: Key, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.pressed = pressed
	Input.parse_input_event(event)
	Input.flush_buffered_events()


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _check(ok: bool, message: String) -> void:
	if ok:
		return
	errors += 1
	printerr("FAIL: " + message)


func _stop() -> void:
	if is_instance_valid(game):
		game.queue_free()
	await process_frame
	for slot in 2:
		DirAccess.remove_absolute("%s-%d.json" % [base, slot])
