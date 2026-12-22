# Piece 537 guard: the Falls sluice handle answers from the counting-wheel side
# (D24).
#
# In 11.89 the orange boiler oddity's click box (2.0 x 2.2 x 1.6 at boiler-local
# (0, 0.9, 0)) reached 0.8 m out from the boiler, and the boiler stands 0.3 m
# from the sluice handle. Aiming at the golden handle from the wheel side made
# the aim ray hit the boiler's box first; the boiler has no `whisk` meta, so the
# Leafwhisk swing did nothing while the pill still said `Pull the sluice handle`.
#
# This probe stands at the wheel side, aims the real aim ray at the golden
# handle, and requires the ray to pick the sluice target (not the boiler), then
# makes one real Leafwhisk click from there and requires the crossing to open.
# It also checks the boiler's box wraps the boiler drum (not the sluice) and
# that the boiler still pops from its own front with a stowed click.
#
#   godot --path godot --audio-driver Dummy --resolution 1200x690 \
#     --rendering-driver d3d12 --script res://tools/qa/qa_537_sluice_aim.gd -- <outdir>
# Fixture: the 534 save shape (Falls wheel quest live) with the wheel quest
# complete (three paddles fitted) and the sluice gate still closed.
extends "res://tools/qa/qa_base.gd"

const SAVE_537 := "{\"arbor\":0,\"bundles\":{\"dust\":0,\"mote\":0,\"petal\":0},\"collected\":[],\"difficulty\":\"auto\",\"discoveries\":[\"meadow-sunbeam-mossy\",\"meadow-teacup\",\"meadow-first-spark\",\"meadow-sunbeam-trail\",\"meadow-sunbeam-root\"],\"ended\":false,\"gates\":[],\"gifts\":{\"dust\":0,\"mote\":0,\"petal\":0},\"grotto\":false,\"hours\":{},\"lantern_ways\":[],\"learning\":{\"letters\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"memory\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"numbers\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"patterns\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"time\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"words\":{\"attempts\":0,\"firstTry\":0,\"misses\":0}},\"legacy_bonus\":0,\"orbs\":[],\"pages\":{},\"placed\":[],\"profile\":\"normal\",\"quest_items\":[\"grove-letter-s\",\"grove-letter-u\",\"grove-letter-n\",\"falls-paddle-one\",\"falls-paddle-two\",\"falls-paddle-three\"],\"quests\":[\"grove-lost-letters\",\"falls-wheel-repair\"],\"return_lights\":[],\"revision\":83,\"shards\":[],\"solved\":[],\"stars\":[\"grove\"],\"story\":[\"opening-lantern-ask\",\"story-open-told\",\"mossy-home\",\"story-grove-arrive\",\"rescue-grove-letter-s\",\"rescue-grove-letter-u\",\"rescue-grove-letter-n\",\"star-shard\",\"star-planted\",\"story-falls-arrive\",\"wick-honey\"],\"story_pages\":[],\"upgrades\":[],\"version\":1,\"wishes\":0,\"zone\":\"falls\"}"

const STILL_NAME := "probe-537-sluice-open"
## Standing spots at the counting wheel side (world XZ): beside the counting
## wheel stand at (0, 18), between the wheel and the sluice handle. (-0.9, 17.42)
## is the exact spot where the 536 hand run's Leafwhisk click on the handle did
## nothing (the old boiler box was picked there).
const WHEEL_SIDE := [
	Vector2(-0.9, 17.42), Vector2(-1.5, 17.2), Vector2(0.6, 17.1),
	Vector2(1.0, 17.35), Vector2(-0.4, 17.2),
]
## The wheel-side spot the real Leafwhisk click is made from (536's failure spot).
const CLICK_SPOT := Vector2(-0.9, 17.42)
## Spots behind the completed wheel quest's own target box (printed, not
## asserted: the completed wheel's dead box is a separate finding).
const BEHIND_WHEEL := [Vector2(-0.6, 19.2), Vector2(-1.6, 19.8)]


