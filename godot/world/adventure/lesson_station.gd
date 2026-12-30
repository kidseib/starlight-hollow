class_name LessonStation
extends Node3D

const HOLLOW_LANTERN := preload("res://assets/models/wishing_lantern.glb")
## 683: the reach a child gets when standing at a carry stand, built from what
## the child sees: the stand's stone rim + the child's body capsule (radius
## 0.33 m, godot/player/explorer.tscn) + one child's step (0.45 m). Touching
## the hollow (rim 0.76 m) puts the child's centre at 1.09 m; the old 1.35 m
## gave only 0.26 m beyond contact, less than one step, so a child who stopped
## 1.386 m from the hollow (qa_first_five failing run) held the right stone in
## front of it and nothing counted. Same rule for the loose stones (plinth
## 0.34 m): 0.34 + 0.33 + 0.45 = 1.12 m (was 0.95 m).
const CHILD_STEP := 0.45
const CHILD_BODY_RADIUS := 0.33
const HOLLOW_RIM_RADIUS := 0.76
const STONE_RIM_RADIUS := 0.34
const PICKUP_REACH := STONE_RIM_RADIUS + CHILD_BODY_RADIUS + CHILD_STEP
const DEPOSIT_REACH := HOLLOW_RIM_RADIUS + CHILD_BODY_RADIUS + CHILD_STEP

signal narrated(line: Array)
signal completed(lesson: LessonStation)
signal page_turned(id: String, page: int)
signal advanced(lesson: LessonStation, step: int)

var definition: Dictionary
var catalog: AdventureContent
var accent: Color
var solved := false
var prompted := false
var progress := 0
var misses := 0
var total_misses := 0
var help_after := 2
var targets: Array[ZapTarget] = []
var tiles: Array[MeshInstance3D] = []
var icons: Array[Sprite3D] = []
var markers: Array[MeshInstance3D] = []
var beacon: MeshInstance3D
var idle_surface: Material
var bright_surface: Material
var dim_surface: Material
var narrowed: Array[int] = []
var time := 0.0
var show_step := -1
var moving := false
var choice_home: Array[Vector3] = []
var wait := 0.0
var watching := false
var feedback := 0.0
var sign_icon: Sprite3D
var practice_ring: MeshInstance3D
var solve_player: AudioStreamPlayer3D
var center_target: ZapTarget
var page := 0
var round_ask: Array = []
## The authored row, kept so a solved station can be replayed with a fresh
## layout without changing the question or ever paying a second reward.
var base_choices: Array = []
var visit_seed := 0
var practice := false
var practice_rounds := 0
var choices: Array
var answers: Array
var section := 0
var beat_player: AudioStreamPlayer3D
var beat_audio := {}
var focused := true
var focus_layers := {}
## 445: the Cove booths are restyled as five harbour looks (frame colour plus
## small trim pieces on the beam and the base). -1 means the plain wood booth
## every other zone keeps. Set before add_child().
var harbour_look := -1
var harbour_trim := -1
var harbour_wood := Color.WHITE
## Non-empty when this stop teaches by doing instead of by zapping an answer
## row. "carry" lessons put loose stones in the world and ask the child to bring
## the right one to the hollow; "step" lessons put letter stones on the ground
## and ask for them in order. Both keep the same save id, reward and signals.
var physical := ""
var fixture: Node3D
var item_nodes: Array[Node3D] = []
var item_icons: Array[Sprite3D] = []
var item_targets: Array[ZapTarget] = []
var item_homes: Array[Vector3] = []
var item_keys: Array[String] = []
var item_placed: Array[bool] = []
var carrying := -1
var sockets: Array[Node3D] = []
var socket_icons: Array[Sprite3D] = []
var socket_rings: Array[MeshInstance3D] = []
var step_pads: Array[MeshInstance3D] = []
var step_materials: Array[Material] = []
var step_latch := -1
var echo_started := false
var echo_wait := 0.0
var echo_show := -1
var echo_index := 0
var chime: AudioStreamPlayer3D
var answer_sparkle: CPUParticles3D
## The rising solve bell is generated from constants, not content. Rebuilding
## 12,480 samples of three-note audio on every solve put a 47 ms CPU spike on
## the lesson's success frame. Build it once per process and share it.
static var _chime_cache: AudioStreamWAV
## Feedback tones are generated per (frequency, length, noise). The carry
## lessons ask for the same handful every round, so synthesize each variant
## once at load instead of on the frame the child picks up or deposits a stone.
static var _tone_cache := {}


func setup(data: Dictionary, content: AdventureContent, color: Color, finished: bool, saved_page := 0, seed_override := 0) -> void:
	definition = data
	catalog = content
	accent = color
	solved = finished
	page = saved_page
	base_choices = definition.choices.duplicate(true)
	visit_seed = seed_override if seed_override != 0 else (Time.get_ticks_usec() ^ hash(definition.id))
	choices = PuzzleVariety.remix(definition, base_choices, visit_seed)
	answers = definition.answers.duplicate()
	physical = str(data.get("physical", ""))
	moving = bool(data.get("moving", false))
	if definition.kind == "pages":
		choices = PuzzleVariety.remix(definition, definition.rounds[page].choices, visit_seed + page * 131, page)
		answers = [definition.rounds[page].answer]
	position = AdventureContent.vec(data.at)
	rotation.y = data.yaw


