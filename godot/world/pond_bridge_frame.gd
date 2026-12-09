class_name PondBridgeFrame
extends RefCounted

## One owner for the pond bridge's frame: position, yaw, walking axis, heights.
##
## Everything that needs the bridge's place — the world builder, the pickup
## clearance rule and the QA probes — reads these numbers instead of repeating
## them. Change the bridge here and every reader follows.

const CENTRE := Vector3(-13.0, -1.36, 7.5)
const YAW := 2.245537
const ALONG := Vector2(0.625, 0.781)
const WATER := -1.72
const DECK_TOP := -1.36
const DECK_HALF := 4.1
const DECK_HALF_WIDTH := 1.68
const RAMP_IN := 4.05
const RAMP_OUT := 6.45
const RAMP_RISE := 0.47


static func along_of(point: Vector3) -> float:
	var rel := Vector2(point.x - CENTRE.x, point.z - CENTRE.z)
	return rel.dot(ALONG)


static func across_of(point: Vector3) -> float:
	var rel := Vector2(point.x - CENTRE.x, point.z - CENTRE.z)
	return rel.x * ALONG.y - rel.y * ALONG.x
