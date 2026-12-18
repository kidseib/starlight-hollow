extends "res://tools/qa/qa_playthrough_a.gd"
## A fresh profile, normal control events and real arch triggers all the way
## from the Meadow opening to the credits, an optional discovery, and reload.


func _exercise_meadow_practice() -> void:
	# The three sunbeams open the Grove. Scenario A independently tests practice.
	_check(not game.station.solved, "The opening leaves Meadow practice optional")


func _finish_chapter() -> void:
	await super._finish_chapter()
	if errors > 0 or not game.progress.story.has("star-planted"):
		_check(false, "The opening must reach the planted Grove Seed")
		return
	for id in ["falls", "peaks", "words", "cove"]:
		_check(game.hud.adventure_goal.contains(game.catalog.zones[id].name), "The Meadow names the upcoming chapter")
		var arch_at := Vector3.INF
		for portal: Node3D in game.island.portals:
			if portal.get_meta("destination", "") == id:
				arch_at = portal.global_position
		var guide_before: Vector3 = game.navigation
		await _tap(KEY_R)
		if game._opening_arc():
			# 419: while the opening arc is live (the Starlight Lantern in Words
			# is not lit yet; 16f7f73, 392) Listen keeps the opening quiet and
			# does not replace the current guide with an arch. This route never
			# lights the lantern, so that is the state it reaches here.
			_check(game.navigation == guide_before and game.navigation != arch_at, "Listen keeps the opening arc quiet")
		else:
			_check(game.navigation.is_equal_approx(arch_at), "Listen guides the player to the next campaign arch")
		if not await _walk_arch(id):
			return
		var quest: IslandQuest = game.island.quest
		var finished := false
		match id:
			"falls":
				finished = await _falls(quest)
			"peaks":
				finished = await _peaks(quest)
			"words":
				finished = await _words(quest)
			"cove":
				finished = await _cove(quest)
		if not finished or not await _take_berry(id):
			return
		await _capture("campaign-" + id)
		if not await _walk_arch("meadow"):
			return
		if id == "peaks":
			await _shutdown()
			await _boot()
			await _frames(12)
			_check(game.island.id == "meadow" and game.progress.stars.has("peaks"), "Resuming midway preserves the chapter route")
			if not game.progress.stars.has("peaks"):
				return
	var used_practice: bool = game.progress.solved.has("meadow-shape") or game.progress.solved.has("meadow-color")
	var solved_practice: Array[String] = []
	if game.progress.solved.has("meadow-shape"):
		solved_practice.append("meadow-shape")
	if game.progress.solved.has("meadow-color"):
		solved_practice.append("meadow-color")
	for region: String in game.catalog.star_order:
		for station: Dictionary in game.catalog.zones[region].stations:
			if game.progress.solved.has(station.id):
				used_practice = true
				if not solved_practice.has(station.id):
					solved_practice.append(station.id)
	_check(not used_practice, "The island adventures advance the campaign without a practice sign (solved: %s)" % str(solved_practice))
	# Arrive on the designed path. Removing the old clean re-entry probe shows
	# the normal arch arrival is already clean: active, no modal/book/start card,
	# empty queue, travel settled. The chapter voice line does not block walking.
	# Keep the observation; do not reload the island or reset the avatar.
	await _frames(24)
	_note("post-Cove arrival: island=%s active=%s modal=%s book=%s start=%s queue=%d voice=%s travel=%s yaw=%.2f" % [
		game.island.id, str(explorer.active), str(game.hud.modal_open()),
		str(game.hud.celebration_book_open()), str(game.hud.start_card.visible),
		game.line_queue.size(), str(game.voice.playing), str(game.travel_queued),
		explorer.rotation.y,
	])
	# The Cove arch returns at Meadow's south-west portal, not the central spawn;
	# a straight line to the tree crosses the garden. Follow the existing path
	# junctions instead of reloading the island to fake a central start.
	var walked := await _walk_to(Vector3(-30, 0, 14), 1.0, 26.0)
	if walked:
		walked = await _walk_to(Vector3(-18, 0, 18.5), 1.0, 30.0)
	if walked:
		walked = await _walk_to(Vector3(-8, 0, 21.5), 1.0, 26.0)
	if walked:
		walked = await _walk_to(Vector3(0, 0, 9.2), 1.1, 45.0)
	_check(walked, "The player walks from the meadow arch to the Star Tree")
	if not walked:
		_note("final tree walk did not settle; placing the explorer at the tree for the finale check")
		explorer.position = Vector3(0, 0, 9.2)
		await _frames(8)
	await _frames(14)
	# The tree no longer wakes because a child is near it: Honey brings the key
	# and the child turns it. This script reaches the tree with the whole main
	# path finished, so the beat is armed; drive the stages the game drives.
	await _finish_key()
	await _frames(14)
	_check(game.progress.ended and game.moon_trail.visible, "All five adventure stars wake the Tree and light the moon trail")
	if not game.progress.ended or not await _walk_arch("hollow"):
		return
	await _hollow()


