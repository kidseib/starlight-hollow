class_name IslandOddities
extends Node3D

## The parts of each island that are a little wrong. Not objectives, not
## lessons: things a child can walk up to, poke, and be surprised by. Each one
## is world geometry with a real reaction, never a dialogue box that describes
## the reaction it did not animate.
##
## Grove: trees whisper, and a letter refuses to be caught.
## Falls: Wick's boiler pops its spring at whoever zaps it, and once he has had
##        to fix it, Honey and Wick have the argument they have been avoiding.
## Peaks: three chime stones answer each other and then something answers back.
## Glade: a sign rewrites itself when nobody is reading.
## Cove: the tide keeps leaving objects that should not be in an ocean.

signal narrated(line: Array)
signal contraption_popped
## A tide object finished sliding ashore. The Admiral reviews it wherever he is.
signal tide_arrived(kind: int, at: Vector3)
## The Falls two-hander started; the island makes its characters react.
signal duet_played

const WHISPERS := [
	["event-whisper-1", "Psst. The little bee knows more than she says."],
	["event-whisper-2", "We counted the stars last night. One of them was in a pocket."],
	["event-whisper-3", "Don't tell the tree. The tree worries."],
]
const POPS := [
	["event-falls-pop-1", "The boiler sneezes soot and apologises in brass."],
	["event-falls-pop-2", "A spring escapes. It was the only thing holding the lid on."],
	["event-falls-pop-3", "The gauge spins to a number that does not exist, then hides."],
]
const TIDES := [
	["event-cove-tide-1", "A bottle with no message inside. Somebody drank the message."],
	["event-cove-tide-2", "One boot. Warm. Facing the sea."],
	["event-cove-tide-3", "A starfish wearing a tiny hat. It will not explain the hat."],
]
## The one conversation in the game that is not the narrator talking to the
## child. Wick is literal, Honey deflects, and the last line belongs to the
## mystery: she has been counting something that does not stay put.
const DUET := [
	["event-duo-1", "Your bee keeps counting my rivets. She says it is for science."],
	["event-duo-2", "It is for me. Rivets stay where you put them."],
	["event-duo-3", "Everything stays where you bolt it. Stars do not bolt."],
	["event-duo-4", "No. They do not."],
	["event-duo-5", "Do not tell the tree I noticed."],
]
const SIGN_LINES := [
	"PLEASE DO NOT FEED THE WORDS.",
	"THE WORDS ARE FINE. FEED THEM.",
	"THIS SIGN IS UNDER NEW MANAGEMENT.",
	"NO RUNNING. NO SHOUTING. NO BEING READ.",
]

var zone := ""
var definition: Dictionary
var save: AdventureSave
var ground: Callable
var center := Vector3.ZERO
var player: Node3D
var time := 0.0

# Grove
var whisper_trees: Array[Dictionary] = []
var whisper_cool := 0.0
var letter: Node3D
var letter_home := Vector3.ZERO
var letter_fled := false
var letter_cool := 0.0

# Falls
var boiler: Node3D
var spring: Node3D
var gauge: Node3D
var boiler_light: OmniLight3D
var pop_cool := 0.0
var pop_count := 0
var duet_spot := Vector3.ZERO
var duet_done := false
var duet_queue: Array = []
var duet_at := 0.0
## The last line's own playing time, counted after it is released. The save flag
## is written when this runs out, not when the line is handed to the narrator.
var duet_hold := 0.0
## Postgame reactions, once per visit per island. Each oddity answers the Star
## Tree waking in its own vocabulary instead of all five sharing a narrator line.
var awake_played := {}

# Peaks
var chime_stones: Array[Dictionary] = []
var chime_played: Array[int] = []
var chime_cool := 0.0

# Glade
var sign_label: Label3D
var sign_node: Node3D
var sign_index := 0
var sign_at := 6.0

# Cove
var tide_cool := 6.0
var tide: Array[Dictionary] = []


func build(zone_id: String, progress: AdventureSave, ground_fn: Callable) -> void:
	zone = zone_id
	save = progress
	ground = ground_fn
	definition = progress.content.zones[zone]
	center = AdventureContent.vec(definition.center)
	match zone:
		"grove":
			_build_whisper_trees()
			_build_letter()
		"falls":
			_build_contraption()
			_arm_duet()
		"peaks":
			_build_chimes()
		"words":
			_build_sign()
		"cove":
			_build_tide()


