extends "res://tools/qa/qa_base.gd"

## Piece 191: the two places worth walking to, before and after.
##
## Stand A is the Meadow path 8 m short of the market square, aimed at the special
## stall; stand B is the near end of the pond bridge, aimed along the deck at the
## far bank. Each stand takes one still and one 300-frame sample, so the same run
## says what the place looks like and what it costs. `STARLIGHT_QA_TAG` names the
## files (before / after).

const FRAMES := 300
const FLOOR_MS := 1000.0 / 45.0

var tag := "run"


func _scenario() -> void:
	tag = OS.get_environment("STARLIGHT_QA_TAG")
	if tag.is_empty():
		tag = "run"
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	await _wait_control()
	if game.island.id != "meadow" and not await _go("meadow"):
		_check(false, "The probe reached the Meadow")
		return
	await _seconds(1.2)
	await _stand("market", Vector3(1.2, 0.0, 12.0), Vector3(6.8, 1.6, 4.2))
	await _stand("market-near", Vector3(3.4, 0.0, 8.6), Vector3(6.9, 1.6, 4.6))
	var bridge_near := PondBridgeFrame.CENTRE + Vector3(PondBridgeFrame.ALONG.x, 0.0, PondBridgeFrame.ALONG.y) * 9.0
	var far := PondBridgeFrame.CENTRE - Vector3(PondBridgeFrame.ALONG.x, 0.0, PondBridgeFrame.ALONG.y) * 9.0
	await _stand("bridge-near", bridge_near, far + Vector3(0.0, 1.9, 0.0))
	# The far end of the bridge, from the middle of the deck, so whatever the
	# crossing earns is in frame.
	await _stand("bridge-far", PondBridgeFrame.CENTRE - Vector3(PondBridgeFrame.ALONG.x, 0.0, PondBridgeFrame.ALONG.y) * 2.0, far + Vector3(0.0, 0.9, 0.0))


func _stand(name: String, at: Vector3, look: Vector3) -> void:
	at.y = float(game.island._ground_at(at.x, at.z)) + 0.12
	explorer.global_position = at
	explorer.velocity = Vector3.ZERO
	_aim_at(look)
	_ensure_playing()
	await _seconds(0.8)
	await _frames(12)
	await _capture("191-%s-%s" % [name, tag])
	var frames: Array[float] = []
	var last := Time.get_ticks_usec()
	for i in FRAMES:
		await process_frame
		var now := Time.get_ticks_usec()
		frames.append(float(now - last) / 1000.0)
		last = now
	var total := 0.0
	var worst := 0.0
	var over := 0
	for value: float in frames:
		total += value
		worst = maxf(worst, value)
		if value > FLOOR_MS:
			over += 1
	var mean_ms := total / float(frames.size())
	print("L191 stand=%s tag=%s frames=%d mean=%.2f worst=%.1f over22=%d fps=%.1f at=%s" % [
		name, tag, frames.size(), mean_ms, worst, over, 1000.0 / mean_ms, str(explorer.global_position.round()),
	])
	_check(mean_ms < 22.2, "%s keeps its mean frame under 22.2 ms (%.2f)" % [name, mean_ms])
