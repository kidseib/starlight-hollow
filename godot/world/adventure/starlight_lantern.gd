class_name StarlightLantern
extends Node3D

## The first-ten-minutes loop: a dark sky lantern is visible from every opening
## spawn. Honey asks for its small wick, the wick waits in the Grove storybook,
## and carrying it back to the lantern in Words lights the sky for good.
##
## Nothing here is a quest panel or a marker. The lantern and its shaft are the
## destination; the storybook's gold curl is the object; Honey carries the ask.

const SKY := Vector3(-38.0, 34.0, -38.0)
## 637: the payoff point and plinth stand on the Words plateau, inside the rim.
## The old point (-38, -38) is outside the Words rim outline (the rim chamfer
## runs along x + z = -66, nearest point 7.50 m from (-38, -38)), and the rim
## wall (piece 241) stopped the child 0.44 m in front of it, while the lantern
## lights at a gap under 5.0 m. The point now sits on the walk from the Words
## arrival toward the lantern, 3.5 m inside the chamfer, so the 2.65 m plinth
## base stays inside the rim. The sky lantern and its pylon stay at SKY, so the
## landmark in the sky does not move.
const DEST := Vector2(-34.0, -27.0)
const OPENING_ZONES := ["meadow", "grove", "words"]

var game: Node
var explorer: Explorer
var progress: AdventureSave
var island: IslandRuntime

var sky: Node3D
var next_wants: Node3D
var body: MeshInstance3D
var cap: MeshInstance3D
var halo: MeshInstance3D
var halo_sprite: Sprite3D
var shaft_sprite: Sprite3D
var payoff_ring: MeshInstance3D
var beam: MeshInstance3D
var upper_beam: MeshInstance3D
var beacon: MeshInstance3D
var light: OmniLight3D
var motes: Node3D

var wick_root: Node3D
var wick_glow: MeshInstance3D
var wick_light: OmniLight3D
var carried_root: Node3D

var plinth: Node3D
var plinth_socket: MeshInstance3D
var plinth_ring: MeshInstance3D
## 660: two crossed upright gold hoops around the plinth heart, the warm accent
## that makes the payoff plinth read as the goal from the walk in. Lit state only
## (drawn at a thousandth of size before lit, like the payoff ring).
var plinth_halo: Array[MeshInstance3D] = []

var lit := false
var carrying := false
var zone := ""
var pulse := 0.0
var spoke_wick_near := false
var spoke_words_near := false
var spoke_no_wick := false
var spoke_grove_arrival := false
var spoke_words_arrival := false
var payoff_started := false
## 637: frames left until the deferred payoff save flush; -1 when none is owed.
var payoff_save_due := -1
var payoff_save_marked_usec := 0

var warm_body: StandardMaterial3D
var dark_body: StandardMaterial3D
var beam_dark: StandardMaterial3D
var beam_warm: StandardMaterial3D
## Both states are built at setup. Allocating a StandardMaterial3D inside
## `_apply_lit()` put a shader compile on the exact lit-payoff frame.
var cap_mat: StandardMaterial3D
var halo_dark_mat: StandardMaterial3D
var halo_lit_mat: StandardMaterial3D
var beacon_dark_mat: StandardMaterial3D
var beacon_lit_mat: StandardMaterial3D
var socket_dark_mat: StandardMaterial3D
var socket_lit_mat: StandardMaterial3D


func setup(host: Node) -> void:
	game = host
	explorer = game.explorer
	progress = game.progress
	zone = game.island.id
	island = game.island
	lit = progress.story.get("star-lantern-lit", false)
	carrying = progress.story.get("star-wick", false) and not lit
	_build_sky()
	# Build the Words plinth now, while the covered first-view warmup can draw
	# it. It stays hidden until the child actually reaches Words, but its mesh
	# and both socket materials must exist before the reveal.
	_build_plinth()
	refresh_island(game.island)


func refresh_island(value: IslandRuntime) -> void:
	if value == null:
		return
	island = value
	zone = island.id
	lit = progress.story.get("star-lantern-lit", false)
	carrying = progress.story.get("star-wick", false) and not lit
	if is_instance_valid(wick_root):
		wick_root.queue_free()
	wick_root = null
	if not is_instance_valid(plinth):
		_build_plinth()
	if is_instance_valid(plinth):
		# The plinth is built once at boot and only shown in Words. The terrain
		# height is the same world function on every island, so the Words reveal
		# uses the same position without rebuilding (or first-drawing) it.
		if is_instance_valid(game.world):
			plinth.global_position = Vector3(DEST.x, game.world.height_at(DEST.x, DEST.y), DEST.y)
		plinth.visible = zone == "words"
	if carrying:
		_build_carried()
	else:
		_free_carried()
	sky.visible = zone in OPENING_ZONES or lit
	if zone == "grove" and not lit and not carrying:
		_build_wick()
	_apply_lit()
	if zone == "grove" and not spoke_grove_arrival and game.entered:
		spoke_grove_arrival = true
		game._queue_or_record(["opening-lantern-grove", "The Grove storybook is just ahead. Its warm pages are keeping something safe."])
	if zone == "words" and not spoke_words_arrival and game.entered:
		spoke_words_arrival = true
		game._queue_or_record(["opening-lantern-words", "The Words glade is full of songs. The dark lantern is waiting past the animals."])


