class_name Beachcomber
extends Node3D

## Admiral Pinch: a hermit crab in a brass bucket who has appointed himself
## harbourmaster of Pebblecount Cove. He is not a sign and not a lesson. He is a
## neighbour with opinions, and the only character who agrees with the sea.
##
## His reviews are keyed to what the tide actually delivered, so poking him is
## about the world he is standing in rather than about him. Lines are baked with
## his own Kokoro voice; the island decides when he may speak.

signal spoke(line: Array)

const DATA := "res://world/adventure/honey_lines.json"
## How close the child must be to the object, and to him, before he reviews it
## out loud. The cove is wide; a review heard from the spawn point is a bug.
const REVIEW_RANGE := 14.0

## [[id, text], ...] for everything that is not tied to a tide object.
var general: Array = []
## tide kind (0 bottle, 1 boot, 2 starfish) -> [[id, text], ...]
var by_tide := {}
## Replies that only exist after the Star Tree wakes. The first is his greeting,
## so the returned boot is the first thing he has to say about it.
var after: Array = []
var postgame := false
var greeting := []
var seen := {}
var cooldown := 0.0
var body: Node3D
var crab: Node3D
var head: Node3D
var claw: Node3D
var hat: Node3D
var light: OmniLight3D
var time := 0.0
var player: Node3D
var greeted := false
var last_tide := -1
var witness_kind := -1
var witness_at := 0.0
var look := Vector3.ZERO
var has_look := false
var snap := 0.0


func _ready() -> void:
	body = Node3D.new()
	add_child(body)
	var brass := Scenery.material(Color("#c39a52"), 0.06)
	var dark_brass := Scenery.material(Color("#8a6b38"), 0.03)
	var shell := Scenery.material(Color("#d4705c"))
	var pale := Scenery.material(Color("#f2d9b6"))
	var dark := Scenery.material(Color("#241d2b"))
	var glass := Scenery.material(Color("#bfe6ea"), 0.16)
	var navy := Scenery.material(Color("#33405e"), 0.03)
	var gold := Scenery.material(Color("#e8c273"), 0.22)

	# The bucket is his house, his boat and his rank, in that order.
	Scenery.column(body, 0.34, 0.62, Vector3(0, 0.33, 0), brass, 14)
	Scenery.column(body, 0.37, 0.055, Vector3(0, 0.64, 0), dark_brass, 14)
	Scenery.column(body, 0.30, 0.07, Vector3(0, 0.045, 0), dark_brass, 14)
	var band := Scenery.ring(body, 0.345, 0.026, Vector3(0, 0.22, 0), dark_brass)
	band.rotation.x = PI * 0.5
	var handle := Scenery.ring(body, 0.29, 0.022, Vector3(0, 0.64, 0), dark_brass)
	handle.rotation.x = PI * 0.5
	handle.scale = Vector3(1.0, 1.0, 0.92)

	# A pennant, so the silhouette reads from the path before the crab does.
	Scenery.column(body, 0.018, 1.22, Vector3(-0.31, 1.01, -0.17), dark_brass, 5)
	var flag := Scenery.box(body, Vector3(0.30, 0.16, 0.012), Vector3(-0.17, 1.55, -0.17), shell)
	flag.rotation.y = -0.22
	Scenery.orb(body, 0.026, Vector3(-0.31, 1.63, -0.17), gold)

	crab = Node3D.new()
	body.add_child(crab)
	crab.position = Vector3(0, 0.60, 0)
	Scenery.orb(crab, 0.27, Vector3(0, 0.24, 0), shell).scale = Vector3(1.15, 0.82, 1.0)
	# Six legs over the rim. Thin, angled and uneven: a symmetrical row reads as
	# a machine part, not a creature.
	for i in 3:
		for side in [-1.0, 1.0]:
			var leg := Scenery.column(crab, 0.024, 0.34, Vector3(0.25 * side, 0.02, -0.10 + i * 0.10), shell, 5)
			leg.rotation.z = 0.85 * side
			leg.rotation.x = -0.30 + i * 0.28

	head = Node3D.new()
	crab.add_child(head)
	head.position = Vector3(0, 0.40, 0.06)
	for side in [-1.0, 1.0]:
		var stalk := Scenery.column(head, 0.027, 0.26, Vector3(0.105 * side, 0.13, 0), shell, 6)
		stalk.rotation.z = -0.10 * side
		var eyeball := Scenery.orb(head, 0.085, Vector3(0.125 * side, 0.29, 0), pale)
		eyeball.scale = Vector3(1.0, 1.05, 0.85)
		Scenery.orb(head, 0.038, Vector3(0.125 * side, 0.30, 0.073), dark)
	# A monocle on the starboard eye, and the chain he checks it with.
	var monocle := Scenery.ring(head, 0.108, 0.012, Vector3(0.125, 0.29, 0.018), glass)
	monocle.rotation.z = 0.10
	for i in 3:
		Scenery.orb(head, 0.016, Vector3(0.235 + i * 0.018, 0.20 - i * 0.055, 0.03), gold)

	# The hat lives on the port eyestalk, which is the joke: the hat has rank,
	# the crab merely wears it.
	hat = Node3D.new()
	head.add_child(hat)
	hat.position = Vector3(-0.125, 0.395, 0)
	Scenery.column(hat, 0.115, 0.014, Vector3.ZERO, navy, 10)
	Scenery.orb(hat, 0.076, Vector3(0, 0.034, 0), navy).scale = Vector3(1.0, 0.85, 1.0)
	for i in 3:
		var angle := TAU * i / 3.0
		var flap := Scenery.box(hat, Vector3(0.14, 0.012, 0.05), Vector3(sin(angle) * 0.075, 0.010, cos(angle) * 0.075), navy)
		flap.rotation.y = angle
	Scenery.box(hat, Vector3(0.08, 0.008, 0.08), Vector3(0, 0.022, 0), gold).rotation.y = PI * 0.25

	# The big claw is raised, permanently mid-verdict.
	claw = Node3D.new()
	crab.add_child(claw)
	claw.position = Vector3(0.30, 0.26, 0.10)
	var arm := Scenery.column(claw, 0.032, 0.34, Vector3(0.02, 0.14, 0), shell, 6)
	arm.rotation.z = -0.20
	var lower := Scenery.orb(claw, 0.10, Vector3(0.05, 0.32, 0), shell)
	lower.scale = Vector3(1.5, 0.7, 0.7)
	var upper := Scenery.orb(claw, 0.075, Vector3(0.13, 0.40, 0), shell)
	upper.scale = Vector3(1.4, 0.55, 0.6)
	# The small claw, holding a pebble he is not done with.
	var small := Scenery.orb(crab, 0.075, Vector3(-0.29, 0.26, 0.13), shell)
	small.scale = Vector3(1.3, 0.8, 0.8)
	Scenery.orb(crab, 0.045, Vector3(-0.34, 0.30, 0.18), pale)

	light = OmniLight3D.new()
	light.light_color = Color("#ffcf8a")
	light.light_energy = 0.55
	light.omni_range = 4.2
	light.position = Vector3(-0.28, 1.52, -0.10)
	body.add_child(light)

	var target := ZapTarget.new(Vector3(1.5, 1.7, 1.3))
	target.position = Vector3(0, 0.72, 0)
	add_child(target)
	target.zapped.connect(speak)
	_load_lines()
	if postgame:
		_build_returned_boot()
		if not after.is_empty():
			greeting = after[0]
			for entry: Array in after.slice(1):
				general.append(entry)


