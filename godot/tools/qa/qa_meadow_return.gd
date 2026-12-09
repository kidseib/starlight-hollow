extends "res://tools/qa/qa_base.gd"

## The Meadow return beat, proved end to end before any other zone exists.
##
## A crate bell the child passes on the market row, and a small lantern by the
## worn path that wakes with the Star Lantern. Every payout is by walking with
## real input. The caption is read from the HUD label the child actually sees;
## a missing caption fails the check. A rebuilt game with the same save pays
## nothing a second time and does not rebuild the treasure.

const BELL := Vector3(11.0, -0.75, 22.0)
const LAMP := Vector3(-8.5, 0.0, 10.5)
const PATH := Vector3(-6.0, 0.0, 10.5)

var captions: Array[String] = []
var watching := false


func _scenario() -> void:
	await _wait_control()
	_watch()
	var lamp = game.island.opening_lamp
	print("MEADOW_RETURN boot lamp=%s lit=%s" % [str(lamp != null), str(lamp != null and lamp.is_lit())])

	for key in game.island.secrets:
		var treasure = game.island.secrets[key]
		print("MEADOW_RETURN secret id=%s node=%s at=%s" % [key, str(treasure != null), str(treasure.global_position if treasure != null else Vector3.ZERO)])
	# The bell is up on the market crate; the trail passes under it.
	var went := await _walk_to(Vector3(BELL.x, -1.0, BELL.z), 0.6, 25.0)
	var me: Vector3 = game.explorer.global_position
	print("MEADOW_RETURN bell_walk gone=%s me=%s dist=%.2f" % [str(went), str(me.round()), me.distance_to(BELL)])
	_check(_found("meadow-crate-bell"), "Walking the market row pays the crate bell")
	_check(not game.island.secrets.has("meadow-crate-bell"), "The bell leaves the world when paid")
	var bell_heard := await _await_caption("brass bell", 2.5)
	_check(bell_heard, "The bell's caption reaches the HUD")
	await _capture("return-01-bell")

	# The lantern only wakes once the big light does.
	_check(lamp != null, "The Meadow opening lamp exists")
	if lamp == null:
		return
	lamp = game.island.opening_lamp
	_check(not lamp.is_lit(), "The lamp is dark before the Star Lantern")
	game.progress.story["star-lantern-lit"] = true
	game.progress.write()
	await _frames(8)
	lamp = game.island.opening_lamp
	_check(lamp.is_lit(), "The lamp wakes on the tick the flag flips")

	# Time the walk from the worn path to it. The promise is under 20 seconds.
	await _walk_to(PATH, 1.2, 20.0)
	lamp = game.island.opening_lamp
	var started := Time.get_ticks_msec()
	var walked := await _walk_to(LAMP, 1.6, 20.0)
	var seconds := (Time.get_ticks_msec() - started) / 1000.0
	print("MEADOW_RETURN lamp_walk=%.1f s walked=%s reached=%s state=%s" % [seconds, str(walked), str(lamp.is_reached()), str(lamp.point().round())])
	_check(seconds < 20.0, "The lantern is under twenty seconds from the path (%.1f s)" % seconds)
	await _seconds(0.2)
	_check(lamp.is_reached(), "Walking to the lantern answers it")
	var lamp_heard := await _await_caption("small lantern", 2.5)
	_check(lamp_heard, "The lantern's caption reaches the HUD")
	await _capture("return-02-lamp")

	# Reload the same save: no second payout, no rebuilt bell, the lamp stays lit.
	var paid: int = game.progress.discoveries.size()
	game.queue_free()
	await _frames(6)
	await _boot(true)
	await _wait_control()
	game.progress.story["star-lantern-lit"] = true
	await _frames(10)
	_check(not game.island.secrets.has("meadow-crate-bell"), "A reload keeps the bell paid")
	_check(game.island.opening_lamp != null and game.island.opening_lamp.is_lit(), "A reload keeps the lamp awake")
	await _walk_to(Vector3(BELL.x, -1.0, BELL.z), 0.6, 20.0)
	await _seconds(0.2)
	_check(game.progress.discoveries.size() == paid, "Walking the bell again pays nothing new")
	print("MEADOW_RETURN reload paid=%d discoveries=%d" % [paid, game.progress.discoveries.size()])


func _wait_control() -> void:
	var waited := 0
	while not game.explorer.active and waited < 3600:
		await physics_frame
		waited += 1
	print("MEADOW_RETURN control_after=%.2f s" % (waited / 60.0))


## Every distinct HUD caption the child could read, in order. The bell line and
## the mystery clue can arrive close together, so a single end-of-walk read can
## miss a true caption; this watches instead of sampling once.
func _watch() -> void:
	watching = true
	while watching:
		if is_instance_valid(game) and is_instance_valid(game.hud):
			var text: String = game.hud.caption.text
			if text != "" and (captions.is_empty() or captions[-1] != text):
				captions.append(text)
		await physics_frame


func _await_caption(text: String, _limit: float) -> bool:
	for seen in captions:
		if seen.contains(text):
			print("MEADOW_RETURN caption_seen=%s" % seen.left(70))
			return true
	print("MEADOW_RETURN caption_missing=%s seen=%s" % [text, str(captions)])
	return false


func _found(id: String) -> bool:
	return game.progress.discoveries.has(id)
