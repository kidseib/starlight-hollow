# Piece 643 audit: the story ending, attacked from the save, the trigger, the
# clock and the HUD text. Evidence only; not a suite entry.
#
#   qa.ps1 -Out build/qa/643/audit1 -Scenario tools/qa/qa_643_audit.gd
#
# 1. Save fixtures (no 643 key): one-lantern old save, fresh save, a tampered
#    save with six real zone flags plus duplicates and strays, a clean
#    seven-flag save, and a save with the real story-ending flag.
# 2. An old-shape six-lantern save from disk boots unfinished, cannot fire on
#    its stray flags, and reaches the ending when the real Hollow lantern is lit.
# 3. Exactly once: the last lantern, two extra relit beats and a direct
#    `_begin_story_ending` in the same frame still start one ending; after the
#    title, Play, walk away, walk back to the Star Tree and two more relit
#    beats start nothing.
# 4. Reload on the finished save: title, no replay, star and silence kept.
# 5. A fresh save created after the ending flag exists replays the ending.
# 6. Frame times before, during and after the ending (worst frame and phase),
#    measured with a Node `_process` wall-clock sampler, no print inside.
# 7. Live HUD text scanned during an ending in pad mode (real joypad event
#    sets `hud.pad_active`) and in touch mode (`explorer.touch_mode = true`);
#    this host reports `touchscreen=false`, so touch is simulated.
extends "res://tools/qa/qa_base.gd"

const ZONES := ["meadow", "grove", "falls", "peaks", "words", "cove", "hollow"]
const TREE_X := -8.0
const TREE_Z := -5.0
const FRAME_BAR_MS := 22.2


class FrameMeter extends Node:
	var last_us := 0
	var t0_us := 0
	var samples: Array = []
	var on := false

	func start() -> void:
		last_us = Time.get_ticks_usec()
		t0_us = last_us
		samples.clear()
		on = true

	func stop() -> void:
		on = false

	func now_ms() -> float:
		return float(Time.get_ticks_usec() - t0_us) / 1000.0

	func _process(_delta: float) -> void:
		if not on:
			return
		var now := Time.get_ticks_usec()
		if last_us == 0:
			last_us = now
			return
		samples.append([float(now - t0_us) / 1000.0, float(now - last_us) / 1000.0])
		last_us = now


