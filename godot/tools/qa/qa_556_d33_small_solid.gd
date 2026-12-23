# Piece 557 guard (D33): the named-target line of sight ignores only explicitly
# marked small scenery (group "named_small_scenery") and clickable targets
# (ZapTarget), never a plain solid judged by size. Third person, the pill up.
# In front of the Star Seed and in front of the Falls Starberry:
#   1. an unmarked 1.9 m cube blocks the named target and a press does nothing;
#   2. an unmarked 1.0 m cube blocks too (the old size rule ignored it);
#   3. a 1.4 m prop marked with the group is ignored and the press lands
#      (the D29 ornament hooks are marked the same way and are 1.09 m).
#
#   qa.ps1 -Out build/qa/557/d33 -Scenario tools/qa/qa_556_d33_small_solid.gd
# On ff11f24 the unmarked 1.0 m cube and the unmarked 1.9 m cube are ignored
# (the press plants/takes through them); after the 557 fix all checks hold.
extends "res://tools/qa/qa_base.gd"

const GROVE_SAVE := "{\"arbor\":0,\"bundles\":{\"dust\":0,\"mote\":0,\"petal\":0},\"collected\":[],\"difficulty\":\"auto\",\"discoveries\":[\"meadow-sunbeam-mossy\",\"meadow-teacup\",\"meadow-first-spark\",\"meadow-sunbeam-trail\",\"meadow-sunbeam-root\"],\"ended\":false,\"gates\":[],\"gifts\":{\"dust\":0,\"mote\":0,\"petal\":0},\"grotto\":false,\"hours\":{},\"lantern_ways\":[],\"learning\":{\"letters\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"memory\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"numbers\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"patterns\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"time\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"words\":{\"attempts\":0,\"firstTry\":0,\"misses\":0}},\"legacy_bonus\":0,\"orbs\":[],\"pages\":{},\"placed\":[],\"profile\":\"normal\",\"quest_items\":[],\"quests\":[],\"return_lights\":[],\"revision\":26,\"shards\":[],\"solved\":[],\"stars\":[],\"story\":[\"opening-lantern-ask\",\"story-open-told\",\"mossy-home\",\"story-grove-arrive\",\"rescue-grove-letter-s\",\"star-shard\"],\"story_pages\":[],\"upgrades\":[],\"version\":1,\"wishes\":0,\"zone\":\"meadow\"}"


func _initialize() -> void:
	super._initialize()
	var dst := base + "-0.json"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(base).get_base_dir())
	var f := FileAccess.open(ProjectSettings.globalize_path(dst), FileAccess.WRITE)
	f.store_string(GROVE_SAVE)
	f.close()


func _stand(at: Vector3, look: Vector3) -> void:
	explorer.global_position = Vector3(at.x, game.island._ground_at(at.x, at.z) + 0.05, at.z)
	explorer.velocity = Vector3.ZERO
	explorer.third_person = true
	explorer.using_whisk = false
	explorer._apply_view()
	explorer._chase_started = false
	_aim_shot_at(look)


func _box_body(size: Vector3, at: Vector3, body_name: String, marked: bool) -> StaticBody3D:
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
	if marked:
		body.add_to_group("named_small_scenery")
	return body


func _remove(body: StaticBody3D) -> void:
	if is_instance_valid(body):
		body.queue_free()


## Point on the camera-to-target line at the plane z = z_plane (seed test).
func _los_point_z(target_pos: Vector3, z_plane: float) -> Vector3:
	var cam: Vector3 = explorer.camera.global_position
	var t: float = (z_plane - cam.z) / (target_pos.z - cam.z)
	return Vector3(lerp(cam.x, target_pos.x, t), lerp(cam.y, target_pos.y, t), z_plane)


## Point on the camera-to-target line at the plane x = x_plane (berry test).
func _los_point_x(target_pos: Vector3, x_plane: float) -> Vector3:
	var cam: Vector3 = explorer.camera.global_position
	var t: float = (x_plane - cam.x) / (target_pos.x - cam.x)
	return Vector3(x_plane, lerp(cam.y, target_pos.y, t), lerp(cam.z, target_pos.z, t))


