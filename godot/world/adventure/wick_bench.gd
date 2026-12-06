class_name WickBench
extends Node3D

## Wick's Almost-Works Bench: a small, hand-built machine beside the mill.
## It is not a lesson and not a landmark. It is a character beat: the child
## finds the crank with the ordinary ray, the machine has one glorious
## almost-working moment, and Wick gets to be proud of something that still
## carries an asterisk.
##
## The bench stays alive after the page is earned. Its gear, bird and warm lamp
## are a persistent little "it works" in the world; reduced motion holds every
## moving part without dimming the result.

signal activated(first_time: bool)

const STORY_PAGE := "wick-bench"
const LINE := [
	"story-wick-bench",
	"It works! ... For a given value of works.",
]
const VOICE := "am_puck"

var earned := false
var running := false
var calm := false
var time := 0.0
var joy := 0.0
var target: ZapTarget
var gear: Node3D
var bird: Node3D
var bird_base_y := 0.0
var sign: Label3D
var footnote: Label3D
var plaque: Label3D
var page: MeshInstance3D
var halo: MeshInstance3D
var lamp: OmniLight3D
var lamp_glow: MeshInstance3D


func _ready() -> void:
	_build_bench()
	_refresh()


func setup(found: bool) -> void:
	earned = found
	running = found
	_refresh()


