class_name PagePuffStory
extends Node3D

## Page Puff's Choose the Next Page: a small story stand in Letterleaf Grove.
## The child picks one of two picture endings with the ordinary zap ray. The
## chosen ending is remembered as a Story page, changes the little tableau for
## good, and can be retold but never re-chosen. It is scenery and a character
## beat, not a landmark, lesson or treasure.

signal chosen(page_id: String)
signal retold(line: Array)

const MOSSY := AdventureSave.STORY_PAGE_GROVE_MOSSY
const STARRY := AdventureSave.STORY_PAGE_GROVE_STARRY
const LINES := {
	MOSSY: ["story-page-mossy", "Ooh, a sleepy ending! The moth gets the pillow. Obviously."],
	STARRY: ["story-page-starry", "A daring ending! The kite gets the moon. Obviously."],
}
const TITLES := {
	MOSSY: "THE SLEEPY ENDING",
	STARRY: "THE DARING ENDING",
}

var chosen_id := ""
var cards: Dictionary = {}
var targets: Dictionary = {}
var replay_target: ZapTarget
var mossy_tableau: Node3D
var starry_tableau: Node3D
var header: Label3D
var sign: Label3D
var page: MeshInstance3D
var page_frame: Node3D
var page_mossy: Node3D
var page_starry: Node3D
var halo: MeshInstance3D
var lamp: OmniLight3D
var glow: MeshInstance3D
var moth_wings: Array[MeshInstance3D] = []
var mobile: Node3D
var kite: Node3D
var time := 0.0


func _ready() -> void:
	_build_stand()
	_refresh()


func setup(found: String) -> void:
	chosen_id = found if found == MOSSY or found == STARRY else ""
	_refresh()