func _build_sky() -> void:
	sky = Node3D.new()
	sky.name = "StarlightLanternSky"
	add_child(sky)
	sky.position = SKY
	# The answer to "what next?" is visible in the same sky as the payoff:
	# two smaller sleeping lanterns are already hanging there, dark until the
	# big one wakes. They are built with the destination, so their first draw
	# belongs to the covered load warmup rather than the payoff frame.
	next_wants = Node3D.new()
	next_wants.name = "NextReturnLanterns"
	# They are sleeping from the first frame, not revealed on the payoff frame.
	# Keeping them visible means their first draw belongs to boot (and the
	# covered warmup), so the hand-off cannot move a compile hitch onto the
	# beat it is meant to explain.
	next_wants.visible = true
	sky.add_child(next_wants)
	var next_hanging := Scenery.material(Color("#5f4a3e"), 0.06)
	var next_ember := Scenery.material(Color("#ffd58b"), 0.55)
	for offset: Vector3 in [Vector3(-23.0, -9.0, 7.0), Vector3(25.0, -6.0, -3.0)]:
		var hanging := Node3D.new()
		hanging.position = offset
		next_wants.add_child(hanging)
		var paper := Scenery.orb(hanging, 1.35, Vector3.ZERO, next_hanging)
		paper.scale = Vector3(1.0, 1.18, 1.0)
		paper.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var ember := Scenery.orb(hanging, 0.34, Vector3.ZERO, next_ember)
		ember.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var rim := Scenery.ring(hanging, 1.58, 0.055, Vector3.ZERO, next_hanging)
		rim.rotation.x = PI * 0.5
		rim.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		# A cap, a hanging thread and four brass ribs give the small lanterns a
		# readable silhouette at seventy metres; without them they read as pale
		# blobs rather than the next things to find.
		Scenery.column(hanging, 0.42, 0.20, Vector3(0, 1.55, 0), next_hanging, 10)
		Scenery.column(hanging, 0.035, 2.6, Vector3(0, 2.95, 0), next_hanging, 4)
		for rib in 4:
			var angle := TAU * float(rib) / 4.0
			Scenery.box(hanging, Vector3(0.045, 2.35, 0.045), Vector3(cos(angle) * 1.36, 0, sin(angle) * 1.36), next_hanging)

	dark_body = Scenery.material(Color("#8a6338"), 0.42)
	warm_body = Scenery.material(Color("#ffd487"), 1.55)
	beam_dark = _beam_surface(0.24)
	beam_warm = _beam_surface(0.60)
	cap_mat = Scenery.material(Color("#9a7449"), 0.10)
	halo_dark_mat = Scenery.material(Color("#ffc36f"), 0.55)
	halo_lit_mat = Scenery.material(Color("#ffe7aa"), 1.8)
	# 346: own solid-glow materials instead of the shared warm Scenery helper, so
	# the column stays amber instead of washing to forward-plus cream.
	beacon_dark_mat = _solid_glow(Color("#e09032"), Color("#ff9a2e"), 0.55, 0.45)
	beacon_lit_mat = _solid_glow(Color("#ffb23e"), Color("#ffb23e"), 1.55, 0.35)
	socket_dark_mat = Scenery.material(Color("#6d5b3e"), 0.05)
	socket_lit_mat = Scenery.material(Color("#ffe9a3"), 2.0)

	var metal := Scenery.material(Color("#57443e"), 0.0)
	var bronze := Scenery.material(Color("#9a7449"), 0.10)

	# The body is a hanging paper lantern, not a new shrine: a dark amber
	# volume with a warm heart, brass ribs and a little cap. Its scale is set by
	# the silhouette at 70 m, where it is a readable dark bead with a gold rim.
	body = Scenery.orb(sky, 4.40, Vector3.ZERO, dark_body)
	body.scale = Vector3(1.0, 1.35, 1.0)
	cap = Scenery.column(sky, 2.00, 0.66, Vector3(0, 6.20, 0), bronze, 14)
	Scenery.column(sky, 0.12, 1.40, Vector3(0, 7.05, 0), metal, 6)
	# Brass ribs sit just outside the paper volume, or the lantern reads as a
	# plain orange egg at seventy metres. The open cage is the landmark's face.
	for i in 8:
		var angle := TAU * float(i) / 8.0
		Scenery.box(sky, Vector3(0.18, 11.60, 0.18), Vector3(cos(angle) * 4.78, 0, sin(angle) * 4.78), bronze)
	Scenery.ring(sky, 4.88, 0.18, Vector3(0, 5.88, 0), bronze)
	Scenery.ring(sky, 4.88, 0.18, Vector3(0, -5.88, 0), bronze)
	Scenery.ring(sky, 0.66, 0.10, Vector3(0, 6.68, 0), metal)
	# A dim ember in the heart is visible from the first spawn without reading
	# as a finished light. It is the "waiting" signal, not a quest marker.
	var ember := Scenery.orb(sky, 1.45, Vector3.ZERO, Scenery.material(Color("#ffc36f"), 1.15))
	ember.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	halo = Scenery.ring(sky, 6.20, 0.20, Vector3.ZERO, Scenery.material(Color("#ffc36f"), 0.85))
	halo.rotation.x = PI * 0.5
	halo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var halo_cross := Scenery.ring(sky, 6.20, 0.20, Vector3.ZERO, Scenery.material(Color("#ffc36f"), 0.85))
	halo_cross.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# A soft billboard glow and shaft carry the destination across the meadow
	# on mornings when the fog mutes the 3D cage. They are the lantern's light,
	# not a UI marker; both fade with the lit state.
	halo_sprite = Sprite3D.new()
	halo_sprite.texture = _glow_texture(true)
	halo_sprite.pixel_size = 0.15
	halo_sprite.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	halo_sprite.shaded = false
	halo_sprite.modulate = Color(1.0, 0.86, 0.62, 0.48)
	sky.add_child(halo_sprite)
	shaft_sprite = Sprite3D.new()
	shaft_sprite.texture = _glow_texture(false)
	shaft_sprite.pixel_size = 0.19
	shaft_sprite.position = Vector3(0, 19.0, 0)
	shaft_sprite.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	shaft_sprite.shaded = false
	shaft_sprite.modulate = Color(1.0, 0.84, 0.58, 0.38)
	sky.add_child(shaft_sprite)
	Scenery.ring(sky, 0.66, 0.10, Vector3(0, 4.35, 0), metal)

	# A thread to the sky makes the lantern feel hung rather than pasted on the
	# horizon. It is thin on purpose; at 70 m it is one quiet vertical.
	Scenery.column(sky, 0.045, 9.0, Vector3(0, 10.0, 0), metal, 5)

	# 346: the old 42 m pale cone stretched from the ground through the sky lantern
	# and read as a washed-out wedge with no top or base. In its place: a solid
	# amber pylon with a stepped stone pedestal, a glowing gold base collar, a
	# faceted shaft with bronze bands and ribs, a flared capital, a glowing head
	# orb and a dark roof cap and finial. World y = sky local y + 34: the pedestal
	# meets the Words plinth (world y ~0.75) and reaches world y 0 at its foot so
	# it also stands on the meadow horizon; the head top is world y 15.4, inside
	# the top of the 170-04 frame. Static parts are one batched container; only
	# the shaft keeps a swap material for the lit state.
	var pylon := Node3D.new()
	pylon.name = "LanternColumn346"
	sky.add_child(pylon)
	var pylon_stone := _solid_glow(Color("#8d806e"), Color("#6f5a44"), 0.10, 0.85)
	var pylon_bronze := _solid_glow(Color("#6b4526"), Color("#3e2413"), 0.05, 0.55)
	var pylon_gold := _solid_glow(Color("#ffc24d"), Color("#ffaa2e"), 1.35, 0.35)
	# world y 0.0..1.10 foot drum, 0.90..1.45 step, 1.45..4.30 stone pedestal.
	var foot := Scenery.column(pylon, 2.05, 1.10, Vector3(0, -33.45, 0), pylon_stone, 16)
	foot.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var step := Scenery.column(pylon, 1.72, 0.55, Vector3(0, -32.83, 0), pylon_bronze, 16)
	step.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var base_shaft := Scenery.column(pylon, 1.30, 2.85, Vector3(0, -31.08, 0), pylon_stone, 14)
	base_shaft.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Bright gold base collar, world y 4.30..5.15: the clear base band above ridge.
	var base_glow := Scenery.column(pylon, 1.62, 0.85, Vector3(0, -29.28, 0), pylon_gold, 18)
	base_glow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var base_ring := Scenery.column(pylon, 1.60, 0.18, Vector3(0, -28.76, 0), pylon_bronze, 18)
	base_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# The glowing shaft, world y 5.33..11.28, tapering slightly upward.
	var cone := CylinderMesh.new()
	cone.top_radius = 1.15
	cone.bottom_radius = 1.38
	cone.height = 5.95
	cone.radial_segments = 20
	beacon = Scenery.place(sky, cone, Vector3(0, -25.70, 0), beacon_dark_mat)
	beacon.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for band_y in [-27.40, -25.65, -23.80]:
		var band := Scenery.column(pylon, 1.44, 0.16, Vector3(0, band_y, 0), pylon_bronze, 20)
		band.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for i in 4:
		var angle := TAU * float(i) / 4.0 + PI * 0.25
		var rib := Scenery.box(pylon, Vector3(0.20, 5.95, 0.20),
			Vector3(cos(angle) * 1.48, -25.70, sin(angle) * 1.48), pylon_bronze)
		rib.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Capital and gold flare, world y 11.27..12.16, then the head orb, roof cap
	# and finial to world y 15.4: a readable top with sky above it.
	var capital_mesh := CylinderMesh.new()
	capital_mesh.top_radius = 1.72
	capital_mesh.bottom_radius = 1.38
	capital_mesh.height = 0.68
	capital_mesh.radial_segments = 20
	var capital := Scenery.place(pylon, capital_mesh, Vector3(0, -22.39, 0), pylon_bronze)
	capital.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var flare := Scenery.column(pylon, 1.86, 0.24, Vector3(0, -21.96, 0), pylon_gold, 20)
	flare.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var head_collar := Scenery.column(pylon, 1.25, 0.35, Vector3(0, -21.72, 0), pylon_bronze, 16)
	head_collar.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var head := Scenery.orb(pylon, 1.28, Vector3(0, -21.10, 0), pylon_gold)
	head.scale = Vector3(1.0, 1.08, 1.0)
	head.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var roof_mesh := CylinderMesh.new()
	roof_mesh.top_radius = 0.14
	roof_mesh.bottom_radius = 1.28
	roof_mesh.height = 0.58
	roof_mesh.radial_segments = 16
	var roof := Scenery.place(pylon, roof_mesh, Vector3(0, -19.44, 0), pylon_bronze)
	roof.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var finial := Scenery.column(pylon, 0.10, 0.75, Vector3(0, -18.95, 0), pylon_bronze, 8)
	finial.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var finial_tip := Scenery.orb(pylon, 0.20, Vector3(0, -18.50, 0), pylon_gold)
	finial_tip.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	StaticGeometryBatch.merge_group(pylon)
	# Translucent link only from pylon top (world 15.3) to the hanging body
	# (world 28): the sitting column itself is solid, not a full-height cone.
	beam = Scenery.column(sky, 0.80, 12.55, Vector3(0, -12.45, 0), beam_dark, 16)
	beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# The upper shaft is the silhouette a child can find through the arch and
	# across the meadow. It is the lantern's own spill, not a waypoint arrow.
	upper_beam = Scenery.column(sky, 1.10, 15.0, Vector3(0, 11.0, 0), beam_dark, 18)
	upper_beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	light = OmniLight3D.new()
	light.position = Vector3.ZERO
	light.omni_range = 15.0
	light.light_color = Color("#ffd08a")
	light.light_energy = 0.18
	light.shadow_enabled = false
	sky.add_child(light)

	motes = Node3D.new()
	motes.visible = lit
	sky.add_child(motes)
	for i in 7:
		var angle := TAU * float(i) / 7.0
		var mote := Scenery.orb(motes, 0.10 + float(i % 2) * 0.05, Vector3(cos(angle) * 3.2, sin(angle * 2.0) * 1.4, sin(angle) * 3.2), Scenery.material(Color("#ffe7aa"), 1.5))
		mote.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# The payoff ring is built now and drawn in the covered lit warmup. Making
	# its mesh and material on the lit frame moved a first-use compile onto the
	# exact beat the hand-off has to measure.
	payoff_ring = Scenery.ring(sky, 0.4, 0.08, Vector3(0, -2.4, 0), Scenery.material(Color("#ffe9a3"), 1.8))
	# A GeometryInstance3D with transparency < 1 draws in the transparent pass,
	# which is its own pipeline. The ring is built in that state so the covered
	# warmup compiles the pass the reveal actually uses, instead of compiling the
	# opaque one and paying for the second at the payoff.
	# 637: drawn at a thousandth of its size from boot (same trick as the sleeper
	# halo), so its mesh and transparent-pass pipeline compile behind the load
	# warmup and the payoff frame only scales it up.
	payoff_ring.transparency = 0.0
	payoff_ring.scale = Vector3(0.001, 0.001, 0.001)
	payoff_ring.visible = true
	payoff_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _glow_texture(radial: bool) -> GradientTexture2D:
	var gradient := Gradient.new()
	if radial:
		gradient.set_color(0, Color(1.0, 0.86, 0.55, 0.72))
		gradient.set_color(1, Color(1.0, 0.72, 0.34, 0.0))
	else:
		gradient.set_color(0, Color(1.0, 0.84, 0.52, 0.0))
		gradient.set_color(1, Color(1.0, 0.84, 0.52, 0.28))
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.width = 96 if radial else 24
	texture.height = 96 if radial else 320
	texture.fill = GradientTexture2D.FILL_RADIAL if radial else GradientTexture2D.FILL_LINEAR
	texture.fill_from = Vector2(0.5, 0.5) if radial else Vector2(0.5, 0.0)
	texture.fill_to = Vector2(1.0, 0.5) if radial else Vector2(0.5, 1.0)
	return texture