func _initialize() -> void:
	super._initialize()
	var dst := base + "-0.json"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(base).get_base_dir())
	var f := FileAccess.open(ProjectSettings.globalize_path(dst), FileAccess.WRITE)
	f.store_string(SAVE_537)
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
	var oddities = game.island.oddities
	_check(quest != null and quest.kind == "wheel" and quest.complete, "Falls: the counting-wheel quest is complete (three paddles fitted)")
	_check(sluice != null and sluice.target != null and not sluice.is_open, "Falls: the sluice handle is built and the gate is closed")
	_check(oddities != null and oddities.boiler != null, "Falls: the boiler oddity is built")
	if sluice == null or sluice.target == null or oddities == null or oddities.boiler == null:
		_complete()
		return
	var handle_target: ZapTarget = sluice.target
	var boiler_target: ZapTarget = _first_target(oddities.boiler)
	_check(boiler_target != null and boiler_target != handle_target, "Falls: the boiler has its own zap target, apart from the sluice handle")
	if boiler_target == null:
		_complete()
		return
	var handle_point: Vector3 = sluice.handle.global_position + Vector3(0, 0.21, 0)
	var boiler_point: Vector3 = oddities.boiler.global_position + Vector3(0, 0.7, 0)

	# ===== The boiler's click box wraps the boiler drum, not the sluice =====
	print("G537 PATHS wheel=%s layer=%d at=%s | sluice=%s layer=%d | boiler=%s layer=%d" % [
		_rel(quest.target_zap), quest.target_zap.collision_layer, str(quest.target_zap.global_position.snapped(Vector3(0.01, 0.01, 0.01))),
		_rel(handle_target), handle_target.collision_layer, _rel(boiler_target), boiler_target.collision_layer])
	print("G537 PATHS full wheel=%s sluice=%s boiler=%s" % [str(quest.target_zap.get_path()), str(handle_target.get_path()), str(boiler_target.get_path())])
	var shape: CollisionShape3D = null
	for c in boiler_target.get_children():
		if c is CollisionShape3D:
			shape = c
			break
	_check(shape != null and shape.shape is BoxShape3D, "D24: the boiler target carries a box shape")
	var size := Vector3.ZERO
	if shape != null and shape.shape is BoxShape3D:
		size = (shape.shape as BoxShape3D).size
	var drum_top: float = oddities.boiler.global_position.y + 1.44
	var box_low: float = boiler_target.global_position.y - size.y * 0.5
	var box_high: float = boiler_target.global_position.y + size.y * 0.5
	print("G537 BOX size=(%.2f, %.2f, %.2f) centre=%s low=%.2f high=%.2f drum_top=%.2f boiler=%s handle_target=%s" % [
		size.x, size.y, size.z, str(boiler_target.global_position.snapped(Vector3(0.01, 0.01, 0.01))),
		box_low, box_high, drum_top, str(oddities.boiler.global_position.snapped(Vector3(0.01, 0.01, 0.01))),
		str(handle_target.global_position.snapped(Vector3(0.01, 0.01, 0.01)))])
	_check(size.x > 0.0 and size.x <= 1.3 and size.z > 0.0 and size.z <= 1.35,
		"D24: the boiler's click box hugs the drum in width and depth (%.2f x %.2f x %.2f, was 2.00 x 2.20 x 1.60)" % [size.x, size.y, size.z])
	_check(size.x >= 0.9 and size.z >= 1.1, "D24: the boiler's click box still covers the whole drum and its gauge (%.2f x %.2f x %.2f)" % [size.x, size.y, size.z])
	_check(box_low <= oddities.boiler.global_position.y + 0.05 and box_high >= drum_top,
		"D24: the boiler's click box covers the drum from the ground to the dome top (low %.2f, high %.2f, dome top %.2f)" % [box_low, box_high, drum_top])
	_check(box_high < handle_point.y, "D24: the boiler's click box top now sits below the golden handle the child aims at (box top %.2f, handle %.2f)" % [box_high, handle_point.y])

	# ===== Aim at the handle from the wheel side: the sluice target must win =====
	await _whisk(true)
	_check(explorer.using_whisk, "Falls: Q brings out the Leafwhisk")
	var picked_boiler := 0
	for i in WHEEL_SIDE.size():
		await _stand(WHEEL_SIDE[i], handle_point)
		var hit: Object = explorer.aim.get_collider()
		var target: ZapTarget = explorer.current_target
		var is_handle: bool = target == handle_target
		if target == boiler_target:
			picked_boiler += 1
		print("G537 AIM spot=%d at=%s target=%s hit=%s locked=%s point=%s dist=%.2f" % [i, str(WHEEL_SIDE[i]), _rel(target), _rel(hit), str(explorer.aim_locked), str(explorer.aim.get_collision_point().snapped(Vector3(0.01, 0.01, 0.01))), explorer.camera.global_position.distance_to(explorer.aim.get_collision_point())])
		_check(is_handle, "D24: from wheel-side spot %d %s, the aim ray on the golden handle picks the sluice handle, not the boiler (%s)" % [i, str(WHEEL_SIDE[i]), _rel(target)])
	_check(picked_boiler == 0, "D24: the boiler is not picked from any of the %d wheel-side spots on the handle (%d picked it)" % [WHEEL_SIDE.size(), picked_boiler])

	# Behind the completed wheel the wheel quest's own dead box is still on the
	# aim ray (printed only: a separate finding, not changed in this piece).
	for i in BEHIND_WHEEL.size():
		await _stand(BEHIND_WHEEL[i], handle_point)
		print("G537 NOTE behind-wheel spot %d at=%s target=%s dist=%.2f (completed wheel quest box, not asserted)" % [i, str(BEHIND_WHEEL[i]), _rel(explorer.current_target), explorer.camera.global_position.distance_to(explorer.aim.get_collision_point())])

	# ===== One real Leafwhisk click from the wheel side opens the crossing =====
	await _stand(CLICK_SPOT, handle_point)
	_aim_at(handle_point)
	await _frames(6)
	print("G537 CLICK before target=%s locked=%s is_open=%s" % [_rel(explorer.current_target), str(explorer.aim_locked), str(sluice.is_open)])
	_check(explorer.current_target == handle_target, "D24: the click spot %s aims at the sluice handle" % str(CLICK_SPOT))
	var pops_before: int = oddities.pop_count
	await _press_e(0.3)
	await _seconds(0.5)
	await _frames(6)
	await _capture(STILL_NAME)
	print("G537 CLICK after is_open=%s gate=%s blocker_layer=%d pops=%d->%d" % [
		str(sluice.is_open), str(game.progress.gates.has("falls-mill-sluice")),
		sluice.gate_blocker.collision_layer, pops_before, oddities.pop_count])
	_check(sluice.is_open, "D24: a Leafwhisk click on the handle from the wheel side opens the sluice (is_open %s)" % str(sluice.is_open))
	_check(game.progress.gates.has("falls-mill-sluice"), "D24: the open gate is saved (falls-mill-sluice)")
	_check(sluice.gate_blocker.collision_layer == 0, "D24: the crossing blocker is gone after the click (layer %d)" % sluice.gate_blocker.collision_layer)
	_check(oddities.pop_count == pops_before, "D24: the click did not go to the boiler (pops %d, was %d)" % [oddities.pop_count, pops_before])

	# ===== The boiler still answers from its own front (stowed click) =====
	await _whisk(false)
	_check(not explorer.using_whisk, "Falls: Q stows the Leafwhisk for the boiler click")
	var toward := Vector2(-oddities.boiler.global_position.x, -oddities.boiler.global_position.z)
	if toward.length() < 0.1:
		toward = Vector2(0, -1)
	toward = toward.normalized()
	var front := Vector2(oddities.boiler.global_position.x, oddities.boiler.global_position.z) + toward * 2.4
	await _stand(front, boiler_point)
	print("G537 BOILER at=%s target=%s hit=%s" % [str(front.snapped(Vector2(0.01, 0.01))), _rel(explorer.current_target), _rel(explorer.aim.get_collider())])
	_check(explorer.current_target == boiler_target, "D24: from the boiler's own front the aim ray picks the boiler (%s)" % _rel(explorer.current_target))
	var before: int = oddities.pop_count
	await _press_e(0.3)
	await _seconds(0.4)
	await _frames(6)
	print("G537 BOILER pops=%d->%d" % [before, oddities.pop_count])
	_check(oddities.pop_count > before, "D24: a stowed click on the boiler still pops it (pops %d, was %d)" % [oddities.pop_count, before])

	print("G537 DONE checks=%d failures=%d" % [checks, errors])
	_complete()
