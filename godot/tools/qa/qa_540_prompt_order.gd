# Piece 540 guard: the prompt names the thing under the reticle at the Falls
# counting wheel (D26).
#
# In 11.90 (539 hand walk) the child stood at the wheel's east side, inside the
# sluice's 3.4 m prompt range, with the reticle on the counting wheel and a
# paddle in hand. The pill read `Repair the wheel to move this handle` (the
# sluice's locked line) while the click still fitted the paddle. Cause:
# meadow.gd `_update_prompt()` asked `island.sluice.prompt()` before
# `island.quest.nearby_prompt()`, and the wheel stand (0, 18) and the sluice
# (3.7, 16.7) are only 3.9 m apart.
#
# This probe stands at spots that are inside BOTH ranges, aims the real reticle
# at the counting wheel, and requires the pill to show the wheel's line and not
# the sluice's text. It also checks that with the reticle on the sluice handle
# the sluice still keeps its own line, and that a real Leafwhisk click on the
# wheel from the near-sluice spot still fits the paddle.
#
#   godot --path godot --audio-driver Dummy --resolution 1200x690 \
#     --rendering-driver d3d12 --script res://tools/qa/qa_540_prompt_order.gd -- <outdir>
# Fixture: Falls, counting-wheel quest live, no paddles placed, sluice shut.
extends "res://tools/qa/qa_base.gd"

const SAVE_540 := "{\"arbor\":0,\"bundles\":{\"dust\":0,\"mote\":0,\"petal\":0},\"collected\":[],\"difficulty\":\"auto\",\"discoveries\":[\"meadow-sunbeam-mossy\",\"meadow-teacup\",\"meadow-first-spark\",\"meadow-sunbeam-trail\",\"meadow-sunbeam-root\"],\"ended\":false,\"gates\":[],\"gifts\":{\"dust\":0,\"mote\":0,\"petal\":0},\"grotto\":false,\"hours\":{},\"lantern_ways\":[],\"learning\":{\"letters\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"memory\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"numbers\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"patterns\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"time\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"words\":{\"attempts\":0,\"firstTry\":0,\"misses\":0}},\"legacy_bonus\":0,\"orbs\":[],\"pages\":{},\"placed\":[],\"profile\":\"normal\",\"quest_items\":[\"grove-letter-s\",\"grove-letter-u\",\"grove-letter-n\"],\"quests\":[\"grove-lost-letters\"],\"return_lights\":[],\"revision\":92,\"shards\":[],\"solved\":[],\"stars\":[\"grove\"],\"story\":[\"opening-lantern-ask\",\"story-open-told\",\"mossy-home\",\"story-grove-arrive\",\"rescue-grove-letter-s\",\"rescue-grove-letter-u\",\"rescue-grove-letter-n\",\"star-shard\",\"star-planted\",\"story-falls-arrive\",\"wick-honey\"],\"story_pages\":[],\"upgrades\":[],\"version\":1,\"wishes\":0,\"zone\":\"falls\"}"

const SLUICE_LOCKED := "Repair the wheel to move this handle"
const SLUICE_OPEN_PROMPT := "Pull the sluice handle"
const STILL_NAME := "probe-540-wheel-prompt"
## Spots inside BOTH the sluice's 3.4 m range and the wheel's 5 m range
## (world XZ). (4.44, 19.19) is the 539 hand-walk spot where D26 was seen.
const BOTH_SPOTS := [Vector2(4.44, 19.19), Vector2(3.2, 18.6), Vector2(2.8, 17.9)]
## Wheel-side spot where the reticle on the sluice handle keeps the sluice line.
const HANDLE_SPOT := Vector2(2.45, 16.87)


func _initialize() -> void:
	super._initialize()
	var dst := base + "-0.json"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(base).get_base_dir())
	var f := FileAccess.open(ProjectSettings.globalize_path(dst), FileAccess.WRITE)
	f.store_string(SAVE_540)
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


func boot_with_play() -> bool:
	# This probe presses Play itself and waits for the hand-over to finish, so a
	# slow first warm-up on a fresh data root cannot time out the title check.
	return false


