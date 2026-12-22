# Piece 529 guard: the three prompt and caption defects from the 528 hand walk.
#   D15 the Star Seed whisk caption names the key the code switches tools on.
#   D16 the opening-choice / key prompt shows in the opening arc (Glade, Star Tree).
#   D20 the Cove chest prompt says to stow the Leafwhisk before placing the shell.
#   qa.ps1 -Out build/qa/529/prompts -Scenario tools/qa/qa_529_prompts.gd
# The fixture is the 525 Falls save (opening-lantern-ask set, no star-lantern-lit,
# Grove finished, falls sluice open); each land's state is written before travel.
extends "res://tools/qa/qa_base.gd"

const SAVE_525 := "{\"arbor\":0,\"bundles\":{\"dust\":0,\"mote\":0,\"petal\":0},\"collected\":[],\"difficulty\":\"auto\",\"discoveries\":[\"meadow-sunbeam-mossy\",\"meadow-teacup\",\"meadow-first-spark\",\"meadow-sunbeam-trail\",\"meadow-sunbeam-root\"],\"ended\":false,\"gates\":[\"falls-mill-sluice\"],\"gifts\":{\"dust\":0,\"mote\":0,\"petal\":0},\"grotto\":false,\"hours\":{},\"lantern_ways\":[],\"learning\":{\"letters\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"memory\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"numbers\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"patterns\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"time\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"words\":{\"attempts\":0,\"firstTry\":0,\"misses\":0}},\"legacy_bonus\":0,\"orbs\":[],\"pages\":{},\"placed\":[],\"profile\":\"normal\",\"quest_items\":[\"grove-letter-s\",\"grove-letter-u\",\"grove-letter-n\",\"falls-paddle-one\",\"falls-paddle-two\",\"falls-paddle-three\"],\"quests\":[\"grove-lost-letters\",\"falls-wheel-repair\"],\"return_lights\":[],\"revision\":83,\"shards\":[],\"solved\":[],\"stars\":[\"grove\"],\"story\":[\"opening-lantern-ask\",\"story-open-told\",\"mossy-home\",\"story-grove-arrive\",\"rescue-grove-letter-s\",\"rescue-grove-letter-u\",\"rescue-grove-letter-n\",\"star-shard\",\"star-planted\",\"story-falls-arrive\",\"wick-honey\"],\"story_pages\":[],\"upgrades\":[],\"version\":1,\"wishes\":0,\"zone\":\"falls\"}"


func _initialize() -> void:
	super._initialize()
	var dst := base + "-0.json"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(base).get_base_dir())
	var f := FileAccess.open(ProjectSettings.globalize_path(dst), FileAccess.WRITE)
	f.store_string(SAVE_525)
	f.close()


func _events_since(mark: int, zone: String, needle := "") -> Array:
	var out: Array = []
	for event: Dictionary in NarrationLog.events:
		if int(event.time) < mark:
			continue
		if not zone.is_empty() and str(event.zone) != zone:
			continue
		if not needle.is_empty() and not str(event.reason).contains(needle) and not str(event.id).contains(needle):
			continue
		out.append(event)
	return out


func _wait_quiet(limit := 20.0) -> bool:
	var deadline := Time.get_ticks_msec() + int(limit * 1000.0)
	while Time.get_ticks_msec() < deadline:
		if not game.voice.playing and game.line_queue.is_empty() and game.queued_recording.is_empty():
			return true
		await _frames(1)
	return false


func _travel_to(id: String) -> bool:
	game.progress.zone = id
	game.progress.write()
	game._travel(id)
	for i in 900:
		await _frames(1)
		if is_instance_valid(game.island) and game.island.id == id and not game.travel_queued:
			break
	await _seconds(0.8)
	_ensure_playing()
	await _frames(8)
	return is_instance_valid(game.island) and game.island.id == id


func _stand_first(at: Vector3, look: Vector3) -> void:
	var y: float = game.island._ground_at(at.x, at.z)
	explorer.global_position = Vector3(at.x, y + 0.05, at.z)
	explorer.velocity = Vector3.ZERO
	explorer.third_person = false
	explorer._apply_view()
	await _frames(6)
	_aim_at(look)
	await _frames(8)


func _zap(seconds := 0.3) -> void:
	_key(KEY_E, true)
	await _seconds(seconds)
	_key(KEY_E, false)
	await _frames(10)