func _scenario() -> void:
	await _wait_control()
	var catalog = game.catalog
	var touch_host := DisplayServer.is_touchscreen_available()
	print("AUD643 host touchscreen=%s window=%s renderer=%s" % [str(touch_host), str(DisplayServer.window_get_size()), str(RenderingServer.get_current_rendering_method())])

	# --- 1. save fixtures ---------------------------------------------------
	var fresh_base := base + "-fresh643"
	var fresh = load("res://world/adventure/adventure_save.gd").new(catalog, fresh_base)
	_check(fresh.story_lantern_count() == 0 and not fresh.story_ending_done(), "a fresh save starts with 0 lanterns and the ending not done")

	var one_base := base + "-old1"
	_write_save(one_base, _old_shape(["lantern-meadow", "story-open-told"], ["grove"]))
	var one = load("res://world/adventure/adventure_save.gd").new(catalog, one_base)
	_check(one.story_lantern_count() == 1 and one.zone_lantern_lit("meadow") and not one.story_ending_done(), "old-shape one-lantern save (no 643 key) loads with 1 lantern, unfinished, Grove open")

	var tamper_story := ["lantern-meadow", "lantern-meadow", "lantern-grove", "lantern-falls",
		"lantern-peaks", "lantern-words", "lantern-cove", "lantern-mars", "lantern-",
		"lantern-hollow ", "story-ending ", "lantern-HOLLOW"]
	var old_base := base + "-old6"
	_write_save(old_base, _old_shape(tamper_story, ["grove", "falls", "peaks", "words", "cove", "hollow"]))
	var old = load("res://world/adventure/adventure_save.gd").new(catalog, old_base)
	_check(old.story_lantern_count() == 6, "tampered 12-entry story array counts 6 (duplicate lantern-meadow once, lantern-mars/-/hollow-space/HOLLOW and 'story-ending ' dropped): %d" % old.story_lantern_count())
	_check(not old.story_ending_done(), "the stray 'story-ending ' (trailing space) does not mark the ending done")
	_check(old.island_unlocked("hollow"), "the old save's lantern_ways still open the Hollow")

	var seven_story: Array = []
	for zone in ZONES:
		seven_story.append("lantern-" + zone)
		seven_story.append("lantern-" + zone)
	var seven_base := base + "-seven"
	_write_save(seven_base, _old_shape(seven_story, ZONES))
	var seven = load("res://world/adventure/adventure_save.gd").new(catalog, seven_base)
	_check(seven.story_lantern_count() == 7, "every zone lantern listed twice still counts 7, not 14 (%d)" % seven.story_lantern_count())
	_check(not seven.story_ending_done(), "seven lanterns without the finish mark load unfinished")

	var done_base := base + "-done"
	_write_save(done_base, _old_shape(seven_story + ["story-ending"], ZONES))
	var done = load("res://world/adventure/adventure_save.gd").new(catalog, done_base)
	_check(done.story_ending_done() and done.story_lantern_count() == 7, "the real story-ending flag loads done beside 7 lanterns")

	# The count comes from flags, not from scene lantern objects.
	var live_save = game.progress
	var real_lantern = game.island.zone_lantern
	var lantern_lit_before: bool = real_lantern.is_lantern_lit()
	live_save.story["lantern-meadow"] = true
	_check(live_save.story_lantern_count() == 1 and not real_lantern.is_lantern_lit(), "a lantern flag counts 1 while the scene lantern is still dark (flag %s, scene lit %s)" % [str(live_save.zone_lantern_lit("meadow")), str(real_lantern.is_lantern_lit())])
	live_save.story.erase("lantern-meadow")
	_check(live_save.story_lantern_count() == 0, "clearing the flag returns the count to 0 with the scene unchanged")
	live_save.story["lantern-meadow"] = lantern_lit_before

	# --- 2. old-shape six-lantern save from disk reaches the ending ---------
	await _free_game()
	await _boot_on(old_base, true)
	await _seconds(1.5)
	_check(game.island.id == "meadow" and not game.story_ending_active and game.story_ending_plays == 0, "old six-lantern save boots to play with no ending (plays=%d active=%s count=%d)" % [game.story_ending_plays, str(game.story_ending_active), game.progress.story_lantern_count()])
	_check(game.progress.story_lantern_count() == 6 and not game.progress.story_ending_done(), "the loaded old save is unfinished with 6 lanterns after boot")

	# Pad mode through a real joypad button event (Y is not bound to a game action here).
	_send_pad_button(JOY_BUTTON_Y, true)
	_send_pad_button(JOY_BUTTON_Y, false)
	await _frames(3)
	_check(game.hud.pad_active and not explorer.touch_mode, "a real joypad event switches the HUD to pad words (pad=%s touch=%s)" % [str(game.hud.pad_active), str(explorer.touch_mode)])

	game._travel("hollow")
	await _frames(6)
	_check(game.island.id == "hollow", "the old save travels to the Hollow (zone=%s)" % game.island.id)
	await _wait_quiet(18.0)
	# The hum fades up from the lit floor over about 3 s (existing sound ramp).
	var hum_until := Time.get_ticks_msec() + 6000
	while Time.get_ticks_msec() < hum_until:
		if game.sound.eater.playing and game.sound.eater.volume_db > -30.0:
			break
		await physics_frame
	await _seconds(0.5)
	var hollow_lantern = game.island.zone_lantern
	_check(is_instance_valid(hollow_lantern) and not hollow_lantern.is_lantern_lit(), "the Hollow lantern is dark before the last pay")
	_check(not game.story_ending_active and game.story_ending_plays == 0, "no ending before the last lantern")
	var hum_before: float = game.sound.eater.volume_db
	_check(game.sound.eater.playing and hum_before > -40.0, "the Eater's hum runs before the ending (%.1f dB)" % hum_before)

	# --- 3/6/7. pay, same-frame double-fire attacks, frames, prompt scan ----
	var meter := FrameMeter.new()
	root.add_child(meter)
	# Pad host: the injected joypad event set it once; a real mouse motion event
	# can flip it back on this desktop, so every pad scan holds it true.
	game.hud.pad_active = true
	meter.start()
	await _seconds(2.0)
	var t_before_end := meter.now_ms()

	var key_rx := RegEx.new()
	key_rx.compile("(?i)(press|hold)\\s+(e|q)\\b")
	var bad_pad: Dictionary = {}
	var scan_max_us := 0
	var scan_count := 0
	var pad_scans := 0
	var scan_nodes: Array = []
	var next_scan_usec := 0

	var pay_ticks := Time.get_ticks_msec()
	hollow_lantern._pay()
	# Same call stack: two extra relit beats and a direct begin call.
	game._on_relit_beat("hollow", Vector3.ZERO, [], false)
	game._begin_story_ending("same_frame")
	game._on_relit_beat("hollow", Vector3.ZERO, [], false)
	var t_pay := meter.now_ms()
	var same_frame_ok: bool = game.story_ending_plays == 1 and game.story_ending_active and game.progress.story_ending_done()
	_check(same_frame_ok, "the last lantern plus two extra relit beats and a direct begin in the same call stack start exactly one ending (plays=%d active=%s)" % [game.story_ending_plays, str(game.story_ending_active)])

	var t_star := -1.0
	var t_card := -1.0
	var t_title := -1.0
	var card_seen := false
	var deadline := pay_ticks + 80000
	while Time.get_ticks_msec() < deadline:
		var h = game.hud
		if t_star < 0.0 and game.story_star_lit and is_instance_valid(game.island) and game.island.id == "meadow":
			t_star = meter.now_ms()
		if not card_seen and h.ending_card_open():
			card_seen = true
			t_card = meter.now_ms()
		if card_seen and h.start_card.visible and not game.story_ending_active and not game.entered:
			t_title = meter.now_ms()
			break
		var now_usec := Time.get_ticks_usec()
		if now_usec >= next_scan_usec:
			next_scan_usec = now_usec + 200000
			var scan_started := Time.get_ticks_usec()
			h.pad_active = true
			scan_nodes = h.find_children("*", "Label", true, false)
			scan_nodes.append_array(h.find_children("*", "Button", true, false))
			scan_nodes.append_array(h.find_children("*", "RichTextLabel", true, false))
			var texts: Array = [h.prompt_text, h.hint_text, h.guide_prompt, h.guide_objective, h.guide_title, h.guide_step, h.caption.text]
			for node in scan_nodes:
				if is_instance_valid(node) and node.is_visible_in_tree():
					texts.append(str(node.get("text")))
			for text in texts:
				if text != "" and key_rx.search(text) != null:
					bad_pad[text] = true
			scan_count += 1
			pad_scans += 1
			scan_max_us = maxi(scan_max_us, Time.get_ticks_usec() - scan_started)
		await process_frame

	_check(same_frame_ok and game.story_ending_plays == 1, "the ending still started once at the title (plays=%d)" % game.story_ending_plays)
	_check(t_star > t_pay and t_card > t_star and t_title > t_card, "the ending marks all landed (pay=%.0f star=%.0f card=%.0f title=%.0f ms)" % [t_pay, t_star, t_card, t_title])
	_check(bad_pad.is_empty(), "no 'Press E'/'Press Q'/'hold E' text on the HUD during the ending in pad mode (scans=%d, bad=%s)" % [pad_scans, str(bad_pad.keys())])
	_check(game.hud._device_words("Press Q") == "Press B" and game.hud._device_words("hold E") == "hold X" and game.hud._device_words("Click") == "X", "pad words map Press Q -> Press B, hold E -> hold X, Click -> X (%s / %s / %s)" % [game.hud._device_words("Press Q"), game.hud._device_words("hold E"), game.hud._device_words("Click")])
	_check(game.progress.story_ending_done(), "the old save now records the ending on disk")

	# Observe the title for 2.5 s (after window), then stop the frame meter.
	var observe_until := Time.get_ticks_msec() + 2500
	while Time.get_ticks_msec() < observe_until:
		await process_frame
	meter.stop()
	_report_frames(meter, t_before_end, t_pay, t_star, t_card, t_title, scan_max_us)
	# The worst frame after the title is measured over the 2.5 s window.
	var after_worst := 0.0
	for s in meter.samples:
		if float(s[0]) >= t_title + 250.0:
			after_worst = maxf(after_worst, float(s[1]))
	_check(game.story_ending_plays == 1 and not game.story_ending_active, "nothing restarts the ending while the title sits (plays=%d)" % game.story_ending_plays)
	_check(not game.hud.ending_card_open(), "the closing card closed itself before the title")

	# --- walk away and back to the Star Tree on the finished save -----------
	await _press_play()
	await _wait_control()
	await _frames(4)
	_check(game.story_ending_plays == 1 and not game.story_ending_active, "Play on the finished save does not restart the ending (plays=%d)" % game.story_ending_plays)
	var at_tree := Vector2(explorer.position.x - TREE_X, explorer.position.z - TREE_Z).length()
	_key(KEY_S, true)
	await _seconds(1.4)
	_key(KEY_S, false)
	await _frames(4)
	var away := Vector2(explorer.position.x - TREE_X, explorer.position.z - TREE_Z).length()
	_key(KEY_W, true)
	await _seconds(1.5)
	_key(KEY_W, false)
	await _frames(4)
	var back := Vector2(explorer.position.x - TREE_X, explorer.position.z - TREE_Z).length()
	_check(away > at_tree + 1.0 and back < at_tree + 0.8, "she walks away from the Star Tree and back to it (%.2f -> %.2f -> %.2f m from the axis)" % [at_tree, away, back])
	game._on_relit_beat("hollow", Vector3.ZERO, [], false)
	game._on_relit_beat("hollow", Vector3.ZERO, [], false)
	var stand_until := Time.get_ticks_msec() + 3000
	while Time.get_ticks_msec() < stand_until:
		await physics_frame
	_check(game.story_ending_plays == 1 and not game.story_ending_active and not game.hud.ending_card_open(), "standing back at the Star Tree with 7 lanterns and two more relit beats starts nothing (plays=%d active=%s card=%s)" % [game.story_ending_plays, str(game.story_ending_active), str(game.hud.ending_card_open())])
	_check(game.progress.story_ending_done(), "the save stays marked done after the walk-back")

	# --- 4. reload on the finished save -------------------------------------
	await _free_game()
	await _boot_on(old_base, false)
	await _frames(4)
	_check(game.hud.start_card.visible and game.hud.enter_button.text == "Play", "a reload on the finished save opens on the title")
	await _press_play()
	await _wait_control()
	await _seconds(3.0)
	_check(game.story_ending_plays == 0 and not game.story_ending_active and not game.hud.ending_card_open(), "a reload on the finished save does not replay the ending (plays=%d)" % game.story_ending_plays)
	_check(game.tree_top_star.visible and game.tree_light.light_energy >= 5.0 and not game.sound.eater.playing, "a reload keeps the star lit (%.2f) and the hum stopped (%s)" % [game.tree_light.light_energy, str(game.sound.eater.playing)])

	# --- 5. a fresh save (all 7 flags, no finish mark) replays the ending ---
	# Created after the old save's ending flag exists, so this is a new save.
	var replay_base := base + "-replay643"
	var replay_story: Array = []
	for zone in ZONES:
		replay_story.append("lantern-" + zone)
	_write_save(replay_base, _old_shape(replay_story, ZONES))
	await _free_game()
	await _boot_on(replay_base, false)
	await _frames(4)
	_check(not game.progress.story_ending_done() and game.progress.story_lantern_count() == 7 and game.story_ending_plays == 0, "a fresh save with 7 lanterns and no finish mark loads unfinished at the title (done=%s count=%d plays=%d)" % [str(game.progress.story_ending_done()), game.progress.story_lantern_count(), game.story_ending_plays])
	await _press_play()
	await _frames(6)
	# Touch mode as the prior probes simulate it (this host is not a touchscreen).
	explorer.touch_mode = true
	game.hud.pad_active = false
	var bad_touch: Dictionary = {}
	var touch_scans := 0
	var next_touch_scan := 0
	var replay_card := false
	var replay_title := false
	var replay_deadline := Time.get_ticks_msec() + 60000
	while Time.get_ticks_msec() < replay_deadline:
		var h = game.hud
		if h.ending_card_open():
			replay_card = true
		if replay_card and h.start_card.visible and not game.story_ending_active and not game.entered:
			replay_title = true
			break
		var now_usec := Time.get_ticks_usec()
		if now_usec >= next_touch_scan:
			next_touch_scan = now_usec + 200000
			h.pad_active = false
			explorer.touch_mode = true
			var nodes: Array = h.find_children("*", "Label", true, false)
			nodes.append_array(h.find_children("*", "Button", true, false))
			nodes.append_array(h.find_children("*", "RichTextLabel", true, false))
			var texts: Array = [h.prompt_text, h.hint_text, h.guide_prompt, h.guide_objective, h.guide_title, h.guide_step, h.caption.text]
			for node in nodes:
				if is_instance_valid(node) and node.is_visible_in_tree():
					texts.append(str(node.get("text")))
			for text in texts:
				if text != "" and key_rx.search(text) != null:
					bad_touch[text] = true
			touch_scans += 1
		await physics_frame
	_check(game.story_ending_plays == 1 and replay_title, "a fresh save replays the ending on Play (plays=%d card=%s title=%s)" % [game.story_ending_plays, str(replay_card), str(replay_title)])
	_check(bad_touch.is_empty(), "no 'Press E'/'Press Q'/'hold E' text on the HUD during the ending in touch mode (scans=%d, bad=%s; simulated, host touchscreen=%s)" % [touch_scans, str(bad_touch.keys()), str(touch_host)])
	_check(game.hud._device_words("Press Q") == "Press ↻" and game.hud._device_words("hold E") == "hold ✦" and game.hud._device_words("Click") == "✦", "touch words map Press Q -> Press ↻, hold E -> hold ✦, Click -> ✦ (%s / %s / %s)" % [game.hud._device_words("Press Q"), game.hud._device_words("hold E"), game.hud._device_words("Click")])
	_check(explorer.touch_mode and game.progress.story_ending_done(), "touch mode stayed on and the replay save now records the ending")
	await _press_play()
	await _wait_control()
	await _seconds(2.5)
	_check(game.story_ending_plays == 1 and not game.story_ending_active and not game.hud.ending_card_open(), "the replayed save does not replay a third time on Play (plays=%d)" % game.story_ending_plays)

	print("AUD643 summary host_touchscreen=%s fresh_replay_plays=%d pad_scans=%d pad_bad=%d touch_scans=%d touch_bad=%d after_worst=%.2f" % [str(touch_host), game.story_ending_plays, pad_scans, bad_pad.size(), touch_scans, bad_touch.size(), after_worst])
	meter.queue_free()
	_cleanup_base(fresh_base)
	_cleanup_base(one_base)
	_cleanup_base(old_base)
	_cleanup_base(seven_base)
	_cleanup_base(done_base)
	_cleanup_base(replay_base)
	_complete()