func _ready() -> void:
	_chime_stream()
	_warm_tones()
	_build_answer_sparkle()
	_settle_on_ground()
	_add_base_collision()
	var wood_color := Color("#8a5b3c")
	var leaf_color := Color("#5c9a5e")
	if harbour_look >= 0:
		harbour_trim = harbour_look % 5
		match harbour_trim:
			0:
				wood_color = Color("#6f5a3e")
				leaf_color = Color("#d9c38b")
			1:
				wood_color = Color("#3f7d84")
				leaf_color = Color("#ffe2b0")
			2:
				wood_color = Color("#8a5b3c")
				leaf_color = Color("#ffcf7a")
			3:
				wood_color = Color("#3f4f7a")
				leaf_color = Color("#fff1cf")
			_:
				wood_color = Color("#6d5a8a")
				leaf_color = Color("#b9e7ff")
	harbour_wood = wood_color
	var wood := Scenery.material(wood_color)
	var stone := Scenery.material(Color("#b9aa92"))
	var ink := Scenery.material(Color("#3e342f"))
	var cream := Scenery.material(Color("#fff1cf"))
	idle_surface = cream
	bright_surface = Scenery.material(Color("#ffd36e"), 0.8)
	dim_surface = Scenery.material(Color("#c9bda8"))
	solve_player = AudioStreamPlayer3D.new()
	solve_player.name = "SolveChime"
	solve_player.unit_size = 8.0
	add_child(solve_player)
	Scenery.column(self, 2.48, 0.22, Vector3(0, 0.09, 0), ink)
	Scenery.column(self, 2.31, 0.1, Vector3(0, 0.23, 0), stone)
	Scenery.ring(self, 2.25, 0.08, Vector3(0, 0.28, 0), wood)
	# The board sits above the answer row and has its own compact hitbox. The
	# old 1.6 m-tall box overlapped the middle card, so a child aiming at the
	# board could hit the card instead and never start the replay.
	center_target = ZapTarget.new(Vector3(1.45, 0.92, 0.58))
	add_child(center_target)
	center_target.position = Vector3(0, 3.30, 0)
	center_target.set_meta("whisk", true)  # 534: a Leafwhisk click reads the sign too.
	center_target.zapped.connect(_on_sign)
	var center_card := FaceCamera.new()
	center_target.add_child(center_card)
	Scenery.orb(center_card, 0.79, Vector3.ZERO, ink).scale.z = 0.33
	sign_icon = Scenery.picture(center_card, catalog.glyph(definition.sign), 1.63, Vector3(0, 0, 0.36), false)
	# A solved board wears a gold "again" ring. The prompt names the sign; the
	# ring makes the replay affordance visible before a child can read.
	practice_ring = Scenery.ring(center_card, 1.02, 0.05, Vector3(0, 0, 0.08), Scenery.material(Color("#ffe6a1"), 0.9))
	practice_ring.rotation.x = PI * 0.5
	practice_ring.visible = false

	# The old floating triangle above every station read as litter on the
	# horizon. A little timber frame with a hanging lantern marks the same
	# "this one is live" beacon in the world instead of in mid-air.
	var beam_y := 3.55
	for side in [-1.0, 1.0]:
		Scenery.column(self, 0.11, beam_y, Vector3(side * 1.62, beam_y * 0.5, -0.9), wood, 8)
		Scenery.orb(self, 0.17, Vector3(side * 1.62, beam_y + 0.06, -0.9), stone)
	Scenery.box(self, Vector3(3.62, 0.16, 0.20), Vector3(0, beam_y, -0.9), wood)
	Scenery.box(self, Vector3(3.30, 0.10, 0.26), Vector3(0, beam_y + 0.14, -0.9), stone)
	var leaf_mat := Scenery.material(leaf_color)
	for i in 7:
		var leaf := Scenery.orb(self, 0.10, Vector3(-1.55 + i * 0.52, beam_y + 0.27 + sin(i * 1.7) * 0.07, -0.9), leaf_mat)
		leaf.scale = Vector3(1.35, 0.55, 0.75)
	Scenery.column(self, 0.018, 0.42, Vector3(0, beam_y - 0.22, -0.9), stone, 5)
	beacon = Scenery.orb(self, 0.20, Vector3(0, beam_y - 0.55, -0.9), bright_surface)
	Scenery.ring(self, 0.24, 0.035, Vector3(0, beam_y - 0.34, -0.9), stone)
	Scenery.ring(self, 0.17, 0.03, Vector3(0, beam_y - 0.78, -0.9), stone)
	# A worn moss ring and two stepping stones seat the booth on the ground.
	Scenery.column(self, 2.62, 0.035, Vector3(0, 0.005, 0), Scenery.material(Color("#6f9b58"))).scale.z = 0.82
	for i in 2:
		var step := Scenery.column(self, 0.42, 0.06, Vector3((i - 0.5) * 0.62, 0.03, 1.52 + i * 0.42), stone, 7)
		step.scale.z = 0.62
	# The pattern is the question, so it must exist for a body verb too. The old
	# physical early return dropped it, which would have turned "what comes
	# next?" into an unanswerable guess.
	if harbour_trim >= 0:
		_build_harbour_trim(wood, stone, ink)
	_build_pattern_card()
	if not physical.is_empty():
		_build_physical()
		if solved:
			_finish_physical()
		return
	var count: int = choices.size()
	if definition.kind == "pages":
		for item: Dictionary in definition.rounds:
			count = maxi(count, item.choices.size())
	for i in count:
		var at := Vector3((i - (count - 1) * 0.5) * 1.62, 2.32, 0.77)
		var target := ZapTarget.new(Vector3(1.38, 1.04, 1.10))
		add_child(target)
		target.position = at
		choice_home.append(at)
		target.set_meta("whisk", true)  # 534: a Leafwhisk click picks a card too.
		target.zapped.connect(select.bind(i))
		targets.append(target)
		Scenery.column(self, 0.13, 1.82, Vector3(at.x, 0.93, at.z), wood, 8)
		var card := FaceCamera.new()
		target.add_child(card)
		Scenery.ring(card, 0.79, 0.055, Vector3(0, 0, 0.02), wood)
		tiles.append(Scenery.orb(card, 0.72, Vector3.ZERO, idle_surface))
		tiles.back().scale.z = 0.52
		Scenery.orb(card, 0.64, Vector3(0, 0, 0.045), ink).scale.z = 0.52
		icons.append(Scenery.picture(card, catalog.glyph(choices[mini(i, choices.size() - 1)].glyph), 1.18, Vector3(0, 0, 0.39), false))
	if definition.kind in ["sequence", "memory", "rhythm"]:
		for i in definition.answers.size():
			var x: float = (i - (definition.answers.size() - 1) * 0.5) * 0.42
			markers.append(Scenery.orb(self, 0.12, Vector3(x, 2.35, 0.91), ink))
	if definition.kind == "pages":
		_set_page()
	if definition.kind == "rhythm":
		beat_player = AudioStreamPlayer3D.new()
		add_child(beat_player)
		beat_player.unit_size = 6
		beat_audio = {"clap": _beat_tone(183.0, 0.20, 0.84), "stomp": _beat_tone(64.0, 0.27, 0.28),
			"tap": _beat_tone(710.0, 0.12, 0.45)}
	if solved:
		_finish_visuals()


## 445: small harbour trims fixed to the beam and the base of a Cove booth.
## Decoration only: no hitboxes and no colliders, so every station interaction,
## approach line and save id is unchanged. Each look has its own silhouette so
## the eight booths stop reading as eight identical boxes.
func _build_harbour_trim(wood: Material, stone: Material, ink: Material) -> void:
	var made: Array[MeshInstance3D] = []
	match harbour_trim:
		0:
			# Net mender: rope coil on the beam and three coral net floats.
			for i in 3:
				made.append(Scenery.orb(self, 0.13, Vector3(-1.25 + i * 1.25, 3.58, -0.86), Scenery.material(Color("#e46c74"))))
			var coil := Scenery.ring(self, 0.30, 0.07, Vector3(1.95, 1.32, -0.82), Scenery.material(Color("#d9c38b")))
			coil.rotation.x = PI * 0.5
			made.append(coil)
			made.append(Scenery.column(self, 0.05, 1.05, Vector3(1.95, 0.78, -0.84), wood, 6))
		1:
			# Shell stall: three scallop shells on the beam and a dish ring.
			for i in 3:
				var shell := Scenery.orb(self, 0.15, Vector3(-1.3 + i * 1.3, 3.58, -0.86), Scenery.material(Color("#ffd9b0") if i != 1 else Color("#ffb9a8")))
				shell.scale = Vector3(1.25, 0.55, 0.6)
				made.append(shell)
			var dish := Scenery.ring(self, 0.42, 0.06, Vector3(-1.9, 0.10, 0.7), Scenery.material(Color("#ffe2b0")))
			dish.rotation.x = PI * 0.5
			made.append(dish)
			made.append(Scenery.orb(self, 0.16, Vector3(-1.9, 0.14, 0.7), Scenery.material(Color("#ffb9a8"))))
		2:
			# Lantern keeper: two little warm paper lanterns hang under the beam.
			for side in [-1.0, 1.0]:
				made.append(Scenery.column(self, 0.018, 0.30, Vector3(side * 1.05, 3.42, -0.86), stone, 5))
				made.append(Scenery.orb(self, 0.15, Vector3(side * 1.05, 3.18, -0.86), Scenery.material(Color("#ffd36e"), 0.85)))
				made.append(Scenery.ring(self, 0.16, 0.03, Vector3(side * 1.05, 3.32, -0.86), stone))
		3:
			# Mast and sail: a cream sail pair on a short centre mast.
			made.append(Scenery.column(self, 0.035, 0.55, Vector3(0, 3.85, -0.9), wood, 6))
			for side in [-1.0, 1.0]:
				var sail := Scenery.box(self, Vector3(0.82, 0.40, 0.06), Vector3(side * 0.50, 3.62, -0.88), Scenery.material(Color("#fff1cf")))
				sail.rotation.z = side * 0.14
				made.append(sail)
			made.append(Scenery.orb(self, 0.09, Vector3(0, 4.16, -0.9), Scenery.material(Color("#ffd36e"), 0.6)))
		_:
			# Tide chart: three pale wave beads on the beam and two ink rings.
			for i in 3:
				made.append(Scenery.orb(self, 0.12, Vector3(-1.2 + i * 1.2, 3.60, -0.86), Scenery.material(Color("#a9d8ff"), 0.25)))
			for i in 2:
				var arc := Scenery.ring(self, 0.34 - i * 0.09, 0.05, Vector3(-1.75, 0.08, 0.75 + i * 0.16), ink)
				arc.rotation.x = PI * 0.5
				made.append(arc)
	for i in made.size():
		made[i].name = "HarbourTrim%d" % i