func _build_bench() -> void:
	var wood := Scenery.material(Color("#8c5d3d"), 0.0)
	var dark_wood := Scenery.material(Color("#5e3d2a"), 0.0)
	var brass := Scenery.material(Color("#c59a4f"), 0.12)
	var brass_dark := Scenery.material(Color("#8e6a32"), 0.03)
	var steel := Scenery.material(Color("#aab4bb"), 0.08)
	var paper := Scenery.material(Color("#fff1c9"), 0.42)
	var ink := Scenery.material(Color("#30251f"), 0.0)

	# A workbench tall enough to read as furniture, with a back board that
	# carries the sign and the gear. The silhouette is deliberately lopsided:
	# one side has the crank, the other has a leaning tool box.
	Scenery.box(self, Vector3(1.52, 0.10, 0.64), Vector3(0, 0.86, 0), wood)
	for x in [-1.0, 1.0]:
		for z in [-1.0, 1.0]:
			Scenery.box(self, Vector3(0.12, 0.84, 0.12), Vector3(0.62 * x, 0.43, 0.24 * z), dark_wood)
	Scenery.box(self, Vector3(1.36, 0.06, 0.08), Vector3(0, 0.28, 0.27), dark_wood)
	Scenery.box(self, Vector3(1.34, 0.62, 0.075), Vector3(0, 1.17, -0.27), wood)
	Scenery.box(self, Vector3(1.48, 0.07, 0.10), Vector3(0, 1.50, -0.27), dark_wood)
	Scenery.box(self, Vector3(0.10, 0.70, 0.10), Vector3(-0.70, 1.16, -0.27), dark_wood)
	Scenery.box(self, Vector3(0.10, 0.70, 0.10), Vector3(0.70, 1.16, -0.27), dark_wood)

	# The sign is a real object on the board, not a floating prompt. It starts
	# at ALMOST and flips to WORKS* only after the crank has done its thing.
	sign = Label3D.new()
	sign.name = "WickBenchSign"
	sign.text = "ALMOST"
	sign.font_size = 44
	sign.outline_size = 7
	sign.modulate = Color("#ffe6a3")
	sign.outline_modulate = Color("#241f1a")
	sign.pixel_size = 0.0032
	sign.position = Vector3(-0.20, 1.24, -0.215)
	add_child(sign)
	footnote = Label3D.new()
	footnote.name = "WickBenchFootnote"
	footnote.text = "*when watched"
	footnote.font_size = 20
	footnote.outline_size = 4
	footnote.modulate = Color("#f6d6a0")
	footnote.outline_modulate = Color("#241f1a")
	footnote.pixel_size = 0.0022
	footnote.position = Vector3(-0.14, 1.11, -0.205)
	add_child(footnote)
	footnote.visible = false

	# The gear is a torus with wooden teeth, mounted proud of the board so its
	# turning silhouette reads from the path. It is intentionally a little too
	# large for the bench.
	gear = Node3D.new()
	gear.name = "WickBenchGear"
	gear.position = Vector3(0.50, 1.25, -0.18)
	add_child(gear)
	var rim := Scenery.ring(gear, 0.19, 0.032, Vector3.ZERO, brass)
	rim.rotation.x = PI * 0.5
	for i in 8:
		var angle := TAU * float(i) / 8.0
		var tooth := Scenery.box(gear, Vector3(0.065, 0.115, 0.05), Vector3(cos(angle) * 0.24, sin(angle) * 0.24, 0), brass_dark)
		tooth.rotation.z = angle
	Scenery.orb(gear, 0.075, Vector3.ZERO, steel)
	Scenery.box(gear, Vector3(0.30, 0.035, 0.04), Vector3(0, 0, 0.02), steel).rotation.z = 0.55

	# The bird is the punchline: a spring-loaded tin bird that has been waiting
	# under a teacup for its big moment.
	bird = Node3D.new()
	bird.name = "WickBenchBird"
	bird.position = Vector3(-0.43, 1.10, 0.02)
	add_child(bird)
	bird_base_y = bird.position.y
	var body := Scenery.orb(bird, 0.12, Vector3.ZERO, brass)
	body.scale = Vector3(1.0, 0.85, 1.05)
	Scenery.orb(bird, 0.085, Vector3(0.02, 0.13, 0.02), brass_dark)
	Scenery.box(bird, Vector3(0.09, 0.035, 0.07), Vector3(0.08, 0.12, 0.07), steel)
	Scenery.box(bird, Vector3(0.13, 0.04, 0.05), Vector3(-0.12, 0.01, -0.06), brass_dark).rotation.z = -0.22
	for side in [-1.0, 1.0]:
		Scenery.box(bird, Vector3(0.018, 0.12, 0.018), Vector3(0.045 * side, -0.16, 0), steel)
	Scenery.orb(bird, 0.018, Vector3(0.07, 0.15, 0.065), ink)

	# The crank is the zap target's visual anchor. The target itself is larger
	# than the handle so a child's aim does not have to be exact.
	var crank := Node3D.new()
	crank.name = "WickBenchCrank"
	crank.position = Vector3(0.60, 0.82, 0.34)
	add_child(crank)
	Scenery.column(crank, 0.035, 0.24, Vector3(0, 0, -0.08), steel, 8).rotation.x = PI * 0.5
	Scenery.box(crank, Vector3(0.05, 0.20, 0.05), Vector3(0.09, 0.09, 0), brass)
	Scenery.box(crank, Vector3(0.18, 0.05, 0.05), Vector3(0.17, 0.18, 0), brass_dark)

	# A tool box and a jar of spare springs make the bench feel used.
	Scenery.box(self, Vector3(0.42, 0.18, 0.26), Vector3(-0.48, 0.99, -0.08), dark_wood)
	Scenery.box(self, Vector3(0.36, 0.03, 0.22), Vector3(-0.48, 1.09, -0.08), brass_dark)
	for i in 3:
		var spring := Scenery.ring(self, 0.055, 0.012, Vector3(0.30 + i * 0.075, 1.00, 0.18), steel)
		spring.rotation.x = PI * 0.5
	Scenery.column(self, 0.055, 0.14, Vector3(0.47, 0.99, 0.18), Scenery.material(Color("#cfe3dc"), 0.2), 10)

	# A little paper tag appears after the page is earned: the asterisk has a
	# footnote, and the footnote has an opinion.
	var page_mesh := BoxMesh.new()
	page_mesh.size = Vector3(0.27, 0.014, 0.20)
	page = Scenery.place(self, page_mesh, Vector3(-0.05, 0.98, 0.24), paper)
	page.name = "WickBenchPage"
	page.rotation = Vector3(-1.05, 0.25, 0.04)
	page.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var halo_material := Scenery.material(Color(1.0, 0.82, 0.44, 0.14), 0.8)
	halo_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	halo_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	halo = Scenery.orb(self, 0.46, Vector3(0.43, 1.25, -0.12), halo_material)
	halo.name = "WickBenchHalo"
	halo.scale = Vector3(1.0, 0.85, 1.0)
	halo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	# A named brass plaque anchors the joke in the world.
	plaque = Label3D.new()
	plaque.name = "WickBenchPlaque"
	plaque.text = "ALMOST-WORKS No. 7"
	plaque.font_size = 20
	plaque.outline_size = 4
	plaque.modulate = Color("#f3d59a")
	plaque.outline_modulate = Color("#241f1a")
	plaque.pixel_size = 0.0019
	plaque.position = Vector3(0, 0.70, 0.335)
	add_child(plaque)

	lamp = OmniLight3D.new()
	lamp.name = "WickBenchLamp"
	lamp.light_color = Color("#ffd58a")
	lamp.omni_range = 3.2
	lamp.position = Vector3(-0.62, 1.48, -0.05)
	add_child(lamp)
	lamp_glow = Scenery.orb(self, 0.05, Vector3(-0.62, 1.44, -0.05), Scenery.material(Color("#ffe6a3"), 1.2))
	lamp_glow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	# The bench is solid furniture, but the zap target remains its own layer-2
	# body so the child's walking capsule never mistakes the target for a wall.
	var solid := StaticBody3D.new()
	solid.name = "WickBenchBody"
	solid.collision_layer = 1
	solid.collision_mask = 0
	var collider := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(1.5, 0.96, 0.66)
	collider.shape = shape
	collider.position = Vector3(0, 0.48, 0)
	solid.add_child(collider)
	add_child(solid)
	target = ZapTarget.new(Vector3(1.6, 1.65, 1.0))
	target.name = "WickBenchTarget"
	target.position = Vector3(0, 0.90, 0.16)
	add_child(target)
	target.zapped.connect(zap)


