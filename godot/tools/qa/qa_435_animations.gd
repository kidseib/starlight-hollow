extends "res://tools/qa/qa_base.gd"

## Piece 435: the child's animation and the held tools.
##
## The son's playtest said the run, jump, glide and the tools in the child's hand
## look broken. This probe measures the faults that were real:
##
## 1. The right arm was frozen in every third-person clip (the `*_hold` twins had
##    0.0 degrees of right-arm motion), so the held arm never ran, jumped or
##    spread with the body.
## 2. Landing from a held glide (sink 1.35 m/s) skipped the landing response
##    because the landing threshold was 2.0 m/s.
## 3. Crouch squashed the held tools with the body (world scale 0.68 x 0.48 x
##    0.62 for the Starbolt) instead of keeping the tool its own size.
## 4. The grab clip (0.267 s) was cut at 0.18 s by the hang timer.
## 5. The third-person bolt started at the hand bone, about 0.4 m from the
##    tool's muzzle.
## 6. The first-person Leafwhisk had no motion at all, and neither view model
##    answered a jump, a fall or a glide; the third-person sail showed in first
##    person with the body hidden.
##
## Run: qa.ps1 -Scenario tools/qa/qa_435_animations.gd

## Limits. The arm limits are lower bounds: the frozen arm read 0.0 deg.
const ARM_RUN_MIN := 25.0
const ARM_JUMP_REACH_MIN := 0.45
const ARM_GLIDE_REACH_MIN := 0.45
const GRIP_MAX := 0.08
const TOOL_SCALE_SKEW_MAX := 1.03
const GRAB_HANG_MIN := 0.25
const MUZZLE_MAX := 0.03
const VIEW_IDLE_MAX := 0.008
const VIEW_MOVE_MIN := 0.02
const VIEW_RUN_MIN := 0.002

var ex


func _scenario() -> void:
	await _skip_cinematic()
	for i in 2400:
		if game.hud.get_node_or_null("FirstViewWarmupVeil") == null:
			break
		await _frames(1)
	ex = game.explorer
	await _settle()
	_check(ex.third_person, "third person is the default view")

	# --- 1. the right arm animates in third person ---
	await _arm_proof()

	# --- grip stays in the palm in every state, both tools ---
	await _grip_proof()

	# --- 2. landing from a held glide plays the land response ---
	await _glide_landing_proof()
	await _jump_landing_guard()

	# --- 3. crouch keeps the tool its own size ---
	await _crouch_proof()

	# --- 5. the bolt starts at the tool's muzzle ---
	await _muzzle_proof()

	# --- 6. first-person view models answer the move; sail stays third person ---
	await _first_person_proof()

	# --- 4. the grab clip plays whole before the pull-up ---
	await _grab_proof()
	_complete()


# --- helpers ---------------------------------------------------------------

func _settle() -> void:
	ex.thumb = Vector2.ZERO
	ex.jump_hold = false
	ex.crouch_finger = -1
	for i in 360:
		await physics_frame
		if ex.is_on_floor() and not ex.gliding and ex.velocity.length() < 0.3 and ex.land_timer <= 0.0 and ex.crouch_blend <= 0.0:
			break
	await _frames(10)

func _wrist_in_chest() -> Basis:
	var sk: Skeleton3D = ex.body_skeleton
	var hand: int = sk.find_bone("hand.R")
	var chest: int = sk.find_bone("chest")
	var hand_b: Basis = (sk.global_transform * sk.get_bone_global_pose(hand)).basis
	var chest_b: Basis = (sk.global_transform * sk.get_bone_global_pose(chest)).basis
	return (chest_b.inverse() * hand_b).orthonormalized()

func _arm_swing(frames: int) -> float:
	var first := _wrist_in_chest()
	var y0 := first.y.normalized()
	var x0 := first.x.normalized()
	var worst := 0.0
	for i in frames:
		await physics_frame
		var rel := _wrist_in_chest()
		worst = maxf(worst, rad_to_deg(y0.angle_to(rel.y.normalized())))
		worst = maxf(worst, rad_to_deg(x0.angle_to(rel.x.normalized())))
	return worst

