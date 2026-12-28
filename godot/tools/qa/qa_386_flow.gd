extends "res://tools/qa/qa_base.gd"

## Piece 386: fresh-save flow, minutes 1 to 10 (child's eye).
##
## One natural run from a fresh save: the real title card and Play click, the
## opening (same route as qa_380_flow.gd) to Letterleaf Grove, then the Grove
## storybook wick, the Grove zone lantern (the way opens), the walk back through
## the arch to Sunbeam Meadow, the pinwheel and bramble gate on the way to the
## market, the Market honey-drop find, the Meadow crouch-only pickup, a
## wind puff and a glide. No debug shortcut, no teleport, no injected save.
## Every beat is timed from the game's own wall clock and gets one still.
## A watcher samples the HUD every frame: captions (with word count and how
## long each stayed), prompts, hints, and the longest stretch with no caption,
## prompt or hint on screen.

var watch: Node
var title_ticks := 0
var title_unix := 0.0
var play_ticks := 0
var play_unix := 0.0
var watch_log: Array = []


func boot_with_play() -> bool:
	# This probe presses the real Play button itself, after timing the title.
	return false


func _initialize() -> void:
	super._initialize()
	StoragePaths.configure_test_root(base.path_join("root"))


func _ground_at(x: float, z: float) -> Vector3:
	return Vector3(x, game.world.height_at(x, z), z)


func _puff_node() -> Node:
	return root.get_tree().get_first_node_in_group("wind_puff")


func _hint_ms(text: String) -> int:
	if not is_instance_valid(watch):
		return 0
	var total := int(watch.hint_drawn_ms.get(text, 0))
	if watch.hint_open == text and watch.hint_open_since > 0:
		total += Time.get_ticks_msec() - watch.hint_open_since
	return total


## 434: bounded wait until the watcher has really seen the badge drawn for
## `want_ms`, so the 1500 ms draw check does not depend on shot or route timing.
func _wait_hint_drawn(text: String, want_ms: int, max_ms: int) -> int:
	var deadline := Time.get_ticks_msec() + max_ms
	while Time.get_ticks_msec() < deadline and _hint_ms(text) < want_ms:
		await process_frame
	return _hint_ms(text)


func _wait_caption_clear(max_frames: int) -> int:
	var waited := 0
	while waited < max_frames and is_instance_valid(game.hud) and is_instance_valid(game.hud.caption_card) and game.hud.caption_card.visible:
		await physics_frame
		waited += 1
	await _frames(6)
	return waited


func _ground_now(x: float, z: float) -> Vector3:
	var y := 0.0
	if is_instance_valid(game) and is_instance_valid(game.island):
		y = float(game.island._ground_at(x, z))
	return Vector3(x, y, z)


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
		print("FLOW386 shot=%s failed=no_image" % name)
		return
	var path := out_dir.path_join(name + ".png")
	var err := image.save_png(path)
	print("FLOW386 shot=%s size=%dx%d err=%d" % [name, image.get_width(), image.get_height(), err])


func _stamp() -> float:
	return float(Time.get_ticks_msec() - play_ticks) / 1000.0 if play_ticks > 0 else -1.0


class FlowWatch:
	extends Node
	var probe
	var last_caption := ""
	var caption_since := 0
	var last_prompt := ""
	var last_hint := ""
	var last_zone := ""
	var last_pickups := -1
	var last_discoveries := -1
	var last_sunbeams := -1
	var last_lantern := false
	var last_travel := false
	var last_active := false
	var last_entered := false
	var last_whisk := false
	var last_rescue := false
	var last_wick := false
	var last_solved := false
	var last_find_stone := false
	var last_find_market := false
	var last_crouch := false
	var last_gliding := false
	var last_glide_hint := false
	var last_puff_hits := -1
	var last_puff_misses := -1
	var last_captions: Array = []
	var dead_since := 0
	var dead_max := 0.0
	var dead_list: Array = []
	var fp_zone := ""
	var fp_taken := 0
	var puff_node: Node = null
	var cap_on := false
	var hint_open := ""
	var hint_open_since := 0
	var hint_drawn_ms := {}
	var prompt_drawn := ""

	func _process(_delta: float) -> void:
		if probe == null or not is_instance_valid(probe.game):
			return
		probe.poll(self)


func _ev(watch_obj: FlowWatch, what: String, value: String) -> void:
	var line := "FLOW386 ev=%s t_ms=%d since_play_s=%.2f %s" % [
		what, Time.get_ticks_msec() - started_msec, _stamp(), value,
	]
	watch_log.append(line)
	print(line)


func _hud_quiet(w) -> bool:
	var hud = game.hud
	if not is_instance_valid(hud):
		return true
	var cap_on: bool = is_instance_valid(hud.caption_card) and hud.caption_card.visible
	var prompt_on: bool = str(hud.prompt_text) != ""
	# 581 reversed the old rule: the hint is drawn under a caption too.
	var hint_on: bool = str(hud.hint_text) != ""
	return not (cap_on or prompt_on or hint_on)


