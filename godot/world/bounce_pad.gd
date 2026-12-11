class_name BouncePad
extends Node3D

## A springy leaf pad: a flat bundle of leaves on the ground that a child lands
## on. The landing presses the cap down (the wind-up), then the cap pops and the
## child is thrown far above a jump (2.88 m apex) to about 5 m.
##
## The pad carries no collider of its own: it lies on the ground, so the child's
## feet reach it through the ordinary floor contact and the launch reads as an
## answer to her own landing. `can_launch()` is asked only while she is on the
## floor, and the pad stands itself down after a launch until she has stepped
## off it, so one bounce can never turn into a loop she cannot leave.

## 11.2 m/s of upward speed peaks about 3.9 m up under the game's own gravity
## and its softer apex window. A jump is 7.4 m/s and peaks 2.88 m, so the pad
## still throws her a clear metre above any jump, and the flatter arc is what
## lets a shelf pad put her down ON the 3.19 m top instead of sailing over it
## (165).
const LAUNCH_SPEED := 11.2
## The body's own gravity, used only to solve a shelf pad's horizontal half so
## the arc lands on the point it aims at. The gravity a child feels stays in the
## explorer; this shapes the pad's own throw and nothing else.
const SOLVE_GRAVITY := 16.07
const RADIUS := 1.15
const TRIGGER_RADIUS := 1.02

var id := ""
var launches := 0
var ground := 0.0
var cap: Node3D
var ring: MeshInstance3D
var core: MeshInstance3D
var bits: CPUParticles3D
## 1 = fully pressed, negative = stretched past rest. Driven by a damped spring
## so the wind-up and the pop are one motion, never a two-frame flicker.
var spring := 0.0
var spring_v := 0.0
var time := 0.0
## False from a launch until the child has left the pad's footprint.
var armed := true
## The point a shelf pad's arc is solved to land on, or INF for a straight-up
## bounce. `push_from` turns it into the horizontal speed for a given launch
## point, so the pad is the shortcut and the child's steering is not.
var aim := Vector3.INF


func build(at: Vector3, floor_y: float, pad_name := "bounce-pad", aim_at := Vector3.INF) -> void:
	id = pad_name
	position = Vector3(at.x, floor_y, at.z)
	ground = floor_y
	aim = aim_at
	var leaf := Scenery.material(Color("#8fc46a"), 0.05)
	var leaf_dark := Scenery.material(Color("#5f8f45"), 0.0)
	var pale := Scenery.material(Color("#cfe89a"), 0.10)
	var warm := Scenery.material(Color("#ffe6a0"), 0.55)
	# The base never moves: it is the bed of leaves the pad is planted in.
	Scenery.column(self, 1.10, 0.10, Vector3(0, 0.05, 0), leaf_dark, 16)
	cap = Node3D.new()
	cap.name = "PadCap"
	add_child(cap)
	Scenery.column(cap, 1.02, 0.14, Vector3(0, 0.15, 0), leaf, 16)
	Scenery.column(cap, 0.86, 0.05, Vector3(0, 0.235, 0), pale, 16)
	# Eight folded leaves round the edge, one MultiMesh: the pad reads as a
	# bundle of leaves from above, which is what the child sees when she lands.
	var leaf_mesh := BoxMesh.new()
	leaf_mesh.size = Vector3(0.74, 0.055, 0.40)
	var leaves := MultiMesh.new()
	leaves.transform_format = MultiMesh.TRANSFORM_3D
	leaves.mesh = leaf_mesh
	leaves.instance_count = 8
	for i in 8:
		var angle := TAU * float(i) / 8.0
		var basis := Basis(Vector3.UP, angle) * Basis(Vector3.RIGHT, -0.16)
		basis = basis.scaled(Vector3(1.0, 1.0, 1.0 + 0.10 * float(i % 3)))
		leaves.set_instance_transform(i, Transform3D(basis, Vector3(sin(angle) * 0.82, 0.24, cos(angle) * 0.82)))
	var bundle := MultiMeshInstance3D.new()
	bundle.name = "PadLeaves"
	bundle.multimesh = leaves
	bundle.material_override = leaf
	cap.add_child(bundle)
	ring = Scenery.ring(cap, 1.02, 0.055, Vector3(0, 0.25, 0), warm)
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	core = Scenery.orb(cap, 0.15, Vector3(0, 0.26, 0), warm)
	core.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_build_bits(pale)
	add_to_group("bounce_pads")