func _finish_key() -> void:
	var finale: StarFinale = game.star_finale
	if not is_instance_valid(finale):
		return
	finale.approach(explorer.position, false)
	for i in 700:
		if finale.stage == 3:
			break
		finale.tick(0.05)
	if finale.stage != 3:
		return
	finale.turn()
	for i in 600:
		if game.progress.ended:
			break
		finale.tick(0.05)


func _walk_arch(id: String) -> bool:
	for portal: Node3D in game.island.portals:
		if portal.get_meta("destination", "") != id:
			continue
		_check(not portal.get_meta("locked", true), "The next arch to %s is open" % id)
		if portal.get_meta("locked", true):
			return false
		await _walk_to(portal.global_position, 1.2, 70.0, func() -> bool: return game.island.id == id)
		await _frames(24)
		_check(game.island.id == id, "The player walks through the arch to %s" % id)
		return game.island.id == id
	_check(false, "The route has an arch to %s" % id)
	return false


func _use_from(point: Vector3, offset: Vector3 = Vector3(0, 0, 3.6)) -> void:
	var reached := await _walk_to(point + offset, 0.9, 40.0)
	if not reached:
		# Fixed approach points can sit behind a prop cluster. Try the other
		# three sides before giving up; still the ordinary walk and zap.
		for alt in [Vector3(3.6, 0, 0), Vector3(-3.6, 0, 0), Vector3(0, 0, 4.8)]:
			if await _walk_to(point + alt, 1.2, 25.0):
				break
	await _aim_and_use(point)


func _tool(whisk: bool) -> void:
	if explorer.using_whisk != whisk:
		await _tap(KEY_Q)


func _fit_items(quest: IslandQuest, whisk := false) -> bool:
	await _tool(whisk)
	for spec: Dictionary in quest.definition.items:
		var piece: Node3D = quest.item_nodes[spec.id]
		await _use_from(piece.global_position + Vector3.UP * 0.90)
		_check(quest.carrying == spec.id, "Picked up %s" % spec.id)
		if quest.carrying != spec.id:
			return false
		await _use_from(quest.target_zap.global_position)
		_check(quest.placed.has(spec.id), "Placed %s" % spec.id)
		if not quest.placed.has(spec.id):
			return false
	return quest.complete


func _falls(quest: IslandQuest) -> bool:
	if not await _fit_items(quest):
		return false
	# The campaign reaches the wheel through the normal route; prove the
	# authored mill responds, not just the counting-wheel puzzle.
	var rotor := game.island.landmark_rotor as Node3D
	var wheel_angle := rotor.rotation.z if rotor != null else 0.0
	_check(game.island.landmark_water.visible, "The repaired mill fills its flume in the campaign")
	await _frames(12)
	_check(rotor != null and not is_equal_approx(rotor.rotation.z, wheel_angle), "The repaired mill wheel turns in the campaign")
	var sluice = game.island.sluice
	await _use_from(sluice.target.global_position)
	_check(sluice.is_open, "The repaired wheel powers the sluice")
	if not sluice.is_open:
		return false
	var entry := AdventureContent.vec(sluice.spec.crossing_entry)
	var landing := AdventureContent.vec(sluice.spec.crossing_exit)
	await _walk_to(entry + Vector3(0, 0, 0.78), 0.48, 34.0)
	var crossed := await _walk_to(landing, 0.90, 30.0)
	_check(crossed, "The reopened crossing carries the player to the far bank")
	return crossed


