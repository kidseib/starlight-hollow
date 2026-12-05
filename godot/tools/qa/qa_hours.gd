# Native atmosphere capture for 11.1. Shows each island at its authored hour,
# then stands at the Meadow hourglass and zaps through the ring.
extends "res://tools/qa/qa_base.gd"


func boot_with_play() -> bool:
	return true


func _scenario() -> void:
	await _frames(10)
	await _press_play()
	await _frames(16)
	await _skip_cinematic()
	await _frames(12)

	var zones := ["meadow", "grove", "falls", "peaks", "words", "cove", "hollow"]
	for id: String in zones:
		if game.island.id != id:
			game._travel(id)
			await _frames(18)
		_check(game.island.id == id, "Travelled to " + id)
		var hour: IslandHour = game.island.hour
		_check(hour != null, id + " has an hourglass")
		if hour == null:
			continue
		_check(hour.hour_key == game.progress.hour_for(id), id + " shows its authored hour")
		_stand_at_hourglass(hour)
		await _frames(10)
		await _capture("hour-" + id)

	# Exercise the real interaction: stand at Meadow's glass and zap through the
	# full ring, photographing every mood from the same player-eye view.
	game._travel("meadow")
	await _frames(18)
	var meadow_hour: IslandHour = game.island.hour
	if meadow_hour != null:
		_stand_at_hourglass(meadow_hour)
		await _frames(8)
		for i in HourRules.ORDER.size():
			var expected := HourRules.next(game.progress.hour_for("meadow"))
			await _zap_at(meadow_hour.stand.global_position + Vector3.UP * 1.22)
			_check(meadow_hour.hour_key == expected, "Hourglass zap reaches " + expected)
			await _frames(8)
			await _capture("cycle-" + meadow_hour.hour_key)

	_cleanup_saves()


func _stand_at_hourglass(hour: IslandHour) -> void:
	var stand := hour.stand.global_position
	var at := stand + Vector3(0, 0, 4.8)
	var ground: float = game.island._ground_at(at.x, at.z)
	explorer.position = Vector3(at.x, ground + 0.08, at.z)
	_aim_at(stand + Vector3.UP * 1.22)
