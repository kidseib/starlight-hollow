class_name HoneyLines
extends RefCounted

## Honey's own writing. Every line is original to this game and is spoken as a
## bee chirp with a caption, so a child who cannot read still gets the tone from
## the face and the sound while a reading child gets the joke.
##
## Rules for anything added here:
## - She is a character, not a hint system. A line may tease, notice, worry,
##   boast or lie. It must never tell the player where to go or praise them for
##   standing still.
## - Never a baby-talk word, never "good job", never a worksheet.
## - Cozy-spooky: strange is funny, nothing is dangerous.

## Each entry is [text, face]. Faces come from Honey.FACES.
const BANK := {
	"meadow": [
		["This meadow is suspiciously well organised. Who mowed it?", "suspicious"],
		["The Star Tree is asleep. I checked twice. It snored.", "deadpan"],
		["That sun clock has one job and it is currently unemployed.", "smug"],
		["I once counted all the grass. Then I got bored and counted it again.", "cool"],
		["The grass is soft here. I've been told that's not a personality, but I disagree.", "warm"],
		["I saw a butterfly do a loop. Show-off.", "deadpan"],
	],
	"grove": [
		["That tree has been following us. Very slowly. I respect the commitment.", "suspicious"],
		["Letterlings bite holes in words. That's why some words are shorter.", "smug"],
		["The Guardian is a big soft leaf with opinions. Do not tell it I said that.", "mischief"],
		["If a tree falls and nobody hears it, I still take credit.", "cool"],
		["Leaves are just trees being dramatic about the weather.", "deadpan"],
		["I hummed a note at that tree. It hummed back. We're not talking about it.", "spooked"],
	],
	"falls": [
		["Water goes down. That is the whole trick. Very advanced.", "deadpan"],
		["These stones are warm. Either geology or a secret. I'm hoping secret.", "curious"],
		["I fell in once. The water apologised. We're fine now.", "smug"],
	],
	"peaks": [
		["From up here everything looks like a pattern. Even you.", "cool"],
		["The lift is just a fancy staircase with self-esteem.", "mischief"],
		["Wind up here has been saying my name. Rude, but flattering.", "suspicious"],
	],
	"words": [
		["Words are just letters standing in a queue. This island has no queue.", "smug"],
		["I swallowed a letter once. It was a 'b'. Tasted like buzzing.", "mischief"],
		["Read me the big sign. Actually don't. I like guessing.", "cool"],
	],
	"cove": [
		["Something in that pool blinked at me. I blinked back. It's a thing now.", "curious"],
		["The tide keeps borrowing the beach and never gives it back.", "deadpan"],
		["I am not scared of the dark water. I am politely avoiding it.", "suspicious"],
	],
	"hollow": [
		["This place smells like moonlight and old biscuits.", "warm"],
		["The lamps are lit for us. Mostly for me, but you can stand here.", "smug"],
		["Everything here is slightly too quiet. I love it. I hate it.", "suspicious"],
	],
	"idle": [
		["I have years of experience. I have not counted them, but it's years.", "smug"],
		["If you hear footsteps behind us, that's me. Probably. Keep walking.", "mischief"],
		["I could carry you, but my arms are legally decorative.", "cool"],
		["If you get lost, I'll find you. If I get lost, we're both in trouble.", "warm"],
		["I have a very important job. I'm doing it right now. Probably.", "deadpan"],
		["That cloud looks like a spoon. Everything looks like a spoon to me.", "curious"],
	],
	"discovery": [
		["Ooh. That was not on the map. I love it when the map is wrong.", "mischief"],
		["You found a secret. I found it first, but you can have this one.", "smug"],
		["That was not there yesterday. I checked. I check things.", "cool"],
		["That thing was hiding. Poorly, but still.", "deadpan"],
		["A shiny thing. My favourite kind of thing. After snacks.", "warm"],
	],
	"secret": [
		["I'm not saying that rock is alive. I'm saying it moved when you blinked.", "suspicious"],
		["Whatever's in there, it's been waiting a long time. Let's be polite.", "curious"],
		["We are absolutely not supposed to be here. Keep going.", "mischief"],
		["If anyone asks, we were never in this specific hole.", "smug"],
	],
	"mistake": [
		["That's fine. That's normal. I do that on purpose sometimes.", "cool"],
		["Well. The good news is nobody is keeping score. The bad news is I am.", "smug"],
		["Try again. I'll pretend I wasn't watching. I was watching.", "mischief"],
		["Happens to the best of us. Also to you.", "deadpan"],
	],
	"spooky": [
		["Did you hear that? No? Great. Me neither. Moving on.", "spooked"],
		["Something under the ground just said my name. Politely, at least.", "spooked"],
		["Something just whispered my name. It got it slightly wrong, so I'm offended.", "suspicious"],
		["The trees are doing that thing again. The standing-there thing.", "deadpan"],
		["I'm not scared. My wings just do this when I'm excited. And scared.", "spooked"],
	],
	"prank": [
		["I moved your hat. You weren't wearing a hat. That's the trick.", "mischief"],
		["I told the mushroom a secret. It knows too much now.", "mischief"],
		["Look behind you. Ha. Nothing. Imagine if there was, though.", "smug"],
		["I have decided that rock is called Gerald. Nobody agreed. It's done.", "warm"],
	],
	"farewell": [
		["Come back soon. I'll keep the weird stuff warm.", "warm"],
		["You did the thing. I believed in you the whole time. Mostly.", "warm"],
		["Off you go. I'll guard the island. From here. Sitting down.", "smug"],
	],
}

var _seen := {}
var _rng := RandomNumberGenerator.new()


func _init() -> void:
	_rng.randomize()


## Returns the next unused [text, face] for an event, or an empty array when the
## event has no writing. Unseen lines are served before any repeat, so a child
## hears the whole bank before the first repeat instead of the same joke twice.
func pick(event: String) -> Array:
	var pool: Array = BANK.get(event, [])
	if pool.is_empty():
		pool = BANK.get("idle", [])
	if pool.is_empty():
		return []
	var seen: Array = _seen.get(event, [])
	var choices: Array[int] = []
	for i in pool.size():
		if not seen.has(i):
			choices.append(i)
	if choices.is_empty():
		seen.clear()
		for i in pool.size():
			choices.append(i)
	var index: int = choices[_rng.randi_range(0, choices.size() - 1)]
	seen.append(index)
	_seen[event] = seen
	return pool[index]
