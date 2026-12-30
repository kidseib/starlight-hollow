class_name GlideGap
extends Node3D

## Piece 686: the Grove glide gap. A 10.0 m gap at 4.0 m above the ground that
## no plain jump can clear, a long landing terrace across it with a wind lantern
## on it, and a climb of steps beside the take-off ledge. The child holds jump
## while falling to glide across; the lantern lights when it is zapped.
##
## Piece 689a rebuilt the climb and moved the lantern (Max's 689 audit of 686).
## The climb is now four steps at 0.8, 1.6, 2.4 and 3.2 m, 7.0 m deep with
## touching treads, on the ledge's north side, so a tap jump and a held running
## jump both land on the next tread; the numbers are measured in
## docs/qa/689a-glide-fix.md. The take-off ledge was made deeper (TAKE_D 4.2)
## and shifted east so the climb lane clears the Grove lesson-stone rings. The
## lantern stands 6.0 m behind the terrace edge, clear of the 3.99 m landing,
## and its post has a collider.
##
## Local frame: forward across the gap is -Z, the take-off edge is the plane
## local z = TAKE_EDGE_Z, and the climb chain runs along local -X (world +Z)
## on the platform's north side, offset CHAIN_OFFSET to local +Z (east). All
## numbers are local metres; world points come from `to_world()`.

signal rewarded

## Gap between the take-off front edge and the landing front edge. Measured in
## docs/qa/686-wind-glide.md against the plain jump (cannot clear) and the glide
## (clears with room to spare).
const GAP := 10.0
## Height of both platform tops above the ground under the take-off tower.
const TOP := 4.0
const PLATFORM_T := 0.35
const TAKE_W := 2.8
## 689a: the ledge is 4.2 m deep from the take-off edge back (was 2.6 m,
## 1.3 m each side of local z = 0) so the climb lane can sit at CHAIN_OFFSET.
const TAKE_EDGE_Z := -1.3
const TAKE_D := 4.2
## 689a: local z of the climb lane and the landing marks (world x = -16.4).
## The lane at world x in [-17.6, -15.2] clears the grove-b stone at
## (-18.9, 21.95) by 1.3 m and the grove-cat ring by 1.6 m (scan in
## docs/qa/689a/logs/scan_climb.log).
const CHAIN_OFFSET := 1.6
const LAND_W := 3.6
const LAND_D := 7.0
## 689a climb: each step is 0.8 m higher than the last (a tap jump peaks at
## 1.06 m measured, 0.93 m by the constants); the treads are 7.0 m deep and
## touch each other, so a held running jump lands about 2.2 m onto the next
## tread or the ledge and a short tap about 1.7 m onto it.
const STEP_RISE := 0.8
const STEP_W := 2.4
const STEP_D := 7.0
const STEP_GAP := 0.0
const STEPS := 4
## The lantern stands this far behind the landing terrace's front edge. 689a:
## was 4.2 m, 0.21 m past the 3.99 m glide landing; now 6.0 m, 2.01 m clear.
const LAMP_BACK := 6.0
## 689a: the lantern stands this far to the side (local +X, east) of the landing
## line so the bulb is not over the child's hat in the landed still.
const LAMP_SIDE := 1.35

var ground_y := 0.0
var take_top := 0.0
var land_top := 0.0
var take_edge_z := 0.0
var land_edge_z := 0.0
var lantern_target: ZapTarget
var lantern_bulb: MeshInstance3D
var lantern_glow: MeshInstance3D
var lit := false
var _glow_mat: StandardMaterial3D


func setup(at: Vector3, ground: float, dir: Vector3) -> void:
	name = "GroveGlideGap"
	add_to_group("glide_gaps")
	position = Vector3(at.x, ground, at.z)
	var d := Vector3(dir.x, 0.0, dir.z).normalized()
	rotation.y = atan2(-d.x, -d.z)
	ground_y = ground
	take_top = ground + TOP
	land_top = ground + TOP
	take_edge_z = TAKE_EDGE_Z
	land_edge_z = take_edge_z - GAP
	_build()


## World position of a local point (valid once the gap is in the tree).
func to_world(local: Vector3) -> Vector3:
	return global_transform * local


## Middle of the take-off platform's front edge, at standing height.
func take_off_point() -> Vector3:
	return to_world(Vector3(0.0, TOP + 0.06, take_edge_z))


