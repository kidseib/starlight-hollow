class_name WindPuff
extends Node3D

## 287: the leaf gun's second action. A puff is a short cone of moving air in
## front of the child. It damages nothing and it never touches the child.
##
## The cone is measured, not guessed: 6 m of reach and 0.55 rad (about 31 deg)
## either side of the aim, with a 1.6 m ball around the muzzle so a child who
## puffs at her own feet still gets an answer. The test is static so a suite
## check reads the same rule the game runs.
##
## 316 — the aim help. 289 recorded a child who walked up to the Words bird,
## stopped 3.07 m out and 27 deg off it, puffed, and nothing moved. Two things
## made that a miss, and both were the rule, not the child:
##   - the test read the prop's own origin, which stands on the ground, while
##     the puff leaves at chest height, so a ground-level thing cost 20 deg of
##     vertical before the child had aimed at all;
##   - the test was a point test, so a thing was only hit when its exact centre
##     was inside a 31 deg cone.
## 316 fixes both. A target answers from its own `aim_point()` — the part that
## moves, bird or log or pinwheel head — and it carries its own size as a ball,
## so the cone opens by `asin(radius / distance)` and never past `WIDEST`. At
## 3.07 m and 27 deg off the Words bird that is 0.72 rad (41 deg) of room for an
## angle of 0.58 rad (33 deg), so the same puff now moves it. Reach does not
## move: 6 m before and after.
##
## Every prop that a puff can move adds itself to the `wind_props` group and
## answers one of two calls:
##   `puff_blast(origin, dir, reach, half)` — a keeper of many loose props
##       (FunPass) moves its own children and returns how many moved.
##   `puff_hit(dir, strength) -> bool` — one prop returns true when it moved.
## With no prop in the cone the blast returns 0 and nothing else happens.

const REACH := 6.0
const HALF_ANGLE := 0.55
const NEAR_RADIUS := 1.6
const CURL_LIFE := 0.42
## The widest a target's own size may open the aim, in radians (about 54 deg).
## A puff of air has width, so a thing whose edge is inside the cone is hit; the
## cap keeps the puff pointing where the child points, and nothing behind her or
## past her shoulder is ever reached.
const WIDEST := 0.95

## Counters a probe reads instead of a picture.
var puffs := 0
var hits := 0
## 316: how many things the last puff moved, and how many puffs moved nothing.
## The sound and the ring read these, so a hit and a miss do not look alike.
var last_found := 0
var misses := 0
var last_targets: Array[Node] = []
var _curl: CPUParticles3D
var _ring: MeshInstance3D
var _age := CURL_LIFE
var _wide := 1.5


func _ready() -> void:
	add_to_group("wind_puff")
	_build_curl()
	_build_ring()


## The visible curl: a short cone of soft motes and one expanding paper ring,
## both built once and reused, so a puff adds no allocation frame.
func _build_curl() -> void:
	_curl = CPUParticles3D.new()
	_curl.name = "PuffCurl"
	_curl.amount = 26
	_curl.lifetime = 0.42
	_curl.one_shot = true
	_curl.explosiveness = 0.86
	_curl.local_coords = false
	_curl.direction = Vector3(0, 0, -1)
	_curl.spread = 13.0
	_curl.initial_velocity_min = 3.4
	_curl.initial_velocity_max = 5.6
	_curl.gravity = Vector3.ZERO
	_curl.damping_min = 2.0
	_curl.damping_max = 3.4
	_curl.scale_amount_min = 0.35
	_curl.scale_amount_max = 0.95
	_curl.color = Color("#e4f6ff")
	var mote := SphereMesh.new()
	mote.radius = 0.055
	mote.height = 0.11
	mote.radial_segments = 5
	mote.rings = 3
	mote.material = Scenery.material(Color("#eaf9ff"), 1.1)
	_curl.mesh = mote
	_curl.emitting = false
	_curl.visible = false
	add_child(_curl)