func _build_pattern_card() -> void:
	if definition.pattern.is_empty():
		return
	var pattern_card := FaceCamera.new()
	pattern_card.name = "PatternCard"
	add_child(pattern_card)
	pattern_card.position = Vector3(0, 2.58, 0.20)
	for i in definition.pattern.size():
		Scenery.picture(pattern_card, catalog.glyph(definition.pattern[i]), 0.86,
			Vector3((i - (definition.pattern.size() - 1) * 0.5) * 0.96, 0, 0.73), false)


func _build_physical() -> void:
	if solved:
		progress = answers.size()
	chime = AudioStreamPlayer3D.new()
	chime.unit_size = 7
	add_child(chime)
	if physical == "step":
		_build_step_stones()
	elif physical == "echo":
		_build_echo_pads()
	else:
		_build_carry_stones()
	_build_hollow_props()


## The Hollow lessons promise lanterns, bells and a moth in their spoken lines.
## The shared carry/step body built only generic stones, so the promise was not
## visible. These are authored code props with no hitboxes: the body verb still
## owns the interaction, while the thing the line names is in the world.
func _build_hollow_props() -> void:
	match str(definition.get("id", "")):
		"hollow-lantern-pattern":
			_hollow_lantern_row(3, Vector3(0, 1.28, -1.62), Color("#a9d8ff"))
		"hollow-wish-count":
			_hollow_lantern_row(4, Vector3(0, 1.10, 4.55), Color("#ffd98d"))
		"hollow-lantern-count":
			_hollow_lantern_row(3, Vector3(0, 1.16, 4.25), Color("#ffcf9d"))
		"hollow-bell-sequence":
			_hollow_bell_row()
		"hollow-moth-word":
			_hollow_moth()


func _hollow_lantern_row(count: int, base: Vector3, color: Color) -> void:
	var metal := Scenery.material(Color("#6c5a55"))
	var glow := Scenery.material(color, 0.60)
	for i in count:
		var x := (float(i) - (count - 1) * 0.5) * 1.34
		Scenery.column(self, 0.055, 1.06, base + Vector3(x, -0.62, 0), metal, 6)
		var lantern := HOLLOW_LANTERN.instantiate() as Node3D
		add_child(lantern)
		lantern.position = base + Vector3(x, 0.10, 0)
		lantern.scale = Vector3.ONE * 0.34
		var paper := lantern.find_child("Paper", true, false) as MeshInstance3D
		if paper != null:
			paper.material_override = glow
		Scenery.orb(self, 0.055, base + Vector3(x, -0.43, 0), glow)


func _hollow_bell_row() -> void:
	var metal := Scenery.material(Color("#d8b56a"), 0.32)
	var dark := Scenery.material(Color("#4c3b32"))
	for i in step_pads.size():
		var pad := step_pads[i]
		var at := pad.position + Vector3(0, 0.0, 0.62)
		Scenery.column(self, 0.045, 0.94, at + Vector3(0, 0.47, 0), dark, 6)
		var bell_mesh := CylinderMesh.new()
		bell_mesh.top_radius = 0.10
		bell_mesh.bottom_radius = 0.23
		bell_mesh.height = 0.34
		bell_mesh.radial_segments = 14
		Scenery.place(self, bell_mesh, at + Vector3(0, 1.12, 0), metal)
		var lip := TorusMesh.new()
		lip.inner_radius = 0.19
		lip.outer_radius = 0.235
		Scenery.place(self, lip, at + Vector3(0, 0.955, 0), metal)


func _hollow_moth() -> void:
	var wing := Scenery.material(Color("#f6e6b8"), 0.42)
	var body := Scenery.material(Color("#745862"))
	var at := Vector3(0, 1.72, 1.55)
	Scenery.orb(self, 0.055, at, body).scale = Vector3(0.7, 1.0, 1.6)
	for side in [-1.0, 1.0]:
		var panel := Scenery.orb(self, 0.20, at + Vector3(side * 0.17, 0.02, 0), wing)
		panel.scale = Vector3(1.0, 0.08, 0.72)
		panel.rotation.z = side * 0.28
	Scenery.orb(self, 0.045, at + Vector3(0, 0.15, -0.45), Scenery.material(Color("#fff8cf"), 0.85))


func _build_carry_stones() -> void:
	var stone := Scenery.material(Color("#b9aa92"))
	var wood := Scenery.material(Color("#8a5b3c"))
	var moss := Scenery.material(Color("#6f9b58"))
	var gold := Scenery.material(Color("#ffd36e"), 0.5)
	var dim := Scenery.material(Color("#cfc6b6"))
	fixture = Node3D.new()
	fixture.name = "SortingHollow"
	add_child(fixture)
	# 462: the stone base's bottom cap sat in the same plane as a batched stone
	# disc at ground height (1,743 cm2 at 0.00 mm in each of the six Cove
	# stations). 4 mm lift puts the cap off that plane; it is under the base rim.
	fixture.position = Vector3(0, 0.004, 2.55)
	Scenery.column(fixture, 0.76, 0.26, Vector3(0, 0.13, 0), stone, 14)
	Scenery.column(fixture, 0.64, 0.09, Vector3(0, 0.30, 0), wood, 14)
	var lip := Scenery.ring(fixture, 0.67, 0.05, Vector3(0, 0.35, 0), moss)
	lip.rotation.x = PI * 0.5
	var count: int = answers.size()
	for i in count:
		var x: float = (float(i) - (count - 1) * 0.5) * 0.74
		var ring := Scenery.ring(fixture, 0.23, 0.045, Vector3(x, 0.40, 0), gold)
		ring.rotation.x = PI * 0.5
		socket_rings.append(ring)
		var card := FaceCamera.new()
		fixture.add_child(card)
		card.position = Vector3(x, 0.96, -0.05)
		Scenery.orb(card, 0.37, Vector3.ZERO, dim).scale.z = 0.20
		socket_icons.append(Scenery.picture(card, catalog.glyph(_answer_glyph(i)), 0.62, Vector3(0, 0, 0.07), false))
	# The loose stones ring the clearing at 4.8 m. The hollow sits at 2.55 m,
	# so the nearest stone home is 2.80 m from the hollow, more than the pickup
	# plus the deposit reach (PICKUP_REACH 1.12 + DEPOSIT_REACH 1.54 = 2.66). A
	# child cannot pick a stone up and have it delivered in the same step; the
	# centre stone is beyond the hollow, not on the way in.
	var spread := 60.0 if choices.size() > 1 else 0.0
	for i in choices.size():
		var angle := deg_to_rad((float(i) - (choices.size() - 1) * 0.5) * spread)
		var home := Vector3(sin(angle) * 4.8, 0.62, cos(angle) * 4.8 + 0.55)
		Scenery.column(self, 0.27, 0.18, Vector3(home.x, 0.09, home.z), stone, 9)
		Scenery.ring(self, 0.30, 0.035, Vector3(home.x, 0.20, home.z), moss)
		var node := Node3D.new()
		node.name = "LooseStone%d" % i
		add_child(node)
		node.position = home
		# A flat rune stone with a camera-facing glyph. The old sphere read as an
		# egg and its letter turned away whenever the idle spin came round.
		Scenery.column(node, 0.34, 0.10, Vector3.ZERO, Scenery.material(Color("#efe0c4"), 0.12), 18)
		item_icons.append(Scenery.picture(node, catalog.glyph(int(choices[i].glyph)), 0.56, Vector3(0, 0.18, 0), true))
		var target := ZapTarget.new(Vector3(1.2, 1.3, 1.2))
		node.add_child(target)
		target.set_meta("whisk", true)  # 534: a Leafwhisk click picks up a loose stone too.
		target.zapped.connect(_pick_up.bind(i))
		item_nodes.append(node)
		item_targets.append(target)
		item_homes.append(home)
		item_keys.append(str(choices[i].key))
		item_placed.append(false)


