class_name AdventureSave
extends RefCounted

var base: String
## 568 (O5): wall-clock end (Time.get_ticks_msec) of the Hollow bell-stone
## hourglass hold. Runtime only, never written to disk; it lives on the save
## so a quick travel away and back (which rebuilds the Hollow) keeps the hold.
var bell_hint_hold_until_msec := 0
var profile := "normal"
var content: AdventureContent
var checkpoint := 0
var solved: Dictionary = {}
var stars: Dictionary = {}
var discoveries: Dictionary = {}
var collected: Dictionary = {}
## 508: FunPass orbs the child has taken, keyed "zone:index" (meadow, grove,
## words). Kept apart from `collected` on purpose: `collected` is Prism
## sparkles and `sparkles()` prices counts it, so orbs must not inflate it.
var orbs: Dictionary = {}
var ended := false
var pages: Dictionary = {}
## Character moments that earn a Codex story page but are not lesson puzzles.
## The page ids are content-owned here so an edited save cannot invent a page.
var story_pages: Dictionary = {}
const STORY_PAGE_HONEY_NEST := "honey-nest"
const STORY_PAGE_WICK_BENCH := "wick-bench"
const STORY_PAGE_GROVE_MOSSY := "grove-story-mossy"
const STORY_PAGE_GROVE_STARRY := "grove-story-starry"
const STORY_PAGE_FALLS_FLIGHT := "falls-test-flight"
const STORY_PAGE_COVE_REVIEW := "cove-review-stand"
const STORY_PAGE_GROVE_BRAMBLE_NAP := "grove-bramble-nap"
const STORY_PAGE_PEAKS_WARM_INSIDE := "peaks-warm-inside"
const STORY_PAGE_IDS := {
	STORY_PAGE_HONEY_NEST: true,
	STORY_PAGE_WICK_BENCH: true,
	STORY_PAGE_GROVE_MOSSY: true,
	STORY_PAGE_GROVE_STARRY: true,
	STORY_PAGE_FALLS_FLIGHT: true,
	STORY_PAGE_COVE_REVIEW: true,
	STORY_PAGE_GROVE_BRAMBLE_NAP: true,
	STORY_PAGE_PEAKS_WARM_INSIDE: true,
}
var zone := "meadow"
var bundles := {"petal": 0, "dust": 0, "mote": 0}
var gifts := {"petal": 0, "dust": 0, "mote": 0}
var gates: Dictionary = {}
var arbor := 0
var wishes := 0
var legacy_bonus := 0
var upgrades := {}
var shards := {}
var placed := {}
var grotto := false
var story := {}
## Zones whose way was opened by a story lantern, not by the star order.
## The story loop's own key: lighting a zone's lantern adds its next zone, and
## `island_unlocked` honours it beside the stars. An older save loads it empty.
var lantern_ways := {}
var return_lights := {}
var quests := {}
var quest_items := {}
## Per-island authored hour selected by the child. Values are keys from
## content.hours; absent zones fall back to the zone's authored start.
var hours := {}
const SUBJECTS := ["letters", "words", "numbers", "patterns", "memory", "time"]
var learning := {}
var difficulty := "auto"


