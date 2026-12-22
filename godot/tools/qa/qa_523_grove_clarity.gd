# Piece 523 guard: the Letterleaf Grove letter rescues must read from the screen
# alone (D3 task card + D4 cue, prompt and working rescue), with the 514/522
# Grove save (opening arc still active).
#   qa.ps1 -Out build/qa/523/clarity -Scenario tools/qa/qa_523_grove_clarity.gd
# The save written here is the 514/515 Grove save: zone grove, three Meadow
# sunbeams lit, opening-lantern-ask set, no letter rescued, Sun Arch empty.
extends "res://tools/qa/qa_base.gd"

const GROVE_SAVE := "{\"arbor\":0,\"bundles\":{\"dust\":0,\"mote\":0,\"petal\":0},\"collected\":[\"meadow:9\",\"meadow:1\",\"meadow:4\",\"meadow:10\",\"meadow:16\",\"grove:25\",\"grove:3\",\"grove:9\",\"grove:8\",\"grove:5\"],\"difficulty\":\"auto\",\"discoveries\":[\"meadow-sunbeam-mossy\",\"meadow-teacup\",\"meadow-first-spark\",\"meadow-sunbeam-trail\",\"meadow-sunbeam-root\"],\"ended\":false,\"gates\":[],\"gifts\":{\"dust\":0,\"mote\":0,\"petal\":0},\"grotto\":false,\"hours\":{},\"lantern_ways\":[\"peaks\",\"cove\",\"grove\"],\"learning\":{\"letters\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"memory\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"numbers\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"patterns\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"time\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"words\":{\"attempts\":0,\"firstTry\":0,\"misses\":0}},\"legacy_bonus\":0,\"orbs\":[\"meadow:28\",\"meadow:9\",\"meadow:1\",\"meadow:13\",\"meadow:8\",\"meadow:4\",\"meadow:11\",\"meadow:5\",\"meadow:14\",\"meadow:16\",\"grove:34\",\"grove:21\",\"grove:35\",\"grove:38\",\"grove:15\"],\"pages\":{},\"placed\":[],\"profile\":\"normal\",\"quest_items\":[],\"quests\":[],\"return_lights\":[],\"revision\":40,\"shards\":[],\"solved\":[],\"stars\":[],\"story\":[\"opening-lantern-ask\",\"story-open-told\",\"mossy-home\",\"story-grove-arrive\"],\"story_pages\":[],\"upgrades\":[],\"version\":1,\"wishes\":0,\"zone\":\"grove\"}"

var lines: Array = []
var reticle_radius := 26.0


func _initialize() -> void:
	super._initialize()
	var dst := base + "-0.json"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(base).get_base_dir())
	var f := FileAccess.open(ProjectSettings.globalize_path(dst), FileAccess.WRITE)
	f.store_string(GROVE_SAVE)
	f.close()


func _layout_checks(tag: String, view: Vector2, touch: bool) -> void:
	var hud = game.hud
	var lay: Dictionary = hud.guide_layout(view, Vector2(0.4, 0.9), true, touch)
	var card: Rect2 = lay.card
	var vr := Rect2(Vector2.ZERO, view)
	var centre := view * 0.5
	var nearest := Vector2(clampf(centre.x, card.position.x, card.end.x), clampf(centre.y, card.position.y, card.end.y))
	var reticle_clear := centre.distance_to(nearest) > reticle_radius
	var covered: float = card.get_area() / (view.x * view.y)
	print("G523 LAYOUT tag=%s view=%s touch=%s card=%s title_px=%d objective_px=%d step_px=%d covered=%.1f%% inside=%s reticle_clear=%s" % [
		tag, str(view.round()), str(touch), str(card), int(lay.title_size), int(lay.objective_size), int(lay.step_size),
		covered * 100.0, str(vr.encloses(card)), str(reticle_clear)])
	_check(vr.encloses(card), "%s: the Grove task card fits inside the view" % tag)
	_check(reticle_clear, "%s: the Grove task card is clear of the centre reticle" % tag)
	_check(covered <= 0.16, "%s: the Grove task card covers %.1f%% of the view (limit 16%%)" % [tag, covered * 100.0])
	_check(int(lay.objective_size) >= 18 and int(lay.step_size) >= 18, "%s: Grove card text is at least 18 px (objective %d, step %d)" % [tag, int(lay.objective_size), int(lay.step_size)])


