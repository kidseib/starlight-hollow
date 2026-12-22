# Piece 538 guard: the finished Falls counting wheel no longer swallows aim or
# clicks (D25).
#
# In 11.89 / 537 the counting-wheel quest's own target box (2.2 x 2.2 x 1.3 at
# the wheel stand (0, 18)) stayed on layer 2 after the quest completed, while
# _on_target_zapped returns early when complete. From behind the wheel that dead
# box was the nearest hit on the aim ray toward the sluice handle (1.17 m at
# (-0.6, 19.2)), so the Leafwhisk click silently did nothing.
#
# This probe runs the wheel quest live first (aim and real Leafwhisk clicks pick
# paddle 1 and fit paddles 1-3, so the wheel works normally while running), then
# stands behind the finished wheel, casts the aim ray at the sluice handle and
# requires the finished wheel's box not to be picked, then makes one real
# Leafwhisk click from behind the wheel and requires the crossing to open.
#
#   godot --path godot --audio-driver Dummy --resolution 1200x690 \
#     --rendering-driver d3d12 --script res://tools/qa/qa_538_wheel_done.gd -- <outdir>
extends "res://tools/qa/qa_base.gd"

const SAVE_538 := "{\"arbor\":0,\"bundles\":{\"dust\":0,\"mote\":0,\"petal\":0},\"collected\":[],\"difficulty\":\"auto\",\"discoveries\":[\"meadow-sunbeam-mossy\",\"meadow-teacup\",\"meadow-first-spark\",\"meadow-sunbeam-trail\",\"meadow-sunbeam-root\"],\"ended\":false,\"gates\":[],\"gifts\":{\"dust\":0,\"mote\":0,\"petal\":0},\"grotto\":false,\"hours\":{},\"lantern_ways\":[],\"learning\":{\"letters\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"memory\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"numbers\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"patterns\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"time\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"words\":{\"attempts\":0,\"firstTry\":0,\"misses\":0}},\"legacy_bonus\":0,\"orbs\":[],\"pages\":{},\"placed\":[],\"profile\":\"normal\",\"quest_items\":[\"grove-letter-s\",\"grove-letter-u\",\"grove-letter-n\"],\"quests\":[\"grove-lost-letters\"],\"return_lights\":[],\"revision\":92,\"shards\":[],\"solved\":[],\"stars\":[\"grove\"],\"story\":[\"opening-lantern-ask\",\"story-open-told\",\"mossy-home\",\"story-grove-arrive\",\"rescue-grove-letter-s\",\"rescue-grove-letter-u\",\"rescue-grove-letter-n\",\"star-shard\",\"star-planted\",\"story-falls-arrive\",\"wick-honey\"],\"story_pages\":[],\"upgrades\":[],\"version\":1,\"wishes\":0,\"zone\":\"falls\"}"

const STILL_NAME := "probe-538-sluice-open-behind-wheel"
## Behind-the-wheel standing spots (world XZ, south of the wheel stand at (0, 18)).
const BEHIND_WHEEL := [Vector2(-0.6, 19.2), Vector2(-1.6, 19.8), Vector2(0.6, 19.4), Vector2(-2.0, 20.4)]
## The behind-the-wheel spot the real Leafwhisk click is made from.
const CLICK_SPOT := Vector2(-2.0, 20.4)


func _initialize() -> void:
	super._initialize()
	var dst := base + "-0.json"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(base).get_base_dir())
	var f := FileAccess.open(ProjectSettings.globalize_path(dst), FileAccess.WRITE)
	f.store_string(SAVE_538)
	f.close()


func _travel_to(id: String) -> bool:
	game.progress.zone = id
	game.progress.write()
	game._travel(id)
	for i in 900:
		await _frames(1)
		if is_instance_valid(game.island) and game.island.id == id and not game.travel_queued:
			break
	await _seconds(0.8)
	_ensure_playing()
	await _frames(8)
	return is_instance_valid(game.island) and game.island.id == id


func _first_target(root: Node) -> ZapTarget:
	if root == null or not is_instance_valid(root):
		return null
	for c in root.get_children():
		if c is ZapTarget:
			return c as ZapTarget
	return null


func _rel(n: Object) -> String:
	var node := n as Node
	if node == null:
		return "none"
	var parts: Array = []
	var cur: Node = node
	for i in 3:
		if cur == null:
			break
		parts.push_front(str(cur.name))
		cur = cur.get_parent()
	return "/".join(parts)