## 594 (item 12): the dusk lands whose small pale targets need the extra
## contrast help: Pattern Peaks (day, pink/brown ground: dark ink ring) and
## Lantern Hollow (night ground: warm rim light).
func _peaks_land() -> bool:
	return str(definition.get("id", "")).begins_with("peaks-")


func _hollow_land() -> bool:
	return str(definition.get("id", "")).begins_with("hollow-")


func _build_step_stones() -> void:
	var stone := Scenery.material(Color("#b9aa92"))
	var wood := Scenery.material(Color("#8a5b3c"))
	var gold := Scenery.material(Color("#ffd36e"), 0.5)
	# A fan sweeping to the right of the booth. Nothing lands on the walk-up
	# line, so a child arriving at the sign cannot answer by accident.
	for i in choices.size():
		var angle := deg_to_rad(50.0 + i * 40.0)
		var at := Vector3(sin(angle) * 3.3, 0.0, cos(angle) * 3.3 + 0.15)
		var surface := Scenery.material(accent.lerp(Color("#fff1c9"), 0.35 + 0.15 * (i % 2)), 0.18)
		var pad := Scenery.column(self, 0.62, 0.10, at + Vector3(0, 0.05, 0), surface, 24)
		step_pads.append(pad)
		step_materials.append(surface)
		var halo := Scenery.ring(self, 0.66, 0.038, at + Vector3(0, 0.10, 0), gold)
		halo.rotation.x = PI * 0.5
		if _peaks_land():
			# 594 (item 12): ink outline and warm lip on the pale step stone.
			RenderStyle.contrast_ink(self, at, 0.72, 0.10, 0.105, 0.78, 0.022, 0.045)
		elif _hollow_land():
			# 594 (item 12): warm rim light and ink line for the night land.
			RenderStyle.contrast_rim(self, at, 0.74, 0.07, 0.090, 0.70, 0.045, 0.108)
		Scenery.column(self, 0.05, 0.66, at + Vector3(0, 0.40, 0), wood, 6)
		var card := FaceCamera.new()
		add_child(card)
		card.position = at + Vector3(0, 1.10, 0)
		# 536 (D23): the station's static batch baked this stone orb at the yaw it
		# had when the zone loaded, while the word picture stayed a live FaceCamera
		# sprite. As the child moved the frozen orb cut across the word (the 533
		# check only measured the live orb). Keep the orb out of the batch so it
		# always turns with the card and stays behind the picture.
		var stone_orb := Scenery.orb(card, 0.42, Vector3.ZERO, stone)
		stone_orb.scale.z = 0.18
		stone_orb.set_meta("static_batch_keep", true)
		# 533 (D22): the stone's bulge reaches z 0.0756 (0.42 x 0.18), so the
		# 0.07 card sat inside it and the middle letters vanished. 0.10 keeps
		# the whole word card in front of the stone.
		Scenery.picture(card, catalog.glyph(int(choices[i].glyph)), 0.68, Vector3(0, 0, 0.10), false)


## A memory demonstration survives without answer cards: the station lights a
## ring of stones, then the child walks the same order. The demonstration is the
## lesson; the verb is moving the body instead of zapping four targets.
func _build_echo_pads() -> void:
	var stone := Scenery.material(Color("#b9aa92"))
	var wood := Scenery.material(Color("#8a5b3c"))
	var gold := Scenery.material(Color("#ffd36e"), 0.5)
	for i in choices.size():
		var angle := TAU * float(i) / float(choices.size()) + 0.25
		var at := Vector3(sin(angle) * 2.6, 0.0, cos(angle) * 2.6 + 0.15)
		var surface := Scenery.material(accent.lerp(Color("#fff1c9"), 0.35 + 0.14 * (i % 2)), 0.16)
		var pad := Scenery.column(self, 0.60, 0.10, at + Vector3(0, 0.05, 0), surface, 20)
		step_pads.append(pad)
		step_materials.append(surface)
		var halo := Scenery.ring(self, 0.65, 0.04, at + Vector3(0, 0.11, 0), gold)
		halo.rotation.x = PI * 0.5
		if _peaks_land():
			# 594 (item 12): ink outline and warm lip on the pale echo stone.
			RenderStyle.contrast_ink(self, at, 0.70, 0.10, 0.105, 0.76, 0.022, 0.045)
		elif _hollow_land():
			# 594 (item 12): warm rim light and ink line for the night land.
			RenderStyle.contrast_rim(self, at, 0.73, 0.07, 0.090, 0.69, 0.045, 0.108)
		Scenery.column(self, 0.05, 0.78, at + Vector3(0, 0.42, 0), wood, 6)
		var card := FaceCamera.new()
		add_child(card)
		card.position = at + Vector3(0, 1.18, 0)
		Scenery.orb(card, 0.43, Vector3.ZERO, stone).scale.z = 0.18
		Scenery.picture(card, catalog.glyph(int(choices[i].glyph)), 0.70, Vector3(0, 0, 0.07), false)


func _answer_glyph(index: int) -> int:
	for choice: Dictionary in choices:
		if str(choice.key) == str(answers[mini(index, answers.size() - 1)]):
			return int(choice.glyph)
	return int(choices[0].glyph)


func _animate_physical() -> void:
	var player := get_tree().get_first_node_in_group("explorer") as Explorer
	for i in item_nodes.size():
		var node := item_nodes[i]
		if not is_instance_valid(node) or not node.visible:
			continue
		if i == carrying:
			if player != null:
				node.global_position = player.global_position + Vector3.UP * 0.96 + player.basis.x * 0.40 - player.basis.z * 0.74
				node.rotation.y = player.rotation.y
				node.scale = Vector3.ONE * 0.52
			continue
		node.position = item_homes[i] + Vector3(0, sin(time * 2.1 + i * 1.4) * 0.055, 0)


func _tick_physical(delta: float) -> void:
	if solved:
		return
	var player := get_tree().get_first_node_in_group("explorer") as Explorer
	if player == null or not player.active or not visible:
		return
	if physical == "echo":
		_tick_echo(delta)
	elif physical == "step":
		_tick_step(player)
	else:
		_tick_carry(player)


func _start_echo_demo() -> void:
	if solved:
		return
	prompted = true
	echo_started = true
	echo_wait = 0.35
	echo_show = -1
	echo_index = 0
	watching = true
	progress = 0
	step_latch = -1
	for i in step_pads.size():
		step_pads[i].material_override = step_materials[i]
	if not _opening_diegetic():
		narrated.emit(definition.prompt)