func _card_state(tag: String) -> Dictionary:
	await RenderingServer.frame_post_draw
	var hud = game.hud
	var view := Vector2(hud.size)
	var cam: Camera3D = explorer.camera
	var target: Vector3 = hud.guide_target
	var target_ok: bool = target.is_finite()
	var screen: Vector2 = cam.unproject_position(target) if target_ok else Vector2.ZERO
	var behind: bool = cam.is_position_behind(target) if target_ok else true
	var on_screen: bool = target_ok and not behind and screen.x >= 0.0 and screen.y >= 0.0 and screen.x <= view.x and screen.y <= view.y
	print("G523 CARD tag=%s active=%s title='%s' objective='%s' step='%s' prompt='%s' target=%s on_screen=%s arrow=%s arrow_pos=%s card_rect=%s" % [
		tag, str(hud.guide_active), hud.guide_title, hud.guide_objective, hud.guide_step, hud.guide_prompt,
		str(hud.guide_target.snapped(Vector3(0.01, 0.01, 0.01))), str(on_screen), str(hud.guide_arrow_visible),
		str(hud.guide_arrow_pos.round()), str(hud.guide_card_rect)])
	return {"on_screen": on_screen, "screen": screen}


func _stand_front(node: Vector3, gap: float) -> void:
	var at := Vector3(node.x, 0.0, node.z + gap)
	explorer.global_position = Vector3(at.x, game.island._ground_at(at.x, at.z) + 0.12, at.z)
	explorer.velocity = Vector3.ZERO
	explorer.third_person = true
	explorer._apply_view()
	await _frames(4)
	_aim_shot_at(node + Vector3(0, 0.55, 0))
	await _frames(8)


func _cue_checks(tag: String, id: String) -> void:
	var story: GroveStory = game.island.grove_story
	var entry: Dictionary = story.entries[id]
	var node: Node3D = entry.node
	var tint := Color(GroveStory.RESCUES[id].tint)
	var cue: Node3D = entry.get("marker")
	var cue_ok := is_instance_valid(cue) and cue.is_visible_in_tree()
	# The sleeping egg bobs a little, so only the flat gap is pinned; the cue
	# stands on the spot's ground point.
	var delta_pos := cue.global_position - node.global_position if cue_ok else Vector3(99, 99, 99)
	var gap := Vector2(delta_pos.x, delta_pos.z).length() if cue_ok else 99.0
	var meshes: Array = cue.find_children("*", "MeshInstance3D", true, false) if cue_ok else []
	var drawn := 0
	var depth_ok := true
	for m in meshes:
		if (m as MeshInstance3D).is_visible_in_tree():
			drawn += 1
		var surface := (m as MeshInstance3D).material_override as StandardMaterial3D
		if surface != null and surface.no_depth_test:
			depth_ok = false
	var cam: Camera3D = explorer.camera
	var screen := cam.unproject_position(cue.global_position + Vector3(0, 1.6, 0)) if cue_ok else Vector2.ZERO
	var behind := cam.is_position_behind(cue.global_position + Vector3(0, 1.6, 0)) if cue_ok else true
	var view := Vector2(game.hud.size)
	var on_screen := cue_ok and not behind and screen.x >= 0.0 and screen.y >= 0.0 and screen.x <= view.x and screen.y <= view.y
	print("G523 CUE tag=%s id=%s visible=%s meshes=%d gap=%.2f depth_tested=%s on_screen=%s screen=%s tint=%s" % [
		tag, id, str(cue_ok), drawn, gap, str(depth_ok), str(on_screen), str(screen.round()), tint.to_html(false)])
	_check(cue_ok and drawn >= 3, "%s: %s has a visible cue with its ring and wisp (%d meshes)" % [tag, id, drawn])
	_check(gap <= 0.05 and absf(delta_pos.y) <= 0.35, "%s: the %s cue sits on the Letterling spot (flat %.2f m, vertical %.2f m)" % [tag, id, gap, delta_pos.y])
	_check(depth_ok, "%s: the %s cue materials depth-test (515/516 rule)" % [tag, id])
	if tag == "prompt":
		_check(on_screen, "%s: the %s cue is on screen from the prompt stand (%s)" % [tag, id, str(screen.round())])