func _stand(at_xz: Vector2, look: Vector3) -> void:
	var y: float = game.island._ground_at(at_xz.x, at_xz.y)
	explorer.global_position = Vector3(at_xz.x, y + 0.05, at_xz.y)
	explorer.velocity = Vector3.ZERO
	explorer.third_person = false
	explorer._apply_view()
	await _frames(6)
	_aim_at(look)
	await _frames(10)


func _whisk(use: bool) -> void:
	if explorer.using_whisk != use:
		await _tap(KEY_Q)
		await _seconds(0.3)
		await _frames(4)


func _press_e(seconds := 0.3) -> void:
	_key(KEY_E, true)
	await _seconds(seconds)
	_key(KEY_E, false)
	await _frames(12)


func _place_aim(point: Vector3, back: float) -> void:
	var y: float = game.island._ground_at(point.x, point.z + back)
	explorer.global_position = Vector3(point.x, y + 0.05, point.z + back)
	explorer.velocity = Vector3.ZERO
	explorer.third_person = false
	explorer._apply_view()
	await _frames(6)
	_aim_at(point)
	await _frames(8)


func _zap(seconds := 0.3) -> void:
	_key(KEY_E, true)
	await _seconds(seconds)
	_key(KEY_E, false)
	await _frames(10)


func _whisk_click(target: ZapTarget, back := 2.6) -> void:
	var p: Vector3 = target.global_position
	await _place_aim(p, back)
	_aim_at(target.global_position)
	await _frames(4)
	await _zap(0.3)