func zap() -> void:
	var first := not earned
	if first:
		earned = true
		running = true
		joy = 2.4
		_refresh()
	else:
		joy = 1.2
		running = true
	activated.emit(first)


func _refresh() -> void:
	if is_instance_valid(sign):
		sign.text = "WORKS*" if earned else "ALMOST"
		sign.modulate = Color("#fff0b0") if earned else Color("#ffe6a3")
	if is_instance_valid(footnote):
		footnote.visible = earned
	if is_instance_valid(page):
		page.visible = earned
	if is_instance_valid(halo):
		halo.visible = earned
	if is_instance_valid(lamp):
		lamp.light_energy = 1.05 if earned else 0.0
	if is_instance_valid(lamp_glow):
		lamp_glow.visible = earned
	if is_instance_valid(bird) and not earned:
		bird.position.y = bird_base_y
		bird.rotation.z = 0.0


## The island calls this once per frame while the child is on the Falls.
func tick(delta: float, reduced_motion: bool) -> void:
	time += delta
	calm = reduced_motion
	joy = maxf(0.0, joy - delta)
	if not running:
		return
	if calm:
		# A child who asked for calm still gets the earned light and the sign.
		# The gear and bird hold exactly where they are.
		return
	if is_instance_valid(gear):
		gear.rotation.z += delta * (2.8 if joy > 0.0 else 0.55)
	if is_instance_valid(bird):
		var bounce := 0.045 + joy * 0.035
		bird.position.y = bird_base_y + sin(time * 4.2) * bounce
		bird.rotation.z = sin(time * 1.7) * 0.08
	if is_instance_valid(lamp):
		lamp.light_energy = 1.05 + sin(time * 2.0) * 0.06
