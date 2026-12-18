class_name FoundSecret
extends Node3D

## Piece 238: one small thing to find in each of six places, hidden where a
## child who looks around will spot it. It is a prop, not a counter: no menu
## page, no badge, no number, no quest and no text. Six of them, and a child who
## finds none still finishes the game.
##
## The rule is piece 229's, copied on purpose: inside `TOUCH` (316; the prompt
## shows at `REACH`) with the hand held down for `HOLD_TIME`, read through
## `explorer.zap_held()` so the touch button and the pad work with no new input.
## A tap gives nothing. The cover is already there before the light: a stone, a
## cairn, a leaning board, a pool, a market counter, or the wind ledge.
##
## 316 — three radii, not one, because finding and touching are different acts:
##   `REACH` 2.2 m — where the prompt shows and the light is read. Unchanged, so
##       no find is easier to find and no cover moved.
##   `TOUCH` 2.6 m — how far out the held hand counts. A child stops where she
##       stops; 0.4 m of slack costs nothing and is the difference between a
##       find that answers and a find that ignores her.
##   `NOTICE` 2.9 m — a press this close makes the find lean and brighten even
##       when it does not charge, so a press that lands just short is seen to
##       land, in the game's own quiet way and with no words. 318 pulled this in
##       from 316's 3.2 m: 1.0 m outside the prompt was leaning the find before
##       the child had really looked at it.
##
## The answer is the chime and the light, and nothing else. The brief allows
## silence when it reads better, and it reads better here: a spoken line needs a
## baked clip, this piece cannot bake one, and the tree's fallback for a missing
## clip puts words on screen that nothing says — text a child reads but never
## hears, which is the one thing this game does not do. So the find answers with
## a soft two-note chime, a warm glow that climbs while the hand is down, and one
## short burst of light. `docs/qa/238-secrets.md` says so as well.

signal found(at: Vector3)

const REACH := 2.2
## 316: the hold counts a little further out than the prompt shows, and a press
## that lands short still answers. Neither number moves the cover, the glow or
## the prompt radius, so a find is exactly as hard to notice as it was.
const TOUCH := 2.6
const NOTICE := 2.9
## Shorter than the bundle's 0.9 s: this is a small thing, further from the
## path, and the hold only has to be longer than a tap.
const HOLD_TIME := 0.8
## Four words, and the pad's own X replaces the ✦ (the zap action).
const PROMPT := "✦  Hold to look"

## Three materials for all six finds, made once. Every material is a shader
## program the zone compiles the first time it draws it (224), so the count is a
## frame cost; six props that each minted their own would be eighteen programs
## per game. Pale stone, cream and warm gold read in every zone's palette, and
## 228's pale stone gate proves the stone colour against five different grounds.
static var _stone: StandardMaterial3D
static var _cream: StandardMaterial3D
static var _warm: StandardMaterial3D

var save
var gate := Callable()
var explorer: Explorer
var spec: Dictionary = {}
var flag := ""
var taken := false
var hold := 0.0
## 316: how far the find has leaned toward a press that did not charge yet.
var notice := 0.0
var time := 0.0
var body: Node3D
## The find itself can stand beside its cover, not inside it: the first still of
## the Meadow stone showed a rock on the grass with nothing in it, because the
## find sat at the cover's own origin.
var find_root: Node3D
var spark: MeshInstance3D
var ring: MeshInstance3D
var lamp: OmniLight3D


static func _surfaces() -> void:
	if _stone != null:
		return
	_stone = Scenery.material(Color("#9d9483"))
	_cream = Scenery.material(Color("#f1e6c8"), 0.04)
	_warm = Scenery.material(Color("#ffd489"), 0.78)


## `owner_save` is the AdventureSave the flag lives in. The child is handed in by
## `bind()`: an island is built before the meadow passes the player to it, and
## the hub knows the player at once.
func setup(owner_save, what: Dictionary) -> void:
	save = owner_save
	spec = what
	flag = String(what.get("flag", ""))


