extends "res://tools/qa/qa_base.gd"

## Piece 636 probe: the first minutes on a fresh save, through the real Play
## path. It records the time from control to the first pickup, the vines, the
## first sunbeam and the first sign, every prompt / hint / caption line the
## child is shown, stills at fixed poses, and frame time around the events.
## Run: godot --audio-driver Dummy --resolution 1920x1050 --qa-no-focus-pause
##      --path godot --script res://tools/qa/qa_636_first_fifteen.gd -- <out-dir>

var control_ms := 0
var first_pickup_ms := 0
var rescue_ms := 0
var first_sunbeam_ms := 0
var first_sign_ms := 0
var timeline: Array[String] = []
var last_lines := {"prompt": "", "hint": "", "caption": "", "guide": ""}
var frame_watching := false
var frame_samples: Array[float] = []
var frame_last_usec := 0
var frame_reports: Array[String] = []
var at_vines_prompt := ""
var at_vines_guide := ""
var pad_guide_prompt := ""
var pad_vine_prompt := ""
var done_title := ""
var done_sub := ""
var done_timer := 0.0
var sign_done_caption := ""


func _process(_delta: float) -> bool:
	if not is_instance_valid(game) or not is_instance_valid(explorer) or not is_instance_valid(game.hud):
		return false
	var now_ms := Time.get_ticks_msec()
	if explorer.active and control_ms == 0:
		control_ms = now_ms
	if frame_watching and explorer.active:
		var usec := Time.get_ticks_usec()
		if frame_last_usec > 0:
			frame_samples.append(float(usec - frame_last_usec) / 1000.0)
		frame_last_usec = usec
	if control_ms == 0 or not explorer.active:
		return false
	var t := float(now_ms - control_ms) / 1000.0
	var hud = game.hud
	var prompt := str(hud.prompt_text)
	if prompt != last_lines.prompt:
		last_lines.prompt = prompt
		if not prompt.is_empty():
			timeline.append("%.1fs prompt='%s'" % [t, prompt])
	var hint := str(hud.hint_text)
	if hint != last_lines.hint:
		last_lines.hint = hint
		if not hint.is_empty():
			timeline.append("%.1fs hint='%s'" % [t, hint])
	var caption := str(hud.caption.text) if hud.caption_card.visible else ""
	if caption != last_lines.caption:
		last_lines.caption = caption
		if not caption.is_empty():
			timeline.append("%.1fs caption='%s'" % [t, caption])
	var guide := ""
	if hud.guide_active:
		guide = "%s | %s | %s | %s" % [hud.guide_title, hud.guide_objective, hud.guide_step, hud.guide_prompt]
	if guide != last_lines.guide:
		last_lines.guide = guide
		if not guide.is_empty():
			timeline.append("%.1fs card='%s'" % [t, guide])
	if first_pickup_ms == 0 and is_instance_valid(game.island) and is_instance_valid(game.island.fun_pass) and game.island.fun_pass.taken_count > 0:
		first_pickup_ms = now_ms
		timeline.append("%.1fs FIRST_PICKUP" % t)
	if rescue_ms == 0 and is_instance_valid(game.opening) and game.opening.rescue_ready:
		rescue_ms = now_ms
		timeline.append("%.1fs VINES_FREE" % t)
	if first_sunbeam_ms == 0 and is_instance_valid(game.progress) and game.progress.sunbeam_count() >= 1:
		first_sunbeam_ms = now_ms
		timeline.append("%.1fs FIRST_SUNBEAM" % t)
	if first_sign_ms == 0 and is_instance_valid(game.progress) and game.progress.solved.size() >= 1:
		first_sign_ms = now_ms
		timeline.append("%.1fs FIRST_SIGN" % t)
	return false


func _rr(r: Rect2) -> String:
	return "(%d,%d %dx%d)" % [roundi(r.position.x), roundi(r.position.y), roundi(r.size.x), roundi(r.size.y)]


## Fast engine grab with no 0.5 s wait, for frame-by-frame banner stills.
func _snap(name: String) -> void:
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	img.save_png(out_dir.path_join(name + ".png"))