func _init(catalog: AdventureContent, path: String) -> void:
	content = catalog
	base = path
	for subject in SUBJECTS:
		learning[subject] = {"attempts": 0, "misses": 0, "firstTry": 0}
	var latest := {}
	for slot in 2:
		var raw := FileAccess.get_file_as_string(_slot_path(slot))
		var parser := JSON.new()
		if raw.is_empty() or parser.parse(raw) != OK:
			continue
		var candidate: Variant = parser.data
		if candidate is Dictionary and candidate.get("version") == 1 and candidate.get("revision") is float:
			var revision: float = candidate.revision
			if revision > checkpoint and revision <= 1000000 and revision == floorf(revision):
				checkpoint = int(revision)
				latest = candidate
	var station_ids := {"meadow-sundial": true, "peaks-trace": true}
	var discovery_ids := known_discovery_ids()
	var sparkle_ids := {}
	var gate_ids := {}
	gate_ids[content.finale.welcome.id] = true
	gate_ids[content.finale.wish.id] = true
	for bell: Dictionary in content.finale.bells:
		gate_ids[bell.id] = true
	var quest_ids := {}
	var quest_item_ids := {}
	var story_ids := {"story-festival": true, "story-festival-thanks": true, "star-shard": true, "star-planted": true, "mossy-home": true, "wick-honey": true, "opening-lantern-ask": true, "star-wick": true, "star-lantern-lit": true, "meadow-return-lit": true, "meadow-bridge-lit": true, "story-open-told": true, "story-ending": true, "meadow-bundle-open": true, "find-meadow-rock": true, "find-falls-wind": true, "find-peaks-cairn": true, "find-words-shade": true, "find-cove-pool": true, "find-market-stall": true}
	story_ids["roll-grove"] = true
	story_ids["roll-peaks"] = true
	story_ids["roll-words"] = true
	# The story loop's own flags, one pair per zone: its lantern lit, its owner's
	# line on leaving already heard. Content owns the zone list, so the whitelist
	# cannot fall behind the world.
	for zone_id: String in content.zones:
		story_ids["lantern-" + zone_id] = true
		story_ids["leave-" + zone_id] = true
	for page_id: String in STORY_PAGE_IDS:
		story_ids[page_id] = true
	for quest: Dictionary in content.quests.values():
		quest_ids[quest.id] = true
		if quest.has("sluice"):
			gate_ids[quest.sluice.id] = true
		for choice: Dictionary in quest.get("finale", {}).get("choices", []):
			gate_ids[choice.id] = true
		for item: Dictionary in quest.get("items", []):
			quest_item_ids[item.id] = true
			if item.get("rescue", false):
				story_ids["rescue-" + item.id] = true
	for world: Dictionary in content.zones.values():
		for lesson: Dictionary in world.stations + world.puzzles:
			station_ids[lesson.id] = true
		for secret: Dictionary in world.secrets:
			if secret.gate is Dictionary:
				gate_ids[secret.gate.id] = true
		var story_data: Dictionary = world.get("story", {})
		for key in ["intro", "outro"]:
			var line: Variant = story_data.get(key)
			if line is Array and not line.is_empty() and line[0] is String:
				story_ids[line[0]] = true
	for id: String in content.zones:
		for i in content.zones[id].sparkles.size():
			sparkle_ids["%s:%d" % [id, i]] = true
	collected = _known_ids(latest.get("collected"), sparkle_ids)
	var orb_ids := {}
	for orb_zone in ["meadow", "grove", "words"]:
		for orb_i in 40:
			orb_ids["%s:%d" % [orb_zone, orb_i]] = true
	orbs = _known_ids(latest.get("orbs"), orb_ids)
	story_pages = _known_ids(latest.get("story_pages"), STORY_PAGE_IDS)
	var saved_pages: Variant = latest.get("pages")
	if saved_pages is Dictionary:
		for world: Dictionary in content.zones.values():
			for lesson: Dictionary in world.puzzles:
				var page: Variant = saved_pages.get(lesson.id)
				if lesson.has("rounds") and page is float and page >= 0 and page < lesson.rounds.size() and page == floorf(page):
					pages[lesson.id] = int(page)
	solved = _known_ids(latest.get("solved"), station_ids)
	discoveries = _known_ids(latest.get("discoveries"), discovery_ids)
	quests = _known_ids(latest.get("quests"), quest_ids)
	quest_items = _known_ids(latest.get("quest_items"), quest_item_ids)
	gates = _known_ids(latest.get("gates"), gate_ids)
	story = _known_ids(latest.get("story"), story_ids)
	# 752: flags recorded in the seat journal but not yet in a slot are kept.
	_merge_story_journal(story_ids)
	var way_ids := {}
	for zone_id: String in content.zones:
		way_ids[zone_id] = true
	lantern_ways = _known_ids(latest.get("lantern_ways"), way_ids)
	# Repair the mutually exclusive Grove endings before deriving the narrative
	# flag from story_pages; deriving first would turn two stale page ids into
	# two stale narrative flags and lose the ending the save actually names.
	_normalize_grove_ending()
	# Story pages are the single owner of character-page discovery. Older or
	# interrupted saves may carry only the narrative flag; migrate every known
	# page now that story has loaded so the world, HUD and ledger cannot disagree
	# and leave a lit prop with 0 pages. Keep the narrative flag derived too.
	for page_id: String in STORY_PAGE_IDS:
		if story.has(page_id):
			story_pages[page_id] = true
		if story_pages.has(page_id):
			story[page_id] = true
	var saved_stars := _known_ids(latest.get("stars"), content.star_order)
	for id: String in saved_stars:
		if berry_requirements_met(id):
			stars[id] = true
	# Builds through 9.2 could discard the earned Grove star on a restart
	# and later save the missing flag. The planted Seed and placed letters
	# independently prove that the player earned it.
	if _grove_seed_planted():
		stars["grove"] = true
	ended = latest.get("ended") == true and stars.size() == content.star_order.size()
	var light_ids := {}
	for id: String in content.star_order:
		light_ids[id] = true
	return_lights = _known_ids(latest.get("return_lights"), light_ids) if ended else {}
	var bundle_data: Variant = latest.get("bundles")
	var gift_data: Variant = latest.get("gifts")
	for kind: String in bundles:
		if bundle_data is Dictionary:
			bundles[kind] = _bounded(bundle_data.get(kind), 9)
		if gift_data is Dictionary:
			gifts[kind] = _bounded(gift_data.get(kind), 3)
	arbor = _bounded(latest.get("arbor"), 6) if garden_full() else 0
	wishes = _bounded(latest.get("wishes"), 999) if arbor == 6 else 0
	legacy_bonus = _bounded(latest.get("legacy_bonus"), 1000000)
	_restore_hub(latest)
	if latest.get("difficulty") in ["auto", "gentle", "normal", "stretch"]:
		difficulty = latest.difficulty
	if latest.get("zone") is String and content.zones.has(latest.zone):
		zone = latest.zone
	if zone != "meadow" and not island_unlocked(zone) and not _zone_has_progress(zone):
		zone = "meadow"
	var saved_hours: Variant = latest.get("hours")
	if saved_hours is Dictionary:
		for zone_id: String in content.zones:
			var chosen: Variant = saved_hours.get(zone_id)
			if chosen is String and HourRules.is_known(content, chosen):
				hours[zone_id] = chosen


