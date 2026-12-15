extends SceneTree

## 316: the numbers behind the aim fix, measured on the shipped classes and not
## on a copy of them.
##
## For each of the three authored puff uses it builds the real `WindUses` for
## that zone, takes the real aim point and the real target size, and measures how
## far off a child's level look the puff still answers, two ways:
##   before — the 287 rule: the prop's own foot, a point test, 31.5 deg
##   after  — the 316 rule: the part that moves, with its own size opening the
##            cone by `asin(radius / distance)` and never past 54.4 deg
## The child stands 3.8 m from the prop's foot and looks level at it, which is
## the walking pose.
##
## For the six finds it prints the class's three radii and the flat gap at which
## the held hand counts, before and after.
##
##   qa.ps1 -Out build/qa/316/reach -Scenario tools/qa/qa_316_reach.gd

const STAND := 3.8
## 289's recorded walk: she stopped 3.07 m from the Words bird, 27 deg off it,
## and the puff moved nothing. That case is measured here rather than quoted.
const RECORDED_STAND := 3.07
const RECORDED_OFF := 0.4712389
const CHEST := 1.10
const ORIGIN_LEAD := 0.55
const STEP := 0.005

var failures := 0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	for zone: String in ["meadow", "falls", "words"]:
		var uses := WindUses.new()
		uses.name = "Reach316_" + zone
		uses.setup(zone, Vector3.ZERO, Callable(), null)
		root.add_child(uses)
		await process_frame
		var prop: WindProp = uses.authored
		if not is_instance_valid(prop):
			_fail("the %s use builds" % zone)
			continue
		var foot := prop.global_position
		var aim := prop.aim_point()
		var radius: float = prop.aim_radius()
		# The child stands 3.8 m south of the part she is looking at and looks
		# straight at it, level. Both rules are read from that one look: the angle
		# from it to the thing the rule reads, and the angle the rule allows.
		var before := _off_deg(aim, foot, 0.0, STAND, 0.0)
		var after := _off_deg(aim, aim, radius, STAND, 0.0)
		var old_hit := _puff_hits(aim, foot, 0.0, STAND, 0.0)
		var new_hit := _puff_hits(aim, aim, radius, STAND, 0.0)
		var turn := _max_yaw(aim, aim, radius, STAND)
		print("REACH316 use=" + zone + " kind=" + str(prop.kind) + " stand=%.2f" % STAND
			+ " aim_up=%.2f" % (aim.y - foot.y) + " radius=%.2f" % radius
			+ " off_before=%.1f" % before.x + " allow_before=%.1f" % before.y
			+ " hit_before=" + str(old_hit)
			+ " off_after=%.1f" % after.x + " allow_after=%.1f" % after.y
			+ " hit_after=" + str(new_hit) + (" turn_after=%.1f" % turn)
			+ (" reach=%.2f" % WindPuff.REACH))
		_check(new_hit, "%s answers a child looking straight at the part that moves" % zone)
		_check(after.y > before.y, "%s allows a wider angle than it did (%.1f -> %.1f deg)" % [
			zone, before.y, after.y])
		if zone == "words":
			# 289's own walk, on the same class the game runs.
			var rec_old_hit := _puff_hits(aim, foot, 0.0, RECORDED_STAND, RECORDED_OFF)
			var rec_new_hit := _puff_hits(aim, aim, radius, RECORDED_STAND, RECORDED_OFF)
			var rec_old := _off_deg(aim, foot, 0.0, RECORDED_STAND, RECORDED_OFF)
			var rec_new := _off_deg(aim, aim, radius, RECORDED_STAND, RECORDED_OFF)
			print("REACH316 recorded kind=bird stand=%.2f yaw=%.0f off_before=%.1f allow_before=%.1f hit_before=%s off_after=%.1f allow_after=%.1f hit_after=%s" % [
				RECORDED_STAND, rad_to_deg(RECORDED_OFF),
				rec_old.x, rec_old.y, str(rec_old_hit), rec_new.x, rec_new.y, str(rec_new_hit)])
			# 289's miss is not reproduced from geometry alone: from a level look at
			# 3.07 m and 27 deg the 287 rule still reaches the bird's own foot, whose
			# offset from the prop's origin sits on the side the child turned toward.
			# What this piece changes is the envelope, so that is what is checked.
			_check(rec_new.y > rec_old.y, "the bird allows a wider angle at 3.07 m than it did (%.1f -> %.1f deg)" % [
				rec_old.y, rec_new.y])
		uses.queue_free()
		await process_frame

	# The six finds: three radii, and the two numbers that decide a press.
	print("REACH316 secret_prompt=%.2f secret_touch=%.2f secret_notice=%.2f hold=%.2f" % [
		FoundSecret.REACH, FoundSecret.TOUCH, FoundSecret.NOTICE, FoundSecret.HOLD_TIME])
	for spot: Array in [
		["meadow stone", Vector3(16.0, 0.0, -16.0)],
		["market honey drop", Vector3(7.6, 0.0, 11.4)],
		["peaks tin bell", Vector3(-14.0, 0.0, -14.0)],
		["words paper bird", Vector3(18.0, 0.0, 22.0)],
		["cove sea glass", Vector3(14.0, 0.0, 6.0)],
		["falls wind shell", Vector3(24.0, 0.0, 36.2)],
	]:
		print("REACH316 secret=%s at=%s prompt=%.2f touch_before=2.20 touch_after=%.2f" % [
			spot[0], _p(spot[1]), FoundSecret.REACH, FoundSecret.TOUCH])

	_check(FoundSecret.TOUCH > FoundSecret.REACH, "the held hand counts further out than the prompt shows")
	_check(FoundSecret.NOTICE > FoundSecret.TOUCH, "a press that lands short is still noticed")

	# The 287 rule itself is untouched for a point target with no size, which is
	# what the shipped wind puff smoke test reads.
	_check(WindPuff.in_reach(Vector3(0, 0, -3.0), Vector3(0, 0, -1)), "a point 3 m ahead is still in the cone")
	_check(not WindPuff.in_reach(Vector3(0, 0, 3.0), Vector3(0, 0, -1)), "a point behind is still outside it")
	_check(WindPuff.aim_allowance(3.07, 0.55) > WindPuff.HALF_ANGLE, "a sized target opens the cone")
	_check(WindPuff.aim_allowance(1.0, 3.0) <= WindPuff.WIDEST, "no target opens it past the cap")

	print("%d failure(s)" % failures)
	quit(1 if failures else 0)


