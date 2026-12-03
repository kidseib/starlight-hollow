class_name IslandPaths
extends RefCounted

## Worn trails that link an island's arrival point to its landmark and study
## stations. The imported blockout has no path language, so children were left
## to guess where to walk; these ribbons give every island a readable route.

const HALF_WIDTH := 1.25
const FEATHER := 0.55
const STEP := 1.1
const CROSS := [-1.0, -0.70, 0.0, 0.70, 1.0]
const ALPHA := [0.0, 0.92, 1.0, 0.92, 0.0]


static func build(parent: Node3D, definition: Dictionary, ground: Callable) -> void:
	# Terrain collision is registered at the end of the current frame, so the
	# height raycasts only return the imported ground once physics has run.
	await parent.get_tree().physics_frame
	var routes: Array[Array] = []
	var spawn: Array = definition.get("spawn", [0, 0, 0])
	var spawn_at := Vector2(float(spawn[0]), float(spawn[2]))
	var landmark: Dictionary = definition.get("landmark", {})
	var stops: Array[Vector2] = []
	if landmark.has("at"):
		var at: Array = landmark.at
		stops.append(Vector2(float(at[0]), float(at[2])))
	for spec: Dictionary in definition.get("stations", []):
		var at: Array = spec.get("at", [0, 0, 0])
		stops.append(Vector2(float(at[0]), float(at[2])))
	if not stops.is_empty():
		routes.append([spawn_at, stops[0]])
		for index in range(1, stops.size()):
			routes.append([stops[0], stops[index]])
	for spec: Dictionary in definition.get("portals", []):
		var at: Array = spec.get("at", [0, 0, 0])
		routes.append([spawn_at, Vector2(float(at[0]), float(at[2]))])
	for trail: Array in definition.get("trails", []):
		routes.append([spawn_at, Vector2(float(trail[0]), float(trail[1]))])

	var mesh := _ribbon(routes, ground)
	if mesh == null:
		return
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.vertex_color_use_as_albedo = true
	material.vertex_color_is_srgb = true
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.roughness = 1.0
	material.metallic_specular = 0.0
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	material.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	material.render_priority = 1
	var node := MeshInstance3D.new()
	node.name = "Trails"
	node.mesh = mesh
	node.material_override = material
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(node)


static func _ribbon(routes: Array[Array], ground: Callable) -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var quads := 0
	var earth := Color("#8f6c45")
	var earth_dark := Color("#7d5d3a")
	for route: Array in routes:
		var from: Vector2 = route[0]
		var to: Vector2 = route[1]
		var span := from.distance_to(to)
		if span < 3.0:
			continue
		var direction := (to - from) / span
		var normal := Vector2(-direction.y, direction.x)
		var bow := sin(float(abs(hash(Vector2i(from.round()))) % 1000) * 0.0063) * minf(span * 0.12, 2.6)
		var steps := maxi(2, int(span / STEP))
		var previous: Array[Vector3] = []
		for step in steps + 1:
			var t := float(step) / steps
			var centre := from.lerp(to, t) + normal * bow * sin(t * PI)
			var width := HALF_WIDTH + sin(t * 7.0) * 0.12
			var lift := 0.035 + 0.004 * sin(t * 31.0)
			var row: Array[Vector3] = []
			for lane: float in CROSS:
				var point := centre + normal * width * lane
				var y: float = ground.call(point.x, point.y)
				if y == INF:
					row.clear()
					break
				row.append(Vector3(point.x, y + lift, point.y))
			if row.is_empty():
				previous = []
				continue
			if not previous.is_empty():
				var shade := 0.22 + 0.18 * sin(t * 9.0)
				var tint := earth.lerp(earth_dark, shade)
				for lane in CROSS.size() - 1:
					var alpha_a: float = ALPHA[lane]
					var alpha_b: float = ALPHA[lane + 1]
					_vertex(tool, previous[lane], Color(tint, alpha_a))
					_vertex(tool, previous[lane + 1], Color(tint, alpha_b))
					_vertex(tool, row[lane], Color(tint, alpha_a))
					_vertex(tool, previous[lane + 1], Color(tint, alpha_b))
					_vertex(tool, row[lane + 1], Color(tint, alpha_b))
					_vertex(tool, row[lane], Color(tint, alpha_a))
					quads += 1
			previous = row
	if quads == 0:
		return null
	tool.generate_normals()
	return tool.commit()


static func _vertex(surface: SurfaceTool, point: Vector3, colour: Color) -> void:
	surface.set_color(colour)
	surface.add_vertex(point)