func _load_lines() -> void:
	var raw := FileAccess.get_file_as_string(DATA)
	var parsed: Variant = JSON.parse_string(raw)
	if typeof(parsed) != TYPE_DICTIONARY:
		push_error("Beachcomber: %s did not parse" % DATA)
		return
	var npc: Dictionary = (parsed as Dictionary).get("npcs", {}).get("pinch", {})
	for item: Dictionary in npc.get("lines", []):
		var id := String(item.get("id", ""))
		if id.is_empty():
			continue
		var entry := [id, String(item.get("text", ""))]
		if bool(item.get("after", false)):
			after.append(entry)
		elif bool(item.get("greet", false)):
			greeting = entry
		elif item.has("tide"):
			var kind := int(item.tide)
			if not by_tide.has(kind):
				by_tide[kind] = []
			(by_tide[kind] as Array).append(entry)
		else:
			general.append(entry)


func watch(target: Node3D) -> void:
	player = target


## The tide delivered something. He turns to look at it, lets it settle, then
## reviews it out loud, whether or not the child zapped him. This is the whole
## point of him: the cove's joke gets a critic.
func witness(kind: int, at: Vector3) -> void:
	last_tide = kind
	# A verdict on something the child cannot see is a voice from nowhere. If
	# they are across the cove, he keeps the opinion for whoever zaps him, and
	# says nothing into their ears from thirty metres away.
	if not is_instance_valid(player):
		return
	if not review_allowed(player.global_position, at, global_position):
		return
	witness_kind = kind
	witness_at = 2.3
	look = at
	has_look = true


