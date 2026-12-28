# How it works

## Design

The table does not search or change the game's memory. It has two parts:

1. **The table** (`Cyberpunk2077-GameModHelper.CT`): Auto Assembler entries that only contain `{$lua}`. Ticking one writes a line to `state.txt`.
2. **The game script** (`source/GameModHelperCheats/init.lua`): a Cyber Engine Tweaks mod. Twice a second it reads `state.txt`, calls the game's own script functions and answers in `status.txt`.

A game update therefore breaks the table only when a script function changes, not when an address moves.

`state.txt` has lines `name=value` for switches, `do <number> <name> <value>` for things that happen once, and `END` as the last line. Without `END` the file is ignored, because it is still being written. Names are checked against a fixed list and numbers against limits. The game script never runs code from this file.

## Files and folders

Everything is in one folder: `<game>/bin/x64/plugins/cyber_engine_tweaks/mods/GameModHelperCheats/`

| File | Written by | When |
|---|---|---|
| `init.lua` | the table | only after you click Yes. The text is stored inside the table |
| `state.txt` | the table | when you tick something |
| `status.txt` | the game script | twice a second |

Commands the table starts: only one that creates this folder (`mkdir`). No network access, no administrator rights.

**How the folder is found:** on Windows from the path of `Cyberpunk2077.exe`, on Linux from `/proc/<pid>/cwd`. If `cyber_engine_tweaks.asi` is not there, nothing is installed.

## Check it yourself

The .CT file is plain text. To confirm that it contains exactly the source in this repository:

```
cd source
python3 make_table.py
cmp Cyberpunk2077-GameModHelper.CT ../Cyberpunk2077-GameModHelper.CT
```

No output means identical. GitHub runs the same check on every change.

## Saves

Switches are temporary: the stat changes are not stored in the save. Entries with "Edit", "Add" and the XP cheats change your character, so they are stored.
