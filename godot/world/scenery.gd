class_name Scenery
extends RefCounted


## 266: a measurement switch, off in play. The bisect showed the reveal frame's
## cost is not per object and not owned by any group; it is about 25 ms for every
## group that is hidden, whatever its size, which is the shape of "a few
## material keys first used on this frame". This makes two props with the same
## colour and glow share one material, so a run with it on says whether the cost
## follows the count of distinct materials. It changes the look only where two
## props already had identical colour and glow, and it is never on in play: some
## code mutates a material it gets back, and the sharing would leak that change.
static var _material_cache := {}


static func material(color: Color, glow: float = 0.0) -> StandardMaterial3D:
	if OS.get_environment("STARLIGHT_QA_SHARE_MATERIALS") == "1":
		var key := "%s|%.3f" % [color.to_html(true), glow]
		if _material_cache.has(key):
			return _material_cache[key]
		var made := _material_make(color, glow)
		_material_cache[key] = made
		return made
	return _material_make(color, glow)


static func _material_make(color: Color, glow: float = 0.0) -> StandardMaterial3D:
	var result := StandardMaterial3D.new()
	result.set_meta("scenery_plain", true)
	result.albedo_color = color
	result.roughness = 0.90
	result.metallic = 0.0
	result.metallic_specular = 0.06
	result.rim_enabled = true
	result.rim = 0.10
	result.rim_tint = 0.40
	if glow > 0:
		result.emission_enabled = true
		# 304: on the new backend a warm glow read yellow-green where the shipped
		# backend has it cream, so the emission there leans cream and sits a touch
		# lower. On the shipped backend this branch does nothing at all.
		if RenderStyle.is_forward_plus() and color.r >= color.b:
			result.emission = color.lerp(RenderStyle.FP_LAMP_CREAM, RenderStyle.FP_LAMP_CREAM_MIX)
			result.emission_energy_multiplier = glow * RenderStyle.FP_LAMP_ENERGY
		else:
			result.emission = color
			result.emission_energy_multiplier = glow
	return result


## Primitives are shared by parameter, not minted per prop. The 11.23 inventory
## found 1,722 mesh instances owning 1,589 separate mesh resources (530 spheres,
## 285 cylinders, 167 boxes) — every one a vertex/index upload on its first draw.
## Nothing in the project mutates a primitive's parameters after creation, so the
## look is unchanged; only the resource count is.
static var _primitive_cache := {}


static func _primitive(key: String, build: Callable) -> Mesh:
	if not _primitive_cache.has(key):
		_primitive_cache[key] = build.call()
	return _primitive_cache[key]


static func place(parent: Node3D, mesh: Mesh, at: Vector3, surface: Material) -> MeshInstance3D:
	var item := MeshInstance3D.new()
	item.mesh = mesh
	item.material_override = surface
	parent.add_child(item)
	item.position = at
	return item


static func box(parent: Node3D, size: Vector3, at: Vector3, surface: Material) -> MeshInstance3D:
	var mesh := _primitive("box:%.3f,%.3f,%.3f" % [size.x, size.y, size.z], func() -> Mesh:
		var built := BoxMesh.new()
		built.size = size
		return built) as BoxMesh
	return place(parent, mesh, at, surface)


## The nature rock glbs are authored about 5 mm across (Rock_1 measures
## 0.0049 x 0.0047 x 0.0088 m), so every MultiMesh built from them at a scale of
## 0.5 drew a 2.6 mm pebble that no camera could see. That is why the pond rim
## stones and the falls foot row never appeared. Return the mesh scaled to a real
## size once, here, so every caller draws a rock.
static func rock_mesh(path: String, target := 0.55) -> Mesh:
	var packed := load(path) as PackedScene
	if packed == null:
		return null
	var probe := packed.instantiate()
	var base: Mesh = null
	for node in probe.find_children("*", "MeshInstance3D", true, false):
		var mesh_node := node as MeshInstance3D
		if mesh_node.mesh != null:
			base = mesh_node.mesh
			break
	probe.free()
	if base == null:
		return null
	var box := base.get_aabb().size
	var longest := maxf(box.x, maxf(box.y, box.z))
	if longest <= 0.001:
		return base
	var factor := target / longest
	var out := ArrayMesh.new()
	for surface in base.get_surface_count():
		var arrays := base.surface_get_arrays(surface)
		var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		for i in verts.size():
			verts[i] = verts[i] * factor
		arrays[Mesh.ARRAY_VERTEX] = verts
		out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return out