func poll(w: FlowWatch) -> void:
	if not is_instance_valid(game) or not is_instance_valid(game.hud):
		return
	var hud = game.hud
	var now := Time.get_ticks_msec()
	var cap := str(hud.caption.text) if is_instance_valid(hud.caption) else ""
	var cap_time := float(hud.caption_time)
	var cap_vis: bool = is_instance_valid(hud.caption_card) and hud.caption_card.visible
	if cap != w.last_caption and cap != "":
		var prev_shown := 0
		if w.last_caption != "":
			prev_shown = now - w.caption_since
		w.last_caption = cap
		w.caption_since = now
		var words := cap.strip_edges().split(" ", false).size()
		w.last_captions.append(cap)
		if w.last_captions.size() > 8:
			w.last_captions.pop_front()
		_ev(w, "caption", "words=%d shown=%s prev_shown_ms=%d voice=%s clip=%s text=%s" % [
			words, str(cap_vis), prev_shown, str(is_instance_valid(game.voice) and game.voice.playing),
			game._voice_stream_id() if is_instance_valid(game) and game.has_method("_voice_stream_id") else "",
			cap,
		])
		if words > 12:
			_ev(w, "over12", "words=%d text=%s" % [words, cap])
	if str(hud.prompt_text) != w.last_prompt:
		w.last_prompt = str(hud.prompt_text)
		# 581 reversed the old rule: the prompt is drawn under a caption too.
		var shown: bool = w.last_prompt != ""
		var card_up: bool = is_instance_valid(hud.caption_card) and hud.caption_card.visible
		_ev(w, "prompt", "prompt=[%s] shown_now=%s card_up=%s" % [w.last_prompt, str(shown), str(card_up)])
	if str(hud.hint_text) != w.last_hint:
		w.last_hint = str(hud.hint_text)
		_ev(w, "hint", "hint=[%s]" % w.last_hint)
	if is_instance_valid(explorer) and explorer.active != w.last_active:
		w.last_active = explorer.active
		_ev(w, "active", "active=%s time_to_control_ms=%d" % [str(w.last_active), int(game.time_to_control_ms)])
	if bool(game.entered) != w.last_entered:
		w.last_entered = bool(game.entered)
		_ev(w, "entered", "entered=%s" % str(w.last_entered))
	if is_instance_valid(game.island) and str(game.island.id) != w.last_zone:
		w.last_zone = str(game.island.id)
		_ev(w, "zone", "zone=%s" % w.last_zone)
	var sparkles := int(game.progress.sparkles())
	if sparkles != w.last_pickups:
		w.last_pickups = sparkles
		_ev(w, "sparkles", "count=%d" % sparkles)
	var disc: int = int(game.progress.discoveries.size())
	if disc != w.last_discoveries:
		w.last_discoveries = disc
		_ev(w, "discovery", "count=%d last=%s" % [disc, ",".join(game.progress.discoveries.keys())])
	var sun := int(game.progress.sunbeam_count())
	if sun != w.last_sunbeams:
		w.last_sunbeams = sun
		_ev(w, "sunbeams", "count=%d opening_ready=%s" % [sun, str(game.progress.opening_ready())])
	if str(game.island.id) != w.fp_zone:
		w.fp_zone = str(game.island.id)
		w.fp_taken = int(game.island.fun_pass.taken_count) if is_instance_valid(game.island.fun_pass) else 0
	elif is_instance_valid(game.island.fun_pass):
		var taken := int(game.island.fun_pass.taken_count)
		if taken != w.fp_taken:
			_ev(w, "fun_pickup_zone", "zone=%s taken=%d gain=%d crouch_only=%d" % [w.fp_zone, taken, taken - w.fp_taken, game.island.fun_pass._crouch_index()])
			w.fp_taken = taken
	if is_instance_valid(game.island) and is_instance_valid(game.island.zone_lantern):
		var lit := bool(game.island.zone_lantern.is_lantern_lit())
		if lit != w.last_lantern:
			w.last_lantern = lit
			_ev(w, "zone_lantern_lit", "lit=%s zone=%s" % [str(lit), str(game.island.id)])
	var travel := bool(game.travel_queued)
	if travel != w.last_travel:
		w.last_travel = travel
		_ev(w, "travel", "queued=%s" % str(travel))
	if is_instance_valid(explorer) and bool(explorer.using_whisk) != w.last_whisk:
		w.last_whisk = bool(explorer.using_whisk)
		_ev(w, "whisk", "using=%s" % str(w.last_whisk))
	if is_instance_valid(game.opening) and bool(game.opening.rescue_ready) != w.last_rescue:
		w.last_rescue = bool(game.opening.rescue_ready)
		_ev(w, "rescue", "ready=%s" % str(w.last_rescue))
	if is_instance_valid(game.star_lantern):
		var carry := bool(game.star_lantern.carrying)
		if carry != w.last_wick:
			w.last_wick = carry
			_ev(w, "wick", "carrying=%s zone=%s lit=%s" % [str(carry), str(game.island.id), str(bool(game.star_lantern.lit))])
	if is_instance_valid(game.wind_uses) and is_instance_valid(game.wind_uses.authored):
		var solved := bool(game.wind_uses.authored.solved)
		if solved != w.last_solved:
			w.last_solved = solved
			_ev(w, "wind_solved", "solved=%s zone=%s" % [str(solved), str(game.island.id)])
	if is_instance_valid(game.find_stone):
		var fs := bool(game.progress.story.get("find-meadow-rock", false))
		if fs != w.last_find_stone:
			w.last_find_stone = fs
			_ev(w, "find_stone", "found=%s" % str(fs))
	if is_instance_valid(game.find_market):
		var fm := bool(game.progress.story.get("find-market-stall", false))
		if fm != w.last_find_market:
			w.last_find_market = fm
			_ev(w, "find_market", "found=%s" % str(fm))
	if is_instance_valid(explorer):
		if bool(explorer.crouching) != w.last_crouch:
			w.last_crouch = bool(explorer.crouching)
			_ev(w, "crouch", "crouching=%s" % str(w.last_crouch))
		if bool(explorer.gliding) != w.last_gliding:
			w.last_gliding = bool(explorer.gliding)
			_ev(w, "gliding", "gliding=%s starts=%d" % [str(w.last_gliding), int(explorer.glide_starts)])
		if bool(explorer.glide_hinted) != w.last_glide_hint:
			w.last_glide_hint = bool(explorer.glide_hinted)
			_ev(w, "glide_hint", "hinted=%s" % str(w.last_glide_hint))
	var puffer = w.puff_node
	if not is_instance_valid(puffer):
		puffer = root.get_tree().get_first_node_in_group("wind_puff")
		w.puff_node = puffer
	if is_instance_valid(puffer):
		var hits := int(puffer.hits)
		var misses := int(puffer.misses)
		if hits != w.last_puff_hits:
			w.last_puff_hits = hits
			_ev(w, "puff", "hits=%d misses=%d last=%d puffs=%d" % [hits, misses, int(puffer.last_found), int(puffer.puffs)])
		if misses != w.last_puff_misses:
			w.last_puff_misses = misses
			_ev(w, "puff_miss", "hits=%d misses=%d puffs=%d" % [hits, misses, int(puffer.puffs)])
	# What the HUD really draws: 581 reversed the old rule, so the caption card
	# sits above the prompt band and the hint or prompt badge is drawn under it.
	var cap_now: bool = is_instance_valid(hud.caption_card) and hud.caption_card.visible
	if cap_now != w.cap_on:
		w.cap_on = cap_now
		_ev(w, "caption_card", "visible=%s text=%s" % [str(cap_now), str(hud.caption.text).left(48)])
	var hint_now := str(hud.hint_text)
	if hint_now != w.hint_open:
		if w.hint_open != "":
			var held := now - w.hint_open_since
			w.hint_drawn_ms[w.hint_open] = int(w.hint_drawn_ms.get(w.hint_open, 0)) + held
			_ev(w, "hint_drawn_end", "hint=[%s] held_ms=%d" % [w.hint_open, held])
		w.hint_open = hint_now
		if hint_now != "":
			w.hint_open_since = now
			_ev(w, "hint_drawn_start", "hint=[%s]" % hint_now)
	var prompt_now := str(hud.prompt_text)
	if prompt_now != w.prompt_drawn:
		w.prompt_drawn = prompt_now
		_ev(w, "prompt_shown", "prompt=[%s]" % prompt_now)
	# Dead-moment clock: no caption card, no prompt, no hint badge on screen.
	if game.entered and is_instance_valid(explorer) and explorer.active and not game.travel_queued:
		if _hud_quiet(w):
			if w.dead_since == 0:
				w.dead_since = now
			var span := float(now - w.dead_since) / 1000.0
			if span > w.dead_max:
				w.dead_max = span
		else:
			if w.dead_since != 0:
				var span := float(now - w.dead_since) / 1000.0
				if span >= 4.0:
					w.dead_list.append("from=%.2f to=%.2f dur=%.2f zone=%s" % [
						_stamp() - span, _stamp(), span, str(game.island.id),
					])
					_ev(w, "dead", "dur=%.2f since_play=%.2f zone=%s prompt=[%s] hint=[%s] cap=[%s]" % [
						span, _stamp() - span, str(game.island.id), str(game.hud.prompt_text),
						str(game.hud.hint_text), str(game.hud.caption.text),
					])
				w.dead_since = 0
	else:
		w.dead_since = 0