func _hand_reach() -> float:
	var sk: Skeleton3D = ex.body_skeleton
	var hand: Vector3 = sk.global_transform * sk.get_bone_global_pose(sk.find_bone("hand.R")).origin
	var chest: Vector3 = sk.global_transform * sk.get_bone_global_pose(sk.find_bone("chest")).origin
	return hand.distance_to(chest)


# --- 1. arm ----------------------------------------------------------------

func _arm_proof() -> void:
	await _settle()
	ex.thumb = Vector2(0, -1)
	await _frames(26)
	_check(ex.current_clip == "run", "the run clip plays in third person (%s)" % ex.current_clip)
	var run_swing := await _arm_swing(24)
	print("QA435 run clip=%s playing=%s arm_swing=%.1f deg" % [ex.current_clip, ex.current_playing, run_swing])
	_check(run_swing >= ARM_RUN_MIN, "the held right arm swings with the run (%.1f deg, minimum %.0f)" % [run_swing, ARM_RUN_MIN])
	ex.thumb = Vector2.ZERO
	await _settle()

	# Jump: the right hand reaches up over the head near the push of the clip.
	var jump_reach := 0.0
	ex.pending_jump = true
	ex.jump_hold = true
	for i in 24:
		await physics_frame
		jump_reach = maxf(jump_reach, _hand_reach())
	ex.jump_hold = false
	print("QA435 jump clip=%s reach_max=%.3f m" % [ex.current_clip, jump_reach])
	_check(jump_reach >= ARM_JUMP_REACH_MIN, "the held right arm reaches with the jump (%.3f m from the chest, minimum %.2f)" % [jump_reach, ARM_JUMP_REACH_MIN])
	await _settle()

	# Glide: both arms spread wide, so the tool hand is far from the chest.
	ex.jump_hold = true
	ex.pending_jump = true
	for i in 150:
		await physics_frame
		if ex.gliding:
			break
	await _frames(14)
	var glide_reach := 0.0
	for i in 12:
		await physics_frame
		glide_reach = maxf(glide_reach, _hand_reach())
	print("QA435 glide clip=%s reach_max=%.3f m sail=%s" % [ex.current_clip, glide_reach, str(ex.sail.visible)])
	_check(ex.gliding, "the held jump opens the glide")
	_check(ex.sail.visible, "the sail shows with the body in third person")
	_check(glide_reach >= ARM_GLIDE_REACH_MIN, "the held right arm spreads with the glide (%.3f m from the chest, minimum %.2f)" % [glide_reach, ARM_GLIDE_REACH_MIN])
	ex.jump_hold = false
	await _settle()


# --- grip ------------------------------------------------------------------

func _grip_proof() -> void:
	await _settle()
	var sk: Skeleton3D = ex.body_skeleton
	var hand_bone: int = sk.find_bone("hand.R")
	var worst := 0.0
	for tool: String in ["blaster", "whisk"]:
		ex.using_whisk = tool == "whisk"
		ex._apply_view()
		await _frames(4)
		var prop: Node3D = ex.held_whisk if tool == "whisk" else ex.held_blaster
		var grip: Vector3 = ex.GRIP_TABLE[tool][0]
		for base: String in ["idle", "run", "jump_up", "fall", "land", "glide", "grab", "pull_up", "interact"]:
			var clip: String = ex._clip_for_body(base)
			for sample in 8:
				ex._play_clip_for_test(clip, float(sample) / 8.0)
				await _frames(1)
				var hand: Vector3 = sk.global_transform * sk.get_bone_global_pose(hand_bone).origin
				var gap: float = (prop.global_transform * grip).distance_to(hand)
				worst = maxf(worst, gap)
		ex._back_to_state()
		await _frames(4)
	ex.using_whisk = false
	ex._apply_view()
	ex._back_to_state()
	await _frames(4)
	print("QA435 grip worst=%.4f m over both tools and every state" % worst)
	_check(worst <= GRIP_MAX, "both tools stay in the palm in every clip (%.4f m, maximum %.2f)" % [worst, GRIP_MAX])


# --- 2. landing ------------------------------------------------------------