## Somewhere to stand that is not in front of a lesson station: an oddity's zap
## target on the same collision layer as a sign would happily eat a child's zap
## meant for the lesson behind it.
func _spot(offset: Vector3, min_gap: float) -> Vector3:
	var at := center + offset
	var direction := offset.normalized() if offset.length() > 0.1 else Vector3.FORWARD
	for attempt in 7:
		var blocked := false
		for spec: Dictionary in definition.get("stations", []) + definition.get("puzzles", []):
			if not spec.has("at"):
				continue
			var point := AdventureContent.vec(spec.at)
			if Vector2(point.x - at.x, point.z - at.z).length() < min_gap:
				blocked = true
				break
		if not blocked:
			break
		at = center + offset + direction * (3.0 * (attempt + 1))
	at.y = float(ground.call(at.x, at.z))
	return at


func watch(target: Node3D) -> void:
	player = target


## A clear place to stand for anything built by the island rather than by this
## node: same rule as _spot(), one public door.
func clear_spot(offset: Vector3, min_gap: float) -> Vector3:
	return _spot(offset, min_gap)


## Where the capture harness should point to see this island's event. Returns
## world positions, so the harness never has to duplicate the placement rules.
func debug_spots() -> Array[Vector3]:
	var out: Array[Vector3] = []
	match zone:
		"grove":
			for item: Dictionary in whisper_trees:
				out.append((item.tree as Node3D).global_position)
		"falls":
			if is_instance_valid(boiler):
				out.append(boiler.global_position)
		"peaks":
			for item: Dictionary in chime_stones:
				out.append((item.node as Node3D).global_position)
		"words":
			if is_instance_valid(sign_node):
				out.append(sign_node.global_position)
		"cove":
			for item: Dictionary in tide:
				out.append((item.node as Node3D).global_position)
	return out


func tick(delta: float, explorer: Node3D) -> void:
	if player == null:
		player = explorer
	time += delta
	whisper_cool = maxf(0.0, whisper_cool - delta)
	letter_cool = maxf(0.0, letter_cool - delta)
	pop_cool = maxf(0.0, pop_cool - delta)
	tide_cool -= delta
	chime_cool = maxf(0.0, chime_cool - delta)
	match zone:
		"grove":
			_tick_whisper_trees(delta)
			_tick_letter(delta)
		"falls":
			_tick_contraption(delta)
			_tick_duet(delta)
		"peaks":
			_tick_chimes(delta)
		"words":
			_tick_sign(delta)
		"cove":
			_tick_tide(delta)


# --- Grove -----------------------------------------------------------------


func _build_whisper_trees() -> void:
	var bark := Scenery.material(Color("#5c4536"))
	var leaf := Scenery.material(Color("#6f9d68"))
	var dark := Scenery.material(Color("#241d2b"))
	var offsets := [Vector3(-7.0, 0, -4.0), Vector3(6.4, 0, 2.6), Vector3(1.8, 0, -9.2)]
	for i in offsets.size():
		var at := _spot(offsets[i], 5.5)
		var tree := Node3D.new()
		add_child(tree)
		tree.position = at
		Scenery.column(tree, 0.30, 3.3, Vector3(0, 1.65, 0), bark, 8)
		for j in 3:
			var angle := TAU * j / 3.0 + i
			var blob := Scenery.orb(tree, 0.92, Vector3(cos(angle) * 0.55, 3.35 + sin(angle * 1.3) * 0.22, sin(angle) * 0.55), leaf)
			blob.scale = Vector3(1.0, 0.78, 1.0)
		# A face in the bark: two knot eyes and a mouth that opens to speak. From
		# six metres a plain trunk with a slit in it read as scenery, not a creature.
		var pale := Scenery.material(Color("#e8dcc0"))
		for side in [-1.0, 1.0]:
			var eye := Scenery.orb(tree, 0.085, Vector3(0.13 * side, 1.92, 0.26), pale)
			eye.scale = Vector3(1.0, 1.15, 0.55)
			Scenery.orb(tree, 0.040, Vector3(0.13 * side, 1.92, 0.30), dark).scale = Vector3(1, 1, 0.5)
		var brow := Scenery.box(tree, Vector3(0.30, 0.03, 0.05), Vector3(0.02, 2.03, 0.27), dark)
		brow.rotation.z = -0.10
		var lips := Scenery.orb(tree, 0.21, Vector3(0, 1.52, 0.24), pale)
		lips.scale = Vector3(1.15, 0.13, 0.30)
		var mouth := Scenery.orb(tree, 0.17, Vector3(0, 1.52, 0.27), dark)
		mouth.scale = Vector3(1.15, 0.10, 0.35)
		whisper_trees.append({"tree": tree, "mouth": mouth, "open": 0.0, "line": i % WHISPERS.size()})