## Middle of the landing terrace, at standing height.
func landing_point() -> Vector3:
	return to_world(Vector3(0.0, TOP + 0.06, land_edge_z - LAND_D * 0.5))


## Distance along the climb chain from the platform's north face, in metres:
## 0 at that face, larger away from the platform (north). The platform top
## itself is at c in [-TAKE_W, 0].
func chain_c(world: Vector3) -> float:
	return -(global_transform.affine_inverse() * world).x - TAKE_W * 0.5


## World point on the chain axis at chain distance c, `lift` above the gap's
## ground.
func chain_point(c: float, lift := 0.0) -> Vector3:
	return to_world(Vector3(-(TAKE_W * 0.5 + c), lift, CHAIN_OFFSET))


## Explorer yaw that faces along the climb (from the ground toward the ledge).
func climb_yaw() -> float:
	return rotation.y - PI * 0.5


## Front edge (the edge nearest the platform) of step k; step 1 is nearest the
## platform (top TOP - STEP_RISE) and step STEPS is lowest.
func _front_edge_c(k: int) -> float:
	return STEP_GAP + float(k - 1) * (STEP_D + STEP_GAP)


func _step_centre_c(k: int) -> float:
	return _front_edge_c(k) + STEP_D * 0.5


## Where the child stands on the ground before the first step.
func approach_point() -> Vector3:
	var c := _front_edge_c(STEPS) + STEP_D + 4.4
	return to_world(Vector3(-(TAKE_W * 0.5 + c), 1.0, CHAIN_OFFSET))


## World points on the chain where a child running up presses jump, from the
## ground to the platform (5 marks). "tap" is a short press (about 0.03 s) and
## "held" a jump held to the apex; both are measured in
## docs/qa/689a-glide-fix.md.
func climb_marks(kind: String) -> Array:
	var back := 1.6 if kind == "tap" else 4.4
	var out: Array = []
	for j in range(STEPS + 1):
		# the ground jump starts a little nearer than the tread jumps (3.4 m)
		var b := back if j > 0 else (1.6 if kind == "tap" else 3.4)
		var edge_c := _front_edge_c(STEPS) + STEP_D if j == 0 else _front_edge_c(STEPS + 1 - j)
		out.append(to_world(Vector3(-(TAKE_W * 0.5 + edge_c + b), 0.0, CHAIN_OFFSET)))
	return out


## The c-interval of each landing surface in climb order: steps STEPS..1, then
## the platform top.
func climb_bands() -> Array:
	var out: Array = []
	for j in range(STEPS):
		var k := STEPS - j
		out.append(Vector2(_front_edge_c(k), _front_edge_c(k) + STEP_D))
	out.append(Vector2(-TAKE_W, 0.0))
	return out


## World height of each landing surface in climb order (steps then platform).
func climb_tops() -> Array:
	var out: Array = []
	for i in range(STEPS + 1):
		out.append(ground_y + TOP - float(STEPS - i) * STEP_RISE)
	return out


func lantern_point() -> Vector3:
	return to_world(Vector3(LAMP_SIDE, TOP + 1.68, land_edge_z - LAMP_BACK))


