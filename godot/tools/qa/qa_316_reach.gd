extends SceneTree

## 318: the numbers behind the aim rule, measured on the shipped classes and not
## on a copy of them. This is 316's probe, fixed: 316 printed a `Vector2` with
## `%.1f` at line 58, so three engine ERROR lines appeared and every `turn_after`
## came out as the literal `%.1f`. The turn figures in the 316 record were never
## in its log. They are measured here.
##
## For each of the three authored puff uses it builds the real `WindUses` for
## that zone, takes the real aim point and the real target size, and measures the
## rule at three stands: 2 m, 4 m and 6 m from the part the child looks at.
## At each stand it prints
##   allow_before / allow_after — the half angle each rule allows at the muzzle
##   turn_before / turn_after   — how far the child may turn off a look **at the
##                                aim point** and still be answered
##   near                       — true when the muzzle is inside the 1.6 m ball,
##                                which answers any look at all
## before is 287's rule: the prop's own foot, a point test, 31.5 deg.
## after is 318's rule: the part that moves, its own size opening the cone by
## `asin(radius / distance)`, and a ceiling that falls with distance.
##
## The turn is measured from a look at the aim point, not from a level look: a
## level look at 2 m from the pinwheel head is already 40 deg below it, so a
## level-look measure counts pitch as if it were a careless aim.
##
## It also measures 289's recorded walk (a level look, as 289 measured it) and
## prints the six finds' radii.
##
##   qa.ps1 -Out build/qa/318/reach -Scenario tools/qa/qa_316_reach.gd

const STANDS := [2.0, 4.0, 6.0]
## 289's recorded walk: she stopped 3.07 m from the Words bird, 27 deg off it,
## and the puff moved nothing. That case is measured here rather than quoted.
const RECORDED_STAND := 3.07
const RECORDED_OFF := 0.4712389
## 316's own stand, and the look the audit says the Falls log still answered.
const LEGACY_STAND := 3.8
const LEGACY_OFF := 44.4
## A careless look and a careful one, in degrees off the aim point.
const CARELESS := 36.0
const CAREFUL := 20.0
const CHEST := 1.10
const ORIGIN_LEAD := 0.55
const STEP := 0.005