## True while a beat owns the hand. The meadow passes `_find_hands_owned` (true
## while a travel veil is up; 386); an island passes nothing, because it cannot
## see that state.
func bind(who: Explorer, hand_owner := Callable()) -> void:
	explorer = who
	gate = hand_owner


func _ready() -> void:
	taken = bool(save.story.get(flag, false)) if is_instance_valid(save) else false
	_surfaces()
	var at: Vector3 = spec.get("at", Vector3.ZERO)
	if bool(spec.get("on_top", false)):
		# The wind ledge: the ground under it is the island floor, not the top.
		position = at
	else:
		position = Vector3(at.x, GroundProbe.height(self, at.x, at.z, at.y), at.z)
	_build()
	if taken:
		visible = false


## The cover first, then the thing itself. Each cover is one to five primitives
## and each find is two or three, all of them `Scenery` shapes on the class's
## three shared surfaces: no model file, no texture, no shader, no new material
## per prop.
func _build() -> void:
	body = Node3D.new()
	body.name = "Body"
	# One and a quarter: the bundle reads at 8 m at 1.30 and it carries a bigger
	# ring, so a find has to be that size or it is grass with a dot on it.
	body.scale = Vector3.ONE * 1.25
	body.rotation.y = float(spec.get("yaw", 0.0))
	add_child(body)
	# The find's own node stands before the cover is built: the rock's first box
	# was written against it, and in an exported build a null parent is a segfault
	# — the editor build survived it and the still showed a stone with its middle
	# box missing. `Cover` is built around the body's origin, the find beside it.
	find_root = Node3D.new()
	find_root.name = "Find"
	find_root.position = spec.get("find_at", Vector3.ZERO)
	body.add_child(find_root)
	_cover(String(spec.get("cover", "none")))
	_match_find(String(spec.get("kind", "stone")))
	# The read at 8 m: a warm ring on the ground and a small spark over it, then
	# the light itself. The same three, in every zone, so a child learns one
	# shape and meets it again somewhere new.
	ring = Scenery.ring(find_root, 0.50, 0.09, Vector3(0.0, 0.04, 0.0), _warm)
	ring.rotation.x = PI * 0.5
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	spark = Scenery.orb(find_root, 0.115, Vector3(0.0, 0.36, 0.0), _warm)
	spark.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	lamp = OmniLight3D.new()
	lamp.light_color = Color("#ffd489")
	lamp.light_energy = 0.72
	lamp.omni_range = 3.7
	lamp.shadow_enabled = false
	lamp.position = Vector3(0.0, 0.34, 0.0)
	find_root.add_child(lamp)
	add_to_group("found_secret")