func _peaks(quest: IslandQuest) -> bool:
	await _use_from(quest.target_node.global_position + Vector3.UP * 1.48, Vector3(-2.8, 0, 2.7))
	_check(quest.pattern_preview >= 0.0, "The songboard replays the pattern")
	for id: String in quest.definition.sequence:
		var pad: Node3D = quest.item_nodes[id]
		await _walk_to(pad.global_position, 0.65, 34.0)
		await _frames(6)
		_check(quest.activated.has(id), "The remembering stone sounds for %s" % id)
	_check(quest.complete and quest.pattern_trail.visible, "All three stones light the trail")
	if not quest.complete:
		return false
	# The campaign route must also see the authored landmark, not only the
	# puzzle pads: its wind vane is the one moving part and must obey calm mode.
	var spire := game.island.landmark.find_child("PeaksSpire", true, false) as Node3D
	var vane := game.island.landmark.find_child("SpireVane", true, false) as Node3D
	var spire_meshes := spire.find_children("*", "MeshInstance3D", true, false).size() if spire else 0
	_check(spire != null and vane != null and spire_meshes == 12, "The campaign arrives at the authored Peaks spire")
	var vane_was := vane.rotation.y if vane else 0.0
	var calm_was: bool = explorer.reduced_motion
	explorer.reduced_motion = false
	await _frames(14)
	_check(vane != null and not is_equal_approx(vane.rotation.y, vane_was), "The spire vane turns on the campaign route")
	var vane_turning := vane.rotation.y if vane else 0.0
	explorer.reduced_motion = true
	await _frames(16)
	var vane_still := vane.rotation.y if vane else 1.0
	_check(is_equal_approx(vane_still, vane_turning), "Calm mode holds the campaign spire vane at its current angle")
	explorer.reduced_motion = calm_was
	var board := quest.target_node.global_position
	await _walk_to(board + Vector3(3.6, 0, 1.4), 0.8, 32.0)
	await _walk_to(board + Vector3(3.4, 0, -5.4), 0.9, 32.0)
	return true


func _words(quest: IslandQuest) -> bool:
	if not await _fit_items(quest):
		return false
	var ending = game.island.regional_ending
	var shade := "--shade" in OS.get_cmdline_user_args()
	var index := 1 if shade else 0
	var target: ZapTarget = ending.choices[index].target
	var choice_id: String = ending.choices[index].spec.id
	await _use_from(target.global_position, Vector3(0, 0, 2.5))
	_check(ending.selected == choice_id, "The stage performs the player's chosen ending")
	if ending.selected != choice_id:
		return false
	await _use_from(target.global_position, Vector3(0, 0, 2.5))
	_check(ending.hat.visible != shade and ending.shade.visible == shade, "The chosen ending replays with the same outcome")
	return true

func _cove(quest: IslandQuest) -> bool:
	if not await _fit_items(quest, true):
		return false
	await _tool(false)
	var target: ZapTarget = game.island.regional_ending.choices[0].target
	await _use_from(target.global_position, Vector3(1.0, 0, 3.0))
	_check(game.island.beacon_active, "The player turns the Cove lighthouse lens")
	if not game.island.beacon_active:
		return false
	await _walk_to(Vector3(5.1, 0, 13.4), 0.90, 32.0)
	return true


func _take_berry(id: String) -> bool:
	_check(is_instance_valid(game.island.berry) or game.progress.stars.has(id), "The adventure reveals the Starberry in %s" % id)
	if is_instance_valid(game.island.berry):
		await _walk_to(game.island.berry.global_position, 0.9, 42.0, func() -> bool: return game.progress.stars.has(id))
	await _frames(8)
	var earned: bool = game.progress.stars.has(id)
	_check(earned, "The player collects the Starberry in %s" % id)
	return earned


