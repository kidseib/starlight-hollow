# Mechanic tour: exercises the ordered letter sockets, the waterwheel
# repair order and Honey's emote set, capturing a screenshot of each state.
#
#   tools/qa/qa_run.sh res://tools/qa/qa_mechanics.gd build/qa/mechanics
extends "res://tools/qa/qa_base.gd"


func _scenario() -> void:
	await _press_play()
	await _frames(14)
	await _skip_cinematic()
	await _frames(8)
	_unlock_all()
	game.island.unlock_hollow()
	await _frames(4)

	# --- Grove: letters must be placed in word order -----------------------
	_cross_arch("grove")
	await _frames(24)
	_check(game.island.id == "grove", "Travelled to the grove")
	var grove: IslandQuest = game.island.quest
	_check(grove != null and not grove.complete, "Grove quest starts unsolved")
	_check(grove.socket_nodes.size() == 3, "The sun arch has three letter sockets")

	var arch := grove.target_node
	explorer.position = arch.global_position + Vector3(0, 0.4, 5.6)
	_aim_at(arch.global_position + Vector3(1.1, 1.6, 0))
	await _frames(8)
	await _capture("01-grove-sockets-empty")

	# This focused diagnostic invokes quest callbacks from the arch; the
	# ordinary-input scenarios A and visual_grove test the physical rescues.
	# Letters now require the Leafwhisk, even in this callback-level test.
	if not explorer.using_whisk:
		await _tap(KEY_Q)
	_check(explorer.using_whisk, "Leafwhisk is selected for the letter rescue")
	# Out of order: the "N" letter is refused by the first socket.
	grove._on_item_zapped("grove-letter-n")
	await _frames(2)
	_check(grove.carrying == "grove-letter-n", "The N letter can be carried")
	await _capture("02-grove-carrying-letter")
	grove._on_target_zapped()
	await _frames(2)
	_check(grove.carrying.is_empty() and not grove.placed.has("grove-letter-n") and grove.socket_flash > 0.0, "A wrong-order letter is refused with socket feedback")
	await _frames(10)
	await _capture("03-grove-letter-refused")

	# In order: S, U, N fill the sockets and raise the word banner.
	for item: Dictionary in grove.definition.items:
		if grove.placed.has(item.id):
			continue
		grove._on_item_zapped(item.id)
		await _frames(2)
		_check(grove.carrying == item.id, "Leafwhisk collects " + str(item.id))
		grove._on_target_zapped()
		await _frames(6)
		_check(grove.placed.has(item.id), "Arch accepts " + str(item.id))
	_check(grove.complete, "The word arch completes when the letters are in order")
	await _frames(30)
	await _capture("04-grove-word-complete")
	_check(is_instance_valid(grove.banner), "A word banner rises over the completed arch")

	if explorer.using_whisk:
		await _tap(KEY_Q)
	# --- Falls: the wheel jams on a skipped number -------------------------
	_cross_arch("meadow")
	await _frames(20)
	_cross_arch("falls")
	await _frames(24)
	var falls: IslandQuest = game.island.quest
	_check(falls != null and not falls.complete, "Falls quest starts unsolved")
	var wheel_view := falls.target_node.global_position + Vector3(0, 0.4, 5.4)
	explorer.position = wheel_view
	_aim_at(falls.target_zap.global_position)
	await _frames(8)
	_check(not falls.wheel.channel.visible and not game.island.landmark_water.visible, "The channel and flume start dry")
	await _capture("05-falls-wheel-before")
	await _collect_paddle(falls, "falls-paddle-two")
	explorer.position = wheel_view
	await _zap_at(falls.target_zap.global_position)
	_check(falls.placed.is_empty() and falls.carrying.is_empty() and falls.item_nodes["falls-paddle-two"].visible, "The wheel returns a skipped number")
	await _capture("06-falls-wheel-jam")
	for item: Dictionary in falls.definition.items:
		if falls.placed.has(item.id):
			continue
		await _collect_paddle(falls, item.id)
		explorer.position = wheel_view
		await _zap_at(falls.target_zap.global_position)
		_check(falls.placed.has(item.id), "The wheel accepts paddle " + str(item.order))
	_check(falls.complete, "Numbered paddles repair the counting wheel")
	_check(falls.wheel.channel.visible and game.island.landmark_water.visible, "The repair fills the nearby channel and the downstream flume")
	# A slight angle keeps both flowing channels visible.
	explorer.position = wheel_view + Vector3(1.9, 0.0, 0.2)
	_aim_at(falls.target_zap.global_position)
	await _frames(12)
	await _capture("07-falls-wheel-repaired")

	var sluice = game.island.sluice
	explorer.position = sluice.global_position + Vector3(0.35, 0.2, 3.2)
	await _zap_at(sluice.target.global_position)
	_check(sluice.is_open and sluice.diverted_water.visible, "Pulling the sluice opens the crossing and diverts water")
	explorer.position = sluice.global_position + Vector3(0.38, 0.2, 3.2)
	_aim_at(sluice.to_global(Vector3(2.5, 0.85, -3.4)))
	await _frames(12)
	await _capture("07a-falls-crossing-open")

	# --- Honey: guide pointing and the celebrate emote ---------------------
	var honey: Honey = game.island.honey
	_check(is_instance_valid(honey), "Honey follows the player")
	honey.guide_point = falls.target_node.global_position
	await _frames(26)
	await _capture("08-honey-guiding")
	honey.guide_point = Vector3.INF
	honey.react("celebrate", 3.0)
	await _frames(10)
	await _capture("09-honey-celebrate")
	honey.react("curious", 3.0)
	await _frames(12)
	await _capture("10-honey-curious")
	honey.react("sad", 3.0)
	await _frames(12)
	await _capture("11-honey-sad")

	# Closeup so the face reads in review.
	explorer.position = honey.global_position - honey.global_basis * Vector3(0, 0.2, 1.9)
	_aim_at(honey.global_position + Vector3.UP * 0.2)
	await _frames(6)
	await _capture("12-honey-closeup")

	_cross_arch("meadow")
	await _frames(20)
	_cross_arch("peaks")
	await _frames(24)
	var peaks: IslandQuest = game.island.quest
	var board := peaks.target_node.global_position
	explorer.position = board + Vector3(0, 0.3, 4.8)
	await _zap_at(board + Vector3.UP * 1.48)
	_check(peaks.pattern_preview >= 0.0, "The Peaks board demonstrates the motif")
	await _capture("13-peaks-songboard")
	for id: String in peaks.definition.sequence:
		var pad: Node3D = peaks.item_nodes[id]
		explorer.position = pad.global_position + Vector3.UP * 0.30
		await _frames(5)
		_check(peaks.activated.has(id), "Played the remembering stone " + id)
	_check(peaks.complete and peaks.pattern_trail.visible, "The three stones light the trail")
	explorer.position = board + Vector3(3.7, 0.35, 1.9)
	_aim_at(board + Vector3(0.6, 0.55, -4.5))
	await _frames(12)
	await _capture("14-peaks-singing-trail")

	# Stage and beacon states use real interaction rays for the final action.
	_unlock_all()
	game.progress.stars.erase("words")
	game._travel("words")
	await _frames(22)
	var words: IslandQuest = game.island.quest
	for item: Dictionary in words.definition.items:
		words._on_item_zapped(item.id)
		words._on_target_zapped()
	_check(not words.target_zap.collision_layer and game.island.regional_ending.pending(), "The story stand clears the scene for the audience choice")
	explorer.position = Vector3(0, 0.3, 25.4)
	_aim_at(Vector3(0, 1.65, 16.6))
	await _frames(12)
	await _capture("15-storysong-choose-ending")
	var hat_target: ZapTarget = game.island.regional_ending.choices[0].target
	explorer.position = hat_target.global_position + Vector3(0.2, -1.10, 3.1)
	await _zap_at(hat_target.global_position)
	_check(game.island.regional_ending.hat.visible and not game.island.regional_ending.shade.visible, "Choosing the hat dresses the puppy")
	_check(is_instance_valid(game.island.berry), "The performance reveals a Starberry")
	explorer.position = Vector3(-1.7, 0.3, 21.0)
	_aim_at(Vector3(0, 1.90, 14.8))
	await _frames(23)
	await _capture("16-storysong-hat-performance")

	_unlock_all()
	game.progress.stars.erase("cove")
	game._travel("cove")
	await _frames(22)
	var cove: IslandQuest = game.island.quest
	if not explorer.using_whisk:
		await _tap(KEY_Q)
	for item: Dictionary in cove.definition.items:
		cove._on_item_zapped(item.id)
		cove._on_target_zapped()
	_check(game.island.regional_ending.pending() and not game.island.beacon_active, "The shells reveal the lens while the lighthouse is still dark")
	var lens: ZapTarget = game.island.regional_ending.choices[0].target
	explorer.position = Vector3(4.9, 1.12, 24.0)
	_aim_at(Vector3(0.7, 3.35, 15.3))
	await _frames(14)
	await _capture("17-cove-dormant-lighthouse")
	if explorer.using_whisk:
		await _tap(KEY_Q)
	explorer.position = lens.global_position + Vector3(0.2, -1.10, 3.1)
	await _zap_at(lens.global_position)
	_check(game.island.beacon_active and game.island.regional_ending.shore_lights.visible, "Turning the lens lights the lighthouse and shore")
	_check(is_instance_valid(game.island.berry), "The light reveals the final island Starberry")
	explorer.position = Vector3(8.4, 1.14, 21.6)
	_aim_at(Vector3(1.6, 3.1, 14.1))
	await _frames(28)
	await _capture("18-cove-lit-lighthouse")


func _collect_paddle(quest: IslandQuest, id: String) -> void:
	var piece: Node3D = quest.item_nodes[id]
	explorer.position = piece.global_position + Vector3(0, 0.25, 4.0)
	await _zap_at(piece.global_position + Vector3.UP * 0.9)
	_check(quest.carrying == id, "Interaction ray collects " + quest.carrying_label(id))
