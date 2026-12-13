class_name MeadowDroppedBundle
extends Node3D

## Piece 229: a cloth bundle dropped on the ground beside the first stretch of the
## Meadow path, a few steps from the spawn.
##
## The question the piece asked was whether one small thing can make a child try a
## second movement without a word of text. The brief asked for crouch; this tree
## has no crouch — no `crouch` action in `project.godot`, no crouch state in
## `Explorer`, no crouch clip in `player.glb`, and the only two commits that touch
## the word are piece 120's pickup that was *lowered* 0.45 m. So the second
## movement here is the one the Meadow already teaches in its opening: **hold**,
## the same held hand `MeadowReturnLantern` asks for on the dark lantern.
##
## A tap on the interact button gives nothing. A held hand lifts the bundle and it
## answers exactly like any other pickup — the fun layer's own tone, spark and
## camera kick, through `FunPass.pickup_answer()` — because a second movement must
## not come with a second reward language.
##
## It is a prop, not a system: no currency, no quest, no count. One flag in the
## save's own story dictionary, the same shape `meadow-return-lit` uses, so a
## returning child finds the ground empty and nothing else has moved.

signal gathered

const AT := Vector2(-6.60, 26.40)
## Close enough that the child is beside it, wide enough that a third-person
## camera can frame both the child and the bundle.
const REACH := 2.4
## Shorter than the lantern's 1.1 s: this is a small thing at the child's feet,
## and the hold only has to be longer than a tap.
const HOLD_TIME := 0.9
const FLAG := "meadow-bundle-open"
## Five words, and the pad's own X replaces the ✦ (the zap action).
const PROMPT := "✦  Hold to lift the bundle"

## The market's own cloth red. Everything else on this stretch of grass is green,
## brown, cream or gold, so a red bundle is the one thing in the frame that cannot
## be read as a grass clump or a pickup.
const CLOTH := Color("#a8322a")
const CREAM := Color("#f1e6c8")
const WARM := Color("#ffcf8a")
## The glint's own energy when nobody is holding: warm at 8 m, not a white dot.
const GLOW_BASE := 0.75

var game
var explorer: Explorer
var taken := false
var hold := 0.0
var gap := 9999.0
var time := 0.0
var cloth_material: StandardMaterial3D
var cream_material: StandardMaterial3D
var warm_material: StandardMaterial3D
var ring: MeshInstance3D
var spark: MeshInstance3D
## Everything the prop is made of, under one node, so the whole thing can be
## sized once and the lift's own pop can still scale the prop from 1.
var body: Node3D


func setup(owner_game, who: Explorer) -> void:
	game = owner_game
	explorer = who


func _ready() -> void:
	# The save decides before anything is built, so a returning child never sees a
	# frame of a bundle they already lifted.
	taken = bool(game.progress.story.get(FLAG, false)) if is_instance_valid(game) else false
	position = Vector3(AT.x, GroundProbe.height(self, AT.x, AT.y), AT.y)
	_build()
	if taken:
		visible = false


## Three materials for the whole prop, made once. Every one of them is a shader
## program the Meadow compiles the first time it draws them (224), so the count is
## a frame cost, not a tidiness question. The warm one is the same warm-emissive
## recipe piece 228's market pass already compiles.
func _build() -> void:
	cloth_material = Scenery.material(CLOTH)
	cream_material = Scenery.material(CREAM)
	warm_material = Scenery.material(WARM, GLOW_BASE)
	# A child-sized bag, not a prop-sized one: at 8 m it has to be a thing the eye
	# lands on, and the whole Meadow is already busy at that distance.
	body = Node3D.new()
	body.name = "Body"
	body.scale = Vector3.ONE * 1.30
	# The mouth faces north, up the path: the child walks at it from the spawn.
	body.rotation.y = -PI * 0.5
	add_child(body)
	# A cloth sack lying on its side, its mouth open toward the path: at 8 m the
	# shape has to read as something dropped and worth going to, and a bag has a
	# silhouette a child can name where a roll of cloth is only a lump.
	# The cloth it was wrapped in, spread on the grass: a pale shape on green is
	# what the eye catches at 8 m, and it says "set down here" without a marker.
	var spread := Scenery.orb(body, 0.50, Vector3(0.10, 0.02, 0.0), cream_material)
	spread.scale = Vector3(1.0, 0.055, 0.88)
	spread.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var belly := Scenery.orb(body, 0.31, Vector3(0.0, 0.25, 0.0), cloth_material)
	belly.scale = Vector3(1.0, 0.86, 0.82)
	belly.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var neck := Scenery.orb(body, 0.16, Vector3(0.30, 0.17, 0.03), cloth_material)
	neck.scale = Vector3(1.0, 0.9, 0.92)
	neck.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# The cream tie just behind the mouth: the pale band is the one detail that
	# says "tied up" rather than "a red lump", and the collar behind it.
	var tie := Scenery.ring(body, 0.185, 0.05, Vector3(0.20, 0.20, 0.02), cream_material)
	tie.rotation.y = PI * 0.5
	tie.rotation.z = 0.12
	tie.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	Scenery.box(body, Vector3(0.16, 0.03, 0.11), Vector3(0.20, 0.32, 0.02), cream_material)
	# What fell out of the open mouth: three warm round things on the grass.
	for spot in [Vector3(0.46, 0.06, 0.12), Vector3(0.55, 0.055, -0.02), Vector3(0.42, 0.05, -0.16)]:
		var berry := Scenery.orb(body, 0.058, spot, warm_material)
		berry.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# The read at 8 m: one warm ring on the grass around the bundle, and a small
	# spark over it. Both are the same material as the goods, so the charge shows
	# here and nowhere else.
	ring = Scenery.ring(body, 0.58, 0.09, Vector3(0.0, 0.07, 0.0), warm_material)
	ring.rotation.x = PI * 0.5
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# The one thing that reads at 8 m in this game's own language: a warm glow over
	# the spot. It is also the charge, so the child sees the hand working.
	spark = Scenery.orb(body, 0.135, Vector3(0.10, 0.56, 0.02), warm_material)
	spark.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var light := OmniLight3D.new()
	light.light_color = WARM
	light.light_energy = 0.95
	light.omni_range = 4.0
	light.shadow_enabled = false
	light.position = Vector3(0.05, 0.50, 0.0)
	add_child(light)
	add_to_group("meadow_bundle")


