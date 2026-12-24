# Piece 571 guard (L4): the turn pill said "Turn to the <target>" for every
# failed named test, even when the reason was a blocked line of sight or a
# target out of reach. The pill now says the right thing for each cause, and
# the back-turned Sun Arch wording stays exactly as 568 made it.
#   1. Facing the Star Seed, aimed at it: `Click  plant the Star Seed`;
#   2. A big solid wall between the child and the seed: the pill is
#      `↻  Find a clear view of the Star Seed  •  then Click: plant the Star
#      Seed` and a press plants nothing; the named block says "blocked";
#   3. Wall gone: the Click pill is back;
#   4. Back to the seed: the pill is `↻  Turn to the Star Seed  •  then Click:
#      plant the Star Seed`, the block says "turn";
#   5. Out of reach: the block says "far" and the pill table reads
#      `↻  Move closer to the <target>  •  then Click: <action>`; at 6.0 m the
#      plant pill is gone (a pill only shows inside its own reach, so the
#      too-far wording is a table entry, not a live pill);
#   6. The Sun Arch back-turned wording is exactly
#      `↻  Turn to the Sun Arch  •  then Click: place the letter S`.
#
#   qa.ps1 -Out build/qa/571/l4 -Scenario tools/qa/qa_571_l4_block_wording.gd
extends "res://tools/qa/qa_base.gd"

const GROVE_SAVE := "{\"arbor\":0,\"bundles\":{\"dust\":0,\"mote\":0,\"petal\":0},\"collected\":[],\"difficulty\":\"auto\",\"discoveries\":[\"meadow-sunbeam-mossy\",\"meadow-teacup\",\"meadow-first-spark\",\"meadow-sunbeam-trail\",\"meadow-sunbeam-root\"],\"ended\":false,\"gates\":[],\"gifts\":{\"dust\":0,\"mote\":0,\"petal\":0},\"grotto\":false,\"hours\":{},\"lantern_ways\":[],\"learning\":{\"letters\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"memory\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"numbers\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"patterns\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"time\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"words\":{\"attempts\":0,\"firstTry\":0,\"misses\":0}},\"legacy_bonus\":0,\"orbs\":[],\"pages\":{},\"placed\":[],\"profile\":\"normal\",\"quest_items\":[],\"quests\":[],\"return_lights\":[],\"revision\":26,\"shards\":[],\"solved\":[],\"stars\":[],\"story\":[\"opening-lantern-ask\",\"story-open-told\",\"mossy-home\",\"story-grove-arrive\",\"rescue-grove-letter-s\",\"star-shard\"],\"story_pages\":[],\"upgrades\":[],\"version\":1,\"wishes\":0,\"zone\":\"meadow\"}"

var _wall: StaticBody3D

func _initialize() -> void:
	super._initialize()
	var dst := base + "-0.json"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(base).get_base_dir())
	var f := FileAccess.open(ProjectSettings.globalize_path(dst), FileAccess.WRITE)
	f.store_string(GROVE_SAVE)
	f.close()

func _place_at(at: Vector3, yaw: float, pitch: float) -> void:
	explorer.global_position = Vector3(at.x, game.island._ground_at(at.x, at.z) + 0.05, at.z)
	explorer.velocity = Vector3.ZERO
	explorer.third_person = true
	explorer.using_whisk = false
	explorer.rotation.y = yaw
	explorer.look_pitch = pitch
	explorer._apply_view()
	explorer._chase_started = false

func _box_body(size: Vector3, at: Vector3, body_name: String) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = body_name
	body.collision_layer = 1
	body.collision_mask = 0
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	shape.shape = box
	body.add_child(shape)
	game.add_child(body)
	body.global_position = at
	return body

func _child_target(node: Node3D) -> ZapTarget:
	for child in node.get_children():
		if child is ZapTarget:
			return child
	return null

func _zap_hold(seconds: float) -> void:
	_key(KEY_E, true)
	await _seconds(seconds)
	_key(KEY_E, false)
	await _frames(10)