func _beam_surface(alpha: float) -> StandardMaterial3D:
	var surface := Scenery.material(Color(1.0, 0.80, 0.46, alpha), 0.55)
	surface.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	surface.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	surface.cull_mode = BaseMaterial3D.CULL_DISABLED
	return surface


## 346: an opaque lit material with its own body colour and glow, used by the
## lantern pylon so it keeps its amber read on both render backends.
func _solid_glow(albedo: Color, glow: Color, energy: float, roughness: float) -> StandardMaterial3D:
	var surface := StandardMaterial3D.new()
	surface.albedo_color = albedo
	surface.roughness = roughness
	surface.metallic = 0.0
	surface.emission_enabled = true
	surface.emission = glow
	surface.emission_energy_multiplier = energy
	return surface


func _build_wick() -> void:
	if not is_instance_valid(island) or not is_instance_valid(island.landmark):
		return
	wick_root = Node3D.new()
	wick_root.name = "StarlightWick"
	add_child(wick_root)
	wick_root.global_position = island.landmark.to_global(Vector3(0, 2.45, 1.75))
	var gold := Scenery.material(Color("#ffe08a"), 2.0)
	var pale := Scenery.material(Color("#fff3c7"), 1.0)

	# A small curled wick, close enough to the storybook's open pages to read as
	# something the book is guarding. The curl is the object Honey means.
	wick_glow = Scenery.orb(wick_root, 0.26, Vector3.ZERO, gold)
	wick_glow.scale = Vector3(0.82, 1.35, 0.82)
	wick_glow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var curl := Scenery.ring(wick_root, 0.34, 0.055, Vector3(0, 0.02, 0), pale)
	curl.rotation.x = PI * 0.5
	curl.rotation.z = 0.35
	curl.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	Scenery.orb(wick_root, 0.09, Vector3(0.18, 0.38, 0), pale)
	wick_light = OmniLight3D.new()
	wick_light.light_color = Color("#ffd58b")
	wick_light.light_energy = 0.55
	wick_light.omni_range = 4.0
	wick_light.shadow_enabled = false
	wick_root.add_child(wick_light)