func _process(delta: float) -> void:
	if taken or not is_instance_valid(explorer) or not is_instance_valid(game):
		return
	time += delta
	gap = flat_gap()
	# A slow breath in the glint, so the thing reads as something waiting even on a
	# frame where the child is standing still.
	var breathe := 0.5 + 0.5 * sin(time * 2.1)
	var pressing := holding()
	if gap <= REACH and pressing:
		hold = minf(1.0, hold + delta / HOLD_TIME)
	else:
		hold = maxf(0.0, hold - delta * 1.8)
	if is_instance_valid(warm_material):
		warm_material.emission_energy_multiplier = GLOW_BASE + 0.22 * breathe + hold * 2.9
	if is_instance_valid(ring):
		var wide := 1.0 + hold * 0.16
		ring.scale = Vector3(wide, wide, wide)
	if is_instance_valid(spark):
		spark.scale = Vector3.ONE * (1.0 + hold * 1.15)
	if hold >= 1.0:
		_lift()


## `zap_held()` is the one flag that knows the touch button and the pad as well as
## the keyboard, so a held hand on any device reads the same. The gather whisk is a
## different tool and does not lift a bundle, exactly as it cannot pay a lantern.
func holding() -> bool:
	if not is_instance_valid(explorer):
		return false
	var pressing := Input.is_action_pressed("zap")
	if explorer.has_method("zap_held"):
		pressing = bool(explorer.zap_held())
	if explorer.get("using_whisk") == true:
		pressing = false
	if is_instance_valid(game) and game.has_method("_opening_arc") and bool(game._opening_arc()):
		# The opening's own beats own the hand until the lantern is lit.
		pressing = false
	return pressing


func flat_gap() -> float:
	if not is_instance_valid(explorer):
		return 9999.0
	return Vector2(explorer.global_position.x - global_position.x,
		explorer.global_position.z - global_position.z).length()


## The HUD line, or empty. Written by the world, so a pad shows its own button.
func prompt_text() -> String:
	if taken or not is_instance_valid(explorer):
		return ""
	if is_instance_valid(game) and game.has_method("_opening_arc") and bool(game._opening_arc()):
		return ""
	if flat_gap() > REACH:
		return ""
	return PROMPT


func _lift() -> void:
	if taken:
		return
	taken = true
	hold = 1.0
	if is_instance_valid(game):
		game.progress.story[FLAG] = true
		game.progress.write()
	_answer()
	_pop()
	gathered.emit()


## Exactly the answer any other pickup gives, asked of the fun layer rather than
## rebuilt here: same tone, same spark, same camera kick.
func _answer() -> void:
	var fun = null
	if is_instance_valid(game) and is_instance_valid(game.island):
		fun = game.island.get("fun_pass")
	if is_instance_valid(fun) and fun.has_method("pickup_answer"):
		fun.pickup_answer(global_position + Vector3(0, 0.32, 0))
	elif is_instance_valid(explorer):
		explorer.fun_feedback(0.25, "pickup")


func _pop() -> void:
	if is_instance_valid(explorer) and explorer.reduced_motion:
		visible = false
		return
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(self, "scale", Vector3(1.22, 1.22, 1.22), 0.10)
	tween.tween_property(self, "position", position + Vector3.UP * 0.5, 0.26)
	tween.chain().tween_property(self, "scale", Vector3(0.01, 0.01, 0.01), 0.14)
	tween.chain().tween_callback(func() -> void: visible = false)