func _tick_echo(delta: float) -> void:
	if solved:
		return
	var player := get_tree().get_first_node_in_group("explorer") as Explorer
	if player == null or not player.active or not visible:
		return
	if not echo_started:
		if player.global_position.distance_to(global_position) < 7.5:
			_start_echo_demo()
		return
	if watching:
		echo_wait -= delta
		if echo_wait > 0.0:
			return
		if echo_show >= 0 and echo_show < step_pads.size():
			step_pads[echo_show].material_override = step_materials[echo_show]
			echo_show = -1
		if echo_index >= answers.size():
			watching = false
			# Arm the pads from the one the child is already standing on. Without
			# this, watching the demo from beside a pad could be read as a wrong
			# first step and restart the demo before the child moved.
			step_latch = -1
			for i in step_pads.size():
				var gap := player.global_position - step_pads[i].global_position
				if Vector2(gap.x, gap.z).length() < 0.78 and absf(gap.y) < 1.1:
					step_latch = i
					break
			if not _opening_diegetic():
				narrated.emit(catalog.lines.copy)
			return
		var wanted := str(answers[echo_index])
		for i in choices.size():
			if str(choices[i].key) == wanted:
				echo_show = i
				step_pads[i].material_override = bright_surface
				_play_tone(500.0 + i * 115.0, 0.15, 0.04)
				break
		echo_index += 1
		echo_wait = 0.58
		return
	var on := -1
	for i in step_pads.size():
		var gap := player.global_position - step_pads[i].global_position
		if Vector2(gap.x, gap.z).length() < 0.78 and absf(gap.y) < 1.1:
			on = i
	if on == step_latch:
		return
	step_latch = on
	if on < 0:
		return
	var key := str(choices[on].key)
	if key == str(answers[mini(progress, answers.size() - 1)]):
		progress += 1
		advanced.emit(self, progress)
		step_pads[on].material_override = Scenery.material(Color("#b7ff9c"), 0.55)
		_play_tone(700.0 + progress * 100.0, 0.16, 0.05)
		if progress >= answers.size():
			_complete()
		return
	for i in mini(progress, answers.size()):
		if str(answers[i]) == key:
			return
	if Vector2(player.velocity.x, player.velocity.z).length() > 1.2:
		return
	misses += 1
	total_misses += 1
	if _opening_diegetic():
		_start_echo_demo()
	else:
		narrated.emit(definition.get("hint", catalog.lines.retry))
	progress = 0
	echo_started = false
	echo_index = 0
	echo_show = -1
	watching = false
	for i in step_pads.size():
		step_pads[i].material_override = step_materials[i]


func _tick_carry(player: Explorer) -> void:
	if carrying < 0:
		var nearest := -1
		var nearest_gap := PICKUP_REACH
		for i in item_nodes.size():
			if not item_nodes[i].visible or item_placed[i]:
				continue
			var gap := player.global_position - item_nodes[i].global_position
			var flat := Vector2(gap.x, gap.z).length()
			if flat < nearest_gap and absf(gap.y) < 1.7:
				nearest = i
				nearest_gap = flat
		if nearest >= 0:
			_pick_up(nearest)
	if carrying < 0:
		return
	var reach := player.global_position - fixture.global_position
	if Vector2(reach.x, reach.z).length() < DEPOSIT_REACH and absf(reach.y) < 2.2:
		_deposit(carrying)


func _pick_up(index: int) -> void:
	var mark_started := Time.get_ticks_usec()
	if solved or carrying >= 0 or index < 0 or index >= item_nodes.size():
		return
	if not item_nodes[index].visible or item_placed[index]:
		return
	carrying = index
	item_targets[index].set_deferred("collision_layer", 0)
	_play_tone(640.0, 0.16, 0.10)
	QaFirstFive.mark("lesson.pick_up", mark_started)


func _deposit(index: int) -> void:
	var mark_started := Time.get_ticks_usec()
	var node := item_nodes[index]
	var wanted := str(answers[mini(progress, answers.size() - 1)])
	if str(item_keys[index]) == wanted:
		item_placed[index] = true
		node.visible = false
		progress += 1
		advanced.emit(self, progress)
		if progress - 1 < socket_icons.size():
			socket_icons[progress - 1].modulate = Color.WHITE
		if progress - 1 < socket_rings.size():
			socket_rings[progress - 1].material_override = Scenery.material(Color("#b7ff9c"), 0.8)
		_play_tone(720.0 + progress * 90.0, 0.18, 0.06)
		carrying = -1
		QaFirstFive.mark("lesson.deposit", mark_started)
		if progress >= answers.size():
			_complete()
		return
	misses += 1
	total_misses += 1
	if _opening_diegetic():
		_show_opening_cue()
	else:
		narrated.emit(definition.get("hint", catalog.lines.retry))
	var home := to_global(item_homes[index])
	var tween := create_tween()
	tween.tween_property(node, "global_position", home, 0.42).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(node, "scale", Vector3.ONE, 0.42)
	carrying = -1
	item_targets[index].set_deferred("collision_layer", 2)
	var wobble := create_tween()
	wobble.tween_property(fixture, "rotation_degrees:z", 3.0, 0.07)
	wobble.tween_property(fixture, "rotation_degrees:z", -3.0, 0.10)
	wobble.tween_property(fixture, "rotation_degrees:z", 0.0, 0.08)
	_play_tone(150.0, 0.18, 0.45)


func _tick_step(player: Explorer) -> void:
	var on := -1
	for i in step_pads.size():
		var gap := player.global_position - step_pads[i].global_position
		if Vector2(gap.x, gap.z).length() < 0.78 and absf(gap.y) < 1.1:
			on = i
	if on == step_latch:
		return
	step_latch = on
	if on < 0:
		return
	var key := str(choices[on].key)
	if key == str(answers[mini(progress, answers.size() - 1)]):
		progress += 1
		advanced.emit(self, progress)
		step_pads[on].material_override = Scenery.material(Color("#b7ff9c"), 0.55)
		_play_tone(700.0 + progress * 100.0, 0.16, 0.05)
		if progress >= answers.size():
			_complete()
		return
	# Stepping back over a stone that is already part of the word is checking
	# your work, not a wrong answer. A five-year-old who walks back to S after
	# S-U should not lose the word.
	for i in mini(progress, answers.size()):
		if str(answers[i]) == key:
			return
	# Walking across a wrong stone on the way to the next one must not wipe the
	# word. Only a child who stops on it is making a wrong answer.
	if Vector2(player.velocity.x, player.velocity.z).length() > 1.2:
		return
	misses += 1
	total_misses += 1
	if _opening_diegetic():
		_show_opening_cue()
	else:
		narrated.emit(definition.get("hint", catalog.lines.retry))
	progress = 0
	for i in step_pads.size():
		step_pads[i].material_override = step_materials[i]


func _finish_physical() -> void:
	if is_instance_valid(beacon):
		beacon.visible = false
	if is_instance_valid(practice_ring):
		practice_ring.visible = true
	for node in item_nodes:
		if is_instance_valid(node):
			node.visible = false
	for target in item_targets:
		if is_instance_valid(target):
			target.set_deferred("collision_layer", 0)
	for icon in socket_icons:
		icon.modulate = Color.WHITE
	for ring in socket_rings:
		ring.material_override = Scenery.material(Color("#c0ff97"), 0.8)
	for pad in step_pads:
		pad.material_override = Scenery.material(Color("#c0ff97"), 0.6)


func _play_tone(frequency: float, length_seconds: float, noise_mix: float) -> void:
	if not is_instance_valid(chime):
		return
	chime.stream = _tone(frequency, length_seconds, noise_mix)
	chime.play()


func _warm_tones() -> void:
	_tone(640.0, 0.16, 0.10)
	_tone(150.0, 0.18, 0.45)
	for step in 9:
		_tone(720.0 + step * 90.0, 0.18, 0.06)
		_tone(700.0 + step * 100.0, 0.16, 0.05)


