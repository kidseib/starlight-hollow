class_name SpeechPolicy
extends RefCounted

## Piece 230: the third slot of a narration line, given a name.
## Piece 321: the name is a typed field on a parsed line, not a slot the speech
## code indexes.
##
## A narration line in the data is `[clip id, caption]`, and it may carry one
## more element that tells the one speech channel what to do with it:
##   CUT   - no third element: speak now, ending whatever is on the channel.
##   WAIT  - `true`: wait for the current line to end (a conversation).
##   FORCE - `"must"`: take the channel now, even over a story line, because
##           the line is the reward of the touch that asked for it.
##
## The data keeps the slot it always had, and this is the one boundary that
## names it. That is deliberate: lines live in the content catalog, in the zone
## definitions and in the save-facing story records, so converting them at load
## would copy every line and touch every reader for no gain.
##
## `parse()` reads slot three once, at that boundary, and returns a `Line` whose
## `policy` is a typed `Mode`: CUT, WAIT or FORCE, one named case per policy.
## The speech code reads `parsed.policy` and never indexes a slot. A value that
## is not one of the three is reported with `push_error` when the line is parsed
## (an engine ERROR line, once per distinct value), not a quiet wrong index. It
## is not a hard failure: the game keeps running and the line falls back to CUT,
## the way it always did.

enum Mode { CUT, WAIT, FORCE }

## The one string the data may use for FORCE. A bool `true` means WAIT.
const MUST := "must"

## How many distinct slot-three values were not recognised. A bad line still
## runs the way it ran before: as CUT.
static var unknown_count := 0

static var _unknown: Dictionary = {}


## One parsed narration line: the clip id, the caption, and the policy as a
## typed enum case.
class Line:
	extends RefCounted
	var clip: String = ""
	var caption: String = ""
	var policy: Mode = Mode.CUT


## A line's two slots and its policy, typed. `null` when the array has fewer
## than two slots (the old `_record` returned on the same test).
static func parse(line: Array) -> Line:
	if line.size() < 2:
		return null
	var out := Line.new()
	out.clip = str(line[0])
	out.caption = str(line[1])
	if line.size() > 2:
		out.policy = _policy_of_slot(line)
	return out


## The policy a line asks for, as the old `of()` returned it. Kept for probes
## written against 230; the speech code uses `parse()` and `Line.policy`.
static func of(line: Array) -> int:
	var parsed := parse(line)
	return parsed.policy if parsed != null else Mode.CUT


## The one place slot three is read. A bool `true` is WAIT, `"must"` is FORCE,
## and anything else is reported with `push_error` at parse time and falls back
## to CUT; the line still runs, the game does not stop.
static func _policy_of_slot(line: Array) -> Mode:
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


## A wrong policy is reported with `push_error` at parse time: one engine ERROR
## line per distinct value. It is not a load failure; the line falls back to CUT
## and still runs, so a bad line cannot silence the speech channel and the game
## keeps running.
static func _report(marker: Variant) -> void:
	var key := "%d:%s" % [typeof(marker), str(marker)]
	if _unknown.has(key):
		return
	_unknown[key] = true
	unknown_count += 1
	push_error("SPEECH321 bad speech policy '%s' (typeof %d): a line's third slot must be absent (CUT), true (WAIT) or \"must\" (FORCE); the line runs as CUT" % [str(marker), typeof(marker)])