## The ring of leaf bits. One shot, one draw: the answer to the launch is the
## leaves themselves, so a child sees where the push came from.
func _build_bits(pale: Material) -> void:
	bits = CPUParticles3D.new()
	bits.name = "PadBits"
	bits.amount = 18
	bits.lifetime = 0.85
	bits.one_shot = true
	bits.explosiveness = 1.0
	bits.local_coords = false
	bits.direction = Vector3.UP
	bits.spread = 58.0
	bits.initial_velocity_min = 2.2
	bits.initial_velocity_max = 4.0
	bits.gravity = Vector3(0, -7.0, 0)
	bits.damping_min = 0.4
	bits.damping_max = 0.9
	bits.scale_amount_min = 0.45
	bits.scale_amount_max = 0.9
	bits.color = Color("#d8ef9a")
	var chip := BoxMesh.new()
	chip.size = Vector3(0.20, 0.035, 0.11)
	chip.material = pale
	bits.mesh = chip
	add_child(bits)
	bits.position = Vector3(0, 0.22, 0)
	bits.visible = false
	bits.emitting = false
	bits.finished.connect(func() -> void: bits.visible = false)


## How long the pad's arc is in the air when it comes down on `aim`: up to the
## top of the throw, then down to the height it aims at. This depends only on
## the pad's own upward speed, so it is the same from any launch point.
func _flight_time() -> float:
	var apex := LAUNCH_SPEED * LAUNCH_SPEED / (2.0 * SOLVE_GRAVITY)
	var drop := apex - (aim.y - position.y)
	if drop <= 0.05:
		return 0.0
	return LAUNCH_SPEED / SOLVE_GRAVITY + sqrt(2.0 * drop / SOLVE_GRAVITY)


## The horizontal half of a shelf pad's throw, solved from wherever the pad
## caught her feet. The flight time is fixed, so the speed is the distance that
## has to be covered in it: she can be caught a metre off the pad's centre and
## still come down on the aim, which is what makes the shortcut self-solving.
## A pad with no aim keeps a straight-up bounce and comes back to its leaves.
func push_from(feet: Vector3) -> Vector3:
	if aim == Vector3.INF:
		return Vector3.ZERO
	var flight := _flight_time()
	if flight <= 0.01:
		return Vector3.ZERO
	var step := Vector3(aim.x - feet.x, 0.0, aim.z - feet.z) / flight
	if OS.get_environment("STARLIGHT_QA_BOUNCE_LOG") == "1":
		print("BOUNCE_PAD solve id=%s aim=%s feet=%s flight=%.3f push=%.2f" % [id, str(aim.round()), str(feet.round()), flight, step.length()])
	return step


## True while the child stands on a pad that is ready. Called from Explorer's
## floor branch, so it can never fire in mid-air. Stepping off the pad puts it
## back on, which is also what stops a bounce from repeating on the spot.
func can_launch(feet: Vector3) -> bool:
	var flat := Vector2(feet.x - position.x, feet.z - position.z).length()
	if flat > TRIGGER_RADIUS:
		armed = true
		return false
	if absf(feet.y - position.y) > 0.75:
		return false
	return armed


## Press the cap and spit the leaves. The launch itself is the explorer's, so
## the pad cannot change how the child moves on its own.
func launch() -> void:
	armed = false
	launches += 1
	if OS.get_environment("STARLIGHT_QA_BOUNCE_LOG") == "1":
		print("BOUNCE_PAD launch id=%s at=%s n=%d speed=%.2f" % [id, str(global_position.round()), launches, LAUNCH_SPEED])
	# Wind-up: the cap drops in about a tenth of a second, then the spring
	# throws it past rest and back. spring_v starts high so the press is fast.
	spring = 0.0
	spring_v = 11.0
	if is_instance_valid(bits):
		bits.visible = true
		bits.restart()
		bits.emitting = true


## The pad's own clock. `reduced` stops the spring overshoot (the cap still
## presses, so the launch still reads) and stops the idle breathing.
func tick(delta: float, reduced: bool) -> void:
	time += delta
	spring_v += (-150.0 * spring - 15.0 * spring_v) * delta
	spring += spring_v * delta
	if spring < 0.0 and reduced:
		spring = 0.0
	if absf(spring) < 0.0008 and absf(spring_v) < 0.02:
		spring = 0.0
		spring_v = 0.0
	if is_instance_valid(cap):
		var breathe := 0.0 if reduced else sin(time * 2.1) * 0.012
		cap.scale = Vector3(1.0 + 0.30 * spring, 1.0 - 0.52 * spring + breathe, 1.0 + 0.30 * spring)
	if is_instance_valid(ring):
		ring.scale = Vector3.ONE * (1.0 + 0.06 * spring)