static func orb(parent: Node3D, radius: float, at: Vector3, surface: Material) -> MeshInstance3D:
	var mesh := _primitive("orb:%.3f" % radius, func() -> Mesh:
		var built := SphereMesh.new()
		built.radius = radius
		built.height = radius * 2.0
		built.radial_segments = 16
		built.rings = 8
		return built) as SphereMesh
	return place(parent, mesh, at, surface)


## 265: the same orb, taller than it is wide, with the stretch in the mesh rather
## than on the node. A node with a non-uniform scale cannot be batched with its
## neighbours (the batcher transforms vertices as points, so its normals would
## be wrong), and every separate mesh is one more object the reveal frame has to
## prepare. The vertices and the shading are the same as a sphere scaled in Y.
static func orb_y(parent: Node3D, radius: float, stretch: float, at: Vector3, surface: Material) -> MeshInstance3D:
	var mesh := _primitive("orb:%.3f:y%.3f" % [radius, stretch], func() -> Mesh:
		var built := SphereMesh.new()
		built.radius = radius
		built.height = radius * 2.0 * stretch
		built.radial_segments = 16
		built.rings = 8
		return built) as SphereMesh
	return place(parent, mesh, at, surface)


static func column(parent: Node3D, radius: float, height: float, at: Vector3, surface: Material, sides := 12) -> MeshInstance3D:
	var mesh := _primitive("col:%.3f:%.3f:%d" % [radius, height, sides], func() -> Mesh:
		var built := CylinderMesh.new()
		built.top_radius = radius
		built.bottom_radius = radius
		built.height = height
		built.radial_segments = sides
		return built) as CylinderMesh
	return place(parent, mesh, at, surface)


static func ring(parent: Node3D, radius: float, thickness: float, at: Vector3, surface: Material) -> MeshInstance3D:
	var mesh := _primitive("ring:%.3f:%.3f" % [radius, thickness], func() -> Mesh:
		var built := TorusMesh.new()
		built.inner_radius = radius - thickness
		built.outer_radius = radius
		built.rings = 24
		built.ring_segments = 8
		return built) as TorusMesh
	return place(parent, mesh, at, surface)


static func picture(parent: Node3D, texture: Texture2D, width: float, at: Vector3, billboard := true) -> Sprite3D:
	var icon := Sprite3D.new()
	icon.texture = texture
	icon.pixel_size = width / texture.get_width()
	icon.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y if billboard else BaseMaterial3D.BILLBOARD_DISABLED
	icon.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
	parent.add_child(icon)
	icon.position = at
	return icon


static func grass_clump_mesh(rng: RandomNumberGenerator) -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for blade in 11:
		var angle := TAU * blade / 11.0
		var direction := Vector3(cos(angle), 0, sin(angle))
		var side := Vector3(-sin(angle), 0, cos(angle)) * 0.022
		var height := rng.randf_range(0.20, 0.36)
		var base := direction * 0.05
		var mid := direction * 0.12 + Vector3.UP * height * 0.55 + side * 0.015
		var tip := direction * 0.26 + Vector3.UP * height
		tool.set_color(Color("#91b979"))
		tool.add_vertex(base - side)
		tool.set_color(Color("#91b979"))
		tool.add_vertex(base + side)
		tool.set_color(Color("#c2dc9f"))
		tool.add_vertex(mid + side)
		tool.set_color(Color("#91b979"))
		tool.add_vertex(base - side)
		tool.set_color(Color("#c2dc9f"))
		tool.add_vertex(mid + side)
		tool.set_color(Color("#c2dc9f"))
		tool.add_vertex(mid - side)
		tool.set_color(Color("#c2dc9f"))
		tool.add_vertex(mid - side)
		tool.set_color(Color("#e1eac7"))
		tool.add_vertex(mid + side)
		tool.set_color(Color("#e1eac7"))
		tool.add_vertex(tip)
	tool.generate_normals()
	return tool.commit()


