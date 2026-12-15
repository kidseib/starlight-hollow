extends "res://tools/qa/qa_base.gd"

## Piece 321: what "crouch" really is in this tree, and what a crouched child
## and a crouched pickup give at the same distance from the same find/pickup.
##
## This tree has no crouch for the child: no `crouch` input action, no crouch
## state in `Explorer`, no crouch clip in `player.glb`. The one thing that
## crouches is piece 120's fun pickup at the pond bridge, lowered 0.45 m. The
## probe therefore calls that pickup "crouched" and "standing" for the others,
## and simulates a crouched child by holding her 0.45 m lower (the same drop)
## at the same x/z while her own loop keeps running (`CrouchHold`, a physics
## tick after hers that puts her back down).
##
##   A. A `FoundSecret` find (the Meadow rock), at 2.00 m horizontal: prompt,
##      held hand, charge, lamp/ring, lift, reward and pop, standing and lowered.
##   B. The fun-layer pickups at the same horizontal distance: the crouched
##      (lowered) pickup and an ordinary standing pickup. Walk-in pickup at
##      1.25 m and 1.50 m, and the zap hand at 2.00 m. Piece 323 adds an
##      elevated pickup: walk-in at 1.25 m must NOT take it; the aimed zap at
##      2.00 m must. The item's rise in the pop is logged so "still lifts clear
##      of the ground" is a number.
##   C. Two 1280x720 stills: the crouched pickup and the standing pickup.
##
##   <godot> --path godot --resolution 1280x720 --audio-driver Dummy \
##     --qa-no-focus-pause --script res://tools/qa/qa_321_crouch.gd -- <out>

const CROUCH_DROP := 0.45
const FIND_GAP := 2.0
const PICKUP_IN := 1.25
const PICKUP_OUT := 1.50
const ZAP_GAP := 2.0

class CrouchHold:
	extends Node
	var target: Node3D
	var stand_pos := Vector3.ZERO
	var active := false

	func _physics_process(_delta: float) -> void:
		if active and is_instance_valid(target):
			target.global_position = Vector3(stand_pos.x, stand_pos.y - CROUCH_DROP, stand_pos.z)
			if target is CharacterBody3D:
				(target as CharacterBody3D).velocity = Vector3.ZERO

var fun: FunPass
var find: Node3D
var find_home := Vector3.ZERO
var crouched_item := {}
var standing_item := {}
var elevated_item := {}
var hold: CrouchHold


func _scenario() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	await _wait_control()
	_ensure_playing()
	hold = CrouchHold.new()
	hold.name = "ProbeCrouchHold"
	hold.target = explorer
	explorer.get_parent().add_child(hold)
	if game.island.id != "meadow":
		await _go("meadow", true)
	game.progress.story["opening-lantern-ask"] = false
	game.progress.story["star-lantern-lit"] = true
	game.progress.story["star-wick"] = true
	game.progress.write()
	await _seconds(0.4)
	await _pause_quiet()
	await _frames(4)
	_tree_facts()
	fun = game.island.get("fun_pass")
	if not is_instance_valid(fun):
		_check(false, "The Meadow builds its FunPass layer")
		return
	_locate_pickups()
	find = game.find_stone
	if not is_instance_valid(find):
		_check(false, "The Meadow has a find to test")
		return
	find_home = find.position
	print("CROUCH321_FIND_PLACE flag=%s at=%s" % [find.flag, str(find.centre().round())])
	# A. The find: standing first, then the same stand lowered 0.45 m.
	fun.set_process(false)
	var stand := await _find_trial(false)
	await _seconds(0.7)
	_reset_find()
	await _seconds(0.3)
	var low := await _find_trial(true)
	await _seconds(0.7)
	_reset_find()
	fun.set_process(true)
	await _seconds(0.3)
	_find_checks(stand, low)
	# B. The pickups: walk-in at 1.25 m and 1.50 m, and the zap hand at 2.00 m.
	var walk_in: Array = []
	var walk_out: Array = []
	for item: Dictionary in [crouched_item, standing_item]:
		for crouched: bool in [false, true]:
			walk_in.append(await _pickup_trial(item, crouched, "walk", PICKUP_IN))
			await _seconds(0.5)
			walk_out.append(await _pickup_trial(item, crouched, "walk", PICKUP_OUT))
			await _seconds(0.5)
	var zap: Array = []
	for item: Dictionary in [crouched_item, standing_item]:
		for crouched: bool in [false, true]:
			zap.append(await _pickup_trial(item, crouched, "zap", ZAP_GAP))
			await _seconds(0.5)
	# 323: an elevated pickup (base 1.60 m) ignores the 1.25 m walk-in; the
	# aimed zap at 2.00 m still takes it.
	var elevated_walk: Array = []
	for crouched: bool in [false, true]:
		elevated_walk.append(await _pickup_trial(elevated_item, crouched, "walk", PICKUP_IN))
		await _seconds(0.5)
	var elevated_zap: Array = []
	for crouched: bool in [false, true]:
		elevated_zap.append(await _pickup_trial(elevated_item, crouched, "zap", ZAP_GAP))
		await _seconds(0.5)
	_pickup_checks(walk_in, walk_out, zap, elevated_walk, elevated_zap)
	# C. The two stills, 1280x720, from a standing child 2.0 m from the item.
	await _still_item(crouched_item, "321-crouched-pickup")
	await _still_item(standing_item, "321-standing-pickup")
	print("CROUCH321_DONE")


