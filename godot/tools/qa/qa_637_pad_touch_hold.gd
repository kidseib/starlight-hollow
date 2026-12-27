extends "res://tools/qa/qa_base.gd"

## 637 audit must-fix 1/2: the chapter-2 hold from pad, touch and keyboard on
## one host, with the device words and the touch controls following the input
## the child last used.
##
## The bug this proves fixed: on a touchscreen Windows host `explorer.touch_mode`
## booted true, and `zap_held()` then ignored the pad and the keyboard, so a
## child on a handheld could not hold X (or E) to pay the little lantern.
##
## What this proves: injected InputEventJoypadButton (X, the "zap" binding) and
## an injected InputEventScreenTouch on the drawn zap control each set the same
## shared input, keep the hold climbing, and pay the lantern; a key hold pays
## too while touch mode was on. It also checks the device words for pad, touch
## and keyboard, including the two old "Press Q" captions.
##
## What it cannot prove: no real controller and no real finger were used. The
## events go through the engine's normal injected input path, not through a
## device driver. The touch position is the drawn zap control mapped to the
## window, the same mapping qa_340 and qa_491 use.

const STAR_SEED_LINE := "The Star Seed needs the Starbolt. Press Q to switch."

var lantern: Node3D
var control_ok := false


func _scenario() -> void:
	await _wait_control()
	if not control_ok:
		return
	# A returning child: chapter 1 is done on the save, so chapter 2 is open.
	game.progress.story["star-lantern-lit"] = true
	game.progress.story["star-wick"] = true
	game.progress.write()
	game.star_lantern.refresh_island(game.island)
	game.star_lantern._apply_lit()
	lantern = game.meadow_return_lantern
	if not is_instance_valid(lantern):
		_check(false, "Meadow builds the chapter 2 lantern")
		return
	game.hud.captions_enabled = true
	print("HOLD637_BOOT touch_mode=%s touchscreen=%s mobile=%s pad_active=%s device=%s" % [
		str(explorer.touch_mode), str(DisplayServer.is_touchscreen_available()),
		str(OS.has_feature("mobile")), str(game.hud.pad_active), explorer.input_device,
	])
	_check(not (DisplayServer.is_touchscreen_available() and not OS.has_feature("mobile") and explorer.touch_mode),
		"A touchscreen desktop host boots in keyboard and mouse, not touch mode (touch_mode=%s)" % str(explorer.touch_mode))

	# Walk in to the lantern and let the ask fire, like a child arriving.
	var near := lantern.global_position + Vector3(2.8, 0.0, 3.4)
	near.y = game.island._ground_at(near.x, near.z)
	await _walk_to(near, 1.6, 25.0)
	for i in 300:
		if bool(lantern.asked_once):
			break
		await _frames(1)
	_check(bool(lantern.asked_once) and is_instance_valid(lantern.target),
		"Approaching the little lantern opens its ask and its zap target")

	# --- 1. Pad hold, with the touch controls forced on as the old bug had ---
	# The old touchscreen-host boot state. The pad press must still hold.
	explorer.touch_mode = true
	game.hud.pad_active = false
	await _frames(2)
	var paper: Vector3 = lantern.global_position + Vector3(0.58, 1.78, 0)
	_check(await _aim_paper(lantern, paper), "The pad hold aims at the paper on the real shot ray")
	_pad_button(JOY_BUTTON_X, true)
	await _frames(5)
	print("HOLD637_PAD pressed zap_held=%s touch_mode=%s device=%s pad_active=%s hold=%.2f" % [
		str(explorer.zap_held()), str(explorer.touch_mode), explorer.input_device,
		str(game.hud.pad_active), float(lantern.hold),
	])
	_check(bool(explorer.zap_held()), "A pad X press reads as the shared zap input while touch mode was on")
	_check(not explorer.touch_mode and explorer.input_device == "pad" and game.hud.pad_active,
		"The pad press makes the pad the active device (touch_mode=%s device=%s pad_active=%s)" % [
			str(explorer.touch_mode), explorer.input_device, str(game.hud.pad_active)])
	var pad_words: String = str(game.hud._device_words(str(lantern.HINT_LINE[1])))
	var pad_seed: String = str(game.hud._device_words(STAR_SEED_LINE))
	var pad_grove: String = str(game.hud._device_words(GroveStory.RESCUE_HINTS["grove-letter-s"]))
	_check(pad_words.contains("hold X") and not pad_words.contains("hold E"), "The pad hint reads hold X ('%s')" % pad_words)
	_check(pad_seed.contains("Press B") and not pad_seed.contains("Press Q"), "The Star Seed caption reads Press B on a pad ('%s')" % pad_seed)
	_check(pad_grove.contains("Press B") and pad_grove.contains("free the letter S") and not pad_grove.contains("Press Q"),
		"The Grove rescue hint reads Press B on a pad")
	var pad_paid := await _hold_until(lantern)
	_pad_button(JOY_BUTTON_X, false)
	await _frames(4)
	print("HOLD637_PAD paid=%s hold=%.2f" % [str(pad_paid), float(lantern.hold)])
	_check(pad_paid, "Holding X on the pad pays the little lantern (hold=%.2f)" % float(lantern.hold))
	_check(bool(game.progress.story.get("meadow-return-lit", false)), "The pad payoff writes meadow-return-lit")
	await _seconds(0.6)
	_check(_latest_disk_story().has("meadow-return-lit"), "The pad payoff reaches the disk checkpoint")

	# --- 2. Touch hold on a fresh lantern of the same kind -------------------
	game.progress.story.erase("meadow-return-lit")
	explorer.touch_mode = false
	game.hud.pad_active = false
	var touch_lantern: Node3D = await _fresh_lantern("TouchHoldLantern")
	var touch_paper: Vector3 = touch_lantern.global_position + Vector3(0.58, 1.78, 0)
	_check(await _aim_paper(touch_lantern, touch_paper), "The touch hold aims at the paper on the real shot ray")
	var spots: Dictionary = explorer.controls()
	var touch_at := _window_point(Vector2(spots.zap))
	var touch_down := InputEventScreenTouch.new()
	touch_down.index = 0
	touch_down.position = touch_at
	touch_down.pressed = true
	Input.parse_input_event(touch_down)
	Input.flush_buffered_events()
	await _frames(5)
	print("HOLD637_TOUCH pressed finger=%d zap_held=%s touch_mode=%s device=%s pad_active=%s hold=%.2f" % [
		explorer.zap_finger, str(explorer.zap_held()), str(explorer.touch_mode),
		explorer.input_device, str(game.hud.pad_active), float(touch_lantern.hold),
	])
	_check(explorer.zap_finger == 0 and bool(explorer.zap_held()), "Touching the on-screen star reads as the shared zap input")
	_check(explorer.touch_mode and explorer.input_device == "touch" and not game.hud.pad_active,
		"The touch makes touch the active device (touch_mode=%s device=%s pad_active=%s)" % [
			str(explorer.touch_mode), explorer.input_device, str(game.hud.pad_active)])
	var touch_words: String = str(game.hud._device_words(str(lantern.HINT_LINE[1])))
	var touch_seed: String = str(game.hud._device_words(STAR_SEED_LINE))
	var touch_grove: String = str(game.hud._device_words(GroveStory.RESCUE_HINTS["grove-letter-s"]))
	_check(touch_words.contains("hold ✦") and not touch_words.contains("hold E"), "The touch hint reads hold ✦ ('%s')" % touch_words)
	_check(touch_seed.contains("Press ↻") and not touch_seed.contains("Press Q"), "The Star Seed caption reads Press ↻ on touch ('%s')" % touch_seed)
	_check(touch_grove.contains("Press ↻") and touch_grove.contains("free the letter S") and not touch_grove.contains("Press Q"),
		"The Grove rescue hint reads Press ↻ on touch")
	var touch_paid := await _hold_until(touch_lantern)
	var touch_up := InputEventScreenTouch.new()
	touch_up.index = 0
	touch_up.position = touch_at
	touch_up.pressed = false
	Input.parse_input_event(touch_up)
	Input.flush_buffered_events()
	await _frames(4)
	print("HOLD637_TOUCH paid=%s hold=%.2f finger=%d" % [str(touch_paid), float(touch_lantern.hold), explorer.zap_finger])
	_check(touch_paid, "Holding the on-screen star pays the little lantern (hold=%.2f)" % float(touch_lantern.hold))
	_check(bool(game.progress.story.get("meadow-return-lit", false)), "The touch payoff writes meadow-return-lit")
	await _seconds(0.6)
	_check(_latest_disk_story().has("meadow-return-lit"), "The touch payoff reaches the disk checkpoint")

	# --- 3. Sticky words: a key after a touch brings keyboard words back -----
	_key(KEY_E, true)
	await _frames(3)
	_key(KEY_E, false)
	await _frames(3)
	var back_words: String = str(game.hud._device_words(str(lantern.HINT_LINE[1])))
	var back_seed: String = str(game.hud._device_words(STAR_SEED_LINE))
	print("HOLD637_WORDS_AFTER_KEY touch_mode=%s device=%s pad_active=%s words='%s'" % [
		str(explorer.touch_mode), explorer.input_device, str(game.hud.pad_active), back_words,
	])
	_check(not explorer.touch_mode and explorer.input_device == "keyboard_mouse" and not game.hud.pad_active,
		"A key press after a touch returns to keyboard and mouse")
	_check(back_words.contains("hold E") and not back_words.contains("hold ✦") and back_seed.contains("Press Q"),
		"The words follow the key again (hint='%s' seed='%s')" % [back_words, back_seed])

	# --- 4. Keyboard hold while touch mode was forced on ---------------------
	game.progress.story.erase("meadow-return-lit")
	explorer.touch_mode = true
	game.hud.pad_active = false
	var key_lantern: Node3D = await _fresh_lantern("KeyHoldLantern")
	var key_paper: Vector3 = key_lantern.global_position + Vector3(0.58, 1.78, 0)
	_check(await _aim_paper(key_lantern, key_paper), "The key hold aims at the paper on the real shot ray")
	explorer.touch_mode = true
	await _frames(1)
	_key(KEY_E, true)
	await _frames(5)
	print("HOLD637_KEY pressed zap_held=%s touch_mode=%s device=%s pad_active=%s hold=%.2f" % [
		str(explorer.zap_held()), str(explorer.touch_mode), explorer.input_device,
		str(game.hud.pad_active), float(key_lantern.hold),
	])
	_check(bool(explorer.zap_held()), "A key E press reads as the shared zap input while touch mode was on")
	_check(not explorer.touch_mode and explorer.input_device == "keyboard_mouse" and not game.hud.pad_active,
		"The key press makes keyboard and mouse the active device")
	var key_paid := await _hold_until(key_lantern)
	_key(KEY_E, false)
	await _frames(4)
	print("HOLD637_KEY paid=%s hold=%.2f" % [str(key_paid), float(key_lantern.hold)])
	_check(key_paid, "Holding E on the keyboard pays the little lantern (hold=%.2f)" % float(key_lantern.hold))
	_check(bool(game.progress.story.get("meadow-return-lit", false)), "The key payoff writes meadow-return-lit")
	await _seconds(0.6)
	_check(_latest_disk_story().has("meadow-return-lit"), "The key payoff reaches the disk checkpoint")

	_complete()