func _wait_caption_text(prefix: String, timeout_s: float) -> bool:
	var deadline := Time.get_ticks_msec() + int(timeout_s * 1000.0)
	while Time.get_ticks_msec() < deadline:
		await process_frame
		if is_instance_valid(game.hud) and float(game.hud.caption_time) > 0.0 and str(game.hud.caption.text).begins_with(prefix):
			return true
	return false


func _wait_flag(flag: String, timeout_s: float) -> bool:
	var deadline := Time.get_ticks_msec() + int(timeout_s * 1000.0)
	while Time.get_ticks_msec() < deadline:
		await physics_frame
		if bool(game.progress.story.get(flag, false)):
			return true
	return false


func _crouch_pickup() -> Node3D:
	if not is_instance_valid(game.island) or not is_instance_valid(game.island.fun_pass):
		return null
	var fp = game.island.fun_pass
	for i in fp.pickups.size():
		var item: Dictionary = fp.pickups[i]
		if bool(item.get("crouch_only", false)) and is_instance_valid(item.node):
			return item.node
	return null


func _scenario() -> void:
	# --- launch -> title ---------------------------------------------------
	var guard := 0
	while guard < 3600:
		await process_frame
		guard += 1
		if is_instance_valid(game) and is_instance_valid(game.hud) and is_instance_valid(game.hud.start_card):
			if game.hud.start_card.visible and game.hud.enter_button.is_visible_in_tree():
				break
	title_ticks = Time.get_ticks_msec()
	title_unix = Time.get_unix_time_from_system()
	print("FLOW386 beat=title tick_ms=%d since_init_ms=%d unix=%.3f window=%s screen=%s" % [
		title_ticks, title_ticks - started_msec, title_unix,
		str(DisplayServer.window_get_size()), str(DisplayServer.screen_get_size()),
	])
	watch = FlowWatch.new()
	watch.probe = self
	watch.name = "Flow386Watch"
	root.add_child(watch)
	await _frames(30)

	# --- title -> play (real Play button click) ----------------------------
	await _press_play()
	play_ticks = int(game.play_started_ms)
	if play_ticks <= 0:
		play_ticks = Time.get_ticks_msec()
	play_unix = Time.get_unix_time_from_system()
	print("FLOW386 beat=play tick_ms=%d title_to_play_ms=%d unix=%.3f cinematic_playing=%s" % [
		play_ticks, play_ticks - title_ticks, play_unix,
		str(is_instance_valid(game.cinematic) and game.cinematic.playing),
	])

	# --- play -> first control (cinematic not skipped) ----------------------
	guard = 0
	while guard < 1800:
		await physics_frame
		guard += 1
		if is_instance_valid(explorer) and explorer.active:
			break
	print("FLOW386 beat=control since_play_s=%.2f time_to_control_ms=%d active=%s" % [
		_stamp(), int(game.time_to_control_ms), str(explorer.active),
	])
	_check(explorer.active, "The opening cinematic hands control to the explorer")
	await _wait_caption_text("The way north is shut", 3.0)

	# --- opening route (same shortest route as qa_380_flow.gd) --------------
	var opening = game.opening
	var sapling: Node3D = opening.spark_sapling
	var spark: Node3D = opening.spark
	var arrived := await _walk_to(sapling.global_position + Vector3(0, 0, 2.2), 1.2, 30.0)
	if is_instance_valid(spark):
		for attempt in 5:
			await _real_zap_at(spark.global_position)
			if game.progress.discoveries.has("meadow-first-spark"):
				break
	_check(game.progress.discoveries.has("meadow-first-spark"), "The First Spark is freed with a real zap")

	var tangle := _ground_at(-7.8, 15.2)
	arrived = await _walk_to(tangle, 2.2, 40.0)
	await _frames(20)
	await _tap(KEY_Q)
	await _frames(3)
	_check(explorer.using_whisk, "Q switches to the Leafwhisk")
	var holds := 0
	var tangles_cleared := 0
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
		holds += inner
		if opening.tangles.size() < before:
			tangles_cleared += before - opening.tangles.size()
		await _frames(4)
	await _frames(10)
	print("FLOW386 route=rescue ready=%s hold_frames=%d cleared=%d attempts=%d" % [str(opening.rescue_ready), holds, tangles_cleared, guard2])
	_check(opening.rescue_ready, "Holding the Leafwhisk frees Mossy Puff")
	# 588: piece 509 puts the Leafwhisk away when the rescue ends, so the child
	# already holds the Starbolt that zaps Mossy. The old route tapped Q here to
	# stow it; on the 509 rule that tap takes the whisk back out and every later
	# zap (Mossy, the golden bud, the held lantern) only swings the whisk. Assert
	# the auto-stow and tap Q only if some build ever leaves the whisk in hand.
	_check(not explorer.using_whisk, "The Leafwhisk is put away when the rescue ends")
	if explorer.using_whisk:
		await _tap(KEY_Q)
	await _frames(150)
	var mossy: Vector3 = game.mossy_creature.global_position + Vector3.UP * 0.68
	arrived = await _walk_to(mossy, 3.4, 30.0)
	for attempt in 6:
		mossy = game.mossy_creature.global_position + Vector3.UP * 0.68
		await _real_zap_at(mossy)
		if game.progress.discoveries.has("meadow-sunbeam-mossy"):
			break
		await _walk_to(mossy, 2.6, 8.0)
	_check(game.progress.discoveries.has("meadow-sunbeam-mossy"), "The route wakes the first sunbeam")

	var trail := _ground_at(5.6, 13.2)
	arrived = await _walk_to(trail, 1.4, 40.0)
	await _turn_to(trail, 0.1)
	for attempt in 6:
		await _jump()
		await _frames(30)
		if game.progress.discoveries.has("meadow-sunbeam-trail"):
			break
		await _walk_to(trail, 0.9, 6.0)
	_check(game.progress.discoveries.has("meadow-sunbeam-trail"), "The route catches the floating sunbeam")

	# 641: the golden bud sits above the Star Tree at (-8, -5). The trunk collider
	# is 1.45 m and the up-look limit 1.32 rad, so the route stands 5.9 m south
	# of the trunk (as qa_third_person does): pitch 1.19 rad, clear of the collider.
	var bud := _ground_at(MeadowWorld.STAR_TREE_X, MeadowWorld.STAR_TREE_Z + 4.9)
	arrived = await _walk_to(bud + Vector3(0, 0, 1.0), 1.6, 40.0)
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
	print("FLOW386 beat=opening_ready since_play_s=%.2f sunbeams=%d" % [_stamp(), game.progress.sunbeam_count()])
	await _seconds(1.2)

	# --- the glide the trail jump just taught (before the star wick) --------
	await _walk_to(_ground_at(5.6, 13.2), 1.2, 25.0)
	await _turn_to(_ground_at(11.0, 17.0), 0.06)
	await _frames(4)
	var glide_seen := false
	var glide_guard := 0
	while glide_guard < 2 and not glide_seen:
		glide_guard += 1
		_key(KEY_SPACE, true)
		guard = 0
		while guard < 110:
			await physics_frame
			guard += 1
			if explorer.gliding:
				glide_seen = true
				break
		if glide_seen:
			break
		_key(KEY_SPACE, false)
		await _seconds(0.5)
	await _frames(8)
	print("FLOW386 beat=glide since_play_s=%.2f gliding=%s frames=%d tries=%d starts=%d hinted=%s hint=[%s] cap=[%s]" % [
		_stamp(), str(glide_seen), guard, glide_guard, int(explorer.glide_starts), str(bool(explorer.glide_hinted)),
		str(game.hud.hint_text), str(game.hud.caption.text),
	])
	await _shot("386-01b-glide")
	_key(KEY_SPACE, false)
	await _seconds(0.9)
	_check(glide_seen, "Jumping and holding jump after the opening opens the paper sail")
	_check(bool(explorer.glide_hinted), "The first real fall has taught the glide hint")
	await _seconds(0.8)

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
	arrived = await _walk_to(lat + toward_spawn * 3.0, 1.0, 60.0)
	var lamp_point: Vector3 = lat + Vector3(0, 1.72, 0)
	# 588: since 491 the third-person shot travels along the chase camera's
	# centre ray, not the child's head ray. Aim the shot the way the game aims
	# it so the reticle is on the lantern target, then hold a real E.
	_aim_shot_at(lamp_point)
	await _frames(10)
	print("FLOW386 route=lantern_aim collider=%s blocked=%s whisk=%s" % [
		str(explorer.aim.get_collider().name) if explorer.aim.get_collider() != null else "none",
		str(explorer.aim_blocked), str(explorer.using_whisk),
	])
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
	print("FLOW386 beat=grove_arrive since_play_s=%.2f zone=%s" % [_stamp(), str(game.island.id)])
	_check(str(game.island.id) == "grove", "The Grove portal arrives in Letterleaf Grove")
	guard = 0
	while guard < 900:
		await process_frame
		guard += 1
		if game.travel_veil == null:
			break
	await _seconds(1.0)
	await _shot("386-01-grove-arrival")
	print("FLOW386 beat=grove_ready since_play_s=%.2f pos=%s cap=[%s] prompt=[%s] hint=[%s]" % [
		_stamp(), str(explorer.global_position), str(game.hud.caption.text), str(game.hud.prompt_text), str(game.hud.hint_text),
	])

	# --- Grove: the storybook wick -----------------------------------------
	var star = game.star_lantern
	var wick: Node3D = star.wick_root if is_instance_valid(star) else null
	if not is_instance_valid(wick):
		_check(false, "The Grove storybook wick exists")
		_complete()
		return
	var wpos: Vector3 = wick.global_position
	print("FLOW386 route=wick at=(%.2f,%.2f,%.2f) from=%s" % [wpos.x, wpos.y, wpos.z, str(explorer.global_position)])
	# Walk up to the storybook from the south, the way the arrival path faces.
	await _walk_to(_ground_now(wpos.x - 1.2, wpos.z + 8.5), 0.8, 40.0)
	await _turn_to(wpos, 0.06)
	await _pitch_to(wpos)
	await _frames(8)
	await _shot("386-02-grove-storybook")
	arrived = await _walk_to(_ground_now(wpos.x, wpos.z + 1.9), 0.35, 12.0, func() -> bool: return bool(star.carrying) or bool(game.progress.story.get("star-wick", false)))
	var got_wick: bool = bool(star.carrying) or bool(game.progress.story.get("star-wick", false))
	print("FLOW386 route=wick_taken got=%s since_play_s=%.2f pos=%s" % [str(got_wick), _stamp(), str(explorer.global_position)])
	_check(got_wick, "Walking to the Grove storybook takes the star wick")
	await _seconds(0.4)
	await _shot("386-02b-grove-wick")
	await _seconds(1.0)

	# --- Grove: the zone lantern opens the way -----------------------------
	var glantern = game.island.zone_lantern
	if not is_instance_valid(glantern):
		_check(false, "The Grove carries its zone lantern")
		_complete()
		return
	var gpos: Vector3 = glantern.global_position
	var gstand := _ground_now(gpos.x + 2.15, gpos.z + 2.15)
	arrived = await _walk_to(gstand, 0.7, 40.0)
	var gpoint: Vector3 = gpos + Vector3(0, 1.72, 0)
	# 588: since 491 the third-person shot travels along the chase camera's
	# centre ray, not the child's head ray. Aim the shot the way the game aims
	# it so the reticle is on the lantern target, then hold a real E.
	_aim_shot_at(gpoint)
	await _frames(10)
	await _shot("386-03-grove-lantern-dark")
	print("FLOW386 beat=grove_lantern_ready since_play_s=%.2f lit=%s prompt=[%s] hint=[%s] cap=[%s]" % [
		_stamp(), str(glantern.is_lantern_lit()), str(game.hud.prompt_text), str(game.hud.hint_text), str(game.hud.caption.text),
	])
	_key(KEY_E, true)
	guard = 0
	while guard < 200 and not glantern.is_lantern_lit():
		await physics_frame
		guard += 1
	_key(KEY_E, false)
	await _frames(10)
	_check(glantern.is_lantern_lit(), "The Grove lantern catches on a real held zap")
	print("FLOW386 beat=grove_lantern_lit since_play_s=%.2f hold_frames=%d ways=%s" % [_stamp(), guard, str(game.progress.lantern_ways.keys())])
	await _seconds(0.50)
	await _shot("386-03b-grove-lantern-lit")
	# The hold pays a 1.25 s camera beat; let it finish.
	await _seconds(1.5)

	# --- Grove arch back to the Meadow -------------------------------------
	var exit_arch: Node3D = null
	for portal: Node3D in game.island.portals:
		if String(portal.get_meta("destination", "")) == "meadow":
			exit_arch = portal
	if exit_arch == null:
		_check(false, "Grove has a Meadow arch")
		_complete()
		return
	var apos: Vector3 = exit_arch.global_position
	print("FLOW386 route=grove_exit_arch at=%s locked=%s" % [str(apos), str(exit_arch.get_meta("locked"))])
	await _walk_to(_ground_now(apos.x, apos.z - 4.4), 1.0, 20.0)
	await _turn_to(apos + Vector3(0, 1.6, 0), 0.06)
	await _pitch_to(apos + Vector3(0, 1.6, 0))
	await _frames(8)
	await _shot("386-04-grove-exit-arch")
	await _walk_to(_ground_now(apos.x, apos.z - 1.0), 0.8, 6.0, func() -> bool: return game.travel_queued or str(game.island.id) != "grove")
	await _walk_to(_ground_now(apos.x, apos.z + 1.2), 1.2, 8.0, func() -> bool: return game.travel_queued or str(game.island.id) != "grove")
	guard = 0
	while guard < 1800:
		await process_frame
		guard += 1
		if str(game.island.id) == "meadow" and not game.travel_queued:
			break
	print("FLOW386 beat=meadow_back since_play_s=%.2f zone=%s pos=%s cap=[%s]" % [
		_stamp(), str(game.island.id), str(explorer.global_position), str(game.hud.caption.text),
	])
	_check(str(game.island.id) == "meadow", "The Grove arch carries the child back to Sunbeam Meadow")
	guard = 0
	while guard < 900:
		await process_frame
		guard += 1
		if game.travel_veil == null:
			break
	await _seconds(0.8)
	await _turn_to(_ground_at(2.0, 16.0), 0.06)
	await _frames(6)
	await _shot("386-05-meadow-arrival")

	# --- the path from the Grove arch to the Market: pinwheel gate ---------
	var path_wp: Array = [Vector3(-20, 0, 0), Vector3(-15, 0, 5), Vector3(-11, 0, 10), Vector3(-7, 0, 15), Vector3(-3.4, 0, 19.0)]
	for wp: Vector3 in path_wp:
		await _walk_to(_ground_at(wp.x, wp.z), 1.4, 25.0)
	var pinwheel = game.wind_uses.authored if is_instance_valid(game.wind_uses) else null
	if not is_instance_valid(pinwheel):
		_check(false, "The Meadow carries its authored wind use")
		_complete()
		return
	var ppos: Vector3 = pinwheel.global_position
	print("FLOW386 route=pinwheel at=%s solved=%s pos=%s prompt=[%s] hint=[%s]" % [
		str(ppos), str(bool(pinwheel.solved)), str(explorer.global_position), str(game.hud.prompt_text), str(game.hud.hint_text),
	])
	# The gate leaf sits between the child and the market lane.
	var gate: Node3D = null
	for prop in game.wind_uses.props:
		if prop.kind == "gate":
			gate = prop
	var leaf_pos: Vector3 = gate.aim_point() if is_instance_valid(gate) else ppos + Vector3(2.4, 1.0, 0.2)
	await _walk_to(_ground_now(ppos.x + 2.0, ppos.z + 2.4), 0.8, 15.0)
	var pin_aim: Vector3 = pinwheel.aim_point()
	await _turn_to(pin_aim, 0.04)
	await _pitch_to(pin_aim)
	await _frames(8)
	# Wait out the caption card so the route stand is steady; the hint badge is
	# drawn under a caption too (581).
	guard = await _wait_caption_clear(480)
	var hint_at_gate := str(game.hud.hint_text)
	var hint_shown_at_gate: bool = hint_at_gate != ""
	await _shot("386-06-pinwheel-gate-shut")
	print("FLOW386 beat=pinwheel_ready since_play_s=%.2f waited_frames=%d prompt=[%s] hint=[%s] hint_shown=%s" % [
		_stamp(), guard, str(game.hud.prompt_text), hint_at_gate, str(hint_shown_at_gate),
	])
	_check(hint_shown_at_gate and hint_at_gate.contains("Puff"), "The Puff the wind here badge is on screen when the child stands at the pinwheel")
	# 434: hold the same stand until the badge has really been drawn long
	# enough to read, instead of puffing a few hundred ms after the card
	# clears; the 1500 ms threshold below is unchanged.
	var drawn_before_puff := await _wait_hint_drawn("✧  Puff the wind here", 1600, 6000)
	print("FLOW386 beat=pinwheel_hint_held since_play_s=%.2f puff_hint_drawn_ms=%d" % [_stamp(), drawn_before_puff])
	var puffer = _puff_node()
	var hits_before_pin := int(puffer.hits) if is_instance_valid(puffer) else 0
	await _tap(KEY_F)
	await _frames(12)
	var puffed: bool = bool(pinwheel.solved)
	print("FLOW386 beat=pinwheel_puff since_play_s=%.2f solved=%s hits=%d misses=%d puffs=%d" % [
		_stamp(), str(puffed), int(puffer.hits) if is_instance_valid(puffer) else -1,
		int(puffer.misses) if is_instance_valid(puffer) else -1, int(puffer.puffs) if is_instance_valid(puffer) else -1,
	])
	_check(puffed and is_instance_valid(puffer) and int(puffer.hits) > hits_before_pin, "A real F puff moves the Meadow pinwheel and swings the bramble gate")
	await _seconds(0.55)
	await _shot("386-06b-pinwheel-gate-open")
	guard = 0
	while guard < 240 and not explorer.active:
		await physics_frame
		guard += 1
	await _frames(10)

	# --- down the market path to the market square --------------------------
	await _walk_to(_ground_at(1.2, 17.2), 1.0, 12.0)
	await _walk_to(_ground_at(1.15, 15.2), 1.0, 12.0)
	await _turn_to(game.find_market.global_position + Vector3(0, 0.4, 0), 0.06)
	await _frames(10)
	await _shot("386-07-market-path")
	print("FLOW386 beat=market_path since_play_s=%.2f pos=%s prompt=[%s] hint=[%s] cap=[%s]" % [
		_stamp(), str(explorer.global_position), str(game.hud.prompt_text), str(game.hud.hint_text), str(game.hud.caption.text),
	])

	# --- the Market honey-drop find (hold to look) -------------------------
	var drop = game.find_market
	var dpos: Vector3 = drop.centre()
	print("FLOW386 route=find_market at=(%.2f,%.2f,%.2f) taken=%s" % [dpos.x, dpos.y, dpos.z, str(bool(drop.taken))])
	var find_stand := _ground_now(dpos.x - 0.5, dpos.z + 1.9)
	await _walk_to(find_stand, 0.6, 25.0)
	await _turn_to(dpos + Vector3(0, 0.30, 0), 0.05)
	await _pitch_to(dpos + Vector3(0, 0.30, 0))
	await _frames(8)
	guard = await _wait_caption_clear(420)
	var find_prompt_before := str(game.hud.prompt_text)
	await _shot("386-08-market-find-cover")
	print("FLOW386 beat=find_ready since_play_s=%.2f waited_frames=%d prompt=[%s] hint=[%s] gap=%.2f" % [
		_stamp(), guard, find_prompt_before, str(game.hud.hint_text), float(drop.flat_gap()),
	])
	_check(find_prompt_before == "✦  Hold to look", "The market honey drop shows its Hold to look prompt in minutes 1-10")
	_key(KEY_E, true)
	guard = 0
	while guard < 120 and not bool(drop.taken):
		await physics_frame
		guard += 1
	_key(KEY_E, false)
	await _frames(12)
	var found_market: bool = bool(drop.taken) or bool(game.progress.story.get("find-market-stall", false))
	print("FLOW386 beat=find_taken since_play_s=%.2f found=%s hold_frames=%d" % [_stamp(), str(found_market), guard])
	_check(found_market, "Holding the hand at the market crate finds the honey drop")
	await _seconds(0.4)
	await _shot("386-08b-market-find-found")
	await _seconds(0.8)

	# --- the Meadow crouch-only pickup (FunPickup39) -------------------------
	var crouch_node: Node3D = _crouch_pickup()
	if crouch_node == null:
		_check(false, "The Meadow carries its crouch-only pickup")
		_complete()
		return
	var cpos: Vector3 = crouch_node.global_position
	print("FLOW386 route=crouch_pickup at=(%.2f,%.2f,%.2f) node=%s" % [cpos.x, cpos.y, cpos.z, str(crouch_node.name)])
	# Walk the open grass to the low cover from the north-west. 441: the standing
	# count starts once the child is at the cover.
	await _walk_to(_ground_now(cpos.x - 3.0, cpos.z + 6.0), 1.2, 30.0)
	await _walk_to(_ground_now(cpos.x, cpos.z + 2.35), 0.6, 25.0)
	await _turn_to(cpos, 0.05)
	await _pitch_to(cpos)
	await _frames(8)
	guard = await _wait_caption_clear(480)
	var crouch_prompt_before := str(game.hud.prompt_text)
	await _shot("386-09-crouch-cover")
	print("FLOW386 beat=crouch_ready since_play_s=%.2f waited_frames=%d prompt=[%s] hint=[%s] dist=%.2f" % [
		_stamp(), guard, crouch_prompt_before, str(game.hud.hint_text),
		explorer.global_position.distance_to(cpos),
	])
	_check(crouch_prompt_before == "Shift  Duck under", "The low cover shows its Shift Duck under prompt in minutes 1-10")
	var taken_before := int(game.island.fun_pass.taken_count)
	print("FLOW386 beat=crouch_before since_play_s=%.2f taken=%d" % [_stamp(), taken_before])
	# Standing at the cover: a standing walk-in must not take it.
	_key(KEY_W, true)
	await _frames(24)
	_key(KEY_W, false)
	await _frames(4)
	var stood_taken := int(game.island.fun_pass.taken_count) > taken_before
	print("FLOW386 beat=crouch_stand since_play_s=%.2f taken_standing=%s dist=%.2f" % [
		_stamp(), str(stood_taken), explorer.global_position.distance_to(cpos),
	])
	# Back up to the cover edge, hold Shift and walk in.
	await _walk_to(_ground_now(cpos.x, cpos.z + 2.3), 0.6, 8.0)
	await _turn_to(cpos, 0.05)
	await _frames(4)
	_key(KEY_SHIFT, true)
	guard = 0
	while guard < 30 and not explorer.crouching:
		await physics_frame
		guard += 1
	print("FLOW386 beat=crouch_down since_play_s=%.2f crouching=%s frames=%d" % [_stamp(), str(explorer.crouching), guard])
	await _frames(4)
	await _shot("386-09b-crouch-down")
	_key(KEY_W, true)
	guard = 0
	while guard < 150 and int(game.island.fun_pass.taken_count) == taken_before:
		await physics_frame
		guard += 1
	_key(KEY_W, false)
	_key(KEY_SHIFT, false)
	await _frames(6)
	var crouch_taken := int(game.island.fun_pass.taken_count) > taken_before
	print("FLOW386 beat=crouch_taken since_play_s=%.2f taken=%s frames=%d crouching_after=%s dist=%.2f" % [
		_stamp(), str(crouch_taken), guard, str(explorer.crouching), explorer.global_position.distance_to(cpos),
	])
	_check(crouch_taken, "Holding Shift and walking under the low cover takes the crouch-only pickup")
	_check(not stood_taken, "A standing walk-in does not take the crouch-only pickup")
	await _seconds(0.4)
	await _shot("386-09c-crouch-taken")

	# --- a miss puff, then a glide -----------------------------------------
	# Puff into empty air: the rule answers with a miss (no prop moves).
	await _turn_to(_ground_at(cpos.x + 12.0, cpos.z - 6.0), 0.08)
	await _pitch_to(explorer.global_position + Vector3(0, 1.4, 0))
	await _frames(4)
	var puffer2 = _puff_node()
	var hits_before := int(puffer2.hits) if is_instance_valid(puffer2) else -1
	var misses_before := int(puffer2.misses) if is_instance_valid(puffer2) else -1
	await _tap(KEY_F)
	await _frames(10)
	print("FLOW386 beat=puff_miss since_play_s=%.2f hits_before=%d hits_after=%d misses_before=%d misses_after=%d last=%d" % [
		_stamp(), hits_before, int(puffer2.hits) if is_instance_valid(puffer2) else -1, misses_before,
		int(puffer2.misses) if is_instance_valid(puffer2) else -1, int(puffer2.last_found) if is_instance_valid(puffer2) else -1,
	])
	_check(is_instance_valid(puffer2) and int(puffer2.misses) > misses_before and int(puffer2.hits) == hits_before, "A puff at nothing answers as a miss and moves nothing")
	# The sail while the star wick is carried (a measured minute 1-10 fact).
	await _seconds(0.3)
	await _turn_to(_ground_at(cpos.x + 6.0, cpos.z + 8.0), 0.06)
	var starts_before_sail := int(explorer.glide_starts)
	_key(KEY_SPACE, true)
	guard = 0
	while guard < 70:
		await physics_frame
		guard += 1
		if explorer.gliding:
			break
	print("FLOW386 beat=glide_carrying since_play_s=%.2f gliding=%s frames=%d starts_delta=%d blocked=%s carrying=%s" % [
		_stamp(), str(bool(explorer.gliding)), guard, int(explorer.glide_starts) - starts_before_sail,
		str(bool(explorer.glide_blocked)), str(bool(game.star_lantern.carrying)),
	])
	_key(KEY_SPACE, false)
	await _seconds(0.7)
	_check(_hint_ms("✧  Puff the wind here") >= 1500, "The puff hint badge is really drawn on screen long enough to read (%d ms)" % _hint_ms("✧  Puff the wind here"))

	# --- summary -----------------------------------------------------------
	await _seconds(0.6)
	print("FLOW386 done sortie_s=%.1f since_init_s=%.1f zone=%s sunbeams=%d wick=%s lantern_grove=%s ways=%s gate=%s find=%s crouch_taken=%s glide_starts=%d" % [
		_stamp(), float(Time.get_ticks_msec() - started_msec) / 1000.0, str(game.island.id),
		game.progress.sunbeam_count(), str(bool(game.progress.story.get("star-wick", false))),
		str(bool(game.progress.zone_lantern_lit("grove"))), str(game.progress.lantern_ways.keys()),
		str(bool(game.wind_uses.authored.solved)), str(bool(game.progress.story.get("find-market-stall", false))),
		str(crouch_taken), int(explorer.glide_starts),
	])
	print("MEASURE386 dead_max_s=%.2f dead_stretches=%d captions=%d glide_hint_drawn_ms=%d puff_hint_drawn_ms=%d" % [
		float(watch.dead_max), watch.dead_list.size(), watch.last_captions.size(),
		_hint_ms("↑  Hold to float down on your sail"), _hint_ms("✧  Puff the wind here"),
	])
	_complete()
