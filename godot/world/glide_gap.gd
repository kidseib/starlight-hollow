class_name GlideGap
extends Node3D

## Piece 686: the Grove glide gap. A tall take-off branch ledge reached by three
## normal jumps (each 1.0 m higher than the last), a 10.0 m gap at the same
## height that no plain jump can clear, and a long landing terrace at the same
## height with a wind lantern on it. The child holds jump while falling to glide
## across; the lantern lights when it is zapped.
##
## Local frame: forward across the gap is -Z, the take-off platform is at the
## origin, the jump-chain steps stand behind it (+Z). All numbers are local
## metres; world points come from `to_world()`.

signal rewarded

## Gap between the take-off front edge and the landing front edge. Measured in
## docs/qa/686-wind-glide.md against the plain jump (cannot clear) and the glide
## (clears with room to spare).
const GAP := 10.0
## Height of both platform tops above the ground under the take-off tower.
const TOP := 4.0
const PLATFORM_T := 0.35
const TAKE_W := 2.8
const TAKE_D := 2.6
const LAND_W := 3.6
const LAND_D := 7.0
const STEP_RISE := 1.0
const STEP_W := 2.0
const STEP_D := 2.4
const STEP_GAP := 0.7
const STEPS := 3
## The lantern stands this far behind the landing terrace's front edge.
const LAMP_BACK := 4.2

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
	take_edge_z = -TAKE_D * 0.5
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


## Where the child stands on the ground before the first step.
func approach_point() -> Vector3:
	var last_z := TAKE_D * 0.5 + STEP_GAP + STEP_D * 0.5 + float(STEPS - 1) * (STEP_D + STEP_GAP)
	return to_world(Vector3(0.0, 0.05, last_z + STEP_D * 0.5 + 1.4))


func lantern_point() -> Vector3:
	return to_world(Vector3(0.0, TOP + 1.68, land_edge_z - LAMP_BACK))


func _build() -> void:
	var bark := Scenery.material(Color("#5c4030"), 0.0)
	var wood := Scenery.material(Color("#b9854f"), 0.04)
	var plank := Scenery.material(Color("#d9a25f"), 0.06)
	var moss := Scenery.material(Color("#6f9a5a"), 0.05)
	# Take-off branch ledge.
	_solid(Vector3(TAKE_W, PLATFORM_T, TAKE_D), Vector3(0.0, TOP - PLATFORM_T * 0.5, 0.0), plank)
	_solid_cyl(1.0, TOP - PLATFORM_T, Vector3(0.0, (TOP - PLATFORM_T) * 0.5, 0.0), bark)
	# Jump chain behind the tower: 1.0, 2.0, 3.0 m, then the 4.0 m ledge.
	for k in range(1, STEPS + 1):
		var top := float(k) * STEP_RISE
		var z := TAKE_D * 0.5 + STEP_GAP + STEP_D * 0.5 + float(STEPS - k) * (STEP_D + STEP_GAP)
		_solid(Vector3(STEP_W, 0.3, STEP_D), Vector3(0.0, top - 0.15, z), wood)
		_solid(Vector3(1.2, 0.06, 1.4), Vector3(0.0, top + 0.03, z + 0.3), moss, false)
		_solid_cyl(0.72, top - 0.3, Vector3(0.0, (top - 0.3) * 0.5, z), bark)
	# Landing terrace across the gap.
	var land_z := land_edge_z - LAND_D * 0.5
	_solid(Vector3(LAND_W, PLATFORM_T, LAND_D), Vector3(0.0, TOP - PLATFORM_T * 0.5, land_z), plank)
	_solid_cyl(1.45, TOP - PLATFORM_T, Vector3(0.0, (TOP - PLATFORM_T) * 0.5, land_z), bark)
	_solid(Vector3(LAND_W - 0.5, 0.05, LAND_D - 0.5), Vector3(0.0, TOP + 0.025, land_z), moss, false)
	# The wind lantern at the back of the terrace.
	var lz := land_edge_z - LAMP_BACK
	Scenery.column(self, 0.06, 1.45, Vector3(0.0, TOP + 0.725, lz), bark, 6)
	_solid(Vector3(0.5, 0.06, 0.5), Vector3(0.0, TOP + 1.38, lz), bark, false)
	_solid(Vector3(0.5, 0.06, 0.5), Vector3(0.0, TOP + 1.99, lz), bark, false)
	for corner in [Vector3(-0.2, 0.0, -0.2), Vector3(0.2, 0.0, -0.2), Vector3(-0.2, 0.0, 0.2), Vector3(0.2, 0.0, 0.2)]:
		_solid(Vector3(0.05, 0.56, 0.05), Vector3(corner.x, TOP + 1.68, lz + corner.z), bark, false)
	lantern_bulb = Scenery.orb(self, 0.17, Vector3(0.0, TOP + 1.68, lz), Scenery.material(Color("#8a7a5a"), 0.0))
	lantern_bulb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_glow_mat = Scenery.material(Color("#ffe9a0"), 2.2)
	lantern_glow = Scenery.orb(self, 0.36, Vector3(0.0, TOP + 1.68, lz), _glow_mat)
	lantern_glow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	lantern_glow.visible = false
	lantern_target = ZapTarget.new(Vector3(0.95, 1.3, 0.95))
	lantern_target.name = "WindLanternTarget"
	lantern_target.position = Vector3(0.0, TOP + 1.7, lz)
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


func _solid_cyl(radius: float, height: float, at: Vector3, mat: Material) -> MeshInstance3D:
	var mi := Scenery.column(self, radius, height, at, mat, 10)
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