## 690d: write the checkpoint `delay` seconds later on the main loop's timer.
## The roll stand's seat calls this: the file write costs ~5.5 ms and the frame
## that lights the gold ring must do no disk work. The story flag is in memory at
## the seat; the file follows within the delay. A pending write is replaced by
## any later request, because every write stores the whole checkpoint.
var _write_serial := 0
var _write_pending := false


func write_delayed(delay: float = 1.5) -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null:
		write()
		return
	_write_serial += 1
	_write_pending = true
	var serial := _write_serial
	await tree.create_timer(delay).timeout
	if serial == _write_serial:
		_write_pending = false
		write()


## True while a delayed write is waiting for its timer (the probe reads this
## to make sure the seat's save file is on disk before it checks).
func write_pending() -> bool:
	return _write_pending


## 752: the seat's flag goes into a small companion journal the moment the
## child sits (`<base>-seat.jsonl`, one JSON line per seat), so a hard kill
## inside write_delayed's 1.5 s window cannot lose it. The handle is opened
## when the roll stand is built and each seat appends one line and flushes it
## (bench on this machine: 0.12-0.25 ms for the first line of a fresh file,
## 0.02 ms later; no open, close or rename on the sit frame). The
## full checkpoint still follows on write_delayed's timer; the journal is
## merged on the next load and removed once a full write lands. The two slot
## files keep their version 1 shape.
var _journal_file: FileAccess = null