func _tree_facts() -> void:
	var actions: Array = []
	var crouch_actions: Array = []
	for a in InputMap.get_actions():
		var action := String(a)
		if action.begins_with("ui_"):
			continue
		actions.append(action)
		if action.to_lower().contains("crouch"):
			crouch_actions.append(action)
	actions.sort()
	var props: Array = []
	for p in explorer.get_property_list():
		var prop := String(p.get("name", ""))
		if int(p.get("usage", 0)) & PROPERTY_USAGE_SCRIPT_VARIABLE != 0:
			if prop.to_lower().contains("crouch"):
				props.append(prop)
	var clips: Array = []
	var crouch_clips: Array = []
	if is_instance_valid(explorer.body_player):
		for c in explorer.body_player.get_animation_list():
			clips.append(String(c))
			if String(c).to_lower().contains("crouch"):
				crouch_clips.append(String(c))
	clips.sort()
	print("CROUCH321_TREE actions=%d crouch_action=%s crouch_state=%s clips=%d crouch_clip=%s actions_list=%s" % [
		actions.size(), str(not crouch_actions.is_empty()), str(not props.is_empty()),
		clips.size(), str(not crouch_clips.is_empty()), str(actions),
	])
	_check(crouch_actions.is_empty(), "The tree has no crouch input action (%d actions)" % actions.size())
	_check(props.is_empty(), "Explorer has no crouch state")
	_check(crouch_clips.is_empty(), "player.glb has no crouch clip (%d clips)" % clips.size())