func _prompt_checks(tag: String, id: String, must_have: Array) -> void:
	var text: String = game.hud.prompt_text
	var ok := not text.is_empty()
	for token: String in must_have:
		ok = ok and text.contains(token)
	print("G523 PROMPT tag=%s id=%s text='%s' ok=%s" % [tag, id, text, str(ok)])
	_check(ok, "%s: the HUD prompt at %s names the letter and the action ('%s')" % [tag, id, text])


func _zap_hold(seconds: float) -> void:
	_key(KEY_E, true)
	await _seconds(seconds)
	_key(KEY_E, false)
	await _frames(10)


func _scenario() -> void:
	await _skip_cinematic()
	for i in 2400:
		if not is_instance_valid(game.hud) or game.hud.get_node_or_null("FirstViewWarmupVeil") == null:
			break
		await _frames(1)
	await _seconds(0.6)
	_ensure_playing()
	await _frames(8)
	game.island.narrated.connect(func(line: Array) -> void: lines.append(str(line)))
	var quest: IslandQuest = game.island.quest
	var story: GroveStory = game.island.grove_story
	var hud = game.hud
	_check(game.island.id == "grove", "the 514/522 Grove save loads into Letterleaf Grove")
	_check(game._opening_arc(), "the fixture keeps the opening arc active (the 522 state)")
	_check(quest != null and story != null and quest.item_nodes.size() == 3, "the Grove quest has its three Letterlings")

	# --- D3: Grove task card, plain goal and live Letter progress. -----------
	var card: Dictionary = await _card_state("load")
	_check(hud.guide_active, "D3: the Grove task card is drawn")
	_check(hud.guide_title == "Letterleaf Grove", "D3: card title reads 'Letterleaf Grove' (got '%s')" % hud.guide_title)
	_check(hud.guide_objective == "Find 3 letters and open the Sun Arch", "D3: the goal is in plain words ('%s')" % hud.guide_objective)
	_check(hud.guide_step == "Letters 0/3", "D3: live progress reads 'Letters 0/3' (got '%s')" % hud.guide_step)
	var s_node: Node3D = story.entries["grove-letter-s"].node
	var s_target: Vector3 = s_node.global_position + Vector3.UP * 0.85
	_check(hud.guide_target.distance_to(s_target) <= 0.1, "D4: the guide arrow targets the first sleeping Letterling (S)")
	_check(hud.guide_arrow_enabled, "D4: the guide arrow is armed in Grove")
	_layout_checks("1280x720 window (real card rect)", Vector2(hud.size), false)
	_layout_checks("handheld 960x540 touch", Vector2(960.0, 540.0), true)
	_check(hud.guide_card_rect.size.x > 200.0 and hud.guide_card_rect.size.y >= 100.0, "D3: the drawn card is readable (%.0fx%.0f px at %s)" % [hud.guide_card_rect.size.x, hud.guide_card_rect.size.y, str(Vector2(hud.size).round())])

	# --- D4: cue, prompt and Listen (R) at the S Letterling. ------------------
	await _stand_front(s_node.global_position, 6.5)
	await _cue_checks("far", "grove-letter-s")
	await _capture("523-cue-s-from-path")
	await _stand_front(s_node.global_position, 4.2)
	await _prompt_checks("s", "grove-letter-s", ["Q", "Leafwhisk", "Click", "letter S"])
	await _cue_checks("prompt", "grove-letter-s")
	await _capture("523-prompt-s")
	var keyboard_prompt: String = hud.prompt_text
	# The HUD re-reads the active device each frame, so exercise its own
	# set_prompt word mapping for the pad and for touch directly.
	hud.pad_active = true
	var pad_prompt: String = hud._device_words(keyboard_prompt)
	hud.pad_active = false
	print("G523 DEVICE pad='%s'" % pad_prompt)
	_check(pad_prompt.contains("B") and pad_prompt.contains("X") and pad_prompt.contains("letter S") and not pad_prompt.contains("Q") and not pad_prompt.contains("Click"), "D4: the pad prompt names the pad buttons and the letter ('%s')" % pad_prompt)
	explorer.touch_mode = true
	var touch_prompt: String = hud._device_words(keyboard_prompt)
	explorer.touch_mode = false
	print("G523 DEVICE touch='%s'" % touch_prompt)
	_check(touch_prompt.contains("↻") and touch_prompt.contains("✦") and touch_prompt.contains("letter S") and not touch_prompt.contains("Q") and not touch_prompt.contains("Click"), "D4: the touch prompt names the touch buttons and the letter ('%s')" % touch_prompt)
	_check(hud.prompt_text == keyboard_prompt, "D4: the keyboard prompt reads unchanged ('%s')" % hud.prompt_text)

	# R beside the sleeping S Letterling: the rescue hint, not a lesson replay.
	lines.clear()
	await _tap(KEY_R)
	await _frames(3)
	var pulse_now := float(story.entries["grove-letter-s"].get("marker_pulse", 0.0))
	await _seconds(1.0)
	var heard := " ".join(lines)
	print("G523 LISTEN lines=%s pulse=%.2f" % [heard, pulse_now])
	_check(heard.contains("letter S") and heard.contains("Leafwhisk"), "D4: R beside the S Letterling gives the rescue hint naming the letter and the Leafwhisk")
	_check(not heard.contains("physical-hint") and not heard.contains("Ball starts"), "D4: R beside the S Letterling never replays a lesson hint")
	_check(pulse_now > 0.0, "D4: R beside the S Letterling pulses its cue (%.2f)" % pulse_now)

	# The real rescue: Q then held E on the egg, with the prompt on screen.
	await _tap(KEY_Q)
	await _frames(3)
	_check(explorer.using_whisk, "D4: Q brings out the Leafwhisk")
	await _prompt_checks("s-whisk", "grove-letter-s", ["Click", "zap", "letter S"])
	await _capture("523-prompt-s-whisk")
	await _aim_shot_at(s_node.global_position + Vector3(0, 0.55, 0))
	await _frames(6)
	explorer.aim.force_raycast_update()
	var hit: Object = explorer.aim.get_collider()
	_check(hit is ZapTarget and hit.has_meta("whisk"), "D4: the aim ray at the S egg hits its whisk target (%s)" % str(hit))
	lines.clear()
	await _zap_hold(1.0)
	_check(quest.carrying == "grove-letter-s", "D4: Q + held E frees the letter S (carrying '%s')" % quest.carrying)
	_check(bool(story.entries["grove-letter-s"].done), "D4: the S Letterling is marked rescued")
	_check(not (story.entries["grove-letter-s"].marker as Node3D).visible, "D4: the S cue hides once S is rescued")
	await _frames(6)
	await _card_state("after-s-rescue")
	_check(hud.guide_step == "Letters 1/3", "D3: live progress advances to 'Letters 1/3' (got '%s')" % hud.guide_step)
	_check(hud.guide_objective == "Carry the letter S to the Sun Arch", "D3: the goal changes to carry S to the Sun Arch ('%s')" % hud.guide_objective)
	var arch_node: Node3D = quest.target_node
	_check(hud.guide_target.distance_to(arch_node.global_position + Vector3.UP * 1.15) <= 0.1, "D4: the guide arrow moves to the Sun Arch")
	await _capture("523-carry-s")

	# At the Sun Arch with the Leafwhisk still out: the prompt says to stow it.
	explorer.global_position = arch_node.global_position + Vector3(0, 0.4, 4.6)
	explorer.velocity = Vector3.ZERO
	await _frames(4)
	_aim_shot_at(arch_node.global_position + Vector3(0, 1.1, 0))
	await _frames(8)
	await _prompt_checks("arch-whisk", "target", ["Q", "Stow", "Click", "letter S"])
	await _zap_hold(0.5)
	_check(quest.carrying == "grove-letter-s" and not quest.placed.has("grove-letter-s") and explorer.using_whisk, "D4: a click with the whisk out only swings it (the prompt says to stow first)")
	await _tap(KEY_Q)
	await _frames(3)
	await _prompt_checks("arch-stowed", "target", ["Click", "place the letter S", "Sun Arch"])
	await _aim_shot_at(arch_node.global_position + Vector3(0, 1.1, 0))
	await _frames(6)
	await _zap_hold(0.5)
	_check(quest.placed.has("grove-letter-s") and quest.carrying.is_empty(), "D4: Click with the whisk stowed places S in the Sun Arch")
	await _frames(6)
	await _card_state("after-s-placed")
	_check(hud.guide_step == "Letters 1/3" and hud.guide_objective == "Find 3 letters and open the Sun Arch", "D3: after placing S the card reads Letters 1/3 and the plain goal ('%s' / '%s')" % [hud.guide_objective, hud.guide_step])

	# --- D4: the U Letterling, its lever prompt and its rescue. ---------------
	var u_entry: Dictionary = story.entries["grove-letter-u"]
	var u_node: Node3D = u_entry.node
	await _stand_front(u_node.global_position, 4.2)
	await _prompt_checks("u", "grove-letter-u", ["lever", "letter U"])
	await _cue_checks("prompt", "grove-letter-u")
	await _capture("523-prompt-u")
	var u_trigger: Node3D = u_entry.treadle
	explorer.global_position = u_trigger.global_position + Vector3.UP * 0.12
	explorer.velocity = Vector3.ZERO
	await _frames(30)
	_check(quest.carrying == "grove-letter-u", "D4: stepping on the wooden lever frees the letter U (carrying '%s')" % quest.carrying)
	_check(not (u_entry.marker as Node3D).visible, "D4: the U cue hides once U is rescued")
	await _frames(4)
	await _card_state("after-u-rescue")
	_check(hud.guide_step == "Letters 2/3", "D3: live progress advances to 'Letters 2/3' (got '%s')" % hud.guide_step)
	explorer.global_position = arch_node.global_position + Vector3(0, 0.4, 4.6)
	explorer.velocity = Vector3.ZERO
	await _frames(4)
	_aim_shot_at(arch_node.global_position + Vector3(0, 1.1, 0))
	await _frames(6)
	await _zap_hold(0.5)
	_check(quest.placed.has("grove-letter-u"), "D4: placing U at the Sun Arch works")
	await _frames(4)

	# --- D4: the N Letterling, its spring-cap prompt and its rescue. ----------
	var n_entry: Dictionary = story.entries["grove-letter-n"]
	var n_node: Node3D = n_entry.node
	await _stand_front(n_node.global_position, 4.2)
	await _prompt_checks("n", "grove-letter-n", ["spring cap", "letter N"])
	await _cue_checks("prompt", "grove-letter-n")
	await _capture("523-prompt-n")
	var n_trigger: Node3D = n_entry.spring
	explorer.global_position = n_trigger.global_position + Vector3.UP * 0.06
	explorer.velocity = Vector3.ZERO
	await _frames(20)
	_key(KEY_SPACE, true)
	await _frames(8)
	_key(KEY_SPACE, false)
	await _frames(110)
	_check(quest.carrying == "grove-letter-n", "D4: hopping onto the spring cap frees the letter N (carrying '%s')" % quest.carrying)
	_check(not (n_entry.marker as Node3D).visible, "D4: the N cue hides once N is rescued")
	explorer.global_position = arch_node.global_position + Vector3(0, 0.4, 4.6)
	explorer.velocity = Vector3.ZERO
	await _frames(4)
	_aim_shot_at(arch_node.global_position + Vector3(0, 1.1, 0))
	await _frames(6)
	await _zap_hold(0.5)
	_check(quest.placed.has("grove-letter-n") and quest.complete, "D4: placing N opens the Sun Arch (quest complete=%s)" % str(quest.complete))
	await _frames(8)
	await _card_state("after-n-placed")
	_check(hud.guide_step == "Letters 3/3", "D3: live progress reaches 'Letters 3/3' (got '%s')" % hud.guide_step)
	_check(hud.guide_objective == "Find the Star Seed beyond the Sun Arch", "D3: the completed card points at the Star Seed ('%s')" % hud.guide_objective)
	await _capture("523-grove-card-complete")

	# R at the grove-b lesson round is still the lesson's own Listen, never a
	# Letterling rescue hint (all three Letterlings are done here).
	explorer.global_position = Vector3(-24.0, game.island._ground_at(-24.0, 24.0) + 0.1, 24.0)
	explorer.velocity = Vector3.ZERO
	await _frames(6)
	lines.clear()
	await _tap(KEY_R)
	await _seconds(0.8)
	var at_round := " ".join(lines)
	print("G523 LISTEN_ROUND lines=%s" % at_round)
	_check(not at_round.contains("The letter"), "D4: R at the grove-b round does not give a Letterling rescue hint ('%s')" % at_round)
	print("G523 DONE checks=%d failures=%d" % [checks, errors])
	_complete()