func _unlock_falls_fixture() -> void:
	var progress = game.progress
	progress.stars["grove"] = true
	progress.story["star-planted"] = true
	progress.gates["falls-mill-sluice"] = true
	progress.quests["grove-lost-letters"] = true
	progress.quests["falls-wheel-repair"] = true
	for item in ["grove-letter-s", "grove-letter-u", "grove-letter-n",
			"falls-paddle-one", "falls-paddle-two", "falls-paddle-three"]:
		progress.quest_items[item] = true
	game.island.refresh_portals()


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
	var star: Node3D = game.star_reward
	var seed_target: ZapTarget = null
	if is_instance_valid(star):
		for child in star.get_children():
			if child is ZapTarget:
				seed_target = child
	_check(is_instance_valid(star) and star.visible, "D33: the Star Seed reward shows at the Star Tree")
	_check(seed_target != null, "D33: the plant target exists")
	if not is_instance_valid(star) or seed_target == null:
		_allow_early_exit()
		return
	var seed: Vector3 = star.global_position

	# Control: facing the seed at 2.6 m south, reticle on the seed, no blocker.
	_stand(Vector3(0, 0, seed.z + 2.6), Vector3(seed.x, seed.y + 1.2, seed.z))
	await _frames(26)
	print("P556 D33 seed control pill='%s' named_is_seed=%s target_is_seed=%s" % [
		game.hud.prompt_text, str(explorer._named_prompt_target() == seed_target),
		str(explorer.current_target == seed_target)])
	_check(explorer._named_prompt_target() == seed_target and explorer.current_target == seed_target,
		"D33 seed control: facing the seed with no blocker the plant target resolves")
	# Put the blockers on the camera-to-seed line, 0.8 m in front of the seed.
	var seed_spot := _los_point_z(seed_target.global_position, seed.z + 0.8)

	# 1. An unmarked 1.9 m cube 0.8 m in front of the seed blocks it.
	var cube19 := _box_body(Vector3(1.9, 1.9, 1.9), seed_spot, "QA556Cube19", false)
	await _frames(26)
	print("P556 D33 seed cube1.9 hit=%s named=%s target_is_seed=%s" % [
		str(explorer.aim.get_collider().name) if explorer.aim.get_collider() != null else "none",
		str(explorer._named_prompt_target() != null), str(explorer.current_target == seed_target)])
	_check(explorer._named_prompt_target() == null and explorer.current_target != seed_target and explorer.prompt_target != seed_target,
		"D33 seed 1.9 m unmarked cube: the named target does not resolve")
	await _tap(KEY_E)
	await _frames(18)
	_check(not bool(progress.story.get("star-planted", false)) and not progress.stars.has("grove"),
		"D33 seed 1.9 m unmarked cube: one press through the cube plants nothing")
	_remove(cube19)
	await _frames(10)

	# 2. An unmarked 1.0 m cube in the same place blocks too.
	var cube10 := _box_body(Vector3(1.0, 1.0, 1.0), seed_spot, "QA556Cube10", false)
	await _frames(26)
	print("P556 D33 seed cube1.0 hit=%s named=%s target_is_seed=%s" % [
		str(explorer.aim.get_collider().name) if explorer.aim.get_collider() != null else "none",
		str(explorer._named_prompt_target() != null), str(explorer.current_target == seed_target)])
	_check(explorer._named_prompt_target() == null and explorer.current_target != seed_target and explorer.prompt_target != seed_target,
		"D33 seed 1.0 m unmarked cube: the named target does not resolve")
	await _tap(KEY_E)
	await _frames(18)
	_check(not bool(progress.story.get("star-planted", false)) and not progress.stars.has("grove"),
		"D33 seed 1.0 m unmarked cube: one press through the cube plants nothing")
	_remove(cube10)
	await _frames(10)

	# 3. A 1.4 m prop marked as small scenery (the group the ornament hooks
	# carry) is ignored: the named target resolves and one press plants.
	var marked := _box_body(Vector3(1.4, 1.4, 0.4), seed_spot, "QA556MarkedSmall", true)
	await _frames(26)
	print("P556 D33 seed marked1.4 hit=%s named_is_seed=%s target_is_seed=%s" % [
		str(explorer.aim.get_collider().name) if explorer.aim.get_collider() != null else "none",
		str(explorer._named_prompt_target() == seed_target), str(explorer.current_target == seed_target)])
	_check(explorer._named_prompt_target() == seed_target and explorer.current_target == seed_target,
		"D33 seed marked prop: a marked 1.4 m small prop in front does not stop the named seed target")
	await _tap(KEY_E)
	await _frames(24)
	_check(bool(progress.story.get("star-planted", false)) and progress.stars.has("grove"),
		"D33 seed marked prop: one ordinary press plants the Star Seed")
	_remove(marked)
	await _frames(10)

	# Falls Starberry: the same three cases.
	_unlock_falls_fixture()
	game._travel("falls")
	await _seconds(1.6)
	await _frames(14)
	for i in 120:
		if game.island.id == "falls" and is_instance_valid(game.island.berry):
			break
		await physics_frame
	_ensure_playing()
	await _frames(8)
	var island = game.island
	_check(island.id == "falls", "D33 berry: the guard reached the Falls")
	var berry: Node3D = island.berry if is_instance_valid(island) else null
	var berry_target: ZapTarget = null
	if is_instance_valid(berry):
		for child in berry.get_children():
			if child is ZapTarget:
				berry_target = child
	_check(is_instance_valid(berry) and berry_target != null, "D33 berry: the Starberry and its target exist")
	if not is_instance_valid(berry) or berry_target == null:
		_complete()
		return
	var bp: Vector3 = berry.global_position
	_stand(Vector3(bp.x + 3.0, 0, bp.z), Vector3(bp.x, bp.y, bp.z))
	await _frames(26)
	print("P556 D33 berry control pill='%s' named_is_berry=%s target_is_berry=%s" % [
		game.hud.prompt_text, str(explorer._named_prompt_target() == berry_target),
		str(explorer.current_target == berry_target)])
	_check(explorer._named_prompt_target() == berry_target and explorer.current_target == berry_target,
		"D33 berry control: facing the berry with no blocker the berry target resolves")
	await _frames(4)
	bp = berry.global_position
	# Put the blockers on the camera-to-berry line, 0.8 m west of the berry.
	var berry_spot := _los_point_x(berry_target.global_position, bp.x + 0.8)

	# 1. Unmarked 1.9 m cube 0.8 m in front of the berry blocks it.
	var b_cube19 := _box_body(Vector3(1.9, 1.9, 1.9), berry_spot, "QA556BerryCube19", false)
	await _frames(26)
	print("P556 D33 berry cube1.9 hit=%s named=%s target_is_berry=%s" % [
		str(explorer.aim.get_collider().name) if explorer.aim.get_collider() != null else "none",
		str(explorer._named_prompt_target() != null), str(explorer.current_target == berry_target)])
	_check(explorer._named_prompt_target() == null and explorer.current_target != berry_target and explorer.prompt_target != berry_target,
		"D33 berry 1.9 m unmarked cube: the named target does not resolve")
	await _tap(KEY_E)
	await _frames(18)
	_check(is_instance_valid(island.berry) and not progress.stars.has("falls"),
		"D33 berry 1.9 m unmarked cube: one press through the cube takes nothing")
	_remove(b_cube19)
	await _frames(10)

	# 2. Unmarked 1.0 m cube blocks too.
	var b_cube10 := _box_body(Vector3(1.0, 1.0, 1.0), berry_spot, "QA556BerryCube10", false)
	await _frames(26)
	print("P556 D33 berry cube1.0 hit=%s named=%s target_is_berry=%s" % [
		str(explorer.aim.get_collider().name) if explorer.aim.get_collider() != null else "none",
		str(explorer._named_prompt_target() != null), str(explorer.current_target == berry_target)])
	_check(explorer._named_prompt_target() == null and explorer.current_target != berry_target and explorer.prompt_target != berry_target,
		"D33 berry 1.0 m unmarked cube: the named target does not resolve")
	await _tap(KEY_E)
	await _frames(18)
	_check(is_instance_valid(island.berry) and not progress.stars.has("falls"),
		"D33 berry 1.0 m unmarked cube: one press through the cube takes nothing")
	_remove(b_cube10)
	await _frames(10)

	# 3. Marked 1.4 m prop is ignored: the named berry target resolves and one
	# ordinary press takes the Starberry.
	var b_marked := _box_body(Vector3(0.4, 1.4, 1.0), berry_spot, "QA556BerryMarkedSmall", true)
	await _frames(26)
	print("P556 D33 berry marked1.4 hit=%s named_is_berry=%s target_is_berry=%s" % [
		str(explorer.aim.get_collider().name) if explorer.aim.get_collider() != null else "none",
		str(explorer._named_prompt_target() == berry_target), str(explorer.current_target == berry_target)])
	_check(explorer.aim.get_collider() == b_marked, "D33 berry marked prop: the centre ray meets the marked prop first")
	_check(explorer._named_prompt_target() == berry_target and explorer.current_target == berry_target,
		"D33 berry marked prop: a marked 1.4 m small prop in front does not stop the named berry target")
	await _tap(KEY_E)
	await _frames(24)
	_check(not is_instance_valid(island.berry) and progress.stars.has("falls"),
		"D33 berry marked prop: one ordinary press takes the Starberry and earns the Falls star")
	_remove(b_marked)
	_complete()