func _locate_pickups() -> void:
	var crouched := 0
	var standing := 0
	var elevated := 0
	var other := 0
	var best_standing := 0.0
	var best_elevated := 0.0
	for item: Dictionary in fun.pickups:
		var base: Vector3 = item.base
		var ground := float(fun._ground_at(base.x, base.z))
		var lift := base.y - ground
		if absf(lift - 0.43) < 0.06:
			crouched += 1
			if crouched_item.is_empty():
				crouched_item = item
		elif absf(lift - 0.88) < 0.06:
			standing += 1
			var here := Vector3(base.x, ground, base.z)
			var dir := _flat_dir(here)
			var slope := 0.0
			for step in [-1.5, -0.75, 0.75, 1.5]:
				slope = maxf(slope, absf(float(fun._ground_at(base.x + dir.x * step, base.z + dir.z * step)) - ground))
			if standing_item.is_empty() or slope < best_standing:
				standing_item = item
				best_standing = slope
		elif absf(lift - 1.60) < 0.06:
			elevated += 1
			var here_e := Vector3(base.x, ground, base.z)
			var dir_e := _flat_dir(here_e)
			var slope_e := 0.0
			for step in [-1.5, -0.75, 0.75, 1.5]:
				slope_e = maxf(slope_e, absf(float(fun._ground_at(base.x + dir_e.x * step, base.z + dir_e.z * step)) - ground))
			if elevated_item.is_empty() or slope_e < best_elevated:
				elevated_item = item
				best_elevated = slope_e
		else:
			other += 1
	print("CROUCH321_PICKUPS total=%d crouched=%d standing=%d elevated=%d other=%d" % [fun.pickups.size(), crouched, standing, elevated, other])
	_check(crouched == 1, "One crouched (lowered 0.45 m) pickup exists (%d)" % crouched)
	_check(not crouched_item.is_empty() and not standing_item.is_empty(), "Both a crouched pickup and a standing pickup are found")
	_check(elevated == 8 and not elevated_item.is_empty(), "Eight elevated pickups exist and one is chosen for the 323 check (%d)" % elevated)
	if not crouched_item.is_empty():
		var b: Vector3 = crouched_item.base
		var g := float(fun._ground_at(b.x, b.z))
		print("CROUCH321_ITEM which=crouched node=%s base=%s base_above_ground=%.3f" % [String(crouched_item.node.name), str(b.round()), b.y - g])
	if not standing_item.is_empty():
		var b2: Vector3 = standing_item.base
		var g2 := float(fun._ground_at(b2.x, b2.z))
		print("CROUCH321_ITEM which=standing node=%s base=%s base_above_ground=%.3f" % [String(standing_item.node.name), str(b2.round()), b2.y - g2])
	if not elevated_item.is_empty():
		var b3: Vector3 = elevated_item.base
		var g3 := float(fun._ground_at(b3.x, b3.z))
		print("CROUCH321_ITEM which=elevated node=%s base=%s base_above_ground=%.3f walk_in=%s" % [String(elevated_item.node.name), str(b3.round()), b3.y - g3, str(elevated_item.get("walk_in", false))])


func _find_trial(crouched: bool) -> Dictionary:
	var here: Vector3 = find.centre()
	var away := _approach(here)
	var spot := here + away * FIND_GAP
	var look := here + Vector3(0.0, 0.25, 0.0)
	await _stand_at(spot, look, crouched)
	var pos := explorer.global_position
	var ground := float(GroundProbe.height(game.island, pos.x, pos.z, pos.y - CROUCH_DROP if crouched else pos.y))
	var out := {
		"crouched": crouched,
		"below": ground - pos.y,
		"gap": float(find.flat_gap()),
		"prompt": str(find.prompt_text()),
		"hud": str(game.hud.prompt_text),
		"held": false,
		"zap": false,
	}
	_key(KEY_E, true)
	await _seconds(0.40)
	out["held"] = bool(explorer.zap_held())
	out["hold_mid"] = float(find.hold)
	out["spark_mid"] = find.spark.scale.x if is_instance_valid(find.spark) else 0.0
	out["ring_mid"] = find.ring.scale.x if is_instance_valid(find.ring) else 0.0
	out["lamp_mid"] = find.lamp.light_energy if is_instance_valid(find.lamp) else 0.0
	var frames := 0
	while not bool(find.taken) and frames < 300:
		await physics_frame
		frames += 1
	out["lift_frames"] = frames
	out["taken"] = bool(find.taken)
	out["flag"] = bool(game.progress.story.get(find.flag, false))
	var start_y := find.global_position.y
	var peak := start_y
	for i in 40:
		await physics_frame
		peak = maxf(peak, find.global_position.y)
	_key(KEY_E, false)
	out["pop_rise"] = peak - start_y
	await _seconds(0.3)
	out["gone"] = not bool(find.visible)
	hold.active = false
	await _frames(4)
	print("CROUCH321_FIND child=%s gap=%.3f below_ground=%.3f prompt='%s' hud='%s' held=%s hold_mid=%.2f spark_mid=%.3f ring_mid=%.3f lamp_mid=%.3f taken=%s lift_frames=%d flag=%s pop_rise=%.3f gone=%s" % [
		"crouch" if crouched else "stand", float(out.gap), float(out.below), str(out.prompt), str(out.hud),
		str(out.held), float(out.hold_mid), float(out.spark_mid), float(out.ring_mid), float(out.lamp_mid),
		str(out.taken), int(out.lift_frames), str(out.flag), float(out.pop_rise), str(out.gone),
	])
	return out