func _old_shape(story: Array, lantern_ways: Array, zone := "meadow") -> Dictionary:
	return {
		"version": 1, "revision": 7, "profile": "normal", "zone": zone, "ended": false,
		"solved": [], "stars": [], "discoveries": [], "pages": {}, "story_pages": [],
		"collected": [], "orbs": [], "story": story, "lantern_ways": lantern_ways,
		"return_lights": [], "hours": {}, "quests": [], "quest_items": [],
		"bundles": {"petal": 0, "dust": 0, "mote": 0}, "gifts": {"petal": 0, "dust": 0, "mote": 0},
		"gates": [], "arbor": 0, "wishes": 0, "legacy_bonus": 0,
		"upgrades": [], "shards": [], "placed": [], "grotto": false,
		"learning": {}, "difficulty": "auto",
	}


func _write_save(save_base: String, data: Dictionary) -> void:
	var file := FileAccess.open(save_base + "-0.json", FileAccess.WRITE)
	file.store_string(JSON.stringify(data))
	file.close()


func _cleanup_base(save_base: String) -> void:
	for slot in 2:
		DirAccess.remove_absolute(ProjectSettings.globalize_path("%s-%d.json" % [save_base, slot]))


func _free_game() -> void:
	if is_instance_valid(game):
		game.explorer.set_active(false)
		if is_instance_valid(game.voice):
			game.voice.stop()
		if is_instance_valid(game.sound):
			game.sound.stop()
		game.queue_free()
	await _frames(6)


