# Visual QA: Letterleaf Grove. Captures the letterlings, the rescue burst, the
# word arch and the hidden glade star from a normal player-eye viewpoint.
#
#   tools/qa/qa_run.sh tools/qa/qa_visual_grove.gd build/qa/shots/grove
#
# The scenario opens the Grove with developer star unlocks so the island can be
# visited without a full campaign run; every interaction itself uses real input.
extends "res://tools/qa/qa_base.gd"


func _scenario() -> void:
	await _skip_cinematic()
	await _unlock_all()
	await _frames(6)
	_cross_arch("grove")
	await _frames(24)
	_check(game.island.id == "grove", "Arch travel reaches Letterleaf Grove")
	_capture("G00-arrival")
	var quest: IslandQuest = game.island.quest
	_check(quest != null, "Grove quest exists")

	# Walk up to the first letterling from the road, then look at it.
	var first: Node3D = quest.item_nodes["grove-letter-s"]
	await _walk_to(first.global_position + Vector3(0, 0, 5.0), 1.6, 40.0)
	await _turn_to(first.global_position + Vector3(0, 0.9, 0), 0.08)
	await _pitch_to(first.global_position + Vector3(0, 0.9, 0))
	await _frames(4)
	_capture("G01-letter-s-vines")
	_check(not quest.nearby_prompt(explorer.position).is_empty(), "A prompt appears beside a sleeping letterling")

	# The plain blaster must not free a vine-sleeping letterling.
	await _zap_at(first.global_position + Vector3(0, 0.9, 0))
	_capture("G02-blaster-no-effect")
	_check(quest.carrying.is_empty(), "The blaster cannot wake a vine-sleeping letterling")

	# The Leafwhisk does.
	await _tap(KEY_Q)
	_check(explorer.using_whisk, "Q picks the Leafwhisk")
	await _zap_at(first.global_position + Vector3(0, 0.9, 0))
	_check(quest.carrying == "grove-letter-s", "The Leafwhisk wakes the first letterling")
	await _frames(6)
	_capture("G03-letter-woken")

	# Carry it to the word arch and place it.
	await _walk_to(quest.target_node.global_position + Vector3(0, 0, 6.0), 2.0, 40.0)
	await _tap(KEY_Q)
	await _turn_to(quest.target_node.global_position + Vector3(0, 1.1, 0), 0.08)
	await _pitch_to(quest.target_node.global_position + Vector3(0, 1.1, 0))
	await _zap_at(quest.target_node.global_position + Vector3(0, 1.1, 0))
	_check(quest.placed.has("grove-letter-s"), "The woken letter sits in the word arch")
	await _frames(4)
	_capture("G04-arch-one-letter")

	# Finish the word with the same honest interaction path.
	for id in ["grove-letter-u", "grove-letter-n"]:
		var node: Node3D = quest.item_nodes[id]
		await _walk_to(node.global_position + Vector3(0, 0, 4.2), 1.4, 45.0)
		await _turn_to(node.global_position + Vector3(0, 0.9, 0), 0.08)
		await _pitch_to(node.global_position + Vector3(0, 0.9, 0))
		if not explorer.using_whisk:
			await _tap(KEY_Q)
		await _zap_at(node.global_position + Vector3(0, 0.9, 0))
		_check(quest.carrying == id, "A real zap wakes " + id)
		if not quest.carrying == id:
			continue
		await _walk_to(quest.target_node.global_position + Vector3(0, 0, 5.0), 1.8, 45.0)
		if explorer.using_whisk:
			await _tap(KEY_Q)
		await _turn_to(quest.target_node.global_position + Vector3(0, 1.1, 0), 0.08)
		await _pitch_to(quest.target_node.global_position + Vector3(0, 1.1, 0))
		await _zap_at(quest.target_node.global_position + Vector3(0, 1.1, 0))
		_check(quest.placed.has(id), "A real zap places " + id)
	_check(quest.complete, "The word arch completes the grove quest")
	await _frames(30)
	_capture("G05-arch-complete")

	# The glade opens behind the arch.
	await _walk_to(quest.target_node.global_position + Vector3(0, 0, -2.0), 1.8, 40.0)
	await _turn_to(quest.target_node.global_position + Vector3(0, 1.4, -8.0), 0.1)
	await _frames(8)
	_capture("G06-glade-open")