func _scenario() -> void:
	await _frames(6)
	_check(game.hud.start_card.visible, "the title card is up at the start")
	var button: Button = game.hud.enter_button
	if is_instance_valid(button):
		await _frames(3)
		await _click(button.get_global_rect().get_center())
		for i in 90:
			if not game.hud.start_card.visible:
				break
			await _frames(1)
		if game.hud.start_card.visible:
			print("QA: Play button signal fallback")
			button.pressed.emit()
	for i in 3600:
		if not game.hud.start_card.visible and not game.travel_queued:
			break
		await _frames(1)
	_check(not game.hud.start_card.visible, "Play leaves the title screen (waited through the hand-over)")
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
	if quest == null or sluice == null or sluice.target == null or quest.target_zap == null:
		_complete()
		return
	var wheel_target: ZapTarget = quest.target_zap
	var handle_target: ZapTarget = sluice.target
	var handle_point: Vector3 = sluice.handle.global_position + Vector3(0, 0.21, 0)
	print("G540 START wheel=%s at=%s sluice=%s" % [_rel(wheel_target), str(wheel_target.global_position.snapped(Vector3(0.01, 0.01, 0.01))), str(sluice.global_position.snapped(Vector3(0.01, 0.01, 0.01)))])

	# Pick up paddle 1 with a real Leafwhisk click so a paddle is in hand (the
	# 539 hand case: the pill was wrong while a click fitted the paddle).
	await _whisk(true)
	_check(explorer.using_whisk, "Falls: Q brings out the Leafwhisk")
	var p1: ZapTarget = _first_target(quest.item_nodes.get("falls-paddle-one"))
	_check(p1 != null, "Falls: paddle 1 pickup is built")
	if p1 != null:
		var p: Vector3 = p1.global_position
		var back := Vector2(p.x, p.z + 2.5)
		await _stand(back, p)
		_aim_at(p)
		await _frames(4)
		await _press_e(0.3)
	_check(quest.carrying == "falls-paddle-one", "Falls: a real Leafwhisk click picks up paddle 1 (carrying '%s')" % quest.carrying)
	var wheel_line: String = "✦  Fit paddle 1 to the wheel"

	# ===== The D26 check: inside both ranges, reticle on the counting wheel =====
	for i in BOTH_SPOTS.size():
		var spot: Vector2 = BOTH_SPOTS[i]
		await _stand(spot, wheel_target.global_position)
		var prompt := str(game.hud.prompt_text)
		var gap_sluice := Vector2(spot.x - sluice.global_position.x, spot.y - sluice.global_position.z).length()
		var gap_wheel := Vector2(spot.x - wheel_target.global_position.x, spot.y - wheel_target.global_position.z).length()
		var conn_near := float(game.island._ground_at(wheel_target.global_position.x, wheel_target.global_position.z))
		var on_wheel: bool = explorer.current_target == wheel_target
		print("G540 SPOT%d at=%s sluice_gap=%.2f wheel_gap=%.2f conn_ground=%.2f target=%s hit=%s prompt='%s'" % [i, str(spot), gap_sluice, gap_wheel, conn_near, _rel(explorer.current_target), _rel(explorer.aim.get_collider()), prompt])
		_check(gap_sluice < 3.4 and gap_wheel < 5.0, "D26 spot %s is inside both the sluice range and the wheel range (%.2f m / %.2f m)" % [str(spot), gap_sluice, gap_wheel])
		_check(on_wheel, "D26 spot %s: aiming at the counting wheel puts the reticle on the wheel target (%s)" % [str(spot), _rel(explorer.current_target)])
		_check(prompt != SLUICE_LOCKED and prompt != SLUICE_OPEN_PROMPT, "D26 spot %s: with the reticle on the wheel the sluice text is NOT shown ('%s')" % [str(spot), prompt])
		_check(prompt == wheel_line, "D26 spot %s: the wheel's own prompt is shown ('%s')" % [str(spot), prompt])
		if i == 0:
			await _capture(STILL_NAME)

	# ===== The click at the near-sluice spot still fits the paddle =====
	var spot0: Vector2 = BOTH_SPOTS[0]
	await _stand(spot0, wheel_target.global_position)
	await _press_e(0.3)
	await _seconds(0.5)
	await _frames(6)
	print("G540 FIT placed=%s carrying='%s' prompt='%s'" % [str(quest.placed.keys()), quest.carrying, str(game.hud.prompt_text)])
	_check(quest.placed.has("falls-paddle-one") and quest.carrying == "", "D26: a real Leafwhisk click on the wheel from the near-sluice spot still fits paddle 1 (%s)" % str(quest.placed.keys()))
	_check(str(game.hud.prompt_text) == "✦  Find paddle 2", "D26: after the fit the pill reads the next wheel step ('%s')" % str(game.hud.prompt_text))

	# ===== The sluice keeps its own line when the reticle is on the handle =====
	await _stand(HANDLE_SPOT, handle_point)
	var handle_prompt := str(game.hud.prompt_text)
	print("G540 HANDLE at=%s target=%s hit=%s prompt='%s'" % [str(HANDLE_SPOT), _rel(explorer.current_target), _rel(explorer.aim.get_collider()), handle_prompt])
	_check(explorer.current_target == handle_target, "D26: from the wheel side aiming at the handle puts the reticle on the sluice target (%s)" % _rel(explorer.current_target))
	_check(handle_prompt == SLUICE_LOCKED, "D26: with the reticle on the sluice handle the sluice's own line still shows ('%s')" % handle_prompt)

	print("G540 DONE checks=%d failures=%d" % [checks, errors])
	_complete()