func _journal_path() -> String:
	return base + "-seat.jsonl"


## Open (or create) the seat journal once, before any sit. Called from the
## roll stand's _ready so the sit frame pays no open.
func prepare_story_journal() -> void:
	if _journal_file != null:
		return
	var path := _journal_path()
	var existed := FileAccess.file_exists(path)
	_journal_file = FileAccess.open(path, FileAccess.READ_WRITE if existed else FileAccess.WRITE_READ)
	if _journal_file == null:
		return
	_journal_file.seek_end()
	# A run killed inside an append can leave a last line with no newline;
	# start a fresh line so the torn one stays unparsed and is ignored.
	if existed and _journal_file.get_length() > 0:
		_journal_file.seek(_journal_file.get_length() - 1)
		var last_byte := _journal_file.get_8()
		_journal_file.seek_end()
		if last_byte != 10:
			_journal_file.store_string("\n")
			_journal_file.flush()


## 752: set story[id] and record it in the seat journal right now. The flush
## pushes the line to the OS, so a process kill keeps it; a power cut inside
## the delay is covered by the full write and its flush at 1.5 s.
func write_story_now(id: String) -> void:
	story[id] = true
	if _journal_file == null:
		prepare_story_journal()
	if _journal_file == null:
		return
	_journal_file.seek_end()
	_journal_file.store_line(JSON.stringify({"version": 1, "story": id}))
	_journal_file.flush()


## Close the journal handle and drop the file once the full write that
## carries its flags has landed on a slot.
func _clear_story_journal() -> void:
	if _journal_file != null:
		_journal_file.close()
		_journal_file = null
	var path := _journal_path()
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)


## Fold the seat journal into `story`: known ids only, a torn or hostile line
## adds nothing.
func _merge_story_journal(allowed: Dictionary) -> void:
	var raw := FileAccess.get_file_as_string(_journal_path())
	if raw.is_empty():
		return
	for line in raw.split("\n", false):
		var parser := JSON.new()
		if parser.parse(line) != OK or not parser.data is Dictionary:
			continue
		var entry: Dictionary = parser.data
		if entry.get("version") != 1:
			continue
		var id: Variant = entry.get("story")
		if id is String and allowed.has(id):
			story[id] = true


func write() -> void:
	_write_serial += 1
	_write_pending = false
	var write_started := Time.get_ticks_usec()
	var revision := checkpoint + 1
	var dest := _slot_path(revision % 2)
	var temp := dest + ".tmp"
	var file := FileAccess.open(temp, FileAccess.WRITE)
	if file == null:
		push_warning("Could not open the adventure checkpoint for writing.")
		return
	file.store_string(JSON.stringify({
		"version": 1, "revision": revision, "profile": profile, "zone": zone, "ended": ended,
		"solved": solved.keys(), "stars": stars.keys(), "discoveries": discoveries.keys(), "pages": pages, "story_pages": story_pages.keys(), "collected": collected.keys(), "orbs": orbs.keys(),
		"story": story.keys(), "lantern_ways": lantern_ways.keys(), "return_lights": return_lights.keys(),
		"hours": hours,
		"quests": quests.keys(), "quest_items": quest_items.keys(),
		"bundles": bundles, "gifts": gifts, "gates": gates.keys(), "arbor": arbor, "wishes": wishes, "legacy_bonus": legacy_bonus,
		"upgrades": upgrades.keys(), "shards": shards.keys(), "placed": placed.keys(), "grotto": grotto,
		"learning": learning, "difficulty": difficulty,
	}))
	file.flush()
	var write_error := file.get_error()
	file.close()
	if write_error != OK or DirAccess.rename_absolute(temp, dest) != OK:
		push_warning("Could not save the adventure checkpoint.")
		return
	# 752: the slot now carries every flag the seat journal held.
	_clear_story_journal()
	QaFirstFive.mark("save.write", write_started)
	var write_ms := float(Time.get_ticks_usec() - write_started) / 1000.0
	if OS.get_cmdline_args().has("--qa-first-five") and write_ms > 2.0:
		print("SAVE_WRITE_MS %.2f checkpoint=%d" % [write_ms, revision])
	checkpoint = revision


