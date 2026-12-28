# Piece 643: the story's ending, walked on the real Meadow and Star Tree.
#
# Boots the real game (Play clicked), lights the real Meadow zone lantern, sets
# the five other per-zone lantern flags from the same `lantern-<zone>` keys,
# travels to the Hollow and pays its real zone lantern: the last lantern. The
# ending must then, once:
#   - start from the existing lantern flags (count 7 -> 1 start), write the
#     finish mark `story-ending` to the save file on disk;
#   - send the child to the real Meadow and stand her on the Star Tree lawn;
#   - light the tree's star (visible, 5.2 light), stop the Eater's hum (player
#     stopped, -80 dB) and pull the night back further than a normal 7-lantern
#     relight (fog lower, ambient higher than the relight arithmetic);
#   - speak Moss's closing line and the Paper Boat's two lines as captions
#     through hud.say while the child can still move;
#   - show the closing card, then bring the title back;
#   - never play a second time on the same save's next Play;
#   - a fresh boot on the finished save opens on the title, keeps the star lit
#     and the hum stopped, and does not replay the ending.
# It also loads a literal old-shape save (no `story-ending` key) and proves it
# loads as unfinished with its lanterns intact.
#
#   qa.ps1 -Out build/qa/643/probe -Scenario tools/qa/qa_643_ending.gd
extends "res://tools/qa/qa_base.gd"

const MOSS_LINE := "I came. You kept a light on for me."
const BOAT_ONE := "I am free! The dark has let me go."
const BOAT_TWO := "I will sail home across the stars. Thank you!"
const HOLLOW_LINE := "The Hollow is lit. Listen. The wind has a hum in it."
const TREE_X := -8.0
const TREE_Z := -5.0


