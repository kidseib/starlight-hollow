extends "res://tools/qa/qa_base.gd"

## Piece 637 still: before/after pair from the same pose in Words, looking at the
## sky lantern from the plateau near the payoff. The child is placed at one fixed
## pose so the camera is identical in both runs; only the plinth should move.

const POSE := Vector3(-34.0, 0.0, -18.0)
const LOOK := Vector3(-36.0, 2.5, -31.0)


func _travel_to(id: String) -> bool:
	game.progress.zone = id
	game.progress.write()
	game._travel(id)
	for i in 900:
		await _frames(1)
		if is_instance_valid(game.island) and game.island.id == id and not game.travel_queued:
			break
	await _seconds(2.0)
	_ensure_playing()
	await _frames(8)
	return is_instance_valid(game.island) and game.island.id == id


func _scenario() -> void:
	await _skip_cinematic()
	await _seconds(0.6)
	_ensure_playing()
	# Let the Play intro overlay finish its fade so the still is the plain HUD.
	await _seconds(4.0)
	if not await _travel_to("words"):
		_check(false, "the probe travels to Words")
		return
	var ground: float = game.island._ground_at(POSE.x, POSE.z)
	explorer.global_position = Vector3(POSE.x, ground + 0.05, POSE.z)
	explorer.velocity = Vector3.ZERO
	await _frames(4)
	await _turn_to(LOOK, 0.05)
	await _pitch_to(LOOK)
	await _seconds(0.8)
	var dest: Vector2 = game.star_lantern.DEST
	print("STILL637 pose=%s look=%s explorer=%s dest=%s plinth=%s sky=%s rim_walls=%s" % [
		str(POSE), str(LOOK), str(explorer.global_position.round()), str(dest),
		str(game.star_lantern.plinth.global_position.round()) if is_instance_valid(game.star_lantern.plinth) else "none",
		str(game.star_lantern.SKY), str(game.island.get("rim_walls"))])
	await _capture("637-payoff")
	_complete()