## How many zone lanterns are lit. The night pulls back with each one, and the
## Eater's hum gets quieter: both read this number, so they cannot disagree.
func story_lantern_count() -> int:
	var count := 0
	for zone_id: String in content.zones:
		if story.get("lantern-" + zone_id, false):
			count += 1
	return count


func zone_lantern_lit(zone_id: String) -> bool:
	return bool(story.get("lantern-" + zone_id, false))


## 643: the story's ending has played for this save. It is the one finish mark
## the ending owns, kept in `story` beside the lantern flags so an older save
## loads with it absent (not finished) and a fresh save can play it again.
func story_ending_done() -> bool:
	return bool(story.get("story-ending", false))


func hour_for(zone_id: String) -> String:
	var chosen: Variant = hours.get(zone_id, "")
	if chosen is String and HourRules.is_known(content, chosen):
		return chosen
	return HourRules.default_for(content, zone_id)


func set_hour(zone_id: String, hour_key: String) -> bool:
	if not content.zones.has(zone_id) or not HourRules.is_known(content, hour_key):
		return false
	hours[zone_id] = hour_key
	return true


func island_unlocked(id: String) -> bool:
	if id == "meadow":
		return true
	# A story lantern opens its next zone directly. This is additive: every
	# rule below still applies, so a save that never lights one behaves as it did.
	if lantern_ways.has(id):
		return true
	if id == "hollow":
		return ended or wishes > 0
	# The Starlight Lantern is visible from the first spawn, so the Words arch
	# opens with the three-sunbeam opening rather than waiting for three later
	# Starberries. This is the one opening-arc access rule; the other later
	# islands keep the authored Starberry order.
	if id == "words" and sunbeam_count() >= 3:
		return true
	if stars.has(id):
		return true
	var index := content.star_order.find(id)
	if index < 0:
		return false
	if index == 0:
		return sunbeam_count() >= 3 or (solved.has("meadow-shape") and solved.has("meadow-color"))
	for i in index:
		if not stars.has(content.star_order[i]):
			return false
	return true


func _grove_seed_planted() -> bool:
	if not story.has("star-shard") or not story.has("star-planted"):
		return false
	var quest: Dictionary = content.quests["grove"]
	if not quests.has(quest.id):
		return false
	for letter: Dictionary in quest.items:
		if not quest_items.has(letter.id):
			return false
	return true


func adventure_berry_ready(id: String) -> bool:
	var quest: Dictionary = content.quests.get(id, {})
	if not quest.has("berry_unlock") or not quests.has(quest.id):
		return false
	if quest.has("sluice") and not gates.has(quest.sluice.id):
		return false
	if quest.has("finale") and not quest.finale.choices.any(func(choice: Dictionary) -> bool: return gates.has(choice.id)):
		return false
	for item: Dictionary in quest.items:
		if not quest_items.has(item.id):
			return false
	return true


func berry_requirements_met(id: String) -> bool:
	if adventure_berry_ready(id):
		return true
	for station: Dictionary in content.zones[id].stations:
		if not solved.has(station.id):
			return false
	return true


func _zone_has_progress(id: String) -> bool:
	if content.quests.has(id) and (quests.has(content.quests[id].id) or _quest_has_items(id)):
		return true
	for station: Dictionary in content.zones[id].stations:
		if solved.has(station.id):
			return true
	for secret: Dictionary in content.zones[id].secrets:
		if discoveries.has(secret.id):
			return true
	return stars.has(id)