func _tick_whisper_trees(delta: float) -> void:
	if whisper_trees.is_empty():
		return
	for item: Dictionary in whisper_trees:
		var open: float = item.open
		if open > 0.0:
			item.open = maxf(0.0, open - delta)
			var mouth: MeshInstance3D = item.mouth
			mouth.scale = Vector3(1.15, 1.0 + sin(time * 9.0) * 0.22, 0.35)
		else:
			var mouth: MeshInstance3D = item.mouth
			mouth.scale = Vector3(1.15, 0.10, 0.35)
	if not is_instance_valid(player) or whisper_cool > 0.0:
		return
	for i in whisper_trees.size():
		var item: Dictionary = whisper_trees[i]
		var tree: Node3D = item.tree
		if player.global_position.distance_to(tree.global_position) > 6.2:
			continue
		whisper_cool = 16.0
		item.open = 1.4
		if _after_awake("grove", "event-grove-awake", "The whisper trees have stopped whispering. They are humming."):
			return
		var pool: Array = WHISPERS[int(item.line) % WHISPERS.size()]
		narrated.emit([String(pool[0]), String(pool[1])])
		return


func _build_letter() -> void:
	letter = Node3D.new()
	add_child(letter)
	letter_home = _spot(Vector3(3.6, 0, -4.4), 5.5) + Vector3(0, 1.35, 0)
	letter.position = letter_home
	var paper := Scenery.material(Color("#f6ead1"), 0.05)
	var ink := Scenery.material(Color("#3d3550"))
	Scenery.box(letter, Vector3(0.36, 0.03, 0.26), Vector3.ZERO, paper)
	for row in 3:
		Scenery.box(letter, Vector3(0.24, 0.012, 0.02), Vector3(0, 0.02, -0.07 + row * 0.06), ink)
	Scenery.box(letter, Vector3(0.10, 0.012, 0.02), Vector3(0.09, 0.02, -0.13), ink)
	var target := ZapTarget.new(Vector3(0.9, 0.9, 0.9))
	letter.add_child(target)
	target.zapped.connect(_flee_letter)


func _tick_letter(delta: float) -> void:
	if not is_instance_valid(letter):
		return
	letter.rotation.y += delta * 0.9
	if not letter_fled:
		letter.position.y = letter_home.y + sin(time * 2.1) * 0.09
	if letter_fled:
		letter_cool -= delta
		if letter_cool <= 0.0:
			letter_fled = false
			letter.visible = true
			letter.position = letter_home
		return
	if is_instance_valid(player) and player.global_position.distance_to(letter.global_position) < 4.6:
		_flee_letter()


func _flee_letter() -> void:
	if letter_fled or not is_instance_valid(letter):
		return
	letter_fled = true
	letter_cool = 9.0
	var away := letter.position - (player.global_position if is_instance_valid(player) else center)
	away.y = 0.0
	if away.length() < 0.2:
		away = Vector3(1, 0, 1)
	away = away.normalized() * 3.4
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(letter, "position", letter.position + away + Vector3.UP * 0.6, 0.55)
	# Never drive a live 3D basis to exactly zero: children that solve a
	# transform inverse (billboards, aim helpers) log a singular-basis error at
	# the instant it passes through zero.
	tween.tween_property(letter, "scale", Vector3.ONE * 0.01, 0.55)
	tween.chain().tween_callback(func() -> void:
		if is_instance_valid(letter):
			letter.visible = false
			letter.scale = Vector3.ONE
	)
	narrated.emit(["event-grove-letter", "The letter runs away. Letters are not supposed to have legs, or opinions."])