func _glide_landing_proof() -> void:
	await _settle()
	var landed_before: int = ex.land_rumbles
	var land_events := [0]
	ex.landed.connect(func() -> void: land_events[0] += 1, CONNECT_ONE_SHOT)
	ex.jump_hold = true
	ex.pending_jump = true
	for i in 150:
		await physics_frame
		if ex.gliding:
			break
	_check(ex.gliding, "the glide is open before the landing")
	# Keep the jump held all the way down: this is the normal glide landing.
	for i in 600:
		await physics_frame
		if ex.is_on_floor():
			break
	print("QA435 glide_land clip=%s land_timer=%.2f gliding=%s events=%d" % [
		ex.current_clip, ex.land_timer, str(ex.gliding), land_events[0]])
	_check(ex.is_on_floor(), "the held glide reaches the floor")
	_check(ex.current_clip == "land", "landing with the sail open plays the land clip (%s)" % ex.current_clip)
	_check(ex.land_timer > 0.30, "the landing timer runs after a glide landing (%.2f s)" % ex.land_timer)
	_check(land_events[0] == 1, "a glide landing sends one landed signal (%d)" % land_events[0])
	_check(ex.land_rumbles == landed_before + 1, "a glide landing after a jump rumbles once (%d -> %d)" % [landed_before, ex.land_rumbles])
	ex.jump_hold = false
	await _settle()

func _jump_landing_guard() -> void:
	await _settle()
	var land_events := [0]
	ex.landed.connect(func() -> void: land_events[0] += 1, CONNECT_ONE_SHOT)
	ex.pending_jump = true
	ex.jump_hold = true
	await _frames(4)
	ex.jump_hold = false
	for i in 240:
		await physics_frame
		if ex.is_on_floor() and ex.land_timer > 0.0:
			break
	_check(ex.current_clip == "land" and land_events[0] == 1, "a plain jump still lands on the land clip (%s, %d event)" % [ex.current_clip, land_events[0]])
	await _settle()


# --- 3. crouch -------------------------------------------------------------

func _scale_skew(prop: Node3D) -> float:
	var s: Vector3 = prop.global_transform.basis.get_scale()
	var hi: float = maxf(s.x, maxf(s.y, s.z))
	var lo: float = minf(s.x, minf(s.y, s.z))
	return hi / maxf(lo, 0.0001)

func _crouch_proof() -> void:
	await _settle()
	ex.crouch_finger = 0
	await _frames(26)
	_check(ex.crouching and ex.crouch_blend > 0.9, "the crouch is held (blend %.2f)" % ex.crouch_blend)
	var blaster_skew := _scale_skew(ex.held_blaster)
	var whisk_skew := _scale_skew(ex.held_whisk)
	var blaster_scale: Vector3 = ex.held_blaster.global_transform.basis.get_scale()
	print("QA435 crouch body_scale=%s blaster_scale=%s skew=%.3f whisk_skew=%.3f" % [
		str(ex.body.scale), str(blaster_scale), blaster_skew, whisk_skew])
	_check(ex.body.scale.y < 0.7, "the body still squashes in a crouch (%.2f)" % ex.body.scale.y)
	_check(blaster_skew <= TOOL_SCALE_SKEW_MAX, "crouch keeps the Starbolt its own shape (%.3f, maximum %.2f)" % [blaster_skew, TOOL_SCALE_SKEW_MAX])
	_check(whisk_skew <= TOOL_SCALE_SKEW_MAX, "crouch keeps the Leafwhisk its own shape (%.3f, maximum %.2f)" % [whisk_skew, TOOL_SCALE_SKEW_MAX])
	var sk: Skeleton3D = ex.body_skeleton
	var hand: Vector3 = sk.global_transform * sk.get_bone_global_pose(sk.find_bone("hand.R")).origin
	var gap: float = (ex.held_blaster.global_transform * ex.GRIP_TABLE["blaster"][0]).distance_to(hand)
	print("QA435 crouch blaster_gap=%.4f m" % gap)
	_check(gap <= GRIP_MAX, "the tool stays in the palm while crouched (%.4f m)" % gap)
	ex.crouch_finger = -1
	await _settle()


# --- 5. muzzle -------------------------------------------------------------