func sunbeam_count() -> int:
	var opening: Dictionary = content.zones["meadow"].get("opening", {})
	var count := 0
	for beam: Dictionary in opening.get("sunbeams", []):
		if discoveries.has(beam.id):
			count += 1
	return count


func opening_ready() -> bool:
	return sunbeam_count() >= 3


func _quest_has_items(id: String) -> bool:
	if not content.quests.has(id):
		return false
	for item: Dictionary in content.quests[id].get("items", []):
		if quest_items.has(item.id):
			return true
	return false


func next_island() -> String:
	for id: String in content.star_order:
		if not stars.has(id):
			return id
	return ""


func sparkles() -> int:
	var total := legacy_bonus + collected.size() + (8 if solved.has("meadow-sundial") else 0) + (8 if solved.has("peaks-trace") else 0)
	for quest: Dictionary in content.quests.values():
		if quests.has(quest.id):
			total += int(quest.get("reward", 0))
	for world: Dictionary in content.zones.values():
		for station: Dictionary in world.stations + world.puzzles:
			if solved.has(station.id):
				total += int(station.get("reward", 6))
		for secret: Dictionary in world.secrets:
			if discoveries.has(secret.id):
				total += int(secret.reward)
	for item: Dictionary in content.hub.market.items:
		if upgrades.has(item.id):
			total -= int(item.price)
	if grotto:
		total += int(content.hub.grotto.reward)
	return maxi(0, total)


func _slot_path(slot: int) -> String:
	return "%s-%d.json" % [base, slot]


static func _known_ids(items: Variant, allowed: Variant) -> Dictionary:
	var result := {}
	if items is Array:
		for id: Variant in items:
			if id is String and allowed.has(id):
				result[id] = true
	return result


## Page Puff's two endings are mutually exclusive. A hand-edited or interrupted
## save could contain both known ids; keep the narrative flag's ending when it
## names one, otherwise MOSSY, and remove the other from both ledgers. Normal
## play already writes only one, so this is a repair path, not a second owner.
func _normalize_grove_ending() -> void:
	var has_mossy := story_pages.has(STORY_PAGE_GROVE_MOSSY)
	var has_starry := story_pages.has(STORY_PAGE_GROVE_STARRY)
	if not has_mossy and not has_starry:
		return
	var keep := STORY_PAGE_GROVE_MOSSY
	if story.has(STORY_PAGE_GROVE_STARRY) and not story.has(STORY_PAGE_GROVE_MOSSY):
		keep = STORY_PAGE_GROVE_STARRY
	story_pages.erase(STORY_PAGE_GROVE_MOSSY)
	story_pages.erase(STORY_PAGE_GROVE_STARRY)
	story.erase(STORY_PAGE_GROVE_MOSSY)
	story.erase(STORY_PAGE_GROVE_STARRY)
	story_pages[keep] = true
	story[keep] = true


func garden_full() -> bool:
	return gifts.petal == 3 and gifts.dust == 3 and gifts.mote == 3


static func _bounded(value: Variant, maximum: int) -> int:
	if value is float and value == floorf(value):
		return clampi(int(value), 0, maximum)
	return 0


## Merge supported fields from the beta pause menu's portable SH1 code.
func import_legacy(code: String) -> bool:
	var pieces := code.strip_edges().split(".")
	if pieces.size() != 3 or pieces[0] != "SH1" or pieces[2].length() > 262144:
		return false
	var encoded := pieces[2].replace("-", "+").replace("_", "/")
	encoded += "=".repeat(posmod(-encoded.length(), 4))
	var raw := Marshalls.base64_to_utf8(encoded)
	if raw.is_empty() or pieces[1] != _legacy_checksum(raw):
		return false
	var parser := JSON.new()
	if parser.parse(raw) != OK or not parser.data is Dictionary:
		return false
	var old: Dictionary = parser.data
	if not (old.has("solved") or old.has("stars") or old.has("sparkles")):
		return false
	_merge_legacy(old)
	write()
	return true