# --- Falls -----------------------------------------------------------------


func _build_contraption() -> void:
	var at: Vector3 = center + Vector3(4.4, 0, 3.0)
	if is_instance_valid(get_parent().get("landmark")):
		var landmark: Node3D = get_parent().get("landmark")
		at = landmark.position + Vector3(3.6, 0, 2.4)
		at.y = float(ground.call(at.x, at.z))
	else:
		at = _spot(Vector3(4.4, 0, 3.0), 6.0)
	boiler = Node3D.new()
	add_child(boiler)
	boiler.position = at
	boiler.rotation.y = atan2(center.x - at.x, center.z - at.z)
	var brass := Scenery.material(Color("#b58a4a"), 0.10)
	var iron := Scenery.material(Color("#5b5d6b"), 0.04)
	var copper := Scenery.material(Color("#c07a4a"), 0.08)
	var glass := Scenery.material(Color("#a8dfe8"), 0.35)
	Scenery.column(boiler, 0.52, 1.15, Vector3(0, 0.58, 0), copper, 12)
	Scenery.orb(boiler, 0.52, Vector3(0, 1.15, 0), copper).scale = Vector3(1, 0.55, 1)
	for band_y in [0.30, 0.92]:
		Scenery.ring(boiler, 0.53, 0.055, Vector3(0, band_y, 0), brass).rotation.x = PI * 0.5
	# A chimney and rivets: one vertical, one horizontal line is the difference
	# between a boiler and a painted post.
	Scenery.column(boiler, 0.11, 1.15, Vector3(-0.34, 1.85, -0.10), iron, 8)
	Scenery.column(boiler, 0.16, 0.10, Vector3(-0.34, 2.44, -0.10), brass, 8)
	Scenery.box(boiler, Vector3(1.22, 0.07, 0.07), Vector3(0, 1.20, 0), brass)
	Scenery.column(boiler, 0.10, 0.55, Vector3(0.30, 1.62, 0), iron, 8)
	Scenery.box(boiler, Vector3(0.62, 0.10, 0.10), Vector3(0.32, 1.90, 0), iron).rotation_degrees.z = -18.0
	for i in 3:
		Scenery.column(boiler, 0.035, 0.36, Vector3(-0.30, 0.25 + i * 0.03, 0.30 + i * 0.10), brass, 6)
	# The gauge, which is lying.
	gauge = Node3D.new()
	boiler.add_child(gauge)
	gauge.position = Vector3(0, 0.98, 0.44)
	Scenery.ring(gauge, 0.19, 0.035, Vector3.ZERO, brass)
	Scenery.column(gauge, 0.018, 0.15, Vector3(0, 0.07, 0.02), iron, 4)
	var lens := Scenery.orb(gauge, 0.15, Vector3(0, 0, 0.01), glass)
	lens.scale = Vector3(1, 1, 0.18)
	# The spring, which is the only thing holding the lid on.
	spring = Node3D.new()
	boiler.add_child(spring)
	spring.position = Vector3(0, 1.44, 0)
	for i in 4:
		var coil := Scenery.ring(spring, 0.16, 0.028, Vector3(0, i * 0.07, 0), brass)
		coil.rotation.x = PI * 0.5
	var lid := Scenery.column(spring, 0.20, 0.06, Vector3(0, 0.30, 0), iron, 10)
	lid.rotation.z = 0.04
	boiler_light = OmniLight3D.new()
	boiler_light.light_color = Color("#ffb066")
	boiler_light.light_energy = 0.0
	boiler_light.omni_range = 4.0
	boiler_light.position = Vector3(0, 0.8, 0.4)
	boiler.add_child(boiler_light)
	# 537 (D24): the click box wraps the boiler drum itself: the copper drum
	# (r 0.53 with its bands), the dome (top 1.436), the crossbar, the pipes and
	# the gauge that sticks out 0.63 on +Z. The old 2.0 x 2.2 x 1.6 box reached
	# 0.8 m out from the drum and swallowed the Falls sluice handle's target box
	# 0.3 m away, so a Leafwhisk click aimed at the golden handle from the wheel
	# side picked the boiler (no `whisk` meta) and silently did nothing. The thin
	# chimney and lever above the dome are not part of the box.
	var target := ZapTarget.new(Vector3(1.16, 1.46, 1.28))
	boiler.add_child(target)
	target.position = Vector3(0, 0.73, 0)
	target.zapped.connect(_pop_boiler)