func _scenario() -> void:
	await _wait_control()
	var hud = game.hud
	var save = game.progress
	var catalog = game.catalog
	print("END643 probe window=%s renderer=%s data_root=%s" % [str(DisplayServer.window_get_size()), str(RenderingServer.get_current_rendering_method()), base])

	# --- the three new lines: clips load, short, no key names in any device mode ---
	var pad_before: bool = hud.pad_active
	var touch_before: bool = explorer.touch_mode
	for row in [["moss-ending", MOSS_LINE], ["boat-ending-one", BOAT_ONE], ["boat-ending-two", BOAT_TWO]]:
		var id: String = row[0]
		var text: String = row[1]
		var words: int = text.split(" ", false).size()
		_check(catalog.clip(id) != null, "%s loads its voice clip from the pack" % id)
		_check(words <= 12, "%s is 12 words or fewer (%d)" % [id, words])
		hud.pad_active = true
		var pad_text: String = hud._device_words(text)
		hud.pad_active = false
		explorer.touch_mode = true
		var touch_text: String = hud._device_words(text)
		explorer.touch_mode = touch_before
		_check(not text.to_lower().contains("press e") and not text.to_lower().contains("press q"), "%s names no keyboard key: %s" % [id, text])
		_check(pad_text == text and touch_text == text, "%s reads the same on pad and touch (%s / %s)" % [id, pad_text, touch_text])
	hud.pad_active = pad_before

	# --- an old-shape save, written before this piece, still loads ---
	var old_base := base + "-old643"
	var old := {
		"version": 1, "revision": 7, "profile": "normal", "zone": "meadow", "ended": false,
		"solved": ["meadow-shape", "meadow-color"], "stars": [], "discoveries": ["meadow-sunstone"],
		"pages": {}, "story_pages": [], "collected": [], "orbs": [],
		"story": ["lantern-meadow", "story-open-told", "opening-lantern-ask"],
		"lantern_ways": ["grove"], "return_lights": [], "hours": {},
		"quests": [], "quest_items": [],
		"bundles": {"petal": 0, "dust": 0, "mote": 0}, "gifts": {"petal": 0, "dust": 0, "mote": 0},
		"gates": [], "arbor": 0, "wishes": 0, "legacy_bonus": 0,
		"upgrades": [], "shards": [], "placed": [], "grotto": false,
		"learning": {}, "difficulty": "auto",
	}
	var old_file := FileAccess.open(old_base + "-0.json", FileAccess.WRITE)
	old_file.store_string(JSON.stringify(old))
	old_file.close()
	var old_save = load("res://world/adventure/adventure_save.gd").new(catalog, old_base)
	_check(old_save != null and old_save.story_lantern_count() == 1, "old save loads its one lit lantern from the old shape (%d)" % old_save.story_lantern_count())
	_check(old_save.zone_lantern_lit("meadow") and old_save.island_unlocked("grove"), "old save keeps its lit lantern and its opened way")
	_check(not old_save.story_ending_done(), "old save loads as not finished, so the ending is still owed to it")
	for suffix in ["-0.json", "-1.json"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(old_base + suffix))

	# Let the opening's words finish so the ending's captions are unambiguous.
	await _wait_quiet(24.0)

	# --- the real Meadow lantern is first; the five middle flags come from the
	# same per-zone keys; the real Hollow lantern is last ---
	var meadow_lantern = game.island.zone_lantern
	_check(is_instance_valid(meadow_lantern) and not meadow_lantern.is_lantern_lit(), "the real Meadow zone lantern starts dark")
	meadow_lantern._pay()
	await _frames(4)
	_check(save.story_lantern_count() == 1, "lighting the Meadow lantern counts one (%d)" % save.story_lantern_count())
	_check(not game.story_ending_active, "one lantern does not start the ending")
	game._cancel_narration("probe")
	for zone_id in ["grove", "falls", "peaks", "words", "cove"]:
		save.story["lantern-" + zone_id] = true
	# Also arm the five-Starberry key scene (stars without `ended`), so the
	# ending's guard is tested: a save owed Honey's confession at the tree must
	# not start it on top of the ending's lines.
	for zone_id in catalog.star_order:
		save.stars[zone_id] = true
	save.write()
	_check(save.story_lantern_count() == 6, "six lit lantern flags count six (%d)" % save.story_lantern_count())
	_check(FinaleRules.armed(save.stars, catalog.star_order, save.ended), "the five-Starberry key scene is armed on this save")
	game._travel("hollow")
	await _frames(6)
	_check(game.island.id == "hollow", "the child arrives in the Hollow (zone=%s)" % game.island.id)
	await _wait_quiet(18.0)
	await _seconds(0.5)
	var hum_before: float = game.sound.eater.volume_db
	_check(game.sound.eater.playing and hum_before > -40.0, "the Eater's hum runs over the dark Hollow lantern (%.1f dB)" % hum_before)
	var hollow_lantern = game.island.zone_lantern
	_check(is_instance_valid(hollow_lantern) and not hollow_lantern.is_lantern_lit(), "the real Hollow zone lantern is dark")

	# What the Meadow's hour would read with seven lanterns and no ending.
	var hour_key: String = save.hour_for("meadow")
	var hour_spec: Dictionary = catalog.hours[hour_key]
	var base_fog: float = minf(float(hour_spec.get("fog_density", 0.0)), 0.0010)
	var base_ambient: float = float(hour_spec.get("ambient_energy", RenderStyle.AMBIENT_ENERGY))
	var normal_fog: float = RenderStyle.fog_density_for(base_fog * maxf(0.55, 1.0 - 0.06 * 7.0))
	var normal_ambient: float = base_ambient * (1.0 + 0.04 * 7.0)
	var ending_fog: float = RenderStyle.fog_density_for(base_fog * maxf(0.42, (1.0 - 0.06 * 7.0) - 0.12))
	var ending_ambient: float = base_ambient * (1.0 + 0.04 * 7.0 + 0.10)
	print("END643 expect hour=%s normal7 fog=%.6f ambient=%.3f ending fog=%.6f ambient=%.3f" % [hour_key, normal_fog, normal_ambient, ending_fog, ending_ambient])

	# --- pay the last lantern ---
	var t_pay := Time.get_ticks_msec()
	hollow_lantern._pay()
	_check(game.story_ending_plays == 1 and game.island.id == "hollow", "the ending starts from the relit beat without leaving the lantern's own tick (plays=%d zone=%s)" % [game.story_ending_plays, game.island.id])
	await _frames(2)
	var start_until := Time.get_ticks_msec() + 8000
	while not game.story_ending_active and Time.get_ticks_msec() < start_until:
		await physics_frame
	var start_ms := Time.get_ticks_msec()
	_check(game.story_ending_active and game.story_ending_plays == 1, "lighting the last lantern starts the ending once (plays=%d)" % game.story_ending_plays)
	_check(save.story_ending_done() and bool(save.story.get("story-ending", false)), "the live save records the ending finished")
	var latest_rev := -1
	var latest_story: Array = []
	for slot in 2:
		var raw := FileAccess.get_file_as_string("%s-%d.json" % [base, slot])
		var parser := JSON.new()
		if parser.parse(raw) == OK and parser.data is Dictionary and int(parser.data.get("revision", -1)) > latest_rev:
			latest_rev = int(parser.data.revision)
			latest_story = parser.data.get("story", [])
	_check("story-ending" in latest_story, "the newest save file on disk lists story-ending (rev %d)" % latest_rev)

	# --- watch the ending ---
	var captions_end: Array[String] = []
	var caption_active: Dictionary = {}
	var active_during_lines := true
	var modal_during_lines := false
	var tree_ms := 0
	var tree_dist := -1.0
	var tree_floor := false
	var tree_zone := ""
	var star_ms := 0
	var fog_after := 0.0
	var amb_after := 0.0
	var tree_light_after := 0.0
	var star_visible := false
	var finale_stage_at_star := -1
	var hum_playing_after := true
	var hum_db_after := 0.0
	var moss_ms := 0
	var boat1_ms := 0
	var boat2_ms := 0
	var card_ms := 0
	var title_ms := 0
	var card_text := ""
	var moved_while_speaking := 0.0
	var caption_while_moving := ""
	var tree_floor_count := 0
	var deadline := t_pay + 80000
	var saw_card := false
	while Time.get_ticks_msec() < deadline:
		var now := Time.get_ticks_msec()
		if is_instance_valid(game.hud) and is_instance_valid(game.explorer):
			var cap: String = game.hud.caption.text
			if cap != "" and not captions_end.has(cap):
				captions_end.append(cap)
			if cap == HOLLOW_LINE or cap == MOSS_LINE or cap == BOAT_ONE or cap == BOAT_TWO:
				if game.explorer.active:
					caption_active[cap] = true
			if not saw_card and game.hud.ending_card_open():
				saw_card = true
				card_ms = now
				card_text = _card_labels(game.hud)
				print("END643 card text=%s" % card_text.replace("\n", " | "))
			if not saw_card:
				if game.hud.modal_open():
					modal_during_lines = true
				if not game.explorer.active:
					active_during_lines = false
				if game.explorer.active and (cap == MOSS_LINE or cap == BOAT_ONE or cap == BOAT_TWO) and not caption_active.has(cap + "-moved"):
					caption_active[cap + "-moved"] = true
					# No text box stops her: hold forward while the line is on screen.
					var before_pos: Vector3 = game.explorer.global_position
					await _hold(KEY_W, 0.45)
					await _frames(2)
					moved_while_speaking = maxf(moved_while_speaking, game.explorer.global_position.distance_to(before_pos))
					caption_while_moving = game.hud.caption.text
			if tree_ms == 0 and game.island.id == "meadow" and game.story_ending_active:
				tree_ms = now
				tree_zone = game.island.id
				tree_dist = Vector2(game.explorer.position.x - TREE_X, game.explorer.position.z - TREE_Z).length()
			if tree_ms > 0 and star_ms == 0 and not game.explorer.is_on_floor():
				tree_floor_count += 1
			if tree_ms > 0 and star_ms == 0 and game.explorer.is_on_floor():
				tree_floor = true
			if star_ms == 0 and game.story_star_lit and is_instance_valid(game.island) and game.island.id == "meadow":
				star_ms = now
				var env: Environment = game.get_node("Air").environment
				fog_after = env.fog_density
				amb_after = env.ambient_light_energy
				tree_light_after = game.tree_light.light_energy
				star_visible = is_instance_valid(game.tree_top_star) and game.tree_top_star.visible
				hum_playing_after = game.sound.eater.playing
				hum_db_after = game.sound.eater.volume_db
				finale_stage_at_star = game.star_finale.stage if is_instance_valid(game.star_finale) else -1
			if cap == MOSS_LINE and moss_ms == 0:
				moss_ms = now
			if cap == BOAT_ONE and boat1_ms == 0:
				boat1_ms = now
			if cap == BOAT_TWO and boat2_ms == 0:
				boat2_ms = now
			if saw_card and game.hud.start_card.visible and not game.story_ending_active and not game.entered:
				title_ms = now
				break
		await physics_frame

	# --- what the shots showed ---
	_check(tree_ms > 0 and tree_zone == "meadow", "the ending sends the child back to the Meadow (zone=%s)" % tree_zone)
	_check(tree_dist >= 4.0 and tree_dist <= 8.0, "she stands on the Star Tree lawn (%.2f m from the tree axis, stand %.1f)" % [tree_dist, 7.0])
	_check(tree_floor and tree_floor_count <= 12, "she lands on the real meadow ground (%s, airborne frames %d)" % [str(tree_floor), tree_floor_count])
	_check(star_visible and tree_light_after >= 5.0, "the tree's star lights (%s, tree light %.2f, restored is 4.2)" % [str(star_visible), tree_light_after])
	_check(fog_after > 0.0 and fog_after < normal_fog - 1e-7, "fog pulls back further than a normal 7-lantern relight (%.6f vs %.6f, ending %.6f)" % [fog_after, normal_fog, ending_fog])
	_check(amb_after > normal_ambient + 1e-6, "ambient lifts further than a normal 7-lantern relight (%.3f vs %.3f, ending %.3f)" % [amb_after, normal_ambient, ending_ambient])
	_check(absf(fog_after - ending_fog) < 2e-6 and absf(amb_after - ending_ambient) < 2e-3, "the measured night is the ending pull-back (fog %.6f, ambient %.3f)" % [fog_after, amb_after])
	_check(not hum_playing_after and hum_db_after <= -80.0, "the Eater's hum stops (playing=%s, %.1f dB; was %.1f dB over the dark Hollow)" % [str(hum_playing_after), hum_db_after, hum_before])
	_check(finale_stage_at_star <= 1, "the armed key scene stays quiet while the ending owns the tree (stage %d: armed, not talking)" % finale_stage_at_star)

	var i_moss: int = captions_end.find(MOSS_LINE)
	var i_one: int = captions_end.find(BOAT_ONE)
	var i_two: int = captions_end.find(BOAT_TWO)
	_check(i_moss >= 0 and i_one > i_moss and i_two > i_one, "Moss's closing line and the Paper Boat's two lines play in order (%s)" % str(captions_end))
	var i_hollow: int = captions_end.find(HOLLOW_LINE)
	_check(i_hollow >= 0 and i_hollow < i_moss, "the Hollow lantern's own line comes first (%s)" % str(captions_end))
	_check(active_during_lines and not modal_during_lines, "no text box stops her moving: her controls stay live and no modal opens before the closing card (live=%s modal=%s)" % [str(active_during_lines), str(modal_during_lines)])
	_check(caption_active.has(MOSS_LINE) and caption_active.has(BOAT_ONE) and caption_active.has(BOAT_TWO), "each new line is captioned while she has control")
	_check(moved_while_speaking >= 0.2, "she walks while a line is on screen (%.2f m in 0.45 s, caption '%s')" % [moved_while_speaking, caption_while_moving])
	var bad_key := false
	for cap_text in captions_end:
		if cap_text.to_lower().contains("press e") or cap_text.to_lower().contains("press q"):
			bad_key = true
	_check(not bad_key, "no ending caption says Press E or Press Q")
	for cap_text in [MOSS_LINE, BOAT_ONE, BOAT_TWO]:
		_check(captions_end.has(cap_text), "caption shown: %s" % cap_text)

	_check(saw_card, "the closing card shows")
	_check("Starlight Hollow" in card_text and "Every lantern is lit" in card_text and "Back to the title" in card_text, "the closing card reads its words (%s)" % card_text.replace("\n", " | "))
	_check(not card_text.to_lower().contains("press e") and not card_text.to_lower().contains("press q"), "the closing card names no keyboard key")
	_check(title_ms > 0, "the title comes back after the card")
	_check(game.hud.start_card.visible and game.hud.heading.text == "Starlight Hollow" and game.hud.enter_button.text == "Play", "the title is the real title (heading=%s, button=%s)" % [game.hud.heading.text, game.hud.enter_button.text])
	_check(not game.explorer.active and not game.entered and not game.story_ending_active, "the title holds the child inactive and the ending is over")

	# --- the shots, each under 8 s, the whole under 60 s ---
	var shots := {
		"last_line_to_start": float(start_ms - t_pay) / 1000.0,
		"start_to_tree": float(tree_ms - start_ms) / 1000.0,
		"tree_to_star": float(star_ms - tree_ms) / 1000.0,
		"star_to_moss": float(moss_ms - star_ms) / 1000.0,
		"moss_to_boat1": float(boat1_ms - moss_ms) / 1000.0,
		"boat1_to_boat2": float(boat2_ms - boat1_ms) / 1000.0,
		"boat2_to_card": float(card_ms - boat2_ms) / 1000.0,
		"card_to_title": float(title_ms - card_ms) / 1000.0,
	}
	var total_s := float(title_ms - t_pay) / 1000.0
	print("END643 times total=%.2f s shots=%s" % [total_s, str(shots)])
	var over_shot: Array[String] = []
	for name in shots:
		if float(shots[name]) > 8.0:
			over_shot.append("%s %.2f" % [name, float(shots[name])])
	_check(over_shot.is_empty(), "every shot is under 8 s (%s)" % str(over_shot))
	_check(total_s <= 60.0, "the whole ending is under 60 s (%.2f s)" % total_s)

	# --- Play again on the same save: never a second ending, and she can move ---
	_check(game.story_ending_plays == 1, "the ending started exactly once (plays=%d)" % game.story_ending_plays)
	await _press_play()
	await _frames(8)
	_check(not game.hud.start_card.visible and game.explorer.active, "Play on the finished save returns to play")
	await _seconds(3.5)
	_check(game.story_ending_plays == 1 and not game.story_ending_active and not game.hud.ending_card_open(), "the ending does not play again on the same save (plays=%d)" % game.story_ending_plays)
	_check(is_instance_valid(game.star_finale) and game.star_finale.stage >= 2, "after the ending the armed key scene is free to start (stage %d)" % (game.star_finale.stage if is_instance_valid(game.star_finale) else -1))
	game._on_relit_beat("hollow", Vector3.ZERO, [], false)
	await _frames(6)
	_check(game.story_ending_plays == 1 and not game.story_ending_active, "a second relit beat cannot start the ending again (plays=%d)" % game.story_ending_plays)
	var play_pos: Vector3 = game.explorer.global_position
	await _hold(KEY_W, 0.4)
	await _frames(2)
	_check(game.explorer.global_position.distance_to(play_pos) >= 0.15, "she can walk again after the title (%.2f m)" % game.explorer.global_position.distance_to(play_pos))

	# --- a reload on the finished save: title first, no replay, star and silence kept ---
	game.explorer.set_active(false)
	if is_instance_valid(game.voice):
		game.voice.stop()
	game.queue_free()
	await _frames(6)
	game = GAME.instantiate()
	game.save_base = base
	root.add_child(game)
	explorer = game.explorer
	await _frames(10)
	_check(game.hud.start_card.visible and game.hud.heading.text == "Starlight Hollow" and game.hud.enter_button.text == "Play", "a fresh boot on the finished save opens on the title")
	_check(game.progress.story_ending_done() and game.progress.story_lantern_count() == 7, "the reloaded save loads finished with seven lanterns (%d)" % game.progress.story_lantern_count())
	var reload_env: Environment = game.get_node("Air").environment
	_check(game.tree_top_star.visible and game.tree_light.light_energy >= 5.0, "the reloaded save keeps the tree's star lit (%.2f)" % game.tree_light.light_energy)
	_check(not game.sound.eater.playing, "the reloaded save boots with the Eater's hum stopped")
	_check(reload_env.fog_density <= ending_fog + 2e-6 and reload_env.ambient_light_energy >= ending_ambient - 2e-3, "the reloaded meadow keeps the ending night (fog %.6f, ambient %.3f)" % [reload_env.fog_density, reload_env.ambient_light_energy])
	await _press_play()
	await _wait_control()
	await _seconds(3.5)
	_check(game.story_ending_plays == 0 and not game.story_ending_active and not game.hud.ending_card_open(), "a reload does not replay the ending (plays=%d active=%s card=%s)" % [game.story_ending_plays, str(game.story_ending_active), str(game.hud.ending_card_open())])
	var reloaded = load("res://world/adventure/adventure_save.gd").new(game.catalog, game.save_base)
	_check(reloaded.story_ending_done() and reloaded.story_lantern_count() == 7, "the save file on disk still records the ending (%d lanterns)" % reloaded.story_lantern_count())
	_complete()


func _card_labels(hud) -> String:
	if not is_instance_valid(hud.ending_card):
		return ""
	var parts: Array[String] = []
	for child in hud.ending_card.find_children("*", "Label", true, false):
		parts.append((child as Label).text)
	for child in hud.ending_card.find_children("*", "Button", true, false):
		parts.append((child as Button).text)
	return "\n".join(parts)


func _wait_quiet(max_seconds: float) -> void:
	var until := Time.get_ticks_msec() + int(max_seconds * 1000.0)
	while Time.get_ticks_msec() < until:
		if is_instance_valid(game) and not game.voice.playing and game.line_queue.is_empty() and game.queued_recording.is_empty():
			break
		await physics_frame