func _muzzle_proof() -> void:
	await _settle()
	ex.using_whisk = false
	ex._apply_view()
	await _frames(4)
	var blaster_muzzle: Vector3 = ex.held_blaster.global_transform * Vector3(0.0, 0.005, -0.71)
	var gap_b: float = ex._muzzle_point().distance_to(blaster_muzzle)
	print("QA435 muzzle blaster gap=%.3f m" % gap_b)
	_check(gap_b <= MUZZLE_MAX, "the third-person bolt starts at the Starbolt muzzle (%.3f m off, maximum %.2f)" % [gap_b, MUZZLE_MAX])
	ex.using_whisk = true
	ex._apply_view()
	await _frames(4)
	var whisk_muzzle: Vector3 = ex.held_whisk.global_transform * Vector3(0.0, 0.0, -0.55)
	var gap_w: float = ex._muzzle_point().distance_to(whisk_muzzle)
	print("QA435 muzzle whisk gap=%.3f m" % gap_w)
	_check(gap_w <= MUZZLE_MAX, "the third-person bolt starts at the Leafwhisk brush (%.3f m off, maximum %.2f)" % [gap_w, MUZZLE_MAX])
	ex.using_whisk = false
	ex._apply_view()
	await _frames(4)


# --- 6. first person -------------------------------------------------------

func _view_pos(node: Node3D) -> Vector3:
	return ex.camera.global_transform.affine_inverse() * node.global_position

func _p2p(samples: Array) -> float:
	var lo := Vector3(1e9, 1e9, 1e9)
	var hi := Vector3(-1e9, -1e9, -1e9)
	for s: Vector3 in samples:
		lo = lo.min(s)
		hi = hi.max(s)
	return (hi - lo).length()