func _scenario() -> void:
	await _skip_cinematic()
	for i in 2400:
		if not is_instance_valid(game.hud) or game.hud.get_node_or_null("FirstViewWarmupVeil") == null:
			break
		await _frames(1)
	await _seconds(0.6)
	_ensure_playing()
	await _frames(8)
	var progress = game.progress
	var hud = game.hud
	var star: Node3D = game.star_reward
	var seed_target: ZapTarget = _child_target(star) if is_instance_valid(star) else null
	_check(is_instance_valid(star) and star.visible and seed_target != null, "L4: the Star Seed reward and its target show at the Star Tree")
	if not is_instance_valid(star) or seed_target == null:
		_allow_early_exit()
		return
	var has_block: bool = explorer.has_method("named_click_block")
	var has_turn: bool = (load("res://world/adventure/island_quest.gd") as Script).get_script_method_list().any(func(m: Dictionary) -> bool: return str(m.get("name", "")) == "turn_pill")
	var seed: Vector3 = star.global_position
	var spot := Vector3(seed.x, 0.0, seed.z + 2.6)
	_place_at(spot, 0.0, -0.10)
	await _frames(6)
	_aim_shot_at(Vector3(seed.x, seed.y + 1.2, seed.z))
	await _frames(14)
	var clear_pill: String = hud.prompt_text
	print("L4 clear pill='%s'" % clear_pill)
	_check(clear_pill.begins_with("Click") and clear_pill.contains("plant the Star Seed"), "L4 clear: facing the seed the pill names the click ('%s')" % clear_pill)
	# 2. A big solid wall between the child and the seed.
	_wall = _box_body(Vector3(4.0, 4.0, 0.4), Vector3(seed.x, seed.y + 1.4, seed.z + 1.2), "QA571Wall")
	await _frames(26)
	var blocked_pill: String = hud.prompt_text
	print("L4 blocked pill='%s' block='%s'" % [blocked_pill, explorer.named_click_block(seed_target, star.position, 3.6) if has_block else "n/a"])
	_check(blocked_pill == "↻  Find a clear view of the Star Seed  •  then Click: plant the Star Seed", "L4 blocked: behind a wall the pill says to find a clear view ('%s')" % blocked_pill)
	_check(not blocked_pill.begins_with("Click") and not blocked_pill.contains("Turn to"), "L4 blocked: the pill does not claim the click and does not say Turn ('%s')" % blocked_pill)
	if has_block and has_turn:
		_check(explorer.named_click_block(seed_target, star.position, 3.6) == "blocked", "L4 blocked: the named block names the cause 'blocked'")
	await _zap_hold(0.5)
	_check(not bool(progress.story.get("star-planted", false)), "L4 blocked: a press through the wall plants nothing")
	if is_instance_valid(_wall):
		_wall.queue_free()
	await _frames(26)
	# 3. Wall gone: the Click pill is back.
	var back_pill: String = hud.prompt_text
	print("L4 clear-again pill='%s'" % back_pill)
	_check(back_pill.begins_with("Click") and back_pill.contains("plant the Star Seed"), "L4 clear again: wall gone the Click pill is back ('%s')" % back_pill)
	# 4. Back to the seed.
	_place_at(spot, PI, -0.10)
	await _frames(24)
	var turn_pill_live: String = hud.prompt_text
	print("L4 turn pill='%s' block='%s'" % [turn_pill_live, explorer.named_click_block(seed_target, star.position, 3.6) if has_block else "n/a"])
	_check(turn_pill_live == "↻  Turn to the Star Seed  •  then Click: plant the Star Seed", "L4 turn: back to the seed the pill asks to turn first with the 568 wording ('%s')" % turn_pill_live)
	if has_block and has_turn:
		_check(explorer.named_click_block(seed_target, star.position, 3.6) == "turn", "L4 turn: the named block names the cause 'turn'")
		_check(explorer.named_click_block(seed_target, star.position, 1.0) == "far", "L4 far: inside the pill reach but outside a 1.0 m reach the block names the cause 'far'")
		var q = load("res://world/adventure/island_quest.gd").new()
		var far_text: String = str(q.call("turn_pill", "far", "the Star Seed", "plant the Star Seed"))
		var turn_arch: String = str(q.call("turn_pill", "turn", "the Sun Arch", "place the letter S"))
		var blocked_arch: String = str(q.call("turn_pill", "blocked", "the Sun Arch", "place the letter S"))
		_check(far_text == "↻  Move closer to the Star Seed  •  then Click: plant the Star Seed", "L4 far: the too-far wording says to move closer ('%s')" % far_text)
		_check(turn_arch == "↻  Turn to the Sun Arch  •  then Click: place the letter S", "L4 arch: the Sun Arch back-turned wording is exactly the 568 text ('%s')" % turn_arch)
		_check(blocked_arch == "↻  Find a clear view of the Sun Arch  •  then Click: place the letter S", "L4 arch: the Sun Arch blocked wording says to find a clear view ('%s')" % blocked_arch)
		q.free()
	# 5. At 6.0 m the plant pill is gone: every Click pill only shows inside its own reach.
	_place_at(Vector3(seed.x, 0.0, seed.z + 6.0), 0.0, -0.10)
	await _frames(24)
	var far_pill: String = hud.prompt_text
	print("L4 far pill='%s'" % far_pill)
	_check(not far_pill.contains("plant the Star Seed"), "L4 far: at 6.0 m the plant pill is gone, so no too-far pill is shown in play ('%s')" % far_pill)
	_complete()