func _frames_sample(label: String, count: int, event := false) -> void:
	frame_samples.clear()
	frame_last_usec = 0
	frame_watching = true
	for i in count:
		await _frames(1)
	frame_watching = false
	var n := frame_samples.size()
	if n == 0:
		return
	var total := 0.0
	var worst := 0.0
	var over := 0
	var sorted := frame_samples.duplicate()
	sorted.sort()
	for ms in frame_samples:
		total += ms
		worst = maxf(worst, ms)
		if ms > 22.2:
			over += 1
	var mean := total / float(n)
	var p95: float = sorted[clampi(int(ceil(float(n) * 0.95)) - 1, 0, n - 1)]
	var first: float = frame_samples[0]
	var line := "FRAMES636 %s kind=%s frames=%d mean=%.2f p95=%.2f max=%.2f over22=%d first=%.2f" % [label, "event" if event else "idle", n, mean, p95, worst, over, first]
	frame_reports.append(line)
	print(line)


func _begin_route() -> void:
	await _tap(KEY_ENTER)
	for i in 140:
		await _frames(1)
		if explorer.active:
			break
	if not explorer.active and is_instance_valid(game.cinematic) and game.cinematic.playing:
		game.cinematic.finish()
		paused = false
		for i in 120:
			await _frames(1)
			if explorer.active:
				break
	for i in 12:
		await _frames(1)
		if explorer.active:
			break
	await _frames(10)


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


func _duration(from_ms: int) -> float:
	return 0.0 if from_ms <= 0 or control_ms <= 0 else float(from_ms - control_ms) / 1000.0