func _tick_contraption(delta: float) -> void:
	if not is_instance_valid(boiler):
		return
	boiler_light.light_energy = maxf(0.0, boiler_light.light_energy - delta * 1.8)
	# A slow, wrong heartbeat while it waits to be poked.
	var pulse := 0.12 + maxf(0.0, sin(time * 1.7)) * 0.10
	boiler_light.light_energy = maxf(boiler_light.light_energy, pulse)
	if is_instance_valid(gauge):
		gauge.rotation.z = sin(time * 0.9) * 0.22


## The argument beside the boiler. It waits until the child has actually made
## the boiler pop, so the two of them are reacting to something that happened
## rather than performing at a passing child. One per save.
func _arm_duet() -> void:
	duet_done = save != null and save.story.has("wick-honey")
	var landmark: Node3D = get_parent().get("landmark")
	var base := landmark.position if is_instance_valid(landmark) else center
	duet_spot = base + Vector3(0.2, 0, 3.6)


func _tick_duet(delta: float) -> void:
	# Lines are released one at a time, by their own recorded length, so the
	# exchange keeps its rhythm even if the child zaps something between them.
	if not duet_queue.is_empty():
		duet_at -= delta
		if duet_at <= 0.0:
			var line: Array = duet_queue.pop_front()
			narrated.emit(SpeechPolicy.waiting([String(line[0]), String(line[1])]))
			duet_at = _line_length(String(line[0])) + 0.35
			# The save only records an argument the child actually heard out. A
			# travel in the middle clears the narrator's queue, so writing the
			# flag at the first line would lock away the payoff line for good.
			# The same is true of the last line: releasing it is not the same as
			# playing it, so the flag waits out the line's own length below. A
			# travel during the payoff replays the whole argument next visit
			# instead of silently remembering what was never heard.
			if duet_queue.is_empty():
				duet_hold = _line_length(String(line[0])) + 0.35
		return
	if duet_hold > 0.0:
		duet_hold -= delta
		if duet_hold <= 0.0 and save != null and not save.story.has("wick-honey"):
			save.story["wick-honey"] = true
			save.write()
		return
	if duet_done or pop_count == 0 or not is_instance_valid(player):
		return
	if player.global_position.distance_to(duet_spot) > 4.8:
		return
	duet_done = true
	duet_queue = DUET.duplicate(true)
	duet_at = 0.0
	duet_played.emit()


## A line that is not part of the argument has started playing, which means the
## argument's last line was cut before the child heard it. The flag must not be
## written: the next visit replays the whole thing instead of remembering a
## punchline nobody heard.
## True while the two-hander is still being performed. The island uses this to
## hold its practice stations' automatic greetings: a lesson that says hello in
## the middle of the argument cuts the last line and, since 10.8, that means the
## save correctly refuses to call the argument heard.
func performing() -> bool:
	return not duet_queue.is_empty() or duet_hold > 0.0


func note_line(id: String) -> void:
	if duet_hold <= 0.0 or id.begins_with("event-duo-"):
		return
	duet_hold = 0.0


## One answer per island, once per visit, for a save that has woken the tree.
## Returns true when it emitted a line, so the caller skips its ordinary one.
func _after_awake(key: String, id: String, text: String) -> bool:
	if save == null or not save.ended or awake_played.has(key):
		return false
	awake_played[key] = true
	narrated.emit([id, text])
	return true


func _line_length(id: String) -> float:
	var clip: AudioStream = save.content.clip(id) if save != null else null
	return clip.get_length() if clip != null else 3.4


