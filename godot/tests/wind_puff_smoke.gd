extends SceneTree

## 287: the wind puff's rules, measured on the shipped classes, not on a copy.
##
##   - a puff moves a light prop
##   - it lifts once per air time and not twice
##   - it does nothing to a prop too heavy for it
##   - it fails cleanly with no target

var errors := 0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var puff := WindPuff.new()
	puff.name = "SuitePuff"
	root.add_child(puff)
	await process_frame

	# A light prop in front of the muzzle moves.
	var leaf := WindProp.new()
	leaf.name = "SuiteLeaf"
	leaf.kind = WindProp.LEAF
	leaf.weight = 0.9
	leaf.position = Vector3(0, 0, -2.0)
	root.add_child(leaf)
	# A stone post: weight 0 means no gust this game can make moves it.
	var stone := WindProp.new()
	stone.name = "SuiteStone"
	stone.kind = WindProp.LEAF
	stone.weight = 0.0
	stone.position = Vector3(2.0, 0, -2.0)
	root.add_child(stone)
	await process_frame
	_check(leaf.is_in_group("wind_props"), "A wind prop joins the group a blast reads")
	_check(puff.is_in_group("wind_puff"), "The puff node is in its own group")

	# A light prop.
	var moved := puff.blast(Vector3.ZERO, Vector3(0, 0, -1))
	_check(moved >= 1, "A puff moves a light prop (%d moved)" % moved)
	_check(leaf.hits == 1, "The light prop answered the gust once (%d)" % leaf.hits)
	_check(leaf.spin_kick > 0.0, "The light prop actually stirred (%.2f)" % leaf.spin_kick)
	_check(stone.hits == 0, "A prop too heavy for the gust is untouched (%d)" % stone.hits)
	_check(not stone.solved, "A prop too heavy for the gust is not solved")

	# A prop behind the child, outside the near ball, is not reached.
	var behind := WindProp.new()
	behind.name = "SuiteBehind"
	behind.weight = 0.9
	behind.position = Vector3(0, 0, 4.0)
	root.add_child(behind)
	await process_frame
	puff.blast(Vector3.ZERO, Vector3(0, 0, -1))
	_check(behind.hits == 0, "A prop behind the child is outside the cone (%d)" % behind.hits)
	_check(WindPuff.in_reach(Vector3(0, 0, -3.0), Vector3(0, 0, -1)), "A prop 3 m ahead is in the cone")
	_check(not WindPuff.in_reach(Vector3(0, 0, 3.0), Vector3(0, 0, -1)), "A prop 3 m behind is not in the cone")
	_check(not WindPuff.in_reach(Vector3(0, 0, -7.0), Vector3(0, 0, -1)), "A prop past the 6 m reach is not in the cone")
	_check(WindPuff.in_reach(Vector3(0, 0, 1.2), Vector3(0, 0, -1)), "The 1.6 m near ball answers a puff at the feet")

	# A prop with nothing to move still answers, and reports one move only.
	var pinwheel := WindProp.new()
	pinwheel.name = "SuitePinwheel"
	pinwheel.kind = WindProp.PINWHEEL
	pinwheel.weight = 0.95
	pinwheel.position = Vector3(-0.6, 0, -2.2)
	root.add_child(pinwheel)
	await process_frame
	puff.blast(Vector3.ZERO, Vector3(0, 0, -1))
	puff.blast(Vector3.ZERO, Vector3(0, 0, -1))
	_check(pinwheel.solved, "The authored prop is solved by a puff")
	_check(pinwheel.moved_events == 1, "A solved prop never counts a second move (%d)" % pinwheel.moved_events)

	# The lift rule: once per air time, never on the floor, never on the sail.
	_check(Explorer.puff_lift_allowed(true, false, false), "A puff in the air gives a lift")
	_check(not Explorer.puff_lift_allowed(true, true, false), "A second puff in the same air time gives no lift")
	_check(not Explorer.puff_lift_allowed(false, false, false), "A puff on the floor gives no lift")
	_check(not Explorer.puff_lift_allowed(true, false, true), "A puff with the sail open gives no lift")
	_check(Explorer.PUFF_LIFT_SPEED < Explorer.JUMP_SPEED, "The lift is below the jump (%.1f vs %.1f m/s)" % [Explorer.PUFF_LIFT_SPEED, Explorer.JUMP_SPEED])

	# No target at all: the blast returns 0 and leaves the node healthy.
	var empty := WindPuff.new()
	root.add_child(empty)
	await process_frame
	var nothing := empty.blast(Vector3(20, 0, 20), Vector3(0, 0, -1))
	_check(nothing == 0, "A puff with no target moves nothing (%d)" % nothing)
	_check(empty.puffs == 1 and empty.hits == 0, "A puff with no target is counted as a puff and no hit")

	# The sound is shipped, not only wired.
	var sound := AdventureSound.new()
	root.add_child(sound)
	await process_frame
	_check(sound.clips.has("gust"), "The gust clip is in the sound set")
	_check(sound.clips.has("lift"), "The lift clip is in the sound set")
	sound.effect("gust")
	_check(sound.effects.playing, "The gust plays through the effects player")

	# Leave no node behind: a suite log with an ObjectDB leak is a warning this
	# test has no reason to print.
	for node in [leaf, stone, behind, pinwheel, empty, sound, puff]:
		if is_instance_valid(node):
			node.free()
	await process_frame
	print("%d failure(s)" % errors)
	quit(1 if errors else 0)


func _check(ok: bool, message: String) -> void:
	if ok:
		print("PASS: ", message)
	else:
		errors += 1
		print("FAIL: ", message)
