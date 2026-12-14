extends Control

## Piece 294: the picture the child sees instead of a black rectangle on the way
## into the game.
##
## The art is one imported image, `assets/start_picture.png`, drawn by
## `tools/qa/qa_294_picture.gd` — the sky over the Hollow at dusk with the
## game's name in it. This node draws that image and one slow lantern glow on
## top of it, so the frame is alive without an animation or a second texture.
## Two draws a frame, no allocation, no font, no layout.
##
## It goes on the handover veil (`meadow._warm_hidden_views`), which was a flat
## `#111321` rectangle for the ~2.4 s the world's first view costs, and it is
## also the engine's own boot splash, so the picture is on screen from the first
## frame the window can show and does not change when the game takes over.
##
## `STARLIGHT_QA_NO_START_PICTURE=1` leaves the flat veil as it was; the run
## prints `START294 on` or `START294 off` so the switch is proven, not assumed.

const ART := preload("res://assets/start_picture.png")
const HONEY := Color("#ffd489")

## Wall clock in seconds. `_process`'s delta includes blocked frames, so the glow
## keeps its own time through a stall instead of stopping with the picture.
var clock := 0.0
var draws := 0
var texture: Texture2D


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	texture = ART


func _process(delta: float) -> void:
	clock += delta
	queue_redraw()


func _draw() -> void:
	draws += 1
	if texture == null or size.x <= 0.0 or size.y <= 0.0:
		return
	draw_texture_rect(texture, Rect2(Vector2.ZERO, size), false)
	# One slow glow where the lantern is in the art (0.163 across, 0.815 down),
	# breathing over about six seconds. Three soft circles, no shader.
	var centre := Vector2(size.x * 0.163, size.y * 0.815)
	var pulse := 0.5 + 0.5 * sin(clock * 1.05)
	for ring in 3:
		var radius: float = size.x * (0.012 + 0.014 * float(ring)) * (1.0 + 0.05 * pulse)
		draw_circle(centre, radius, Color(HONEY.r, HONEY.g, HONEY.b, 0.055 - 0.014 * float(ring)))
