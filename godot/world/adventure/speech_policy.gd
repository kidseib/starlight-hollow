class_name SpeechPolicy
extends RefCounted

## Piece 230: the third slot of a narration line, given a name.
##
## A narration line is `[clip id, caption]`, and it may carry one more element
## that tells the one speech channel what to do with it. Until this file, that
## element was read as `line[2]` in `meadow.gd`, and written as a bare `true` or
## `"must"` at five places. Nothing said what it meant, and a change to a line's
## shape would have read the wrong thing without a word.
##
## Three policies, written down:
##   CUT   - no third element: speak now, ending whatever is on the channel.
##   WAIT  - `true`: wait for the current line to end (a conversation).
##   FORCE - `"must"`: take the channel now, even over a story line, because
##           the line is the reward of the touch that asked for it.
##
## The data keeps the slot it always had, and this is the one boundary that
## names it. That is deliberate: lines live in the content catalog, in the zone
## definitions and in the save-facing story records, so converting them at load
## would copy every line and touch every reader for no gain. `of()` is one
## static call, allocates nothing, and is the only code in .gd that reads slot
## three.

enum Mode { CUT, WAIT, FORCE }

## The one string the data may use for FORCE. A bool `true` means WAIT.
const MUST := "must"

## How many distinct slot-three values were not recognised. A bad line still
## runs the way it ran before: as CUT.
static var unknown_count := 0

static var _unknown: Dictionary = {}


## The policy a line asks for. A value that is neither a bool nor `MUST` keeps
## the old fallback — CUT, which is what such a marker did before — and is
## reported once per distinct value, so a bad line still runs and is visible.
static func of(line: Array) -> int:
	if line.size() <= 2:
		return Mode.CUT
	var marker: Variant = line[2]
	if marker is bool:
		return Mode.WAIT if bool(marker) else Mode.CUT
	if marker is String and String(marker) == MUST:
		return Mode.FORCE
	_report(marker)
	return Mode.CUT


## Builders. The slot value is exactly the one the data always carried; only the
## site now says what it is.
##
## `waiting()` copies slots 0 and 1 and drops anything after them, because the
## literal it replaced was `[line[0], line[1], true]`: appending would turn a
## three-slot line into a four-slot one, which the old code never did. Every
## caller passes two slots today, so this changes nothing a player hears; it
## makes the returned array the array the old code returned for every shape.
static func waiting(line: Array) -> Array:
	var out: Array = []
	if line.size() > 0:
		out.append(line[0])
	if line.size() > 1:
		out.append(line[1])
	out.append(true)
	return out


static func forced(line: Array) -> Array:
	return line + [MUST]


static func _report(marker: Variant) -> void:
	var key := "%d:%s" % [typeof(marker), str(marker)]
	if _unknown.has(key):
		return
	_unknown[key] = true
	unknown_count += 1
	print("SPEECH230 unknown policy='%s' typeof=%d treated=cut" % [str(marker), typeof(marker)])