## 634: the answer and step tones were the sharpest sounds in the game: a
## 1.1 ms attack straight to -5.3 dBFS at 700-1440 Hz, measured in
## docs/qa/634-loop-juice.md. Same call sites, same pitch ladder (now one low
## warm register: 500 Hz and up lands at 30% of the old pitch), but built like
## the 628 shots: 30 ms raised-cosine onset, low-passed air, falling body,
## smooth tail, peak normalised to -25 dBFS. No bright click.
func _tone(frequency: float, length_seconds: float, noise_mix: float) -> AudioStreamWAV:
	var key := "%.2f|%.3f|%.3f" % [frequency, length_seconds, noise_mix]
	if _tone_cache.has(key):
		return _tone_cache[key]
	const RATE := 22050
	var frames := roundi(length_seconds * RATE)
	var f := frequency * 0.30 if frequency >= 500.0 else maxf(frequency, 70.0)
	var attack := minf(0.030, length_seconds * 0.22)
	var tau := length_seconds * 0.36
	var fade_len := minf(0.050, length_seconds * 0.30)
	var clip_mix := clampf(noise_mix * 0.6, 0.0, 0.35)
	var samples := PackedFloat32Array()
	samples.resize(frames)
	var random := RandomNumberGenerator.new()
	random.seed = frames * 7 + roundi(frequency)
	var lp1 := 0.0
	var lp2 := 0.0
	var smooth := 0.0
	for frame in frames:
		var t := float(frame) / RATE
		var env := 0.0
		if t < attack:
			env = 0.5 - 0.5 * cos(PI * t / attack)
		else:
			env = exp(-(t - attack) / tau)
		var tail := 1.0
		if t > length_seconds - fade_len:
			tail = 0.5 + 0.5 * cos(PI * (t - (length_seconds - fade_len)) / fade_len)
		var tone := sin(TAU * f * t) * 0.90 + sin(TAU * f * 1.5 * t) * 0.05
		lp1 = lerpf(lp1, random.randf_range(-1.0, 1.0), 0.10)
		lp2 = lerpf(lp2, lp1, 0.10)
		var sound := (tone + lp2 * clip_mix) * env * tail
		smooth = lerpf(smooth, sound, 0.14)
		samples[frame] = smooth
	var edge := maxi(1, roundi(0.004 * RATE))
	for i in edge:
		var w := 0.5 - 0.5 * cos(PI * float(i) / float(edge))
		samples[i] *= w
		samples[frames - 1 - i] *= w
	var peak := 0.0
	for s in samples:
		peak = maxf(peak, absf(s))
	var target_db := -27.0 if frequency < 300.0 else -25.0
	var scale := db_to_linear(target_db) / maxf(peak, 1e-6)
	var bytes := PackedByteArray()
	bytes.resize(frames * 2)
	for frame in frames:
		bytes.encode_s16(frame * 2, roundi(clampf(samples[frame] * scale, -1.0, 1.0) * 32767.0))
	var clip := AudioStreamWAV.new()
	clip.format = AudioStreamWAV.FORMAT_16_BITS
	clip.mix_rate = RATE
	clip.data = bytes
	_tone_cache[key] = clip
	return clip


## Draw the feedback sparkle once during the covered load warmup. It is the
## only per-answer effect that used to allocate a particle system, mesh and
## material on the frame of a correct deposit.
func _build_answer_sparkle() -> void:
	answer_sparkle = CPUParticles3D.new()
	answer_sparkle.name = "AnswerSparkle"
	answer_sparkle.amount = 12
	answer_sparkle.lifetime = 0.65
	answer_sparkle.one_shot = true
	answer_sparkle.explosiveness = 1.0
	answer_sparkle.local_coords = false
	answer_sparkle.direction = Vector3.UP
	answer_sparkle.spread = 55.0
	answer_sparkle.initial_velocity_min = 0.7
	answer_sparkle.initial_velocity_max = 1.7
	answer_sparkle.gravity = Vector3(0, -2.0, 0)
	answer_sparkle.scale_amount_min = 0.35
	answer_sparkle.scale_amount_max = 0.8
	var spark := SphereMesh.new()
	spark.radius = 0.04
	spark.height = 0.08
	spark.radial_segments = 5
	spark.rings = 3
	spark.material = Scenery.material(Color("#ffe7a0"), 1.4)
	answer_sparkle.mesh = spark
	add_child(answer_sparkle)
	answer_sparkle.emitting = false


func warm_visuals(at: Vector3) -> void:
	if not is_instance_valid(answer_sparkle):
		return
	answer_sparkle.visible = true
	answer_sparkle.global_position = at
	answer_sparkle.restart()
	answer_sparkle.emitting = true


func warm_stop() -> void:
	if is_instance_valid(answer_sparkle):
		answer_sparkle.emitting = false
		answer_sparkle.visible = false


func _settle_on_ground() -> void:
	var ray := PhysicsRayQueryParameters3D.create(global_position + Vector3.UP * 30.0, global_position - Vector3.UP * 30.0, 1)
	var hit := get_world_3d().direct_space_state.intersect_ray(ray)
	if not hit.is_empty():
		global_position.y = hit.position.y + 0.04


func set_focus(active: bool) -> void:
	if active == focused:
		return
	var leaving := not active and focused
	focused = active
	visible = active
	for body: StaticBody3D in find_children("*", "StaticBody3D", true, false):
		# 541: a camera-only occluder is on layer 128 only while the station
		# shows. A hidden station (more than 34 m away, or the Meadow before
		# the opening opens) must not pull the chase camera in around an unseen
		# prop. Set at once so a caller reading layers in the same frame sees
		# the same layer.
		if body.has_meta("camera_occluder"):
			body.collision_layer = 128 if active else 0
			continue
		if body is ZapTarget:
			if leaving:
				focus_layers[body] = body.collision_layer
			body.set_deferred("collision_layer", focus_layers.get(body, 2) if active else 0)
		else:
			if leaving:
				focus_layers[body] = body.collision_layer
			body.set_deferred("collision_layer", focus_layers.get(body, 1) if active else 0)


func _add_base_collision() -> void:
	RenderStyle.blob_shadow(self, 2.15, 0.20)
	var body := StaticBody3D.new()
	body.collision_layer = 1
	body.collision_mask = 0
	var shape := CollisionShape3D.new()
	var cylinder := CylinderShape3D.new()
	cylinder.radius = 2.35
	cylinder.height = 0.30
	shape.shape = cylinder
	shape.position.y = 0.15
	body.add_child(shape)
	add_child(body)


func approach() -> void:
	if not prompted and not solved:
		replay()


func replay() -> void:
	if solved:
		narrated.emit(definition.get("success", catalog.lines.praise))
		return
	if physical == "echo":
		_start_echo_demo()
		return
	if _opening_diegetic():
		# The first three zones teach by pointing at the world, not by a line of
		# teacher text. Honey's zone line sets the mood; the warm answer prop
		# shows where to begin. The authored prompt stays on disk for the
		# lesson budget and old saves, but it is never shown or spoken here.
		prompted = true
		_show_opening_cue()
		return
	var first := not prompted
	prompted = true
	if definition.kind == "pages":
		var ask: Array = definition.rounds[page].ask
		if first and page == 0:
			_queue_line(definition.prompt, ask)
		else:
			_queue_line([], ask)
		return
	if definition.kind == "rhythm":
		var cue: Array = definition.rounds[section].ask
		watching = true
		show_step = -1
		if first:
			_queue_line(definition.prompt, cue)
		else:
			_queue_line([], cue)
		return
	narrated.emit(definition.prompt)
	if definition.kind == "memory":
		watching = true
		show_step = -1
		wait = catalog.clip(definition.prompt[0]).get_length() + 0.15
		_light(-1)