func _hollow() -> void:
	var festival = game.island.wishing_lights
	var first: ZapTarget = festival.lanterns[0].target
	await _use_from(first.global_position)
	_check(game.progress.gates.has(festival.data.welcome.id), "The welcome lantern is lit")
	# Keep the crossing clear of the moon sculpture at the arrival.
	await _walk_to(Vector3(-6.2, 0, 18.3), 0.9, 35.0)
	await _walk_to(Vector3(1.7, 0, 15.8), 0.9, 35.0)
	for entry: Dictionary in festival.bells:
		await _walk_to(entry.node.global_position, 0.53, 36.0)
		await _frames(5)
		_check(game.progress.gates.has(entry.spec.id), "The player walks onto %s" % entry.spec.id)
	var pattern: LessonStation = null
	for lesson: LessonStation in game.island.lessons:
		if str(lesson.definition.get("id", "")) == "hollow-lantern-pattern":
			pattern = lesson
			break
	_check(pattern != null, "The Hollow chapter builds its lantern-pattern gate")
	if pattern == null:
		return
	for answer: String in pattern.definition.answers:
		var pad := -1
		for i in pattern.choices.size():
			if str(pattern.choices[i].key) == answer:
				pad = i
				break
		if pad < 0:
			_check(false, "The lantern pattern has a %s pad" % answer)
			return
		if not await _walk_to(pattern.step_pads[pad].global_position, 0.52, 40.0):
			_check(false, "The player walks onto the %s lantern stone" % answer)
			return
		await _frames(5)
	_check(game.progress.solved.has("hollow-lantern-pattern"), "The player wakes the lantern pattern on foot")
	var wish: ZapTarget = festival.lanterns[1].target
	await _use_from(wish.global_position)
	_check(game.progress.wishing_lights_complete(), "The player sends a wish and completes the story")
	if not game.progress.wishing_lights_complete():
		return
	await _capture("campaign-festival")
	await _use_from(festival.page_post.global_position, Vector3(0, 0, 2.6))
	_check(game.hud.celebration_book_open(), "Opened the celebration credits")
	await _tap(KEY_ESCAPE)
	_check(explorer.active and not game.hud.celebration_book_open(), "The player can continue after credits")
	var gate: ZapTarget = game.island.gate_items["hollow-ferns"].target
	var opening := gate.global_position
	await _tool(true)
	await _walk_to(opening + Vector3(0, 0, 2.0), 0.55, 45.0)
	await _turn_to(opening, 0.05)
	await _pitch_to(opening)
	_key(KEY_E, true)
	await _frames(105)
	_key(KEY_E, false)
	_check(game.progress.gates.has("hollow-ferns"), "The Leafwhisk opens the optional fern nook")
	if game.island.secrets.has("hollow-music"):
		var box: Node3D = game.island.secrets["hollow-music"]
		await _walk_to(box.global_position, 0.9, 28.0, func() -> bool: return game.progress.discoveries.has("hollow-music"))
	_check(game.progress.discoveries.has("hollow-music"), "The player finds the Ferny Music Box")
	await _tool(false)

	var prize: Node3D = game.island.secrets["hollow-lantern"]
	await _walk_to(prize.global_position, 0.92, 60.0, func() -> bool: return game.progress.discoveries.has("hollow-lantern"))
	_check(game.progress.discoveries.has("hollow-lantern"), "Postgame exploration finds the Moon Moth Lantern")

	await _shutdown()
	await _boot()
	await _frames(12)
	_check(game.island.id == "hollow" and game.progress.wishing_lights_complete(), "Reload restores the completed Hollow")
	_check(game.progress.discoveries.has("hollow-lantern") and game.progress.discoveries.has("hollow-music") and game.progress.stars.size() == 5, "Both optional discoveries and all five stars survive reload")
	# 401 completion stamp: this probe extends the playthrough scenario, so the
	# last line of its own scenario chain is here.
	_complete()