func _find_checks(stand: Dictionary, low: Dictionary) -> void:
	_check(absf(float(stand.below)) < 0.08 and float(low.below) > 0.36, "The crouched child really stands 0.45 m lower (stand %.2f above, crouch %.2f below ground)" % [-float(stand.below), float(low.below)])
	_check(absf(float(stand.gap) - float(low.gap)) < 0.01 and absf(float(stand.gap) - FIND_GAP) < 0.02, "Both children stand 2.00 m from the same find (%.3f / %.3f)" % [float(stand.gap), float(low.gap)])
	_check(str(stand.prompt) == str(low.prompt) and str(stand.prompt).contains("Hold"), "The crouched child gets the same find prompt ('%s')" % str(low.prompt))
	_check(str(stand.hud) == str(low.hud) and str(low.hud).contains("Hold"), "The HUD shows the same find prompt to a crouched child ('%s')" % str(low.hud))
	_check(bool(stand.held) and bool(low.held), "The held hand answers for both (stand %s, crouch %s)" % [str(stand.held), str(low.held)])
	_check(absf(float(stand.hold_mid) - float(low.hold_mid)) < 0.05, "The find charges at the same rate (%.2f / %.2f at 0.40 s)" % [float(stand.hold_mid), float(low.hold_mid)])
	_check(absf(float(stand.ring_mid) - float(low.ring_mid)) < 0.01, "The hand and the find move together: same ring scale (%.3f / %.3f)" % [float(stand.ring_mid), float(low.ring_mid)])
	_check(absf(float(stand.spark_mid) - float(low.spark_mid)) < 0.30, "Same spark scale while the hand holds (%.3f / %.3f, breathing +-0.11)" % [float(stand.spark_mid), float(low.spark_mid)])
	_check(bool(stand.taken) and bool(low.taken), "A held hand takes the find standing and crouched (%s / %s)" % [str(stand.taken), str(low.taken)])
	_check(bool(stand.flag) and bool(low.flag), "The same reward flag is saved for both (%s / %s)" % [str(stand.flag), str(low.flag)])
	_check(absi(int(stand.lift_frames) - int(low.lift_frames)) <= 4, "The lift lands at the same time (%d / %d frames after the 0.40 s read)" % [int(stand.lift_frames), int(low.lift_frames)])
	_check(float(stand.pop_rise) >= 0.30 and absf(float(stand.pop_rise) - float(low.pop_rise)) < 0.05, "The find still lifts clear of the ground (rise %.3f / %.3f m)" % [float(stand.pop_rise), float(low.pop_rise)])
	_check(bool(stand.gone) and bool(low.gone), "The find leaves the ground for both (%s / %s)" % [str(stand.gone), str(low.gone)])