func _build_plinth() -> void:
	if not is_instance_valid(island) or is_instance_valid(plinth):
		return
	var y := island._ground_at(DEST.x, DEST.y)
	if is_instance_valid(game.world):
		y = game.world.height_at(DEST.x, DEST.y)
	plinth = Node3D.new()
	plinth.name = "StarlightLanternPlinth"
	add_child(plinth)
	plinth.global_position = Vector3(DEST.x, y, DEST.y)
	var stone := Scenery.material(Color("#8d806e"), 0.0)
	var bronze := Scenery.material(Color("#9a7449"), 0.10)
	# 660: the lit ring is solid amber-gold (the pylon's own gold family), not the
	# old thin cream emission, so it reads as gold in the dusk light.
	var gold := _solid_glow(Color("#ffc24d"), Color("#ff9a2e"), 1.15, 0.35)
	Scenery.column(plinth, 2.65, 0.20, Vector3(0, 0.10, 0), stone, 20)
	Scenery.ring(plinth, 2.05, 0.075, Vector3(0, 0.23, 0), bronze)
	Scenery.column(plinth, 0.62, 0.34, Vector3(0, 0.35, 0), stone, 12)
	plinth_socket = Scenery.orb(plinth, 0.34, Vector3(0, 0.60, 0), gold)
	plinth_socket.scale = Vector3(1.0, 0.55, 1.0)
	plinth_socket.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# 660: the ring is wider (2.3 m across) and thicker (10 cm) than the 1.56 m /
	# 3.5 cm line it replaces, and two crossed upright gold hoops stand around the
	# heart like the sky lantern's own halo. Drawn at a thousandth of its size from
	# the Words arrival so the mesh and pass are warm before the payoff frame.
	plinth_ring = Scenery.ring(plinth, 1.15, 0.10, Vector3(0, 0.64, 0), gold)
	plinth_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	plinth_halo.clear()
	var hoop_a := Scenery.ring(plinth, 0.90, 0.09, Vector3(0, 1.05, 0), gold)
	hoop_a.rotation.x = PI * 0.5
	plinth_halo.append(hoop_a)
	# 666: 0.905 instead of 0.90 so the two crossed hoops do not share one cached
	# TorusMesh (the flicker guard flags two same-mesh instances at one origin when
	# the unlit 0.001 warm scale makes their basis columns read 0.0014 apart).
	# Same crossed-hoop look, 5 mm wider; the lit/unlit behaviour is unchanged.
	var hoop_b := Scenery.ring(plinth, 0.905, 0.09, Vector3(0, 1.05, 0), gold)
	hoop_b.rotation.z = PI * 0.5
	plinth_halo.append(hoop_b)
	for hoop in plinth_halo:
		hoop.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		hoop.scale = Vector3(0.001, 0.001, 0.001)
	for i in 6:
		var angle := TAU * float(i) / 6.0
		Scenery.column(plinth, 0.06, 0.55, Vector3(cos(angle) * 1.70, 0.38, sin(angle) * 1.70), bronze, 6)


