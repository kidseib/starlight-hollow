class_name MeadowLanterns
extends RefCounted

## One owner for the Meadow path lanterns: the model scenes, the posts and their
## variation. The world builder, the probe and the notes read these instead of
## repeating positions, heights or lit states.

const LIT := preload("res://assets/models/meadow-path-lantern.glb")
const UNLIT := preload("res://assets/models/meadow-path-lantern-unlit.glb")

## at: the route point the post serves. side: which shoulder. stretch: height
## multiplier. lit: warm glass and a light. sink: metres below the ground.
## lean: radians of sideways tilt.
const POSTS := [
	{"at": Vector2(-5.4, 14.9), "side": 1.0, "stretch": 1.03, "lit": false, "sink": 0.0, "lean": 0.0},
	{"at": Vector2(-7.4, 12.8), "side": -1.0, "stretch": 0.96, "lit": true, "sink": 0.0, "lean": 0.0},
	{"at": Vector2(-9.5, 11.0), "side": 1.0, "stretch": 1.0, "lit": false, "sink": 0.0, "lean": 0.16},
	{"at": Vector2(-11.5, 9.1), "side": -1.0, "stretch": 1.06, "lit": true, "sink": 0.0, "lean": 0.0},
	{"at": Vector2(-14.9, 5.6), "side": 1.0, "stretch": 0.93, "lit": false, "sink": 0.28, "lean": 0.0},
	{"at": Vector2(-16.4, 4.0), "side": -1.0, "stretch": 1.0, "lit": true, "sink": 0.0, "lean": 0.0},
	{"at": Vector2(-17.8, 2.5), "side": 1.0, "stretch": 0.98, "lit": false, "sink": 0.0, "lean": 0.0},
]

const SHOULDER := 1.9
const CROSS := 0.6


static func count() -> int:
	return POSTS.size()


static func lit_count() -> int:
	var n := 0
	for post in POSTS:
		if post["lit"]:
			n += 1
	return n


static func ground_point(post: Dictionary) -> Vector2:
	var at: Vector2 = post["at"]
	var side: float = post["side"]
	return Vector2(at.x + side * SHOULDER, at.y + side * CROSS)
