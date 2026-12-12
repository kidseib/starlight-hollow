extends Control

## Piece 226: the mark the child sees while a zone loads.
##
## 219 put the entry stop behind a flat dark rect, and nobody could photograph it
## while it was up: the main loop ran no frame at all for 1.8–4.1 s, so nothing on
## screen could change. This control is the answer — a lantern-coloured glow with
## a turning arc, drawn from a wall clock rather than an animation player, so it
## advances by however much real time the last blocked frame ate. It only moves
## when a frame is presented, which is why the island is revealed in batches
## (see `meadow._travel_behind_veil`): the beat and the batching are one idea.
##
## No font, no texture, no asset: four circles and one arc in the game's own
## lantern palette. It is a plain child of the veil's own `ColorRect`, drawn in
## the same canvas layer, so it costs one small `_draw` per frame.

const HONEY := Color("#ffd489")
const CORE := Color("#fff2d8")

## Wall clock in seconds; `_process`'s delta includes the blocked frames, so the arc
## jumps forward by exactly the time the picture was frozen.
var clock := 0.0
## Set from the outside so a probe can prove the mark was drawn at different
## phases (each `_draw` records the phase it used).
var draws := 0
var drawn_phases := PackedFloat32Array()


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func _process(delta: float) -> void:
	clock += delta
	queue_redraw()


func _draw() -> void:
	draws += 1
	drawn_phases.append(clock)
	var centre := size * 0.5
	var pulse := 0.5 + 0.5 * sin(clock * 3.2)
	# Three soft rings: the glow a paper lantern throws, fading outwards.
	for ring in 3:
		var radius := 9.0 + 3.4 * float(ring) + 2.2 * pulse
		draw_circle(centre, radius, Color(HONEY.r, HONEY.g, HONEY.b, 0.11 - 0.033 * float(ring)))
	# One arc that turns, so the mark has a direction and not only a size.
	draw_arc(centre, 17.5, clock * 2.4, clock * 2.4 + 1.5, 24, HONEY, 2.0, true)
	# The wick.
	draw_circle(centre, 3.2 + 0.9 * pulse, CORE)