func _apply_lit() -> void:
	if not is_instance_valid(sky):
		return
	body.material_override = warm_body if lit else dark_body
	cap.material_override = cap_mat
	if is_instance_valid(halo):
		halo.material_override = halo_lit_mat if lit else halo_dark_mat
	if is_instance_valid(beacon):
		beacon.material_override = beacon_lit_mat if lit else beacon_dark_mat
	if is_instance_valid(halo_sprite):
		halo_sprite.modulate = Color(1.0, 0.92, 0.72, 0.86) if lit else Color(1.0, 0.86, 0.62, 0.48)
	if is_instance_valid(shaft_sprite):
		shaft_sprite.modulate = Color(1.0, 0.90, 0.68, 0.72) if lit else Color(1.0, 0.84, 0.58, 0.38)
	beam.material_override = beam_warm if lit else beam_dark
	upper_beam.material_override = beam_warm if lit else beam_dark
	light.light_energy = 2.4 if lit else 0.18
	motes.visible = lit
	if is_instance_valid(plinth_socket):
		plinth_socket.material_override = socket_lit_mat if lit else socket_dark_mat
	if is_instance_valid(plinth_ring):
		plinth_ring.visible = lit
	for hoop in plinth_halo:
		if is_instance_valid(hoop):
			hoop.scale = Vector3.ONE if lit else Vector3(0.001, 0.001, 0.001)