var failures := 0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	print("REACH318 rule half=%.2f near=%.2f wide=%.2f fall=%.2f reach=%.2f near_ball=%.2f" % [
		WindPuff.HALF_ANGLE, WindPuff.AIM_NEAR, WindPuff.AIM_WIDE, WindPuff.AIM_FALL,
		WindPuff.REACH, WindPuff.NEAR_RADIUS])
	for zone: String in ["meadow", "falls", "words"]:
		var uses := WindUses.new()
		uses.name = "Reach318_" + zone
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
		for stand: float in STANDS:
			var chest := _chest(aim, stand)
			var base := (aim - chest).normalized()
			var gap := (chest + base * ORIGIN_LEAD).distance_to(aim)
			var near := gap <= WindPuff.NEAR_RADIUS
			var allow_before := rad_to_deg(WindPuff.HALF_ANGLE)
			var allow_after := rad_to_deg(WindPuff.aim_allowance(gap, radius))
			var turn_before := _max_yaw(aim, foot, 0.0, stand)
			var turn_after := _max_yaw(aim, aim, radius, stand)
			print("REACH318 use=" + zone + " kind=" + str(prop.kind)
				+ " radius=%.2f" % radius + " aim_up=%.2f" % (aim.y - foot.y)
				+ " stand=%.2f" % stand + " muzzle=%.2f" % gap + " near=" + str(near)
				+ " allow_before=%.1f" % allow_before + " allow_after=%.1f" % allow_after
				+ " turn_before=%.1f" % turn_before + " turn_after=%.1f" % turn_after)
			_check(_hits(chest, base, 0.0, aim, radius),
				"%s answers a look straight at the part that moves from %.0f m" % [zone, stand])
			_check(_hits(chest, base, deg_to_rad(CAREFUL), aim, radius),
				"%s answers a look %.0f deg off the part from %.0f m" % [zone, CAREFUL, stand])
			if stand >= 4.0:
				_check(not _hits(chest, base, deg_to_rad(CARELESS), aim, radius),
					"%s misses a look %.0f deg off the part from %.0f m" % [zone, CARELESS, stand])
				_check(not _hits(chest, base, deg_to_rad(LEGACY_OFF), aim, radius),
					"%s misses the look %.1f deg off that 316 answered from %.0f m" % [zone, LEGACY_OFF, stand])
		# 289's own walk, on the same class the game runs, with 289's own reading:
		# a level look, 27 deg of yaw, measured to the prop's foot for the old rule
		# and to the part that moves for the new one.
		var rec_old_hit := _puff_hits(aim, foot, 0.0, RECORDED_STAND, RECORDED_OFF)
		var rec_new_hit := _puff_hits(aim, aim, radius, RECORDED_STAND, RECORDED_OFF)
		var rec_old := _off_deg(aim, foot, 0.0, RECORDED_STAND, RECORDED_OFF)
		var rec_new := _off_deg(aim, aim, radius, RECORDED_STAND, RECORDED_OFF)
		print("REACH318 recorded kind=" + str(prop.kind) + " stand=%.2f" % RECORDED_STAND
			+ " yaw=%.0f" % rad_to_deg(RECORDED_OFF)
			+ " off_before=%.1f" % rec_old.x + " allow_before=%.1f" % rec_old.y
			+ " hit_before=" + str(rec_old_hit)
			+ " off_after=%.1f" % rec_new.x + " allow_after=%.1f" % rec_new.y
			+ " hit_after=" + str(rec_new_hit))
		if zone == "words":
			_check(rec_new_hit, "the bird still answers 289's own walk (3.07 m, 27 deg off)")
		uses.queue_free()
		await process_frame

	# The six finds: three radii, and the two numbers that decide a press.
	print("REACH318 secret_prompt=%.2f secret_touch=%.2f secret_notice=%.2f hold=%.2f" % [
		FoundSecret.REACH, FoundSecret.TOUCH, FoundSecret.NOTICE, FoundSecret.HOLD_TIME])
	for spot: Array in [
		["meadow stone", Vector3(16.0, 0.0, -16.0)],
		["market honey drop", Vector3(7.6, 0.0, 11.4)],
		["peaks tin bell", Vector3(-14.0, 0.0, -14.0)],
		["words paper bird", Vector3(18.0, 0.0, 22.0)],
		["cove sea glass", Vector3(14.0, 0.0, 6.0)],
		["falls wind shell", Vector3(24.0, 0.0, 36.2)],
	]:
		print("REACH318 secret=%s at=%s prompt=%.2f touch_before=2.20 touch_after=%.2f notice=%.2f" % [
			spot[0], _p(spot[1]), FoundSecret.REACH, FoundSecret.TOUCH, FoundSecret.NOTICE])

	_check(FoundSecret.REACH == 2.2, "the find prompt is still 2.2 m")
	_check(FoundSecret.TOUCH > FoundSecret.REACH, "the held hand counts further out than the prompt shows")
	_check(is_equal_approx(FoundSecret.NOTICE, 2.9), "the press notice is 2.9 m, not 316's 3.2 m")
	_check(FoundSecret.NOTICE > FoundSecret.TOUCH, "a press that lands short is still noticed")

	# The 287 rule itself is untouched for a point target with no size, which is
	# what the shipped wind puff smoke test reads.
	_check(WindPuff.in_reach(Vector3(0, 0, -3.0), Vector3(0, 0, -1)), "a point 3 m ahead is still in the cone")
	_check(not WindPuff.in_reach(Vector3(0, 0, 3.0), Vector3(0, 0, -1)), "a point behind is still outside it")
	_check(not WindPuff.in_reach(Vector3(0, 0, -7.0), Vector3(0, 0, -1)), "a point past 6 m is still outside it")
	_check(is_equal_approx(WindPuff.aim_allowance(3.07, 0.55), WindPuff.aim_ceiling(3.07)),
		"a sized target still opens the cone up close")
	_check(is_equal_approx(WindPuff.aim_allowance(6.0, 1.15), WindPuff.HALF_ANGLE),
		"at 6 m the cone is exactly 287's 31.5 deg")
	_check(WindPuff.aim_allowance(1.0, 3.0) <= WindPuff.AIM_WIDE, "no target opens it past the near ceiling")
	_check(WindPuff.aim_ceiling(9.0) == WindPuff.HALF_ANGLE, "the ceiling never falls below the cone")

	print("%d failure(s)" % failures)
	quit(1 if failures else 0)


## How far, in degrees, the child may turn off a look at `aim` and still be
## answered for a target read at `test_at` with `radius`.
func _max_yaw(aim: Vector3, test_at: Vector3, radius: float, stand_dist: float) -> float:
	var chest := _chest(aim, stand_dist)
	var base := (aim - chest).normalized()
	var best := 0.0
	for way in [1.0, -1.0]:
		var off := 0.0
		while off < 1.55 and _hits(chest, base, way * off, test_at, radius):
			best = maxf(best, off)
			off += STEP
	return rad_to_deg(best)


## One puff from `chest`, looking along `base` turned by `yaw`, against `test_at`.
func _hits(chest: Vector3, base: Vector3, yaw: float, test_at: Vector3, radius: float) -> bool:
	var dir := base.rotated(Vector3.UP, yaw)
	var origin := chest + dir * ORIGIN_LEAD
	return WindPuff.in_reach(test_at - origin, dir, WindPuff.REACH, WindPuff.HALF_ANGLE, radius)


## The angle from a level look to the target, in degrees, and the angle the rule
## allows at that distance. This is 289's own reading: a level look, yawed.
func _off_deg(stand_at: Vector3, test_at: Vector3, radius: float, stand_dist: float, yaw: float) -> Vector2:
	var chest := _chest(stand_at, stand_dist)
	var dir := Vector3(-sin(yaw), 0.0, -cos(yaw))
	var origin := chest + dir * ORIGIN_LEAD
	var distance := origin.distance_to(test_at)
	var off := rad_to_deg((test_at - origin).angle_to(dir))
	var allow := rad_to_deg(WindPuff.aim_allowance(distance, radius))
	return Vector2(off, allow)


func _chest(stand_at: Vector3, stand_dist: float) -> Vector3:
	return Vector3(stand_at.x, CHEST, stand_at.z + stand_dist)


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