## Both the review and the thing reviewed have to be within earshot. Extracted
## from `witness` so the rule is testable without building a cove: this is the
## difference between a character reacting and a voice arriving from nowhere.
static func review_allowed(player_at: Vector3, object_at: Vector3, crab_at: Vector3) -> bool:
	return player_at.distance_to(object_at) <= REVIEW_RANGE and player_at.distance_to(crab_at) <= REVIEW_RANGE


func speak() -> void:
	if cooldown > 0.0:
		return
	cooldown = 6.0
	# A zap is an opinion, and the opinion is about whatever just washed ashore.
	# Each tide joke is heard once a visit; after that he falls back to the
	# opinions that are always true, so poking him never goes silent.
	var pool: Array = by_tide.get(last_tide, general)
	if not _say_from(pool, false):
		_say_from(general, true)


## The other boot. Honey admits it at the tree and the tide returns it here, so
## the callback has something to stand next to instead of only being a line.
func _build_returned_boot() -> void:
	var leather := Scenery.material(Color("#8b5a3c"))
	var sole := Scenery.material(Color("#3a2c2a"))
	var boot := Node3D.new()
	add_child(boot)
	boot.position = Vector3(0.86, 0.02, 0.22)
	boot.rotation.y = -0.55
	var shaft := Scenery.column(boot, 0.115, 0.36, Vector3(0, 0.18, 0), leather, 9)
	shaft.scale.z = 0.82
	var toe := Scenery.orb(boot, 0.135, Vector3(0, 0.075, 0.13), leather)
	toe.scale = Vector3(1.0, 0.62, 1.35)
	Scenery.box(boot, Vector3(0.30, 0.04, 0.40), Vector3(0, 0.015, 0.09), sole)
	for i in 2:
		Scenery.box(boot, Vector3(0.012, 0.28, 0.012), Vector3(-0.06 + i * 0.12, 0.36, 0.02), sole)


func tick(delta: float) -> void:
	time += delta
	cooldown = maxf(0.0, cooldown - delta)
	snap = maxf(0.0, snap - delta)
	if witness_at > 0.0:
		witness_at -= delta
		if witness_at <= 0.0:
			cooldown = 6.0
			# Once the verdict is in, he stops staring at the tide line. Left
			# set, he keeps his back to a child who walked up behind him.
			has_look = false
			if not _say_from(by_tide.get(witness_kind, general), false):
				_say_from(general, true)
	# The head follows whatever he is judging: the new arrival, then the child.
	var focus := look if has_look else (player.global_position if is_instance_valid(player) else Vector3.ZERO)
	if focus != Vector3.ZERO and is_instance_valid(head):
		var local := body.to_local(focus)
		var want := clampf(atan2(local.x - head.position.x, local.z - head.position.z), -0.8, 0.8)
		head.rotation.y = lerp_angle(head.rotation.y, want, minf(1.0, delta * 2.6))
	if is_instance_valid(crab):
		crab.position.y = 0.60 + sin(time * 1.5) * 0.012
		crab.rotation.z = sin(time * 0.9) * 0.018
	if is_instance_valid(claw):
		var rise := 0.22 if snap > 0.0 else 0.0
		claw.rotation.z = sin(time * 1.2) * 0.10 - rise
	if is_instance_valid(hat):
		# The hat is more disciplined than the crab: it barely moves.
		hat.rotation.z = sin(time * 1.35 + 1.0) * 0.05
	if is_instance_valid(light):
		light.light_energy = 0.5 + maxf(0.0, sin(time * 2.2)) * 0.08
	if is_instance_valid(player) and not greeted and not greeting.is_empty():
		if player.global_position.distance_to(global_position) < 5.0:
			greeted = true
			has_look = false
			_say_from([greeting], false)


## Says the first line in `pool` that this visit has not heard. With
## `allow_repeat` false an exhausted pool stays quiet instead of looping the
## same joke at a child who is only trying to be friendly.
func _say_from(pool: Array, allow_repeat := true) -> bool:
	if pool.is_empty():
		return false
	var pick := -1
	for i in pool.size():
		var entry_id := String((pool[i] as Array)[0])
		if not seen.has(entry_id):
			pick = i
			break
	if pick < 0:
		if not allow_repeat:
			return false
		for i in pool.size():
			seen.erase(String((pool[i] as Array)[0]))
		pick = randi() % pool.size()
	var entry: Array = pool[pick]
	var id := String(entry[0])
	seen[id] = true
	snap = 0.45
	spoke.emit([id, String(entry[1])])
	return true