func _boot_on(save_base: String, click_play := true) -> void:
	game = GAME.instantiate()
	game.save_base = save_base
	root.add_child(game)
	explorer = game.explorer
	await _frames(8)
	if click_play:
		await _press_play()
		await _wait_control()
	await _frames(4)


func _send_pad_button(button: JoyButton, pressed: bool) -> void:
	var event := InputEventJoypadButton.new()
	event.device = 0
	event.button_index = button
	event.pressed = pressed
	event.pressure = 1.0 if pressed else 0.0
	Input.parse_input_event(event)
	Input.flush_buffered_events()


func _phase_of(t: float, t_pay: float, t_star: float, t_card: float, t_title: float) -> String:
	if t < t_pay:
		return "before"
	if t < t_star - 50.0:
		return "travel_home"
	if t < t_star + 1000.0:
		return "star_window"
	if t < t_card:
		return "lines"
	if t < t_title:
		return "card"
	if t < t_title + 250.0:
		return "title"
	return "after"


func _report_frames(meter: FrameMeter, t_before_end: float, t_pay: float, t_star: float, t_card: float, t_title: float, scan_max_us: float) -> void:
	var stats := {}
	var top: Array = []
	for s in meter.samples:
		var t: float = s[0]
		var ms: float = s[1]
		var phase := _phase_of(t, t_pay, t_star, t_card, t_title)
		if not stats.has(phase):
			stats[phase] = {"n": 0, "max": 0.0, "max_t": 0.0, "over": 0}
		var st: Dictionary = stats[phase]
		st["n"] += 1
		if ms > st["max"]:
			st["max"] = ms
			st["max_t"] = t
		if ms > FRAME_BAR_MS:
			st["over"] += 1
		if phase != "before" and phase != "after":
			top.append([t - t_pay, ms, phase, t - t_star])
	top.sort_custom(func(a, b): return float(a[1]) > float(b[1]))
	var parts: Array = []
	for phase in ["before", "travel_home", "star_window", "lines", "card", "title", "after"]:
		if stats.has(phase):
			var st: Dictionary = stats[phase]
			parts.append("%s n=%d max=%.2f@%.0fms over22.2=%d" % [phase, st["n"], st["max"], st["max_t"] - t_pay, st["over"]])
	var top_text: Array = []
	for i in mini(8, top.size()):
		top_text.append("t=%+.0fms ms=%.2f %s dt_star=%+.0fms" % [float(top[i][0]), float(top[i][1]), str(top[i][2]), float(top[i][3])])
	var star_list: Array = []
	for s in meter.samples:
		if float(s[0]) >= t_star - 50.0 and float(s[0]) <= t_star + 1000.0:
			star_list.append([float(s[0]) - t_star, float(s[1])])
	star_list.sort_custom(func(a, b): return float(a[1]) > float(b[1]))
	var star_top: Array = []
	for i in mini(4, star_list.size()):
		star_top.append("dt_star=%+.0fms ms=%.2f" % [float(star_list[i][0]), float(star_list[i][1])])
	print("AUD643 frames total=%d baseline=%.0f star_bar=%.1f scan_max_ms=%.2f marks pay=0 star=%.0f card=%.0f title=%.0f %s" % [meter.samples.size(), t_before_end, FRAME_BAR_MS, float(scan_max_us) / 1000.0, t_star - t_pay, t_card - t_pay, t_title - t_pay, " | ".join(parts)])
	print("AUD643 during_top = %s" % str(top_text))
	print("AUD643 star_window_top = %s" % str(star_top))


func _window_max(meter: FrameMeter, from_ms: float, to_ms: float) -> float:
	var worst := 0.0
	for s in meter.samples:
		if float(s[0]) >= from_ms and float(s[0]) <= to_ms:
			worst = maxf(worst, float(s[1]))
	return worst


func _wait_quiet(max_seconds: float) -> void:
	var until := Time.get_ticks_msec() + int(max_seconds * 1000.0)
	while Time.get_ticks_msec() < until:
		if is_instance_valid(game) and not game.voice.playing and game.line_queue.is_empty() and game.queued_recording.is_empty():
			break
		await physics_frame
