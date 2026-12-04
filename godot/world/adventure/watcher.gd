class_name Watcher
extends Node3D

## A stone with eyes. It watches the player from a distance, blinks on its own
## schedule, and sinks out of sight when the player gets close — then peeks back
## once they have walked away. Completely harmless: no collision, no prompt, no
## dialogue. The joke only works if the game never comments on it.
##
## Placed by IslandRuntime for the grove and the hollow.

var player: Node3D
var eyes_root: Node3D
var lids: Array[MeshInstance3D] = []
var blink_at := 3.0
var blink_for := 0.0
var sink := 0.0
var time := 0.0
var base_h := 0.46


func _ready() -> void:
	# Waist-high in the meadow grass, so it has to be bigger than it looks in
	# the scene tree or the flowers eat the eyes.
	scale = Vector3.ONE * 1.8
	var stone := Scenery.material(Color("#7d8a7a"), 0.02)
	var moss := Scenery.material(Color("#6f9a5e"), 0.02)
	var white := Scenery.material(Color("#f6f2e6"))
	var dark := Scenery.material(Color("#3b2b45"))

	var body := Scenery.orb(self, 0.44, Vector3(0, 0.20, 0), stone)
	body.scale = Vector3(1.18, 0.70, 1.0)
	# The moss sits behind and below the eyes: at eye height it hid one of them.
	var cap := Scenery.orb(self, 0.40, Vector3(0.04, 0.34, -0.12), moss)
	cap.scale = Vector3(1.05, 0.20, 0.85)

	eyes_root = Node3D.new()
	add_child(eyes_root)
	eyes_root.position = Vector3(0, base_h, 0.30)
	for side in [-1.0, 1.0]:
		var eye := Scenery.orb(eyes_root, 0.078, Vector3(0.085 * side, 0, 0.02), white)
		eye.scale = Vector3(0.92, 1.0, 0.55)
		var pupil := Scenery.orb(eyes_root, 0.038, Vector3(0.085 * side, -0.004, 0.065), dark)
		pupil.scale = Vector3(0.9, 1.0, 0.5)
		# The lid sits on the eye, not above it, and is slightly larger than the
		# sclera: a closed lid has to cover the eye to read as a blink.
		var lid := Scenery.orb(eyes_root, 0.086, Vector3(0.085 * side, 0.004, 0.045), stone)
		lid.scale = Vector3(1.0, 1.0, 0.5)
		lid.visible = false
		lids.append(lid)


func watch(target: Node3D) -> void:
	player = target


func _process(delta: float) -> void:
	time += delta
	blink_at -= delta
	if blink_at <= 0.0:
		blink_for = 0.12
		blink_at = randf_range(2.4, 6.5)
	if blink_for > 0.0:
		blink_for -= delta
	var closed := blink_for > 0.0
	for lid in lids:
		lid.visible = closed
	if not is_instance_valid(player):
		return

	var offset := player.global_position - global_position
	offset.y = 0.0
	var distance := offset.length()
	# Sink out of sight when the player is close enough to catch them at it.
	var near := distance < 3.8
	sink = move_toward(sink, 1.0 if near else 0.0, delta * (3.4 if near else 0.9))
	eyes_root.position.y = base_h - 0.34 * sink
	# Track the player from a distance, slowly, so it is noticed rather than seen.
	if distance > 0.1 and sink < 0.4:
		# The eyes are a child node, so the bearing has to be relative to this
		# stone's own facing: using the world yaw made most watchers stare past
		# the player entirely.
		var bearing := wrapf(atan2(offset.x, offset.z) - global_rotation.y, -PI, PI)
		eyes_root.rotation.y = lerp_angle(eyes_root.rotation.y, clampf(bearing, -0.85, 0.85), delta * 1.2)
	# Visible only while there is something above the stone worth seeing.
	eyes_root.visible = sink < 0.96