static func flower_clump_mesh() -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for petal in 5:
		var angle := TAU * petal / 5.0
		var direction := Vector3(cos(angle), 0.0, sin(angle))
		var side := Vector3(-sin(angle), 0.0, cos(angle))
		var root := direction * 0.018
		var left := root + side * 0.050 + direction * 0.035
		var right := root - side * 0.050 + direction * 0.035
		var tip := direction * 0.108 + Vector3.UP * 0.014
		for vertex in [root, left, tip, root, tip, right]:
			tool.set_color(Color.WHITE)
			tool.add_vertex(vertex)
	var heart := Vector3.UP * 0.006
	for step in 6:
		var a := TAU * step / 6.0
		var b := TAU * (step + 1) / 6.0
		for vertex in [heart, Vector3(cos(b) * 0.026, 0.006, sin(b) * 0.026), Vector3(cos(a) * 0.026, 0.006, sin(a) * 0.026)]:
			tool.set_color(Color("#ffd76a"))
			tool.add_vertex(vertex)
	tool.generate_normals()
	return tool.commit()


static func restore_vertex_colors(root: Node) -> void:
	# glTF keeps the original terrain colors. Some importers omit the material flag.
	for item: MeshInstance3D in root.find_children("*", "MeshInstance3D", true, false):
		for index in item.mesh.get_surface_count():
			var surface := item.mesh.surface_get_material(index) as StandardMaterial3D
			if surface and not surface.vertex_color_use_as_albedo and item.mesh.surface_get_format(index) & Mesh.ARRAY_FORMAT_COLOR:
				var colored := surface.duplicate() as StandardMaterial3D
				colored.vertex_color_use_as_albedo = true
				item.set_surface_override_material(index, colored)