func _build_stand() -> void:
	var wood := Scenery.material(Color("#80543a"), 0.0)
	var dark_wood := Scenery.material(Color("#553927"), 0.03)
	var cream := Scenery.material(Color("#fff1c9"), 0.12)
	var ink := Scenery.material(Color("#35251e"))
	var brass := Scenery.material(Color("#c79a4b"), 0.08)
	var moss := Scenery.material(Color("#8dbd67"), 0.10)
	var moss_dark := Scenery.material(Color("#5e8b49"))
	var star := Scenery.material(Color("#ffd36e"), 0.7)
	var star_dark := Scenery.material(Color("#e7a83c"), 0.2)
	var moth := Scenery.material(Color("#d8c7a0"), 0.03)

	# A real little street theatre: a stout base, two story boards and a shelf
	# for the ending. Its silhouette is deliberately wider at the bottom so it
	# reads as a place to walk up to, not another sign.
	Scenery.box(self, Vector3(2.0, 0.12, 0.72), Vector3(0, 0.06, 0), dark_wood)
	for x in [-0.82, 0.82]:
		# 464: the two post tops sat on the shelf bottom at 0.00 mm (144 cm2
		# each). The posts now reach 10 mm up into the shelf.
		Scenery.box(self, Vector3(0.12, 0.87, 0.12), Vector3(x, 0.465, 0.16), wood)
		Scenery.box(self, Vector3(0.10, 0.36, 0.10), Vector3(x * 0.82, 0.78, -0.15), wood)
	Scenery.box(self, Vector3(1.92, 0.08, 0.54), Vector3(0, 0.93, 0), wood)
	Scenery.box(self, Vector3(1.84, 0.06, 0.08), Vector3(0, 1.68, -0.20), dark_wood)
	Scenery.box(self, Vector3(0.08, 0.72, 0.08), Vector3(-0.88, 1.34, -0.20), dark_wood)
	Scenery.box(self, Vector3(0.08, 0.72, 0.08), Vector3(0.88, 1.34, -0.20), dark_wood)

	# The two choices are pictures first: a mossy cushion with a sleepy moon,
	# and a bright kite with a star. The tiny words mirror the spoken line but
	# are not needed to tell the two apart.
	for id in [MOSSY, STARRY]:
		var card := Node3D.new()
		card.name = "StoryCardMossy" if id == MOSSY else "StoryCardStarry"
		card.position = Vector3(-0.52 if id == MOSSY else 0.52, 1.27, 0.08)
		add_child(card)
		cards[id] = card
		Scenery.box(card, Vector3(0.76, 0.62, 0.045), Vector3.ZERO, cream)
		Scenery.box(card, Vector3(0.80, 0.66, 0.025), Vector3(0, 0, -0.02), dark_wood)
		if id == MOSSY:
			Scenery.orb(card, 0.17, Vector3(0, 0.04, 0.05), moss).scale = Vector3(1.2, 0.72, 0.3)
			Scenery.orb(card, 0.12, Vector3(-0.11, 0.13, 0.08), Scenery.material(Color("#fff2b3"), 0.5))
			Scenery.orb(card, 0.10, Vector3(-0.07, 0.14, 0.10), cream)
		else:
			var kite_mesh := BoxMesh.new()
			kite_mesh.size = Vector3(0.24, 0.24, 0.035)
			var kite_piece := Scenery.place(card, kite_mesh, Vector3(0, 0.08, 0.05), star)
			kite_piece.rotation.z = PI * 0.25
			Scenery.box(card, Vector3(0.025, 0.23, 0.03), Vector3(0.02, -0.13, 0.05), star_dark)
			Scenery.orb(card, 0.055, Vector3(0.16, 0.22, 0.04), star)
		var title := Label3D.new()
		title.name = "StoryCardTitle"
		title.text = "MOSSY" if id == MOSSY else "STARRY"
		title.font_size = 20
		title.outline_size = 4
		title.modulate = Color("#41352a")
		title.pixel_size = 0.0031
		title.position = Vector3(0, -0.22, 0.06)
		card.add_child(title)
		var target := ZapTarget.new(Vector3(0.88, 0.80, 0.44))
		target.name = "StoryCardTargetMossy" if id == MOSSY else "StoryCardTargetStarry"
		target.position = Vector3(0, 0, 0.06)
		card.add_child(target)
		target.set_meta("whisk", true)  # 534: a Leafwhisk click chooses too.
		target.zapped.connect(_choose.bind(id))
		targets[id] = target

	header = Label3D.new()
	header.name = "StoryChoiceHeader"
	header.text = "PAGE PUFF PRESENTS"
	header.font_size = 22
	header.outline_size = 5
	header.modulate = Color("#fff4ce")
	header.outline_modulate = Color("#3c2d24")
	header.pixel_size = 0.0026
	header.position = Vector3(0, 1.66, 0.06)
	add_child(header)

	# The ending shelf. Both tableaux are built once and toggled, so a reload
	# restores the same little scene without rebuilding or repainting it.
	mossy_tableau = Node3D.new()
	mossy_tableau.name = "MossyEnding"
	mossy_tableau.position = Vector3(0, 1.42, 0.02)
	add_child(mossy_tableau)
	Scenery.orb(mossy_tableau, 0.22, Vector3(0, -0.04, 0), moss).scale = Vector3(1.35, 0.55, 0.62)
	var moth_body := Scenery.orb(mossy_tableau, 0.055, Vector3(0.02, 0.11, 0.03), ink)
	moth_body.scale = Vector3(1.25, 0.8, 0.8)
	for side in [-1.0, 1.0]:
		var wing := Scenery.orb(mossy_tableau, 0.09, Vector3(0.12 * side, 0.14, 0.02), moth)
		wing.scale = Vector3(1.25, 0.34, 0.58)
		wing.rotation.z = 0.22 * side
		moth_wings.append(wing)
	Scenery.orb(mossy_tableau, 0.06, Vector3(-0.19, 0.25, 0.03), Scenery.material(Color("#fff1af"), 0.8))
	Scenery.column(mossy_tableau, 0.025, 0.30, Vector3(0.23, 0.15, 0.0), brass, 8).rotation.z = -0.18
	Scenery.box(mossy_tableau, Vector3(0.30, 0.045, 0.25), Vector3(0.0, -0.10, 0.02), cream)

	starry_tableau = Node3D.new()
	starry_tableau.name = "StarryEnding"
	starry_tableau.position = Vector3(0, 1.42, 0.02)
	add_child(starry_tableau)
	Scenery.box(starry_tableau, Vector3(0.42, 0.045, 0.30), Vector3(0, -0.10, 0.02), dark_wood)
	Scenery.column(starry_tableau, 0.025, 0.58, Vector3(0, 0.18, 0), brass, 8)
	mobile = Node3D.new()
	mobile.name = "StoryMobile"
	mobile.position = Vector3(0, 0.46, 0)
	starry_tableau.add_child(mobile)
	Scenery.box(mobile, Vector3(0.44, 0.035, 0.035), Vector3(0, 0.02, 0), brass)
	for x in [-0.31, 0.0, 0.31]:
		Scenery.box(mobile, Vector3(0.018, 0.22, 0.018), Vector3(x, -0.10, 0), brass)
		var hanging := Scenery.orb(mobile, 0.065, Vector3(x, -0.25, 0), star if x == 0 else star_dark)
		hanging.scale = Vector3(0.8, 1.2, 0.8)
	kite = Node3D.new()
	kite.name = "StoryKite"
	kite.position = Vector3(0.25, 0.18, 0.14)
	starry_tableau.add_child(kite)
	Scenery.box(kite, Vector3(0.20, 0.20, 0.035), Vector3.ZERO, star).rotation.z = PI * 0.25
	Scenery.box(kite, Vector3(0.018, 0.28, 0.02), Vector3(0.06, -0.22, 0), star_dark).rotation.z = 0.25
	Scenery.orb(starry_tableau, 0.055, Vector3(-0.20, 0.28, 0.02), star)

	# The chosen plaque is a real object in the world; the HUD only mirrors the
	# page count, never the choice.
	sign = Label3D.new()
	sign.name = "StoryEndingSign"
	sign.font_size = 21
	sign.outline_size = 4
	sign.modulate = Color("#fff0b2")
	sign.outline_modulate = Color("#3c2d24")
	sign.pixel_size = 0.0026
	sign.position = Vector3(0, 0.52, 0.33)
	add_child(sign)

	# The chosen page is the largest surface on the stand: a real open page a
	# child can see from the path, not a tiny card lying flat on the shelf.
	var page_mesh := BoxMesh.new()
	page_mesh.size = Vector3(0.84, 0.60, 0.025)
	page = Scenery.place(self, page_mesh, Vector3(0, 0.98, 0.32), cream)
	page.name = "StoryPage"
	page_frame = Node3D.new()
	page_frame.name = "StoryPageFrame"
	add_child(page_frame)
	for edge in [Vector3(0, 0.31, 0.34), Vector3(0, -0.31, 0.34)]:
		Scenery.box(page_frame, Vector3(0.92, 0.035, 0.035), edge, dark_wood)
	for edge in [Vector3(-0.45, 0, 0.34), Vector3(0.45, 0, 0.34)]:
		Scenery.box(page_frame, Vector3(0.035, 0.62, 0.035), edge, dark_wood)
	page_mossy = Node3D.new()
	page_mossy.name = "PageMossyArt"
	page_mossy.position = Vector3(0, 0.98, 0.338)
	add_child(page_mossy)
	Scenery.orb(page_mossy, 0.23, Vector3(0, -0.01, 0), moss).scale = Vector3(1.25, 0.78, 0.08)
	Scenery.orb(page_mossy, 0.13, Vector3(-0.18, 0.13, 0.02), Scenery.material(Color("#fff2b3"), 0.5))
	Scenery.orb(page_mossy, 0.11, Vector3(-0.14, 0.14, 0.04), cream)
	Scenery.orb(page_mossy, 0.055, Vector3(0.14, 0.02, 0.04), moth).scale = Vector3(1.4, 0.7, 0.15)
	Scenery.orb(page_mossy, 0.09, Vector3(0.24, 0.07, 0.02), moth).scale = Vector3(0.8, 0.35, 0.12)
	page_starry = Node3D.new()
	page_starry.name = "PageStarryArt"
	page_starry.position = Vector3(0, 0.98, 0.338)
	add_child(page_starry)
	Scenery.box(page_starry, Vector3(0.28, 0.28, 0.018), Vector3(-0.08, 0.03, 0), star).rotation.z = PI * 0.25
	Scenery.box(page_starry, Vector3(0.012, 0.50, 0.012), Vector3(-0.08, -0.20, 0), star_dark)
	Scenery.orb(page_starry, 0.16, Vector3(0.25, 0.12, 0.01), Scenery.material(Color("#ffe7a0"), 0.35)).scale = Vector3(1.0, 1.0, 0.1)
	Scenery.orb(page_starry, 0.13, Vector3(0.28, 0.14, 0.03), cream).scale = Vector3(1.0, 1.0, 0.06)
	for dot in [Vector3(0.32, -0.18, 0.02), Vector3(0.06, -0.20, 0.02), Vector3(0.42, -0.04, 0.02)]:
		Scenery.orb(page_starry, 0.025, dot, star).scale = Vector3(1, 1, 0.2)
	page.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var halo_material := Scenery.material(Color(1.0, 0.84, 0.48, 0.16), 0.8)
	halo_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	halo_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	halo = Scenery.orb(self, 0.34, Vector3(0, 1.18, 0.24), halo_material)
	halo.name = "StoryPageHalo"
	halo.scale = Vector3(1.2, 0.8, 1.0)
	halo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	lamp = OmniLight3D.new()
	lamp.name = "StoryLamp"
	lamp.omni_range = 3.0
	lamp.position = Vector3(0, 1.48, 0.12)
	add_child(lamp)
	glow = Scenery.orb(self, 0.07, Vector3(0, 1.44, 0.16), Scenery.material(Color("#ffe39a"), 1.1))
	glow.name = "StoryLampGlow"
	glow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	# Retelling is an ordinary target on the open story page. The two choice
	# cards lose their layer entirely once one is picked, so the other ending
	# can never be accidentally selected later.
	replay_target = ZapTarget.new(Vector3(1.3, 1.15, 0.58))
	replay_target.name = "StoryRetellTarget"
	replay_target.position = Vector3(0, 1.12, 0.20)
	add_child(replay_target)
	replay_target.set_meta("whisk", true)  # 534: a Leafwhisk click retells too.
	replay_target.zapped.connect(_retell)

	var solid := StaticBody3D.new()
	solid.name = "StoryStandBody"
	solid.collision_layer = 1
	solid.collision_mask = 0
	var collider := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(1.9, 1.0, 0.60)
	collider.shape = shape
	collider.position = Vector3(0, 0.50, 0)
	solid.add_child(collider)
	add_child(solid)