## 637: first-draw the lit payoff view in Words while the travel veil is still up.
## The payoff frame used to draw the lit lantern, its pylon batches and the two
## next-want lanterns for the first time (22 new materials, 51 new meshes,
## 26.7 ms on a quiet host): the child never faces the sky in Words before the
## reveal turn. One covered SubViewport render from the payoff spot, with the lit
## look applied for that frame only, moves that work behind the veil.
func warm_payoff_view() -> void:
	if lit or not is_inside_tree() or not is_instance_valid(island):
		return
	if DisplayServer.get_name() == "headless":
		return
	if OS.get_environment("STARLIGHT_QA_NO_SKY_WARM") == "1":
		print("SKY_WARM skipped")
		return
	var started := Time.get_ticks_msec()
	var view := SubViewport.new()
	view.name = "PayoffSkyWarm"
	view.size = Vector2i(320, 180)
	view.own_world_3d = false
	view.world_3d = get_world_3d()
	view.render_target_clear_mode = SubViewport.CLEAR_MODE_ALWAYS
	var camera := Camera3D.new()
	camera.fov = 70.0
	camera.near = 0.05
	camera.far = 400.0
	view.add_child(camera)
	add_child(view)
	camera.current = true
	var eye_x := DEST.x - 0.1
	var eye_z := DEST.y + 1.6
	var eye_y := island._ground_at(eye_x, eye_z) + 1.45
	if is_instance_valid(game.world):
		eye_y = game.world.height_at(eye_x, eye_z) + 1.45
	camera.global_position = Vector3(eye_x, eye_y, eye_z)
	camera.look_at(SKY, Vector3.UP)
	# The lit look for this one covered frame only; restored below. The carried
	# wick is not freed here (`_apply_lit` no longer frees it).
	var was_lit := lit
	lit = true
	_apply_lit()
	var ring := payoff_ring
	if is_instance_valid(ring):
		ring.visible = true
		ring.scale = Vector3.ONE
	view.render_target_update_mode = SubViewport.UPDATE_ONCE
	await RenderingServer.frame_post_draw
	view.render_target_update_mode = SubViewport.UPDATE_DISABLED
	lit = was_lit
	_apply_lit()
	if is_instance_valid(ring):
		ring.scale = Vector3(0.001, 0.001, 0.001)
	print("SKY_WARM ms=%d" % (Time.get_ticks_msec() - started))
	view.queue_free()


## Builds the awake halo and its spill for a sleeping lantern ahead of time, kept
## dark. The awakening frame then only reveals what boot already compiled: a new
## ring material and a fresh light on the payoff frame cost one 24 ms frame, and
## that frame belongs to the child's moment, not to a shader compile.
func prepare_next_want(index: int) -> void:
	if not is_instance_valid(next_wants):
		return
	var hanging := next_wants.get_child(index) as Node3D
	if hanging == null or hanging.has_meta("awake") or hanging.has_meta("awn_halo"):
		return
	var halo := Scenery.ring(hanging, 1.62, 0.11, Vector3.ZERO, Scenery.material(Color("#ffe7aa"), 2.2))
	halo.rotation.x = PI * 0.5
	halo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Visible at a thousandth of its size keeps the draw and its pipeline warm in
	# the veil; hiding it entirely would leave the first real draw for the payoff.
	halo.scale = Vector3(0.001, 0.001, 0.001)
	var spill := OmniLight3D.new()
	spill.light_color = Color("#ffdf9d")
	spill.light_energy = 0.0
	spill.omni_range = 9.0
	spill.shadow_enabled = false
	hanging.add_child(spill)
	hanging.set_meta("awn_halo", halo)
	hanging.set_meta("awn_spill", spill)


## Wakes one of the sleeping return lanterns. `with_light` adds the warm spill a
## payoff has; a reload calls it false so a returning child sees the same awake
## lantern without a second celebration.
func light_next_want(index: int, with_light := true) -> bool:
	if not is_instance_valid(next_wants):
		return false
	var hanging := next_wants.get_child(index) as Node3D
	if hanging == null or hanging.has_meta("awake"):
		return false
	hanging.set_meta("awake", true)
	for child: Node in hanging.get_children():
		var mesh := child as MeshInstance3D
		# Paper and ember only: the ribs, cap, thread and ring keep the bronze
		# silhouette that reads at seventy metres.
		if mesh == null or mesh.material_override == null or not (mesh.mesh is SphereMesh):
			continue
		var warm := mesh.material_override.duplicate() as StandardMaterial3D
		if warm == null:
			continue
		warm.albedo_color = Color("#ffe0a3")
		warm.emission_enabled = true
		warm.emission = Color("#ffdf9d")
		warm.emission_energy_multiplier = 2.4
		mesh.material_override = warm
	if with_light:
		# At ninety metres a recoloured paper ball still reads as "pale lantern".
		# An awake sleeper gets a halo the same size as the big lantern's, so the
		# child can see from the Meadow that their zap changed the sky. If boot
		# prepared it, reveal the compiled one; otherwise build it here.
		var halo: MeshInstance3D = hanging.get_meta("awn_halo", null) as MeshInstance3D
		var spill: OmniLight3D = hanging.get_meta("awn_spill", null) as OmniLight3D
		if halo == null:
			halo = Scenery.ring(hanging, 1.62, 0.11, Vector3.ZERO, Scenery.material(Color("#ffe7aa"), 2.2))
			halo.rotation.x = PI * 0.5
			halo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if spill == null:
			spill = OmniLight3D.new()
			spill.light_color = Color("#ffdf9d")
			spill.omni_range = 9.0
			spill.shadow_enabled = false
			hanging.add_child(spill)
		halo.scale = Vector3.ONE
		spill.light_energy = 2.2
	return true


func next_want_points() -> Array[Vector3]:
	var points: Array[Vector3] = []
	if not is_instance_valid(next_wants):
		return points
	for child: Node in next_wants.get_children():
		if child is Node3D:
			points.append((child as Node3D).global_position)
	return points