static func pastel_imported_art(root: Node, palette := {}, island_center := Vector3.ZERO, island_radius := 0.0) -> void:
	var shader := Shader.new()
	shader.code = """
shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform vec3 grass_a : source_color = vec3(0.51, 0.66, 0.43);
uniform vec3 grass_b : source_color = vec3(0.35, 0.53, 0.34);
uniform vec3 grass_c : source_color = vec3(0.68, 0.78, 0.52);
uniform vec3 rim_color : source_color = vec3(0.63, 0.57, 0.46);
uniform vec3 island_center = vec3(0.0);
uniform float island_radius = 0.0;
uniform float brightness : hint_range(0.7, 1.15) = 1.0;
uniform sampler2D detail_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform float detail_strength = 0.085;
// Zone ground layers. Every strength defaults to 0, so an island that does not
// ask for them keeps exactly the surface it had before.
uniform vec3 scree_color : source_color = vec3(0.58, 0.56, 0.52);
uniform vec3 runoff_color : source_color = vec3(0.24, 0.31, 0.26);
uniform float scree_strength = 0.0;
uniform float runoff_strength = 0.0;
uniform vec2 runoff_dir = vec2(0.55, 0.83);
varying vec3 color_at_vertex;
varying vec3 color_at_world;
void vertex() {
	color_at_vertex = COLOR.rgb;
	color_at_world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	float luma = dot(color_at_vertex, vec3(0.299, 0.587, 0.114));
	// The baked island colours swing widely across a handful of large triangles.
	// Left raw they read as light and dark radial wedges on the ground, so the
	// field is compressed here and the per-pixel grain carries the fine detail.
	float field = mix(0.52, luma, 0.46);
	vec3 base = mix(grass_a, grass_b, smoothstep(0.34, 0.66, field));
	base = mix(base, grass_c, smoothstep(0.58, 0.84, field) * 0.26);
	// Keep part of the painted hue so warm trails, stone rims and beach sand stay
	// theirs; a pure luminance ramp turned every island rim into a grey band.
	base = mix(base, color_at_vertex, 0.26);
	float mottle = sin(color_at_world.x * 0.07 + 1.2) * sin(color_at_world.z * 0.055);
	mottle += sin((color_at_world.x + color_at_world.z) * 0.031) * 0.55;
	base *= 1.0 + mottle * 0.016;
	float grain = texture(detail_tex, color_at_world.xz * 0.045).r - 0.5;
	base *= 1.0 + grain * detail_strength;
	float fine = texture(detail_tex, color_at_world.xz * 0.21).r - 0.5;
	base *= 1.0 + fine * 0.035;
	// 1. Scree: the pale baked slabs read as stone, not as bleached grass. The
	//    chips ride the `fine` grain already sampled above, so both layers below
	//    cost maths and no extra texture fetch: three fetches cost 3.6 fps here.
	if (scree_strength > 0.0) {
		float pale = smoothstep(0.60, 0.80, field);
		base = mix(base, scree_color * (0.82 + (fine + 0.5) * 0.36), pale * scree_strength);
	}
	// 2. Run-off: narrow damp streaks down the fall line, wandered by the coarse
	//    grain so they never read as a printed stripe.
	if (runoff_strength > 0.0) {
		vec2 across = vec2(-runoff_dir.y, runoff_dir.x);
		float streak = smoothstep(0.72, 0.98, sin(dot(color_at_world.xz, across) * 1.15 + (grain + 0.5) * 9.0));
		streak *= 0.45 + 0.55 * (fine + 0.5);
		base = mix(base, runoff_color, streak * runoff_strength);
	}
	// The island rim used to read as a pale grey band across the horizon, because
	// its baked edge colour is a very light tan. Give the outer ring a deliberate
	// rocky edge that darkens into the sky instead of glowing against it (QA-011).
	if (island_radius > 0.0) {
		float distance_from_middle = length(color_at_world.xz - island_center.xz);
		float edge = smoothstep(island_radius * 0.72, island_radius * 1.0, distance_from_middle);
		base = mix(base, rim_color, edge * 0.82);
		base *= 1.0 - edge * 0.26;
	}
	ALBEDO = base * brightness;
	ROUGHNESS = 0.98;
	SPECULAR = 0.04;
}
"""
	var terrain := ShaderMaterial.new()
	terrain.shader = shader
	terrain.set_shader_parameter("grass_a", palette.get("grassA", Color("#82a96e")))
	terrain.set_shader_parameter("grass_b", palette.get("grassB", Color("#527d60")))
	terrain.set_shader_parameter("grass_c", palette.get("grassC", Color("#b8c78a")))
	terrain.set_shader_parameter("detail_tex", load("res://assets/nature/meadow_detail.png"))
	terrain.set_shader_parameter("island_center", island_center)
	terrain.set_shader_parameter("island_radius", island_radius)
	terrain.set_shader_parameter("scree_strength", float(palette.get("scree", 0.0)))
	terrain.set_shader_parameter("runoff_strength", float(palette.get("runoff", 0.0)))
	terrain.set_shader_parameter("runoff_dir", palette.get("runoffDir", Vector2(0.55, 0.83)))
	var edge_tint: Color = palette.get("edge", Color(0.66, 0.59, 0.48))
	terrain.set_shader_parameter("rim_color", edge_tint.lerp(Color(0.42, 0.40, 0.36), 0.45))
	var cache := {}
	for node in root.find_children("*", "MeshInstance3D", true, false):
		var item := node as MeshInstance3D
		if item == null or item.mesh == null:
			continue
		for index in item.mesh.get_surface_count():
			var source := item.get_active_material(index) as StandardMaterial3D
			if source == null:
				continue
			if source.vertex_color_use_as_albedo:
				item.set_surface_override_material(index, terrain)
				continue
			var key := source.get_instance_id()
			var soft: StandardMaterial3D = cache.get(key)
			if soft == null:
				soft = source.duplicate() as StandardMaterial3D
				soft.albedo_color = _quiet_color(soft.albedo_color)
				soft.roughness = maxf(soft.roughness, 0.82)
				soft.metallic_specular = minf(soft.metallic_specular, 0.18)
				if soft.emission_enabled:
					soft.emission_energy_multiplier *= 0.45
				cache[key] = soft
			item.set_surface_override_material(index, soft)


