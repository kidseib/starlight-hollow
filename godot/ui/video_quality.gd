extends RefCounted

## Three video levels a child can reach from the pause card with a pad.
##
## The game renders with the GL Compatibility backend, where Godot's 3D
## resolution scale is not available, so the resolution knob here is the window's
## render size, not a 3D scaling factor. Shadows, MSAA and the camera's far
## distance are the other three knobs the brief names. Low is the default because
## it is the level measured on the route at the 45 fps floor.

const LEVELS := ["low", "medium", "high"]
const LABELS := {"low": "Low", "medium": "Medium", "high": "High"}
const WINDOW_SIZES := {"low": Vector2i(1280, 720), "medium": Vector2i(1600, 900), "high": Vector2i(1920, 1080)}
const FAR := {"low": 150.0, "medium": 260.0, "high": 420.0}
const SHADOW_FAR := {"low": 40.0, "medium": 58.0, "high": 68.0}
const MSAA := {
	"low": Viewport.MSAA_DISABLED,
	"medium": Viewport.MSAA_2X,
	"high": Viewport.MSAA_4X,
}
const SHADOWS := {"low": false, "medium": true, "high": true}


static func normalize(value: Variant) -> String:
	var key := str(value).to_lower()
	return key if key in LEVELS else "low"


static func label(value: Variant) -> String:
	return LABELS[normalize(value)]


static func apply(level: Variant, tree: SceneTree, camera: Camera3D) -> void:
	var key := normalize(level)
	if tree != null and tree.root != null:
		tree.root.msaa_3d = MSAA[key]
	if camera != null:
		camera.far = FAR[key]
	if tree != null:
		for node: Node in tree.root.find_children("*", "DirectionalLight3D", true, false):
			var light := node as DirectionalLight3D
			# The main sun carries the energy; the cool fill light never casts.
			if light == null or light.light_energy < 0.5:
				continue
			light.shadow_enabled = SHADOWS[key]
			light.directional_shadow_max_distance = SHADOW_FAR[key]
	if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_WINDOWED:
		DisplayServer.window_set_size(WINDOW_SIZES[key])


static func set_fullscreen(on: bool) -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if on else DisplayServer.WINDOW_MODE_WINDOWED)


static func is_fullscreen() -> bool:
	return DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