func _pickup_trial(item: Dictionary, crouched: bool, route: String, distance: float) -> Dictionary:
	# The pickup test IS FunPass._process, so it is paused while the child is
	# placed and reset, and started again only once she is at the asked distance.
	fun.set_process(false)
	_reset_pickup(item)
	await _seconds(0.2)
	var node: Node3D = item.node
	var base: Vector3 = item.base
	var ground := float(fun._ground_at(base.x, base.z))
	var here := Vector3(base.x, ground, base.z)
	var dir := _flat_dir(here)
	var spot := here + dir * distance
	explorer.global_position = Vector3(spot.x, float(GroundProbe.height(game.island, spot.x, spot.z, ground + 0.5)) + 0.10, spot.z)
	explorer.velocity = Vector3.ZERO
	_ensure_playing()
	_aim_at(base + Vector3(0.0, 0.05, 0.0))
	await _seconds(0.30)
	await _frames(3)
	if crouched:
		hold.stand_pos = explorer.global_position
		hold.active = true
		await _frames(8)
	var stand_y := hold.stand_pos.y if crouched else explorer.global_position.y
	var pos := explorer.global_position
	var gap_flat := Vector2(pos.x - base.x, pos.z - base.z).length()
	var gap_3d := pos.distance_to(base)
	var aimed := false
	if route == "zap":
		_aim_at(node.global_position)
		await _frames(4)
		aimed = explorer.current_target == item.target
	# From here the game's own loop may take the pickup.
	var start_y := node.global_position.y
	fun.set_process(true)
	var interact := 0.0
	if route == "zap":
		_key(KEY_E, true)
		await _frames(2)
		interact = explorer.interact_timer
		await _frames(2)
		_key(KEY_E, false)
	await _frames(8)
	var taken: bool = bool(item.taken)
	var peak := start_y
	if taken:
		for i in 46:
			await physics_frame
			peak = maxf(peak, node.global_position.y)
	await _seconds(0.35)
	var which := "elevated" if item == elevated_item else ("crouched" if item == crouched_item else "standing")
	var out := {
		"which": which, "item_crouched": item == crouched_item, "crouched": crouched, "route": route, "distance": distance,
		"gap_flat": gap_flat, "gap_3d": gap_3d, "aimed": aimed, "interact": interact,
		"taken": taken, "rise": peak - start_y, "hidden": not bool(node.visible),
		"base_above_ground": base.y - ground,
		"child_drop": (stand_y - pos.y) if crouched else 0.0,
	}
	hold.active = false
	await _frames(4)
	print("CROUCH321_PICKUP item=%s child=%s route=%s distance=%.2f base_above_ground=%.3f child_drop=%.3f gap_flat=%.3f gap_3d=%.3f aimed=%s interact=%.2f taken=%s rise=%.3f hidden=%s" % [
		which, "crouch" if crouched else "stand",
		route, distance, float(out.base_above_ground), float(out.child_drop), gap_flat, gap_3d,
		str(aimed), interact, str(taken), float(out.rise), str(out.hidden),
	])
	return out


func _pickup_checks(walk_in: Array, walk_out: Array, zap: Array, elevated_walk: Array = [], elevated_zap: Array = []) -> void:
	for row: Dictionary in walk_in:
		var label := "%s pickup, %s child, walk in at %.2f m" % [
			str(row.which), "crouched" if bool(row.crouched) else "standing", float(row.distance),
		]
		_check(bool(row.taken), "Walk-in pickup works: " + label)
	for row: Dictionary in walk_out:
		_check(not bool(row.taken), "Outside 1.45 m the walk-in pickup does not fire: %s pickup, %s child at %.2f m" % [
			str(row.which), "crouched" if bool(row.crouched) else "standing", float(row.distance),
		])
	for row: Dictionary in zap:
		var which := str(row.which)
		var who := "crouched" if bool(row.crouched) else "standing"
		_check(bool(row.aimed) and bool(row.taken), "The zap hand takes the %s pickup for a %s child at %.2f m (aimed %s, taken %s)" % [which, who, float(row.distance), str(row.aimed), str(row.taken)])
		_check(float(row.rise) >= 0.55, "The %s pickup still lifts clear of the ground for a %s child (rise %.3f m)" % [which, who, float(row.rise)])
		_check(bool(row.hidden), "The %s pickup leaves the ground after the pop for a %s child" % [which, who])
	for row: Dictionary in elevated_walk:
		_check(not bool(row.taken), "The elevated pickup ignores the walk-in: %s child at %.2f m (taken %s)" % [
			"crouched" if bool(row.crouched) else "standing", float(row.distance), str(row.taken),
		])
	for row: Dictionary in elevated_zap:
		var who := "crouched" if bool(row.crouched) else "standing"
		_check(bool(row.aimed) and bool(row.taken), "The aimed zap takes the elevated pickup for a %s child at %.2f m (aimed %s, taken %s)" % [who, float(row.distance), str(row.aimed), str(row.taken)])
		_check(float(row.rise) >= 0.55, "The elevated pickup still lifts clear of the ground for a %s child (rise %.3f m)" % [who, float(row.rise)])
		_check(bool(row.hidden), "The elevated pickup leaves the ground after the pop for a %s child" % who)


