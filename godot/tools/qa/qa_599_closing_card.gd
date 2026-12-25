# Piece 599 guard (item 13, explain the closing card's numbers):
#   The 578 walk saw the closing card read "5 Starberries · 8 discoveries ·
#   0 return lanterns" with no plain label, no out-of total, and no word on
#   what a return lantern is. This guard boots a keyboard-and-mouse desktop in
#   play, opens the card for a small save and for a full save, and reads:
#     - each number has a plain label and an out-of total from the content
#       catalogue (Starberries, discoveries, return lanterns);
#     - the card has a short note that says what a return lantern is and how
#       one is lit;
#     - the full save holds every discovery and lantern after write + reload,
#       so all three totals are reachable and the save rules accept them;
#     - the card still closes with Keep exploring and hands play back.
#   STARLIGHT_QA_TAG names the stills (before / after).
#   qa.ps1 -Out build/qa/599/card -Scenario tools/qa/qa_599_closing_card.gd
extends "res://tools/qa/qa_base.gd"

var tag := "run"


func _scenario() -> void:
	tag = OS.get_environment("STARLIGHT_QA_TAG")
	if tag.is_empty():
		tag = "run"
	await _wait_control()
	await _frames(8)
	var hud = game.hud
	var save = game.progress
	var catalog = game.catalog
	var ids := _all_discovery_ids()
	var stars_total: int = catalog.star_order.size()
	var lantern_total: int = catalog.star_order.size()
	print("CARD599 totals stars=%d discoveries=%d lanterns=%d" % [stars_total, ids.size(), lantern_total])
	_check(stars_total == 5, "the catalogue lists five Starberries (%d)" % stars_total)
	_check(ids.size() == 38, "the catalogue lists 38 discoveries (%d)" % ids.size())
	_check(lantern_total == 5, "one return lantern for each of the five Starberry islands (%d)" % lantern_total)
	for zone_id: String in catalog.star_order:
		_check(zone_id != "meadow" and catalog.zones.has(zone_id), "the %s zone has a return lantern (not the meadow hub)" % zone_id)

	# 1. Small save: one Starberry, one discovery, no lantern yet.
	save.stars.clear()
	save.stars["grove"] = true
	save.discoveries.clear()
	save.discoveries["meadow-teacup"] = true
	save.return_lights.clear()
	save.ended = false
	hud.show_celebration_book()
	await _frames(6)
	_check(hud.celebration_book_open(), "the closing card opens over play")
	var partial := _card_text(hud)
	print("CARD599 partial text=%s" % partial.replace("\n", " | "))
	_check("Starberries found: 1 of 5" in partial, "the card labels Starberries found out of five (text: %s)" % partial.replace("\n", " | "))
	_check("Discoveries found: 1 of 38" in partial, "the card labels discoveries found out of 38 (text: %s)" % partial.replace("\n", " | "))
	_check("Return lanterns lit: 0 of 5" in partial, "the card labels return lanterns lit out of five (text: %s)" % partial.replace("\n", " | "))
	_check("return lantern" in _card_note(hud).to_lower(), "the card adds a plain note that says what a return lantern is")
	await _capture("599-card-partial-%s" % tag)

	# 2. Close with Keep exploring: play comes back.
	hud.close_celebration_book()
	await _frames(4)
	_check(not hud.celebration_book_open() and explorer.active, "Keep exploring closes the card and hands play back")

	# 3. Full save: every Starberry, discovery and return lantern.
	for zone_id: String in catalog.star_order:
		save.stars[zone_id] = true
		save.return_lights[zone_id] = true
		for lesson: Dictionary in catalog.zones[zone_id].stations:
			save.solved[lesson.id] = true
	for id: String in ids:
		save.discoveries[id] = true
	save.ended = true
	save.write()
	# Reload from disk through the save's own rules: every id must survive.
	var loaded = load("res://world/adventure/adventure_save.gd").new(catalog, base)
	print("CARD599 reload stars=%d discoveries=%d lanterns=%d ended=%s" % [loaded.stars.size(), loaded.discoveries.size(), loaded.lantern_count(), str(loaded.ended)])
	_check(loaded.stars.size() == stars_total, "all five Starberries reach the save and reload (%d)" % loaded.stars.size())
	_check(loaded.discoveries.size() == ids.size(), "all %d discoveries reach the save and reload (%d)" % [ids.size(), loaded.discoveries.size()])
	_check(loaded.lantern_count() == lantern_total, "all five return lanterns reach the save and reload (%d)" % loaded.lantern_count())
	_check(loaded.ended, "the full save reloads as ended, which is what puts the return lanterns on the islands")

	save.stars = loaded.stars
	save.discoveries = loaded.discoveries
	save.return_lights = loaded.return_lights
	save.ended = loaded.ended
	hud.show_celebration_book()
	await _frames(6)
	var full := _card_text(hud)
	print("CARD599 full text=%s" % full.replace("\n", " | "))
	_check("Starberries found: 5 of 5" in full, "the full card reads 5 of 5 Starberries (%s)" % full.replace("\n", " | "))
	_check("Discoveries found: %d of %d" % [ids.size(), ids.size()] in full, "the full card reads every discovery found (%s)" % full.replace("\n", " | "))
	_check("Return lanterns lit: 5 of 5" in full, "the full card reads 5 of 5 return lanterns (%s)" % full.replace("\n", " | "))
	await _capture("599-card-full-%s" % tag)
	hud.close_celebration_book()
	await _frames(4)
	_check(not hud.celebration_book_open() and explorer.active, "the full card closes too")
	_complete()


func _all_discovery_ids() -> Array:
	var ids: Array = ["meadow-sunstone"]
	var seen := {"meadow-sunstone": true}
	for zone_id: String in game.catalog.zones:
		var world: Dictionary = game.catalog.zones[zone_id]
		for secret: Dictionary in world.secrets:
			_add_id(ids, seen, str(secret.id))
		var opening: Dictionary = world.get("opening", {})
		for beam: Dictionary in opening.get("sunbeams", []):
			_add_id(ids, seen, str(beam.id))
		if opening.get("starling") is Dictionary:
			_add_id(ids, seen, str(opening.starling.id))
		if opening.get("spark") is Dictionary:
			_add_id(ids, seen, str(opening.spark.id))
	return ids


func _add_id(ids: Array, seen: Dictionary, id: String) -> void:
	if not seen.has(id):
		seen[id] = true
		ids.append(id)


func _card_text(hud) -> String:
	return str(hud.celebration_totals.text) if is_instance_valid(hud.celebration_totals) else ""


func _card_note(hud) -> String:
	if not is_instance_valid(hud.celebration_book):
		return ""
	var note := ""
	for child in hud.celebration_book.find_children("*", "Label", true, false):
		var label := child as Label
		if label == null or label == hud.celebration_totals:
			continue
		if "return lantern" in label.text.to_lower():
			note += " " + label.text
	return note.strip_edges()