func _opening_diegetic() -> bool:
	return bool(definition.get("opening_arc", false))


## The opening arc has no lesson-instruction line. A prop in the world answers
## first: the correct stone warms, or the right loose stone gets a small gold
## trail. The child can still infer the verb from the object and Honey's mood;
## the game never reads the worksheet aloud.
func _show_opening_cue() -> void:
	if solved:
		return
	if physical == "step" and physical != "echo":
		var wanted := str(answers[mini(progress, answers.size() - 1)]) if not answers.is_empty() else ""
		for i in mini(choices.size(), step_pads.size()):
			if str(choices[i].key) == wanted:
				var pad := step_pads[i]
				if is_instance_valid(pad):
					pad.material_override = bright_surface
					var settle := create_tween()
					settle.tween_interval(1.15)
					settle.tween_callback(func() -> void:
						if is_instance_valid(pad) and not solved:
							pad.material_override = step_materials[i]
					)
				return
	elif physical == "carry":
		var wanted := str(answers[mini(progress, answers.size() - 1)]) if not answers.is_empty() else ""
		for i in mini(item_keys.size(), item_nodes.size()):
			if str(item_keys[i]) == wanted and is_instance_valid(item_nodes[i]):
				var glow := Scenery.orb(self, 0.30, item_nodes[i].position + Vector3.UP * 1.1, Scenery.material(Color("#ffe08a"), 1.8))
				var rise := create_tween()
				rise.tween_property(glow, "position", glow.position + Vector3.UP * 0.55, 1.15).set_trans(Tween.TRANS_SINE)
				rise.parallel().tween_property(glow, "scale", Vector3.ONE * 0.25, 1.15)
				rise.tween_callback(glow.queue_free)
				return
	else:
		# The few non-physical survivors in the opening are demonstrated rows;
		# a warm card is a prop cue, not an instruction caption.
		for i in mini(choices.size(), targets.size()):
			if str(choices[i].key) == str(answers[0]):
				_light(i)
				return