func _scenario() -> void:
	await _skip_cinematic()
	for i in 2400:
		if not is_instance_valid(game.hud) or game.hud.get_node_or_null("FirstViewWarmupVeil") == null:
			break
		await _frames(1)
	await _seconds(0.6)
	_ensure_playing()
	await _frames(8)
	_check(await _travel_to("falls"), "the probe travels into Tallybrook Falls")
	var quest: IslandQuest = game.island.quest
	var sluice = game.island.sluice
	_check(quest != null and quest.kind == "wheel" and not quest.complete, "Falls: the counting-wheel quest is live and unfinished")
	_check(sluice != null and sluice.target != null and not sluice.is_open, "Falls: the sluice handle is built and the gate is closed")
	if quest == null or sluice == null or sluice.target == null:
		_complete()
		return
	var wheel_target: ZapTarget = quest.target_zap
	var handle_target: ZapTarget = sluice.target
	var handle_point: Vector3 = sluice.handle.global_position + Vector3(0, 0.21, 0)
	print("G538 START wheel=%s layer=%d whisk=%s at=%s handle_target=%s" % [_rel(wheel_target), wheel_target.collision_layer, str(wheel_target.has_meta("whisk")), str(wheel_target.global_position.snapped(Vector3(0.01, 0.01, 0.01))), _rel(handle_target)])
	_check(wheel_target.collision_layer == 2, "D25: while the quest runs the wheel target is on clickable layer 2 (layer %d)" % wheel_target.collision_layer)
	_check(wheel_target.has_meta("whisk"), "D25: while the quest runs the wheel target carries the whisk meta")

	# ===== While the quest runs: the wheel still aims, picks up and fits =====
	await _whisk(true)
	_check(explorer.using_whisk, "Falls: Q brings out the Leafwhisk")
	var front := Vector2(wheel_target.global_position.x, wheel_target.global_position.z + 2.8)
	await _stand(front, wheel_target.global_position)
	print("G538 LIVE aim at wheel from %s target=%s hit=%s locked=%s" % [str(front.snapped(Vector2(0.01, 0.01))), _rel(explorer.current_target), _rel(explorer.aim.get_collider()), str(explorer.aim_locked)])
	_check(explorer.current_target == wheel_target, "D25: while the quest runs, aiming at the wheel picks the wheel target (%s)" % _rel(explorer.current_target))
	var p1: ZapTarget = _first_target(quest.item_nodes.get("falls-paddle-one"))
	_check(p1 != null, "Falls: paddle 1 pickup is built")
	if p1 != null:
		await _whisk_click(p1, 2.5)
		_check(quest.carrying == "falls-paddle-one", "D25: while the quest runs, a Leafwhisk click on paddle 1 picks it up (carrying '%s')" % quest.carrying)
		if quest.carrying == "falls-paddle-one":
			await _whisk_click(wheel_target, 2.8)
			_check(quest.placed.has("falls-paddle-one"), "D25: while the quest runs, a Leafwhisk click on the wheel fits paddle 1 (%d placed)" % quest.placed.size())
	_check(wheel_target.collision_layer == 2 and not quest.complete, "D25: the wheel target stays clickable while the quest is unfinished (layer %d, complete %s)" % [wheel_target.collision_layer, str(quest.complete)])
	for id in ["falls-paddle-two", "falls-paddle-three"]:
		quest._take_item(id, false)
		await _frames(4)
		await _whisk_click(wheel_target, 2.8)
	print("G538 DONEQUEST complete=%s placed=%d layer=%d" % [str(quest.complete), quest.placed.size(), wheel_target.collision_layer])
	_check(quest.complete, "D25: three Leafwhisk clicks fit the three paddles and finish the wheel (%d placed, complete %s)" % [quest.placed.size(), str(quest.complete)])
	_check(wheel_target.collision_layer == 0, "D25: when the quest completes the wheel target leaves the clickable layer (layer %d, was 2)" % wheel_target.collision_layer)
	_check(is_instance_valid(quest.target_node) and quest.target_node.visible and is_instance_valid(quest.wheel) and quest.wheel.visible, "D25: the finished wheel stays in the world and visible")
	await _seconds(0.6)

	# ===== Behind the finished wheel: the box is gone from the aim ray =====
	await _whisk(true)
	await _stand(BEHIND_WHEEL[0], wheel_target.global_position)
	print("G538 ATWHEEL at=%s target=%s hit=%s locked=%s" % [str(BEHIND_WHEEL[0]), _rel(explorer.current_target), _rel(explorer.aim.get_collider()), str(explorer.aim_locked)])
	_check(explorer.current_target != wheel_target and explorer.aim.get_collider() != wheel_target, "D25: aiming straight at the finished wheel from behind no longer picks its box (%s)" % _rel(explorer.aim.get_collider()))
	var picked_wheel := 0
	for i in BEHIND_WHEEL.size():
		await _stand(BEHIND_WHEEL[i], handle_point)
		var target: ZapTarget = explorer.current_target
		var hit: Object = explorer.aim.get_collider()
		if target == wheel_target or hit == wheel_target:
			picked_wheel += 1
		print("G538 BEHIND spot=%d at=%s target=%s hit=%s locked=%s point=%s dist=%.2f" % [i, str(BEHIND_WHEEL[i]), _rel(target), _rel(hit), str(explorer.aim_locked), str(explorer.aim.get_collision_point().snapped(Vector3(0.01, 0.01, 0.01))), explorer.camera.global_position.distance_to(explorer.aim.get_collision_point())])
		_check(target != wheel_target and hit != wheel_target, "D25: from behind the finished wheel at %s the aim ray on the handle does not pick the finished wheel (%s)" % [str(BEHIND_WHEEL[i]), _rel(hit)])
	_check(picked_wheel == 0, "D25: the finished wheel's box is picked from none of the %d behind-wheel spots (%d picked it)" % [BEHIND_WHEEL.size(), picked_wheel])

	# ===== One real Leafwhisk click from behind the wheel does something =====
	await _stand(CLICK_SPOT, handle_point)
	_aim_at(handle_point)
	await _frames(6)
	print("G538 CLICK before at=%s target=%s locked=%s is_open=%s" % [str(CLICK_SPOT), _rel(explorer.current_target), str(explorer.aim_locked), str(sluice.is_open)])
	_check(explorer.current_target == handle_target, "D25: the behind-wheel click spot %s aims at the sluice handle (%s)" % [str(CLICK_SPOT), _rel(explorer.current_target)])
	await _press_e(0.3)
	await _seconds(0.5)
	await _frames(6)
	await _capture(STILL_NAME)
	print("G538 CLICK after is_open=%s gate=%s blocker_layer=%d" % [str(sluice.is_open), str(game.progress.gates.has("falls-mill-sluice")), sluice.gate_blocker.collision_layer])
	_check(sluice.is_open, "D25: a Leafwhisk click from behind the finished wheel opens the sluice (is_open %s)" % str(sluice.is_open))
	_check(game.progress.gates.has("falls-mill-sluice"), "D25: the open gate is saved (falls-mill-sluice)")
	_check(sluice.gate_blocker.collision_layer == 0, "D25: the crossing blocker is gone after the click (layer %d)" % sluice.gate_blocker.collision_layer)

	print("G538 DONE checks=%d failures=%d" % [checks, errors])
	_complete()
