# Starlight Hollow — portable saves (Alpha 8.1)

## Where the data lives

The exported Windows game keeps all application-managed mutable data beside
`StarlightHollow.exe`, never in the current working directory and never in a
shared AppData folder:

```
StarlightHollow.exe
data/
  saves/
    normal/starlight-hollow-adventure-0.json
    normal/starlight-hollow-adventure-1.json
    dev/starlight-hollow-adventure-0.json
  settings/
    normal.cfg
    dev.cfg
  logs/
  screenshots/
  cache/
```

Two extracted copies are independent. Moving the whole folder keeps progress.
A shortcut started from another working directory still uses the executable's
folder.

If the folder is read-only or the data folder cannot be created, the game shows
a grown-up warning. It does not silently fall back to a shared save location.
Move the game to a writable folder and restart.

The editor and headless tests use a temporary root. Android keeps normal
application storage. The save format keeps two slots, sanitises hostile or
corrupt data, and preserves the existing save key.

## Import an Alpha 7 native save

Alpha 8 does not auto-import old saves. To copy a compatible Alpha 7 Godot
`user://` save explicitly:

1. Enable developer mode. See `DEVELOPER-CONSOLE.md`.
2. Open the console with F10 or the backtick key.
3. Type `legacyimport`.
4. The console reports how many files were copied, or that none were found.
5. Quit and restart without developer mode.

The import copies the normal save and settings only if the portable target does
not already contain a slot. It does not overwrite existing progress and does not
delete the old save. The old save is the Godot `user://` folder for this project
on the same Windows account.

## Import an older JavaScript-beta save

Use **Grown-ups → Import beta progress** and paste the whole `SH1...` code from
the earlier beta pause screen. The importer checks the digest and filters unknown
IDs and impossible counts before merging.

## Reset or move progress

To start fresh, quit the game, rename the whole `data/` folder (for example to
`data-backup`), and restart. This is deliberately manual; the game never deletes
user data by itself. To move the game, copy the executable and its `data/`
folder together.

## What this preview has not verified

The portable paths and error handling are exercised by headless tests and by
the exported build's code path. No Windows hardware run was performed by the
build machine. Please test a moved folder, a read-only folder and two separate
extractions before treating the storage behaviour as accepted.
