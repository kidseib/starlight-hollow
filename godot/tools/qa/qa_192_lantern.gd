extends "res://tools/qa/qa_base.gd"

## 192: the audit of the save path found that the far-bank lantern was parented to
## the scene root and was not in `_hub_objects()`, so it stayed visible and
## zappable — and flag-writing — in every other zone. This probe walks the travel
## to prove the fix: built and visible at home, hidden with its zap target's layer
## zeroed on an island, restored on the way back.
##
## It does not set the save flag: the write path is proved by
## `tests/bridge_lantern_save_smoke.gd` on a throwaway `user://` base, so this
## probe never writes the player's checkpoint.

var lantern: Node3D
var meadow: Node


func _scenario() -> void:
	await _wait_control()
	if game.island.id != "meadow" and not await _go("meadow"):
		_check(false, "The probe reached the Meadow")
		return
	lantern = game.find_child("BridgeLantern", true, false) as Node3D
	_check(lantern != null, "The far bank builds its lantern on the Meadow hub")
	if lantern == null:
		return
	meadow = lantern.get_parent().get_parent()
	_check(lantern.get_parent() is MeadowWorld and lantern.get_parent() != game, "The lantern lives under the Meadow world, not the scene root")
	_check(lantern.visible, "At home the lantern is visible")
	var target := _target()
	_check(target != null, "At home the lantern can be zapped")
	_check(target.collision_layer != 0, "At home the zap target keeps its layer")

	if not await _go("falls"):
		_check(false, "The probe travelled to an island")
		return
	await _frames(6)
	_check(not lantern.visible, "On an island the lantern is hidden")
	target = _target()
	_check(target == null or target.collision_layer == 0,
		"On an island the lantern cannot be zapped")

	if not await _go("meadow"):
		_check(false, "The probe came back")
		return
	await _frames(6)
	_check(lantern.visible, "Back home the lantern is visible again")
	target = _target()
	_check(target != null and target.collision_layer != 0,
		"Back home the lantern can be zapped again")

	# The lit look, without the write: the save test owns the flag.
	meadow._apply_bridge_lantern(true, false)
	await _frames(3)
	_check(meadow.bridge_lantern_glow.light_energy > 0.0, "The lit lantern carries a light")
	_check(_target() == null, "A lit lantern has no zap target left")
	_complete()


func _target() -> ZapTarget:
	if lantern == null:
		return null
	for child in lantern.find_children("*", "ZapTarget", true, false):
		return child as ZapTarget
	return null