func _pop_boiler() -> void:
	if pop_cool > 0.0 or not is_instance_valid(boiler):
		return
	pop_cool = 4.5
	pop_count += 1
	var pool: Array = POPS[(pop_count - 1) % POPS.size()]
	if not _after_awake("falls", "event-falls-awake", "The boiler pops twice without being asked. It is showing off."):
		narrated.emit([String(pool[0]), String(pool[1])])
	contraption_popped.emit()
	boiler_light.light_energy = 1.6
	if is_instance_valid(spring):
		var tween := create_tween()
		tween.tween_property(spring, "scale", Vector3(1.0, 2.1, 1.0), 0.12)
		tween.tween_property(spring, "position", spring.position + Vector3.UP * 0.34, 0.16)
		tween.tween_property(spring, "position", spring.position, 0.45).set_ease(Tween.EASE_OUT)
		tween.parallel().tween_property(spring, "scale", Vector3.ONE, 0.45)
	if is_instance_valid(gauge):
		gauge.rotation.z += randf_range(-2.4, 2.4)
	var steam := CPUParticles3D.new()
	steam.amount = 22
	steam.lifetime = 1.2
	steam.one_shot = true
	steam.explosiveness = 0.95
	steam.local_coords = false
	steam.direction = Vector3.UP
	steam.spread = 34.0
	steam.initial_velocity_min = 0.7
	steam.initial_velocity_max = 1.6
	steam.gravity = Vector3(0, 0.35, 0)
	steam.color = Color("#f4f0e6")
	var puff := SphereMesh.new()
	puff.radius = 0.09
	puff.height = 0.18
	puff.radial_segments = 5
	puff.rings = 3
	puff.material = Scenery.material(Color("#fffaf0"), 0.2)
	steam.mesh = puff
	boiler.add_child(steam)
	steam.position = Vector3(0.30, 1.95, 0)
	steam.emitting = true
	steam.finished.connect(steam.queue_free)


# --- Peaks -----------------------------------------------------------------


func _build_chimes() -> void:
	var offsets := [Vector3(-4.2, 0, 3.0), Vector3(0.4, 0, -5.2), Vector3(4.8, 0, 1.6)]
	var freqs := [392.0, 523.25, 659.25]
	var stone := Scenery.material(Color("#8f93b8"), 0.04)
	var glow := Scenery.material(Color("#b9e6ff"), 0.55)
	for i in offsets.size():
		var at := _spot(offsets[i], 6.5)
		var node := Node3D.new()
		add_child(node)
		node.position = at
		var tall := 1.35 + i * 0.42
		Scenery.column(node, 0.26, tall, Vector3(0, tall * 0.5, 0), stone, 9)
		var cap := Scenery.orb(node, 0.36, Vector3(0, tall, 0), glow)
		cap.scale = Vector3(1.0, 0.62, 1.0)
		# A floating chip of the same light, so the stone is noticeable from the
		# path before a child is close enough to read the cap.
		var halo := Scenery.orb(node, 0.11, Vector3(0, tall + 0.55, 0), glow)
		halo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var light := OmniLight3D.new()
		light.light_color = Color("#bfe9ff")
		light.light_energy = 0.0
		light.omni_range = 4.5
		light.position = Vector3(0, 1.1 + i * 0.28, 0)
		node.add_child(light)
		var player_audio := AudioStreamPlayer3D.new()
		player_audio.stream = _tone(freqs[i])
		player_audio.unit_size = 8.0
		player_audio.max_distance = 30.0
		player_audio.volume_db = -3.0
		node.add_child(player_audio)
		var target := ZapTarget.new(Vector3(1.3, 1.8, 1.3))
		node.add_child(target)
		target.position = Vector3(0, 0.9 + i * 0.28, 0)
		target.zapped.connect(_ping.bind(i))
		chime_stones.append({"node": node, "light": light, "audio": player_audio, "cap": cap, "lit": 0.0})


func _tick_chimes(delta: float) -> void:
	for item: Dictionary in chime_stones:
		var lit: float = item.lit
		if lit > 0.0:
			item.lit = maxf(0.0, lit - delta)
			(item.light as OmniLight3D).light_energy = lit * 1.4
		else:
			(item.light as OmniLight3D).light_energy = 0.0
	if chime_played.size() >= 3 and chime_cool <= 0.0:
		chime_played.clear()


