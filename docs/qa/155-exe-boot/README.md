# 155 — the shipped exe, booted on this computer

## What was run

| | |
|---|---|
| exe | `godot/build/windows-11.38-tools/StarlightHollow.exe` |
| SHA-256 | `5fff61e65c3cd27b62b21093a413ba604eb1733a601988650f214237d5a27976` |
| size | 198,237,496 bytes |
| version | `godot-alpha.11.22` |
| built from | `ee52691` |
| date | 10 December 2026, 12:46–12:52 local |

This is the exported Windows player, not the editor. No code was changed and no
new build was made for this check.

## Boot

The window appeared **0.8 s** after launch, showing the Godot splash. The world
was on screen and the child was standing in third person about **30 s** after
launch (the 198 MB pack loads before the first frame). The window opened at
868×517 and was maximised for the stills.

## Stills

| file | what it shows |
|---|---|
| `exe-third-person.png` | the world from the exe, third person, the child with the Starbolt in the right hand |
| `exe-first-person.png` | the same exe after the view toggle: no body, the reticle at the centre |
| `exe-third-person-back.png` | after the toggle back: the child and the held tool again |
| `exe-first-person-screen.png`, `exe-third-person-screen.png`, `exe-first-person-gun.png` | extra full-screen attempts; the last three landed in third person |

## What this proves and what it does not

Proved: the shipped exe starts on this machine, reaches play, renders the meadow,
and the child carries the tool in the right hand in third person.

Not proved: the first-person still shows no body, but **the first-person view
model is not visible in it**. The view model sits at the bottom of the frame and
the window capture cut that band; later attempts to toggle back into first person
with posted key messages did not take, so no still shows the gun. The view model
itself is unchanged from 11.37 and is covered by `qa_held_tool` in the editor
build, but this exe still has no still of it.
