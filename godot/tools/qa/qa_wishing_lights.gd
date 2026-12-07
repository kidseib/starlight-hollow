extends "res://tools/qa/qa_base.gd"
## Focused rendered proof of the festival. Setup grants the story milestone;
## lighting the lantern, walking the stones, wishing and reading use controls.


func _scenario() -> void:
	await _skip_cinematic()
	_unlock_all()
	game.progress.ended = true
	game.island.refresh_portals()
	_cross_arch("hollow")
	await _frames(32)
	var festival: Node3D = game.island.wishing_lights
	_check(festival != null and not game.progress.wishing_lights_complete(), "Arrived at the unfinished festival")
	await _capture("20-wishing-lights-arrival")
	await _use_object(festival.lanterns[0].target)
	_check(game.progress.gates.has(festival.data.welcome.id), "The welcome lantern lights through the interaction ray")
	for i in [2, 0, 1]:
		var entry: Dictionary = festival.bells[i]
		var at: Vector3 = entry.node.global_position
		explorer.position = at + Vector3(0, 0.3, 1.90)
		await _frames(6)
		_aim_at(at + Vector3.UP * 1.4)
		_key(KEY_W, true)
		await _frames(21)
		_key(KEY_W, false)
		_check(game.progress.gates.has(entry.spec.id), "The explorer plays the bell by stepping onto it")
	var pattern: LessonStation = null
	for lesson: LessonStation in game.island.lessons:
		if str(lesson.definition.get("id", "")) == "hollow-lantern-pattern":
			pattern = lesson
			break
	_check(pattern != null, "The lantern-pattern gate is built")
	if pattern != null:
		for answer: String in pattern.definition.answers:
			for i in pattern.choices.size():
				if str(pattern.choices[i].key) != answer:
					continue
				explorer.position = pattern.step_pads[i].global_position + Vector3.UP * 0.14
				await _frames(9)
				break
	_check(game.progress.solved.has("hollow-lantern-pattern"), "The explorer wakes the pattern on its step stones")
	explorer.position = festival.wish.global_position + Vector3(4.6, 0.23, 4.9)
	_aim_at(festival.wish.global_position + Vector3.UP * 1.3)
	await _frames(12)
	await _capture("21-wishing-lights-before-wish")
	await _use_object(festival.lanterns[1].target)
	_check(game.progress.wishing_lights_complete() and festival.garland.visible, "The final wish lights the festival court")
	explorer.position = festival.wish.global_position + Vector3(4.6, 0.23, 4.9)
	_aim_at(festival.wish.global_position + Vector3(0, 1.80, -1.1))
	await _frames(29)
	await _capture("22-wishing-lights-celebration")
	await _use_object(festival.page_post)
	_check(game.hud.celebration_book_open(), "The player can open the celebration book")
	await _frames(8)
	_check(game.hud.get_rect().encloses(game.hud.celebration_book.get_rect()) and game.hud.celebration_return.has_focus(), "The credits fit the viewport and focus Continue")
	await _capture("23-wishing-lights-credits")
	var before_open: bool = game.hud.celebration_book_open()
	var before_active: bool = explorer.active
	await _tap(KEY_ESCAPE)
	await _frames(3)
	_check(explorer.active and not game.hud.celebration_book_open(),
		"Closing the book returns to exploration (before open=%s active=%s; after open=%s active=%s)" % [
			before_open, before_active, game.hud.celebration_book_open(), explorer.active])


func _use_object(target: ZapTarget) -> void:
	explorer.position = target.global_position + Vector3(0.1, -1.10, 3.0)
	await _frames(4)
	await _zap_at(target.global_position)