func _choose(id: String) -> void:
	if chosen_id != "":
		if id == chosen_id:
			_retell()
		return
	if id != MOSSY and id != STARRY:
		return
	chosen_id = id
	_refresh()
	chosen.emit(id)


func _retell() -> void:
	if chosen_id == "":
		return
	retold.emit(LINES[chosen_id])


func _refresh() -> void:
	var picked := chosen_id != ""
	for id in cards:
		var card := cards[id] as Node3D
		var target := targets[id] as ZapTarget
		card.visible = not picked
		target.collision_layer = 0 if picked else 2
	if is_instance_valid(replay_target):
		replay_target.collision_layer = 2 if picked else 0
	if is_instance_valid(mossy_tableau):
		mossy_tableau.visible = chosen_id == MOSSY
	if is_instance_valid(starry_tableau):
		starry_tableau.visible = chosen_id == STARRY
	if is_instance_valid(page):
		page.visible = picked
	if is_instance_valid(page_frame):
		page_frame.visible = picked
	if is_instance_valid(page_mossy):
		page_mossy.visible = chosen_id == MOSSY
	if is_instance_valid(page_starry):
		page_starry.visible = chosen_id == STARRY
	if is_instance_valid(halo):
		halo.visible = picked
	if is_instance_valid(lamp):
		lamp.light_energy = 1.15 if picked else 0.0
		lamp.light_color = Color("#9ee07d") if chosen_id == MOSSY else Color("#ffe08a")
	if is_instance_valid(glow):
		glow.visible = picked
		(glow.material_override as StandardMaterial3D).albedo_color = Color("#b7ef8b") if chosen_id == MOSSY else Color("#ffe39a")
	if is_instance_valid(header):
		header.visible = not picked
	if is_instance_valid(sign):
		sign.visible = picked
		sign.text = TITLES.get(chosen_id, "")
	if is_instance_valid(mobile):
		mobile.rotation.z = 0.0
	if is_instance_valid(kite):
		kite.position.y = 0.18


## The Grove calls this once per frame. A chosen ending keeps its light, page
## and tableau; only the two moving props stop under reduced motion.
func tick(delta: float, reduced_motion: bool) -> void:
	time += delta
	if chosen_id == "":
		return
	if is_instance_valid(lamp):
		lamp.light_energy = 1.15 + (0.0 if reduced_motion else sin(time * 2.1) * 0.06)
	if reduced_motion:
		return
	if chosen_id == STARRY and is_instance_valid(mobile):
		mobile.rotation.z = sin(time * 0.9) * 0.22
		if is_instance_valid(kite):
			kite.position.y = 0.18 + sin(time * 2.4) * 0.05
	elif chosen_id == MOSSY:
		for i in moth_wings.size():
			moth_wings[i].rotation.z = (0.22 if i == 0 else -0.22) + sin(time * 2.8 + i) * 0.035