## How many degrees of yaw the rule tolerates on either side of a level look at
## `stand_at`, for a target read at `test_at` with `radius`.
func _max_yaw(stand_at: Vector3, test_at: Vector3, radius: float, stand_dist: float) -> Vector2:
	var allow := rad_to_deg(WindPuff.aim_allowance(_chest(stand_at, stand_dist).distance_to(test_at), radius))
	var best := 0.0
	for way in [1.0, -1.0]:
		var off := 0.0
		while off < 1.55 and _puff_hits(stand_at, test_at, radius, stand_dist, way * off):
			best = maxf(best, off)
			off += STEP
	return Vector2(allow, rad_to_deg(best))


## The angle from the child's own aim to the target, in degrees, and the angle the
## rule allows at that distance.
func _off_deg(stand_at: Vector3, test_at: Vector3, radius: float, stand_dist: float, yaw: float) -> Vector2:
	var chest := _chest(stand_at, stand_dist)
	var dir := Vector3(-sin(yaw), 0.0, -cos(yaw))
	var origin := chest + dir * ORIGIN_LEAD
	var distance := origin.distance_to(test_at)
	var off := rad_to_deg((test_at - origin).angle_to(dir))
	var allow := rad_to_deg(WindPuff.aim_allowance(distance, radius))
	return Vector2(off, allow)


func _chest(stand_at: Vector3, stand_dist: float) -> Vector3:
	return Vector3(stand_at.x, 0.0, stand_at.z + stand_dist) + Vector3(0, CHEST, 0)


func _puff_hits(stand_at: Vector3, test_at: Vector3, radius: float, stand_dist: float, yaw: float) -> bool:
	var chest := _chest(stand_at, stand_dist)
	var dir := Vector3(-sin(yaw), 0.0, -cos(yaw))
	var origin := chest + dir * ORIGIN_LEAD
	return WindPuff.in_reach(test_at - origin, dir, WindPuff.REACH, WindPuff.HALF_ANGLE, radius)


func _p(at: Vector3) -> String:
	return "(%.2f, %.2f, %.2f)" % [at.x, at.y, at.z]


func _check(ok: bool, message: String) -> void:
	if ok:
		print("PASS: ", message)
	else:
		_fail(message)


func _fail(message: String) -> void:
	failures += 1
	print("FAIL: ", message)