func _build_ring() -> void:
	_ring = MeshInstance3D.new()
	_ring.name = "PuffRing"
	var torus := TorusMesh.new()
	torus.inner_radius = 0.26
	torus.outer_radius = 0.34
	torus.rings = 14
	torus.ring_segments = 8
	_ring.mesh = torus
	_ring.material_override = Scenery.material(Color("#d8f4ff"), 1.2)
	_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_ring.visible = false
	add_child(_ring)


## One blast at `origin` along `direction`. Returns how many props moved.
func blast(origin: Vector3, direction: Vector3) -> int:
	puffs += 1
	var dir := direction.normalized()
	if dir.length_squared() < 0.5:
		dir = -global_basis.z
	var found := 0
	last_targets.clear()
	var tree := get_tree()
	if tree != null:
		for node in tree.get_nodes_in_group("wind_props"):
			if not is_instance_valid(node):
				continue
			if node.has_method("puff_blast"):
				found += int(node.puff_blast(origin, dir, REACH, HALF_ANGLE))
			elif node.has_method("puff_hit"):
				# 316: aim at the part that moves, and let its own size widen the
				# cone. A prop that cannot answer (a stone post) still counts as a
				# miss, exactly as before.
				var point: Vector3 = (node as Node3D).global_position
				if node.has_method("aim_point"):
					point = node.aim_point()
				var radius := 0.0
				if node.has_method("aim_radius"):
					radius = float(node.aim_radius())
				if not in_reach(point - origin, dir, REACH, HALF_ANGLE, radius):
					continue
				if bool(node.puff_hit(dir, 1.0)):
					found += 1
					last_targets.append(node)
	hits += found
	last_found = found
	if found == 0:
		misses += 1
	_show(origin, dir, found > 0)
	return found


## How far off the aim a target of `radius` may stand at `distance` and still be
## in the puff: the cone's own half angle, opened by the target's angular size,
## and never past `WIDEST`.
static func aim_allowance(distance: float, radius: float, half := HALF_ANGLE) -> float:
	if radius <= 0.0 or distance <= 0.001:
		return half
	return minf(WIDEST, half + asin(clampf(radius / distance, 0.0, 0.95)))


## The cone rule, shared by the game and the suite. A radius of 0 is 287's own
## point rule, so the shipped smoke test still reads the rule it was written for.
static func in_reach(offset: Vector3, dir: Vector3, reach := REACH, half := HALF_ANGLE, radius := 0.0) -> bool:
	var distance := offset.length()
	if distance <= NEAR_RADIUS:
		return true
	if distance > reach:
		return false
	return offset.normalized().dot(dir.normalized()) >= cos(aim_allowance(distance, radius, half))


func _show(origin: Vector3, dir: Vector3, answered: bool) -> void:
	if is_instance_valid(_curl):
		_curl.global_position = origin
		_curl.global_basis = Basis.looking_at(origin + dir, Vector3.UP)
		_curl.visible = true
		_curl.restart()
		_curl.emitting = true
	if is_instance_valid(_ring):
		_ring.global_position = origin + dir * 0.25
		_ring.global_basis = Basis.looking_at(origin + dir, Vector3.UP)
		_ring.scale = Vector3.ONE * 0.42
		_ring.visible = true
	# 316: a puff that moved something pushes its ring out wide; a puff that
	# moved nothing leaves a small one that closes, so the miss has its own
	# shape and needs no words.
	_wide = 1.5 if answered else 0.55
	_age = 0.0


func _process(delta: float) -> void:
	if _age >= CURL_LIFE:
		return
	_age = minf(CURL_LIFE, _age + delta)
	var k := _age / CURL_LIFE
	if is_instance_valid(_ring):
		_ring.scale = Vector3.ONE * (0.42 + k * _wide)
		if _age >= CURL_LIFE:
			_ring.visible = false
	if is_instance_valid(_curl) and _age >= CURL_LIFE:
		_curl.visible = false
