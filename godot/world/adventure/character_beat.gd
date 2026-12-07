class_name CharacterBeat
extends Node3D

## Two small resident beats, built from the same ordinary-ray, Story-page and
## voice seams as Honey's nest and Wick's bench. Each one sits in its resident's
## own corner of the island and changes only after the child walks up and zaps
## the real prop. The page is paid once by IslandRuntime; this node never touches
## the save.

signal narrated(line: Array)
signal page_earned(page_id: String)

const BEATS := {
	"grove": {
		"friend": "Friend3",
		"page": "grove-bramble-nap",
		"title": "THE THOROUGH NAP",
		"line": [
			"story-grove-bramble-nap",
			"I was not asleep. I was inspecting the inside of my eyelids. Very thorough.",
		],
		"repeat": [
			"story-grove-bramble-nap-repeat",
			"The inspection continues. The eyelids have passed.",
		],
	},
	"peaks": {
		"friend": "Friend0",
		"page": "peaks-warm-inside",
		"title": "WARM INSIDE",
		"line": [
			"story-peaks-warm-inside",
			"Cold outside, warm inside. That is me. Also the tea. Mostly me.",
		],
		"repeat": [
			"story-peaks-warm-inside-repeat",
			"The tea is still warm. The Snow Puff is still smug about it.",
		],
	},
}

var zone := ""
var page_id := ""
var earned := false
var target: ZapTarget
var sign: Label3D
var footnote: Label3D
var plaque: Label3D
var page: MeshInstance3D
var halo: MeshInstance3D
var lamp: OmniLight3D
var glow: MeshInstance3D
var time := 0.0
var joy := 0.0
var fireflies: Array[MeshInstance3D] = []
var firefly_home: Array[Vector3] = []
var blanket: MeshInstance3D
var flame: Node3D
var steam: CPUParticles3D
var scarf: Node3D


static func spec(zone_id: String) -> Dictionary:
	return BEATS.get(zone_id, {}) as Dictionary


## The two props are not in the Meadow scene. Draw both once under the loading
## veil so the first island visit never compiles their materials on screen.
static func warm_preview(host: Node3D, catalog: AdventureContent) -> Node3D:
	var holder := Node3D.new()
	holder.name = "CharacterBeatWarmupPreview"
	holder.position = Vector3(0, -82, 0)
	host.add_child(holder)
	for key: String in BEATS:
		var preview := CharacterBeat.new()
		preview.name = "Warm" + key.capitalize()
		preview.setup(key, false)
		holder.add_child(preview)
		var line: Array = BEATS[key].line
		if catalog != null and not line.is_empty():
			catalog.clip(str(line[0]))
		var repeat: Array = BEATS[key].repeat
		if catalog != null and not repeat.is_empty():
			catalog.clip(str(repeat[0]))
	return holder


func setup(zone_id: String, found: bool) -> void:
	zone = zone_id
	earned = found
	var data := spec(zone)
	page_id = str(data.get("page", ""))


func _ready() -> void:
	_build_common()
	if zone == "grove":
		_build_grove()
	else:
		_build_peaks()
	_refresh()