func _still_item(item: Dictionary, name: String) -> void:
	_reset_pickup(item)
	await _seconds(0.3)
	var base: Vector3 = item.base
	var ground := float(fun._ground_at(base.x, base.z))
	var here := Vector3(base.x, ground, base.z)
	var dir := _flat_dir(here)
	var spot := here + dir * 2.0
	explorer.global_position = Vector3(spot.x, float(GroundProbe.height(game.island, spot.x, spot.z, ground + 0.5)) + 0.10, spot.z)
	explorer.velocity = Vector3.ZERO
	_ensure_playing()
	_aim_at(base + Vector3(0.0, 0.05, 0.0))
	await _seconds(0.5)
	await _pause_quiet()
	await _capture(name)
	var img := root.get_texture().get_image()
	var gap := Vector2(explorer.global_position.x - base.x, explorer.global_position.z - base.z).length()
	print("CROUCH321_STILL file=%s.png size=%dx%d gap=%.2f child=%s item=%s" % [
		name, img.get_width(), img.get_height(), gap, str(explorer.global_position.round()), str(base.round()),
	])
	_check(img.get_width() == 1280 and img.get_height() == 720, "The %s still is 1280x720 (%dx%d)" % [name, img.get_width(), img.get_height()])


# --- state resets and geography ---------------------------------------------


func _reset_find() -> void:
	if not is_instance_valid(find):
		return
	find.taken = false
	find.hold = 0.0
	find.notice = 0.0
	find.visible = true
	find.scale = Vector3.ONE
	find.position = find_home
	if game.progress.story.has(find.flag):
		game.progress.story.erase(find.flag)
		game.progress.write()


func _reset_pickup(item: Dictionary) -> void:
	var node: Node3D = item.node
	item.taken = false
	node.visible = true
	node.scale = Vector3.ONE
	node.position = item.base
	if is_instance_valid(item.target):
		item.target.collision_layer = 2


## Stand on the ground at a point, or 0.45 m lower (the same drop piece 120
## gives the crouched pickup), with the child's own loop still running, and aim
## at a point.
func _stand_at(spot: Vector3, look: Vector3, crouched := false) -> void:
	var place := spot
	place.y = float(GroundProbe.height(game.island, spot.x, spot.z, spot.y)) + 0.10
	explorer.global_position = place
	explorer.velocity = Vector3.ZERO
	_ensure_playing()
	_aim_at(look)
	await _seconds(0.5)
	await _frames(6)
	if crouched:
		hold.stand_pos = explorer.global_position
		hold.active = true
		await _seconds(0.25)
		await _frames(6)


func _flat_dir(at: Vector3) -> Vector3:
	var best := Vector3(0.0, 0.0, 1.0)
	var best_score := 1.0e9
	for i in 24:
		var angle := TAU * float(i) / 24.0
		var dir := Vector3(cos(angle), 0.0, sin(angle))
		var p := at + dir * 1.5
		var g0 := float(fun._ground_at(p.x - dir.x, p.z - dir.z))
		var g1 := float(fun._ground_at(p.x, p.z))
		var g2 := float(fun._ground_at(p.x + dir.x, p.z + dir.z))
		var score := absf(g1 - at.y) * 2.0 + absf(g2 - g1) + absf(g1 - g0)
		score += Vector2(p.x, p.z).distance_to(Vector2(0.0, 14.0)) * 0.01
		if score < best_score:
			best_score = score
			best = dir
	return best


func _approach(here: Vector3, radius := 5.5) -> Vector3:
	var best := Vector3(0.0, 0.0, 1.0)
	var best_score := 1.0e9
	for i in 24:
		var angle := TAU * float(i) / 24.0
		var dir := Vector3(cos(angle), 0.0, sin(angle))
		var p := here + dir * radius
		var ground := float(GroundProbe.height(game.island, p.x, p.z, here.y))
		var slope := absf(ground - here.y)
		var to_middle := Vector2(p.x, p.z).distance_to(Vector2(0.0, 14.0))
		var score := slope * 3.0 + to_middle * 0.04
		if score < best_score:
			best_score = score
			best = dir
	return best


func _pause_quiet() -> void:
	for i in 400:
		if not game.hud.caption_card.visible:
			return
		await _frames(1)