func _fresh_lantern(tag: String) -> Node3D:
	game.progress.story.erase("meadow-return-lit")
	var node: Node3D = preload("res://world/adventure/meadow_lantern.gd").new()
	node.name = tag
	node.setup(game, explorer, game.star_lantern)
	root.add_child(node)
	# The hold is what this probe tests; the ask already fired at the first one.
	node.asked_once = true
	await _frames(6)
	return node


func _pad_button(index: int, pressed: bool) -> void:
	var event := InputEventJoypadButton.new()
	event.button_index = index
	event.pressed = pressed
	Input.parse_input_event(event)
	Input.flush_buffered_events()


func _hold_until(node: Node3D) -> bool:
	var started := Time.get_ticks_msec()
	var limit := int((float(node.HOLD_TIME) + 0.9) * 1000.0)
	while Time.get_ticks_msec() - started < limit:
		if bool(node.paid):
			break
		await physics_frame
	return bool(node.paid)


func _aim_paper(node: Node3D, point: Vector3) -> bool:
	for attempt in 3:
		if explorer.third_person:
			_aim_shot_at(point)
		else:
			await _turn_to(point, 0.02)
			await _pitch_to(point)
		for i in 6:
			await physics_frame
		var fwd := -explorer.camera.global_transform.basis.z
		var want := (point - explorer.camera.global_position).normalized()
		var hit: bool = is_instance_valid(node.target) and explorer.aim.is_colliding() and explorer.aim.get_collider() == node.target
		print("HOLD637_AIM %s attempt=%d third_person=%s dot=%.4f hit=%s" % [
			node.name, attempt + 1, str(explorer.third_person), fwd.dot(want), str(hit),
		])
		if hit:
			await _frames(2)
			return true
	await _frames(2)
	return is_instance_valid(node.target) and explorer.aim.is_colliding() and explorer.aim.get_collider() == node.target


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