func _ping(index: int) -> void:
	if index < 0 or index >= chime_stones.size():
		return
	var item: Dictionary = chime_stones[index]
	item.lit = 1.3
	(item.audio as AudioStreamPlayer3D).play()
	if chime_played.has(index):
		return
	chime_played.append(index)
	if chime_played.size() < 3:
		return
	chime_cool = 5.0
	# Three notes and then something answers with a fourth, from further away.
	if not _after_awake("peaks", "event-peaks-awake", "The fourth note is back. This time it is in tune."):
		narrated.emit(["event-peaks-signal", "Three notes. Something far off answers with a fourth, and it is not an echo."])
	var timer := get_tree().create_timer(0.7)
	timer.timeout.connect(func() -> void:
		if not is_instance_valid(self):
			return
		var answer := AudioStreamPlayer3D.new()
		answer.stream = _tone(880.0)
		answer.unit_size = 20.0
		answer.max_distance = 60.0
		answer.volume_db = -8.0
		add_child(answer)
		answer.global_position = globals_position_far()
		answer.play()
		answer.finished.connect(answer.queue_free)
	)


func globals_position_far() -> Vector3:
	return center + Vector3(0, 14, -26)


## A small, clean bell: sine with a fast attack and a soft tail. Generated once
## at load, so the island stays offline and needs no extra asset.
func _tone(freq: float) -> AudioStreamWAV:
	var rate := 22050
	var seconds := 0.9
	var count := int(rate * seconds)
	var data := PackedByteArray()
	data.resize(count * 2)
	for i in count:
		var t := float(i) / rate
		var env := minf(1.0, t / 0.008) * exp(-t * 5.2)
		var wobble := sin(TAU * freq * t) * 0.7 + sin(TAU * freq * 2.01 * t) * 0.2
		data.encode_s16(i * 2, int(clampf(wobble * env * 0.42, -1.0, 1.0) * 32767.0))
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = rate
	wav.stereo = false
	wav.data = data
	return wav


# --- Glade -----------------------------------------------------------------


func _build_sign() -> void:
	var at := _spot(Vector3(3.4, 0, 4.2), 5.5)
	var post := Node3D.new()
	add_child(post)
	post.position = at
	sign_node = post
	var wood := Scenery.material(Color("#7a5236"))
	Scenery.column(post, 0.09, 1.6, Vector3(0, 0.8, 0), wood, 7)
	Scenery.box(post, Vector3(1.35, 0.72, 0.09), Vector3(0, 1.62, 0), wood)
	sign_label = Label3D.new()
	sign_label.text = SIGN_LINES[0]
	sign_label.font_size = 64
	sign_label.pixel_size = 0.0042
	sign_label.outline_size = 14
	sign_label.modulate = Color("#fff3d9")
	sign_label.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	sign_label.no_depth_test = false
	post.add_child(sign_label)
	sign_label.position = Vector3(0, 1.63, 0.07)
	sign_label.rotation_degrees.x = -6.0
	var target := ZapTarget.new(Vector3(1.5, 1.0, 0.8))
	post.add_child(target)
	target.position = Vector3(0, 1.6, 0.2)
	target.zapped.connect(_sign_zapped)


func _tick_sign(delta: float) -> void:
	if not is_instance_valid(sign_label):
		return
	sign_at -= delta
	if sign_at > 0.0:
		return
	sign_at = 3.6
	# Only rewrite while nobody is reading: the joke is that a child catches it
	# changing, never that it changes in front of them mid-sentence.
	if is_instance_valid(player) and is_instance_valid(sign_node) and player.global_position.distance_to(sign_node.global_position) < 6.5:
		return
	sign_index = (sign_index + 1) % SIGN_LINES.size()
	sign_label.text = SIGN_LINES[sign_index]


func _sign_zapped() -> void:
	# The sign has no voice, so its answer to the ending is written on it. Once
	# per visit; after that it goes back to arguing with itself.
	if save != null and save.ended and not awake_played.has("words") and is_instance_valid(sign_label):
		awake_played["words"] = true
		sign_label.text = "THE TREE IS AWAKE.\nMIND THE STARS."
		return
	sign_index = (sign_index + 1) % SIGN_LINES.size()
	if is_instance_valid(sign_label):
		sign_label.text = SIGN_LINES[sign_index]
	narrated.emit(["event-glade-sign", "The sign has changed its mind. It insists it has always said that."])


# --- Cove ------------------------------------------------------------------


func _build_tide() -> void:
	# The first thing should already be sliding in when a child arrives, not
	# after they have given up watching the water.
	tide_cool = 0.4