func select(index: int) -> void:
	if not physical.is_empty():
		return
	if solved or watching or feedback > 0.0 or not round_ask.is_empty() or index >= choices.size():
		return
	if definition.kind in ["memory", "pages", "rhythm"] and not prompted:
		replay()
		return
	prompted = true
	if definition.kind == "rhythm":
		_play_beat(choices[index].key)
	if choices[index].key != answers[progress]:
		misses += 1
		total_misses += 1
		var line: Array = definition.get("wrong", catalog.lines.retry) if misses == 1 else definition.hint
		narrated.emit(line)
		var wobble := create_tween()
		wobble.tween_property(tiles[index], "rotation_degrees:z", 5.0, 0.05)
		wobble.tween_property(tiles[index], "rotation_degrees:z", -5.0, 0.08)
		wobble.tween_property(tiles[index], "rotation_degrees:z", 0.0, 0.06)
		# A retry is a beat to think, not a race to tap every card. The longer
		# lock also stops rapid-fire zapping from brute-forcing a row, and the
		# pictures swap places so the next tap cannot just repeat the last slot.
		feedback = 0.9
		_reshuffle_choices()
		if misses >= help_after and definition.kind != "memory":
			if _opening_diegetic():
				_show_opening_cue()
			else:
				_narrow()
			for i in choices.size():
				if choices[i].key == answers[progress]:
					_light(i)
		return
	misses = 0
	_restore_choices()
	if definition.kind == "pages":
		# A practice page is one taste of the story, not a second 27-page run.
		var last: bool = practice or page >= definition.rounds.size() - 1
		if last:
			_complete()
		else:
			var praise: Array = definition.rounds[page].praise
			page += 1
			page_turned.emit(definition.id, page)
			_set_page()
			_queue_line(praise, definition.rounds[page].ask)
		return
	var pop := create_tween()
	var base_scale := tiles[index].scale
	pop.tween_property(tiles[index], "scale", base_scale * 1.14, 0.10)
	pop.tween_property(tiles[index], "scale", base_scale, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_answer_sparkle(targets[index])
	progress += 1
	advanced.emit(self, progress)
	if progress >= answers.size():
		_complete()
		return
	_light(index)
	markers[progress - 1].material_override = bright_surface
	if definition.kind == "rhythm" and section == 0 and progress == definition.rounds[0].beats.size():
		section = 1
		replay()
		return
	var spoken: Array = choices[index].get("say", [])
	if not spoken.is_empty():
		narrated.emit(spoken)
	feedback = 0.22


## A wrong tap remixes the row in place: the cards stay put, but their pictures
## swap, which breaks positional memorisation without moving a single collider.
## Memory and rhythm keep their demonstrated order; physical lessons have
## their own loose-stone layout.
func _reshuffle_choices() -> void:
	if physical != "" or definition.kind in ["memory", "rhythm", "pages"]:
		return
	if choices.size() < 2:
		return
	# Old hint dims belong to the old card order. Clear them before the pictures
	# move so a dimmed slot can never land on the new correct answer.
	narrowed.clear()
	choices = PuzzleVariety.remix(definition, choices, visit_seed + misses * 733 + practice_rounds * 3571)
	_apply_choices()


func _answer_sparkle(at: Node3D) -> void:
	if not is_instance_valid(answer_sparkle):
		_build_answer_sparkle()
	answer_sparkle.visible = true
	answer_sparkle.global_position = at.global_position + Vector3.UP * 0.35
	answer_sparkle.restart()
	answer_sparkle.emitting = true


func face_player(_player: Node3D, _delta: float) -> void:
	# Answer hitboxes stay world-stable; only their visual cards face the player.
	pass


func _process(delta: float) -> void:
	time += delta
	beacon.position.y = 4.68 + sin(time * 2.6) * 0.17
	if not physical.is_empty():
		_animate_physical()
		_tick_physical(delta)
		return
	if moving and not solved:
		for i in mini(targets.size(), choice_home.size()):
			targets[i].position = choice_home[i] + Vector3(sin(time * 0.95 + i * 1.7) * 0.16, sin(time * 1.35 + i * 0.8) * 0.055, 0.0)
	if feedback > 0.0:
		feedback -= delta
		if feedback <= 0.0 and misses < help_after and not solved:
			_light(-1)
	if not round_ask.is_empty():
		wait -= delta
		if wait <= 0.0:
			var cue := round_ask
			round_ask = []
			_queue_line([], cue)
		return
	if not watching:
		return
	wait -= delta
	if wait > 0.0:
		return
	show_step += 1
	var demo: Array = definition.rounds[section].beats if definition.kind == "rhythm" else answers
	if show_step >= demo.size():
		watching = false
		_light(-1)
		narrated.emit(catalog.lines.copy)
		return
	for i in choices.size():
		if choices[i].key == demo[show_step]:
			_light(i)
			if definition.kind == "rhythm":
				_play_beat(demo[show_step])
	wait = 0.85


func _light(index: int) -> void:
	for i in tiles.size():
		tiles[i].material_override = bright_surface if index == i else (dim_surface if narrowed.has(i) else idle_surface)
		if index < 0 or index == i:
			icons[i].modulate = Color(1, 1, 1)
		elif narrowed.has(i):
			icons[i].modulate = Color(0.42, 0.42, 0.50, 0.38)
		else:
			icons[i].modulate = Color(0.58, 0.60, 0.68)


func _narrow() -> void:
	if definition.kind in ["memory", "rhythm"]:
		return
	for i in choices.size():
		if choices[i].key != answers[progress] and not narrowed.has(i):
			narrowed.append(i)
			targets[i].set_deferred("collision_layer", 0)
			return


func _restore_choices() -> void:
	narrowed.clear()
	for i in targets.size():
		targets[i].set_deferred("collision_layer", 2)
	_light(-1)


func _finish_visuals() -> void:
	var finished := Scenery.material(Color("#c0ff97"), 0.7)
	beacon.visible = false
	if is_instance_valid(practice_ring):
		practice_ring.visible = true
	for tile in tiles:
		tile.material_override = finished
	for marker in markers:
		marker.material_override = finished
	for icon in icons:
		icon.modulate = Color.WHITE


func _complete() -> void:
	var mark_started := Time.get_ticks_usec()
	var replay_round := practice
	practice = false
	solved = true
	_solve_chime()
	if physical.is_empty():
		_restore_choices()
		_finish_visuals()
	else:
		_finish_physical()
	QaFirstFive.mark("lesson.finish_visuals", mark_started)
	narrated.emit(definition.get("success", catalog.lines.praise))
	QaFirstFive.mark("lesson.complete", mark_started)
	# Practice is a real round with no purse. The save already records the
	# first solve, so the runtime must not award a second page, star or berry.
	if not replay_round:
		completed.emit(self)


## The sign is the replay button. A solved station re-arms with a new answer
## order and fresh distractors; the question, reward and learned progress stay
## exactly as they were.
func _on_sign() -> void:
	if solved:
		start_practice()
	else:
		replay()


func start_practice() -> bool:
	if not solved or practice:
		return false
	practice = true
	if is_instance_valid(practice_ring):
		practice_ring.visible = false
	if is_instance_valid(beacon):
		beacon.visible = true
	practice_rounds += 1
	solved = false
	prompted = false
	progress = 0
	misses = 0
	feedback = 0.0
	watching = false
	round_ask = []
	page = 0
	section = 0
	step_latch = -1
	if physical.is_empty():
		_reset_choice_visuals()
		if definition.kind == "pages":
			_set_page()
		else:
			choices = PuzzleVariety.remix(definition, base_choices, visit_seed + practice_rounds * 3571)
			answers = definition.answers.duplicate()
			_apply_choices()
		_restore_choices()
	else:
		_reset_physical()
	replay()
	return true


func _solve_chime() -> void:
	if not is_instance_valid(solve_player):
		return
	solve_player.stream = _chime_stream()
	solve_player.play()


## A short rising three-note bell. It is generated, so it costs no asset and
## lands cleanly under the spoken praise on every island.
func _chime_stream() -> AudioStreamWAV:
	if _chime_cache != null:
		return _chime_cache
	# 634: softer solve chime: one octave lower notes (C4, E4, G4), 30 ms
	# raised-cosine onset (was 3.8 ms), no bright harmonic, peak -25 dBFS.
	const RATE := 22050
	var frames := roundi(0.78 * RATE)
	var samples := PackedFloat32Array()
	samples.resize(frames)
	var notes := [261.63, 329.63, 392.0]
	var smooth := 0.0
	for frame in frames:
		var t := float(frame) / RATE
		var sample := 0.0
		for n in notes.size():
			var start := n * 0.15
			if t < start:
				continue
			var local := t - start
			var env := 0.0
			if local < 0.032:
				env = 0.5 - 0.5 * cos(PI * local / 0.032)
			else:
				env = exp(-(local - 0.032) / 0.095)
			sample += (sin(TAU * notes[n] * local) * 0.85 + sin(TAU * notes[n] * 1.5 * local) * 0.05) * env
		smooth = lerpf(smooth, sample, 0.22)
		samples[frame] = smooth
	var edge := maxi(1, roundi(0.006 * RATE))
	for i in edge:
		var w := 0.5 - 0.5 * cos(PI * float(i) / float(edge))
		samples[i] *= w
		samples[frames - 1 - i] *= w
	var peak := 0.0
	for s in samples:
		peak = maxf(peak, absf(s))
	var scale := db_to_linear(-25.0) / maxf(peak, 1e-6)
	var bytes := PackedByteArray()
	bytes.resize(frames * 2)
	for frame in frames:
		bytes.encode_s16(frame * 2, roundi(clampf(samples[frame] * scale, -1.0, 1.0) * 32767.0))
	var clip := AudioStreamWAV.new()
	clip.format = AudioStreamWAV.FORMAT_16_BITS
	clip.mix_rate = RATE
	clip.data = bytes
	_chime_cache = clip
	return clip


func _apply_choices() -> void:
	for i in icons.size():
		var enabled := i < choices.size()
		icons[i].visible = enabled
		targets[i].set_deferred("collision_layer", 2 if enabled else 0)
		if enabled:
			icons[i].texture = catalog.glyph(int(choices[i].glyph))
			icons[i].modulate = Color.WHITE
	_light(-1)


func _reset_choice_visuals() -> void:
	narrowed.clear()
	for tile in tiles:
		tile.material_override = idle_surface
	for icon in icons:
		icon.modulate = Color.WHITE
	for marker in markers:
		marker.material_override = null
	if is_instance_valid(beacon):
		beacon.visible = true


## Physical lessons hide their loose stones and sockets when solved. Re-show
## the same authored props rather than rebuilding the station, so practice has
## no duplicate meshes, targets or collision bodies.
func _reset_physical() -> void:
	carrying = -1
	progress = 0
	echo_started = false
	echo_wait = 0.0
	echo_show = -1
	echo_index = 0
	if is_instance_valid(beacon):
		beacon.visible = true
	for i in item_nodes.size():
		var node := item_nodes[i]
		node.visible = true
		node.position = item_homes[i]
		node.scale = Vector3.ONE
		item_placed[i] = false
		item_targets[i].set_deferred("collision_layer", 2)
	for icon in socket_icons:
		icon.modulate = Color.WHITE
	for ring in socket_rings:
		ring.material_override = null
	for i in step_pads.size():
		step_pads[i].material_override = step_materials[i]


func _set_page() -> void:
	narrowed.clear()
	var current: Dictionary = definition.rounds[page]
	choices = PuzzleVariety.remix(definition, current.choices, visit_seed + page * 131, page)
	answers = [current.answer]
	sign_icon.texture = catalog.glyph(current.sign)
	for i in icons.size():
		var enabled := i < choices.size()
		icons[i].visible = enabled
		targets[i].set_deferred("collision_layer", 2 if enabled else 0)
		if enabled:
			icons[i].texture = catalog.glyph(choices[i].glyph)
	_light(-1)


func _queue_line(before: Array, after: Array) -> void:
	round_ask = []
	if not before.is_empty():
		narrated.emit(before)
		wait = catalog.clip(before[0]).get_length() + 0.13
		round_ask = after
	else:
		narrated.emit(after)
		var duration := catalog.clip(after[0]).get_length()
		wait = duration + 0.15
		if definition.kind == "pages":
			feedback = duration * 0.55


func _play_beat(key: String) -> void:
	beat_player.stream = beat_audio[key]
	beat_player.play()


func _beat_tone(frequency: float, length_seconds: float, noise_mix: float) -> AudioStreamWAV:
	const RATE := 16000
	var frames := roundi(length_seconds * RATE)
	var bytes := PackedByteArray()
	bytes.resize(frames * 2)
	var random := RandomNumberGenerator.new()
	random.seed = frames
	for frame in frames:
		var t := float(frame) / RATE
		var envelope := exp(-t * 32.0) * minf(1.0, t * 950.0)
		var tone := sin(TAU * frequency * t / (1.0 + 3.0 * t))
		var sound := lerpf(tone, random.randf_range(-1.0, 1.0), noise_mix) * envelope
		bytes.encode_s16(frame * 2, roundi(sound * 21000.0))
	var clip := AudioStreamWAV.new()
	clip.format = AudioStreamWAV.FORMAT_16_BITS
	clip.mix_rate = RATE
	clip.data = bytes
	return clip