func _cover(kind: String) -> void:
	match kind:
		"rock":
			# A low stone with a broken face, the find tucked behind it. The
			# child sees the glow over the top before she sees the stone's far
			# side.
			Scenery.box(body, Vector3(1.35, 0.62, 0.86), Vector3(0.0, 0.30, 0.0), _stone)
			var cap := Scenery.box(body, Vector3(0.86, 0.26, 0.54), Vector3(-0.18, 0.64, 0.06), _stone)
			cap.rotation.y = 0.34
			var chip := Scenery.box(body, Vector3(0.34, 0.18, 0.30), Vector3(0.52, 0.10, 0.30), _stone)
			chip.rotation.z = 0.22
		"cairn":
			# Four flat stones stacked on the side path. A cairn is the one shape
			# a child reads as "someone else stopped here".
			var widths := [0.78, 0.62, 0.46, 0.30]
			var tops := [0.16, 0.44, 0.68, 0.86]
			for i in widths.size():
				var slab := Scenery.box(body, Vector3(widths[i], 0.20, widths[i] * 0.82), Vector3(0.0, tops[i], 0.0), _stone)
				slab.rotation.y = 0.22 * float(i)
		"board":
			# Two timber boards leaning together in the shade, with a page under
			# them: the Words zone's own language, at knee height.
			var lean := Scenery.box(body, Vector3(1.5, 0.10, 0.78), Vector3(0.0, 0.62, 0.0), _cream)
			lean.rotation.x = -0.52
			var brace := Scenery.box(body, Vector3(0.12, 0.72, 0.12), Vector3(-0.62, 0.34, -0.26), _stone)
			var plank := Scenery.box(body, Vector3(1.34, 0.06, 0.62), Vector3(0.0, 0.04, 0.10), _stone)
			plank.rotation.x = 0.06
		"pool":
			# A ring of stones around a shallow dark pool, just off the path. The
			# water is one flat disc, so it cannot read as a hole.
			for i in 5:
				var angle := TAU * float(i) / 5.0
				var stone := Scenery.orb(body, 0.20, Vector3(cos(angle) * 0.62, 0.10, sin(angle) * 0.62), _stone)
				stone.scale = Vector3(1.0, 0.62, 0.9)
			var water := Scenery.ring(body, 0.50, 0.50, Vector3(0.0, 0.07, 0.0), _stone)
			water.rotation.x = PI * 0.5
			water.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		"crate":
			# A small crate with its lid ajar, tipped at the market counter's end:
			# the thing the drop hides behind.
			var crate := Scenery.box(body, Vector3(0.62, 0.52, 0.56), Vector3(0.10, 0.26, -0.10), _stone)
			crate.rotation.y = 0.5
			var lid := Scenery.box(body, Vector3(0.68, 0.06, 0.60), Vector3(0.12, 0.57, -0.08), _cream)
			lid.rotation.y = 0.5
			lid.rotation.z = 0.18
		"ledge":
			# On the wind ledge, a shallow stone bowl in the wind-worn top.
			Scenery.ring(find_root, 0.30, 0.09, Vector3(0.0, 0.04, 0.0), _stone)
		_:
			pass


func _match_find(kind: String) -> void:
	match kind:
		"stone-with-hole":
			# A round stone with a hole worn through it, warm in the middle.
			var pebble := Scenery.orb(find_root, 0.15, Vector3(0.0, 0.13, 0.0), _cream)
			pebble.scale = Vector3(1.0, 0.78, 1.0)
			Scenery.orb(find_root, 0.055, Vector3(0.0, 0.15, 0.10), _warm)
		"tin-bell":
			var bell := Scenery.column(find_root, 0.11, 0.20, Vector3(0.0, 0.14, 0.0), _warm, 10)
			bell.scale = Vector3(1.0, 1.0, 1.0)
			var crown := Scenery.ring(find_root, 0.045, 0.02, Vector3(0.0, 0.26, 0.0), _cream)
			crown.rotation.x = PI * 0.5
		"paper-bird":
			# A folded paper bird: a body, a wing lifted, a beak.
			var belly := Scenery.box(find_root, Vector3(0.26, 0.09, 0.13), Vector3(0.0, 0.10, 0.0), _cream)
			belly.rotation.y = 0.36
			var wing := Scenery.box(find_root, Vector3(0.20, 0.22, 0.03), Vector3(0.03, 0.19, 0.02), _cream)
			wing.rotation.z = -0.46
			Scenery.box(find_root, Vector3(0.06, 0.05, 0.05), Vector3(0.16, 0.13, 0.05), _warm)
		"sea-glass":
			var bead := Scenery.orb(find_root, 0.10, Vector3(0.0, 0.09, 0.0), _warm)
			bead.scale = Vector3(1.0, 0.72, 1.0)
			Scenery.ring(find_root, 0.13, 0.02, Vector3(0.0, 0.09, 0.0), _cream)
		"honey-drop":
			# A honey drop wrapped in cloth: one gold swell, one cream fold.
			var drop := Scenery.orb(find_root, 0.10, Vector3(0.0, 0.10, 0.0), _warm)
			drop.scale = Vector3(1.0, 0.86, 1.0)
			var wrap := Scenery.box(find_root, Vector3(0.24, 0.05, 0.22), Vector3(0.0, 0.03, 0.0), _cream)
			wrap.rotation.y = 0.5
		"wind-shell":
			var shell := Scenery.orb(find_root, 0.11, Vector3(0.0, 0.10, 0.0), _cream)
			shell.scale = Vector3(1.0, 0.56, 0.86)
			Scenery.orb(find_root, 0.045, Vector3(0.0, 0.06, 0.06), _warm)
		_:
			pass


