class_name WindColumn
extends Node3D

## A visible column of swirling air and rising leaves. A child who glides into it
## climbs while gliding instead of sinking: the glide is unchanged, the column is
## one more force on top of it.
##
## Never throws her out of the world: the upward speed is capped by the glide's
## own move_toward (LIFT_SPEED, 1.8 m/s) and the lift stops at CAP metres above
## the ground, so the column cannot carry her past its own top. Leaving the
## column in any way — sideways, or above the cap — lets go in the same frame,
## and the ordinary glide sink resumes with no burst of speed.

const RADIUS := 1.55
## About 1.8 m/s up. A glide sinks at 1.35 m/s, so the child climbs 3.15 m/s
## faster than she was sinking. Gentle enough to steer and to stop.
const LIFT_SPEED := 1.8
const LIFT_ACCEL := 5.4
const CAP := 7.6

var base_y := 0.0
var cap_y := 0.0
var catches := 0
var time := 0.0
var rings: Array[MeshInstance3D] = []
var swirl: CPUParticles3D
var veil: MeshInstance3D
var foot: MeshInstance3D


func build(at: Vector3, ground: float, height := CAP) -> void:
	position = Vector3(at.x, ground, at.z)
	base_y = ground
	cap_y = ground + height
	var mint := Scenery.material(Color("#d7f5e2"), 0.30)
	var pale := Scenery.material(Color("#eefaf0"), 0.18)
	var leaf := Scenery.material(Color("#a8d06a"), 0.10)
	# The rising air itself: one soft cylinder, alpha, unshaded, no shadow. It is
	# the cheapest way to show the volume the child is riding.
	# 503: the body bottom cap sat 4 mm over the foot column bottom cap
	# (69909 cm2 coplanar row). Body now starts 24 mm over the foot column top
	# (0.104); the top height is unchanged. The air body radius drops from
	# RADIUS * 0.94 (1.457) to 0.97 so it clears the WindPerch cornice west face
	# at x 12.01 (body edge 12.00); the gameplay RADIUS is unchanged.
	var body := Scenery.column(self, 0.97, height - 0.104, Vector3(0, 0.104 + (height - 0.104) * 0.5, 0), _air_material(), 14)
	body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	veil = body
	# Three rings climb and turn at different speeds, so the column reads as air
	# moving up and not as a glass tube.
	for i in 3:
		var ring := Scenery.ring(self, RADIUS * (0.72 + 0.10 * float(i)), 0.045, Vector3(0, 0.9 + 2.2 * float(i), 0), mint if i != 1 else pale)
		ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		ring.rotation.x = 0.06 * float(i)
		rings.append(ring)
	foot = Scenery.ring(self, RADIUS, 0.07, Vector3(0, 0.06, 0), pale)
	foot.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	Scenery.column(self, RADIUS * 0.98, 0.08, Vector3(0, 0.04, 0), mint, 16)
	_build_leaves(leaf)
	add_to_group("wind_columns")


func _air_material() -> StandardMaterial3D:
	var air := StandardMaterial3D.new()
	air.albedo_color = Color(0.86, 0.97, 0.92, 0.13)
	air.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	air.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	air.cull_mode = BaseMaterial3D.CULL_DISABLED
	air.disable_receive_shadows = true
	return air


## Leaves ride up the column and are recycled at the top. They are the reason a
## child knows the air is going up before she is in it.
func _build_leaves(leaf: Material) -> void:
	swirl = CPUParticles3D.new()
	swirl.name = "WindLeaves"
	swirl.amount = 22
	swirl.lifetime = 3.6
	swirl.local_coords = false
	swirl.direction = Vector3.UP
	swirl.spread = 14.0
	swirl.initial_velocity_min = 1.4
	swirl.initial_velocity_max = 2.4
	swirl.gravity = Vector3(0, 1.2, 0)
	swirl.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	swirl.emission_box_extents = Vector3(RADIUS * 0.85, 0.25, RADIUS * 0.85)
	swirl.scale_amount_min = 0.5
	swirl.scale_amount_max = 1.0
	swirl.color = Color("#c8e79a")
	swirl.angle_min = 0.0
	swirl.angle_max = 360.0
	swirl.angular_velocity_min = -220.0
	swirl.angular_velocity_max = 220.0
	var chip := BoxMesh.new()
	chip.size = Vector3(0.17, 0.03, 0.10)
	chip.material = leaf
	swirl.mesh = chip
	add_child(swirl)
	swirl.position = Vector3(0, 0.2, 0)


## Inside the column's volume, below its cap. The cap is what keeps the lift
## gentle: above it the child is out of the wind and the glide sinks again.
func contains(at: Vector3) -> bool:
	var flat := Vector2(at.x - position.x, at.z - position.z).length()
	if flat > RADIUS:
		return false
	return at.y >= base_y - 0.4 and at.y <= cap_y - 0.3


func caught() -> void:
	catches += 1


func tick(delta: float, reduced: bool) -> void:
	time += delta
	if reduced:
		for ring in rings:
			ring.visible = true
		if is_instance_valid(swirl):
			swirl.emitting = false
		return
	if is_instance_valid(swirl) and not swirl.emitting:
		swirl.emitting = true
	for i in rings.size():
		var ring := rings[i]
		ring.rotate_y(delta * (0.9 + 0.55 * float(i)))
		ring.position.y = 0.9 + 2.2 * float(i) + sin(time * 1.4 + float(i)) * 0.16
		if i == 1:
			ring.rotate_x(delta * 0.6)
	if is_instance_valid(veil):
		veil.scale = Vector3(1.0 + sin(time * 0.9) * 0.05, 1.0, 1.0 + sin(time * 0.9) * 0.05)