func _merge_legacy(old: Dictionary) -> void:
	var main_ids := {}
	var puzzle_ids := {"meadow-sundial": true, "peaks-trace": true}
	var secret_ids := {}
	var gate_ids := {}
	for world: Dictionary in content.zones.values():
		for lesson: Dictionary in world.stations:
			main_ids[lesson.id] = true
		for puzzle: Dictionary in world.puzzles:
			puzzle_ids[puzzle.id] = true
		for treasure: Dictionary in world.secrets:
			secret_ids[treasure.id] = true
			if treasure.gate is Dictionary:
				gate_ids[treasure.gate.id] = true
	solved.merge(_known_ids(old.get("solved"), main_ids))
	solved.merge(_known_ids(old.get("puzzles"), puzzle_ids))
	discoveries.merge(_known_ids(old.get("secrets"), secret_ids))
	discoveries.merge(_known_ids(old.get("hollowLoot"), secret_ids))
	gates.merge(_known_ids(old.get("gates"), gate_ids))
	var old_stars: Variant = old.get("stars")
	if old_stars is Dictionary:
		for destination: String in content.star_order:
			if old_stars.get(destination) != true:
				continue
			var complete := true
			for lesson: Dictionary in content.zones[destination].stations:
				complete = complete and solved.has(lesson.id)
			if complete:
				stars[destination] = true
	for kind: String in bundles:
		if old.get("bundles") is Dictionary:
			bundles[kind] = maxi(bundles[kind], _bounded(old.bundles.get(kind), 9))
		if old.get("gifts") is Dictionary:
			gifts[kind] = maxi(gifts[kind], _bounded(old.gifts.get(kind), 3))
	if garden_full():
		arbor = maxi(arbor, _bounded(old.get("arbor"), 6))
	if arbor == 6:
		wishes = maxi(wishes, _bounded(old.get("wishes"), 999))
	if stars.size() == content.star_order.size() and old.get("ended") == true:
		ended = true
	_restore_hub(old)
	var spent := 0
	for item: Dictionary in content.hub.market.items:
		if upgrades.has(item.id):
			spent += int(item.price)
	if sparkles() == 0 and spent > 0:
		# Preserve the beta's net balance even when past earnings came from
		# activities that the native game tracks differently.
		var held := upgrades
		upgrades = {}
		var earned := sparkles()
		upgrades = held
		legacy_bonus += maxi(0, spent - earned)
	legacy_bonus += maxi(0, _bounded(old.get("sparkles"), 1000000) - sparkles())


static func _legacy_checksum(value: String) -> String:
	var hash_value := 0x811c9dc5
	for i in value.length():
		var codepoint := value.unicode_at(i)
		if codepoint > 0xffff:
			var rest := codepoint - 0x10000
			hash_value = ((hash_value ^ (0xd800 | (rest >> 10))) * 0x01000193) & 0xffffffff
			codepoint = 0xdc00 | (rest & 0x3ff)
		hash_value = ((hash_value ^ codepoint) * 0x01000193) & 0xffffffff
	return "%08x" % hash_value


func _restore_hub(data: Dictionary) -> void:
	var ids := {}
	var native_shards := {}
	for item: Dictionary in content.hub.ornaments:
		ids[item.id] = true
		if not item.get("market", false):
			native_shards[item.id] = true
	upgrades.merge(_known_ids(data.get("upgrades"), ["magnet", "bell", "lantern", "rainbow"]))
	shards.merge(_known_ids(data.get("shards"), native_shards))
	for id: String in _known_ids(data.get("placed"), ids):
		if shards.has(id) or (id == "lantern" and upgrades.has(id)):
			placed[id] = true
	grotto = grotto or (data.get("grotto") == true and grotto_unlocked())
	var source: Variant = data.get("learning")
	if source is Dictionary:
		for subject in SUBJECTS:
			var entry: Variant = source.get(subject)
			if entry is Dictionary and _bounded(entry.get("attempts"), 100000) > learning[subject].attempts:
				var attempts := _bounded(entry.get("attempts"), 100000)
				learning[subject] = {
					"attempts": attempts, "misses": _bounded(entry.get("misses"), 100000),
					"firstTry": _bounded(entry.get("firstTry"), attempts),
				}