func _build() -> void:
	var bark := Scenery.material(Color("#5c4030"), 0.0)
	var wood := Scenery.material(Color("#b9854f"), 0.04)
	var plank := Scenery.material(Color("#d9a25f"), 0.06)
	var moss := Scenery.material(Color("#6f9a5a"), 0.05)
	# Take-off branch ledge (689a: 2.8 x 4.2 m, from the take-off edge back).
	var take_cz := TAKE_EDGE_Z + TAKE_D * 0.5
	_solid(Vector3(TAKE_W, PLATFORM_T, TAKE_D), Vector3(0.0, TOP - PLATFORM_T * 0.5, take_cz), plank)
	_solid_cyl(1.15, TOP - PLATFORM_T, Vector3(0.0, (TOP - PLATFORM_T) * 0.5, take_cz), bark)
	# 689a: a low moss kerb along the ledge's south side (local +X) so a child
	# who lands running from the climb stops on the ledge instead of running off
	# its south edge; she then turns right (west) and runs to the take-off edge.
	_solid(Vector3(0.3, 0.4, TAKE_D), Vector3(TAKE_W * 0.5 - 0.15, TOP + 0.2, take_cz), moss)
	# 689a climb beside the tower: four steps at 0.8, 1.6, 2.4 and 3.2 m on
	# touching treads, each 7.0 m deep and 2.4 m wide, then the 4.0 m ledge.
	for k in range(1, STEPS + 1):
		var top := TOP - float(k) * STEP_RISE
		var cx := -(TAKE_W * 0.5 + _step_centre_c(k))
		_solid(Vector3(STEP_D, 0.3, STEP_W), Vector3(cx, top - 0.15, CHAIN_OFFSET), wood)
		_solid(Vector3(STEP_D - 0.6, 0.06, 1.4), Vector3(cx, top + 0.03, CHAIN_OFFSET), moss, false)
		_solid_cyl(0.72, top - 0.3, Vector3(cx, (top - 0.3) * 0.5, CHAIN_OFFSET), bark)
	# Landing terrace across the gap.
	var land_z := land_edge_z - LAND_D * 0.5
	_solid(Vector3(LAND_W, PLATFORM_T, LAND_D), Vector3(0.0, TOP - PLATFORM_T * 0.5, land_z), plank)
	_solid_cyl(1.45, TOP - PLATFORM_T, Vector3(0.0, (TOP - PLATFORM_T) * 0.5, land_z), bark)
	_solid(Vector3(LAND_W - 0.5, 0.05, LAND_D - 0.5), Vector3(0.0, TOP + 0.025, land_z), moss, false)
	# The wind lantern at the back of the terrace. 689a: its post is solid now.
	var lz := land_edge_z - LAMP_BACK
	_solid_cyl(0.06, 1.45, Vector3(LAMP_SIDE, TOP + 0.725, lz), bark, 6)
	_solid(Vector3(0.5, 0.06, 0.5), Vector3(LAMP_SIDE, TOP + 1.38, lz), bark, false)
	_solid(Vector3(0.5, 0.06, 0.5), Vector3(LAMP_SIDE, TOP + 1.99, lz), bark, false)
	for corner in [Vector3(-0.2, 0.0, -0.2), Vector3(0.2, 0.0, -0.2), Vector3(-0.2, 0.0, 0.2), Vector3(0.2, 0.0, 0.2)]:
		_solid(Vector3(0.05, 0.56, 0.05), Vector3(LAMP_SIDE + corner.x, TOP + 1.68, lz + corner.z), bark, false)
	lantern_bulb = Scenery.orb(self, 0.17, Vector3(LAMP_SIDE, TOP + 1.68, lz), Scenery.material(Color("#8a7a5a"), 0.0))
	lantern_bulb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_glow_mat = Scenery.material(Color("#ffe9a0"), 2.2)
	lantern_glow = Scenery.orb(self, 0.36, Vector3(LAMP_SIDE, TOP + 1.68, lz), _glow_mat)
	lantern_glow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	lantern_glow.visible = false
	lantern_target = ZapTarget.new(Vector3(0.95, 1.3, 0.95))
	lantern_target.name = "WindLanternTarget"
	lantern_target.position = Vector3(LAMP_SIDE, TOP + 1.7, lz)
	add_child(lantern_target)
	lantern_target.zapped.connect(_on_lantern_zapped)


func _on_lantern_zapped() -> void:
	if lit:
		return
	lit = true
	lantern_bulb.material_override = _glow_mat
	if is_instance_valid(lantern_glow):
		lantern_glow.visible = true
	rewarded.emit()


func _solid(size: Vector3, at: Vector3, mat: Material, collide := true) -> MeshInstance3D:
	var mi := Scenery.box(self, size, at, mat)
	if collide:
		var body := StaticBody3D.new()
		body.collision_layer = 1
		body.collision_mask = 0
		var shape := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = size
		shape.shape = box
		body.add_child(shape)
		body.position = at
		add_child(body)
	return mi


func _solid_cyl(radius: float, height: float, at: Vector3, mat: Material, segments := 10) -> MeshInstance3D:
	var mi := Scenery.column(self, radius, height, at, mat, segments)
	var body := StaticBody3D.new()
	body.collision_layer = 1
	body.collision_mask = 0
	var shape := CollisionShape3D.new()
	var cyl := CylinderShape3D.new()
	cyl.radius = radius
	cyl.height = height
	shape.shape = cyl
	body.add_child(shape)
	body.position = at
	add_child(body)
	return mi