## A low-poly boulder with a mossy crown and a buried skirt, authored here so
## ground stone has a rounded silhouette and the island palette. Imported rock
## meshes laid flat read as pale discs at a child's eye height (QA-020).
static func boulder_mesh(rng: RandomNumberGenerator, sides := 9) -> ArrayMesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var profile := [
		[-0.34, 0.82],
		[0.0, 1.0],
		[0.34, 0.93],
		[0.66, 0.70],
		[0.92, 0.36],
	]
	var rings: Array = []
	for tier: Array in profile:
		var ring: Array = []
		for i in sides:
			var angle := TAU * float(i) / float(sides)
			var radius: float = float(tier[1]) * (1.0 + rng.randf_range(-0.12, 0.12))
			ring.append(Vector3(cos(angle) * radius, float(tier[0]) + rng.randf_range(-0.04, 0.04), sin(angle) * radius * 0.9))
		rings.append(ring)
	var crown := Vector3(rng.randf_range(-0.09, 0.09), 1.05, rng.randf_range(-0.08, 0.08))
	var low := Color("#736c5d")
	var high := Color("#9aa37f")
	for ring_index in rings.size() - 1:
		var lower: Array = rings[ring_index]
		var upper: Array = rings[ring_index + 1]
		for i in sides:
			var next := (i + 1) % sides
			var a: Vector3 = lower[i]
			var b: Vector3 = lower[next]
			var c: Vector3 = upper[next]
			var d: Vector3 = upper[i]
			var height := (a.y + b.y + c.y + d.y) * 0.25
			var tint := low.lerp(high, clampf((height + 0.34) / 1.4, 0.0, 1.0))
			tint = tint.lerp(tint.lightened(0.08), rng.randf_range(0.0, 0.4))
			var outward := Vector3(a.x + c.x, 0.0, a.z + c.z)
			_add_faceted_quad(surface, a, b, c, d, tint, outward)
	var top: Array = rings[rings.size() - 1]
	for i in sides:
		var next := (i + 1) % sides
		var rim: Vector3 = top[i]
		var rim_next: Vector3 = top[next]
		var outward := Vector3(rim.x + rim_next.x, 0.2, rim.z + rim_next.z)
		_add_faceted_triangle(surface, rim, rim_next, crown, high.lerp(Color("#c3cb9c"), 0.5), outward)
	surface.generate_normals()
	return surface.commit()


static func _add_faceted_quad(surface: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, tint: Color, outward: Vector3) -> void:
	_add_faceted_triangle(surface, a, b, c, tint, outward)
	_add_faceted_triangle(surface, a, c, d, tint, outward)


## Adds one flat-shaded triangle, flipping the winding so the face always points
## away from the boulder's axis. Culling then stays on and the facets read clean.
static func _add_faceted_triangle(surface: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, tint: Color, outward: Vector3) -> void:
	if (b - a).cross(c - a).dot(outward) < 0.0:
		var swap := b
		b = c
		c = swap
	surface.set_color(tint)
	surface.add_vertex(a)
	surface.set_color(tint)
	surface.add_vertex(b)
	surface.set_color(tint)
	surface.add_vertex(c)


## A chamfered stone slab standing in for a baked pancake plate. Same footprint,
## but cut stone with a darker foot instead of a flat grey disc.
static func stone_slab(parent: Node3D, radius: float, height: float, at: Vector3, tint: Color) -> Node3D:
	var group := Node3D.new()
	group.position = at
	parent.add_child(group)
	# 498: the foot stood inside the lower part of the body and its top rim
	# (1.02 R) stuck out through the body side (1.01 R at the base, tapered to
	# 0.93 R at the top), so the body side and the foot side crossed in a ring
	# around every slab. The body now stands on top of the foot: same total
	# height and same top radius, and the body base (0.99 R) sits inside the
	# foot top (1.02 R) as a 3% ledge, so no two slab faces cross.
	var total_h := maxf(height, 0.18)
	var foot_h := maxf(height * 0.34, 0.1)
	var body_h := maxf(0.08, total_h - foot_h)
	var body := CylinderMesh.new()
	body.top_radius = radius * 0.93
	body.bottom_radius = radius * 0.99
	body.height = body_h
	body.radial_segments = 30
	# 462: the body's bottom cap and the foot's bottom cap shared one plane at
	# the slab base (30 triangle pairs, 33 m2 per slab in the Falls), so the
	# hidden interior cap is not built; the foot already closes the base.
	body.cap_bottom = false
	var item := MeshInstance3D.new()
	item.mesh = body
	item.material_override = material(tint)
	item.position.y = foot_h + body_h * 0.5
	group.add_child(item)
	var foot_mesh := CylinderMesh.new()
	foot_mesh.top_radius = radius * 1.02
	foot_mesh.bottom_radius = radius * 0.96
	foot_mesh.height = foot_h
	foot_mesh.radial_segments = 30
	var foot := MeshInstance3D.new()
	foot.mesh = foot_mesh
	foot.material_override = material(tint.darkened(0.26))
	foot.position.y = foot_mesh.height * 0.5
	group.add_child(foot)
	return group


static func _quiet_color(color: Color) -> Color:
	var light := color.r * 0.299 + color.g * 0.587 + color.b * 0.114
	var quiet := color.lerp(Color(light, light, light), 0.12)
	quiet = quiet.lerp(Color(0.96, 0.95, 0.88), 0.03)
	return Color(quiet.r, quiet.g, quiet.b, color.a)
