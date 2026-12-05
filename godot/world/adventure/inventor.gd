class_name FallsInventor
extends Node3D

## Wick, the Falls inventor. Built from the same primitives as the rest of the
## world on purpose: what sells him is the silhouette (long coat, wild hair,
## goggles too big for his face) and the fact that he is always mid-experiment
## and always slightly wrong about it.
##
## He has his own baked voice, a distinct Kokoro speaker, and a small pool of
## lines. He speaks once per approach, never repeats the same line twice in a
## row, and never talks over narration: the island decides when he may speak.

signal spoke(line: Array)

const DATA := "res://world/adventure/honey_lines.json"

var lines: Array = []
## Lines that only exist after the Star Tree wakes. Preloaded ahead of the rest
## so his first word after the ending is about the ending.
var after: Array = []
var postgame := false
var body: Node3D
var arm: Node3D
var spark_at := 2.5
var time := 0.0
var spoken := {}
var cooldown := 0.0
var react_time := 0.0
var player: Node3D
var was_near := false


func _ready() -> void:
	body = Node3D.new()
	add_child(body)
	var coat := Scenery.material(Color("#5a6f8c"), 0.06)
	var skin := Scenery.material(Color("#e8b98f"))
	var hair := Scenery.material(Color("#d8d2c4"))
	var metal := Scenery.material(Color("#9aa3ad"), 0.08)
	var glass := Scenery.material(Color("#9fd9e8"), 0.22)

	# A coat that flares at the hem: the difference between a person and a
	# painted post is a silhouette that is narrow at the shoulders and wide at
	# the bottom.
	Scenery.column(body, 0.28, 0.62, Vector3(0, 0.86, 0), coat, 9)
	var hem := Scenery.column(body, 0.44, 0.62, Vector3(0, 0.31, 0), coat, 9)
	hem.scale = Vector3(1.0, 1.0, 0.86)
	Scenery.box(body, Vector3(0.46, 0.07, 0.20), Vector3(0, 0.60, 0.20), metal).rotation_degrees.x = 6.0
	Scenery.orb(body, 0.26, Vector3(0, 1.30, 0), skin)
	# Wild hair, taller than it is wide, plus one strand that refuses to lie down.
	for i in 3:
		var tuft := Scenery.orb(body, 0.17, Vector3((i - 1) * 0.13, 1.52 + (i % 2) * 0.09, -0.04), hair)
		tuft.scale = Vector3(0.95, 1.5, 0.95)
	var stray := Scenery.column(body, 0.025, 0.30, Vector3(0.10, 1.62, 0.02), hair, 5)
	stray.rotation_degrees.z = -24.0
	# Goggles: two lenses far too large for the face, with a strap.
	Scenery.box(body, Vector3(0.44, 0.055, 0.05), Vector3(0, 1.34, 0.05), metal)
	for side in [-1.0, 1.0]:
		Scenery.orb(body, 0.105, Vector3(0.105 * side, 1.34, 0.22), glass)
		var rim := Scenery.orb(body, 0.115, Vector3(0.105 * side, 1.34, 0.18), metal)
		rim.scale = Vector3(1.0, 1.0, 0.25)
	# A moustache that has seen things, and a nose between the goggles.
	var stache := Scenery.box(body, Vector3(0.26, 0.045, 0.06), Vector3(0, 1.19, 0.24), hair)
	stache.rotation_degrees.z = 5.0
	Scenery.orb(body, 0.055, Vector3(0, 1.25, 0.25), skin)

	arm = Node3D.new()
	body.add_child(arm)
	arm.position = Vector3(0.29, 1.10, 0)
	var sleeve := Scenery.column(arm, 0.085, 0.58, Vector3(0.02, -0.24, 0), coat, 7)
	sleeve.rotation_degrees.z = -16.0
	Scenery.orb(arm, 0.07, Vector3(0.14, -0.53, 0), skin)
	# The spanner he never puts down.
	var spanner := Scenery.box(arm, Vector3(0.055, 0.30, 0.045), Vector3(0.20, -0.66, 0), metal)
	spanner.rotation_degrees.z = 26.0
	# The other arm, so the silhouette is not lopsided.
	var off_arm := Scenery.column(body, 0.075, 0.50, Vector3(-0.30, 0.86, 0), coat, 6)
	off_arm.rotation_degrees.z = 12.0
	Scenery.orb(body, 0.065, Vector3(-0.38, 0.62, 0), skin)

	_load_lines()