func _first_person_proof() -> void:
	await _settle()
	ex.toggle_view()
	await _frames(12)
	_check(not ex.third_person, "the view toggles to first person")
	# idle: only the small breath moves the tool.
	var idle_b: Array = []
	var idle_w: Array = []
	for i in 30:
		await physics_frame
		idle_b.append(_view_pos(ex.blaster))
		idle_w.append(_view_pos(ex.whisk))
	var idle_b_p2p := _p2p(idle_b)
	var idle_w_p2p := _p2p(idle_w)
	print("QA435 fp_idle blaster_p2p=%.4f whisk_p2p=%.4f" % [idle_b_p2p, idle_w_p2p])
	_check(idle_b_p2p <= VIEW_IDLE_MAX, "the first-person Starbolt rests still at idle (%.4f m)" % idle_b_p2p)
	_check(idle_w_p2p <= VIEW_IDLE_MAX, "the first-person Leafwhisk rests still at idle (%.4f m)" % idle_w_p2p)
	# run: the whisk now bobs with the stride like the blaster.
	ex.thumb = Vector2(0, -1)
	await _frames(26)
	var run_b: Array = []
	var run_w: Array = []
	for i in 34:
		await physics_frame
		run_b.append(_view_pos(ex.blaster))
		run_w.append(_view_pos(ex.whisk))
	var run_b_p2p := _p2p(run_b)
	var run_w_p2p := _p2p(run_w)
	print("QA435 fp_run clip=%s blaster_p2p=%.4f whisk_p2p=%.4f" % [ex.current_clip, run_b_p2p, run_w_p2p])
	_check(run_b_p2p >= VIEW_RUN_MIN, "the first-person Starbolt moves with the run (%.4f m, minimum %.3f)" % [run_b_p2p, VIEW_RUN_MIN])
	_check(run_w_p2p >= VIEW_RUN_MIN, "the first-person Leafwhisk moves with the run (%.4f m, minimum %.3f)" % [run_w_p2p, VIEW_RUN_MIN])
	ex.thumb = Vector2.ZERO
	for i in 120:
		await physics_frame
		if ex.is_on_floor() and ex.velocity.length() < 0.1 and ex.land_timer <= 0.0:
			break
	await _frames(10)
	# jump: the view models answer the vertical move.
	var base_b: Vector3 = _view_pos(ex.blaster)
	var base_w: Vector3 = _view_pos(ex.whisk)
	var jump_b := 0.0
	var jump_w := 0.0
	ex.pending_jump = true
	ex.jump_hold = true
	for i in 26:
		await physics_frame
		jump_b = maxf(jump_b, _view_pos(ex.blaster).distance_to(base_b))
		jump_w = maxf(jump_w, _view_pos(ex.whisk).distance_to(base_w))
	print("QA435 fp_jump blaster=%.4f whisk=%.4f" % [jump_b, jump_w])
	_check(jump_b >= VIEW_MOVE_MIN, "the first-person Starbolt answers the jump (%.4f m, minimum %.3f)" % [jump_b, VIEW_MOVE_MIN])
	_check(jump_w >= VIEW_MOVE_MIN, "the first-person Leafwhisk answers the jump (%.4f m, minimum %.3f)" % [jump_w, VIEW_MOVE_MIN])
	# glide: the view models answer the sail, and the third-person sail stays out of first person.
	for i in 150:
		await physics_frame
		if ex.gliding:
			break
	await _frames(14)
	_check(ex.gliding, "the glide opens in first person")
	var glide_b := 0.0
	var glide_w := 0.0
	for i in 12:
		await physics_frame
		glide_b = maxf(glide_b, _view_pos(ex.blaster).distance_to(base_b))
		glide_w = maxf(glide_w, _view_pos(ex.whisk).distance_to(base_w))
	print("QA435 fp_glide blaster=%.4f whisk=%.4f sail=%s" % [glide_b, glide_w, str(ex.sail.visible)])
	_check(glide_b >= VIEW_MOVE_MIN, "the first-person Starbolt answers the glide (%.4f m, minimum %.3f)" % [glide_b, VIEW_MOVE_MIN])
	_check(glide_w >= VIEW_MOVE_MIN, "the first-person Leafwhisk answers the glide (%.4f m, minimum %.3f)" % [glide_w, VIEW_MOVE_MIN])
	_check(not ex.sail.visible, "the held sail stays hidden in first person (%s)" % str(ex.sail.visible))
	ex.jump_hold = false
	# first person keeps the camera muzzle.
	var fp_gap: float = ex._muzzle_point().distance_to(ex.muzzle.global_position)
	_check(fp_gap <= 0.0001, "first person still fires from the camera muzzle (%.4f m)" % fp_gap)
	for i in 300:
		await physics_frame
		if ex.is_on_floor() and ex.land_timer <= 0.0:
			break
	ex.toggle_view()
	await _frames(12)
	_check(ex.third_person, "the view returns to third person")
	await _settle()


# --- 4. grab ---------------------------------------------------------------

func _grab_proof() -> void:
	game._travel("falls")
	await _seconds(2.5)
	await _frames(24)
	for i in 240:
		if ex.active and ex.is_on_floor():
			break
		await physics_frame
	var shelf = game.island.ledge
	_check(shelf != null, "the Falls carries its ledge shelf")
	if shelf == null:
		return
	ex._begin_grab(shelf, 0.0)
	var max_grab_t := 0.0
	var saw_grab := false
	for i in 120:
		await physics_frame
		if ex.current_clip == "grab":
			saw_grab = true
		if ex.grab_state == 2:
			break
		max_grab_t = maxf(max_grab_t, ex.grab_t)
	var grab_len: float = ex.body_player.get_animation("grab").length
	print("QA435 grab saw_grab=%s hang=%.3f s clip=%.3f s state=%d" % [str(saw_grab), max_grab_t, grab_len, ex.grab_state])
	_check(saw_grab, "the grab clip plays at the lip")
	_check(max_grab_t >= GRAB_HANG_MIN, "the hang lasts for the whole grab clip (%.3f s, minimum %.2f)" % [max_grab_t, GRAB_HANG_MIN])
	for i in 180:
		await physics_frame
		if ex.grab_state == 0 and ex.is_on_floor():
			break
	_check(ex.grab_state == 0, "the pull-up finishes on top (state %d)" % ex.grab_state)
	var top: float = shelf.top
	_check(ex.global_position.y > top - 0.4, "the child ends on the ledge top (%.2f vs %.2f)" % [ex.global_position.y, top])