func _process(delta: float) -> void:
	if taken or not is_instance_valid(explorer):
		return
	time += delta
	var gap := flat_gap()
	var pressing := holding()
	if gap <= TOUCH and pressing:
		hold = minf(1.0, hold + delta / HOLD_TIME)
	else:
		hold = maxf(0.0, hold - delta * 1.9)
	# 316: a press that lands inside `NOTICE` but outside `TOUCH` still makes the
	# find lean and lift its light, so the child sees the press land even when it
	# is too far to count. It fades as fast as it comes, so it never looks like
	# a charge.
	notice = move_toward(notice, 1.0 if (pressing and gap <= NOTICE) else 0.0, delta * 5.0)
	# The glow climbs while the hand is down, and the whole prop is shared
	# surfaces, so the charge shows as scale and light, never as a new material.
	var breathe := 0.5 + 0.5 * sin(time * 1.9)
	if is_instance_valid(spark):
		spark.scale = Vector3.ONE * (0.85 + 0.22 * breathe + hold * 1.5 + notice * 0.34)
	if is_instance_valid(ring):
		var wide := 1.0 + hold * 0.20 + notice * 0.10
		ring.scale = Vector3(wide, wide, wide)
	if is_instance_valid(lamp):
		lamp.light_energy = 0.72 + 0.16 * breathe + hold * 1.3 + notice * 0.30
	if hold >= 1.0:
		_lift()


## The one flag that knows the touch button and the pad as well as the keyboard.
## The gather whisk cannot take a find, exactly as it cannot lift a bundle, and a
## beat that owns the hand (the opening) shows nothing and takes nothing.
func holding() -> bool:
	if not is_instance_valid(explorer):
		return false
	var pressing := Input.is_action_pressed("zap")
	if explorer.has_method("zap_held"):
		pressing = bool(explorer.zap_held())
	if explorer.get("using_whisk") == true:
		pressing = false
	if gate.is_valid() and bool(gate.call()):
		pressing = false
	return pressing


## Where the thing itself stands: beside the cover, not at the cover's origin.
func centre() -> Vector3:
	return find_root.global_position if is_instance_valid(find_root) else global_position


func flat_gap() -> float:
	if not is_instance_valid(explorer):
		return 9999.0
	var at := centre()
	return Vector2(explorer.global_position.x - at.x,
		explorer.global_position.z - at.z).length()


## The HUD line, or empty. Written by the world, so a pad shows its own button.
func prompt_text() -> String:
	if taken or not is_instance_valid(explorer):
		return ""
	if gate.is_valid() and bool(gate.call()):
		return ""
	if flat_gap() > REACH:
		return ""
	return PROMPT


func _lift() -> void:
	if taken:
		return
	taken = true
	hold = 1.0
	if is_instance_valid(save):
		save.story[flag] = true
		save.write()
	found.emit(centre())
	_pop()


func _pop() -> void:
	if is_instance_valid(explorer) and explorer.reduced_motion:
		visible = false
		return
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(self, "scale", Vector3(1.18, 1.18, 1.18), 0.10)
	tween.tween_property(self, "position", position + Vector3.UP * 0.40, 0.24)
	tween.chain().tween_property(self, "scale", Vector3(0.01, 0.01, 0.01), 0.14)
	tween.chain().tween_callback(func() -> void: visible = false)
