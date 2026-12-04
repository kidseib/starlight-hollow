class_name QuestRules
extends RefCounted

## Pure rules shared by the quest nodes and the headless smoke tests.


static func item_count(definition: Dictionary) -> int:
	return definition.get("items", []).size()


static func accepts(definition: Dictionary, item: Dictionary, placed: Dictionary) -> bool:
	var kind := str(definition.get("kind", ""))
	if kind == "story" and bool(definition.get("ordered", false)):
		return str(item.id) == next_story_page(definition, placed)
	if kind != "wheel" and not bool(definition.get("ordered", false)):
		return true
	return int(item.get("order", 0)) == placed.size() + 1


static func next_story_page(definition: Dictionary, placed: Dictionary) -> String:
	# Older profiles could place pages in any order. Keep those pages and ask
	# for the first missing picture from the authored sequence.
	for item: Dictionary in definition.get("items", []):
		if not placed.has(item.id):
			return str(item.id)
	return ""


static func next_sequence(definition: Dictionary, index: int) -> String:
	var sequence: Array = definition.get("sequence", [])
	if index < 0 or index >= sequence.size():
		return ""
	return str(sequence[index])


static func sequence_accepts(definition: Dictionary, item_id: String, index: int) -> bool:
	return next_sequence(definition, index) == item_id


static func complete(definition: Dictionary, placed: Dictionary, activated: Dictionary) -> bool:
	if definition.get("kind", "") == "pattern":
		return activated.size() >= definition.get("sequence", []).size()
	return placed.size() >= item_count(definition)


static func objective(definition: Dictionary, carrying: String, placed: Dictionary) -> String:
	if carrying.is_empty():
		if definition.get("kind", "") == "letters":
			return "Find the %d lost letters" % item_count(definition)
		return "Help with the island quest"
	return "Carry the piece to the %s" % definition.get("target", {}).get("label", "meeting place")


static func next_item(definition: Dictionary, placed: Dictionary, activated: Dictionary, position: Vector3) -> Vector3:
	var best := Vector3.INF
	var best_distance := INF
	for item: Dictionary in definition.get("items", []):
		if placed.has(item.id) or activated.has(item.id):
			continue
		var at := Vector3(float(item.at[0]), float(item.at[1]), float(item.at[2]))
		var distance := position.distance_squared_to(at)
		if distance < best_distance:
			best_distance = distance
			best = at
	if best == Vector3.INF:
		var target: Dictionary = definition.get("target", {})
		if target.has("at"):
			return Vector3(float(target.at[0]), float(target.at[1]), float(target.at[2]))
	return best