func _load_lines() -> void:
	var raw := FileAccess.get_file_as_string(DATA)
	var parsed: Variant = JSON.parse_string(raw)
	if typeof(parsed) != TYPE_DICTIONARY:
		return
	var npc: Dictionary = (parsed as Dictionary).get("npcs", {}).get("wick", {})
	for item: Dictionary in npc.get("lines", []):
		var entry := [String(item.get("id", "")), String(item.get("text", ""))]
		if bool(item.get("after", false)):
			after.append(entry)
		else:
			lines.append(entry)
	if postgame and not after.is_empty():
		lines = after + lines


func watch(target: Node3D) -> void:
	player = target


## Wordless reaction for a moment someone else owns: the spanner goes up, the
## rock gets faster, and he does not say a word over their conversation.
func react(seconds := 3.0) -> void:
	react_time = seconds


## Says the next unspoken line, or the first one again after a long absence.
## The island calls this; he never speaks on his own timer.
func speak() -> void:
	if cooldown > 0.0 or lines.is_empty():
		return
	cooldown = 18.0
	var pick := -1
	for i in lines.size():
		if not spoken.has(i):
			pick = i
			break
	if pick < 0:
		spoken.clear()
		pick = randi() % lines.size()
	spoken[pick] = true
	var id := String(lines[pick][0])
	var text := String(lines[pick][1])
	# The narrator owns the only speaking channel: handing him the id means his
	# line queues behind whatever is already playing instead of talking over it,
	# and the caption can never outlive the audio it belongs to.
	spoke.emit([id, text])


func _process(delta: float) -> void:
	time += delta
	cooldown = maxf(0.0, cooldown - delta)
	# Idle: a slow rock on the heels, and a spanner that keeps twitching.
	if is_instance_valid(body):
		body.rotation.z = sin(time * 1.3) * 0.03
		body.position.y = sin(time * 2.1) * 0.015
	react_time = maxf(0.0, react_time - delta)
	if is_instance_valid(arm):
		if react_time > 0.0:
			# The spanner goes up and stays up: a held gesture reads, a wobble
			# at this distance does not.
			arm.rotation.x = lerp_angle(arm.rotation.x, -1.15, minf(1.0, delta * 5.0))
		else:
			arm.rotation.x = sin(time * 2.4) * 0.22
		arm.rotation.z = sin(time * 1.7) * 0.10
	# One line per approach. Standing next to him must not become a monologue.
	if is_instance_valid(player):
		var near := player.global_position.distance_to(global_position) < 5.5
		if near and not was_near:
			speak()
		was_near = near
	# Every few seconds something in his pocket goes wrong.
	spark_at -= delta
	if spark_at <= 0.0:
		spark_at = randf_range(3.5, 7.0)
		_spark()


func _spark() -> void:
	var burst := CPUParticles3D.new()
	burst.amount = 14
	burst.lifetime = 0.55
	burst.one_shot = true
	burst.explosiveness = 1.0
	burst.local_coords = false
	burst.direction = Vector3.UP
	burst.spread = 80.0
	burst.initial_velocity_min = 0.7
	burst.initial_velocity_max = 1.8
	burst.gravity = Vector3(0, -3.0, 0)
	burst.color = Color("#ffd479")
	var mote := SphereMesh.new()
	mote.radius = 0.03
	mote.height = 0.06
	mote.radial_segments = 4
	mote.rings = 2
	mote.material = Scenery.material(Color("#ffe6a3"), 1.8)
	burst.mesh = mote
	add_child(burst)
	burst.position = Vector3(0.30, 1.0, 0.10)
	burst.emitting = true
	burst.finished.connect(burst.queue_free)