func _build_common() -> void:
	var wood := Scenery.material(Color("#765039"), 0.0)
	var dark_wood := Scenery.material(Color("#4f3728"), 0.02)
	var stone := Scenery.material(Color("#a99a84"))
	var cream := Scenery.material(Color("#fff1c9"), 0.34)
	var brass := Scenery.material(Color("#c79a4b"), 0.1)
	var ink := Scenery.material(Color("#322822"))

	# A low, ordinary base, two sign posts and a real board. The silhouette is
	# furniture first, not a floating prompt.
	Scenery.box(self, Vector3(2.15, 0.12, 0.92), Vector3(0, 0.06, 0), dark_wood)
	Scenery.box(self, Vector3(2.02, 0.08, 0.80), Vector3(0, 0.14, 0), stone)
	for x in [-0.88, 0.88]:
		Scenery.column(self, 0.075, 1.95, Vector3(x, 1.00, -0.30), wood, 7)
	Scenery.box(self, Vector3(1.94, 0.64, 0.075), Vector3(0, 1.55, -0.28), wood)
	Scenery.box(self, Vector3(1.72, 0.50, 0.045), Vector3(0, 1.55, -0.235), dark_wood)

	sign = Label3D.new()
	sign.name = "CharacterBeatSign"
	sign.font_size = 37
	sign.outline_size = 6
	sign.modulate = Color("#ffe9ad")
	sign.outline_modulate = Color("#2e241d")
	sign.pixel_size = 0.0027
	sign.position = Vector3(0, 1.63, -0.195)
	add_child(sign)
	footnote = Label3D.new()
	footnote.name = "CharacterBeatFootnote"
	footnote.font_size = 19
	footnote.outline_size = 4
	footnote.modulate = Color("#f4d59a")
	footnote.outline_modulate = Color("#2e241d")
	footnote.pixel_size = 0.0022
	footnote.position = Vector3(0, 1.42, -0.19)
	add_child(footnote)

	# A small brass plaque names the resident even when the beat is still unread.
	plaque = Label3D.new()
	plaque.name = "CharacterBeatPlaque"
	plaque.text = "BRAMBLE PUFF'S QUIET DELL" if zone == "grove" else "SNOW PUFF'S WARM SPOT"
	plaque.font_size = 16
	plaque.outline_size = 4
	plaque.modulate = Color("#f3d59a")
	plaque.outline_modulate = Color("#2e241d")
	plaque.pixel_size = 0.0018
	plaque.position = Vector3(0, 0.36, 0.48)
	add_child(plaque)

	# The earned page is a real object on the stand, with a halo and a warm
	# practical light. Both are hidden until the beat is read.
	var page_mesh := BoxMesh.new()
	page_mesh.size = Vector3(0.42, 0.30, 0.02)
	page = Scenery.place(self, page_mesh, Vector3(0, 0.92, 0.30), cream)
	page.name = "CharacterBeatPage"
	page.rotation = Vector3(-0.18, 0.0, 0.03)
	page.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var halo_mat := Scenery.material(Color(1.0, 0.84, 0.48, 0.15), 0.8)
	halo_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	halo_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	halo = Scenery.orb(self, 0.46, Vector3(0, 1.15, 0.18), halo_mat)
	halo.name = "CharacterBeatHalo"
	halo.scale = Vector3(1.1, 0.85, 1.0)
	halo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	lamp = OmniLight3D.new()
	lamp.name = "CharacterBeatLamp"
	lamp.light_color = Color("#ffd28a")
	lamp.omni_range = 3.5
	lamp.position = Vector3(0, 1.75, 0.10)
	add_child(lamp)
	glow = Scenery.orb(self, 0.075, Vector3(0, 1.48, 0.14), Scenery.material(Color("#ffe39a"), 1.2))
	glow.name = "CharacterBeatGlow"
	glow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	# The target is deliberately larger than the prop's small details so a
	# child's ordinary aim does not have to find a cup or a twig.
	target = ZapTarget.new(Vector3(1.75, 1.35, 1.15))
	target.name = "CharacterBeatTarget"
	target.position = Vector3(0, 1.02, 0.22)
	add_child(target)
	target.zapped.connect(zap)

	var solid := StaticBody3D.new()
	solid.name = "CharacterBeatBody"
	solid.collision_layer = 1
	solid.collision_mask = 0
	var collider := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(2.05, 0.85, 0.85)
	collider.shape = shape
	collider.position = Vector3(0, 0.43, 0)
	solid.add_child(collider)
	add_child(solid)