## Piece 227: a zone that comes back from the cache still holds what its oddities
## were doing when the child left. Every oddity keeps its own state on its own
## nodes, which is what a return should show — except the tide, which mints props
## at a random spot in a random shape every time. A cached cove would return the
## props of the previous visit, half-way through their life, where a rebuild
## would leave the shore empty and then send one in. Clearing them is what a
## rebuild's own start looks like, so this is a re-mint, not a reset of anything
## the child did.
func refresh_visit() -> void:
	if zone != "cove":
		return
	for item: Dictionary in tide.duplicate():
		var node: Node3D = item.node
		if is_instance_valid(node):
			node.queue_free()
	tide.clear()
	tide_cool = 0.4


func _tick_tide(delta: float) -> void:
	for item: Dictionary in tide.duplicate():
		var node: Node3D = item.node
		if not is_instance_valid(node):
			tide.erase(item)
			continue
		item.life -= delta
		item.bob += delta
		node.position.y = item.base_y + sin(item.bob * 1.6) * 0.05
		if item.life <= 0.0:
			tide.erase(item)
			_drift_out(node)
	if tide_cool > 0.0:
		return
	tide_cool = 13.0
	if tide.size() >= 2:
		return
	_spawn_tide()


func _spawn_tide() -> void:
	var angle := randf() * TAU
	var radius := randf_range(7.0, 10.0)
	# Same rule as every other oddity: never place a zap target in a lesson
	# corridor, or it eats the zap meant for the sign behind it.
	var at := _spot(Vector3(cos(angle) * radius, 0, sin(angle) * radius), 7.0)
	at.y += 0.2
	var node := Node3D.new()
	add_child(node)
	node.position = at
	node.scale = Vector3.ONE * 1.7
	var kind := randi() % 3
	var paper := Scenery.material(Color("#e8d9c0"))
	var wood := Scenery.material(Color("#7d5a3c"))
	var glass := Scenery.material(Color("#8fc7c9"), 0.3)
	var red := Scenery.material(Color("#d2705a"))
	match kind:
		0:
			Scenery.column(node, 0.13, 0.44, Vector3(0, 0.22, 0), glass, 8)
			Scenery.column(node, 0.05, 0.20, Vector3(0, 0.52, 0), glass, 6)
			Scenery.orb(node, 0.06, Vector3(0, 0.64, 0), wood)
		1:
			Scenery.box(node, Vector3(0.42, 0.30, 0.20), Vector3(0, 0.18, 0), wood)
			Scenery.box(node, Vector3(0.30, 0.34, 0.18), Vector3(0.02, 0.48, 0), red)
		2:
			for i in 5:
				var spoke := Scenery.orb(node, 0.11, Vector3(cos(i * TAU / 5.0) * 0.22, 0.12, sin(i * TAU / 5.0) * 0.22), red)
				spoke.scale = Vector3(1.0, 0.45, 1.0)
			Scenery.box(node, Vector3(0.24, 0.03, 0.24), Vector3(0, 0.24, 0), paper)
	var target := ZapTarget.new(Vector3(1.0, 1.0, 1.0))
	node.add_child(target)
	target.position = Vector3(0, 0.3, 0)
	var pool: Array = TIDES[kind]
	target.zapped.connect(func() -> void:
		if not _after_awake("cove", "event-cove-awake", "The tide is returning things now. The sea looks embarrassed."):
			narrated.emit([String(pool[0]), String(pool[1])])
		_drift_out(node)
	)
	# Slide in from the water rather than appearing.
	var from := at + Vector3(sin(angle), 0, -cos(angle)) * 5.0
	node.position = from
	var tween := create_tween()
	tween.tween_property(node, "position", at, 2.0).set_trans(Tween.TRANS_SINE)
	tide.append({"node": node, "life": 26.0, "base_y": at.y, "bob": 0.0})
	tide_arrived.emit(kind, at)


func _drift_out(node: Node3D) -> void:
	if not is_instance_valid(node):
		return
	for item: Dictionary in tide.duplicate():
		if item.node == node:
			tide.erase(item)
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(node, "position", node.position + Vector3(0, -0.25, 0), 0.6)
	tween.tween_property(node, "scale", Vector3(0.1, 0.1, 0.1), 0.6)
	tween.chain().tween_callback(node.queue_free)