func _scenario() -> void:
	await _begin_route()
	var control_ready := explorer.active
	_check(control_ready, "the opening leaves the explorer in control")
	if not control_ready:
		if is_instance_valid(game.cinematic) and game.cinematic.playing:
			game.cinematic.finish()
		_ensure_playing()
		if not explorer.active:
			explorer.set_active(true)
		paused = false
		await _frames(50)
	game.hud.captions_enabled = true
	await _seconds(0.4)
	await _frames_sample("spawn", 40)
	await _capture("636-spawn")

	# The first pickup: walk straight at the nearest one on the path to the vines.
	var fp = game.island.fun_pass
	if fp != null and not fp.pickups.is_empty() and is_instance_valid(fp.pickups[0].node):
		var at: Vector3 = fp.pickups[0].node.global_position
		var ground := Vector3(at.x, game.island._ground_at(at.x, at.z), at.z)
		var ok: bool = await _walk_to(ground, 0.5, 14.0)
		await _frames(2)
		await _capture("636-first-pickup")
		print("PROBE636 first_pickup reached=%s at=%.1f s" % [str(ok), _duration(first_pickup_ms)])
	_check(first_pickup_ms > 0 and _duration(first_pickup_ms) <= 60.0, "the first pickup lands inside a minute of control (%.1f s)" % _duration(first_pickup_ms))

	# The vines: walk to them, look at them, read the prompt, press Q.
	var vines: Vector3 = game.opening.beams["meadow-sunbeam-mossy"].global_position
	var vine_ground := Vector3(vines.x, game.island._ground_at(vines.x, vines.z), vines.z)
	var walk_done: bool = await _walk_to(vine_ground, 2.4, 20.0)
	await _turn_to(vines, 0.10)
	await _pitch_to(vines)
	await _frames(8)
	var before_q: String = str(game.hud.prompt_text)
	if at_vines_prompt.is_empty():
		at_vines_prompt = before_q
		at_vines_guide = game.hud.guide_prompt
	# Pad and touch words for the two first-minute lines (pure text transform).
	var pad_was: bool = game.hud.pad_active
	game.hud.pad_active = true
	pad_guide_prompt = game.hud._device_words(at_vines_guide)
	pad_vine_prompt = game.hud._device_words("Q  Take out the Leafwhisk")
	game.hud.pad_active = pad_was
	await _capture("636-at-vines")
	if game.has_method("_at_vines"):
		var poll_start := Time.get_ticks_usec()
		var sink := 0
		for i in 10000:
			if game._at_vines(game.opening):
				sink += 1
		var poll_us := float(Time.get_ticks_usec() - poll_start) / 10000.0
		print("PROBE636 at_vines_poll_us_per_call=%.3f sink=%d" % [poll_us, sink])
	# Mid-jump: does a prompt stay up while the child is off the floor?
	_key(KEY_SPACE, true)
	await _frames(3)
	_key(KEY_SPACE, false)
	var air_frames := 0
	var air_prompt := 0
	var air_text := ""
	for i in 28:
		await _frames(1)
		if not explorer.is_on_floor():
			air_frames += 1
			var now_prompt := str(game.hud.prompt_text)
			if not now_prompt.is_empty():
				air_prompt += 1
				air_text = now_prompt
	print("PROBE636 midjump air_frames=%d prompt_shown_in_air=%d prompt='%s' at_vines=%s" % [air_frames, air_prompt, air_text, str(game.has_method("_at_vines") and game._at_vines(game.opening))])
	await _seconds(0.4)
	if not explorer.using_whisk:
		await _tap(KEY_Q)
	await _frames(4)
	frame_samples.clear()
	frame_last_usec = 0
	frame_watching = true
	var waited := 0
	while not game.opening.rescue_ready and waited < 600:
		await _frames(1)
		waited += 1
	frame_watching = false
	_frame_report_only("vines", true)
	await _turn_to(game.mossy_creature.global_position, 0.10)
	await _frames(4)
	await _capture("636-vines-free")
	_check(walk_done and game.opening.rescue_ready, "Q with the Leafwhisk out frees all three vines from one stand (%.1f s after control)" % _duration(rescue_ms))

	# Mossy Puff and the first sunbeam.
	await _seconds(1.2)
	var mossy: Vector3 = game.mossy_creature.global_position + Vector3.UP * 0.68
	await _walk_to(mossy, 3.2, 20.0)
	for attempt in 6:
		await _real_zap_at(mossy)
		if game.progress.discoveries.has("meadow-sunbeam-mossy"):
			break
		mossy = game.mossy_creature.global_position + Vector3.UP * 0.68
		await _walk_to(mossy, 2.5, 6.0)
	await _turn_to(game.mossy_creature.global_position, 0.10)
	await _frames(6)
	await _capture("636-first-sunbeam")
	_check(first_sunbeam_ms > 0, "the first sunbeam wakes in the first route (%.1f s after control)" % _duration(first_sunbeam_ms))
	game._refresh_first_guide()
	await _frames(2)
	print("PROBE636 card_after_first_sunbeam='%s' step='%s'" % [str(game.hud.guide_objective), str(game.hud.guide_step)])
	_check(not str(game.hud.guide_objective).contains("Free Mossy Puff"), "the first goal line leaves the card once Mossy wakes ('%s')" % str(game.hud.guide_objective))

	# The first sign: Shape Station.
	var shape = game.station
	if is_instance_valid(shape):
		var sign_at: Vector3 = shape.global_position
		var post := Vector3(sign_at.x + 2.2, 0.0, sign_at.z + 2.4)
		post.y = game.island._ground_at(post.x, post.z)
		await _walk_to(post, 1.4, 30.0)
		await _turn_to(sign_at + Vector3.UP * 1.2, 0.10)
		await _pitch_to(sign_at + Vector3.UP * 1.2)
		await _frames(8)
		await _capture("636-at-sign")
		await _seconds(0.5)
		await _frames_sample("sign-idle", 40)
		var answer := -1
		for i in shape.lesson.choices.size():
			if shape.lesson.choices[i] == shape.lesson.answer:
				answer = i
				break
		frame_samples.clear()
		frame_last_usec = 0
		frame_watching = true
		var sign_ms := Time.get_ticks_msec()
		shape.select(answer)
		var done_at_select := str(game.hud.get("first_done_title")) if game.hud.get("first_done_title") != null else "<null>"
		var timer_at_select := float(game.hud.get("first_done_timer")) if game.hud.get("first_done_timer") != null else 0.0
		frame_watching = false
		_frame_report_only("first-sign", true)
		await _snap("636-banner-frame0")
		var t_frame0 := Time.get_ticks_msec() - sign_ms
		await _seconds(0.5)
		done_title = str(game.hud.get("first_done_title"))
		done_sub = str(game.hud.get("first_done_sub"))
		done_timer = float(game.hud.get("first_done_timer")) if game.hud.get("first_done_timer") != null else 0.0
		sign_done_caption = str(game.hud.caption.text) if game.hud.caption_card.visible else ""
		var t_hold := Time.get_ticks_msec() - sign_ms
		await _snap("636-banner-hold")
		var done_font: Font = game.hud.get_theme_default_font()
		var banner_w: float = maxf(done_font.get_string_size(done_title, HORIZONTAL_ALIGNMENT_LEFT, -1, 40).x, done_font.get_string_size(done_sub, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x) + 76.0
		var banner_box := Rect2(Vector2(float(game.hud.size.x) * 0.5 - banner_w * 0.5, float(game.hud.size.y) * 0.30 - 46.0), Vector2(banner_w, 92.0))
		var cap_rect: Rect2 = Rect2(game.hud.caption_card.position, game.hud.caption_card.size) if game.hud.caption_card.visible else Rect2()
		var prompt_rect: Rect2 = game.hud.prompt_badge_rect()
		var guide_card: Rect2 = game.hud.guide_card_rect
		var guide_prompt: Rect2 = game.hud.guide_prompt_rect
		print("BANNER636 at_select title='%s' timer=%.2f | frame0_t=%dms | hold_t=%dms timer=%.2f box=%s caption=%s prompt_rect=%s guide_card=%s guide_prompt=%s overlap_caption=%s overlap_prompt=%s overlap_guide_card=%s overlap_guide_prompt=%s" % [
			done_at_select, timer_at_select, t_frame0, t_hold, done_timer, _rr(banner_box), _rr(cap_rect), _rr(prompt_rect), _rr(guide_card), _rr(guide_prompt),
			str(banner_box.intersects(cap_rect)), str(banner_box.intersects(prompt_rect)), str(banner_box.intersects(guide_card)), str(banner_box.intersects(guide_prompt))])
		await _capture("636-first-sign-done")
		await _seconds(1.0)
		await _snap("636-banner-late")
		var t_late := Time.get_ticks_msec() - sign_ms
		var timer_late := float(game.hud.get("first_done_timer")) if game.hud.get("first_done_timer") != null else 0.0
		await _seconds(1.1)
		await _snap("636-banner-gone")
		var t_gone := Time.get_ticks_msec() - sign_ms
		var cleared := str(game.hud.get("first_done_title")) == ""
		print("BANNER636 late_t=%dms timer=%.2f | gone_t=%dms cleared=%s" % [t_late, timer_late, t_gone, str(cleared)])
		# Same save, second call of the hook: must not repeat.
		game._first_done()
		await _frames(8)
		var repeat_title := str(game.hud.get("first_done_title")) if game.hud.get("first_done_title") != null else "<null>"
		print("BANNER636 repeat_call_title='%s' story_flag=%s" % [repeat_title, str(game.progress.story.get("first-sign-done", false))])
		_check(repeat_title == "", "the banner does not repeat when the first-sign hook runs again in the same save")
		_print_summary(cleared)

	print("PROBE636 pad_guide='%s' pad_vine='%s'" % [pad_guide_prompt, pad_vine_prompt])
	_complete()


func _frame_report_only(label: String, event: bool) -> void:
	var n := frame_samples.size()
	if n == 0:
		return
	var total := 0.0
	var worst := 0.0
	var over := 0
	var sorted := frame_samples.duplicate()
	sorted.sort()
	for ms in frame_samples:
		total += ms
		worst = maxf(worst, ms)
		if ms > 22.2:
			over += 1
	var mean := total / float(n)
	var p95: float = sorted[clampi(int(ceil(float(n) * 0.95)) - 1, 0, n - 1)]
	var line := "FRAMES636 %s kind=%s frames=%d mean=%.2f p95=%.2f max=%.2f over22=%d first=%.2f" % [label, "event" if event else "idle", n, mean, p95, worst, over, frame_samples[0]]
	frame_reports.append(line)
	print(line)


func _print_summary(cleared: bool) -> void:
	print("FIRST_MINUTE636 control=%s first_pickup_s=%.1f vines_free_s=%.1f first_sunbeam_s=%.1f first_sign_s=%.1f" % [
		str(control_ms > 0), _duration(first_pickup_ms), _duration(rescue_ms), _duration(first_sunbeam_ms), _duration(first_sign_ms)])
	print("FIRST_MINUTE636 at_vines_prompt='%s' at_vines_guide='%s'" % [at_vines_prompt, at_vines_guide])
	print("FIRST_MINUTE636 done_title='%s' done_sub='%s' done_timer=%.2f cleared_after_2_6s=%s caption='%s'" % [done_title, done_sub, done_timer, str(cleared), sign_done_caption])
	print("TIMELINE636 count=%d" % timeline.size())
	for entry: String in timeline:
		print("TIMELINE636 %s" % entry)
	_check(done_title == "You did it!", "the first sign shows the one-time 'You did it!' banner ('%s')" % done_title)
	_check(cleared, "the 'You did it!' banner clears itself after 2.6 s")
	_check(not pad_guide_prompt.contains("Q") and pad_guide_prompt.contains("B"), "the pad reads the guide prompt with B, not Q ('%s')" % pad_guide_prompt)
	_check(not pad_vine_prompt.contains("Q") and pad_vine_prompt.begins_with("B  "), "the pad reads the vine prompt with B, not Q ('%s')" % pad_vine_prompt)