func lantern_count() -> int:
	return return_lights.size()


func wishing_lights_complete() -> bool:
	if not ended or not gates.has(content.finale.wish.id) or not gates.has(content.finale.welcome.id):
		return false
	for bell: Dictionary in content.finale.bells:
		if not gates.has(bell.id):
			return false
	return true


func festival_ready() -> bool:
	return ended and lantern_count() >= content.star_order.size()


func grotto_unlocked() -> bool:
	for keepsake: Dictionary in content.hub.keepsakes:
		if not discoveries.has(keepsake.id):
			return false
	return true


## Every authored secret is a treasure, including hour-window finds that do not
## fit on the thirteen-slot Star Tree shelf. The Codex shows both totals; before
## this existed it divided secret discoveries by the shelf size, so the Moon
## Kettle could make the ledger read past its own maximum.
## The discoveries a save may hold: every authored secret, the meadow
## opening's sunbeams, starling and spark, and the sun-stone clue. One owner
## for the save's whitelist and the closing card's total, so the card can
## never say "out of" a number the save would drop on reload.
func known_discovery_ids() -> Dictionary:
	var ids := {"meadow-sunstone": true}
	for world: Dictionary in content.zones.values():
		for secret: Dictionary in world.secrets:
			ids[secret.id] = true
		var opening: Dictionary = world.get("opening", {})
		for beam: Dictionary in opening.get("sunbeams", []):
			ids[beam.id] = true
		if opening.get("starling") is Dictionary:
			ids[opening.starling.id] = true
		if opening.get("spark") is Dictionary:
			ids[opening.spark.id] = true
	return ids


func discovery_total() -> int:
	return known_discovery_ids().size()


## One return lantern for each Starberry island; the meadow hub has none.
func lantern_total() -> int:
	return content.star_order.size()


func treasure_totals() -> Dictionary:
	var found := 0
	var total := 0
	for zone_id: String in content.zones:
		var world: Dictionary = content.zones[zone_id]
		for secret: Dictionary in world.secrets:
			# A second-run find is not a treasure the child can reach yet, so it
			# must not sit in the Codex total as an impossible slot.
			if bool(secret.get("second_run", false)) and not stars.has(zone_id):
				continue
			total += 1
			if discoveries.has(secret.id):
				found += 1
	var shelf := 0
	for keepsake: Dictionary in content.hub.keepsakes:
		if discoveries.has(keepsake.id):
			shelf += 1
	return {"found": found, "total": total, "shelf": shelf, "shelf_total": content.hub.keepsakes.size()}


func purchase(item: Dictionary) -> bool:
	if upgrades.has(item.id) or sparkles() < int(item.price):
		return false
	upgrades[item.id] = true
	write()
	return true


func record_learning(subject: String, misses: int) -> void:
	if not learning.has(subject):
		return
	var entry: Dictionary = learning[subject]
	entry.attempts += 1
	entry.misses += misses
	entry.firstTry += int(misses == 0)


func help_after(subject: String) -> int:
	if difficulty != "auto":
		return {"gentle": 1, "normal": 2, "stretch": 3}[difficulty]
	var entry: Dictionary = learning.get(subject, {})
	var attempts: int = entry.get("attempts", 0)
	if attempts < 2:
		return 2
	var rate := float(entry.firstTry) / attempts
	if rate <= 0.4:
		return 1
	return 3 if attempts >= 3 and rate >= 0.8 else 2