func _build_grove() -> void:
	var moss := Scenery.material(Color("#7da85a"), 0.03)
	var moss_dark := Scenery.material(Color("#4f743c"), 0.0)
	var cream := Scenery.material(Color("#fff0c8"), 0.22)
	var twig := Scenery.material(Color("#6a4a31"))
	var star := Scenery.material(Color("#ffe28d"), 0.9)
	footnote.text = "SHHH... INSPECTING EYELIDS"

	# A bramble bed: low woven sides, a moss mattress, one absurdly small pillow.
	# The bed sits behind the sign, not between the child's aim and the board.
	var bed := Node3D.new()
	bed.name = "BrambleBed"
	bed.position = Vector3(0, 0, -0.82)
	add_child(bed)
	for side in [-1.0, 1.0]:
		var rail := Scenery.box(bed, Vector3(1.78, 0.10, 0.12), Vector3(0, 0.36, side * 0.36), twig)
		rail.rotation.z = 0.03 * side
	Scenery.box(bed, Vector3(1.62, 0.16, 0.62), Vector3(0, 0.31, 0), moss)
	blanket = Scenery.box(bed, Vector3(1.30, 0.09, 0.54), Vector3(0.13, 0.40, 0.02), moss_dark)
	blanket.name = "BrambleBlanket"
	Scenery.box(bed, Vector3(0.48, 0.16, 0.34), Vector3(-0.50, 0.46, -0.02), cream).rotation.z = 0.08
	var pillow_seam := Scenery.box(bed, Vector3(0.02, 0.16, 0.34), Vector3(-0.50, 0.47, -0.02), moss)
	pillow_seam.rotation.z = 0.08
	for i in 7:
		var angle := TAU * float(i) / 7.0
		var thorn := Scenery.column(bed, 0.035, 0.44, Vector3(cos(angle) * 0.93, 0.33, sin(angle) * 0.48 + 0.04), twig, 5)
		thorn.rotation.z = cos(angle) * 0.28

	# The bramble canopy is a loose crown, not a wall: the child can see the
	# sleeping shape and the little page shelf from the path.
	for i in 5:
		var twig_arc := Scenery.box(bed, Vector3(0.06, 0.52, 0.06), Vector3(-0.72 + i * 0.36, 0.88, -0.35), twig)
		twig_arc.rotation.z = (i - 2) * 0.16
	Scenery.orb(bed, 0.24, Vector3(0.20, 0.84, -0.30), moss_dark).scale = Vector3(1.5, 0.55, 0.75)
	for i in 4:
		Scenery.orb(bed, 0.12, Vector3(-0.45 + i * 0.29, 0.86 + sin(i * 1.8) * 0.06, -0.18), moss)
	for i in 3:
		var light := Scenery.orb(bed, 0.045, Vector3(-0.52 + i * 0.50, 1.10, 0.18), star)
		light.name = "BrambleFirefly%d" % i
		light.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		fireflies.append(light)
		firefly_home.append(light.position)

	# One tiny "do not disturb" book is the joke and the page shelf all at once.
	var book := Scenery.box(bed, Vector3(0.36, 0.05, 0.26), Vector3(0, 0.23, 0.56), cream)
	book.rotation.y = 0.18


func _build_peaks() -> void:
	var stone := Scenery.material(Color("#8e8174"))
	var dark_stone := Scenery.material(Color("#5d554e"))
	var copper := Scenery.material(Color("#b9753d"), 0.22)
	var cream := Scenery.material(Color("#fff0c8"), 0.22)
	var wool := Scenery.material(Color("#c76b57"), 0.02)
	var ember := Scenery.material(Color("#ffad4f"), 1.2)
	footnote.text = "COLD OUTSIDE / WARM INSIDE"

	# A little summit hearth: three stones, a copper bowl, a tripod and two cups.
	for i in 6:
		var angle := TAU * float(i) / 6.0
		var rock := Scenery.orb(self, 0.25, Vector3(cos(angle) * 0.72, 0.22, sin(angle) * 0.44), stone)
		rock.scale = Vector3(1.1, 0.72, 0.9)
		rock.rotation.y = angle
	Scenery.column(self, 0.58, 0.16, Vector3(0, 0.31, 0), dark_stone, 12)
	Scenery.column(self, 0.44, 0.09, Vector3(0, 0.40, 0), copper, 12)
	flame = Node3D.new()
	flame.name = "PeaksFlame"
	flame.position = Vector3(0, 0.50, 0)
	add_child(flame)
	for i in 3:
		var tongue := Scenery.orb(flame, 0.11 - i * 0.022, Vector3((i - 1) * 0.05, i * 0.07, 0), ember)
		tongue.scale = Vector3(0.8, 1.65, 0.8)
	for side in [-1.0, 1.0]:
		var leg := Scenery.column(self, 0.025, 0.82, Vector3(side * 0.34, 0.72, 0.02), dark_stone, 5)
		leg.rotation.z = side * 0.18
	Scenery.ring(self, 0.31, 0.025, Vector3(0, 1.10, 0.02), copper).rotation.x = PI * 0.5
	var cup := Scenery.column(self, 0.12, 0.17, Vector3(-0.34, 1.14, 0.02), cream, 10)
	cup.rotation.z = -0.08
	var cup2 := Scenery.column(self, 0.10, 0.15, Vector3(0.29, 1.12, 0.06), copper, 10)
	cup2.rotation.z = 0.10
	# A scarf on a peg: the resident's own warm thing, not a generic banner.
	var peg := Scenery.box(self, Vector3(0.06, 0.50, 0.06), Vector3(-0.78, 0.82, 0.06), dark_stone)
	peg.rotation.z = -0.14
	scarf = Node3D.new()
	scarf.name = "PeaksScarf"
	scarf.position = Vector3(-0.70, 1.00, 0.08)
	add_child(scarf)
	Scenery.orb(scarf, 0.16, Vector3.ZERO, wool).scale = Vector3(0.85, 0.55, 0.35)
	Scenery.box(scarf, Vector3(0.16, 0.44, 0.055), Vector3(0.06, -0.28, 0), wool).rotation.z = 0.08
	Scenery.box(scarf, Vector3(0.44, 0.12, 0.08), Vector3(0.16, -0.47, 0), wool).rotation.z = -0.10

	steam = CPUParticles3D.new()
	steam.name = "PeaksSteam"
	steam.amount = 10
	steam.lifetime = 1.2
	steam.one_shot = false
	steam.emitting = false
	steam.position = Vector3(0, 0.54, 0)
	steam.direction = Vector3.UP
	steam.spread = 14.0
	steam.initial_velocity_min = 0.25
	steam.initial_velocity_max = 0.55
	steam.gravity = Vector3(0, 0.10, 0)
	steam.scale_amount_min = 0.18
	steam.scale_amount_max = 0.34
	var puff_mesh := SphereMesh.new()
	puff_mesh.radius = 0.10
	puff_mesh.height = 0.20
	puff_mesh.radial_segments = 6
	puff_mesh.rings = 3
	var puff_mat := Scenery.material(Color(0.92, 0.95, 0.95, 0.24), 0.0)
	puff_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	puff_mesh.material = puff_mat
	steam.mesh = puff_mesh
	add_child(steam)


