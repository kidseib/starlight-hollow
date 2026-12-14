class_name WindPuff
extends Node3D

## 287: the leaf gun's second action. A puff is a short cone of moving air in
## front of the child. It damages nothing and it never touches the child.
##
## The cone is measured, not guessed: 6 m of reach and 0.55 rad (about 31 deg)
## either side of the aim, with a 1.6 m ball around the muzzle so a child who
## puffs at her own feet still gets an answer. A prop is in the cone when its
## centre is inside that shape; the test is static so a suite check reads the
## same rule the game runs.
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

## Counters a probe reads instead of a picture.
var puffs := 0
var hits := 0
var last_targets: Array[Node] = []
var _curl: CPUParticles3D
var _ring: MeshInstance3D
var _age := CURL_LIFE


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
				var offset: Vector3 = (node as Node3D).global_position - origin
				if not in_reach(offset, dir):
					continue
				if bool(node.puff_hit(dir, 1.0)):
					found += 1
					last_targets.append(node)
	hits += found
	_show(origin, dir)
	return found


## The cone rule, shared by the game and the suite.
static func in_reach(offset: Vector3, dir: Vector3, reach := REACH, half := HALF_ANGLE) -> bool:
	var distance := offset.length()
	if distance <= NEAR_RADIUS:
		return true
	if distance > reach:
		return false
	return offset.normalized().dot(dir.normalized()) >= cos(half)


func _show(origin: Vector3, dir: Vector3) -> void:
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
	_age = 0.0


func _process(delta: float) -> void:
	if _age >= CURL_LIFE:
		return
	_age = minf(CURL_LIFE, _age + delta)
	var k := _age / CURL_LIFE
	if is_instance_valid(_ring):
		_ring.scale = Vector3.ONE * (0.42 + k * 1.5)
		if _age >= CURL_LIFE:
			_ring.visible = false
	if is_instance_valid(_curl) and _age >= CURL_LIFE:
		_curl.visible = false