func _prompt_now() -> String:
	game._update_prompt()
	await _frames(2)
	return String(game.hud.prompt_text)


## The key the project binds to an input action, as the player reads it.
func _action_key(action: String) -> String:
	for ev in InputMap.action_get_events(action):
		if ev is InputEventKey:
			var code: int = ev.physical_keycode if ev.physical_keycode != 0 else ev.keycode
			return OS.get_keycode_string(code)
	return ""


func _add_strings(list: Array, file: String, text: String) -> void:
	var re := RegEx.new()
	re.compile("\"((?:[^\"\\\\]|\\\\.)*)\"")
	for m in re.search_all(text):
		var s := m.get_string(1)
		if s.length() >= 4 and s.length() <= 240:
			list.append({"file": file, "text": s})


func _walk_gd(dir_path: String, list: Array, counter: Array) -> void:
	var dir := DirAccess.open(dir_path)
	if dir == null:
		return
	dir.list_dir_begin()
	var name := dir.get_next()
	while not name.is_empty():
		if name.begins_with("."):
			name = dir.get_next()
			continue
		var full := dir_path.path_join(name)
		if dir.current_is_dir():
			_walk_gd(full, list, counter)
		elif name.ends_with(".gd") and not name.begins_with("qa_"):
			counter[0] += 1
			var f := FileAccess.open(full, FileAccess.READ)
			if f != null:
				_add_strings(list, full.replace("res://", ""), f.get_as_text())
				f.close()
		name = dir.get_next()
	dir.list_dir_end()


func _scan_switch_text(switch_key: String) -> Dictionary:
	var strings: Array = []
	var counter := [0]
	for d in ["res://world", "res://ui", "res://player"]:
		_walk_gd(d, strings, counter)
	var extra := ["res://world/adventure/content.json", "res://world/adventure/quests.json", "res://world/adventure/honey_lines.json"]
	for path in extra:
		var f := FileAccess.open(path, FileAccess.READ)
		if f != null:
			counter[0] += 1
			_add_strings(strings, path.replace("res://", ""), f.get_as_text())
			f.close()
	var stow_re := RegEx.new()
	stow_re.compile("(?i)(?:press|tap)\\s+([a-z])\\s+(?:to\\s+|key\\s+to\\s*)?switch")
	var switch_texts: Array = []
	var stow_texts: Array = []
	var whisk_texts: Array = []
	for entry: Dictionary in strings:
		var s: String = entry.text
		var low := s.to_lower()
		var m := stow_re.search(s)
		if m != null:
			switch_texts.append(entry)
			_check(m.get_string(1).to_upper() == switch_key,
				"D15: the caption '%s' names the switch key %s (got '%s') [%s]" % [s, switch_key, m.get_string(1).to_upper(), entry.file])
		elif (low.contains("switch") or low.contains("what you carry")) and (s.contains("Press ") or s.contains("press ") or s.begins_with("Tip:")):
			switch_texts.append(entry)
			_check(s.contains(switch_key),
				"D15: the switch text '%s' names the key %s [%s]" % [s, switch_key, entry.file])
			_check(not s.contains("Press F") and not s.contains("press F"),
				"D15: the switch text '%s' does not name F [%s]" % [s, entry.file])
		if s.contains("Stow the Leafwhisk"):
			stow_texts.append(entry)
			_check(s.begins_with(switch_key + "  Stow the Leafwhisk") and s.contains("then Click"),
				"D15: the stow prompt '%s' opens with '%s  Stow the Leafwhisk' and then Click [%s]" % [s, switch_key, entry.file])
		if s.begins_with("Q  ") or s.begins_with("F  "):
			whisk_texts.append(entry)
			_check(s.begins_with(switch_key + "  "), "D15: the tool prompt '%s' opens with the switch key %s [%s]" % [s, switch_key, entry.file])
	print("G529 SCAN files=%d strings=%d switch_texts=%d stow_prompts=%d tool_prompts=%d" % [counter[0], strings.size(), switch_texts.size(), stow_texts.size(), whisk_texts.size()])
	for e: Dictionary in switch_texts:
		print("G529 SWITCH_TEXT '%s' [%s]" % [e.text, e.file])
	for e: Dictionary in stow_texts:
		print("G529 STOW_TEXT '%s' [%s]" % [e.text, e.file])
	for e: Dictionary in whisk_texts:
		print("G529 TOOL_TEXT '%s' [%s]" % [e.text, e.file])
	return {"strings": strings.size(), "switch": switch_texts.size(), "stow": stow_texts.size(), "tool": whisk_texts.size()}