func zap() -> void:
	var first := not earned
	if first:
		earned = true
		joy = 2.2
		_refresh()
		page_earned.emit(page_id)
	narrated.emit(spec(zone).get("line" if first else "repeat", []))
	if not first:
		joy = 1.0


func _refresh() -> void:
	var data := spec(zone)
	if is_instance_valid(sign):
		sign.text = str(data.get("title", "")) if earned else ("NAPPING" if zone == "grove" else "STOKING")
		sign.modulate = Color("#fff0b0") if earned else Color("#ffe9ad")
	if is_instance_valid(footnote):
		footnote.visible = true
		if earned:
			footnote.text = "STORY KEPT" if zone == "grove" else "WARM INSIDE: CONFIRMED"
	if is_instance_valid(page):
		page.visible = earned
	if is_instance_valid(halo):
		halo.visible = earned
	if is_instance_valid(lamp):
		lamp.light_energy = 1.05 if earned else 0.0
	if is_instance_valid(glow):
		glow.visible = earned
	if is_instance_valid(steam):
		steam.emitting = earned
	if is_instance_valid(flame):
		flame.visible = earned
	if is_instance_valid(blanket):
		blanket.position.y = 0.40


func tick(delta: float, reduced_motion: bool) -> void:
	time += delta
	joy = maxf(0.0, joy - delta)
	if not earned:
		return
	if zone == "grove":
		if reduced_motion:
			return
		for i in fireflies.size():
			fireflies[i].position = firefly_home[i] + Vector3(sin(time * 0.9 + i * 2.1) * 0.10, sin(time * 1.7 + i) * 0.06, cos(time * 0.7 + i) * 0.07)
		if is_instance_valid(blanket):
			blanket.position.y = 0.40 + sin(time * 1.2) * 0.012
		if is_instance_valid(page):
			page.rotation.y = sin(time * 0.8) * 0.08
		return
	if is_instance_valid(flame) and not reduced_motion:
		var flicker := 1.0 + sin(time * 11.0) * 0.08 + sin(time * 17.0) * 0.04
		flame.scale = Vector3(flicker, 1.0 + sin(time * 9.0) * 0.10, flicker)
	if is_instance_valid(scarf) and not reduced_motion:
		scarf.rotation.z = sin(time * 1.9) * 0.035
	if is_instance_valid(lamp):
		lamp.light_energy = 1.05 if reduced_motion else 1.08 + sin(time * 5.0) * 0.05