func _process(delta: float) -> void:
	if not is_instance_valid(sky):
		return
	# 637: flush the payoff checkpoint two frames after the reward frame, so the
	# save write (2.2-2.5 ms) is not on the frame the light lands. The story flag
	# is already in memory; a quit before the flush writes it in _exit_tree.
	if payoff_save_due >= 0:
		payoff_save_due -= 1
		if payoff_save_due <= 0:
			payoff_save_due = -1
			var flush_started := Time.get_ticks_usec()
			progress.write()
			var flush_ms := float(Time.get_ticks_usec() - flush_started) / 1000.0
			print("PAYOFF_SAVE after_payoff_ms=%.1f write_ms=%.2f" % [float(flush_started - payoff_save_marked_usec) / 1000.0, flush_ms])
	pulse += delta
	# The waiting lantern breathes a little. This is the only motion the child
	# needs to read "waiting" instead of "scenery"; it stops when the lantern is
	# lit and stays still for reduced motion.
	if lit:
		beam.scale.x = 0.84
		beam.scale.z = 0.84
		upper_beam.scale.x = 0.84
		upper_beam.scale.z = 0.84
	else:
		var breath := 1.0 + sin(pulse * 1.35) * 0.035
		body.scale = Vector3(1.0, 1.35 * breath, 1.0)
		beam.scale.x = breath
		beam.scale.z = breath
		upper_beam.scale.x = breath
		upper_beam.scale.z = breath
	if is_instance_valid(wick_root) and not lit:
		wick_root.rotation.y += delta * 0.65
		wick_glow.scale = Vector3(0.82, 1.35 + sin(pulse * 2.6) * 0.08, 0.82)
	if carrying and is_instance_valid(explorer):
		if not is_instance_valid(carried_root):
			_build_carried()
		if is_instance_valid(carried_root):
			# Explorer is first-person: a wick above the feet is above the camera.
			# Hold it just in front of the eye, low enough not to cover the path.
			var camera := explorer.camera
			var forward := -camera.global_transform.basis.z
			carried_root.global_position = camera.global_position + forward * 1.55 - camera.global_transform.basis.y * 0.40 + camera.global_transform.basis.x * 0.16
			carried_root.rotation.y += delta * 1.3
	_check_route()


func _check_route() -> void:
	if not is_instance_valid(explorer) or not explorer.active:
		return
	if zone == "grove" and is_instance_valid(wick_root) and not lit:
		var near := Vector2(explorer.global_position.x - wick_root.global_position.x, explorer.global_position.z - wick_root.global_position.z).length()
		if near < 9.0 and not spoke_wick_near:
			spoke_wick_near = true
			game._queue_or_record(["opening-lantern-wick-near", "The storybook is keeping something warm. Look for the little gold curl."])
		if near < 2.65:
			_collect_wick()
		return
	if zone != "words" or lit:
		return
	var gap := Vector2(explorer.global_position.x - DEST.x, explorer.global_position.z - DEST.y).length()
	if gap > 17.0:
		return
	if carrying and not spoke_words_near:
		spoke_words_near = true
		game._queue_or_record(["opening-lantern-near", "There it is, under the dark lantern. Carry the star wick to its heart."])
	elif not carrying and not spoke_no_wick:
		spoke_no_wick = true
		game._queue_or_record(["opening-lantern-dark", "The lantern is still dark. Its wick is hiding in the Grove storybook."])
	if carrying and gap < 5.0 and not payoff_started:
		payoff_started = true
		_light_lantern()


func _collect_wick() -> void:
	if lit or carrying:
		return
	carrying = true
	progress.story["star-wick"] = true
	progress.write()
	_build_carried()
	if is_instance_valid(wick_root):
		wick_root.queue_free()
	wick_root = null
	game._queue_or_record(["opening-lantern-wick-take", "The star wick! It was hiding in the storybook's warm pages. The sky lantern needs it."])
	if is_instance_valid(game.sound):
		game.sound.effect("coin")
	if is_instance_valid(island) and is_instance_valid(island.honey):
		island.honey.cheer(1.0)


func _build_carried() -> void:
	if is_instance_valid(carried_root) or not is_instance_valid(explorer):
		return
	carried_root = Node3D.new()
	carried_root.name = "CarriedStarlightWick"
	add_child(carried_root)
	var gold := Scenery.material(Color("#e39a2d"), 0.35)
	var orb := Scenery.orb(carried_root, 0.09, Vector3.ZERO, gold)
	orb.scale = Vector3(0.85, 1.35, 0.85)
	orb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var curl := Scenery.ring(carried_root, 0.13, 0.024, Vector3(0, 0.01, 0), Scenery.material(Color("#ffe6a0"), 0.5))
	curl.rotation.x = PI * 0.5
	curl.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var light := OmniLight3D.new()
	light.light_color = Color("#ffd58b")
	light.light_energy = 0.35
	light.omni_range = 2.4
	light.shadow_enabled = false
	carried_root.add_child(light)


func _free_carried() -> void:
	if is_instance_valid(carried_root):
		carried_root.queue_free()
	carried_root = null


