extends "res://tools/qa/qa_base.gd"

## 193: one still of the far-bank lantern lit, from the middle of the bridge deck,
## so the reward for crossing is photographed as a child sees it. It lights the
## lantern in memory only: no save is written, because this is a picture, not a
## play-through. The save path is covered by `bridge_lantern_save_smoke.gd`.


func _scenario() -> void:
	await _wait_control()
	if game.island.id != "meadow" and not await _go("meadow"):
		_check(false, "The probe reached the Meadow")
		return
	var lantern := game.find_child("BridgeLantern", true, false) as Node3D
	_check(lantern != null, "The far bank has its lantern")
	if lantern == null:
		return
	var meadow := lantern.get_parent().get_parent()
	meadow._apply_bridge_lantern(true, false)
	await _seconds(0.4)
	var target := PondBridgeFrame.CENTRE - Vector3(PondBridgeFrame.ALONG.x, 0.0, PondBridgeFrame.ALONG.y) * 9.0
	print("L193 lantern at %s paper %s" % [str(lantern.global_position), str(meadow.bridge_lantern_paper.global_position)])
	var globe: Vector3 = meadow.bridge_lantern_paper.global_position
	var at := globe + Vector3(2.4, 0.25, 1.9)
	explorer.global_position = at
	explorer.velocity = Vector3.ZERO
	_aim_at(globe)
	_ensure_playing()
	await _seconds(0.8)
	await _frames(12)
	await _capture("193-bridge-lantern-lit")
	_check(true, "The lit far bank was photographed")
