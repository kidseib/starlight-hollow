# Starlight Hollow — developer console (Alpha 8.1)

The console is local-only. It is absent from normal play, and it writes to a
separate `dev` save by default. It does not open a network port and does not
execute arbitrary code.

## Enable it

Use either method in an exported Windows build:

- Launch `StarlightHollow.exe --dev` (or `--developer`).
- Create an empty file named `developer.enabled` in the game's `data/` folder,
  then restart.

In the editor and headless tests, debug builds enable it automatically.

Open the console with **F10** or the **backtick/tilde** key. Type `help` for the
in-game list. `Esc` closes it. Opening the console releases the mouse and pauses
player input; closing restores both.

## Commands

| Command | Purpose |
|---|---|
| `help` | List commands |
| `status` / `position` | Zone, coordinates, camera, save profile and save path |
| `savepath` | Normal/dev save paths, settings path and portable root |
| `teleport ZONE` | Travel through the normal island path |
| `respawn` | Return to the current safe spawn |
| `noclip on\|off` | Toggle player collision for diagnosis |
| `collision` | Show/hide collision shapes |
| `triggers` | Show/hide `Area3D` trigger volumes |
| `inspect` | Raycast the object under the crosshair |
| `audio` | Recent narration lifecycle events |
| `audiostop` | Stop and clear narration |
| `audioreplay` | Replay the last valid narration cue |
| `quests` | Quest progress |
| `questreset ID` | Reset one quest and its items in the dev profile |
| `legacyimport` | Copy an Alpha 7 `user://` save into the normal portable profile |
| `lighting default` | Restore the simple default lighting |
| `shadows on\|off` | Toggle the sun shadow |
| `fog on\|off` | Toggle environment fog |
| `fps` | Frame and renderer counters |
| `screenshot` | Save a viewport PNG under `data/screenshots/` |
| `report` | Write a diagnostic report under the portable data root |
| `unlockall` | Mark stations and stars complete in the dev profile |
| `newgame` | Archive and reset the dev save |
| `reload` | Reload the current scene |
| `quit` | Close the game |

`questreset`, `unlockall` and `newgame` refuse outside the `dev` profile.
`legacyimport` copies only when an old Godot `user://` save is found; it never
overwrites an existing portable slot and never deletes the old save.

## Activation checklist

1. Launch normally once. Confirm `data/` appears beside the EXE.
2. Enable developer mode and open the console.
3. Run `status` and `savepath`. Confirm `profile=dev` and a dev path.
4. Teleport to the hub and one island; inspect the stuck point.
5. Run `collision` and `triggers`, then walk the ordinary route.
6. Run `audio`, then `audioreplay` and `audiostop`.
7. Run `report` and attach the report to a defect note.
8. Close the console. Confirm movement, mouse capture and pause still work.
9. Restart without developer mode. Confirm normal progress is unchanged.