func _light_lantern() -> void:
	if lit:
		return
	# One honest cost line for the payoff frame. The 11.22 probe could only see
	# that the frame was long; this names the step, so the next fix is measured
	# instead of argued.
	var perf := Time.get_ticks_usec()
	lit = true
	carrying = false
	_free_carried()
	progress.story["star-lantern-lit"] = true
	# 637: mark the save dirty here and flush on a later frame (see _process).
	payoff_save_marked_usec = Time.get_ticks_usec()
	payoff_save_due = 2
	var perf_write := Time.get_ticks_usec()
	_apply_lit()
	var perf_lit := Time.get_ticks_usec()
	if is_instance_valid(plinth):
		game._celebrate(plinth, false)
	var perf_celebrate := Time.get_ticks_usec()
	var perf_restore := perf_celebrate
	if is_instance_valid(game.sound):
		game.sound.effect("restore")
		perf_restore = Time.get_ticks_usec()
		game.sound.set_zone("wishing-lights")
	var perf_effect := Time.get_ticks_usec()
	if is_instance_valid(island) and is_instance_valid(island.honey):
		island.honey.cheer(2.8)
	var perf_audio := Time.get_ticks_usec()
	# The beam and the little orbit stay: a permanent, visible change in the
	# Words skyline. The next want arrives behind the payoff line, queued so the
	# child hears the chapter close before the next chapter opens.
	# 637: split the `line` stretch so its cost is named instead of guessed:
	# the two _record calls, the hand-off, the parse and the park print.
	var perf_record_start := Time.get_ticks_usec()
	# 647: the payoff line takes the channel at the wick's landing instead of
	# parking behind Honey's near line, so the next-want line queued behind it
	# lands inside the five-second hand-off.
	game._cut_line_for(["opening-lantern-lit", "The Starlight Lantern is awake! Its light can reach all the way home."])
	var perf_record_one := Time.get_ticks_usec()
	game._record(SpeechPolicy.waiting(["opening-lantern-next", "I wonder who lit the other return lanterns. Let's go find them."]))
	var perf_record_two := Time.get_ticks_usec()
	game._protect_handoff(12.0)
	var perf_line := Time.get_ticks_usec()
	var perf_parse_ms := float(game.get("last_record_parse_ms")) if game.get("last_record_parse_ms") != null else -1.0
	var perf_park_total_ms := float(game.get("last_park_total_ms")) if game.get("last_park_total_ms") != null else -1.0
	# Honey does not only say the next want; she turns toward the way out and
	# flies there. The two sleeping lanterns remain the visible horizon want.
	if zone == "words":
		var way_out: Vector3 = game._guide_to_arch("meadow")
		if way_out.distance_to(explorer.global_position) > 0.5:
			game.navigation = way_out
			game.guide_time = 12.0
	var perf_guide := Time.get_ticks_usec()
	print("PAYOFF_COST write=%.2f lit=%.2f audio=%.2f line=%.2f guide=%.2f ms" % [
		(perf_write - perf) / 1000.0, (perf_lit - perf_write) / 1000.0,
		(perf_audio - perf_lit) / 1000.0, (perf_line - perf_audio) / 1000.0,
		(perf_guide - perf_line) / 1000.0])
	var ring := payoff_ring
	if not is_instance_valid(ring):
		ring = Scenery.ring(sky, 0.4, 0.08, Vector3(0, -2.4, 0), Scenery.material(Color("#ffe9a3"), 1.8))
		ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ring.visible = true
	ring.scale = Vector3.ONE
	ring.transparency = 0.0
	var tween := create_tween()
	tween.tween_property(ring, "scale", Vector3.ONE * 9.0, 1.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(ring, "transparency", 1.0, 1.4)
	tween.tween_callback(func() -> void:
		if is_instance_valid(ring):
			ring.queue_free()
	)
	var perf_done := Time.get_ticks_usec()
	# 637: park_print is not reported: the park print runs deferred, so its cost
	# belongs to a later idle and is not measured on the payoff frame.
	print("PERF payoff total=%.1f write=%.1f lit=%.1f audio=%.1f line=%.1f guide=%.1f ring=%.1f rec1=%.2f rec2=%.2f handoff=%.2f parse=%.2f park_total=%.2f celebrate=%.2f effect=%.2f set_zone=%.2f cheer=%.2f" % [
		float(perf_done - perf) / 1000.0, float(perf_write - perf) / 1000.0, float(perf_lit - perf_write) / 1000.0,
		float(perf_audio - perf_lit) / 1000.0, float(perf_line - perf_audio) / 1000.0,
		float(perf_guide - perf_line) / 1000.0, float(perf_done - perf_guide) / 1000.0,
		float(perf_record_one - perf_record_start) / 1000.0, float(perf_record_two - perf_record_one) / 1000.0,
		float(perf_line - perf_record_two) / 1000.0, perf_parse_ms, perf_park_total_ms,
		float(perf_celebrate - perf_lit) / 1000.0, float(perf_restore - perf_celebrate) / 1000.0,
		float(perf_effect - perf_restore) / 1000.0, float(perf_audio - perf_effect) / 1000.0,
	])


## 637: a quit (or tree exit) before the deferred flush still keeps the lantern.
func _exit_tree() -> void:
	if payoff_save_due >= 0 and is_instance_valid(progress):
		payoff_save_due = -1
		progress.write()


func destination_world_position() -> Vector3:
	return SKY


func destination_ground() -> Vector3:
	return Vector3(DEST.x, island._ground_at(DEST.x, DEST.y) if is_instance_valid(island) else 0.0, DEST.y)
