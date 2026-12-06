class_name VoicePreload
extends Resource
## The clips loaded before the first control. Kept as a resource so exported
## PCKs can read it without relying on directory listings, which are not part
## of the packed virtual filesystem's audio imports.

@export var ids: PackedStringArray = []