func _scenario() -> void:
	await _skip_cinematic()
	for i in 2400:
		if not is_instance_valid(game.hud) or game.hud.get_node_or_null("FirstViewWarmupVeil") == null:
			break
		await _frames(1)
	await _seconds(0.6)
	_ensure_playing()
	await _frames(8)
	var hud = game.hud

	# ======================= D15: the switch key ==============================
	var switch_key := _action_key("tool")
	var puff_key := _action_key("puff")
	print("G529 KEYS switch_action=tool key=%s other_action=puff key=%s" % [switch_key, puff_key])
	_check(switch_key == "Q", "D15: the `tool` action (the one that calls _switch_tool) is Q (got '%s')" % switch_key)
	_check(puff_key == "F" and puff_key != switch_key, "D15: F is the `puff` action (the wind puff), not the tool switch (got '%s')" % puff_key)
	var scan := _scan_switch_text(switch_key)
	_check(int(scan.switch) >= 2, "D15: the scan found the switch texts (caption + loading tip), got %d" % int(scan.switch))
	_check(int(scan.stow) >= 4, "D15: the scan found the known stow prompts, got %d" % int(scan.stow))
	_check(int(scan.tool) >= 3, "D15: the scan found the Q tool prompts, got %d" % int(scan.tool))
	_check(game.island.id == "falls" and game.progress.story.has("opening-lantern-ask") and not game.progress.story.has("star-lantern-lit"),
		"the fixture loads into Tallybrook Falls with the opening arc open (the 525 state)")

	# Live caption at the Star Seed spot with the Leafwhisk out.
	_check(await _travel_to("meadow"), "the probe travels into Sunbeam Meadow")
	game.progress.story.erase("star-planted")
	game._refresh_status()
	await _frames(10)
	var seed_ok: bool = is_instance_valid(game.star_reward) and game.star_reward.visible
	_check(seed_ok, "the Star Seed plant spot is live in the Meadow")
	if seed_ok:
		var seed_pos: Vector3 = game.star_reward.global_position
		if explorer.using_whisk:
			await _tap(KEY_Q)
			await _frames(4)
		await _stand_first(Vector3(seed_pos.x, 0, seed_pos.z + 2.5), seed_pos + Vector3(0, 0.3, 0))
		await _tap(KEY_Q)
		await _seconds(0.3)
		_check(explorer.using_whisk, "D15: Q brings out the Leafwhisk")
		var plant_prompt: String = await _prompt_now()
		print("G529 PLANT_PROMPT text='%s'" % plant_prompt)
		_check(plant_prompt.begins_with(switch_key + "  Stow the Leafwhisk") and plant_prompt.contains("plant the Star Seed"),
			"D15: with the whisk out the plant prompt opens with '%s  Stow the Leafwhisk' ('%s')" % [switch_key, plant_prompt])
		await _wait_quiet(20.0)
		var mark := Time.get_ticks_msec()
		_aim_at(seed_pos + Vector3(0, 0.3, 0))
		await _frames(8)
		await _zap(0.3)
		await _seconds(0.6)
		var caption := ""
		for e: Dictionary in _events_since(mark, "meadow"):
			if str(e.reason).contains("Starbolt") or str(e.reason).contains("switch"):
				caption = str(e.reason)
		print("G529 PLANT_CAPTION text='%s'" % caption)
		_check(caption.contains("Press %s to switch" % switch_key), "D15: the whisk swing caption says 'Press %s to switch' ('%s')" % [switch_key, caption])
		_check(not caption.contains("Press F") and not caption.contains("F to switch"), "D15: the whisk swing caption no longer names F ('%s')" % caption)
		_check(not game.progress.story.has("star-planted"), "D15: a whisk swing still does not plant the Seed")

	# ======================= D20: the Cove chest prompt =======================
	game.progress.quests.erase("cove-treasure-chest")
	for id in ["cove-shell-one", "cove-shell-two"]:
		if not game.progress.quest_items.has(id):
			game.progress.quest_items[id] = true
	game.progress.quest_items.erase("cove-shell-three")
	game.progress.gates.erase("cove-beacon-lit")
	_check(await _travel_to("cove"), "the probe travels into Pebblecount Cove")
	var cove: IslandQuest = game.island.quest
	_check(cove != null and cove.kind == "treasure" and not cove.complete, "D20: the Cove treasure quest is live and unfinished")
	if cove != null:
		var chest: Vector3 = cove.target_node.global_position
		# The child picks the third shell up with the Leafwhisk, then walks to the chest.
		if explorer.using_whisk:
			await _tap(KEY_Q)
			await _frames(4)
		await _tap(KEY_Q)
		await _seconds(0.3)
		_check(explorer.using_whisk, "D20: Q brings out the Leafwhisk")
		cove._take_item("cove-shell-three", false)
		await _frames(6)
		_check(cove.carrying == "cove-shell-three", "D20: the probe carries the third shell")
		var placed_before := cove.placed.size()
		await _stand_first(Vector3(chest.x, 0, chest.z + 2.6), chest + Vector3(0, 1.1, 0))
		var whisk_prompt: String = await _prompt_now()
		print("G529 CHEST_WHISK text='%s'" % whisk_prompt)
		_check(whisk_prompt.begins_with(switch_key + "  Stow the Leafwhisk"), "D20: with the whisk out the chest prompt opens with '%s  Stow the Leafwhisk' ('%s')" % [switch_key, whisk_prompt])
		_check(whisk_prompt.contains("then Click: place the shell"), "D20: the chest prompt says to place the shell after the stow ('%s')" % whisk_prompt)
		_check(not whisk_prompt.contains("✦"), "D20: the old bare '✦  Place the shell' wording is gone ('%s')" % whisk_prompt)
		# With Q stowed the chest prompt names the click and the chest.
		await _tap(KEY_Q)
		await _frames(6)
		_check(not explorer.using_whisk, "D20: Q stows the Leafwhisk")
		await _stand_first(Vector3(chest.x, 0, chest.z + 2.6), chest + Vector3(0, 1.1, 0))
		var plain_prompt: String = await _prompt_now()
		print("G529 CHEST_PLAIN text='%s'" % plain_prompt)
		_check(plain_prompt.begins_with("Click") and plain_prompt.contains("place the shell") and plain_prompt.contains("Tidewreck Chest"),
			"D20: with the Starbolt out the chest prompt names the click and the chest ('%s')" % plain_prompt)
		# Observation, not an assertion: the chest's ZapTarget carries the `whisk`
		# meta (island_quest.gd, since alpha.7), so a whisk click on it may place
		# the shell too. Print what the run sees; the placing check below holds
		# whichever way it goes.
		await _tap(KEY_Q)
		await _frames(6)
		await _stand_first(Vector3(chest.x, 0, chest.z + 2.6), chest + Vector3(0, 1.1, 0))
		_aim_at(chest + Vector3(0, 1.1, 0))
		await _frames(8)
		await _zap(0.3)
		await _frames(6)
		var whisk_placed: bool = cove.placed.size() == placed_before + 1
		print("G529 CHEST_WHISK_CLICK placed_with_whisk=%s placed=%d carrying='%s'" % [str(whisk_placed), cove.placed.size(), cove.carrying])
		if not whisk_placed:
			await _tap(KEY_Q)
			await _frames(6)
			await _stand_first(Vector3(chest.x, 0, chest.z + 2.6), chest + Vector3(0, 1.1, 0))
			_aim_at(chest + Vector3(0, 1.1, 0))
			await _frames(8)
			await _zap(0.4)
			await _frames(6)
		print("G529 CHEST_PLACED placed=%d carrying='%s'" % [cove.placed.size(), cove.carrying])
		_check(cove.placed.size() == placed_before + 1 and cove.carrying.is_empty(), "D20: Click on the chest places the shell (via the stow the prompt names, or the whisk click if the chest takes it)")

	# ======================= D16: Glade opening choice ========================
	game.progress.story.erase("star-lantern-lit")
	if not game.progress.story.has("opening-lantern-ask"):
		game.progress.story["opening-lantern-ask"] = true
	for gate in ["words-ending-hat", "words-ending-shade"]:
		game.progress.gates.erase(gate)
	if not game.progress.quests.has("words-story-pages"):
		game.progress.quests["words-story-pages"] = true
	for page in ["words-page-sun", "words-page-dog", "words-page-hat"]:
		if not game.progress.quest_items.has(page):
			game.progress.quest_items[page] = true
	_check(await _travel_to("words"), "the probe travels into Storysong Glade")
	var glade: IslandRuntime = game.island
	var ending = glade.regional_ending
	print("G529 GLADE arc=%s complete=%s ending=%s pending=%s" % [str(game._opening_arc()), str(is_instance_valid(glade.quest) and glade.quest.complete), str(is_instance_valid(ending)), str(is_instance_valid(ending) and ending.pending())])
	_check(game._opening_arc(), "D16: the Glade is in the opening arc (opening-lantern-ask, no star-lantern-lit)")
	_check(is_instance_valid(glade.quest) and glade.quest.complete and is_instance_valid(ending) and ending.pending(),
		"D16: the Glade story is finished and the hat/shade choice is waiting")
	if is_instance_valid(ending) and ending.choices.size() == 2:
		for entry: Dictionary in ending.choices:
			var spec: Dictionary = entry.spec
			var post: Node3D = entry.post
			var want := "✦  " + str(spec.label)
			await _stand_first(Vector3(post.global_position.x, 0, post.global_position.z + 1.5), post.global_position + Vector3(0, 1.4, 0))
			var text: String = await _prompt_now()
			print("G529 GLADE_PROMPT label='%s' prompt='%s'" % [str(spec.label), text])
			_check(text == want, "D16: at the '%s' post the prompt reads '%s' (got '%s')" % [str(spec.label), want, text])
			_check(hud.prompt_text.begins_with("✦  "), "D16: the choice prompt uses the game's ✦ prompt style ('%s')" % text)
			var label: Label3D = null
			for child in post.get_children():
				if child is Label3D:
					label = child
			_check(label != null and label.text == str(spec.label) and label.is_visible_in_tree(),
				"D16: the floating label '%s' is still on the post" % str(spec.label))
		await _stand_first(Vector3(0, 0, 8.0), Vector3(0, 1.4, 20.3))
		var away: String = await _prompt_now()
		_check(away.is_empty(), "D16: away from both posts the choice prompt is empty ('%s')" % away)

	# ======================= D16: Star Tree key ===============================
	for star in game.catalog.star_order:
		if not game.progress.stars.has(star):
			game.progress.stars[star] = true
	game.progress.ended = false
	game.progress.story.erase("star-lantern-lit")
	_check(await _travel_to("meadow"), "the probe travels back into Sunbeam Meadow for the Star Tree")
	# In a real save that reaches the Star Tree the Seed is already planted, so
	# the plant prompt (which outranks the ending prompts) is off.
	game.progress.story["star-planted"] = true
	game._refresh_status()
	await _frames(6)
	game.star_finale.refresh()
	_check(game.star_finale.stage == 1, "D16: the key waits at the Star Tree with all five stars (stage %d)" % game.star_finale.stage)
	_check(game._opening_arc(), "D16: the Meadow is still in the opening arc at the Star Tree")
	game.star_finale.honey = game.island.honey
	game.star_finale.player = explorer
	game.star_finale.approach(Vector3(0, 0, 8.0), false)
	await _frames(10)
	game.star_finale._offer_key()
	await _frames(20)
	_check(game.star_finale.stage == 3, "D16: the key is on the lock and waiting for the child (stage %d)" % game.star_finale.stage)
	var key_at: Vector3 = game.star_finale.key.global_position
	await _stand_first(Vector3(key_at.x, 0, key_at.z + 3.0), key_at)
	var key_prompt: String = await _prompt_now()
	print("G529 KEY_PROMPT text='%s' gap=%.2f" % [key_prompt, explorer.position.distance_to(key_at)])
	_check(key_prompt == "✦  Turn the key of starlight", "D16: at the key the prompt reads '✦  Turn the key of starlight' (got '%s')" % key_prompt)
	_check(hud.prompt_text.begins_with("✦  "), "D16: the key prompt uses the game's ✦ prompt style ('%s')" % key_prompt)
	print("G529 DONE checks=%d failures=%d" % [checks, errors])
	_complete()
